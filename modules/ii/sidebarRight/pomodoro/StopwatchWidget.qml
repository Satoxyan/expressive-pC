import qs.services
import qs.modules.common
import qs.modules.common.widgets
import QtQuick
import QtQuick.Layouts

Item {
    id: root
    property real squeeze: 1

    Keys.onPressed: (event) => {
        if (event.key === Qt.Key_Space || event.key === Qt.Key_S) {
            TimerService.toggleStopwatch();
            event.accepted = true;
        } else if (event.key === Qt.Key_R) {
            TimerService.stopwatchReset();
            event.accepted = true;
        } else if (event.key === Qt.Key_L) {
            TimerService.stopwatchRecordLap();
            event.accepted = true;
        }
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 8 * root.squeeze

        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 4
            Layout.rightMargin: 14
            spacing: 8 * root.squeeze

            MaterialSymbol {
                text: "timer"
                iconSize: Appearance.font.pixelSize.hugeass * root.squeeze
                color: Appearance.colors.colOnSecondaryContainer
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0

                StyledText {
                    text: Translation.tr("Stopwatch")
                    font.pixelSize: Appearance.font.pixelSize.larger * root.squeeze
                    font.weight: Font.Medium
                    color: Appearance.colors.colOnLayer1
                    topPadding: 12 * root.squeeze
                }

                StyledText {
                    text: TimerService.stopwatchRunning ? Translation.tr("Running") : Translation.tr("Ready")
                    font.pixelSize: Appearance.font.pixelSize.smaller * root.squeeze
                    color: Appearance.colors.colSubtext
                }
            }
        }

        Stopwatch {
            squeeze: root.squeeze
            Layout.fillWidth: true
            Layout.fillHeight: true
        }
    }
}
