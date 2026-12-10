// Jump to the next agent that needs you: blocked, or done while you weren't
// looking. Bound to alt-n in keys.json's global section: a mod:<name> section
// only applies while that mod has the keyboard, and this mod has no view.
// It sits in the layout's bottom spacer so a copy exists to receive the key;
// without that dock the key has nothing to reach.
import { View, div } from "gpui-kit";
import { agents, focused, run, nextCommand, notify } from "herdr";

const NEEDS_YOU = ["blocked", "done"];

// Walk the order the agents list shows, starting after the shown agent.
// Never returns the shown agent itself: refocusing it looks like a dead key.
// Each status is a pass over the whole list, so a blocked agent anywhere wins
// over a done agent closer to the person.
function nearest(status, step) {
  const all = agents();
  if (!all.length) return null;
  const current = focused()?.agent;
  const from = all.findIndex((a) => a.address === current);
  for (let i = 1; i <= all.length; i++) {
    const index = (((from + step * i) % all.length) + all.length) % all.length;
    const agent = all[index];
    if (agent.address === current) continue;
    if (agent.status === status) return agent;
  }
  return null;
}

function target(step) {
  for (const status of NEEDS_YOU) {
    const agent = nearest(status, step);
    if (agent) return agent;
  }
  return null;
}

export default class Attention extends View {
  init(_props, cx) {
    cx.spawn(async (cx) => {
      for (;;) {
        const command = await nextCommand();
        const agent = target(command === "prev" ? -1 : 1);
        if (agent) run("agent.focus", { terminal: agent.address });
        else notify({ title: "No agent needs you", body: "Blocked and finished agents show up here.", timeout: 2000 });
        cx.notify();
      }
    });
  }

  render() {
    return div().size(0);
  }
}
