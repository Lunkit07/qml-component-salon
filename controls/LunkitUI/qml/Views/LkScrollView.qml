import QtQuick
import QtQuick.Controls
import QtQuick.Controls.impl
import QtQuick.Templates as T
T.ScrollView{
    id: frame
    clip: true

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            contentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             contentHeight + topPadding + bottomPadding)

    background: Rectangle{
        color: "transparent"
        border.width: 0
    }

    ScrollBar.horizontal: ScrollBar {
        parent: frame
        x: frame.leftPadding
        y: frame.height - height
        width: frame.availableWidth
        height: 12
        active: frame.ScrollBar.vertical.active
    }
    ScrollBar.vertical:ScrollBar {
        id: verticalBar
        parent: frame
        x: frame.mirrored ? 0 : frame.width - width
        y: frame.topPadding
        z: 10
        //可以判断下另一边的scrollbar，减去其高度避免重叠
        height: frame.availableHeight
        width: 12
        policy: ScrollBar.AsNeeded

        background: Rectangle{
            id:bg
            color: "transparent"
            border.width: 0
            width: verticalBar.width

        }
        contentItem: Rectangle {
            id: handel
            implicitWidth: bg.width
            radius: bg.width / 2
            color:  frame.implicitContentHeight > frame.height ? "#32000000" : "transparent"

        }
    }

}
