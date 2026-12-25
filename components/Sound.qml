import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Pipewire

// Volume output: klik = mute/unmute, scroll = ubah volume 2%.
Card {
    id: root

    // Root mengikuti RowLayout yang sudah diputar -90°.
    width: layout.implicitHeight
    height: layout.implicitWidth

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

    // RowLayout: ikon dan teks sejajar di satu garis; setelah diputar -90°
    // keduanya tersusun vertikal di tengah (ikon di bawah, teks di atas).
    RowLayout {
        id: layout
        anchors.centerIn: parent
        rotation: -90
        spacing: root.hovered ? 5 : 0

        Behavior on spacing {
            NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
        }

        Text {
            Layout.alignment: Qt.AlignVCenter
            text: root.icon
            color: root.theme.accent
            font.family: root.theme.fontFamily
            font.pixelSize: 18
        }

        // Teks muncul ke atas dari ikon saat hover (ter-clip sampai lebarnya).
        Item {
            id: reveal
            property real revealWidth: root.hovered ? value.implicitWidth : 0

            Layout.alignment: Qt.AlignVCenter
            Layout.preferredWidth: revealWidth
            Layout.preferredHeight: value.implicitHeight
            clip: true

            Behavior on revealWidth {
                NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
            }

            Text {
                id: value
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                text: !root.ready ? "--%" : root.muted ? "Muted" : root.volume + "%"
                color: root.muted ? root.accent : root.theme.text
                font.family: root.theme.fontFamily
                font.pixelSize: 19
                font.weight: Font.DemiBold
            }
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
