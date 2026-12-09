// Pixel toast: the card fills in a wave, then a snake of 8px pixels runs the
// frame and eats food. Replaces the shipped toast: set the layout root's
// "toast" to "pixel-toast". Square corners: a mod cannot clip a chamfer.
import { View, div } from "gpui-kit";
import { h_flex, v_flex } from "gpui-base";
import { props, closeOverlay, run, theme, settings, checking } from "herdr";

const LEVEL = { error: "blocked", warning: "working", success: "done", info: "accent" };
const CELL = 24;       // grid tile
const PX = 8;          // frame pixel
const TICK = 50;       // ms per frame
const PIXEL_AT = 620;  // the frame starts once the grid has filled

export default class PixelToast extends View {
  init(_props, cx) {
    // Agent events carry the jump action. Mute only those: an update or a
    // failure still has to reach the person.
    const first = props() ?? {};
    if (first.action?.name === "agent.focus") {
      this.muted = true;
      if (!checking() && first.overlay) {
        cx.spawn(async (cx) => {
          await cx.sleep(16);
          closeOverlay(first.overlay);
        });
      }
      return;
    }
    this.w = 432;
    this.h = 96;
    this.t = 0;
    this.head = 0;
    this.tail = 5 + Math.floor(Math.random() * 6);
    this.food = this.tail + 6;
    cx.timer.every(TICK, (cx) => {
      this.t += TICK;
      if (this.t >= PIXEL_AT) this.advance();
      cx.notify();
    });
  }

  // Contiguous 8px pixels around the edge, the last one flush with each corner.
  ring(w, h) {
    const axis = (len) => {
      const n = Math.max(1, Math.round(len / PX));
      const step = len / n;
      return Array.from({ length: n }, (_, i) => (i === n - 1 ? len - PX : Math.round(i * step)));
    };
    const xs = axis(w), ys = axis(h);
    const pts = [];
    for (const x of xs) pts.push([x, 0]);
    for (const y of ys.slice(1, -1)) pts.push([w - PX, y]);
    for (const x of xs.slice().reverse()) pts.push([x, h - PX]);
    for (const y of ys.slice(1, -1).reverse()) pts.push([0, y]);
    return pts.filter(([x, y]) => !((x === 0 || x === w - PX) && (y === 0 || y === h - PX)));
  }

  // The head walks one pixel per frame; the food moves when it arrives.
  advance() {
    this.head += 1;
    if (this.head === this.food) this.food = this.head + this.tail + 2 + Math.floor(Math.random() * 18);
  }


  render() {
    if (this.muted) return div().size(0);
    const t = theme();
    const p = props() ?? {};
    const level = t[LEVEL[p.level] ?? "accent"];
    const cols = Math.max(3, Math.round(this.w / CELL));
    const rows = Math.max(2, Math.round(this.h / CELL));
    const ring = this.ring(this.w, this.h);
    const n = ring.length;
    const head = n ? this.head % n : 0;
    const food = n ? this.food % n : 0;
    const started = this.t >= PIXEL_AT;

    const tiles = started
      ? div().absolute().left(0).top(0).right(0).bottom(0).bg(t.popover)
      : v_flex().size_full().children(
          Array.from({ length: rows }, (_, r) =>
            h_flex().children(
              Array.from({ length: cols }, (_, c) =>
                div().w(CELL).h(CELL).flex_none().bg(t.popover).opacity(c * 10 + r * 18 <= this.t ? 1 : 0),
              ),
            ),
          ),
        );

    const pixels = div().absolute().left(0).top(0).right(0).bottom(0).children(
      ring.map(([x, y], i) => {
        // Unwrapped head against a wrapped index is what broke the body.
        const span = n ? (head - i + n) % n : n;
        const on = started && span < this.tail;
        return div().absolute().left(x).top(y).w(PX).h(PX).bg(level).opacity(on ? 1 : 0.14);
      }),
    );

    const foodPixel = div()
      .absolute()
      .left(ring[food]?.[0] ?? 0)
      .top(ring[food]?.[1] ?? 0)
      .w(PX)
      .h(PX)
      .bg("#ff9e64")
      .opacity(started ? 1 : 0);

    return v_flex()
      .id("pixel-toast")
      .relative()
      .w_full()
      .when(p.fitHeight, (el) => el.min_h(70).flex_none().py(12))
      .when(!p.fitHeight, (el) => el.size_full().justify_center())
      .overflow_hidden()
      .cursor_pointer()
      .on_size_change((size, cx) => {
        // on_size_change reports window pixels; everything here is logical.
        const zoom = settings().zoom || 1;
        const w = size.width / zoom, h = size.height / zoom;
        if (w > CELL && Math.abs(w - this.w) > 1) { this.w = w; cx.notify(); }
        if (h > CELL && Math.abs(h - this.h) > 1) { this.h = h; cx.notify(); }
      })
      .on_click(() => {
        if (p.action?.name) run(p.action.name, p.action.args ?? {});
        closeOverlay(p.overlay);
      })
      .child(tiles)
      .child(pixels)
      .child(foodPixel)
      .child(
        h_flex()
          .relative()
          .w_full()
          .px(18)
          .gap(14)
          .items_center()
          .opacity(started ? 1 : 0)
          .child(
            h_flex()
              .size(14)
              .flex_none()
              .items_center()
              .justify_center()
              .border_2()
              .border_color(level)
              .child(div().size(4).bg(level)),
          )
          .child(
            v_flex()
              .flex_1()
              .min_w(0)
              .child(
                div()
                  .when(!p.fitHeight, (el) => el.truncate())
                  .text_size(15)
                  .font_semibold()
                  .text_color(t.foreground)
                  .child(p.title ?? ""),
              )
              .when(Boolean(p.body), (el) =>
                el.child(
                  div()
                    .when(!p.fitHeight, (d) => d.truncate())
                    .mt(3)
                    .text_size(13)
                    .text_color(t.muted)
                    .child(p.fitHeight ? String(p.body) : String(p.body).split("\n", 1)[0]),
                ),
              ),
          )
          .when(Boolean(p.action), (el) => el.child(div().flex_none().text_size(14).text_color(t.dim).child("↵"))),
      );
  }
}
