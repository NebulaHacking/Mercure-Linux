//@ pragma AppId mercure-hub
//@ pragma IconTheme Papirus-Dark
import QtQuick
import Quickshell
import Quickshell.Io

// Mercure Hub : les tool packs et les mises à jour, à la souris.
ShellRoot {
    id: hub
    property string page: ""       // identifiant d'un pack, ou « maj »
    readonly property var pack: HubEngine.packs.find(p => p.id === page) ?? null
    property var picks: ({})       // choix en cours, par pack
    readonly property var chosen: pack ? (picks[pack.id] ?? []).filter(i => pack.composants.some(c => c.id === i && !c.installe)) : []
    readonly property var free: pack ? pack.composants.filter(c => !c.installe) : []

    function pick(ids) { picks = Object.assign({}, picks, { [pack.id]: ids }) }
    function toggle(id) { pick(chosen.includes(id) ? chosen.filter(i => i !== id) : [...chosen, id]) }
    function label(c) { return c.nom.split(" : ")[0] }

    Connections {
        target: HubEngine
        function onPacksChanged() {
            // Un pack encore vide s'ouvre avec ses composants recommandés déjà cochés.
            const p = Object.assign({}, hub.picks);
            for (const k of HubEngine.packs)
                if (p[k.id] === undefined)
                    p[k.id] = k.composants.some(c => c.installe) ? [] : k.composants.filter(c => c.recommande).map(c => c.id);
            hub.picks = p;
            if (!hub.page && HubEngine.packs.length) hub.page = HubEngine.packs[0].id;
        }
        function onFinished(ok, message) {
            if (ok && HubEngine.verb === "installer" && hub.pack) hub.pick([]);
            if (!win.visible) {   // fenêtre fermée pendant le travail
                notify.command = ["notify-send", "-a", "Mercure Hub", "-i", "/usr/share/mercure/hub.svg", HubEngine.title, message];
                notify.running = true;
            }
        }
    }

    // On ne quitte qu'une fois la notification partie.
    Process { id: notify; onExited: if (!win.visible) Qt.quit() }

    IpcHandler {
        target: "hub"
        function ouvrir(): void { win.visible = false; win.visible = true }
    }

    FloatingWindow {
        id: win
        title: "Mercure Hub"
        implicitWidth: 1080
        implicitHeight: 720
        minimumSize: Qt.size(820, 560)
        color: "transparent"
        // Fermer pendant une opération la laisse finir ; une notification donne le résultat.
        onClosed: quit()
        function quit() {
            if (HubEngine.state === "question") HubEngine.refuse();
            if (HubEngine.state === "travail" || HubEngine.state === "calcul") visible = false; else Qt.quit();
        }

        Rectangle {
            anchors.fill: parent
            color: "#d0182021"
            focus: true
            Keys.onEscapePressed: dialog.back()
            Keys.onReturnPressed: dialog.confirm()
            Keys.onEnterPressed: dialog.confirm()

            // ── Colonne de gauche
            Rectangle {
                id: side
                width: 236; height: parent.height
                color: "#30000000"
                Row {
                    x: 22; y: 24; spacing: 12
                    Image { source: "/usr/share/mercure/hub.svg"; sourceSize: Qt.size(68, 68); width: 34; height: 34 }
                    Label { height: 34; text: "Mercure Hub"; font { pixelSize: 16; weight: Font.DemiBold } }
                }
                component Tab: Press {
                    property string page
                    property alias glyph: g.text
                    property alias text: t.text
                    property alias count: n.text
                    width: side.width - 24; height: 42
                    base: hub.page === page ? Theme.hover : "transparent"
                    hot: hub.page === page ? Theme.hover : Theme.raised
                    onClicked: hub.page = page
                    Glyph { id: g; x: 12; width: 22; height: parent.height; font.pixelSize: 18; color: hub.page === parent.page ? Theme.accent : Theme.muted }
                    Label { id: t; x: 46; height: parent.height; width: parent.width - 86 }
                    Label { id: n; anchors { right: parent.right; rightMargin: 14 }
                    height: parent.height; color: Theme.muted; font.pixelSize: 12 }
                }
                Column {
                    x: 12; y: 84; spacing: 4
                    Repeater {
                        model: HubEngine.packs
                        Tab {
                            required property var modelData
                            readonly property int done: modelData.composants.filter(c => c.installe).length
                            page: modelData.id; glyph: modelData.glyphe; text: modelData.nom
                            count: done || ""
                        }
                    }
                }
                Tab { x: 12; anchors { bottom: parent.bottom; bottomMargin: 14 }
                    page: "maj"; glyph: "\udb81\udeb0"; text: "Mises à jour" }
            }

            // ── Un pack
            Item {
                anchors { left: side.right; right: parent.right; top: parent.top; bottom: parent.bottom; margins: 28 }
                visible: hub.pack !== null
                Label { id: head; text: hub.pack?.nom ?? ""; font { pixelSize: 26; weight: Font.DemiBold } }
                Label {
                    id: about
                    anchors { top: head.bottom; topMargin: 6; left: parent.left; right: parent.right }
                    text: hub.pack?.description ?? ""
                    color: Theme.muted
                    font { pixelSize: 14; weight: Font.Normal }
                    wrapMode: Text.WordWrap; maximumLineCount: 2
                }
                GridView {
                    id: grid
                    anchors { top: about.bottom; topMargin: 20; left: parent.left; right: parent.right; rightMargin: -12; bottom: foot.top; bottomMargin: 14 }
                    clip: true
                    cellWidth: Math.floor(width / (width > 700 ? 2 : 1)); cellHeight: 88
                    boundsBehavior: Flickable.StopAtBounds
                    model: hub.pack?.composants ?? []
                    delegate: Item {
                        id: cell
                        required property var modelData
                        width: grid.cellWidth; height: grid.cellHeight
                        HubItem {
                            width: parent.width - 12; height: parent.height - 12
                            modelData: cell.modelData
                            picked: hub.chosen.includes(cell.modelData.id)
                            onToggled: hub.toggle(cell.modelData.id)
                            onRemoved: HubEngine.start("retirer", `Retirer « ${hub.label(cell.modelData)} »`, [hub.pack.id, cell.modelData.id])
                        }
                    }
                }
                Rectangle {   // il reste des composants plus bas
                    visible: grid.contentHeight - grid.contentY > grid.height + 4
                    anchors { left: grid.left; right: grid.right; bottom: grid.bottom }
                    height: 28
                    gradient: Gradient { GradientStop { position: 0; color: "#00182021" } GradientStop { position: 1; color: "#e0182021" } }
                }
                Item {
                    id: foot
                    anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                    height: 40
                    Row {
                        height: parent.height
                        spacing: 10
                        visible: hub.free.length > 0
                        HubButton {
                            readonly property bool all: hub.chosen.length === hub.free.length
                            text: all ? "Tout décocher" : "Tout cocher"
                            onClicked: hub.pick(all ? [] : hub.free.map(c => c.id))
                        }
                    }
                    Label { visible: hub.free.length === 0; height: parent.height; text: "Tout le pack est installé."; color: Theme.muted }
                    HubButton {
                        anchors.right: parent.right
                        visible: hub.free.length > 0
                        primary: true
                        enabled: hub.chosen.length > 0
                        glyph: "\udb80\uddda"
                        readonly property int n: hub.chosen.length
                        text: n ? `Installer ${n} composant${n > 1 ? "s" : ""}` : "Installer"
                        onClicked: HubEngine.start("installer", n > 1 ? `Installer ${n} composants` : `Installer « ${hub.label(hub.pack.composants.find(c => c.id === hub.chosen[0]))} »`, [hub.pack.id, ...hub.chosen])
                    }
                }
            }

            // ── Mises à jour
            Column {
                visible: hub.page === "maj"
                anchors { left: side.right; right: parent.right; top: parent.top; margins: 28 }
                spacing: 6
                Label { text: "Mises à jour"; font { pixelSize: 26; weight: Font.DemiBold } }
                Label {
                    width: parent.width
                    text: "Tout le système et tous les packs se mettent à jour ensemble. Rien ne change avant ta confirmation."
                    color: Theme.muted
                    font { pixelSize: 14; weight: Font.Normal }
                    wrapMode: Text.WordWrap; maximumLineCount: 3
                }
                Item { width: 1; height: 14 }
                HubButton { primary: true; glyph: "\udb81\udeb0"; text: "Rechercher les mises à jour"; onClicked: HubEngine.start("maj", "Mise à jour du système", []) }
            }

            Label {
                visible: HubEngine.problem
                anchors { left: side.right; right: parent.right; margins: 28; verticalCenter: parent.verticalCenter }
                text: HubEngine.problem; color: Theme.alert; wrapMode: Text.WordWrap; maximumLineCount: 4
            }
            HubDialog { id: dialog; anchors.fill: parent }
            Press {
                anchors { top: parent.top; right: parent.right; margins: 14 }
                width: 32; height: 32; radius: 16
                onClicked: win.quit()
                Glyph { anchors.centerIn: parent; text: "\udb80\udd56"; color: Theme.muted }
            }
        }
    }
}
