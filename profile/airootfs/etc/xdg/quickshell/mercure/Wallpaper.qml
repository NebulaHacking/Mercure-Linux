import QtQuick
import Quickshell
import Quickshell.Wayland
PanelWindow {
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "#14191a"
    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "mercure-wallpaper"
    Image {
        anchors.fill: parent
        source: "file:///usr/share/mercure/wallpapers/brume.jpg"
        sourceSize: Qt.size(width, height)
        fillMode: Image.PreserveAspectCrop
    }
}
