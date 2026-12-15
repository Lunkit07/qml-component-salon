import QtQuick
import QtQuick.Controls
import LunkitUI
ItemDelegate {
    id: control
    // 文本角色
    property string textRole: "display"
    // 文本颜色
    property string textColor: CustStyle.textColorEmphasis
    // 文本显示大小
    property int textSize: CustStyle.fontSizeMid
    // 文本水平对齐方式
    property int textHorizontalAlignment: Text.AlignHCenter
    // 文本垂直对齐方式
    property int textVerticalAlignment: Text.AlignVCenter
    // 文本省略方式
    property int textElide: Text.ElideRight
    // 是否隔行换色
    property bool isAlterRowChangeColor: true
    // 单元格背景色
    property string bgColorTableContent: CustStyle.bgColorTableContent
    // 单元格背景隔行换色
    property string bgColorTableAlter: CustStyle.bgColorTableAlter
    // 单元格背景悬浮色
    property string bgColorTableHover: CustStyle.bgColorTableHover
    // 单元格背景选中色
    property string bgColorTableSelect: CustStyle.bgColorTableSelect
    // 单元格边框宽度
    property int borderWidth: 1
    // 单元格边框色
    property string borderColor: CustStyle.bgColorTableBorder
    // 表格当前悬浮行
    property int tableCurrentHoverRow: -1
    property int tableCurrentRow: -1
    text: model[textRole] ?? ""
    // 内容项左边距 UI设计稿-左右边距为10
    leftPadding: 10
    rightPadding: 10
    // 内容项左边距 UI设计稿-上下边距为13
    topPadding: 13
    bottomPadding: 13
    // ItemDelegate的属性默认是8,调整为0
    spacing: 0
    required property int row
    required property int column
    required property bool selected
    required property bool current
    required property bool editing

    background: Rectangle {
        color: {
            if(tableCurrentRow === row) {
                return control.bgColorTableSelect
            }
            if(tableCurrentHoverRow === row) {
                return control.bgColorTableHover
            }
            if(current) {
                return control.bgColorTableSelect
            }
            if(control.selected) {
                return control.bgColorTableSelect
            }
            if(control.hovered) {
                return control.bgColorTableHover
            }
            if(row === control.tableCurrentHoverRow) {
                return control.bgColorTableHover
            }
            // 隔行换色,首行是bgColorTableContent
            if(control.isAlterRowChangeColor && row % 2) {
                return control.bgColorTableAlter
            }
            return control.bgColorTableContent
        }
        border.width: control.borderWidth
        border.color: control.borderColor
    }
    contentItem: Text {
        elide: control.textElide
        font.pixelSize: control.textSize
        horizontalAlignment: control.textHorizontalAlignment
        verticalAlignment: control.textVerticalAlignment
        color: control.textColor
        text: model[control.textRole] ?? ""
    }
}


