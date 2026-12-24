pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

// État partagé entre les éléments du shell.
Singleton {
    id: root
    property bool launcher: false
    property bool panel: false
    property bool quiet: false
    signal lockRequested
    signal rollbackRequested
    // Numéro de l'instantané, quand on en a démarré un depuis le menu
    readonly property string snapshot: /\bmercure\.instantane=(\d+)/.exec(cmdline.text())?.[1] ?? ""
    FileView { id: cmdline; path: "/proc/cmdline"; blockLoading: true }
    onLauncherChanged: if (launcher) panel = false
    onPanelChanged: if (panel) launcher = false

    readonly property var screen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]

    // Outils techniques installés comme dépendances, sans intérêt dans le lanceur.
    readonly property var hidden: ["qv4l2", "qvidcap", "uuctl", "avahi-discover", "bssh", "bvnc", "kitty-open"]
    readonly property var apps: DesktopEntries.applications.values
        .filter(a => !a.noDisplay && !hidden.includes(a.id))
        .sort((a, b) => a.name.localeCompare(b.name))

    property alias pinned: saved.pinned
    function togglePin(id) {
        pinned = pinned.includes(id) ? pinned.filter(p => p !== id) : [...pinned, id];
        store.writeAdapter();
    }
    function launch(entry) { Quickshell.execDetached(["uwsm", "app", "--", entry.id + ".desktop"]) }
    function icon(entry, fallback) { return Quickshell.iconPath(entry?.icon || fallback || "", "application-x-executable") }

    FileView {
        id: store
        path: Quickshell.statePath("dock.json")
        blockLoading: true
        printErrors: false
        JsonAdapter {
            id: saved
            property list<string> pinned: ["mercure-installer", "org.gnome.Nautilus", "firefox", "kitty", "mercure-hub"]
        }
    }
}
