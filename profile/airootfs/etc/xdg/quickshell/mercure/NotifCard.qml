import QtQuick
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Notifications

// Une notification, utilisée à l'écran et dans le panneau.
Item {
    id: root
    required property var notif
    signal dismissed()
    implicitHeight: body.height + 28
    readonly property string picture: notif?.image || (notif?.appIcon ? Quickshell.iconPath(notif.appIcon, true) : "")
        || Quickshell.iconPath(DesktopEntries.heuristicLookup(notif?.desktopEntry || notif?.appName || "")?.icon ?? "", true)

    IconImage {
        id: pic
        x: 16; y: 16; implicitSize: 34
        visible: root.picture !== ""
        source: root.picture
    }
    Column {
        id: body
        x: pic.visible ? 64 : 18; y: 14
        width: parent.width - x - 42
        spacing: 3
        Label { width: parent.width; text: root.notif?.appName || "Système"; color: Theme.muted; font.pixelSize: 11 }
        Label {
            width: parent.width
            text: root.notif?.summary ?? ""
            color: root.notif?.urgency === NotificationUrgency.Critical ? Theme.alert : Theme.text
            font { pixelSize: 14; weight: Font.DemiBold }
        }
        Label {
            width: parent.width
            visible: text !== ""
            text: root.notif?.body ?? ""
            font { weight: Font.Normal }
            wrapMode: Text.Wrap; maximumLineCount: 4
            lineHeight: 1.15
        }
        Row {
            topPadding: 7
            spacing: 6
            visible: (root.notif?.actions.length ?? 0) > 0
            Repeater {
                model: root.notif?.actions ?? []
                Press {
                    required property var modelData
                    width: act.width + 24; height: 30
                    base: Theme.raised
                    onClicked: modelData.invoke()
                    Label { id: act; anchors.centerIn: parent; text: parent.modelData.text; font.pixelSize: 12 }
                }
            }
        }
    }
    Press {
        anchors { right: parent.right; top: parent.top; margins: 9 }
        width: 26; height: 26; radius: 13
        onClicked: root.dismissed()
        Glyph { anchors.centerIn: parent; text: "\udb80\udd56"; font.pixelSize: 14; color: Theme.muted }
    }
}
