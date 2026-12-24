import QtQuick
import Quickshell
import Quickshell.Networking

// Page « Réseau » du panneau : câble, Wi-Fi, mot de passe.
Column {
    id: root
    property bool shown: false
    property real room: 400           // hauteur disponible pour la liste
    signal back
    spacing: 14

    readonly property var wifi: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property var wired: Networking.devices.values.find(d => d.type === DeviceType.Wired) ?? null
    readonly property bool on: Networking.wifiEnabled && Networking.wifiHardwareEnabled
    readonly property var nets: !wifi || !on ? [] : wifi.networks.values.filter(n => n.name)
        .sort((a, b) => (b.connected - a.connected) || (b.known && !b.stateChanging) - (a.known && !a.stateChanging) || (Math.round(b.signalStrength * 4) - Math.round(a.signalStrength * 4)) || a.name.localeCompare(b.name))
    property string opened: ""        // réseau déplié
    property string failed: ""        // réseau dont la connexion a échoué
    property string why: ""

    onShownChanged: { opened = ""; failed = "" }
    Binding { target: root.wifi; property: "scannerEnabled"; value: root.shown && root.on; when: root.wifi !== null }

    function secured(n) { return n.security !== WifiSecurityType.Open && n.security !== WifiSecurityType.Owe }
    function simple(n) { return [WifiSecurityType.Sae, WifiSecurityType.Wpa2Psk, WifiSecurityType.WpaPsk].includes(n.security) }
    function bars(s) { return s > 0.75 ? "\udb82\udd28" : s > 0.5 ? "\udb82\udd25" : s > 0.25 ? "\udb82\udd22" : "\udb82\udd1f" }
    function advanced() { Ui.panel = false; Quickshell.execDetached(["uwsm", "app", "--", "kitty", "--title", "Réseau", "nmtui"]) }

    Item {
        width: parent.width; height: 34
        Press {
            width: 34; height: 34; radius: 17
            onClicked: root.back()
            Glyph { anchors.centerIn: parent; text: "\udb80\udd41"; font.pixelSize: 20 }
        }
        Label { x: 44; height: parent.height; text: "Réseau"; font { pixelSize: 16; weight: Font.DemiBold } }
    }

    Rectangle {
        visible: root.wired !== null
        width: parent.width; height: 50; radius: 16; color: Theme.raised
        Glyph { x: 16; height: parent.height; text: "\udb80\ude00"; color: root.wired?.connected ? Theme.accent : Theme.muted; font.pixelSize: 18 }
        Label { x: 48; height: parent.height; text: "Câble" }
        Label { anchors { right: parent.right; rightMargin: 16 } height: parent.height; text: root.wired?.connected ? "Connecté" : "Débranché"; color: Theme.muted; font.pixelSize: 12 }
    }

    Rectangle {
        width: parent.width; height: 50; radius: 16; color: Theme.raised
        Glyph { x: 16; height: parent.height; text: root.on ? "\udb81\udda9" : "\udb81\uddaa"; color: root.on && root.wifi ? Theme.accent : Theme.muted; font.pixelSize: 18 }
        Label { x: 48; height: parent.height; text: "Wi-Fi" }
        Label { visible: !toggle.visible; anchors { right: parent.right; rightMargin: 16 } height: parent.height; color: Theme.muted; font.pixelSize: 12
            text: !root.wifi ? "Aucune carte trouvée" : "Coupé par un interrupteur" }
        Rectangle {
            id: toggle
            visible: root.wifi !== null && Networking.wifiHardwareEnabled
            anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
            width: 44; height: 26; radius: 13
            color: root.on ? Theme.accent : Theme.hover
            Behavior on color { ColorAnimation { duration: Theme.fast } }
            Rectangle {
                y: 3; x: root.on ? 21 : 3; width: 20; height: 20; radius: 10
                color: root.on ? Theme.ink : Theme.text
                Behavior on x { NumberAnimation { duration: Theme.fast; easing.type: Easing.OutCubic } }
            }
        }
        MouseArea { anchors.fill: parent; enabled: toggle.visible; cursorShape: Qt.PointingHandCursor; onClicked: Networking.wifiEnabled = !Networking.wifiEnabled }
    }

    Label { visible: root.wifi !== null && root.on && root.nets.length === 0; x: 4; text: "Recherche des réseaux…"; color: Theme.muted }

    ListView {
        id: list
        visible: count > 0
        width: parent.width
        height: Math.min(contentHeight, Math.max(150, root.room))
        clip: true; spacing: 6
        boundsBehavior: Flickable.StopAtBounds
        model: ScriptModel { values: root.nets }
        delegate: Rectangle {
            id: cell
            required property var modelData
            readonly property var net: modelData
            readonly property bool open: root.opened === net.name
            readonly property bool bad: root.failed === net.name
            readonly property bool ask: !net.connected && !net.stateChanging && root.secured(net) && root.simple(net) && (!net.known || bad)
            property bool wasKnown: false
            width: ListView.view.width
            height: 50 + (open ? drawer.height + 12 : 0)
            radius: 16
            color: open || head.containsMouse ? Theme.hover : Theme.raised
            Behavior on height { NumberAnimation { duration: Theme.fast; easing.type: Easing.OutCubic } }
            clip: true

            function join(psk) {
                root.failed = ""; wasKnown = net.known;
                if (psk) net.connectWithPsk(psk); else net.connect();
            }
            Connections {
                target: cell.net
                function onConnectionFailed(reason) {
                    root.failed = cell.net.name; root.opened = cell.net.name;
                    root.why = !root.secured(cell.net) || reason === ConnectionFailReason.WifiNetworkLost ? "Connexion impossible. Rapproche-toi et réessaie." : "Connexion refusée. Vérifie le mot de passe.";
                    // Un premier essai raté ne doit pas laisser un réseau « enregistré ».
                    if (!cell.wasKnown && cell.net.known) cell.net.forget();
                    Qt.callLater(() => { if (cell.ask) { psk.forceActiveFocus(); psk.selectAll() } });
                }
                function onConnectedChanged() { if (cell.net.connected) { root.failed = ""; root.opened = ""; psk.text = "" } }
            }

            Glyph { x: 16; height: 50; text: root.bars(cell.net.signalStrength); font.pixelSize: 18; color: cell.net.connected ? Theme.accent : Theme.text }
            Label { x: 48; height: 50; width: parent.width - 48 - side.width - 26; text: cell.net.name }
            Row {
                id: side
                anchors { right: parent.right; rightMargin: 16 }
                height: 50; spacing: 8
                Label { height: 50; color: Theme.muted; font.pixelSize: 12
                    text: cell.net.connected ? "Connecté" : cell.net.stateChanging ? "Connexion…" : cell.net.known ? "Enregistré" : "" }
                Glyph { visible: root.secured(cell.net); height: 50; text: "\udb80\udf3e"; font.pixelSize: 13; color: Theme.muted }
            }
            MouseArea {
                id: head
                width: parent.width; height: 50
                hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                onClicked: {
                    root.opened = cell.open ? "" : cell.net.name;
                    if (cell.open && cell.ask) psk.forceActiveFocus();
                }
            }

            Column {
                id: drawer
                x: 14; y: 50; width: parent.width - 28
                visible: cell.open
                spacing: 10
                Label { visible: cell.bad; width: parent.width; text: root.why; color: Theme.alert; font.pixelSize: 12; wrapMode: Text.WordWrap; maximumLineCount: 2 }
                Rectangle {
                    visible: cell.ask
                    width: parent.width; height: 40; radius: 12
                    color: Theme.raised
                    border { width: 1; color: psk.activeFocus ? Theme.accent : Theme.line }
                    TextInput {
                        id: psk
                        anchors { fill: parent; leftMargin: 14; rightMargin: 44 }
                        verticalAlignment: TextInput.AlignVCenter
                        echoMode: eye.on ? TextInput.Normal : TextInput.Password
                        inputMethodHints: Qt.ImhSensitiveData
                        color: Theme.text; selectionColor: Theme.accent; selectedTextColor: Theme.ink
                        font { family: Theme.font; pixelSize: 14 }
                        clip: true
                        enabled: cell.ask     // rien ne doit s'y taper pendant la connexion
                        Keys.onReturnPressed: if (cell.ask && text.length >= 8) cell.join(text)
                        Keys.onEnterPressed: if (cell.ask && text.length >= 8) cell.join(text)
                        Label { anchors.fill: parent; visible: !psk.text; text: "Mot de passe du réseau"; color: Theme.muted; font { pixelSize: 14; weight: Font.Normal } }
                    }
                    Press {
                        id: eye
                        property bool on: false
                        anchors { right: parent.right; rightMargin: 5; verticalCenter: parent.verticalCenter }
                        width: 30; height: 30; radius: 15
                        onClicked: on = !on
                        Glyph { anchors.centerIn: parent; text: eye.on ? "\udb80\ude09" : "\udb80\ude08"; color: Theme.muted }
                    }
                }
                Label { visible: !cell.net.connected && !cell.net.known && root.secured(cell.net) && !root.simple(cell.net); width: parent.width
                    text: "Ce réseau demande un identifiant : passe par les réglages avancés."; color: Theme.muted; font.pixelSize: 12; wrapMode: Text.WordWrap; maximumLineCount: 2 }
                Row {
                    anchors.right: parent.right
                    spacing: 8
                    HubButton { visible: cell.net.known; implicitHeight: 32; text: "Oublier"; onClicked: { root.opened = ""; root.failed = ""; cell.net.forget() } }
                    HubButton { visible: cell.net.connected || cell.net.stateChanging; implicitHeight: 32; text: cell.net.connected ? "Déconnecter" : "Annuler"; onClicked: cell.net.disconnect() }
                    HubButton {
                        visible: !cell.net.connected && !cell.net.stateChanging && (cell.net.known || !root.secured(cell.net) || root.simple(cell.net))
                        enabled: !cell.ask || psk.text.length >= 8
                        implicitHeight: 32; primary: true; text: "Se connecter"
                        onClicked: cell.join(cell.ask ? psk.text : "")
                    }
                }
            }
        }
    }

    Press {
        width: adv.width + 24; height: 30; radius: 10
        onClicked: root.advanced()
        Label { id: adv; anchors.centerIn: parent; text: "Réglages avancés"; color: Theme.muted; font.pixelSize: 12 }
    }
}
