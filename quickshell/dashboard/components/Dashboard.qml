import QtQuick
import QtQuick.Layouts
import Quickshell

import "format.js" as Fmt

// Square dashboard. Flat: no cards, no rules. Separation is carried by spacing
// and type hierarchy alone, in opencode's bracketed-index idiom.
Item {
    id: dash

    property var palette: ({})
    property var sys: ({})
    property var dsk: ({ "disks": [], "growth": [], "snapshots": 0, "last": "" })
    property int tab: 0

    signal tabRequested(int index)
    signal closeRequested()

    focus: true

    Keys.onPressed: function (e) {
        if (e.key === Qt.Key_Escape) {
            dash.closeRequested()
            e.accepted = true
        } else if (e.key === Qt.Key_Tab) {
            dash.tabRequested((dash.tab + 1) % 2)
            e.accepted = true
        } else if (e.key === Qt.Key_1) {
            dash.tabRequested(0)
            e.accepted = true
        } else if (e.key === Qt.Key_2) {
            dash.tabRequested(1)
            e.accepted = true
        }
    }

    SystemClock {
        id: clock
        precision: SystemClock.Seconds
    }

    readonly property string mono: "Maple Mono Normal NF CN"
    readonly property color cText: palette.text ?? "#ffffff"
    readonly property color cSub: palette.subtext ?? "#a1a1a6"
    readonly property color cMuted: palette.overlay ?? "#68686f"
    readonly property color cAccent: palette.accent ?? "#6b8fff"

    readonly property var bat: sys.battery !== undefined ? sys.battery : null
    readonly property bool charging: bat !== null && bat.in_charge === true
    readonly property color batColor: bat === null
        ? cMuted
        : (charging
            ? cAccent
            : (bat.pct <= 15 ? (palette.bad ?? "#ff453a") : cSub))

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 0

        // ---- header ----
        RowLayout {
            Layout.fillWidth: true
            Layout.bottomMargin: 18
            spacing: 8

            Rectangle {
                width: 9
                height: 9
                color: dash.cAccent
            }

            Text {
                text: "SYSTEM"
                color: dash.cText
                font.family: dash.mono
                font.pixelSize: 12
                font.bold: true
                font.letterSpacing: 1.2
                Layout.fillWidth: true
            }

            // battery
            RowLayout {
                visible: dash.bat !== null
                spacing: 7

                Item {
                    width: 23
                    height: 10

                    Rectangle {
                        width: 20
                        height: 10
                        radius: 2
                        color: "transparent"
                        border.width: 1
                        border.color: dash.batColor

                        Rectangle {
                            x: 2
                            y: 2
                            height: 6
                            radius: 1
                            width: Math.max(0, 16 * Fmt.clamp01((dash.bat ? dash.bat.pct : 0) / 100))
                            color: dash.batColor
                        }
                    }

                    Rectangle {
                        x: 21
                        y: 3
                        width: 2
                        height: 4
                        radius: 1
                        color: dash.batColor
                    }
                }

                Text {
                    text: (dash.bat ? dash.bat.pct : 0) + "%"
                        + (dash.bat && !dash.bat.ac
                            ? "  " + Fmt.hremain(dash.bat.remain) : "")
                    color: dash.batColor
                    font.family: dash.mono
                    font.pixelSize: 11
                }
            }

            Text {
                text: Qt.formatDateTime(clock.date, "HH:mm:ss")
                color: dash.cSub
                font.family: dash.mono
                font.pixelSize: 12
                Layout.leftMargin: 6
            }
        }

        // ---- tabs ----
        RowLayout {
            Layout.fillWidth: true
            Layout.bottomMargin: 20
            spacing: 8

            TabButton {
                palette: dash.palette
                index: 1
                label: "STATS"
                active: dash.tab === 0
                onClicked: dash.tabRequested(0)
            }

            TabButton {
                palette: dash.palette
                index: 2
                label: "DISK"
                active: dash.tab === 1
                onClicked: dash.tabRequested(1)
            }

            Item { Layout.fillWidth: true }
        }

        // ---- pages ----
        StackLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            currentIndex: dash.tab

            // ------------------------------------------------ stats
            ColumnLayout {
                spacing: 18

                Stat {
                    Layout.fillWidth: true
                    palette: dash.palette
                    label: "CPU"
                    value: dash.sys.cpu !== undefined ? dash.sys.cpu.toFixed(1) + " %" : "—"
                    valueSize: 26
                    frac: (dash.sys.cpu ?? 0) / 100
                    accent: dash.cAccent
                    detail: dash.sys.load ? "load " + dash.sys.load.join("  ") : ""
                }

                Stat {
                    Layout.fillWidth: true
                    palette: dash.palette
                    label: "MEMORY"
                    value: Fmt.hbytes(dash.sys.mem ? dash.sys.mem.used : 0)
                    detail: dash.sys.mem ? "/ " + Fmt.hbytes(dash.sys.mem.total) : ""
                    frac: dash.sys.mem ? Fmt.ratio(dash.sys.mem.used, dash.sys.mem.total) : 0
                    accent: dash.palette.accent2 ?? dash.cAccent
                }

                Stat {
                    Layout.fillWidth: true
                    palette: dash.palette
                    label: "SWAP"
                    value: dash.sys.swap && dash.sys.swap.total > 0
                        ? Fmt.hbytes(dash.sys.swap.used) : "off"
                    detail: dash.sys.swap && dash.sys.swap.total > 0
                        ? "/ " + Fmt.hbytes(dash.sys.swap.total) : ""
                    frac: dash.sys.swap ? Fmt.ratio(dash.sys.swap.used, dash.sys.swap.total) : 0
                    accent: dash.cMuted
                }

                Stat {
                    Layout.fillWidth: true
                    palette: dash.palette
                    label: "GPU"
                    value: dash.sys.gpu ? dash.sys.gpu.util + " %" : "n/a"
                    detail: dash.sys.gpu
                        ? dash.sys.gpu.temp + "°C · " + dash.sys.gpu.memUsed + "/" + dash.sys.gpu.memTotal + "M"
                        : ""
                    frac: dash.sys.gpu ? Fmt.ratio(dash.sys.gpu.util, 100) : 0
                    accent: dash.palette.good ?? "#30d158"
                }

                Item { Layout.fillHeight: true }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 34

                    Repeater {
                        model: [
                            { k: "TEMP", v: dash.sys.thermal && dash.sys.thermal.temp !== null
                                    ? dash.sys.thermal.temp + "°C" : "—" },
                            { k: "UPTIME", v: Fmt.huptime(dash.sys.uptime) },
                            { k: "CORES", v: dash.sys.cores !== undefined ? "" + dash.sys.cores : "—" }
                        ]

                        delegate: ColumnLayout {
                            required property var modelData
                            spacing: 4

                            Text {
                                text: modelData.k
                                color: dash.cMuted
                                font.family: dash.mono
                                font.pixelSize: 10
                            }

                            Text {
                                text: modelData.v
                                color: dash.cText
                                font.family: dash.mono
                                font.pixelSize: 15
                                font.bold: true
                            }
                        }
                    }

                    Item { Layout.fillWidth: true }
                }
            }

            // ------------------------------------------------ disk
            ColumnLayout {
                spacing: 18

                Repeater {
                    model: dash.dsk.disks

                    delegate: Stat {
                        required property var modelData
                        Layout.fillWidth: true
                        palette: dash.palette
                        label: modelData.mnt
                        value: Fmt.hbytes(modelData.used)
                        detail: "/ " + Fmt.hbytes(modelData.size) + "  "
                            + Math.round(100 * Fmt.ratio(modelData.used, modelData.size)) + "%"
                        detailColor: Fmt.pressure(dash.palette, Fmt.ratio(modelData.used, modelData.size))
                        frac: Fmt.ratio(modelData.used, modelData.size)
                        accent: Fmt.pressure(dash.palette, Fmt.ratio(modelData.used, modelData.size))
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.topMargin: 4
                    spacing: 8

                    Text {
                        text: "GROWTH"
                        color: dash.cMuted
                        font.family: dash.mono
                        font.pixelSize: 10
                        font.letterSpacing: 1
                    }

                    Repeater {
                        model: dash.dsk.growth

                        delegate: RowLayout {
                            required property var modelData
                            Layout.fillWidth: true
                            spacing: 10

                            Text {
                                text: modelData.path
                                color: dash.cSub
                                font.family: dash.mono
                                font.pixelSize: 11
                                elide: Text.ElideMiddle
                                Layout.fillWidth: true
                            }

                            Text {
                                text: modelData.d
                                color: modelData.d.charAt(0) === "+"
                                    ? (dash.palette.bad ?? "#ff453a")
                                    : (dash.palette.good ?? "#30d158")
                                font.family: dash.mono
                                font.pixelSize: 11
                                font.bold: true
                            }
                        }
                    }

                    Text {
                        text: "no snapshot yet"
                        visible: dash.dsk.growth.length === 0
                        color: dash.cMuted
                        font.family: dash.mono
                        font.pixelSize: 11
                    }
                }

                Item { Layout.fillHeight: true }

                RowLayout {
                    Layout.fillWidth: true

                    Text {
                        text: "SNAPSHOTS  " + (dash.dsk.snapshots !== undefined ? dash.dsk.snapshots : 0)
                        color: dash.cMuted
                        font.family: dash.mono
                        font.pixelSize: 10
                        Layout.fillWidth: true
                    }

                    Text {
                        text: Fmt.stamp(dash.dsk.last)
                        color: dash.cMuted
                        font.family: dash.mono
                        font.pixelSize: 10
                    }
                }
            }
        }

        // ---- status bar ----
        RowLayout {
            Layout.fillWidth: true
            Layout.topMargin: 18
            spacing: 14

            Text {
                text: "[esc] close"
                color: dash.cMuted
                font.family: dash.mono
                font.pixelSize: 10
                Layout.fillWidth: true
            }

            Text {
                text: "[tab] switch"
                color: dash.cMuted
                font.family: dash.mono
                font.pixelSize: 10
            }

            Text {
                text: "[super+tab] toggle"
                color: dash.cMuted
                font.family: dash.mono
                font.pixelSize: 10
            }
        }
    }
}
