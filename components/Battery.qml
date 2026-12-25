import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.UPower

// Baterai: ikon berubah sesuai persentase, warna berubah saat low/charging.
// Teks persentase muncul ke atas dari ikon saat hover; popup menampilkan
// perkiraan waktu menuju 10% (atau habis bila tidak masuk akal).
Card {
    id: root

    // Root mengikuti RowLayout yang sudah diputar -90°.
    width: layout.implicitHeight
    height: layout.implicitWidth

    readonly property var device: UPower.displayDevice
    readonly property bool ready: device !== null && device.ready
    // UPower mengembalikan persentase dalam skala 0..1.
    readonly property int percent: ready ? Math.round(device.percentage * 100) : 0
    readonly property int state: ready ? device.state : UPowerDeviceState.Unknown
    readonly property bool charging: state === UPowerDeviceState.Charging
    readonly property bool full: state === UPowerDeviceState.FullyCharged
    readonly property bool critical: ready && percent <= 10 && !charging
    readonly property bool warning: ready && percent <= 20 && !charging

    accent: !ready ? theme.muted : charging ? theme.green : critical ? theme.red : warning ? theme.yellow : theme.green

    readonly property string icon: {
        if (!ready) return "";
        if (charging) return "";
        if (full || percent > 80) return "";
        if (percent > 60) return "";
        if (percent > 40) return "";
        if (percent > 20) return "";
        return "";
    }

    readonly property real secondsToEmpty: {
        if (!ready) return -1;
        if (device.timeToEmpty > 0) return device.timeToEmpty;
        if (device.changeRate < 0 && device.energy > 0)
            return device.energy / -device.changeRate * 3600;
        return -1;
    }

    readonly property real secondsTo10: {
        if (!ready || percent <= 10) return -1;
        if (device.changeRate < 0 && device.energyCapacity > 0) {
            const remainingWh = device.energy - device.energyCapacity * 0.10;
            if (remainingWh > 0) return remainingWh / -device.changeRate * 3600;
        }
        if (secondsToEmpty > 0) return secondsToEmpty * (percent - 10) / percent;
        return -1;
    }

    function reasonable(seconds) {
        return seconds > 0 && seconds < 7 * 24 * 3600;
    }

    function formatDuration(seconds) {
        const totalMinutes = Math.max(1, Math.round(seconds / 60));
        const h = Math.floor(totalMinutes / 60);
        const m = totalMinutes % 60;
        return h > 0 ? h + "j " + m + "m" : m + "m";
    }

    readonly property string hoverText: {
        if (!ready) return "--";
        if (charging) return device.timeToFull > 0 ? "Penuh dalam " + formatDuration(device.timeToFull) : "Mengisi";
        if (full) return "Penuh";
        if (percent > 10 && reasonable(secondsTo10))
            return formatDuration(secondsTo10) + " menuju 10%";
        if (reasonable(secondsToEmpty))
            return formatDuration(secondsToEmpty) + " menuju habis";
        return "--";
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
                text: root.ready ? root.percent + "%" : "--%"
                color: root.critical || root.warning ? root.accent : root.theme.text
                font.family: root.theme.fontFamily
                font.pixelSize: 19
                font.weight: Font.DemiBold
            }
        }
    }

    // Popup sisa waktu baterai, gaya sama dengan hover Wi-Fi.
    PopupWindow {
        id: popup
        visible: root.hovered
        anchor.item: root
        anchor.rect.x: root.width + 6
        anchor.rect.y: Math.round((root.height - popup.implicitHeight) / 2)
        anchor.rect.width: 1
        anchor.rect.height: 1
        implicitWidth: Math.ceil(hoverLabel.implicitWidth + 20)
        implicitHeight: Math.ceil(hoverLabel.implicitHeight + 12)
        color: "transparent"

        Rectangle {
            anchors.fill: parent
            color: root.theme.bar
            radius: 8
            border.width: 1
            border.color: root.theme.cardBorder

            Text {
                id: hoverLabel
                anchors.centerIn: parent
                text: root.hoverText
                color: root.theme.text
                font.family: root.theme.fontFamily
                font.pixelSize: 11
                font.weight: Font.DemiBold
            }
        }
    }
}
