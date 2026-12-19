import QtQuick
import Qt5Compat.GraphicalEffects
import qs.modules.common

Item {
    id: root
    required property Item blurSource
    property real cardRadius: 30
    property color tint: Appearance.colors.colPrimaryContainer
    property real tintOpacity: 0.55
    property bool tintEnabled: true
    property real blurRadius: Config.options.background.widgets.blurRadius ?? 32
    property real trackX: 0
    property real trackY: 0

    readonly property real oversample: blurRadius * 1.5

    layer.enabled: true
    layer.effect: OpacityMask {
        maskSource: Rectangle {
            width: root.width; height: root.height
            radius: root.cardRadius
        }
    }

    FastBlur {
        id: blur
        x: -root.oversample
        y: -root.oversample
        width: root.width + root.oversample * 2
        height: root.height + root.oversample * 2
        radius: root.blurRadius
        visible: root.blurSource !== null
        source: root.blurSource ? shaderSource : null

        ShaderEffectSource {
            id: shaderSource
            sourceItem: root.blurSource
            sourceRect: {
                if (!root.blurSource) return Qt.rect(0, 0, 0, 0)
                return Qt.rect(root.trackX - root.oversample, root.trackY - root.oversample, blur.width, blur.height)
            }
            hideSource: false
            live: true
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: root.cardRadius
        // A blur of a flat backdrop is identical to being transparent; keep a
        // neutral frost so the widget stays visible when tint is disabled.
        color: root.tintEnabled ? root.tint : "white"
        opacity: root.tintEnabled ? root.tintOpacity : 0.12
    }
}