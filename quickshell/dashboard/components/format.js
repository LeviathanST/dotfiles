.pragma library

function hbytes(b) {
    if (b === undefined || b === null) return "—"
    var unit = ["B", "K", "M", "G", "T", "P"]
    var v = b, i = 0
    while (v >= 1024 && i < unit.length - 1) { v /= 1024; i++ }
    return (v < 10 ? v.toFixed(1) : v.toFixed(0)) + unit[i]
}

function huptime(s) {
    if (!s) return "—"
    return Math.floor(s / 3600) + "h " + Math.floor((s % 3600) / 60) + "m"
}

function clamp01(v) {
    return Math.max(0, Math.min(1, v))
}

// bar colour by how full it is; semantic, not accent-driven
function pressure(pal, frac) {
    if (frac >= 0.9) return pal.bad
    if (frac >= 0.75) return pal.warn
    return pal.accent
}

function ratio(used, total) {
    return total > 0 ? clamp01(used / total) : 0
}

// "#rrggbb" + alpha 0..1 -> "#aarrggbb", for translucent glass surfaces
function glass(hex, alpha) {
    if (!hex || hex.length !== 7) return hex
    var a = Math.round(clamp01(alpha) * 255)
    var h = a.toString(16)
    if (h.length < 2) h = "0" + h
    return "#" + h + hex.slice(1)
}

// "2026-12-07_152633" -> "2026-12-07 15:26"
function stamp(s) {
    if (!s) return "—"
    var parts = s.split("_")
    if (parts.length !== 2) return s
    var t = parts[1]
    return parts[0] + " " + t.slice(0, 2) + ":" + t.slice(2, 4)
}

// minutes -> "3h 12m", empty when not applicable
function hremain(m) {
    if (!m || m <= 0) return ""
    var h = Math.floor(m / 60)
    var mm = m % 60
    return h > 0 ? h + "h " + mm + "m" : mm + "m"
}
