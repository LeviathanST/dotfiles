import QtQuick
import Quickshell
import Quickshell.Wayland

import "format.js" as Fmt

// A glass panel that pours out of the right screen edge.
//
// Blur comes from ext-background-effect-v1 with the blur region bound to the
// card, so it tracks the animation exactly. The surface stays a fixed size:
// resizing a layer surface every frame round-trips through the compositor and
// stutters.
//
// The card floats 12px off the edge so all four corners read as a panel, the
// way Apple's glass does. Motion is a spring with slight overshoot plus a
// corner-radius unroll, so it looks poured rather than pushed.
PanelWindow {
    id: root

    property var palette: ({})
    property int panelWidth: 560
    property int panelHeight: 560
    property bool shown: false
    property bool mounted: false

    // corner radius: round while travelling, tight at rest
    property int edgeRadius: 56
    property int restRadius: 18

    // gap from the screen border; 0 makes it flush
    property int inset: 12

    property int settleMs: 520

    // glass tint; the frost behind comes from the compositor
    property real glassAlpha: 0.42

    signal requestClose()

    default property alias contentData: slot.data

    visible: mounted
    focusable: true
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"

    implicitWidth: panelWidth
    implicitHeight: panelHeight

    anchors {
        top: true
        right: true
    }

    margins {
        right: inset
        top: screen ? Math.max(0, Math.round((screen.height - panelHeight) / 2)) : 0
    }

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "qs:dashboard"

    // 0 = retracted past the edge, 1 = settled. Overshoot is intentional.
    property real p: shown ? 1 : 0
    Behavior on p {
        SpringAnimation {
            spring: 3.4
            damping: 0.42
            epsilon: 0.0008
        }
    }

    readonly property real settled: Math.max(0, Math.min(1, p))
    readonly property real eased: Math.min(1.02, Math.max(0, p))

    Item {
        id: stage
        anchors.fill: parent
        clip: true

        Rectangle {
            id: card

            width: stage.width
            height: stage.height * (0.96 + 0.04 * root.eased)
            y: (stage.height - height) / 2
            x: stage.width * (1 - root.p)

            radius: root.restRadius
                + (root.edgeRadius - root.restRadius) * (1 - root.settled)

            color: Fmt.glass(root.palette.base ?? "#1e1e2e", root.glassAlpha)
            border.width: 1
            border.color: Fmt.glass(root.palette.text ?? "#c6d0f5", 0.14)
            clip: true

            // sheen: glass catches light along its top edge, clipped to the
            // same rounded shape so it cannot spill past the corners
            Rectangle {
                anchors.fill: parent
                radius: parent.radius
                gradient: Gradient {
                    orientation: Gradient.Vertical
                    GradientStop {
                        position: 0.0
                        color: Fmt.glass(root.palette.text ?? "#c6d0f5", 0.055)
                    }
                    GradientStop { position: 0.35; color: "transparent" }
                }
            }

            // depth on the leading edge; the surface clips anything outside
            Rectangle {
                anchors { left: parent.left; top: parent.top; bottom: parent.bottom }
                width: 22
                color: "transparent"
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: "#26000000" }
                    GradientStop { position: 1.0; color: "transparent" }
                }
            }

            // fixed-size slot, so text never reflows while the card moves
            Item {
                id: slot
                width: root.panelWidth
                height: root.panelHeight
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
            }
        }
    }

    // blur exactly where the card is, updated every frame - but only once the
    // panel is actually running. Binding it at map time makes the compositor
    // blur the whole surface for a frame, which reads as a flash.
    Region {
        id: blurRegion
        item: card
    }

    BackgroundEffect.blurRegion: root.shown ? blurRegion : null
}
