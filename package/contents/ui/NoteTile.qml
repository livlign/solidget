import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.plasmoid

// A note typed straight onto the dashboard, saved shortly after you stop typing.
GlassTile {
    id: tile
    required property var app

    // A sticky note, not a document: keeps the config file small.
    readonly property int maxLength: 4000

    title: i18n("Note")
    subtitle: edit.activeFocus ? i18n("Typing…") : ""
    accent: app.accent("note")
    accent2: app.accent2("note")
    level: 0.25

    Timer {
        id: saveTimer
        interval: 800
        onTriggered: Plasmoid.configuration.noteText = edit.text.slice(0, tile.maxLength)
    }

    Flickable {
        id: flick
        anchors.fill: parent
        contentWidth: width
        contentHeight: edit.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        interactive: !app.editing

        TextEdit {
            id: edit
            textFormat: TextEdit.PlainText
            width: flick.width
            text: Plasmoid.configuration.noteText
            wrapMode: TextEdit.Wrap
            color: Kirigami.Theme.textColor
            selectionColor: tile.accent
            font.pixelSize: Math.max(Kirigami.Theme.defaultFont.pixelSize, tile.u * 0.95)
            font.family: tile.numberFamily || Kirigami.Theme.defaultFont.family
            enabled: !app.editing
            onTextChanged: if (activeFocus) saveTimer.restart()
            onActiveFocusChanged: if (!activeFocus) Plasmoid.configuration.noteText = text.slice(0, tile.maxLength)

            // Empty: an invitation, and a few ways to start (as room allows).
            ColumnLayout {
                visible: edit.text === "" && !edit.activeFocus && !app.editing
                width: edit.width
                spacing: tile.u * 0.35
                PlasmaComponents.Label {
                    textFormat: Text.PlainText
                    text: starters.count ? i18n("Write anything. Or start with:") : i18n("Click to write a note…")
                    opacity: 0.5
                    font: edit.font
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                }
                Repeater {
                    id: starters
                    readonly property real rowH: tile.u * 1.8
                    model: [i18n("Today I want to…"), i18n("To buy:"), i18n("Don't forget:")]
                        .slice(0, Math.max(0, Math.floor((flick.height - tile.u * 1.6) / (rowH + tile.u * 0.35))))
                    QQC2.AbstractButton {
                        id: starter
                        required property string modelData
                        hoverEnabled: true
                        Layout.fillWidth: true
                        implicitHeight: starters.rowH
                        leftPadding: tile.u * 0.6
                        rightPadding: tile.u * 0.6
                        Accessible.name: modelData
                        onClicked: {
                            edit.text = modelData + (modelData.slice(-1) === "…" ? "" : "\n");
                            edit.forceActiveFocus();
                            edit.cursorPosition = edit.text.length;
                            saveTimer.restart();
                        }
                        background: Rectangle {
                            radius: tile.radius > 0 ? Math.min(height / 2, tile.u * 0.5) : 0
                            color: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, starter.hovered ? 0.08 : 0)
                            border.width: 1
                            border.color: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, starter.hovered ? 0.35 : 0.16)
                        }
                        contentItem: PlasmaComponents.Label {
                            textFormat: Text.PlainText
                            text: starter.modelData
                            verticalAlignment: Text.AlignVCenter
                            opacity: starter.hovered ? 0.95 : 0.65
                            font.pixelSize: edit.font.pixelSize * 0.9
                            font.family: edit.font.family
                            elide: Text.ElideRight
                        }
                    }
                }
            }
        }
    }
}
