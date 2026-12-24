import QtQuick
// Suivi d'une opération : mot de passe, confirmation, avancement, résultat.
Item {
    id: root
    readonly property string st: HubEngine.state
    readonly property var plan: HubEngine.plan
    visible: opacity > 0
    opacity: st === "repos" ? 0 : 1
    Behavior on opacity { NumberAnimation { duration: Theme.normal; easing.type: Easing.OutCubic } }

    // Échap et Entrée, comme dans une boîte de dialogue ordinaire
    function back() { if (st === "question") HubEngine.refuse(); else HubEngine.dismiss() }
    function confirm() { if (st === "question") HubEngine.accept(); else HubEngine.dismiss() }

    Rectangle {
        anchors.fill: parent
        radius: 14
        color: "#a0101617"
        MouseArea { anchors.fill: parent; hoverEnabled: true; onWheel: {} }
    }

    Rectangle {
        anchors.centerIn: parent
        width: 460
        height: body.height + 52
        radius: 20
        color: "#1f2a2b"
        border { width: 1; color: Theme.line }

        Column {
            id: body
            x: 26; y: 26
            width: parent.width - 52
            spacing: 16

            Label {
                width: parent.width
                text: root.st === "fini" || root.st === "erreur" ? (HubEngine.result.message ?? "") : HubEngine.title + (root.st === "question" ? " ?" : "")
                color: root.st === "erreur" ? Theme.alert : Theme.text
                font { pixelSize: 18; weight: Font.DemiBold }
                wrapMode: Text.WordWrap
                maximumLineCount: 4
            }

            // Attente et calcul
            Label {
                visible: root.st === "attente" || root.st === "calcul"
                width: parent.width
                text: root.st === "attente" ? "En attente de ton autorisation…" : "Calcul de ce qui va changer…"
                color: Theme.muted
            }

            // Question
            Column {
                visible: root.st === "question"
                width: parent.width
                spacing: 9
                component Line: Row {
                    property alias glyph: g.text
                    property alias text: t.text
                    property color tint: Theme.accent
                    spacing: 12
                    Glyph { id: g; width: 20; color: parent.tint }
                    Label { id: t; width: body.width - 32; wrapMode: Text.WordWrap; maximumLineCount: 3; font.weight: Font.Normal }
                }
                Line {
                    readonly property int n: root.plan.paquets?.length ?? 0
                    readonly property int fresh: root.plan.nouveaux ?? 0
                    glyph: "\udb80\udfd6"
                    text: HubEngine.verb === "retirer"
                        ? (n ? `${n} logiciel${n > 1 ? "s" : ""} à retirer, avec ce qui ne sert plus` : "Aucun logiciel à retirer : tout sert encore ailleurs")
                        : [fresh ? `${fresh} nouveau${fresh > 1 ? "x" : ""} paquet${fresh > 1 ? "s" : ""}` : "", n - fresh ? `${n - fresh} mise${n - fresh > 1 ? "s" : ""} à jour` : ""].filter(x => x).join(" et ")
                }
                Line {
                    visible: root.plan.octets !== undefined
                    glyph: "\udb80\uddda"
                    text: `${HubEngine.bytes(root.plan.octets ?? 0)} à télécharger au plus`
                }
                Line {
                    glyph: root.plan.instantane ? "\udb80\udeda" : "\udb80\udc26"
                    tint: root.plan.instantane ? Theme.accent : Theme.alert
                    text: root.plan.instantane ? "Un instantané du système est créé avant"
                        : root.plan.essai ? "Session d'essai : tout disparaît au redémarrage"
                        : "Pas d'instantané ici : aucun retour arrière possible"
                }
                Line { visible: HubEngine.verb === "retirer"; glyph: "\udb80\ude4b"; text: "Tes fichiers personnels restent" }
                Label {
                    width: parent.width
                    visible: HubEngine.verb !== "installer"
                    text: (root.plan.paquets ?? []).join(", ")
                    color: Theme.muted
                    font { pixelSize: 12; weight: Font.Normal }
                    wrapMode: Text.WordWrap
                    maximumLineCount: 5
                }
            }

            // Avancement
            Column {
                visible: root.st === "travail"
                width: parent.width
                spacing: 10
                Rectangle {
                    id: track
                    width: parent.width; height: 6; radius: 3
                    color: Theme.hover
                    clip: true
                    Rectangle {
                        id: bar
                        readonly property bool unknown: HubEngine.progress < 0
                        height: parent.height; radius: 3
                        color: Theme.accent
                        width: unknown ? track.width * 0.25 : track.width * Math.min(1, HubEngine.progress)
                        Behavior on width { enabled: !bar.unknown; NumberAnimation { duration: 400; easing.type: Easing.OutCubic } }
                        SequentialAnimation on x {
                            running: bar.unknown && root.visible
                            loops: Animation.Infinite
                            onRunningChanged: if (!running) bar.x = 0
                            NumberAnimation { from: -track.width * 0.25; to: track.width; duration: 1300; easing.type: Easing.InOutSine }
                        }
                    }
                }
                Label { width: parent.width; text: HubEngine.stopping ? "Arrêt en cours…" : (HubEngine.step || "Préparation") }
                Label { width: parent.width; text: HubEngine.detail || " "; color: Theme.muted; font { pixelSize: 12; weight: Font.Normal } }
            }

            // Résultat
            Repeater {
                model: root.st === "fini" ? (HubEngine.result.notes ?? []) : []
                Label {
                    required property string modelData
                    width: body.width
                    text: modelData
                    color: Theme.muted
                    font.weight: Font.Normal
                    wrapMode: Text.WordWrap
                    maximumLineCount: 8
                }
            }
            Label {
                width: parent.width
                visible: text && root.st === "fini"
                text: HubEngine.result.session ? "Ferme puis rouvre ta session pour activer tes nouveaux droits."
                    : HubEngine.result.redemarrer ? "Un nouveau noyau est installé : redémarre quand tu peux." : ""
                color: Theme.alert
                wrapMode: Text.WordWrap
                maximumLineCount: 3
            }
            Label {
                width: parent.width
                visible: text && root.st === "erreur"
                text: HubEngine.result.detail ?? ""
                color: Theme.muted
                font { pixelSize: 12; weight: Font.Normal }
                wrapMode: Text.Wrap
                maximumLineCount: 9
            }

            Row {
                anchors.right: parent.right
                spacing: 10
                visible: root.st !== "attente" && root.st !== "calcul" && (root.st !== "travail" || HubEngine.stoppable)
                HubButton { visible: root.st === "question"; text: "Annuler"; onClicked: HubEngine.refuse() }
                HubButton {
                    visible: root.st === "question"
                    primary: true
                    text: ({ installer: "Installer", retirer: "Retirer", maj: "Mettre à jour" })[HubEngine.verb] ?? ""
                    onClicked: HubEngine.accept()
                }
                HubButton { visible: root.st === "travail" && HubEngine.stoppable; enabled: !HubEngine.stopping; text: "Annuler"; onClicked: HubEngine.stop() }
                HubButton { visible: root.st === "fini" || root.st === "erreur"; primary: true; text: "Fermer"; onClicked: HubEngine.dismiss() }
            }
        }
    }
}
