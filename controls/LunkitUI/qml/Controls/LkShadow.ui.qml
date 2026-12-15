import QtQuick

//import Qt5Compat.GraphicalEffects

//阴影层  QT_QUICK_BACKEND=software 的时候，layer.enabled: true 会失效
// DropShadow
// {
//     anchors.fill: parent
//     transparentBorder: true
//     horizontalOffset: 0
//     verticalOffset: 1
//     radius: 6
//     samples: 13
//     spread: 0.5
//     color: "#225A6638"
// }

//阴影层  QT_QUICK_BACKEND=software 的时候，layer.enabled: true 会失效
Rectangle {
    id: shadow
    anchors.fill: parent
    radius: 4
    color: "transparent"
    border.width: 1
    border.color: "#225A6638" // 阴影颜色
}
