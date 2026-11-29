import qs.modules.common.widgets
import qs.modules.common
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

RippleButton {
    id: root
    property string buttonIcon
    property string infoText: ""
    // false: the service owns the state; the switch only asks.
    property bool selfToggle: true
    signal toggleRequested()
    property alias iconSize: iconWidget.iconSize
    // Optional recolor hooks — defaults match the old hard-coded colors,
    // so callers opt in (e.g. dashboard tertiary pass-through).
    property color colText: Appearance.colors.colOnSecondaryContainer
    property color colIcon: Appearance.colors.colOnSecondaryContainer
    property color switchActiveColor: Appearance.colors.colPrimaryContainer
    property color switchThumbColor: Appearance.colors.colPrimary
    property real squeeze: 1
    colBackgroundHover: "transparent"

    Layout.fillWidth: true
    Layout.bottomMargin: 6 * root.squeeze //Visually it works and I don't know why this should be handled by the parent.
    implicitHeight: contentItem.implicitHeight + 8 * root.squeeze
    font.pixelSize: Appearance.font.pixelSize.small * root.squeeze
    
    onClicked: {
        if (root.selfToggle) checked = !checked;
        else root.toggleRequested();
    }

    contentItem: RowLayout {
        spacing: 10 * root.squeeze
        OptionalMaterialSymbol {
            id: iconWidget
            icon: root.buttonIcon
            iconColor: root.colIcon
            opacity: root.enabled ? 1 : 0.4
            iconSize: Appearance.font.pixelSize.larger * root.squeeze
        }
        StyledText {
            id: labelWidget
            Layout.fillWidth: true
            text: root.text
            font: root.font
            color: root.colText
            opacity: root.enabled ? 1 : 0.4
            wrapMode: Text.Wrap
        }
        InfoTooltipIcon {
            visible: root.infoText !== ""
            tooltipText: root.infoText
        }
        StyledSwitch {
            id: switchWidget
            down: root.down
            Layout.fillWidth: false
            scale: 0.75 * root.squeeze
            checked: root.checked
            activeColor: root.switchActiveColor
            thumbColor: root.switchThumbColor
            onClicked: root.clicked()
        }
    }
}
