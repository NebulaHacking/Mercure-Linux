import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Polkit

// Demande de mot de passe administrateur, pour toutes les applications.
PanelWindow {
    id: win
    readonly property var flow: agent.flow
    readonly property bool shown: agent.isActive
    screen: Ui.screen
    visible: shown || card.opacity > 0
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "mercure-auth"
    WlrLayershell.keyboardFocus: shown ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    PolkitAgent {
        id: agent
        onAuthenticationRequestStarted: { Ui.launcher = false; Ui.panel = false; input.text = ""; input.forceActiveFocus() }
    }
    Connections {
        target: win.flow
        ignoreUnknownSignals: true
        function onIsResponseRequiredChanged() { if (win.flow?.isResponseRequired) { input.text = ""; input.forceActiveFocus() } }
    }
    function submit() { if (flow?.isResponseRequired && input.text) { flow.submit(input.text); input.text = "" } }
    function cancel() { input.text = ""; flow?.cancelAuthenticationRequest() }

    Rectangle {
        anchors.fill: parent
        color: "#000000"
        opacity: card.opacity * 0.35
        MouseArea { anchors.fill: parent; hoverEnabled: true }
    }

    Glass {
        id: card
        anchors.horizontalCenter: parent.horizontalCenter
        y: (parent.height - height) / 2 + (win.shown ? 0 : 14)
        width: 440
        height: body.height + 56
        radius: 24
        color: Theme.glassStrong
        opacity: win.shown ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.normal; easing.type: Easing.OutCubic } }
        Behavior on y { NumberAnimation { duration: Theme.normal; easing.type: Easing.OutCubic } }

        Column {
            id: body
            x: 28; y: 28
            width: parent.width - 56
            spacing: 14
            Row {
                spacing: 14
                Glyph { text: "\udb80\udf3e"; font.pixelSize: 24; color: Theme.accent; anchors.verticalCenter: parent.verticalCenter }
                Label { text: "Mot de passe requis"; font { pixelSize: 18; weight: Font.DemiBold } }
            }
            Label {
                width: parent.width
                text: win.flow?.message ?? ""
                color: Theme.muted
                font.weight: Font.Normal
                wrapMode: Text.WordWrap; maximumLineCount: 5
            }
            Rectangle {
                width: parent.width; height: 44; radius: 12
                color: Theme.raised
                border { width: 1; color: win.flow?.failed ? Theme.alert : input.activeFocus ? Theme.accent : Theme.line }
                TextInput {
                    id: input
                    anchors { fill: parent; leftMargin: 16; rightMargin: 16 }
                    verticalAlignment: TextInput.AlignVCenter
                    echoMode: win.flow?.responseVisible ? TextInput.Normal : TextInput.Password
                    inputMethodHints: Qt.ImhSensitiveData
                    color: Theme.text
                    selectionColor: Theme.accent; selectedTextColor: Theme.ink
                    font { family: Theme.font; pixelSize: 15 }
                    clip: true
                    focus: true
                    Keys.onReturnPressed: win.submit()
                    Keys.onEnterPressed: win.submit()
                    Keys.onEscapePressed: win.cancel()
                    Label { anchors.fill: parent; visible: !input.text; text: "Mot de passe"; color: Theme.muted; font { pixelSize: 15; weight: Font.Normal } }
                }
            }
            Label {
                width: parent.width
                visible: text
                text: win.flow?.supplementaryMessage || (win.flow?.failed ? "Mot de passe incorrect. Essaie encore." : "")
                color: win.flow?.failed || win.flow?.supplementaryIsError ? Theme.alert : Theme.muted
                font { pixelSize: 12; weight: Font.Normal }
                wrapMode: Text.WordWrap; maximumLineCount: 3
            }
            Row {
                anchors.right: parent.right
                spacing: 10
                HubButton { text: "Annuler"; onClicked: win.cancel() }
                HubButton { primary: true; enabled: input.text.length > 0; text: "Autoriser"; onClicked: win.submit() }
            }
        }
    }
}
