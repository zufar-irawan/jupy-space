import QtQuick
import Quickshell
import Quickshell.Hyprland

// Workspace Hyprland (1..workspaceCount). Klik untuk pindah workspace.
Card {
    id: root

    height: column.height + 16
    accent: theme.accent

    Column {
        id: column
        anchors.centerIn: parent
        spacing: 5

        Repeater {
            model: root.theme.workspaceCount

            delegate: Rectangle {
                id: btn

                required property int index
                readonly property int wsId: index + 1
                readonly property var workspace: {
                    const list = Hyprland.workspaces.values;
                    for (let i = 0; i < list.length; i++) {
                        if (list[i].id === wsId) return list[i];
                    }
                    return null;
                }
                readonly property bool active: workspace !== null && workspace.active
                readonly property bool occupied: workspace !== null

                width: 44
                height: 32
                radius: 10
                color: active ? root.theme.accent : hovered ? root.theme.cardHover : "transparent"
                border.width: active ? 0 : 1
                border.color: occupied ? root.theme.outline : root.theme.outlineVariant

                Behavior on color {
                    ColorAnimation { duration: 120 }
                }

                Text {
                    anchors.centerIn: parent
                    text: btn.wsId
                    color: btn.active ? root.theme.onAccent : btn.occupied ? root.theme.text : root.theme.muted
                    font.family: root.theme.fontFamily
                    font.pixelSize: 15
                    font.weight: btn.active ? Font.Bold : Font.DemiBold
                }

                HoverHandler {
                    id: hovered
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor

                    onClicked: {
                        if (btn.active) return;
                        if (Hyprland.usingLua) {
                            Hyprland.dispatch("hl.dsp.focus({ workspace = " + btn.wsId + " })");
                        } else {
                            Hyprland.dispatch("workspace " + btn.wsId);
                        }
                    }
                }
            }
        }
    }
}
