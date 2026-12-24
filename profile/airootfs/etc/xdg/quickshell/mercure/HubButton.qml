import QtQuick
// Bouton de Mercure Hub. « primary » : l'action principale de l'écran.
Press {
    id: b
    property string text
    property string glyph
    property bool primary: false
    implicitWidth: row.width + 34
    implicitHeight: 38
    opacity: enabled ? 1 : 0.4
    base: primary ? Theme.accent : Theme.raised
    hot: primary ? Qt.lighter(Theme.accent, 1.12) : Theme.hover
    border { width: primary ? 0 : 1; color: Theme.line }
    Row {
        id: row
        anchors.centerIn: parent
        spacing: 9
        Glyph { visible: b.glyph; text: b.glyph; color: b.primary ? Theme.ink : Theme.text; anchors.verticalCenter: parent.verticalCenter }
        Label { text: b.text; color: b.primary ? Theme.ink : Theme.text; font.weight: Font.DemiBold; anchors.verticalCenter: parent.verticalCenter }
    }
}
