import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

// Démarré sur un instantané depuis le menu : proposer de le garder pour de bon.
PanelWindow {
    id: win
    property bool shown: Ui.snapshot !== ""
    property string step: "question"   // question, travail, fini, erreur
    screen: Ui.screen
    visible: shown
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "mercure-auth"
    WlrLayershell.keyboardFocus: shown ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    Process {
        id: restore
        command: ["pkexec", "/usr/local/bin/mercure", "restaurer", "--oui"]
        // 126 : la demande de mot de passe a été annulée
        onExited: code => win.step = code === 0 ? "fini" : code === 126 ? "question" : "erreur"
    }

    Rectangle { anchors.fill: parent; color: "#59000000"; MouseArea { anchors.fill: parent; hoverEnabled: true } }
    Glass {
        anchors.centerIn: parent
        width: 480
        height: body.height + 56
        radius: 24
        color: Theme.glassStrong
        Column {
            id: body
            x: 28; y: 28
            width: parent.width - 56
            spacing: 16
            Label {
                width: parent.width
                text: ({ question: "Tu es dans un état précédent du système", travail: "Retour en arrière…", fini: "C'est restauré", erreur: "Le retour a échoué" })[win.step]
                font { pixelSize: 18; weight: Font.DemiBold }
                wrapMode: Text.WordWrap; maximumLineCount: 2
            }
            Label {
                width: parent.width
                text: ({
                    question: "Regarde si tout va bien, puis choisis. Restaurer garde cet état pour de bon. Sinon, le prochain démarrage reprend le système normal. Tes fichiers personnels ne changent pas.",
                    travail: "Quelques secondes suffisent.",
                    fini: "Redémarre pour retrouver ce système, cette fois de façon normale.",
                    erreur: "Rien n'a changé. Tu peux redémarrer normalement."
                })[win.step]
                color: Theme.muted
                font.weight: Font.Normal
                wrapMode: Text.WordWrap; maximumLineCount: 6
            }
            Row {
                anchors.right: parent.right
                spacing: 10
                visible: win.step !== "travail"
                HubButton { visible: win.step === "question"; text: "Regarder d'abord"; onClicked: win.shown = false }
                HubButton { visible: win.step === "question"; text: "Restaurer"; primary: true; onClicked: { win.step = "travail"; restore.running = true } }
                HubButton { visible: win.step !== "question"; text: "Redémarrer"; primary: true; onClicked: Quickshell.execDetached(["systemctl", "reboot"]) }
            }
        }
    }
    // Après « Regarder d'abord », le panneau garde le choix à portée de clic.
    Connections { target: Ui; function onRollbackRequested() { win.shown = true } }
}
