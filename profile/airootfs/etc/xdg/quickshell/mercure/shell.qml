//@ pragma IconTheme Papirus-Dark
import QtQuick
import Quickshell
import Quickshell.Io

ShellRoot {
    Variants {
        model: Quickshell.screens
        Scope {
            id: perScreen
            required property var modelData
            Wallpaper { screen: perScreen.modelData }
            Bar { screen: perScreen.modelData }
            Dock { screen: perScreen.modelData }
        }
    }
    Launcher {}
    Panel {}
    Toasts {}
    Osd {}
    Rollback {}
    Auth {}
    Lock { id: lock }

    // Commandes : qs -c mercure ipc call shell launcher
    IpcHandler {
        target: "shell"
        function launcher(): void { Ui.launcher = !Ui.launcher }
        function panel(): void { Ui.panel = !Ui.panel }
        function lock(): void { lock.lock() }
    }
}
