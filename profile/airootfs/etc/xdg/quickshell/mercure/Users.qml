pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Comptes des personnes (pas ceux des services), lus dans /etc/passwd.
Singleton {
    readonly property var all: file.text().split("\n").map(l => l.split(":"))
        .filter(f => f.length > 6 && +f[2] >= 1000 && +f[2] < 60000 && !/(nologin|false)$/.test(f[6]))
        .map(f => ({ login: f[0], name: f[4].split(",")[0] || f[0].charAt(0).toUpperCase() + f[0].slice(1) }))
    readonly property var me: all.filter(u => u.login === Quickshell.env("USER"))
    // pam_faillock bloque le compte dix minutes après trois erreurs.
    function reason(message) {
        return /lock|verrouill|bloqu/i.test(message ?? "") ? "Trop d'essais : compte bloqué pendant dix minutes." : "Mot de passe incorrect.";
    }
    FileView { id: file; path: "/etc/passwd"; blockLoading: true }
}
