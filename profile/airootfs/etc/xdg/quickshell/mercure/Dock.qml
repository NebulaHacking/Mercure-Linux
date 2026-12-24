import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Widgets

// Visible sur un espace vide ; sinon il s'efface et revient au bord bas de l'écran.
PanelWindow {
    id: dock
    anchors { bottom: true; left: true; right: true }
    implicitHeight: 128
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.namespace: "mercure-dock"
    mask: Region { item: zone }

    readonly property var here: Hyprland.monitorFor(screen)?.activeWorkspace
    readonly property bool free: (here?.toplevels.values.length ?? 0) === 0
    property bool held: false
    readonly property bool shown: !Ui.launcher && (free || held)

    // Une entrée par application : d'abord les épinglées, puis les autres ouvertes.
    readonly property var items: {
        const known = DesktopEntries.applications.values;   // se remplit après le démarrage
        const out = Ui.pinned.map(id => ({ id: id, entry: known.find(a => a.id === id), windows: [] })).filter(i => i.entry);
        for (const w of ToplevelManager.toplevels.values) {
            const e = DesktopEntries.heuristicLookup(w.appId);
            const id = e?.id ?? w.appId;
            let it = out.find(i => i.id === id);
            if (!it) out.push(it = { id: id, entry: e, windows: [] });
            it.windows.push(w);
        }
        return out;
    }

    Item {
        id: zone
        anchors { bottom: parent.bottom; horizontalCenter: parent.horizontalCenter }
        width: dock.shown ? plate.width + 24 : Math.min(720, parent.width * 0.5)
        height: dock.shown ? plate.height + 14 : 3
        HoverHandler {
            onHoveredChanged: { if (hovered) { leave.stop(); dock.held = true } else leave.restart() }
        }
        Timer { id: leave; interval: 450; onTriggered: dock.held = false }
    }

    Glass {
        id: plate
        anchors.horizontalCenter: parent.horizontalCenter
        width: row.width + 20
        height: 66
        radius: 22
        color: "#c22b3738"
        y: dock.shown ? dock.height - height - 12 : dock.height + 4
        opacity: dock.shown ? 1 : 0
        Behavior on y { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }
        Behavior on opacity { NumberAnimation { duration: Theme.normal } }
        Behavior on width { NumberAnimation { duration: Theme.normal; easing.type: Easing.OutCubic } }

        Row {
            id: row
            anchors.centerIn: parent
            spacing: 4

            DockItem {
                name: "Applications"
                source: "file:///usr/share/mercure/mercure.svg"
                onClicked: Ui.launcher = true
            }
            Rectangle {
                width: 1; height: 30; color: Theme.line
                anchors.verticalCenter: parent.verticalCenter
            }
            Repeater {
                model: ScriptModel { values: dock.items; objectProp: "id" }
                DockItem {
                    required property var modelData
                    readonly property var windows: modelData.windows
                    name: modelData.entry?.name ?? modelData.id
                    source: Ui.icon(modelData.entry, modelData.id)
                    count: windows.length
                    active: windows.some(w => w.activated)
                    onClicked: m => {
                        if (m.button === Qt.RightButton) { Ui.togglePin(modelData.id); return }
                        if (m.button === Qt.MiddleButton || windows.length === 0) {
                            if (modelData.entry) Ui.launch(modelData.entry);
                            return;
                        }
                        const i = windows.findIndex(w => w.activated);
                        windows[(i + 1) % windows.length].activate();
                    }
                }
            }
        }
    }
}
