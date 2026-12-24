import QtQuick
import Quickshell
import Quickshell.Wayland

// Repère de volume quand on utilise les touches du clavier.
PanelWindow {
    id: win
    screen: Ui.screen
    property bool shown: false
    property bool armed: false
    visible: shown || pill.opacity > 0
    anchors.bottom: true
    margins.bottom: 110
    implicitWidth: 240; implicitHeight: 48
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    mask: Region {}
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "mercure-osd"

    function show() { if (armed && !Ui.panel) { shown = true; hide.restart() } }
    Timer { interval: 3000; running: true; onTriggered: win.armed = true }   // ignore le réglage initial
    Timer { id: hide; interval: 1300; onTriggered: win.shown = false }
    Connections {
        target: Audio
        function onVolumeChanged() { win.show() }
        function onMutedChanged() { win.show() }
    }
    Glass {
        id: pill
        anchors.fill: parent
        opacity: win.shown ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.normal } }
        Glyph { x: 18; height: parent.height; text: Audio.glyph; font.pixelSize: 18 }
        Rectangle {
            x: 50; width: 168; height: 6; radius: 3; color: Theme.hover
            anchors.verticalCenter: parent.verticalCenter
            Rectangle {
                width: parent.width * (Audio.muted ? 0 : Audio.volume); height: 6; radius: 3; color: Theme.accent
                Behavior on width { NumberAnimation { duration: Theme.fast } }
            }
        }
    }
}
