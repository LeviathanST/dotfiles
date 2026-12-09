// Notifications off: the app opens this mod for every toast and it closes
// itself at once. Point the layout root's "toast" back at "pixel-toast" to
// turn them on again.
import { View, div } from "gpui-kit";
import { props, closeOverlay, checking } from "herdr";

export default class QuietToast extends View {
  init(_props, cx) {
    const overlay = props()?.overlay;
    if (checking() || !overlay) return;
    // One frame later: closing inside init can race the overlay's own setup.
    cx.spawn(async (cx) => {
      await cx.sleep(16);
      closeOverlay(overlay);
    });
  }

  render() {
    return div().size(0);
  }
}
