import QtQuick
import QtQuick.Layouts

RowLayout {
    id: root
    property bool uniform: false
    property real squeeze: 1
    spacing: 4 * root.squeeze
    uniformCellSizes: uniform
}
