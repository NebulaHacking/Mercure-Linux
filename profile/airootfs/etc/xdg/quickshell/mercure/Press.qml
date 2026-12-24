import QtQuick
// Surface cliquable : même réaction au survol partout.
Rectangle {
    id: root
    property alias hovered: area.containsMouse
    property color base: "transparent"
    property color hot: Theme.hover
    signal clicked(var mouse)
    radius: 11
    color: area.containsMouse ? hot : base
    Behavior on color { ColorAnimation { duration: Theme.fast } }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        cursorShape: Qt.PointingHandCursor
        onClicked: m => root.clicked(m)
    }
}
