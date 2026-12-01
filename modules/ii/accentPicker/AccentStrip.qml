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

    // Seluruh shape library Material 3, urut seperti enum MaterialShape.
    readonly property var shapes: [
        MaterialShape.Shape.Circle,
        MaterialShape.Shape.Square,
        MaterialShape.Shape.Slanted,
        MaterialShape.Shape.Arch,
        MaterialShape.Shape.Fan,
        MaterialShape.Shape.Arrow,
        MaterialShape.Shape.SemiCircle,
        MaterialShape.Shape.Oval,
        MaterialShape.Shape.Pill,
        MaterialShape.Shape.Triangle,
        MaterialShape.Shape.Diamond,
        MaterialShape.Shape.ClamShell,
        MaterialShape.Shape.Pentagon,
        MaterialShape.Shape.Gem,
        MaterialShape.Shape.Sunny,
        MaterialShape.Shape.VerySunny,
        MaterialShape.Shape.Cookie4Sided,
        MaterialShape.Shape.Cookie6Sided,
        MaterialShape.Shape.Cookie7Sided,
        MaterialShape.Shape.Cookie9Sided,
        MaterialShape.Shape.Cookie12Sided,
        MaterialShape.Shape.Ghostish,
        MaterialShape.Shape.Clover4Leaf,
        MaterialShape.Shape.Clover8Leaf,
        MaterialShape.Shape.Burst,
        MaterialShape.Shape.SoftBurst,
        MaterialShape.Shape.Boom,
        MaterialShape.Shape.SoftBoom,
        MaterialShape.Shape.Flower,
        MaterialShape.Shape.Puffy,
        MaterialShape.Shape.PuffyDiamond,
        MaterialShape.Shape.PixelCircle,
        MaterialShape.Shape.PixelTriangle,
        MaterialShape.Shape.Bun,
        MaterialShape.Shape.Heart,
    ]

    property int shapeIndex: 0

    implicitWidth: visibleCells * cellWidth + (visibleCells - 1) * cellSpacing
    implicitHeight: cellHeight
    clip: true

    // Satu sorotan untuk semua sel. Ia hidup di koordinat layar (bukan isi pita),
    // jadi saat pilihan mencapai tepi, sorotan berhenti di tepi dan isi pita yang
    // bergulir di bawahnya. Tiap pilihan berpindah, bentuknya morph ke shape
    // Material berikutnya lalu menetap di bentuk itu.
    MaterialShape {
        id: highlight
        implicitSize: root.cellWidth
        y: (root.cellHeight - implicitSize) / 2
        x: Math.min(root.implicitWidth - root.cellWidth, Math.max(0,
            Math.max(0, AccentPicker.index) * root.step - list.contentX))
        color: Appearance.colors.colPrimary
        shape: root.shapes[root.shapeIndex]
        animation: Appearance.animation.elementMoveSmall.numberAnimation.createObject(this)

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
                root.shapeIndex = (root.shapeIndex + 1) % root.shapes.length
            }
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
