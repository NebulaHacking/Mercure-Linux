//@ pragma AppId mercure-restes
import QtQuick
import Quickshell

// Question posée par mercure-installer après un essai raté. Code de sortie 10 : supprimer. Mêmes couleurs que Theme.qml.
ShellRoot {
    FloatingWindow {
        title: "Mercure"
        implicitWidth: 560; implicitHeight: 330
        minimumSize: Qt.size(560, 330); maximumSize: Qt.size(560, 330)
        color: "#1b2425"
        onClosed: Qt.exit(0)

        component Bouton: Rectangle {
            id: b
            property string texte
            property bool principal
            signal choisi
            width: t.width + 40; height: 42; radius: 12
            color: principal ? (zone.containsMouse ? "#bcd8d1" : "#a9c8c0") : (zone.containsMouse ? "#334041" : "#263031")
            Text { id: t; anchors.centerIn: parent; text: b.texte; color: b.principal ? "#101617" : "#e8edeb"; font { family: "Inter"; pixelSize: 14; weight: 600 } }
            MouseArea { id: zone; anchors.fill: parent; hoverEnabled: true; onClicked: b.choisi() }
        }

        Column {
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: 32 }
            spacing: 16
            Text { width: parent.width; wrapMode: Text.Wrap; text: "Une installation de Mercure est restée inachevée"; color: "#e8edeb"; font { family: "Inter"; pixelSize: 20; weight: 600 } }
            Text {
                width: parent.width; wrapMode: Text.Wrap; lineHeight: 1.25; color: "#a3b0ac"; font { family: "Inter"; pixelSize: 14 }
                text: "Elle occupe " + Quickshell.env("RESTES") + ". Tu peux la supprimer pour reprendre cette place. Les autres systèmes et leurs fichiers ne sont pas touchés.\n\nEnsuite, dans « Partitions », choisis « Remplacer une partition » et clique sur l'espace libre."
            }
        }
        Row {
            anchors { right: parent.right; bottom: parent.bottom; margins: 24 }
            spacing: 10
            Bouton { texte: "Laisser"; onChoisi: Qt.exit(0) }
            Bouton { texte: "Supprimer l'essai raté"; principal: true; onChoisi: Qt.exit(10) }
        }
    }
}
