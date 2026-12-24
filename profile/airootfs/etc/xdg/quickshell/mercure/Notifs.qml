pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Notifications
Singleton {
    id: root
    readonly property var all: server.trackedNotifications.values
    property var toasts: []
    function hide(n) { toasts = toasts.filter(t => t !== n) }
    function clear() { [...all].forEach(n => n.dismiss()) }
    NotificationServer {
        id: server
        bodySupported: true
        actionsSupported: true
        imageSupported: true
        persistenceSupported: true
        onNotification: n => {
            n.tracked = true;
            n.closed.connect(() => root.hide(n));
            if (!Ui.quiet || n.urgency === NotificationUrgency.Critical)
                root.toasts = [n, ...root.toasts].slice(0, 4);
        }
    }
}
