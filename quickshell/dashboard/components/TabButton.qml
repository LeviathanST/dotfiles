import QtQuick
import QtQuick.Layouts
import "format.js" as Fmt

// Tab in the opencode nav idiom: bracketed index and label, active state
// carried by a filled background rather than an underline.
Rectangle {
    id: tab

    property var palette: ({})
    property int index: 0
    property string label: ""
    property bool active: false

    signal clicked()

    implicitWidth: row.implicitWidth + 14
    implicitHeight: 22
    radius: 3
    color: tab.active
        ? Fmt.glass(tab.palette.accent ?? "#6b8fff", 0.16)
        : "transparent"

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 5

        Text {
            text: "[" + tab.index + "]"
            color: tab.active
                ? (tab.palette.accent ?? "#6b8fff")
                : (tab.palette.overlay ?? "#68686f")
            font.family: "Maple Mono Normal NF CN"
            font.pixelSize: 11
        }

        Text {
            text: tab.label
            color: tab.active
                ? (tab.palette.text ?? "#ffffff")
                : (tab.palette.subtext ?? "#a1a1a6")
            font.family: "Maple Mono Normal NF CN"
            font.pixelSize: 11
            font.bold: tab.active
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: tab.clicked()
    }
}
