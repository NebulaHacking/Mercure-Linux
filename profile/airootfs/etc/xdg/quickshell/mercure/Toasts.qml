import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Notifications

PanelWindow {
    screen: Ui.screen
    visible: Notifs.toasts.length > 0 && !Ui.panel
    anchors { top: true; right: true }
    margins { top: 8; right: 12 }
    implicitWidth: 380
    implicitHeight: Math.max(1, list.height)
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "mercure-toasts"

    Column {
        id: list
        width: parent.width
        spacing: 8
        move: Transition { NumberAnimation { property: "y"; duration: Theme.normal; easing.type: Easing.OutCubic } }
        Repeater {
            model: ScriptModel { values: Notifs.toasts }
            Glass {
                id: toast
                required property var modelData
                width: list.width
                height: card.implicitHeight
                opacity: 0
                transform: Translate { id: slide; x: 40 }
                Component.onCompleted: enter.start()
                ParallelAnimation {
                    id: enter
                    NumberAnimation { target: toast; property: "opacity"; to: 1; duration: Theme.normal }
                    NumberAnimation { target: slide; property: "x"; to: 0; duration: Theme.normal; easing.type: Easing.OutCubic }
                }
                HoverHandler { id: over }
                Timer {
                    // Une alerte critique reste jusqu'à ce qu'on la ferme.
                    running: !over.hovered && toast.modelData?.urgency !== NotificationUrgency.Critical
                    interval: toast.modelData?.expireTimeout > 0 ? toast.modelData.expireTimeout * 1000 : 6000
                    onTriggered: toast.modelData.transient ? toast.modelData.expire() : Notifs.hide(toast.modelData)
                }
                NotifCard { id: card; width: parent.width; notif: toast.modelData; onDismissed: toast.modelData.dismiss() }
            }
        }
    }
}
