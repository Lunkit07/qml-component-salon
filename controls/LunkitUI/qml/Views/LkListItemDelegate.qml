import QtQuick
import QtQuick.Controls
import LunkitUI
Rectangle{
    id: itemDelegate
    //字体 字号 字重 字体颜色
    property int fontSize: CustStyle.fontSizeMid
    property int fontWeight_Header: 500
    property int fontWeight_Content: 400
    property string fontColor: CustStyle.textColorEmphasis
    property int fontAlignment: Text.AlignLeft

    //背景色
    property string bgColor_Header: CustStyle.bgColorTableHeader
    property string bgColor_hover: CustStyle.bgColorTableHover
    property string bgColor_Content: CustStyle.bgColorTableContent
    property string bgColor_alter: CustStyle.bgColorTableAlter
    property string bgColor_select: CustStyle.bgColorTableSelect

    //边框颜色
    property string borderColor: CustStyle.titleSeparatorColor
    // 当前项
    property int currentIndex
    // 点击信号
    signal itemClicked()

    // color: hoverHandler.hovered ? itemDelegate.bgColor_hover :
    //                                          (currentIndex === index ? itemDelegate.bgColor_select  : (index % 2 === 0) ? itemDelegate.bgColor_Content : itemDelegate.bgColor_alter)
    color: {
        if(currentIndex === index) {
            return itemDelegate.bgColor_select
        }
        if(hoverHandler.hovered) {
            return itemDelegate.bgColor_hover
        }
        if(index % 2 === 0) {
            return itemDelegate.bgColor_Content
        }
        return itemDelegate.bgColor_alter
    }
    border.width: 0.5
    border.color: itemDelegate.borderColor

    Label{
        color: itemDelegate.fontColor
        font.pixelSize: itemDelegate.fontSize
        font.weight: itemDelegate.fontWeight_Header
        anchors.fill: parent
        anchors.margins: 6
        verticalAlignment: Text.AlignVCenter
        horizontalAlignment: itemDelegate.fontAlignment
        text: modelData
        renderType: Text.QtRendering
    }

    HoverHandler{
        id: hoverHandler
    }

    TapHandler {
        id: tabhandler
        onTapped: itemDelegate.itemClicked()
    }
}
