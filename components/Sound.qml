import QtQuick
import Quickshell.Services.Pipewire

// Volume output: klik = mute/unmute, scroll = ubah volume 2%.
Card {
    id: root

    height: 64

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var audio: sink ? sink.audio : null
    readonly property bool ready: audio !== null
    readonly property bool muted: ready ? audio.muted : false
    readonly property int volume: ready ? Math.round(audio.volume * 100) : 0

    accent: !ready ? theme.muted : muted ? theme.red : theme.blue

    readonly property string icon: {
        if (!ready) return "";
        if (muted || volume === 0) return "󰖁";
        if (volume < 34) return "";
        if (volume < 67) return "";
        return "";
    }

    // Pipewire butuh tracker supaya properti audio.* bisa dibaca/diubah.
    PwObjectTracker {
        objects: [Pipewire.defaultAudioSink]
    }

    function toggleMute() {
        if (root.audio) root.audio.muted = !root.audio.muted;
    }

    function changeVolume(step) {
        if (!root.audio) return;
        root.audio.volume = Math.max(0, Math.min(1, root.audio.volume + step));
        if (root.audio.volume > 0 && root.audio.muted) root.audio.muted = false;
    }

    Column {
        anchors.centerIn: parent
        spacing: 2

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.icon
            color: root.theme.accent
            font.family: root.theme.fontFamily
            font.pixelSize: 22
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: !root.ready ? "--%" : root.muted ? "Muted" : root.volume + "%"
            color: root.muted ? root.accent : root.theme.text
            font.family: root.theme.fontFamily
            font.pixelSize: 13
            font.weight: Font.DemiBold
        }
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton
        cursorShape: Qt.PointingHandCursor

        onClicked: root.toggleMute()

        onWheel: (wheel) => {
            root.changeVolume(wheel.angleDelta.y > 0 ? 0.02 : -0.02);
        }
    }
}
