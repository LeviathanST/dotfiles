// Notification daemon cho Hyprland: thay mako, vẽ popup giữa phía trên màn hình.
// Viền popup rút ngắn dần theo thời gian hiển thị.

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.Notifications
import Quickshell.Wayland

import "components"

ShellRoot {
    id: root

    NotificationServer {
        id: server

        actionsSupported: true
        bodySupported: true
        keepOnReload: false

        onNotification: function (notification) {
            notification.tracked = true
        }
    }

    Variants {
        model: Quickshell.screens

        delegate: PanelWindow {
            id: win
            required property var modelData

            screen: modelData

            // So theo tên: wrapper QObject trả về từ monitorFor() không so
            // bằng === với focusedMonitor được.
            readonly property bool onFocusedScreen: {
                const fm = Hyprland.focusedMonitor
                const mon = Hyprland.monitorFor(modelData)
                return fm !== null && mon !== null && mon.name === fm.name
            }

            visible: server.trackedNotifications.values.length > 0 && onFocusedScreen
            color: "transparent"

            implicitWidth: modelData.width
            implicitHeight: 12 + column.implicitHeight + 12

            anchors {
                top: true
                left: true
            }

            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "qs:notifications"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

            Item {
                anchors.fill: parent

                Column {
                    id: column
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 12
                    spacing: 14

                    Repeater {
                        model: server.trackedNotifications
                        delegate: Toast {}
                    }
                }
            }
        }
    }
}
