import qs
import qs.services
import qs.modules.common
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
                implicitWidth: accentStrip.implicitWidth + 16
                implicitHeight: accentStrip.implicitHeight + 16
                radius: Appearance.rounding.normal
                color: Appearance.colors.colLayer0

                StyledRectangularShadow {
                    target: stripWrapper
                }

                AccentStrip {
                    id: accentStrip
                    anchors.centerIn: parent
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
