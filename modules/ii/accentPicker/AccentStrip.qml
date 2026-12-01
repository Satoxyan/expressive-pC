import qs.services
import qs.modules.common
import qs.modules.common.widgets
import QtQuick
import QtQuick.Controls

// Pita karakter yang bisa digeser. Lebar tetap supaya daftar panjang (`a` = 65)
// tidak melebarkan jendela; pilihan aktif hanya digeser kalau keluar dari pita.
Item {
    id: root

    readonly property int cellWidth: 32
    readonly property int cellHeight: 40
    readonly property int cellSpacing: 4
    readonly property int visibleCells: 16

    implicitWidth: visibleCells * cellWidth + (visibleCells - 1) * cellSpacing
    implicitHeight: cellHeight
    clip: true

    ListView {
        id: list
        anchors.fill: parent
        orientation: ListView.Horizontal
        spacing: root.cellSpacing
        model: AccentPicker.candidates
        currentIndex: AccentPicker.index
        boundsBehavior: Flickable.StopAtBounds
        highlightFollowsCurrentItem: false
        onCurrentIndexChanged: {
            if (currentIndex >= 0)
                positionViewAtIndex(currentIndex, ListView.Contain)
        }

        delegate: Item {
            required property int index
            required property string modelData

            width: root.cellWidth
            height: root.cellHeight

            Rectangle {
                anchors.centerIn: parent
                width: root.cellWidth
                height: root.cellWidth
                radius: width / 2
                color: index === AccentPicker.index ? Appearance.colors.colPrimaryContainer : "transparent"
            }

            StyledText {
                anchors.centerIn: parent
                text: AccentPicker.displayText(modelData)
                font.pixelSize: Appearance.font.pixelSize.larger
                color: index === AccentPicker.index ? Appearance.colors.colOnPrimaryContainer : Appearance.colors.colOnLayer0
            }
        }
    }
}
