import qs.services
import qs.modules.common
import qs.modules.common.widgets
import Qt5Compat.GraphicalEffects
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell

Item {
    id: root

    property real squeeze: 1
    implicitHeight: contentColumn.implicitHeight
    implicitWidth: contentColumn.implicitWidth
    readonly property color stateColor: TimerService.pomodoroBreak ? Appearance.colors.colTertiaryContainer : Appearance.colors.colSecondaryContainer
    readonly property color stateTextColor: TimerService.pomodoroBreak ? Appearance.colors.colOnTertiaryContainer : Appearance.colors.colOnSecondaryContainer
    readonly property string stateLabel: TimerService.pomodoroLongBreak ? Translation.tr("Long break") : TimerService.pomodoroBreak ? Translation.tr("Break") : Translation.tr("Focus")
    readonly property int cyclePosition: TimerService.pomodoroCycle + 1

    ColumnLayout {
        id: contentColumn
        width: parent.width
        height: implicitHeight
        anchors.verticalCenter: parent.verticalCenter
        spacing: 10 * root.squeeze

        // The Pomodoro timer circle
        CircularProgress {
            Layout.alignment: Qt.AlignHCenter
            lineWidth: 10 * root.squeeze
            value: {
                return TimerService.pomodoroSecondsLeft / TimerService.pomodoroLapDuration;
            }
            implicitSize: 200 * root.squeeze
            colPrimary: root.stateTextColor
            colSecondary: root.stateColor
            enableAnimation: true

            ColumnLayout {
                anchors.centerIn: parent
                spacing: 2 * root.squeeze

                StyledText {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.preferredWidth: 150 * root.squeeze
                    horizontalAlignment: Text.AlignHCenter
                    text: {
                        let minutes = Math.floor(TimerService.pomodoroSecondsLeft / 60).toString().padStart(2, '0');
                        let seconds = Math.floor(TimerService.pomodoroSecondsLeft % 60).toString().padStart(2, '0');
                        return `${minutes}:${seconds}`;
                    }
                    font.family: Appearance.font.family.main
                    font.pixelSize: 40 * root.squeeze
                    font.weight: Font.DemiBold
                    color: Appearance.m3colors.m3onSurface
                }
                StyledText {
                    Layout.alignment: Qt.AlignHCenter
                    text: root.stateLabel
                    font.pixelSize: Appearance.font.pixelSize.normal * root.squeeze
                    color: Appearance.colors.colSubtext
                }
            }

            Rectangle {
                radius: Appearance.rounding.full
                color: root.stateColor
                
                anchors {
                    right: parent.right
                    bottom: parent.bottom
                }
                implicitWidth: 58 * root.squeeze
                implicitHeight: 36 * root.squeeze

                RowLayout {
                    anchors.centerIn: parent
                    spacing: 3 * root.squeeze

                    MaterialSymbol {
                        text: "repeat"
                        iconSize: 14 * root.squeeze
                        color: root.stateTextColor
                    }

                    StyledText {
                        id: cycleText
                        font.family: Appearance.font.family.main
                        font.pixelSize: Appearance.font.pixelSize.small * root.squeeze
                        font.weight: Font.DemiBold
                        color: root.stateTextColor
                        text: `${root.cyclePosition}/${TimerService.cyclesBeforeLongBreak}`
                    }
                }
            }
        }

        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: 5 * root.squeeze

            Repeater {
                model: TimerService.cyclesBeforeLongBreak

                Rectangle {
                    required property int index
                    implicitWidth: (index === TimerService.pomodoroCycle ? 18 : 8) * root.squeeze
                    implicitHeight: 8 * root.squeeze
                    radius: Appearance.rounding.full
                    color: index <= TimerService.pomodoroCycle ? root.stateTextColor : Appearance.colors.colLayer2

                    Behavior on implicitWidth {
                        enabled: root.squeeze >= 1
                        animation: Appearance.animation.elementMoveFast.numberAnimation.createObject(this)
                    }
                    Behavior on color {
                        animation: Appearance.animation.elementMoveFast.colorAnimation.createObject(this)
                    }
                }
            }
        }

        // The Start/Stop and Reset buttons
        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: 10 * root.squeeze

            RippleButton {
                buttonRadius: Appearance.rounding.full
                contentItem: StyledText {
                    anchors.centerIn: parent
                    horizontalAlignment: Text.AlignHCenter
                    text: TimerService.pomodoroRunning ? Translation.tr("Pause") : (TimerService.pomodoroSecondsLeft === TimerService.focusTime) ? Translation.tr("Start") : Translation.tr("Resume")
                    color: TimerService.pomodoroRunning ? Appearance.colors.colOnSecondaryContainer : Appearance.colors.colOnPrimary
                    font.pixelSize: Appearance.font.pixelSize.small * root.squeeze
                }
                implicitHeight: 38 * root.squeeze
                implicitWidth: 96 * root.squeeze
                onClicked: TimerService.togglePomodoro()
                colBackground: TimerService.pomodoroRunning ? Appearance.colors.colSecondaryContainer : Appearance.colors.colPrimary
                colBackgroundHover: TimerService.pomodoroRunning ? Appearance.colors.colSecondaryContainer : Appearance.colors.colPrimary
            }

            RippleButton {
                buttonRadius: Appearance.rounding.full
                implicitHeight: 38 * root.squeeze
                implicitWidth: 96 * root.squeeze

                onClicked: TimerService.resetPomodoro()
                enabled: (TimerService.pomodoroSecondsLeft < TimerService.pomodoroLapDuration) || TimerService.pomodoroCycle > 0 || TimerService.pomodoroBreak

                colBackground: Appearance.colors.colErrorContainer
                colBackgroundHover: Appearance.colors.colErrorContainerHover
                colRipple: Appearance.colors.colErrorContainerActive

                contentItem: StyledText {
                    anchors.centerIn: parent
                    horizontalAlignment: Text.AlignHCenter
                    text: Translation.tr("Reset")
                    color: Appearance.colors.colOnErrorContainer
                    font.pixelSize: Appearance.font.pixelSize.small * root.squeeze
                }
            }
        }
    }
}
