import QtQuick
import Quickshell
import Quickshell.Networking

// Wi-Fi: nama jaringan yang sedang terhubung (atau Offline / Off).
Card {
    id: root

    height: 64

    readonly property var wifiDevice: {
        const devices = Networking.devices.values;
        for (let i = 0; i < devices.length; i++) {
            if (devices[i].type === DeviceType.Wifi) return devices[i];
        }
        return null;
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

    Column {
        anchors.centerIn: parent
        spacing: 2

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: ""
            color: root.accent
            opacity: root.connected ? 1 : 0.55
            font.family: root.theme.fontFamily
            font.pixelSize: 22
        }

        Text {
            width: root.width - 14
            horizontalAlignment: Text.AlignHCenter
            text: root.label
            elide: Text.ElideRight
            color: root.theme.text
            font.family: root.theme.fontFamily
            font.pixelSize: 11
            font.weight: Font.DemiBold
            opacity: root.hovered ? 1 : 0

            Behavior on opacity {
                NumberAnimation { duration: 120 }
            }
        }
    }
}
