import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets

PanelWindow {
    id: win
    screen: Ui.screen
    visible: Ui.launcher || card.opacity > 0
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "mercure-launcher"
    WlrLayershell.keyboardFocus: Ui.launcher ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    // Recherche sans accents ni majuscules ; le début du nom passe en premier.
    function plain(s) { return (s ?? "").normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLowerCase() }
    function rank(a, q) {
        const n = plain(a.name);
        if (n.startsWith(q)) return 0;
        if (n.includes(q)) return 1;
        return plain([a.genericName, a.comment, a.id, ...a.keywords].join(" ")).includes(q) ? 2 : -1;
    }
    readonly property var results: {
        const q = plain(input.text.trim());
        if (!q) return Ui.apps;
        return Ui.apps.map(a => ({ a: a, r: rank(a, q) })).filter(x => x.r >= 0)
            .sort((x, y) => x.r - y.r).map(x => x.a);
    }
    onResultsChanged: Qt.callLater(() => grid.currentIndex = 0)
    function open(entry) { if (entry) { Ui.launch(entry); Ui.launcher = false } }

    Connections {
        target: Ui
        function onLauncherChanged() {
            if (Ui.launcher) { input.text = ""; grid.currentIndex = 0; input.forceActiveFocus() }
        }
    }

    Rectangle {
        anchors.fill: parent
        color: "#000000"
        opacity: card.opacity * 0.18
        MouseArea { anchors.fill: parent; onClicked: Ui.launcher = false }
    }

    Glass {
        id: card
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height * 0.17 + (Ui.launcher ? 0 : 14)
        width: 680
        height: 112 + 126 * Math.max(1, Math.min(3, Math.ceil(win.results.length / 5)))
        Behavior on height { NumberAnimation { duration: Theme.normal; easing.type: Easing.OutCubic } }
        radius: 26
        opacity: Ui.launcher ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.normal; easing.type: Easing.OutCubic } }
        Behavior on y { NumberAnimation { duration: Theme.normal; easing.type: Easing.OutCubic } }
        MouseArea { anchors.fill: parent }

        Glyph {
            id: lens
            x: 30; y: 22; height: 36
            text: "\udb80\udf49"; font.pixelSize: 20; color: Theme.muted
        }
        TextInput {
            id: input
            anchors { left: lens.right; right: parent.right; leftMargin: 14; rightMargin: 30; verticalCenter: lens.verticalCenter }
            color: Theme.text
            selectionColor: Theme.accent
            selectedTextColor: Theme.ink
            font { family: Theme.font; pixelSize: 20 }
            clip: true
            focus: true
            Keys.onEscapePressed: Ui.launcher = false
            Keys.onReturnPressed: win.open(win.results[grid.currentIndex] ?? win.results[0])
            Keys.onEnterPressed: win.open(win.results[grid.currentIndex] ?? win.results[0])
            Keys.onDownPressed: grid.moveCurrentIndexDown()
            Keys.onUpPressed: grid.moveCurrentIndexUp()
            Keys.onTabPressed: grid.moveCurrentIndexRight()
            Keys.onBacktabPressed: grid.moveCurrentIndexLeft()
            Keys.onLeftPressed: e => { if (text) e.accepted = false; else grid.moveCurrentIndexLeft() }
            Keys.onRightPressed: e => { if (cursorPosition < text.length) e.accepted = false; else grid.moveCurrentIndexRight() }
            Label {
                anchors.fill: parent
                visible: !input.text
                text: "Rechercher une application"
                color: Theme.muted
                font { pixelSize: 20; weight: Font.Normal }
            }
        }
        Rectangle { x: 24; y: 76; width: parent.width - 48; height: 1; color: Theme.line }

        GridView {
            id: grid
            anchors { fill: parent; topMargin: 90; leftMargin: 25; rightMargin: 25; bottomMargin: 18 }
            clip: true
            cellWidth: 126; cellHeight: 126
            boundsBehavior: Flickable.StopAtBounds
            model: ScriptModel { values: win.results }
            highlightMoveDuration: Theme.fast
            highlight: Rectangle { radius: 16; color: Theme.hover; border { width: 1; color: Theme.line } }
            delegate: Item {
                id: cell
                required property var modelData
                required property int index
                width: 126; height: 126
                IconImage {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 18; implicitSize: 52
                    source: Ui.icon(cell.modelData)
                }
                Label {
                    x: 8; y: 80; width: parent.width - 16; height: 34
                    text: cell.modelData.name
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignTop
                    wrapMode: Text.Wrap; maximumLineCount: 2
                    font.pixelSize: 12
                }
                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onPositionChanged: grid.currentIndex = cell.index
                    onClicked: win.open(cell.modelData)
                }
            }
        }
        Label {
            anchors.centerIn: grid
            visible: win.results.length === 0
            text: "Aucune application ne correspond."
            color: Theme.muted
        }
    }
}
