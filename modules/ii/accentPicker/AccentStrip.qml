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
    readonly property int step: cellWidth + cellSpacing

    implicitWidth: visibleCells * cellWidth + (visibleCells - 1) * cellSpacing
    implicitHeight: cellHeight
    clip: true

    // Satu sorotan untuk semua sel. Ia hidup di koordinat layar (bukan isi pita),
    // jadi saat pilihan mencapai tepi, sorotan berhenti di tepi dan isi pita yang
    // bergulir di bawahnya. Tiap pilihan berpindah, bentuknya morph ke Material
    // shape berikutnya lalu menetap di bentuk itu (bukan balik ke lingkaran).
    Canvas {
        id: highlight
        width: root.cellWidth
        height: root.cellWidth
        y: (root.cellHeight - height) / 2
        x: Math.min(root.implicitWidth - root.cellWidth, Math.max(0,
            Math.max(0, AccentPicker.index) * root.step - list.contentX))

        // 0 = lingkaran, 1 = cookie 4 sisi, 2 = clover 4 daun, 3 = cookie 6 sisi.
        property int fromShape: 0
        property int toShape: 0
        property real morph: 1

        function shapeRadius(shape, angle) {
            switch (shape) {
            case 1: return 1 - 0.13 * Math.cos(4 * angle)
            case 2: return 1 - 0.24 * Math.cos(4 * angle)
            case 3: return 1 - 0.10 * Math.cos(6 * angle)
            default: return 1
            }
        }

        function morphToNext() {
            fromShape = morph >= 1 ? toShape : fromShape
            toShape = fromShape === 0 ? 1 : fromShape % 3 + 1
            morph = 0
            morphAnimation.restart()
        }

        onMorphChanged: requestPaint()

        Behavior on x {
            NumberAnimation {
                duration: 200
                easing.type: Easing.OutBack
                easing.overshoot: 1.4
            }
        }

        Connections {
            target: AccentPicker
            function onIndexChanged() {
                highlight.morphToNext()
            }
        }

        NumberAnimation {
            id: morphAnimation
            target: highlight
            property: "morph"
            to: 1
            duration: 260
            easing.type: Easing.OutBack
            easing.overshoot: 1.1
        }

        onPaint: {
            const ctx = getContext("2d")
            ctx.reset()
            const center = width / 2
            const base = width / 2
            const points = 96
            ctx.beginPath()
            for (let i = 0; i <= points; i++) {
                const angle = i / points * Math.PI * 2
                const radius = base * (shapeRadius(fromShape, angle) * (1 - morph)
                    + shapeRadius(toShape, angle) * morph)
                const px = center + radius * Math.cos(angle)
                const py = center + radius * Math.sin(angle)
                if (i === 0)
                    ctx.moveTo(px, py)
                else
                    ctx.lineTo(px, py)
            }
            ctx.closePath()
            ctx.fillStyle = Appearance.colors.colPrimary.toString()
            ctx.fill()
        }
    }

    ListView {
        id: list
        anchors.fill: parent
        orientation: ListView.Horizontal
        spacing: root.cellSpacing
        model: AccentPicker.candidates
        currentIndex: AccentPicker.index
        boundsBehavior: Flickable.StopAtBounds
        highlightFollowsCurrentItem: false

        // Isi pita yang bergulir, dengan kurva yang sama seperti sorotan supaya
        // perpindahannya terasa satu gerakan.
        readonly property int maxContentX: Math.max(0, contentWidth - width)
        contentX: Math.min(maxContentX, Math.max(0,
            Math.max(0, AccentPicker.index) * root.step - (width - root.cellWidth)))

        Behavior on contentX {
            NumberAnimation {
                duration: 200
                easing.type: Easing.OutBack
                easing.overshoot: 1.4
            }
        }

        delegate: Item {
            required property int index
            required property string modelData

            width: root.cellWidth
            height: root.cellHeight

            StyledText {
                anchors.centerIn: parent
                text: AccentPicker.displayText(modelData)
                font.pixelSize: Appearance.font.pixelSize.larger
                color: index === AccentPicker.index ? Appearance.colors.colOnPrimary : Appearance.colors.colOnLayer0

                Behavior on color {
                    ColorAnimation {
                        duration: 180
                    }
                }
            }
        }
    }
}
