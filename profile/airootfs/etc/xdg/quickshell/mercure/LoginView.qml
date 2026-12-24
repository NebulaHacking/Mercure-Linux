import QtQuick
import Quickshell

// Écran commun au verrouillage et à la connexion : horloge, nom, mot de passe.
Rectangle {
    id: root
    property var users: []            // plusieurs comptes : on peut choisir
    property int current: 0
    readonly property var user: users[current] ?? { login: "", name: "" }
    property string action            // texte d'aide sous le champ
    property bool busy: false
    property string error: ""
    default property alias extra: corner.data
    signal submitted(string password)
    signal edited                     // la personne reprend sa saisie : l'erreur s'efface
    function focusInput() { input.forceActiveFocus() }
    function reset() { input.text = "" }
    onErrorChanged: if (error) { input.text = ""; shake.restart(); focusInput() }

    color: "#14191a"
    readonly property bool typing: input.text.length > 0 || busy || error !== ""

    Image { anchors.fill: parent; source: "file:///usr/share/mercure/wallpapers/brume.jpg"; sourceSize: Qt.size(width, height); fillMode: Image.PreserveAspectCrop }
    Image {
        anchors.fill: parent
        source: "file:///usr/share/mercure/wallpapers/brume-floue.jpg"
        fillMode: Image.PreserveAspectCrop; smooth: true
        opacity: root.typing ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 320; easing.type: Easing.OutCubic } }
    }
    Rectangle {
        anchors.fill: parent
        gradient: Gradient { GradientStop { position: 0; color: "#50101617" } GradientStop { position: 0.45; color: "#30101617" } GradientStop { position: 1; color: "#a0101617" } }
    }
    MouseArea { anchors.fill: parent; onClicked: root.focusInput() }

    SystemClock { id: clock; precision: SystemClock.Minutes }
    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height * 0.17
        spacing: 2
        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            text: clock.date.toLocaleString(Qt.locale("fr_CH"), "HH:mm")
            font { pixelSize: 120; weight: Font.Light; letterSpacing: -3 }
        }
        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            text: clock.date.toLocaleString(Qt.locale("fr_CH"), "dddd d MMMM")
            font { pixelSize: 20; weight: Font.Normal }
        }
    }

    Column {
        id: form
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height * 0.62
        width: 340
        spacing: 16
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 8
            Repeater {
                model: root.users
                Press {
                    id: chip
                    required property var modelData
                    required property int index
                    readonly property bool on: index === root.current
                    width: name.width + 32; height: 36; radius: 18
                    base: on && root.users.length > 1 ? Theme.hover : "transparent"
                    hot: root.users.length > 1 ? Theme.hover : "transparent"
                    onClicked: { if (!root.busy) { root.current = index; root.edited(); root.reset() } root.focusInput() }
                    Label { id: name; anchors.centerIn: parent; text: chip.modelData.name; color: chip.on ? Theme.text : Theme.muted; font { pixelSize: 17; weight: Font.DemiBold } }
                }
            }
        }
        Rectangle {
            id: field
            width: parent.width; height: 50; radius: 25
            color: Theme.glassStrong
            border { width: 1; color: root.error ? Theme.alert : input.text ? Theme.accent : Theme.line }
            SequentialAnimation {
                id: shake
                NumberAnimation { target: field; property: "x"; to: 9; duration: 55 }
                NumberAnimation { target: field; property: "x"; to: -8; duration: 75 }
                NumberAnimation { target: field; property: "x"; to: 5; duration: 70 }
                NumberAnimation { target: field; property: "x"; to: 0; duration: 60 }
            }
            TextInput {
                id: input
                anchors { left: parent.left; leftMargin: 22; right: go.left; rightMargin: 8; top: parent.top; bottom: parent.bottom }
                verticalAlignment: TextInput.AlignVCenter
                echoMode: TextInput.Password
                inputMethodHints: Qt.ImhSensitiveData
                color: Theme.text; selectionColor: Theme.accent; selectedTextColor: Theme.ink
                font { family: Theme.font; pixelSize: 16 }
                clip: true
                focus: true
                readOnly: root.busy
                onTextEdited: root.edited()
                Keys.onReturnPressed: root.go()
                Keys.onEnterPressed: root.go()
                Keys.onEscapePressed: { text = ""; root.edited() }
                Label { anchors.fill: parent; visible: !input.text; text: "Mot de passe"; color: Theme.muted; font { pixelSize: 16; weight: Font.Normal } }
            }
            Press {
                id: go
                anchors { right: parent.right; rightMargin: 7; verticalCenter: parent.verticalCenter }
                width: 36; height: 36; radius: 18
                enabled: !root.busy
                base: input.text ? Theme.accent : Theme.hover
                hot: Theme.accent
                onClicked: root.go()
                Glyph { anchors.centerIn: parent; text: root.busy ? "\udb80\uddd8" : "\udb80\udc54"; font.pixelSize: 18; color: input.text || go.hovered ? Theme.ink : Theme.text }
            }
        }
        Label {
            width: parent.width; height: 36
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignTop
            text: root.error || (root.busy ? "Vérification…" : root.action)
            color: root.error ? Theme.alert : Theme.muted
            wrapMode: Text.WordWrap; maximumLineCount: 2
        }
    }
    function go() { if (!busy) submitted(input.text) }

    Row { id: corner; anchors { right: parent.right; bottom: parent.bottom; margins: 28 } spacing: 10 }
}
