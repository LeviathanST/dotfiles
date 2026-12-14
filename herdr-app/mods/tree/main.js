// Sidebar `tree`: every space as a root row, its agents as one level of children.
// Replaces the spaces and agents panels with a single list. Spec: docs/sidebar.md
import { View, div } from "gpui-kit";
import { h_flex, v_flex, ScrollHandle } from "gpui-base";
import { agents, spaces, focused, run, shared, setShared, setAgentOrder, theme, nextCommand } from "herdr";

const KEY = "tree.collapsed";

const folded = () => shared(KEY) ?? [];

function toggle(id) {
  const list = folded();
  setShared(KEY, list.includes(id) ? list.filter((x) => x !== id) : [...list, id]);
}

// AC-15: the j/k keys walk the rows. A space without agents is a row of its
// own, so it is a stop; a space with agents keeps them as stops (AC-11).
function stops() {
  const all = agents();
  const out = [];
  for (const space of spaces()) {
    const kids = all.filter((a) => a.space === space.id);
    if (kids.length) kids.forEach((a) => out.push({ agent: a.address, space: space.id }));
    else out.push({ space: space.id });
  }
  return out;
}

// Move one stop from where the person is. An agent row takes the focus; a space
// row shows that space. The position is a row of the shown space: its agent only
// when that agent really belongs to it, else its space row (AC-15, AC-16).
function step(dir) {
  const rows = stops();
  if (rows.length < 2) return;
  const here = focused();
  const inShown = (r) => r && r.space === here?.space;
  // AC-16: focused().agent names the first agent in the list even when the shown
  // tab has none, so it may not anchor. Use it only inside the shown space.
  const ownAgent = rows.findIndex((r) => r.agent && r.agent === here?.agent && inShown(r));
  const ownSpace = rows.findIndex((r) => r.space && r.space === here?.space && !r.agent);
  const firstOfShown = rows.findIndex(inShown);
  let from = ownAgent >= 0 ? ownAgent : ownSpace >= 0 ? ownSpace : firstOfShown;
  // Nothing of the shown space is a stop: step from just outside it.
  if (from < 0) from = dir > 0 ? -1 : rows.length;
  const row = rows[(((from + dir) % rows.length) + rows.length) % rows.length];
  if (row.agent) run("agent.focus", { terminal: row.agent });
  else run("space.select", { id: row.space });
}

// The row's colour is the agent's status: red, yellow, green, grey. AC-8.
function statusColor(t, status) {
  if (status === "blocked") return t.blocked;
  if (status === "working") return t.working;
  if (status === "done") return t.done;
  return t.idle;
}

// A row is named after its tab, like the tab bar. A tab nobody named shows its
// number. A program's status glyph is not a name, so drop leading marks. AC-7.
function label(a) {
  if (a.tab_name) return a.tab_name;
  const name = a.pane_name || a.title || a.app || a.address;
  return name.replace(/^[^\p{L}\p{N}~/]+/u, "").trim() || a.address;
}

export default class Tree extends View {
  init(_props, cx) {
    this.scroll = ScrollHandle.new();
    // AC-15: layout `mine` routes ctrl-shift-j/k here (keys.json, layout:mine),
    // because agent.next/prev cannot stop on a space with no agents.
    cx.spawn(async (cx) => {
      for (;;) {
        const command = await nextCommand();
        step(command === "prev" ? -1 : 1);
        cx.notify();
      }
    });
  }

  render() {
    const t = theme();
    const closed = new Set(folded());
    const all = agents();
    const here = focused();
    const activeSpace = here?.space ?? spaces().find((s) => s.active)?.id ?? null;
    const tabAgents = all.filter((a) => a.tab === here?.tab);
    // When the shown tab has no agent, focused().agent still names one from the
    // space (or the first in order). Do not let that row claim to be current;
    // the space row marks where the person is instead. AC-16.
    const shown = tabAgents.some((a) => a.address === here?.agent) ? here.agent : null;
    const spaceShown = !tabAgents.length;
    const rows = [];
    const order = [];

    for (const space of spaces()) {
      const kids = all.filter((a) => a.space === space.id);
      const open = kids.length > 0 && !closed.has(space.id);

      // AC-11: every project joins the order, folded or not, so the agent keys
      // walk workspace after workspace and only wrap at the very end.
      for (const a of kids) order.push(a.address);

      // AC-2, AC-3, AC-10: name and marker; clicking the name selects the space.
      rows.push(
        h_flex()
          .id(`tree-space-${space.id}`)
          .h(26)
          .flex_none()
          .items_center()
          .gap(6)
          .px(6)
          .rounded(7)
          .text_size(12.5)
          .text_color(t.muted)
          .when(space.id === activeSpace && spaceShown, (el) => el.bg(t.selected))
          .hover((s) => s.bg(t.hover))
          .cursor_pointer()
          .on_click(() => run("space.select", { id: space.id }))
          .when(kids.length > 0, (el) =>
            el.child(
              div()
                .id(`tree-toggle-${space.id}`)
                .w(18)
                .flex_none()
                .text_color(t.dim)
                .cursor_pointer()
                .on_mouse_down("left", (_e, cx) => cx.stop_propagation())
                .on_click(() => toggle(space.id))
                .child(open ? "[-]" : "[+]"),
            ),
          )
          .child(div().flex_1().min_w(0).truncate().child(space.name)),
      );

      // AC-5: a folded space hides its agents. AC-7, AC-9: one level, focus on click.
      if (!open) continue;
      kids.forEach((a, i) => {
        const last = i === kids.length - 1;
        rows.push(
          h_flex()
            .id(`tree-agent-${a.address}`)
            .relative()
            .h(24)
            .flex_none()
            .items_center()
            .pl(30)
            .pr(6)
            .rounded(7)
            .text_size(12.5)
            .text_color(statusColor(t, a.status))
            .when(a.address === shown, (el) => el.bg(t.selected))
            .hover((s) => s.bg(t.hover))
            .cursor_pointer()
            .on_click(() => run("agent.focus", { terminal: a.address }))
            // branch guides: a stem down, and an elbow into the last child
            .child(div().absolute().left(14).top(0).w(2).h(last ? 12 : 24).bg(t.border))
            .when(last, (el) => el.child(div().absolute().left(14).top(11).w(9).h(2).bg(t.border)))
            .child(div().flex_1().min_w(0).truncate().child(label(a))),
        );
      });
    }

    // AC-11: agent keys follow the rows in this order.
    setAgentOrder(order);

    // AC-13: the tree scrolls when it is taller than the sidebar.
    return v_flex()
      .size_full()
      .min_h(0)
      .child(
        v_flex()
          .id("tree-scroll")
          .flex_1()
          .min_h(0)
          .px(6)
          .py(4)
          .gap(1)
          .overflow_y_scrollbar()
          .mode("hover")
          .track_scroll(this.scroll)
          .children(rows),
      );
  }
}
