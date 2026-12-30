import QtQuick
import Quickshell.Services.Notifications

// Một popup thông báo: cùng style với mako cũ, thêm viền chạy ngắn dần
// theo thời gian hiển thị.
Rectangle {
    id: card

    required property var modelData

    readonly property var notif: modelData

    // expireTimeout của Quickshell tính bằng mili giây (notify-send -t 4000
    // cho ra 4000); <= 0 nghĩa là app không đặt hoặc đặt 0, dùng mặc định 6s.
    readonly property int displayMs: notif.expireTimeout > 0
        ? Math.round(notif.expireTimeout)
        : 6000

    property real progress: 1

    width: 508
    height: col.implicitHeight + 28
    color: "#000000"
    border.width: 2
    border.color: "#4A4A4A"

    // Viền sáng còn lại rút dần theo perimeter, bắt đầu từ góc trên trái.
    readonly property int bw: 2
    readonly property real perimeter: 2 * (width + height)
    readonly property real remaining: perimeter * progress
    readonly property real segTop: Math.min(remaining, width)
    readonly property real segRight: Math.min(Math.max(remaining - width, 0), height)
    readonly property real segBottom: Math.min(Math.max(remaining - width - height, 0), width)
    readonly property real segLeft: Math.min(Math.max(remaining - width - height - width, 0), height)

    Column {
        id: col
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: 14 }
        spacing: 6

        Text {
            width: parent.width
            text: card.notif.summary ?? ""
            textFormat: Text.PlainText
            wrapMode: Text.WordWrap
            color: "#F0F0F0"
            font.family: "Maple Mono Normal NF CN"
            font.pixelSize: 16
            font.bold: true
        }

        Text {
            width: parent.width
            visible: (card.notif.body ?? "") !== ""
            text: card.notif.body ?? ""
            textFormat: Text.PlainText
            wrapMode: Text.WordWrap
            color: "#D0D0D0"
            font.family: "Maple Mono Normal NF CN"
            font.pixelSize: 16
        }
    }

    // Viền sáng nằm trên viền nền xám mờ.
    Rectangle { x: 0; y: 0; width: card.segTop; height: card.bw; color: "#BFBFBF" }
    Rectangle { x: card.width - card.bw; y: 0; width: card.bw; height: card.segRight; color: "#BFBFBF" }
    Rectangle { x: card.width - card.segBottom; y: card.height - card.bw; width: card.segBottom; height: card.bw; color: "#BFBFBF" }
    Rectangle { x: 0; y: card.height - card.segLeft; width: card.bw; height: card.segLeft; color: "#BFBFBF" }

    NumberAnimation {
        target: card
        property: "progress"
        from: 1
        to: 0
        duration: card.displayMs
        running: true
        onFinished: card.notif.expire()
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: function (mouse) {
            if (mouse.button === Qt.RightButton) {
                card.notif.dismiss()
                return
            }
            var acts = card.notif.actions
            var def = null
            for (var i = 0; i < acts.length; i++) {
                if (acts[i].identifier === "default") { def = acts[i]; break }
            }
            if (def !== null) {
                // Quickshell tự dọn notification không resident sau khi action chạy;
                // gọi dismiss() ngay sau invoke() sẽ lỗi "close destroyed notification".
                def.invoke()
            } else {
                card.notif.dismiss()
            }
        }
    }
}
