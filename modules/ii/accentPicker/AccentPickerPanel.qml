import qs
import qs.services
import qs.modules.common
import qs.modules.common.functions
import qs.modules.common.widgets
import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland

// Overlay Quick Accent: pita karakter di bawah bar, dikendalikan lewat IPC.
Scope {
    id: root

    readonly property var focusedScreen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name)

    Loader {
        id: pickerLoader
        active: AccentPicker.active

        sourceComponent: PanelWindow {
            id: pickerWindow
            color: "transparent"
            screen: root.focusedScreen

            WlrLayershell.namespace: "quickshell:accentPicker"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            exclusionMode: ExclusionMode.Ignore
            exclusiveZone: 0

            anchors {
                top: !Config.options.bar.bottom
                bottom: Config.options.bar.bottom
            }
            margins {
                top: Appearance.sizes.barHeight + 8
                bottom: Appearance.sizes.barHeight + 8
            }
            implicitWidth: stripWrapper.implicitWidth
            implicitHeight: stripWrapper.implicitHeight
            mask: Region {
                item: stripWrapper
            }

            Rectangle {
                id: stripWrapper
                anchors.centerIn: parent
                implicitWidth: contentRow.implicitWidth + 16
                implicitHeight: contentRow.implicitHeight + 16
                radius: height / 2
                // Warna permukaan bar: pill bar memakai colUiBackground yang
                // tembus pandang, jadi yang terlihat adalah wallpaper di
                // belakangnya. Picker berada di atas window, bukan wallpaper,
                // jadi pakai warna solid yang sama dengan hasil tampil bar itu.
                color: Appearance.m3colors.m3surfaceContainer
                border.width: 1
                border.color: ColorUtils.transparentize(Appearance.colors.colLayer0Border, 0.8)

                WindowGlass {
                    anchors.fill: parent
                    glassEnabled: (parent?.color.a ?? 0) > 0
                    cardRadius: parent?.radius ?? 0
                    tint: parent?.color ?? "transparent"
                }

                Row {
                    id: contentRow
                    anchors.centerIn: parent
                    spacing: 10

                    // Karakter yang sudah dipilih sebelum pindah huruf. Belum bisa
                    // diketik selama Alt masih ditahan (submap menangkap semua
                    // huruf), jadi tampilkan di sini sampai Alt dilepas.
                    StyledText {
                        visible: AccentPicker.pending !== ""
                        anchors.verticalCenter: parent.verticalCenter
                        text: AccentPicker.pending
                        font.pixelSize: Appearance.font.pixelSize.larger
                        color: Appearance.colors.colOnLayer0
                    }

                    Rectangle {
                        visible: AccentPicker.pending !== ""
                        anchors.verticalCenter: parent.verticalCenter
                        width: 1
                        height: 20
                        color: Appearance.colors.colOnLayer0
                        opacity: 0.35
                    }

                    AccentStrip {
                        id: accentStrip
                    }
                }
            }
        }
    }

    IpcHandler {
        target: "accent"

        function open() {
            AccentPicker.cancel()
        }

        function key(baseKey: string, shiftFlag: string) {
            AccentPicker.begin(baseKey, shiftFlag !== "" && shiftFlag !== "0")
        }

        function prev() {
            AccentPicker.prev()
        }

        function next() {
            AccentPicker.next()
        }

        function commit() {
            AccentPicker.commit()
        }

        function cancel() {
            AccentPicker.cancel()
        }
    }
}
