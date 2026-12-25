import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Widgets

// Selector wallpaper: bottom sheet mengambang yang muncul dari bawah layar.
// Sisi bawah menempel penuh ke tepi layar, sudut atas rounded.
// Warna tema diperbarui lewat matugen ke components/ColorPalette.qml
// (langsung ditimpa, tanpa cache palet per-wallpaper).
PanelWindow {
    id: win

    readonly property Theme theme: Theme {}
    readonly property string wallpaperDir: (Quickshell.env("HOME") || "") + "/Pictures/Wallpapers"
    readonly property int panelWidth: Math.min(920, (win.screen ? win.screen.width : 1280) - 80)
    readonly property int panelHeight: 264
    readonly property int topRadius: 24

    property var wallpapers: []
    property string currentWallpaper: ""
    property int focusIndex: 0
    property bool loaded: false
    property bool opened: false
    property bool applying: false

    anchors {
        bottom: true
        left: true
    }
    // PanelWindow menghitung margin dari area kerja (setelah exclusiveZone bar),
    // jadi kurangi lebar bar agar panel tetap terpusat di layar penuh.
    margins.left: Math.max(0, Math.round(((win.screen ? win.screen.width : 1280) - panelWidth) / 2) - win.theme.barWidth)
    implicitWidth: panelWidth
    implicitHeight: panelHeight
    color: "transparent"
    exclusiveZone: 0
    focusable: win.opened
    visible: false

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "jupy-space-wallpaper-selector"
    WlrLayershell.keyboardFocus: win.opened ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    function fileUrl(path) {
        return "file://" + path.split("/").map(encodeURIComponent).join("/");
    }

    function baseName(path) {
        const name = path.split("/").pop() || path;
        return name.replace(/\.[^.]+$/, "");
    }

    function refreshWallpapers() {
        if (!listProcess.running) listProcess.running = true;
        if (!queryProcess.running) queryProcess.running = true;
    }

    function syncFocusToCurrent() {
        const idx = win.wallpapers.indexOf(win.currentWallpaper);
        win.focusIndex = idx >= 0 ? idx : 0;
        Qt.callLater(() => list.positionViewAtIndex(win.focusIndex, ListView.Contain));
    }

    function moveFocus(delta) {
        if (win.wallpapers.length === 0) return;
        const next = Math.max(0, Math.min(win.wallpapers.length - 1, win.focusIndex + delta));
        win.focusIndex = next;
        list.positionViewAtIndex(next, ListView.Contain);
    }

    function applyFocused() {
        if (win.wallpapers.length === 0) return;
        const path = win.wallpapers[win.focusIndex];
        if (path) win.applyWallpaper(path);
    }

    function open() {
        if (win.opened) return;
        const wasVisible = win.visible;
        win.opened = true;
        win.visible = true;
        win.syncFocusToCurrent();
        win.refreshWallpapers();
        slide.stop();
        if (!wasVisible) sheet.y = win.panelHeight;
        slide.easing.type = Easing.OutCubic;
        slide.to = 0;
        slide.start();
        sheet.forceActiveFocus();
    }

    function close() {
        if (!win.opened) return;
        win.opened = false;
        slide.stop();
        slide.easing.type = Easing.InCubic;
        slide.to = win.panelHeight;
        slide.start();
    }

    function toggle() {
        if (win.opened) win.close();
        else win.open();
    }

    function applyWallpaper(path) {
        if (!path || win.applying) return;
        if (path === win.currentWallpaper) {
            win.close();
            return;
        }

        win.applying = true;
        win.currentWallpaper = path;

        const script = [
            'WALLPAPER="$1"',
            'if command -v awww >/dev/null 2>&1; then',
            '  awww img "$WALLPAPER" --transition-type grow --transition-duration 0.6 >/dev/null 2>&1 || true',
            'fi',
            'if command -v matugen >/dev/null 2>&1; then',
            '  matugen image --prefer saturation --mode dark "$WALLPAPER" >/dev/null 2>&1 || true',
            'elif [ -x "$HOME/.local/bin/matugen" ]; then',
            '  "$HOME/.local/bin/matugen" image --prefer saturation --mode dark "$WALLPAPER" >/dev/null 2>&1 || true',
            'fi'
        ].join("\n");

        Quickshell.execDetached(["sh", "-c", script, "sh", path]);
        win.applying = false;
        win.close();
    }

    // Tutup saat klik di luar panel (focus grab Hyprland dilepas).
    HyprlandFocusGrab {
        windows: [win]
        active: win.opened
        onCleared: if (win.opened) win.close()
    }

    IpcHandler {
        target: "wallpaper"
        function toggle() { win.toggle() }
        function apply(path: string) { win.applyWallpaper(path) }
    }

    // Daftar file gambar di ~/Pictures/Wallpapers.
    Process {
        id: listProcess
        running: false
        command: [
            "find", win.wallpaperDir,
            "-maxdepth", "1",
            "-type", "f",
            "(", "-iname", "*.jpg", "-o", "-iname", "*.jpeg", "-o", "-iname", "*.png",
            "-o", "-iname", "*.webp", "-o", "-iname", "*.gif", "-o", "-iname", "*.bmp",
            "-o", "-iname", "*.avif", ")",
            "-print"
        ]
        stdout: StdioCollector {
            id: listStdout
            onStreamFinished: {
                const raw = listStdout.text;
                const files = raw.split("\n").map(line => line.trim()).filter(line => line.length > 0);
                files.sort((a, b) => a.localeCompare(b));
                win.wallpapers = files;
                win.loaded = true;
                if (win.opened) win.syncFocusToCurrent();
            }
        }
    }

    // Ambil wallpaper yang sedang aktif dari awww untuk penanda terpilih.
    Process {
        id: queryProcess
        running: false
        command: ["awww", "query"]
        stdout: StdioCollector {
            id: queryStdout
            onStreamFinished: {
                const match = queryStdout.text.match(/currently displaying:\s*image:\s*(.+)/);
                if (match && match[1]) {
                    win.currentWallpaper = match[1].trim();
                    if (win.opened) win.syncFocusToCurrent();
                }
            }
        }
    }

    NumberAnimation {
        id: slide
        target: sheet
        property: "y"
        duration: 260
        easing.type: Easing.OutCubic
        onFinished: if (!win.opened) win.visible = false
    }

    // Lembar panel; bagian bawah sengaja tanpa radius agar menyatu dengan layar.
    Rectangle {
        id: sheet
        width: win.panelWidth
        height: win.panelHeight
        y: win.panelHeight
        radius: 0
        topLeftRadius: win.topRadius
        topRightRadius: win.topRadius
        bottomLeftRadius: 0
        bottomRightRadius: 0
        color: win.theme.bar
        border.width: 1
        border.color: win.theme.cardBorder
        focus: true

        Keys.onPressed: (event) => {
            if (event.key === Qt.Key_Left) {
                win.moveFocus(-1);
                event.accepted = true;
            } else if (event.key === Qt.Key_Right) {
                win.moveFocus(1);
                event.accepted = true;
            } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) {
                win.applyFocused();
                event.accepted = true;
            } else if (event.key === Qt.Key_Escape) {
                win.close();
                event.accepted = true;
            }
        }

        // Handle kecil di tengah atas.
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: 10
            width: 42
            height: 4
            radius: 2
            color: win.theme.accent
            opacity: 0.75
        }

        // Header.
        Item {
            id: header
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.leftMargin: 24
            anchors.rightMargin: 24
            anchors.topMargin: 24
            height: 30

            Row {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                spacing: 10

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: ""
                    color: win.theme.accent
                    font.family: win.theme.fontFamily
                    font.pixelSize: 16
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Wallpaper"
                    color: win.theme.text
                    font.family: win.theme.fontFamily
                    font.pixelSize: 15
                    font.weight: Font.Bold
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: win.wallpapers.length + " tersedia"
                    color: win.theme.muted
                    font.family: win.theme.fontFamily
                    font.pixelSize: 11
                }
            }

            Text {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                text: "← → pilih  ·  Enter terapkan  ·  Esc tutup"
                color: win.theme.muted
                font.family: win.theme.fontFamily
                font.pixelSize: 11
            }
        }

        Rectangle {
            id: divider
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: header.bottom
            anchors.topMargin: 12
            anchors.leftMargin: 24
            anchors.rightMargin: 24
            height: 1
            color: win.theme.barBorder
        }

        // Daftar thumbnail horizontal.
        ListView {
            id: list
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: divider.bottom
            anchors.bottom: parent.bottom
            anchors.leftMargin: 24
            anchors.rightMargin: 24
            anchors.topMargin: 14
            anchors.bottomMargin: 22
            orientation: Qt.Horizontal
            spacing: 14
            clip: true
            interactive: true
            boundsBehavior: Flickable.StopAtBounds
            model: win.wallpapers

            WheelHandler {
                acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                onWheel: (event) => {
                    const delta = event.angleDelta.x !== 0 ? event.angleDelta.x : event.angleDelta.y;
                    const maxX = Math.max(0, list.contentWidth - list.width);
                    list.contentX = Math.max(0, Math.min(maxX, list.contentX - delta));
                    event.accepted = true;
                }
            }

            delegate: Rectangle {
                id: card

                readonly property string path: modelData
                readonly property bool selected: win.currentWallpaper === path
                readonly property bool focused: win.opened && win.focusIndex === index
                readonly property bool hovered: mouse.containsMouse

                width: 200
                height: 158
                radius: 14
                color: selected || focused || hovered ? win.theme.cardHover : win.theme.card
                border.width: selected || focused ? 2 : 1
                border.color: selected
                    ? win.theme.accent
                    : focused
                        ? Qt.rgba(win.theme.text.r, win.theme.text.g, win.theme.text.b, 0.85)
                        : hovered
                            ? Qt.rgba(win.theme.accent.r, win.theme.accent.g, win.theme.accent.b, 0.6)
                            : win.theme.cardBorder

                Behavior on color {
                    ColorAnimation { duration: 140; easing.type: Easing.OutCubic }
                }
                Behavior on border.color {
                    ColorAnimation { duration: 140; easing.type: Easing.OutCubic }
                }

                ClippingRectangle {
                    id: thumb
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.leftMargin: 6
                    anchors.rightMargin: 6
                    anchors.topMargin: 6
                    height: 110
                    radius: 10
                    color: win.theme.palette.surfaceContainerHigh

                    Image {
                        anchors.fill: parent
                        source: win.fileUrl(card.path)
                        sourceSize.width: 400
                        sourceSize.height: 240
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        smooth: true
                        cache: true
                    }
                }

                // Badge centang untuk wallpaper yang sedang dipakai.
                Rectangle {
                    visible: card.selected
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.rightMargin: 12
                    anchors.topMargin: 12
                    width: 22
                    height: 22
                    radius: 11
                    color: win.theme.accent

                    Text {
                        anchors.centerIn: parent
                        text: "✓"
                        color: win.theme.onAccent
                        font.family: win.theme.fontFamily
                        font.pixelSize: 12
                        font.weight: Font.Bold
                    }
                }

                Text {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: thumb.bottom
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    anchors.topMargin: 8
                    text: win.baseName(card.path)
                    color: card.selected ? win.theme.accent : win.theme.text
                    font.family: win.theme.fontFamily
                    font.pixelSize: 12
                    font.weight: card.selected || card.focused ? Font.DemiBold : Font.Normal
                    elide: Text.ElideMiddle
                    horizontalAlignment: Text.AlignLeft
                }

                MouseArea {
                    id: mouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: win.applyWallpaper(card.path)
                }
            }
        }

        // Pesan saat folder kosong / belum ada wallpaper.
        Text {
            visible: win.loaded && win.wallpapers.length === 0
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 20
            text: "Tidak ada wallpaper di ~/Pictures/Wallpapers"
            color: win.theme.muted
            font.family: win.theme.fontFamily
            font.pixelSize: 12
        }
    }
}
