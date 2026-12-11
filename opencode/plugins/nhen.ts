import { readFileSync } from "node:fs";
import { homedir } from "node:os";
import { join } from "node:path";

/**
 * Nhắc agent về block mà chính phiên này đã nhận, mỗi lượt gửi.
 *
 * Không phải cứ có block đang chạy là nhắc: block bấm trên điện thoại là chủ ý
 * của người dùng, không đẩy vào phiên nào. Chỉ phiên đã gọi `nhen_start` mới có
 * tên trong `sessions.json`, và chỉ phiên đó được nhắc.
 *
 * Skill chỉ là một dòng trong danh sách, model có thể không mở. Hook này đặt
 * thẳng block và các bước của nó vào context của phiên, để agent có ngữ cảnh mà
 * làm tiếp. Không có gì thì gỡ khối đó.
 *
 * Token đọc từ `~/.secrets/nhen.json`, cùng file mà MCP và panel dùng. Xem
 * `docs/specs/requirements.md` AGENT-5 và AGENT-7.
 */

const SECRETS = process.env.NHEN_SECRETS ?? join(homedir(), ".secrets", "nhen.json");
const STATE = process.env.NHEN_DATA ?? join(homedir(), ".local", "share", "nhen");
const BINDINGS = join(STATE, "sessions.json");
const KEY = "nhen";
const TTL = 20_000;

/* Luôn có một dòng, kể cả khi rỗng: người dùng thấy được hook đang sống, và
   agent biết Nhen có mặt mà không đoán. */
const EMPTY =
  "Nhen: phiên này chưa nhận block nào. Nếu người dùng đang bắt đầu một việc, hỏi họ có muốn đặt block không; nếu không, để yên.";

let cachedAt = 0;
let cachedFor = "";
let cached: string | null = null;

function config(): { base: string; token: string } | null {
  try {
    const parsed = JSON.parse(readFileSync(SECRETS, "utf8"));
    if (!parsed?.url || !parsed?.token) return null;
    return { base: String(parsed.url).replace(/\/+$/, ""), token: String(parsed.token) };
  } catch {
    return null;
  }
}

/** Block mà phiên này đã nhận, hoặc null. */
function boundBlock(sessionID: string): string | null {
  try {
    const all = JSON.parse(readFileSync(BINDINGS, "utf8")) as Record<string, { blockId?: string }>;
    return all?.[sessionID]?.blockId ?? null;
  } catch {
    return null;
  }
}

type Check = { body: string; done: boolean };

/** Nhiều dòng khi block có bước, một dòng khi không, null khi không còn là block đang chạy. */
async function reminder(wanted: string): Promise<string | null> {
  const now = Date.now();
  if (wanted === cachedFor && now - cachedAt < TTL) return cached;

  const cfg = config();
  if (!cfg) {
    cachedAt = now;
    cachedFor = wanted;
    cached = null;
    return null;
  }

  try {
    const res = await fetch(`${cfg.base}/api/panel`, {
      headers: { Authorization: `Bearer ${cfg.token}` },
      signal: AbortSignal.timeout(1500),
    });
    if (!res.ok) throw new Error(String(res.status));

    const panel = (await res.json()) as {
      running?: { id: string; title: string; durationMin?: number | null; checks?: Check[] } | null;
    };

    const running = panel.running;
    if (!running || running.id !== wanted) {
      cached = null;
    } else {
      const head = running.durationMin
        ? `Nhen: phiên này đang làm block "${running.title}", hẹn ${running.durationMin} phút.`
        : `Nhen: phiên này đang làm block "${running.title}".`;

      const checks = running.checks ?? [];
      if (!checks.length) {
        cached = `${head} Gọi nhen_block để xem chi tiết.`;
      } else {
        const list = checks
          .map((c, i) => `${i + 1}. ${c.done ? "[x]" : "[ ]"} ${c.body}`)
          .join("\n");
        cached =
          `${head}\nBước:\n${list}\n` +
          `Xong bước nào thì tick bằng nhen_tick (blockId "${running.id}", step <số>). ` +
          `Gọi nhen_block khi cần chi tiết.`;
      }
    }
  } catch {
    /* Máy chủ tắt thì thôi, không làm hỏng lượt gửi. */
    cached = null;
  }

  cachedAt = now;
  cachedFor = wanted;
  return cached;
}

export default {
  id: "nhen.reminder",
  server: async () => ({}),
  setup(ctx: any) {
    ctx.session.hook("prompt", async (event: any) => {
      const sessionID = event?.sessionID;
      if (!sessionID) return;

      try {
        const wanted = boundBlock(sessionID);
        const value = (wanted ? await reminder(wanted) : null) ?? EMPTY;
        await ctx.session.instructions.entry.put({ sessionID, key: KEY, value });
      } catch {
        /* Thiếu máy chủ hoặc phiên đã đóng: im lặng. */
      }
    });
  },
};
