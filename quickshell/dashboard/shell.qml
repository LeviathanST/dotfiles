// Entry point. Owns state, data feeds and the palette; the visual pieces live
// in components/ (Drawer = surface + motion, Dashboard = content, Meter = bar).

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

import "components"

ShellRoot {
    id: shell

    property var pal: ({
        "base": "#1e1e2e", "mantle": "#181825", "surface": "#313244",
        "overlay": "#6c7086", "subtext": "#a6adc8", "text": "#cdd6f4",
        "accent": "#cba6f7", "accent2": "#89b4fa",
        "good": "#a6e3a1", "warn": "#f9e2af", "bad": "#f38ba8"
    })

    property bool shown: false
    property bool mounted: false
    property bool pendingOpen: false
    property int tab: 0

    // name of the screen the panel was opened on; it stays there if focus
    // moves away. Stored by name because ShellScreen objects are recreated
    // whenever the monitor layout changes.
    property string target: ""

    property var sys: ({})
    property var dsk: ({ "disks": [], "growth": [], "snapshots": 0, "last": "" })

    readonly property int settleMs: 520

    // ---- palette, derived from the current wallpaper ----
    Process {
        id: paletteProc
        command: ["bash", "-c", "~/.config/quickshell/dashboard/palette.py"]

        stdout: StdioCollector {
            onStreamFinished: {
                const body = this.text.trim()
                if (body !== "") {
                    try { shell.pal = JSON.parse(body) } catch (e) { console.warn("palette:", e) }
                }
                if (shell.pendingOpen) shell.enter()
            }
        }

        // exit is not guaranteed to arrive before the window is needed, so it
        // is only a fallback; the safety timer below covers the rest
        onExited: function (code, status) {
            if (shell.pendingOpen) shell.enter()
        }
    }

    Timer {
        id: openGuard
        interval: 700
        onTriggered: if (shell.pendingOpen) shell.enter()
    }

    // ---- live system feed ----
    Process {
        id: fastProc
        command: ["bash", "-c", "~/.config/quickshell/dashboard/stats.sh fast"]
        stdout: StdioCollector {
            onStreamFinished: {
                const body = this.text.trim()
                if (body === "") return
                try { shell.sys = JSON.parse(body) } catch (e) { console.warn("fast:", e) }
            }
        }
    }

    // ---- disk feed ----
    Process {
        id: diskProc
        command: ["bash", "-c", "~/.config/quickshell/dashboard/stats.sh disk"]
        stdout: StdioCollector {
            onStreamFinished: {
                const body = this.text.trim()
                if (body === "") return
                try { shell.dsk = JSON.parse(body) } catch (e) { console.warn("disk:", e) }
            }
        }
    }

    Timer {
        id: hideTimer
        interval: shell.settleMs
        onTriggered: shell.mounted = false
    }

    Timer {
        interval: 1000
        repeat: true
        running: shell.shown
        triggeredOnStart: true
        onTriggered: fastProc.running = true
    }

    Timer {
        interval: 30000
        repeat: true
        running: shell.shown
        triggeredOnStart: true
        onTriggered: diskProc.running = true
    }

    // ---- state machine ----
    // the screen holding focus right now, with a fallback so a stale monitor
    // map can never leave the panel with nothing to attach to
    function focusedScreenName() {
        const fm = Hyprland.focusedMonitor
        const screens = Quickshell.screens
        if (fm !== null) {
            for (let i = 0; i < screens.length; i++) {
                if (Hyprland.monitorFor(screens[i]) === fm) return screens[i].name
            }
        }
        return screens.length > 0 ? screens[0].name : ""
    }

    function enter() {
        shell.pendingOpen = false
        openGuard.stop()
        shell.mounted = true
        Qt.callLater(function () { shell.shown = true })
    }

    function open() {
        if (shell.shown) return
        // pin to the monitor that has focus at open time
        shell.target = focusedScreenName()
        // resolve the palette first so the first frame is already themed
        shell.pendingOpen = true
        paletteProc.running = true
        openGuard.restart()
    }

    function close() {
        shell.shown = false
        hideTimer.restart()
    }

    function toggle() {
        if (shell.shown) close()
        else open()
    }

    // ---- surfaces, one per screen ----
    Variants {
        model: Quickshell.screens

        delegate: Drawer {
            required property var modelData
            screen: modelData

            // pinned to the screen chosen at open time, not the focused one
            readonly property bool active: shell.target !== ""
                && modelData.name === shell.target

            palette: shell.pal
            panelWidth: 560
            panelHeight: 560
            shown: shell.shown && active
            mounted: shell.mounted && active
            settleMs: shell.settleMs

            onRequestClose: shell.close()

            Dashboard {
                anchors.fill: parent
                palette: shell.pal
                sys: shell.sys
                dsk: shell.dsk
                tab: shell.tab
                onTabRequested: function (i) { shell.tab = i }
                onCloseRequested: shell.close()
            }
        }
    }

    IpcHandler {
        target: "dashboard"
        function toggle(): void { shell.toggle() }
        function open(): void { shell.open() }
        function close(): void { shell.close() }
        function tab(index: int): void { shell.tab = index }
    }
}
