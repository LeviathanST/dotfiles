import { homedir } from "node:os";
import { join } from "node:path";
import { pathToFileURL } from "node:url";

/**
 * Cầu nối opencode cho Herdr Review (bp2070/herdr-review).
 *
 * Bản gốc là Pi package: agent gọi `record_change_topics` để ghi overview,
 * topics và suggestedCommit vào <git-dir>/herdr-review.json, và guard
 * `agent_before_settle` chặn agent kết thúc lượt khi còn file chưa ghi topic.
 *
 * OpenCode V2 không có before-settle, nên plugin này ghép ba mảnh:
 * - instruction entry ở mỗi prompt, bảo agent ghi topics sau khi sửa file.
 * - `tool` execute.after: theo dõi file edit/write của từng session.
 * - event `session.idle` (post-hook): còn file chưa ghi topic thì gửi một
 *   prompt nhắc agent ghi, khóa theo hash tập file để không nhắc lặp.
 */

const HOME = process.env.HERDR_REVIEW_HOME ?? join(homedir(), ".local", "share", "herdr-review");
const KEY = "herdr-review";
const SYSTEM =
  "Herdr Review: sau khi sửa hoặc tạo file trong repo, gọi herdr_review_record với overview ngắn, topics gom theo ý đồ và suggestedCommit trước khi kết thúc lượt. Các comment review từ pane Herdr Review xem và trả lời bằng herdr_review_threads.";

const RECORD_INPUT = {
  type: "object",
  additionalProperties: false,
  properties: {
    action: { type: "string", enum: ["upsert", "list", "remove", "clear"] },
    overview: { type: "string", description: "High-level 1-3 sentence overall summary of the changeset" },
    topics: {
      type: "array",
      description: "Logical change topics grouping related file changes by intent",
      items: {
        type: "object",
        additionalProperties: false,
        required: ["title", "files"],
        properties: {
          id: { type: "string", description: "Stable topic ID when updating an existing topic" },
          title: { type: "string", description: "Concise 1-line headline for this logical topic" },
          rationale: { type: "string", description: "1-2 sentences: why this topic exists, trade-offs" },
          order: { type: "number", description: "Reading order (1, 2, 3...)" },
          files: {
            type: "array",
            items: {
              type: "object",
              additionalProperties: false,
              required: ["filePath"],
              properties: {
                filePath: { type: "string", description: "Repository-relative or absolute path" },
                summary: { type: "string", description: "Optional 1-line note for this file within the topic" },
                lineRange: { type: "string", description: "Optional line range such as 'L18-L32'" },
                diffHunk: { type: "string", description: "Optional diff hunk; omit to auto-capture live git diff" },
              },
            },
          },
        },
      },
    },
    suggestedCommit: {
      type: "object",
      additionalProperties: false,
      required: ["subject"],
      properties: {
        subject: { type: "string", description: "Concise 1-line commit subject for the active changeset" },
        body: { type: "string", description: "Optional multi-line commit body" },
      },
    },
    replaceAll: { type: "boolean", description: "When true on upsert, replace all previous topics" },
    id: { type: "string", description: "Topic ID when action is 'remove'" },
    pruneClean: { type: "boolean", description: "When action is 'clear', remove only clean topics/resolved threads" },
    agentName: { type: "string", description: "Agent identifier override (defaults to 'opencode')" },
  },
};

const THREADS_INPUT = {
  type: "object",
  additionalProperties: false,
  required: ["action"],
  properties: {
    action: { type: "string", enum: ["list", "reply", "resolve"] },
    replies: {
      type: "array",
      items: {
        type: "object",
        additionalProperties: false,
        required: ["threadId", "body"],
        properties: {
          threadId: { type: "string" },
          body: { type: "string", description: "How the review comment was addressed or answered" },
          status: { type: "string", enum: ["addressed", "open", "resolved"] },
        },
      },
    },
    threadId: { type: "string" },
    body: { type: "string" },
    status: { type: "string", enum: ["addressed", "open", "resolved"] },
  },
};

const EDIT_TOOLS = new Set(["edit", "write", "apply_patch", "patch"]);

export default {
  id: "herdr-review.record",
  server: async () => ({}),
  async setup(ctx: any) {
    let store: any;
    let gitCtx: any;
    try {
      store = await import(pathToFileURL(join(HOME, "src", "review-store.js")).href);
      gitCtx = await import(pathToFileURL(join(HOME, "src", "git-context.js")).href);
    } catch (err) {
      console.error(`herdr-review: không load được store ở ${HOME}, plugin tắt.`, err);
      return;
    }

    const cwd: string = ctx.location?.directory ?? process.cwd();
    const resolve = (p: string) => (p.startsWith("/") ? p : join(cwd, p));
    const detect = (name?: string) => gitCtx.detectAgentName(name, { fallback: "opencode" });

    // sessionID -> key `${repoRoot}\0${relPath}` -> { repoRoot, filePath }
    const unattributed = new Map<string, Map<string, { repoRoot: string; filePath: string }>>();
    const remindedFor = new Map<string, string>();

    const track = (sessionID: string, target: { repoRoot: string; filePath: string }) => {
      let per = unattributed.get(sessionID);
      if (!per) unattributed.set(sessionID, (per = new Map()));
      per.set(`${target.repoRoot.toLowerCase()}\0${target.filePath}`, target);
    };

    const recordExecute = async (params: any, context: any) => {
      const action = params.action ?? "upsert";

      if (action === "list") {
        const state = await store.readReviewState({ cwd });
        const lines: string[] = [];
        if (state.doc.overview?.text) lines.push(`Overview: ${state.doc.overview.text}`);
        if (state.doc.suggestedCommit?.subject) lines.push(`Suggested Commit: ${state.doc.suggestedCommit.subject}`);
        if (state.doc.topics.length === 0) lines.push("No change topics recorded.");
        else
          for (const t of state.doc.topics)
            lines.push(`[${t.id}] ${t.title} (${t.files.map((f: any) => f.filePath).join(", ")})`);
        return { content: lines.join("\n") };
      }

      if (action === "remove") {
        if (!params.id) throw new Error("`id` is required when action is 'remove'.");
        const state = await store.removeReviewTopic({ cwd, id: params.id });
        return { content: `Removed ${state.removed} topic(s) (${state.doc.topics.length} remaining).` };
      }

      if (action === "clear") {
        const state = await store.pruneOrClearReviewState({ cwd, pruneClean: Boolean(params.pruneClean) });
        return {
          content: `Cleaned review state (${state.doc.topics.length} topic(s), ${state.doc.threads.length} thread(s) remaining).`,
        };
      }

      const topics = Array.isArray(params.topics) ? params.topics : [];
      if (topics.length === 0 && !params.overview && !params.suggestedCommit)
        throw new Error("Provide `topics`, `overview`, and/or `suggestedCommit` when action is 'upsert'.");

      const resolved = topics.map((topic: any) => ({
        ...topic,
        files: (topic.files ?? []).map((f: any) =>
          typeof f === "string" ? { filePath: resolve(f) } : { ...f, filePath: resolve(String(f.filePath ?? "")) },
        ),
      }));
      const effectiveCwd = resolved[0]?.files?.[0]?.filePath
        ? join(resolved[0].files[0].filePath, "..")
        : cwd;

      const saved = await store.upsertReviewTopics({
        cwd: effectiveCwd,
        topics: resolved,
        overview: params.overview,
        suggestedCommit: params.suggestedCommit,
        replaceAll: Boolean(params.replaceAll),
        agentName: detect(params.agentName),
        autoHunk: true,
      });

      const per = context?.sessionID ? unattributed.get(String(context.sessionID)) : undefined;
      if (per && saved.repoRoot) {
        for (const t of saved.upserted ?? [])
          for (const f of t.files ?? [])
            per.delete(`${String(saved.repoRoot).toLowerCase()}\0${f.filePath}`);
      }

      const recorded = (saved.upserted ?? []).flatMap((t: any) => t.files.map((f: any) => f.filePath));
      const missing: string[] = [];
      if (saved.doc.topics.length > 0) {
        if (!saved.doc.overview?.text) missing.push("`overview`");
        if (!saved.doc.suggestedCommit?.subject) missing.push("`suggestedCommit`");
      }
      const ignored = saved.ignoredCleanFiles ?? [];
      return {
        content:
          `Recorded ${saved.upserted?.length ?? 0} topic(s) across ${recorded.length} file(s) (${saved.doc.topics.length} total)` +
          (saved.doc.suggestedCommit?.subject ? ` | commit: "${saved.doc.suggestedCommit.subject}"` : "") +
          (missing.length ? `. Note: ${missing.join(" and ")} currently empty - include in this call.` : "") +
          (ignored.length ? ` Ignored clean/committed file(s): ${ignored.join(", ")}.` : ""),
      };
    };

    const threadsExecute = async (params: any) => {
      if (params.action === "list") {
        const state = await store.readReviewState({ cwd });
        const active = state.doc.threads.filter((t: any) => t.status !== "resolved");
        if (active.length === 0) return { content: "No open or active review threads." };
        const text = active
          .map((t: any) => {
            const loc = [t.filePath, t.lineRange].filter(Boolean).join(" ") || "General";
            const msgs = t.messages.map((m: any) => `  ${m.author} (${m.role}): ${m.body}`).join("\n");
            return `[${t.id}] (${t.status}) ${loc}\n${msgs}`;
          })
          .join("\n\n");
        return { content: text };
      }

      if (params.action === "resolve") {
        if (!params.threadId) throw new Error("`threadId` is required when action is 'resolve'.");
        const r = await store.updateReviewThreadStatus({ cwd, threadId: params.threadId, status: "resolved" });
        return { content: r.updated ? `Resolved thread ${params.threadId}.` : `Thread ${params.threadId} not found.` };
      }

      const replies = params.replies?.length
        ? params.replies
        : params.threadId && params.body
          ? [{ threadId: params.threadId, body: params.body, status: params.status }]
          : [];
      if (replies.length === 0) throw new Error("Provide `replies` (or `threadId` + `body`) when action is 'reply'.");
      const r = await store.replyToReviewThreads({ cwd, agentName: detect(undefined), replies });
      return { content: `Replied to ${r.updatedIds.length} review thread(s): ${r.updatedIds.join(", ")}.` };
    };

    await ctx.tool.transform((editor: any) => {
      editor.add({
        name: "herdr_review_record",
        description:
          "Record a high-level overview, logical multi-file Change Topics, and a suggested commit message in <git-dir>/herdr-review.json for the Herdr Review pane. Call after modifying or creating repository files.",
        input: RECORD_INPUT,
        options: { codemode: false },
        execute: recordExecute,
      });
      editor.add({
        name: "herdr_review_threads",
        description:
          "List open code-review threads submitted from the Herdr Review pane, or reply to them marking them addressed/resolved.",
        input: THREADS_INPUT,
        options: { codemode: false },
        execute: threadsExecute,
      });
    });

    await ctx.session.hook("prompt", async (event: any) => {
      const sessionID = event?.sessionID;
      if (!sessionID) return;
      try {
        await ctx.session.instructions.entry.put({ sessionID, key: KEY, value: SYSTEM });
      } catch {
        /* Phiên đã đóng: im lặng. */
      }
    });

    await ctx.tool.hook("execute.after", (event: any) => {
      try {
        if (!EDIT_TOOLS.has(String(event?.tool ?? ""))) return;
        const sessionID = String(event?.sessionID ?? "");
        const raw =
          (Array.isArray(event?.outputPaths) && event.outputPaths[0]) ||
          event?.input?.filePath ||
          event?.input?.path ||
          event?.input?.file ||
          "";
        if (!sessionID || !raw) return;
        const target = gitCtx.resolveTrackedGitTarget(String(raw), cwd);
        if (target) track(sessionID, target);
      } catch {
        /* Tracking lỗi thì thôi, guard idle vẫn tính từ store. */
      }
    });

    const controller = new AbortController();
    void (async () => {
      try {
        for await (const event of ctx.event.subscribe({ types: ["session.idle"], signal: controller.signal })) {
          try {
            const sessionID = String((event as any)?.data?.sessionID ?? "");
            const per = sessionID ? unattributed.get(sessionID) : undefined;
            if (!sessionID || !per || per.size === 0) continue;

            const byRepo = new Map<string, string[]>();
            for (const t of per.values()) {
              const list = byRepo.get(t.repoRoot) ?? [];
              list.push(t.filePath);
              byRepo.set(t.repoRoot, list);
            }

            const missingFiles: string[] = [];
            let missingMeta: string[] = [];
            for (const [repoRoot, files] of byRepo) {
              const state = await store.readReviewState({ cwd: repoRoot });
              const covered = new Set<string>();
              for (const t of state.doc.topics) for (const f of t.files) covered.add(String(f.filePath));
              missingFiles.push(...files.filter((f) => !covered.has(f)));
              if (!state.doc.overview?.text) missingMeta.push("`overview`");
              if (!state.doc.suggestedCommit?.subject) missingMeta.push("`suggestedCommit`");
            }
            missingMeta = [...new Set(missingMeta)];

            if (missingFiles.length === 0 && missingMeta.length === 0) {
              per.clear();
              continue;
            }

            const hash = `${[...byRepo.keys()].join(",")}\0${missingFiles.join(",")}\0${missingMeta.join(",")}`;
            if (remindedFor.get(sessionID) === hash) continue;
            remindedFor.set(sessionID, hash);
            per.clear();

            const filesText = missingFiles.length
              ? `Bạn vừa sửa các file chưa ghi topic trong Herdr Review: ${missingFiles.join(", ")}. Gọi herdr_review_record để gom chúng thành topics theo ý đồ${missingMeta.length ? `, kèm ${missingMeta.join(" và ")}` : ""}.`
              : `Herdr Review còn thiếu ${missingMeta.join(" và ")} cho các thay đổi chưa commit. Gọi herdr_review_record để bổ sung.`;
            await ctx.session.prompt({
              sessionID,
              text: `[herdr-review] ${filesText} Sau đó kết thúc ngắn gọn.`,
            });
          } catch {
            /* Nhắc lỗi thì thôi, không làm hỏng session. */
          }
        }
      } catch {
        /* Stream đóng khi unload. */
      }
    })();

    return () => controller.abort();
  },
};
