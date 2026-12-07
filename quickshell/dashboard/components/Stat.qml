import QtQuick
import QtQuick.Layouts
import "format.js" as Fmt

// One measured value on a flat row: label left, figure right, thin bar under.
// No card, no fill - the panel background is the only surface, rows are
// separated by hairlines.
ColumnLayout {
    id: stat

    property var palette: ({})
    property string label: ""
    property string value: ""
    property string detail: ""
    property real frac: -1          // < 0 hides the bar
    property int valueSize: 12
    property color accent: (palette && palette.accent) ? palette.accent : "#6b8fff"
    property color valueColor: palette.text ?? "#ffffff"
    property color detailColor: palette.overlay ?? "#68686f"

    spacing: 7

    RowLayout {
        Layout.fillWidth: true
        spacing: 10

        Text {
            text: stat.label
            color: stat.palette.subtext ?? "#a1a1a6"
            font.family: "Maple Mono Normal NF CN"
            font.pixelSize: 11
            elide: Text.ElideMiddle
            Layout.fillWidth: true
        }

        Text {
            text: stat.value
            color: stat.valueColor
            font.family: "Maple Mono Normal NF CN"
            font.pixelSize: stat.valueSize
            font.bold: true
        }

        Text {
            text: stat.detail
            visible: text !== ""
            color: stat.detailColor
            font.family: "Maple Mono Normal NF CN"
            font.pixelSize: 11
        }
    }

    Rectangle {
        Layout.fillWidth: true
        visible: stat.frac >= 0
        height: 3
        color: "transparent"

        Rectangle {
            x: 0
            y: 0
            height: parent.height
            width: parent.width * Fmt.clamp01(stat.frac)
            color: stat.accent
            Behavior on width { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
        }
    }
}
