import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pam

// Verrouillage : Super + L, panneau, inactivité, mise en veille.
// Le compositeur garde l'écran fermé même si le shell plante ; au redémarrage,
// le shell retrouve la marque ci-dessous et reprend le verrou.
Scope {
    id: root
    property bool locked: mark.text().length > 0
    property bool sleeping: false
    property string error: ""
    readonly property bool live: liveMark.text().includes("archisobasedir")
    property string secret: ""
    property string notice: ""

    function lock() { if (!locked) { error = ""; Ui.launcher = false; Ui.panel = false; locked = true; mark.setText("1") } }
    function unlock() { locked = false; mark.setText("") }
    function check(password) {
        if (pam.active) return;
        error = ""; notice = ""; secret = password;
        if (!pam.start()) error = "Vérification impossible. Réessaie.";
    }

    FileView { id: mark; path: Quickshell.env("XDG_RUNTIME_DIR") + "/mercure-verrou"; blockLoading: true; blockWrites: true; printErrors: false }
    FileView { id: liveMark; path: "/proc/cmdline"; blockLoading: true; printErrors: false }

    Connections { target: Ui; function onLockRequested() { root.lock() } }

    PamContext {
        id: pam
        config: "login"
        onPamMessage: {
            if (responseRequired) { const s = root.secret; root.secret = ""; respond(s) }
            else if (message) root.notice = message;
        }
        onCompleted: result => {
            root.secret = "";
            if (result === PamResult.Success) root.unlock();
            else root.error = Users.reason(root.notice);
        }
    }

    WlSessionLock {
        id: session
        locked: root.locked
        WlSessionLockSurface {
            color: "#14191a"
            LoginView {
                id: view
                anchors.fill: parent
                users: Users.me
                action: "Session verrouillée"
                busy: pam.active
                error: root.error
                onSubmitted: password => root.check(password)
                onEdited: root.error = ""
                Component.onCompleted: focusInput()
            }
        }
    }

    // Inactivité : verrou à 10 minutes, écran éteint à 11. Une vidéo en lecture l'empêche.
    IdleMonitor { enabled: !root.live; timeout: 600; respectInhibitors: true; onIsIdleChanged: if (isIdle) root.lock() }
    IdleMonitor {
        enabled: !root.live; timeout: 660; respectInhibitors: true
        onIsIdleChanged: Quickshell.execDetached(["hyprctl", "dispatch", `hl.dsp.dpms({ action = "${isIdle ? "off" : "on"}" })`])
    }

    // logind : « loginctl lock-session », capot fermé, mise en veille.
    Process {
        running: true
        command: ["gdbus", "monitor", "--system", "--dest", "org.freedesktop.login1"]
        stdout: SplitParser {
            onRead: line => {
                if (line.includes("login1.Session.Lock ")) root.lock();
                else if (line.includes("PrepareForSleep (true")) { root.sleeping = true; root.lock() }
                else if (line.includes("PrepareForSleep (false")) root.sleeping = false;
            }
        }
    }
    // La veille attend que l'écran soit vraiment verrouillé.
    Process {
        running: !(root.sleeping && session.secure)
        command: ["systemd-inhibit", "--what=sleep", "--mode=delay", "--who=Mercure", "--why=Verrouiller avant la veille", "sleep", "infinity"]
    }
}
