import QtQuick
import QtQuick.Layouts
import qs.modules.common
import qs.modules.common.functions
import qs.modules.common.widgets

Item {
    id: root

    property var order: []
    property bool editMode: false
    property real itemSpacing: 10
    property color accentColor: Appearance.colors.colPrimary
    property real cornerRadius: Appearance.rounding.normal

    property string fillKey: ""
    property real fillMinHeight: 60
    property real fillMaxHeight: 0 // 0 = tanpa batas; >0 men-cap tinggi section fill
    // Section yang mengalah lebih dulu saat isi kolom kepenuhan.
    property string shrinkKey: ""
    property real shrinkMinHeight: 0
    // Kalau shrinkKey sudah mentok di batas minimumnya, section ini yang
    // menyusut (tingginya dipotong) supaya sisa isi tidak meluber keluar.
    property string overflowKey: ""

    signal reordered(var newOrder)
    property var componentForKey: function(key) { return null }
    property var isKeyActive: function(key) { return true }

    property var workingOrder: order.slice()
    property var stableKeys: []
    property string keySignature: ""
    property var heightMap: ({})
    property string draggingKey: ""
    readonly property bool animateMoves: root.draggingKey !== "" || settleTimer.running

    Timer {
        id: settleTimer
        interval: 320
    }

    onOrderChanged: {
        if (root.draggingKey === "") root.workingOrder = root.order.slice()
        root.syncKeys()
    }
    Component.onCompleted: root.syncKeys()

    function syncKeys() {
        const signature = root.order.slice().sort().join("|")
        if (signature === root.keySignature) return
        root.keySignature = signature
        root.stableKeys = root.order.slice()
    }

    function naturalHeight(key) {
        return root.heightMap[key] ?? 0
    }

    function isShown(key) {
        if (!root.isKeyActive(key)) return false
        return key === root.fillKey || root.naturalHeight(key) > 0.5
    }

    function shownKeys() {
        return root.workingOrder.filter(key => root.isShown(key))
    }

    function columnTotal(keys, overrides) {
        let total = 0
        for (let i = 0; i < keys.length; i++) {
            const k = keys[i]
            total += overrides[k] ?? (k === root.fillKey ? root.fillMinHeight : root.naturalHeight(k))
        }
        return total + Math.max(0, keys.length - 1) * root.itemSpacing
    }

    function shrinkToFit(key, floor, overrides) {
        const overflow = Math.max(0, root.columnTotal(root.shownKeys(), overrides) - root.height)
        const natural = root.naturalHeight(key)
        return Math.min(natural, Math.max(floor, natural - overflow))
    }

    function effectiveHeight(key) {
        if (!root.isShown(key)) return 0
        const keys = root.shownKeys()
        if (key === root.shrinkKey)
            return root.shrinkToFit(key, root.shrinkMinHeight, {})
        if (key === root.overflowKey && key !== root.shrinkKey && key !== root.fillKey) {
            // Section pertama sudah mentok di batas minimumnya; section kedua
            // ini yang menyusut supaya tidak ada yang meluber keluar kolom.
            const first = root.shrinkKey !== ""
                ? root.shrinkToFit(root.shrinkKey, root.shrinkMinHeight, {})
                : null
            return root.shrinkToFit(key, 0, first === null ? {} : { [root.shrinkKey]: first })
        }
        if (key !== root.fillKey) return root.naturalHeight(key)
        let others = 0
        for (let i = 0; i < keys.length; i++) {
            if (keys[i] !== root.fillKey) others += root.effectiveHeight(keys[i])
        }
        const remaining = root.height - others - Math.max(0, keys.length - 1) * root.itemSpacing
        const h = Math.max(root.fillMinHeight, remaining)
        return root.fillMaxHeight > 0 ? Math.min(h, root.fillMaxHeight) : h
    }

    function lastShownKey() {
        const keys = root.shownKeys()
        return keys.length > 0 ? keys[keys.length - 1] : ""
    }

    function yForKey(key) {
        let y = 0
        for (let i = 0; i < root.workingOrder.length; i++) {
            const k = root.workingOrder[i]
            if (k === key) break
            if (!root.isShown(k)) continue
            y += root.effectiveHeight(k) + root.itemSpacing
        }
        // Section terakhir tidak boleh tumpah ke luar kolom. Kalau section
        // pemberi ruang sudah mentok (mis. media di paling bawah lalu lirik
        // dibuka), tempelkan ke dasar kolom supaya dia tumbuh ke atas.
        if (key === root.lastShownKey() && y + root.effectiveHeight(key) > root.height)
            return Math.max(0, root.height - root.effectiveHeight(key))
        return y
    }

    function indexAtCenter(centerY) {
        const keys = root.shownKeys()
        let accY = 0
        for (let i = 0; i < keys.length; i++) {
            const h = root.effectiveHeight(keys[i])
            if (centerY <= accY + h / 2) return i
            accY += h + root.itemSpacing
        }
        return keys.length - 1
    }

    function moveKey(key, shownIndex) {
        const keys = root.shownKeys()
        const target = keys[shownIndex]
        if (target === undefined || target === key) return
        const next = root.workingOrder.slice()
        next.splice(next.indexOf(key), 1)
        next.splice(next.indexOf(target) + (shownIndex > keys.indexOf(key) ? 1 : 0), 0, key)
        root.workingOrder = next
    }

    Repeater {
        id: repeater
        model: root.stableKeys

        delegate: Item {
            id: slot
            required property string modelData

            readonly property bool dragging: root.draggingKey === slot.modelData
            property real dragY: 0
            readonly property real baseY: root.yForKey(slot.modelData)

            width: root.width
            height: root.effectiveHeight(slot.modelData)
            visible: height > 0
            y: slot.dragging ? slot.dragY : slot.baseY
            z: slot.dragging ? 100 : 0

            Behavior on y {
                enabled: root.animateMoves && !slot.dragging
                NumberAnimation { duration: 260; easing.type: Easing.OutCubic }
            }

            function reportHeight() {
                const hm = Object.assign({}, root.heightMap)
                hm[slot.modelData] = loader.implicitHeight
                root.heightMap = hm
            }

            StyledRectangularShadow {
                visible: slot.dragging
                target: frame
            }

            Loader {
                id: loader
                anchors.fill: parent
                sourceComponent: root.componentForKey(slot.modelData)
                opacity: root.editMode && !slot.dragging ? 0.7 : 1

                Behavior on opacity {
                    animation: Appearance.animation.elementMoveFast.numberAnimation.createObject(this)
                }
                onImplicitHeightChanged: slot.reportHeight()
                Component.onCompleted: slot.reportHeight()
            }

            Rectangle {
                id: frame
                anchors.fill: parent
                radius: root.cornerRadius
                visible: root.editMode
                color: slot.dragging ? ColorUtils.transparentize(root.accentColor, 0.8) : "transparent"
                border.width: 2
                border.color: slot.dragging ? root.accentColor : ColorUtils.transparentize(root.accentColor, 0.55)

                Behavior on color {
                    animation: Appearance.animation.elementMoveFast.colorAnimation.createObject(this)
                }

                Rectangle {
                    anchors {
                        top: parent.top
                        right: parent.right
                        margins: 6
                    }
                    width: 30
                    height: 30
                    radius: height / 2
                    color: root.accentColor

                    MaterialSymbol {
                        anchors.centerIn: parent
                        text: "drag_indicator"
                        iconSize: 20
                        color: Appearance.colors.colOnPrimary
                    }
                }
            }

            MouseArea {
                id: dragArea
                anchors.fill: parent
                enabled: root.editMode
                visible: root.editMode
                cursorShape: slot.dragging ? Qt.ClosedHandCursor : Qt.OpenHandCursor
                property real grabOffset: 0

                onPressed: mouse => {
                    dragArea.grabOffset = dragArea.mapToItem(root, mouse.x, mouse.y).y - slot.y
                    slot.dragY = slot.y
                    root.draggingKey = slot.modelData
                }

                onPositionChanged: mouse => {
                    if (!slot.dragging) return
                    const pointerY = dragArea.mapToItem(root, mouse.x, mouse.y).y
                    slot.dragY = Math.max(0, Math.min(root.height - slot.height, pointerY - dragArea.grabOffset))
                    root.moveKey(slot.modelData, root.indexAtCenter(slot.dragY + slot.height / 2))
                }

                onReleased: finish()
                onCanceled: finish()

                function finish() {
                    if (!slot.dragging) return
                    settleTimer.restart()
                    root.draggingKey = ""
                    root.reordered(root.workingOrder.slice())
                }
            }
        }
    }
}
