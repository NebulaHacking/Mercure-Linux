import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Networking
import Quickshell.Services.UPower

PanelWindow {
    id: bar
    anchors { top: true; left: true; right: true }
    margins { top: 8; left: 12; right: 12 }
    implicitHeight: 34
    color: "transparent"
    WlrLayershell.namespace: "mercure-bar"

    SystemClock { id: clock; precision: SystemClock.Minutes }

    Glass {
        height: parent.height; radius: 12
        width: spaces.width + 24
        Row {
            id: spaces
            anchors.centerIn: parent
            spacing: 7
            Repeater {
                model: Math.max(5, ...Hyprland.workspaces.values.map(w => w.id))
                Rectangle {
                    id: dot
                    required property int index
                    readonly property int ws: index + 1
                    readonly property bool active: Hyprland.focusedWorkspace?.id === ws
                    readonly property bool used: Hyprland.workspaces.values.some(w => w.id === ws)
                    width: active ? 26 : 10; height: 10; radius: 5
                    color: active ? Theme.accent : used ? "#99ffffff" : "#33ffffff"
                    Behavior on width { NumberAnimation { duration: Theme.normal; easing.type: Easing.OutCubic } }
                    Behavior on color { ColorAnimation { duration: Theme.normal } }
                    MouseArea {
                        anchors { fill: parent; topMargin: -12; bottomMargin: -12; leftMargin: -3; rightMargin: -3 }
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Hyprland.dispatch("hl.dsp.focus({ workspace = " + dot.ws + " })")
                    }
                }
            }
        }
    }

    Glass {
        anchors.horizontalCenter: parent.horizontalCenter
        height: parent.height; radius: 12
        width: time.width + 30
        Label {
            id: time
            anchors.centerIn: parent
            text: clock.date.toLocaleString(Qt.locale("fr_CH"), "dddd d MMMM   HH:mm")
        }
    }

    Glass {
        anchors.right: parent.right
        height: parent.height; radius: 12
        width: status.width + 28
        color: Ui.panel ? Theme.glassStrong : Theme.glass
        Row {
            id: status
            anchors.centerIn: parent
            spacing: 14
            Glyph {
                readonly property var links: Networking.devices.values.filter(d => d.connected)
                text: links.length === 0 ? "\udb81\uddaa" : links.every(d => d.type === DeviceType.Wifi) ? "\udb81\udda9" : "\udb80\ude00"
                color: links.length === 0 ? Theme.muted : Theme.text
            }
            Glyph { text: Audio.glyph; color: Audio.muted ? Theme.muted : Theme.text }
            Row {
                visible: UPower.displayDevice?.isLaptopBattery ?? false
                spacing: 5
                Glyph { text: UPower.onBattery ? "\udb80\udc79" : "\udb80\udc84" }
                Label { text: Math.round((UPower.displayDevice?.percentage ?? 0) * 100) + " %" }
            }
            Glyph {
                text: Ui.quiet ? "\udb80\udc9b" : "\udb80\udc9a"
                color: Notifs.all.length > 0 ? Theme.accent : Theme.muted
            }
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: Ui.panel = !Ui.panel
            onWheel: e => Audio.set(Audio.volume + (e.angleDelta.y > 0 ? 0.05 : -0.05))
        }
    }
}
