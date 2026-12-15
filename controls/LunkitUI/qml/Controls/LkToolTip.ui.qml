import QtQuick
import QtQuick.Controls
import LunkitUI
ToolTip {
    id: tip

    /* enumeration type
    * Qt:The enumeration type is a representation of a C++ enum type. It is not possible to refer to the enumeration type in QML itself; instead, the int or var types can be used when referring to enumeration values from QML code.
    *
    支持以下选项
        Text.NoWrap: （默认）不会执行换行操作。如果文本中换行符不足，那么内容宽度将超过设定的宽度。
        Text.WordWrap: 仅在单词边界处进行换行。如果某个单词太长，内容宽度将超过设定的宽度。
        Text.WrapAnywhere: 换行可以在一行中的任何位置进行，即使是在单词的中间。
        Text.Wrap: 如果可能的话，换行操作会在单词的边界处进行；否则，换行操作会在行内的适当位置进行，即便是在单词的中间位置。
    e.g.
        wrapMode: Text.NoWrap
    */
    property alias wrapMode: content.wrapMode
    font.pixelSize: CustStyle.fontSizeMid
    // delay: 500
    leftPadding: 16
    rightPadding: 16
    topPadding: 6

    bottomPadding: 6
    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            contentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             contentHeight + topPadding + bottomPadding)
    contentItem: Text {
        id: content
        text: tip.text
        font: tip.font
        color: "#ffffff"
        wrapMode: Text.NoWrap
    }

    background: Rectangle {
        color: "transparent"

        Rectangle {

            anchors.fill: parent
            anchors.margins: 0
            color: "#000000"
            opacity: 0.6
            radius: 4
        }
    }
}
