//@ pragma IconTheme Papirus-Dark
import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Greetd

// Écran de connexion, lancé par greetd avec le compte « greeter ».
ShellRoot {
    id: root
    property string secret: ""
    property string error: ""
    property string notice: ""

    Connections {
        target: Greetd
        function onAuthMessage(message, isError, responseRequired, echo) {
            if (responseRequired) { const s = root.secret; root.secret = ""; Greetd.respond(s) }
            else { if (message) root.notice = message; Greetd.respond("") }
        }
        function onAuthFailure(message) { root.secret = ""; root.error = Users.reason(root.notice) }
        function onError(message) { root.secret = ""; console.warn("greetd :", message); if (!root.error) root.error = "Connexion impossible. Réessaie." }
        function onReadyToLaunch() { Greetd.launch(["uwsm", "start", "-e", "-D", "Hyprland", "hyprland.desktop"]) }
    }

    Variants {
        model: Quickshell.screens
        PanelWindow {
            id: win
            required property var modelData
            screen: modelData
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            color: "#14191a"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "mercure-greeter"
            WlrLayershell.keyboardFocus: modelData === Quickshell.screens[0] ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.OnDemand

            LoginView {
                anchors.fill: parent
                users: Users.all
                action: Greetd.available ? "Entrée pour ouvrir la session" : "Service de connexion absent"
                busy: Greetd.state !== GreetdState.Inactive
                error: root.error
                onEdited: root.error = ""
                onSubmitted: password => { root.error = ""; root.notice = ""; root.secret = password; Greetd.createSession(user.login) }
                Component.onCompleted: focusInput()

                component Corner: Press {
                    id: c
                    property string glyph
                    property string label
                    property var run
                    property bool armed: false
                    width: row.width + 32; height: 42; radius: 21
                    base: armed ? Theme.alert : Theme.glass; hot: armed ? Theme.alert : Theme.hover
                    onHoveredChanged: if (!hovered) armed = false
                    onClicked: { if (armed) Quickshell.execDetached(run); else armed = true }
                    Row {
                        id: row
                        anchors.centerIn: parent; spacing: 9
                        Glyph { text: c.glyph; color: c.armed ? Theme.ink : Theme.text; anchors.verticalCenter: parent.verticalCenter }
                        Label { text: c.armed ? "Confirmer" : c.label; color: c.armed ? Theme.ink : Theme.text; anchors.verticalCenter: parent.verticalCenter }
                    }
                }
                Corner { glyph: "\udb81\udf09"; label: "Redémarrer"; run: ["systemctl", "reboot"] }
                Corner { glyph: "\udb81\udc25"; label: "Éteindre"; run: ["systemctl", "poweroff"] }
            }
        }
    }
}
