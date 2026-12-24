import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Networking
import Quickshell.Services.Mpris

// Panneau de droite : son, réseau, musique, notifications, arrêt.
PanelWindow {
    id: win
    screen: Ui.screen
    visible: Ui.panel || card.opacity > 0
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "mercure-panel"
    WlrLayershell.keyboardFocus: Ui.panel ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    readonly property var link: Networking.devices.values.filter(d => d.connected).sort((a, b) => (a.type === DeviceType.Wifi) - (b.type === DeviceType.Wifi))[0] ?? null   // câble d'abord
    readonly property var player: Mpris.players.values.find(p => p.isPlaying) ?? Mpris.players.values[0] ?? null
    property string confirm: ""
    property bool network: false      // page « Réseau »
    onVisibleChanged: { confirm = ""; network = false }

    MouseArea { anchors.fill: parent; onClicked: Ui.panel = false }

    Glass {
        id: card
        anchors.right: parent.right
        anchors.rightMargin: 12
        y: Ui.panel ? 50 : 38
        width: 380
        height: Math.min((win.network ? net.height : content.height) + 32, win.height - 62)
        Behavior on height { NumberAnimation { duration: Theme.fast; easing.type: Easing.OutCubic } }
        clip: true
        radius: 24
        opacity: Ui.panel ? 1 : 0
        focus: true
        Keys.onEscapePressed: if (win.network) win.network = false; else Ui.panel = false
        Behavior on opacity { NumberAnimation { duration: Theme.normal; easing.type: Easing.OutCubic } }
        Behavior on y { NumberAnimation { duration: Theme.normal; easing.type: Easing.OutCubic } }
        MouseArea { anchors.fill: parent }

        NetworkPage {
            id: net
            x: 16; y: 16
            width: parent.width - 32
            visible: win.network
            shown: visible && Ui.panel
            room: win.height - 380
            onBack: win.network = false
        }

        Column {
            id: content
            visible: !win.network
            x: 16; y: 16
            width: parent.width - 32
            spacing: 14

            Press {
                visible: Ui.snapshot !== ""
                width: parent.width; height: 44; radius: 14
                base: Theme.raised
                onClicked: { Ui.panel = false; Ui.rollbackRequested() }
                Label { x: 16; height: parent.height; text: "État précédent du système" }
                Label { anchors { right: parent.right; rightMargin: 16 } height: parent.height; text: "Restaurer…"; color: Theme.accent }
            }

            Row {
                width: parent.width
                spacing: 10
                component Tile: Press {
                    property string glyph
                    property string title
                    property string detail
                    property bool on
                    width: (content.width - 10) / 2; height: 62
                    radius: 16
                    base: Theme.raised
                    Rectangle {
                        x: 12; anchors.verticalCenter: parent.verticalCenter
                        width: 36; height: 36; radius: 18
                        color: parent.on ? Theme.accent : Theme.hover
                        Glyph { anchors.centerIn: parent; text: glyph; color: on ? Theme.ink : Theme.text; font.pixelSize: 18 }
                    }
                    Column {
                        x: 58; anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 68; spacing: 2
                        Label { width: parent.width; text: title }
                        Label { width: parent.width; text: detail; color: Theme.muted; font.pixelSize: 11 }
                    }
                }
                Tile {
                    readonly property bool wifi: win.link?.type === DeviceType.Wifi
                    glyph: !win.link ? "\udb81\uddaa" : wifi ? "\udb81\udda9" : "\udb80\ude00"
                    title: "Réseau"
                    detail: !win.link ? "Déconnecté" : wifi ? (win.link.networks.values.find(n => n.connected)?.name ?? "Wi-Fi") : "Câble"
                    on: win.link !== null
                    onClicked: win.network = true
                }
                Tile {
                    glyph: Ui.quiet ? "\udb80\udc9b" : "\udb80\udc9a"
                    title: "Silence"
                    detail: Ui.quiet ? "Activé" : "Désactivé"
                    on: Ui.quiet
                    onClicked: Ui.quiet = !Ui.quiet
                }
            }

            Rectangle {
                width: parent.width; height: 50; radius: 16; color: Theme.raised
                Press {
                    x: 7; anchors.verticalCenter: parent.verticalCenter; width: 36; height: 36; radius: 18
                    onClicked: Audio.toggle()
                    Glyph { anchors.centerIn: parent; text: Audio.glyph; font.pixelSize: 18; color: Audio.muted ? Theme.muted : Theme.text }
                }
                Item {
                    id: slider
                    x: 54; width: parent.width - 116; height: parent.height
                    readonly property real value: Audio.muted ? 0 : Audio.volume
                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width; height: 6; radius: 3; color: Theme.hover
                        Rectangle { width: parent.width * slider.value; height: 6; radius: 3; color: Theme.accent }
                    }
                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        x: slider.width * slider.value - 8
                        width: 16; height: 16; radius: 8; color: Theme.text
                    }
                    MouseArea {
                        anchors { fill: parent; leftMargin: -8; rightMargin: -8 }
                        enabled: Audio.ready
                        cursorShape: Qt.PointingHandCursor
                        function move(m) { Audio.set((m.x - 8) / slider.width) }
                        onPressed: m => move(m)
                        onPositionChanged: m => move(m)
                        onWheel: e => Audio.set(Audio.volume + (e.angleDelta.y > 0 ? 0.05 : -0.05))
                    }
                }
                Label {
                    anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
                    text: !Audio.ready ? "–" : Audio.muted ? "Muet" : Math.round(Audio.volume * 100) + " %"
                    color: Theme.muted; font.pixelSize: 12
                }
            }

            Rectangle {
                visible: win.player !== null
                width: parent.width; height: 66; radius: 16; color: Theme.raised
                Column {
                    x: 16; anchors.verticalCenter: parent.verticalCenter; width: parent.width - 150; spacing: 2
                    Label { width: parent.width; text: win.player?.trackTitle || win.player?.identity || "" }
                    Label { width: parent.width; text: win.player?.trackArtist ?? ""; color: Theme.muted; font.pixelSize: 11 }
                }
                Row {
                    anchors { right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
                    component Ctl: Press { property string glyph; width: 36; height: 36; radius: 18
                        Glyph { anchors.centerIn: parent; text: glyph; font.pixelSize: 18 } }
                    Ctl { glyph: "\udb81\udcae"; onClicked: win.player?.previous() }
                    Ctl { glyph: win.player?.isPlaying ? "\udb80\udfe4" : "\udb81\udc0a"; onClicked: win.player?.togglePlaying() }
                    Ctl { glyph: "\udb81\udcad"; onClicked: win.player?.next() }
                }
            }

            Item {
                width: parent.width; height: 26
                Label { x: 4; height: parent.height; text: "Notifications"; font { pixelSize: 14; weight: Font.DemiBold } }
                Press {
                    anchors.right: parent.right
                    visible: Notifs.all.length > 0
                    width: clr.width + 20; height: 26; radius: 9
                    onClicked: Notifs.clear()
                    Label { id: clr; anchors.centerIn: parent; text: "Tout effacer"; color: Theme.muted; font.pixelSize: 12 }
                }
            }
            Label {
                visible: Notifs.all.length === 0
                x: 4; text: "Rien de nouveau."; color: Theme.muted; bottomPadding: 4
            }
            ListView {
                visible: count > 0
                width: parent.width
                height: Math.min(contentHeight, Math.max(120, win.height - 440))
                clip: true; spacing: 8
                boundsBehavior: Flickable.StopAtBounds
                model: ScriptModel { values: [...Notifs.all].reverse() }
                delegate: Rectangle {
                    id: past
                    required property var modelData
                    width: ListView.view.width; height: item.implicitHeight
                    radius: 16; color: Theme.raised
                    NotifCard { id: item; width: parent.width; notif: past.modelData; onDismissed: past.modelData.dismiss() }
                }
            }

            Rectangle { width: parent.width; height: 1; color: Theme.line }

            Row {
                width: parent.width
                spacing: 8
                Repeater {
                    // Deux clics : le premier demande confirmation, sauf pour verrouiller.
                    model: [
                        { id: "lock",   glyph: "\udb80\udf3e", text: "Verrouiller", run: null },
                        { id: "quit",   glyph: "\udb80\udf43", text: "Quitter",    run: ["uwsm", "stop"] },
                        { id: "reboot", glyph: "\udb81\udf09", text: "Redémarrer", run: ["systemctl", "reboot"] },
                        { id: "off",    glyph: "\udb81\udc25", text: "Éteindre",   run: ["systemctl", "poweroff"] }
                    ]
                    Press {
                        id: power
                        required property var modelData
                        readonly property bool armed: win.confirm === modelData.id
                        width: (content.width - 24) / 4; height: 56; radius: 16
                        base: armed ? Theme.alert : Theme.raised
                        hot: armed ? Theme.alert : Theme.hover
                        onClicked: !modelData.run ? Ui.lockRequested() : armed ? Quickshell.execDetached(modelData.run) : win.confirm = modelData.id
                        Column {
                            anchors.centerIn: parent
                            spacing: 3
                            Glyph { anchors.horizontalCenter: parent.horizontalCenter; text: power.modelData.glyph; color: power.armed ? Theme.ink : Theme.text }
                            Label { anchors.horizontalCenter: parent.horizontalCenter; text: power.armed ? "Confirmer" : power.modelData.text; font.pixelSize: 11; color: power.armed ? Theme.ink : Theme.text }
                        }
                    }
                }
            }
        }
    }
}
