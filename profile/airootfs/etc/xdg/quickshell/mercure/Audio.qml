pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
Singleton {
    readonly property var node: Pipewire.defaultAudioSink?.audio ?? null
    readonly property bool ready: node !== null
    readonly property bool muted: node?.muted ?? true
    readonly property real volume: node?.volume ?? 0
    readonly property string glyph: !ready || muted ? "\udb81\udd81" : volume < 0.34 ? "\udb81\udd7f" : volume < 0.67 ? "\udb81\udd80" : "\udb81\udd7e"
    function set(v) { if (node) { node.muted = false; node.volume = Math.max(0, Math.min(1, v)) } }
    function toggle() { if (node) node.muted = !node.muted }
    PwObjectTracker { objects: [Pipewire.defaultAudioSink] }
}
