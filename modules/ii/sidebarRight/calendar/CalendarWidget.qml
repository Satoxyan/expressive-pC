import qs.services
import qs.modules.common
import qs.modules.common.widgets
import "calendar_layout.js" as CalendarLayout
import QtQuick
import QtQuick.Layouts

Item {
    id: root
    // Layout.topMargin: 10
    anchors.topMargin: 10
    property int monthShift: 0
    property real squeeze: 1
    property var viewingDate: CalendarLayout.getDateInXMonthsTime(monthShift)
    property var calendarLayout: CalendarLayout.getCalendarLayout(viewingDate, monthShift === 0)
    // Lebar kolom ikut squeeze: di ukuran penuh kalender selebar isinya dan di
    // tengah, makin menyusut makin melebar mengisi ruang, tapi selalu
    // menyisakan 10 px ke tepi kiri/kanan panel.
    readonly property real naturalWidth: calendarColumn.implicitWidth
    readonly property real maxWidth: root.parent
        ? Math.max(root.naturalWidth, root.parent.width - 20)
        : root.naturalWidth
    implicitHeight: calendarColumn.height + 10 * 2 * root.squeeze

    Keys.onPressed: (event) => {
        if ((event.key === Qt.Key_PageDown || event.key === Qt.Key_PageUp)
            && event.modifiers === Qt.NoModifier) {
            if (event.key === Qt.Key_PageDown) {
                monthShift++;
            } else if (event.key === Qt.Key_PageUp) {
                monthShift--;
            }
            event.accepted = true;
        }
    }
    MouseArea {
        anchors.fill: parent
        onWheel: (event) => {
            if (event.angleDelta.y > 0) {
                monthShift--;
            } else if (event.angleDelta.y < 0) {
                monthShift++;
            }
        }
    }

    ColumnLayout {
        id: calendarColumn
        anchors.centerIn: parent
        width: root.naturalWidth + (root.maxWidth - root.naturalWidth) * (1 - root.squeeze)
        spacing: 5 * root.squeeze

        // Calendar header
        RowLayout {
            Layout.fillWidth: true
            spacing: 5 * root.squeeze
            CalendarHeaderButton {
                clip: true
                squeeze: root.squeeze
                buttonText: `${monthShift != 0 ? "• " : ""}${viewingDate.toLocaleDateString(DateTime.locale, "MMMM yyyy")}`
                tooltipText: (monthShift === 0) ? "" : Translation.tr("Jump to current month")
                downAction: () => {
                    monthShift = 0;
                }
            }
            Item {
                Layout.fillWidth: true
                Layout.fillHeight: false
            }
            CalendarHeaderButton {
                forceCircle: true
                squeeze: root.squeeze
                downAction: () => {
                    monthShift--;
                }
                contentItem: MaterialSymbol {
                    text: "chevron_left"
                    iconSize: Appearance.font.pixelSize.larger * root.squeeze
                    horizontalAlignment: Text.AlignHCenter
                    color: Appearance.colors.colOnLayer1
                }
            }
            CalendarHeaderButton {
                forceCircle: true
                squeeze: root.squeeze
                downAction: () => {
                    monthShift++;
                }
                contentItem: MaterialSymbol {
                    text: "chevron_right"
                    iconSize: Appearance.font.pixelSize.larger * root.squeeze
                    horizontalAlignment: Text.AlignHCenter
                    color: Appearance.colors.colOnLayer1
                }
            }
        }

        // Week days row
        RowLayout {
            id: weekDaysRow
            Layout.alignment: Qt.AlignHCenter
            Layout.fillWidth: true
            Layout.fillHeight: false
            spacing: 5 * root.squeeze
            Repeater {
                model: CalendarLayout.weekDays
                delegate: CalendarDayButton {
                    Layout.fillWidth: true
                    day: Translation.tr(modelData.day)
                    isToday: modelData.today
                    bold: true
                    squeeze: root.squeeze
                    enabled: false
                }
            }
        }

        // Real week rows
        Repeater {
            id: calendarRows
            // model: calendarLayout
            model: 6
            delegate: RowLayout {
                Layout.alignment: Qt.AlignHCenter
                Layout.fillWidth: true
                Layout.fillHeight: false
                spacing: 5 * root.squeeze
                Repeater {
                    model: Array(7).fill(modelData)
                    delegate: CalendarDayButton {
                        Layout.fillWidth: true
                        day: calendarLayout[modelData][index].day
                        isToday: calendarLayout[modelData][index].today
                        squeeze: root.squeeze
                    }
                }
            }
        }
    }
}