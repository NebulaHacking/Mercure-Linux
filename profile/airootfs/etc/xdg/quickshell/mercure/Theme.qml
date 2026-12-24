pragma Singleton
import QtQuick
import Quickshell

// Toutes les valeurs visuelles de Mercure sont ici.
Singleton {
    readonly property color glass: "#b81b2425"
    readonly property color glassStrong: "#e01b2425"
    readonly property color raised: "#14ffffff"
    readonly property color hover: "#22ffffff"
    readonly property color line: "#2affffff"
    readonly property color text: "#e8edeb"
    readonly property color muted: "#a3b0ac"
    readonly property color accent: "#a9c8c0"
    readonly property color ink: "#101617"
    readonly property color alert: "#e0a08c"

    readonly property string font: "Inter"
    readonly property string glyphs: "JetBrainsMono Nerd Font"
    readonly property int radius: 18
    readonly property int fast: 140
    readonly property int normal: 220
}
