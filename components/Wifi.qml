import QtQuick
import Quickshell
import Quickshell.Networking

// Wi-Fi: nama jaringan yang sedang terhubung (atau Offline / Off).
Card {
    id: root

    height: 46

    readonly property var wifiDevice: {
        const devices = Networking.devices.values;

        for (let i = 0; i < devices.length; i++) {
            if (devices[i].type !== DeviceType.Wifi) 
                continue;

            const networks = devices[i].networks.values;

            for (let j = 0; j < networks.length; j++){
                if (networks[j].connected)
                    return devices[i];
            }
        }

        return devices.find(
            device => device.type === DeviceType.Wifi
        ) ?? null;
    }

    readonly property var network: {
        if (!wifiDevice) return null;
        const networks = wifiDevice.networks.values;
        for (let i = 0; i < networks.length; i++) {
            if (networks[i].connected) return networks[i];
        }
        return null;
    }

    readonly property bool connected: network !== null
    readonly property bool radioOn: Networking.wifiEnabled && Networking.wifiHardwareEnabled

    readonly property string label: {
        if (connected) return network.name && network.name.length > 0 ? network.name : "Terhubung";
        return radioOn ? "Offline" : "Off";
    }

    accent: theme.accent

    Text {
        anchors.centerIn: parent
        text: ""
        color: root.accent
        opacity: root.connected ? 1 : 0.55
        font.family: root.theme.fontFamily
        font.pixelSize: 18
    }

    // Teks SSID muncul sebagai jendela mengambang di samping ikon saat hover.
    PopupWindow {
        id: popup
        visible: root.hovered
        anchor.item: root
        anchor.rect.x: root.width + 6
        anchor.rect.y: Math.round((root.height - popup.implicitHeight) / 2)
        anchor.rect.width: 1
        anchor.rect.height: 1
        implicitWidth: Math.ceil(labelText.implicitWidth + 20)
        implicitHeight: Math.ceil(labelText.implicitHeight + 12)
        color: "transparent"

        Rectangle {
            anchors.fill: parent
            color: root.theme.bar
            radius: 8
            border.width: 1
            border.color: root.theme.cardBorder

            Text {
                id: labelText
                anchors.centerIn: parent
                text: root.label
                color: root.theme.text
                font.family: root.theme.fontFamily
                font.pixelSize: 11
                font.weight: Font.DemiBold
            }
        }
    }
}
