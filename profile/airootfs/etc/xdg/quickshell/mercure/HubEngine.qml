pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Lien entre Mercure Hub et la commande « mercure » : elle fait tout le travail,
// l'app affiche ses événements et répond « oui » ou « annuler ».
Singleton {
    id: root
    property var packs: []
    property string problem: ""     // la liste n'a pas pu être lue

    // repos, attente (mot de passe), calcul, question, travail, fini, erreur
    property string state: "repos"
    readonly property bool busy: state === "attente" || state === "calcul" || state === "question" || state === "travail"
    property string verb: ""        // installer, retirer, maj
    property string title: ""
    property var plan: ({})
    property string step: ""
    property bool stoppable: false
    property bool stopping: false
    property real progress: -1      // -1 : durée inconnue
    property string detail: ""
    property var result: ({})
    signal finished(bool ok, string message)

    readonly property var steps: ({
        preparation: "Préparation", telechargement: "Téléchargement", verification: "Vérification des paquets",
        instantane: "Instantané du système", paquets: verb === "retirer" ? "Retrait" : "Installation", finitions: "Finitions"
    })

    function bytes(n) { return n >= 1e9 ? (n / 1e9).toFixed(1).replace(".", ",") + " Go" : Math.round(n / 1e6) + " Mo" }

    function start(verb, title, args) {
        if (busy) return;
        root.verb = verb; root.title = title;
        plan = ({}); result = ({}); step = ""; detail = ""; progress = -1; stoppable = false; stopping = false;
        state = "attente";
        run.command = ["pkexec", "/usr/local/bin/mercure", verb, "--json", ...args];
        run.running = true;
    }
    function accept() { if (state === "question") { state = "travail"; run.write("oui\n") } }
    function refuse() { if (state === "question") run.write("non\n") }
    function stop() { if (stoppable && !stopping) { stopping = true; run.write("annuler\n") } }
    function dismiss() { if (!busy) state = "repos" }

    function event(e) {
        if (e.type === "etape") {
            if (e.etape === "calcul") { state = "calcul"; return }
            state = "travail"; step = steps[e.etape] ?? ""; stoppable = e.annulable ?? false; stopping = false;
            progress = -1; detail = "";
        } else if (e.type === "plan") { plan = e; state = "question" }
        else if (e.type === "progres") {
            progress = e.total > 0 ? e.fait / e.total : -1;
            detail = e.nom ?? `${bytes(e.fait)} sur ${bytes(e.total)}`;
        } else if (e.type === "annule") state = "repos";
        else if (e.type === "fini") { result = e; state = "fini"; finished(true, e.message) }
        else if (e.type === "erreur") { result = e; state = "erreur"; finished(false, e.message) }
    }

    Process {
        id: run
        stdinEnabled: true
        stdout: SplitParser {
            onRead: line => {
                try { root.event(JSON.parse(line)) } catch (err) { console.warn("Événement illisible :", line) }
            }
        }
        onExited: code => {
            root.refresh();
            if (!root.busy) return;
            // 126 : fenêtre du mot de passe fermée. 127 : refusé.
            if (code === 126) { root.state = "repos"; return }
            root.result = { message: code === 127 ? "Mot de passe refusé." : "L'opération s'est arrêtée sans réponse.",
                            detail: code === 127 ? "" : "Détail dans /var/log/mercure.log." };
            root.state = "erreur";
            root.finished(false, root.result.message);
        }
    }

    function refresh() { list.running = true }
    Component.onCompleted: refresh()
    Process {
        id: list
        command: ["mercure", "liste", "--json"]
        stdout: StdioCollector {
            onStreamFinished: {
                try { root.packs = JSON.parse(text); root.problem = "" }
                catch (err) { root.problem = "La liste des packs est illisible. Essaie « mercure liste » dans un terminal." }
            }
        }
    }
}
