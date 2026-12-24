import QtQuick
import Quickshell.Widgets
Item {
    id: root
    property string name
    property string source
    property int count: 0
    property bool active: false
    signal clicked(var mouse)
    width: 52; height: 56

    IconImage {
        id: icon
        anchors.horizontalCenter: parent.horizontalCenter
        y: 5
        implicitSize: 42
        source: root.source
        transformOrigin: Item.Bottom
        scale: area.pressed ? 1.02 : area.containsMouse ? 1.2 : 1
        Behavior on scale { NumberAnimation { duration: Theme.fast; easing.type: Easing.OutCubic } }
    }
    Rectangle {
        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom }
        width: root.active ? 16 : 5; height: 4; radius: 2
        visible: root.count > 0
        color: root.active ? Theme.accent : "#99ffffff"
        Behavior on width { NumberAnimation { duration: Theme.fast } }
    }
    Glass {
        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.top; bottomMargin: 14 }
        width: tip.width + 22; height: 28; radius: 9
        color: Theme.glassStrong
        opacity: area.containsMouse ? 1 : 0
        visible: opacity > 0
        Behavior on opacity { NumberAnimation { duration: Theme.fast } }
        Label { id: tip; anchors.centerIn: parent; text: root.name; font.pixelSize: 12 }
    }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        onClicked: m => root.clicked(m)
    }
}
