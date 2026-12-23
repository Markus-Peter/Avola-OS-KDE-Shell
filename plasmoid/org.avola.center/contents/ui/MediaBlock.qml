// Media player controls for whatever is playing (any MPRIS player: Firefox,
// Spotify, …) – through the module Plasma's own media widget uses.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami
import org.kde.plasma.private.mpris as Mpris

ColumnLayout {
    id: media
    property var app
    property var card

    spacing: Kirigami.Units.smallSpacing * 2

    Mpris.Mpris2Model { id: mpris }

    readonly property var player: mpris.currentPlayer
    readonly property bool hasPlayer: !!player
    readonly property bool playing: hasPlayer && player.playbackStatus === Mpris.PlaybackStatus.Playing

    RowLayout {
        Layout.fillWidth: true
        spacing: Kirigami.Units.largeSpacing

        Rectangle {
            Layout.preferredWidth: Kirigami.Units.gridUnit * 4
            Layout.preferredHeight: Kirigami.Units.gridUnit * 4
            radius: (Kirigami.Units.cornerRadius || 5) * 1.6
            color: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.08)
            clip: true

            Image {
                id: art
                anchors.fill: parent
                source: media.hasPlayer && media.player.artUrl ? media.player.artUrl : ""
                fillMode: Image.PreserveAspectCrop
                visible: status === Image.Ready
                asynchronous: true
            }
            Kirigami.Icon {
                anchors.centerIn: parent
                width: Kirigami.Units.iconSizes.medium
                height: width
                source: media.hasPlayer && media.player.iconName ? media.player.iconName : "media-default-album"
                visible: art.status !== Image.Ready
                opacity: 0.6
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0
            PlasmaComponents.Label {
                Layout.fillWidth: true
                text: media.hasPlayer ? (media.player.track || media.player.identity || "") : i18n("Nothing playing")
                font.weight: Font.DemiBold
                elide: Text.ElideRight
                maximumLineCount: 2
                wrapMode: Text.Wrap
            }
            PlasmaComponents.Label {
                Layout.fillWidth: true
                visible: media.hasPlayer && !!media.player.artist
                text: media.hasPlayer ? (media.player.artist || "") : ""
                opacity: 0.7
                elide: Text.ElideRight
            }
        }
    }

    RowLayout {
        Layout.alignment: Qt.AlignHCenter
        spacing: Kirigami.Units.largeSpacing
        enabled: media.hasPlayer

        PlasmaComponents.ToolButton {
            icon.name: "media-skip-backward"
            enabled: media.hasPlayer && media.player.canGoPrevious
            onClicked: media.player.Previous()
        }
        PlasmaComponents.ToolButton {
            icon.name: media.playing ? "media-playback-pause" : "media-playback-start"
            icon.width: Kirigami.Units.iconSizes.medium
            icon.height: Kirigami.Units.iconSizes.medium
            enabled: media.hasPlayer && (media.playing ? media.player.canPause : media.player.canPlay)
            onClicked: media.player.PlayPause()
        }
        PlasmaComponents.ToolButton {
            icon.name: "media-skip-forward"
            enabled: media.hasPlayer && media.player.canGoNext
            onClicked: media.player.Next()
        }
    }

    Item { Layout.fillHeight: true }
}
