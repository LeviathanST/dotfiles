import { View, div } from "gpui-kit";
import { h_flex } from "gpui-base";
import { exec, theme, window, checking } from "herdr";

// fcitx5 keeps no file and sends no signal when the input method changes: the
// current one is a D-Bus method, org.fcitx.Fcitx.Controller1.CurrentInputMethod.
// `fcitx5-remote -n` names it, `fcitx5-remote` alone prints the state
// (0 not running, 1 inactive, 2 active). Poll both, and repaint only on change:
// every notify() redraws the whole window.
const LABELS = { unikey: "VN", "keyboard-us": "EN" };
const POLL_MS = 1000;

export default class InputMode extends View {
  init(_props, cx) {
    this.im = null;      // input method name, null when fcitx5 can't be asked
    this.state = 0;      // 0 not running, 1 inactive, 2 active
    this.busy = false;
    this.poll(cx);
    cx.timer.every(POLL_MS, (cx) => this.poll(cx));
  }

  poll(cx) {
    if (this.busy || checking() || window()?.visible === false) return;
    this.busy = true;
    cx.spawn(async (cx) => {
      try {
        const [name, state] = await Promise.all([
          exec("fcitx5-remote", ["-n"]),
          exec("fcitx5-remote", []),
        ]);
        this.apply(name.stdout.trim() || null, Number.parseInt(state.stdout.trim(), 10), cx);
      } catch {
        this.apply(null, 0, cx);
      }
      this.busy = false;
    });
  }

  apply(im, state, cx) {
    const next = Number.isNaN(state) ? 0 : state;
    if (im === this.im && next === this.state) return;
    this.im = im;
    this.state = next;
    cx.notify();
  }

  // Inactive means keystrokes pass straight through, whatever input method was
  // last selected: that is plain English on this machine's unikey setup.
  label() {
    if (this.im === null) return "–";
    if (this.state !== 2) return "EN";
    return LABELS[this.im] ?? this.im.toUpperCase();
  }

  render() {
    const t = theme();
    const text = this.label();
    const on = text === "VN";
    const off = text === "EN";
    const detail = this.im === null
      ? "fcitx5 is not answering (is it running?)"
      : `${this.im} · state ${this.state}`;
    return h_flex().id("ime").size_full().items_center().justify_end().pr(12)
      .child(div().id("ime-chip").h(20).px(7).rounded(5).flex().items_center().justify_center()
        .text_size(11).font_semibold()
        .bg(on ? t.accent : t.raised)
        .text_color(on ? t.accent_foreground : off ? t.muted : t.dim)
        .accessibility_label(`Input mode ${text}`)
        .tooltip(detail)
        .child(text));
  }
}
