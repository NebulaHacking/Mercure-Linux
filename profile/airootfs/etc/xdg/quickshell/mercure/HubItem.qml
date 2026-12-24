import QtQuick
// Un composant : à cocher s'il est disponible, à retirer s'il est installé.
Rectangle {
    id: root
    required property var modelData
    property bool picked: false
    signal toggled
    signal removed
    readonly property bool here: modelData.installe
    readonly property int cut: modelData.nom.indexOf(" : ")

    radius: 14
    color: picked ? "#24a9c8c0" : area.containsMouse && !here ? Theme.hover : Theme.raised
    border { width: 1; color: picked ? Theme.accent : Theme.line }
    Behavior on color { ColorAnimation { duration: Theme.fast } }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        enabled: !root.here
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled()
    }
    Rectangle {
        id: box
        anchors { left: parent.left; leftMargin: 16; verticalCenter: parent.verticalCenter }
        width: 22; height: 22; radius: root.here ? 11 : 7
        color: root.picked ? Theme.accent : "transparent"
        border { width: root.picked || root.here ? 0 : 1.5; color: Theme.muted }
        Glyph {
            anchors.centerIn: parent
            visible: root.picked || root.here
            text: root.here ? "\udb81\udde0" : "\udb80\udd2c"
            font.pixelSize: root.here ? 22 : 15
            color: root.here ? Theme.accent : Theme.ink
        }
    }
    Column {
        anchors { left: box.right; leftMargin: 14; right: action.visible ? action.left : parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
        spacing: 3
        Label {
            width: parent.width
            text: root.cut > 0 ? root.modelData.nom.slice(0, root.cut) : root.modelData.nom
            font { pixelSize: 14; weight: Font.DemiBold }
        }
        Label {
            width: parent.width
            visible: text
            text: root.cut > 0 ? root.modelData.nom.slice(root.cut + 3) : root.modelData.paquets.join(", ")
            color: Theme.muted
            font { pixelSize: 12; weight: Font.Normal }
            wrapMode: Text.WordWrap
            maximumLineCount: 2
        }
    }
    HubButton {
        id: action
        visible: root.here
        anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
        implicitHeight: 30
        text: "Retirer"
        onClicked: root.removed()
    }
}
