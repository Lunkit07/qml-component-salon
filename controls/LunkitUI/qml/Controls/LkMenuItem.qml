import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import LunkitUI.Controls
import LunkitUI

MenuItem {
    id: control

    implicitWidth: implicitContentWidth
    implicitHeight: 40

    font.pixelSize: CustStyle.fontSize
    leftPadding: 16
    spacing: 0
    rightPadding: 12
    property string textCheckedColor: CustStyle.colorPrimary
    property alias tooltipText: toolTip.text
    property alias tooltipWorpModel: toolTip.wrapMode
    property int hoverSpacing: 8
    // 快捷键文本颜色，默认与子菜单标题项一致（LkMenu 传播的默认值也是 gray）。
    property color shortcutTextItemColor: "gray"

    // 快捷键文本属性
    property string shortcutText: ""
    // 图片相关属性
    property string iconUrl: ""           // 图标路径
    property int iconSize: 20             // 图标大小
    property bool iconVisible: true       // 图标是否可见

    // 新增：下划线相关属性
    property bool showUnderline: false    // 是否显示底部下划线
    property color underlineColor: "#E0E0E0"  // 下划线颜色
    property int underlineHeight: 1       // 下划线高度

    property alias toolTipObj: toolTip
    // 菜单项被触发后菜单随即关闭，此时收不到悬停离开事件，用该标记收起残留的悬浮提示。
    property bool tooltipSuppressed: false
    // signal signalHideToolTip

    //    function hideToolTip(){
    //        toolTip.close()
    //    }
    Component.onDestruction: visible = false
    Keys.onPressed: toolTip.visible = false
    //    onVisibleChanged: {
    //        if(visible === false){
    //            hideToolTip()
    //        }
    //    }
    //    onFocusChanged: {
    //        if(focus === false){
    //            hideToolTip()
    //        }
    //    }
    //    Keys.onPressed: {
    //        hideToolTip()
    //    }
    // 当该条目是"子菜单标题项"且子菜单允许标题点击时，拦截点击并发信号
    MouseArea{
        anchors.fill: parent
        enabled: control.subMenu && control.subMenu.titleClickEnabled
        hoverEnabled: false
        onClicked: {
            if(control.subMenu) {
                control.subMenu.sigTitleClicked()
            }
            mouse.accepted = true
        }
    }

    states: [
        State {
            when: !control.visible
            PropertyChanges {
                target: toolTip
                visible: false
            }
        }
    ]

    // contentItem: Text {
    //     text: control.text
    //     font: control.font
    //     readonly property real arrowPadding: control.subMenu
    //                                          && control.arrow ? control.arrow.width
    //                                                             + control.spacing : 0
    //     readonly property real indicatorPadding: control.checkable
    //                                              && control.indicator ? control.indicator.width
    //                                                                     + control.spacing : 0
    //     leftPadding: !control.mirrored ? indicatorPadding : arrowPadding
    //     rightPadding: control.mirrored ? indicatorPadding : arrowPadding
    //     //opacity: enabled ? 1.0 : 0.3
    //     color: enabled ? control.checked ? textCheckedColor : CustStyle.textColorTitle : CustStyle.placeholderTextColor
    //     horizontalAlignment: Text.AlignLeft
    //     verticalAlignment: Text.AlignVCenter
    //     renderType: Text.NativeRendering
    //     elide: Text.ElideLeft
    // }
    contentItem: RowLayout {
        anchors.fill: parent
        anchors.leftMargin: control.leftPadding
        anchors.rightMargin: control.rightPadding
        spacing: control.spacing
        // 图标
        Image {
            id: iconImage
            width: control.iconSize
            height: control.iconSize
            Layout.alignment: Qt.AlignVCenter
            source: control.iconUrl
            visible: control.iconVisible && control.iconUrl !== ""
            fillMode: Image.PreserveAspectFit
            opacity: control.enabled ? 1.0 : 0.3
        }
        // 主文本
        Text {
            id: mainText
            text: control.text
            font: control.font
            color: control.enabled ?
                  (control.checked ? control.textCheckedColor : CustStyle.textColorTitle) :
                  CustStyle.placeholderTextColor
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignLeft
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        // 快捷键文本 - 对于子菜单项，需要给箭头留出空间
        Text {
            id: shortcutTextItem
            visible: control.shortcutText !== ""
            text: control.shortcutText
            font: control.font
            color: control.enabled ? control.shortcutTextItemColor : CustStyle.placeholderTextColor
            // Layout.preferredWidth: control.shortcutColumnWidth
            Layout.alignment: Qt.AlignRight
            // 子菜单项的右侧有箭头图标，快捷键文本需要额外留出空间，避免压住箭头。
            Layout.rightMargin: control.subMenu ? 20 : 4
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideLeft
            // opacity: 0.7
            opacity: control.shortcutText !== "" ? 0.9 : 0.0  // 没有文本时不显示颜色，但仍占位
        }

        // 箭头占位列（固定宽度），保证所有行右侧预留相同空间
        Item {
            id: arrowPlaceholder
            // Layout.preferredWidth: control.arrowColumnWidth
            Layout.alignment: Qt.AlignVCenter
        }
    }

    // 用独立连接监听自身信号，避免在控件里重写 onTriggered 与使用方的同名处理器互相覆盖。
    Connections {
        target: control

        // 菜单项被点击触发时抑制悬浮提示，避免菜单关闭后提示残留。
        function onTriggered() {
            control.tooltipSuppressed = true
        }

        // 悬停状态变化时复位抑制标记，保证后续悬停仍能正常显示提示。
        function onHoveredChanged() {
            control.tooltipSuppressed = false
        }
    }

    LkToolTip {
        id: toolTip
        parent: control
        visible: control.hovered && !control.tooltipSuppressed
                 && (tooltipText !== "") && control.visible
        y: control.height
    }

    indicator: Item {}

    arrow: Rectangle {
        implicitWidth: 16
        implicitHeight: 16

        x: control.mirrored ? control.leftPadding : control.width - width - control.rightPadding
        y: control.topPadding + (control.availableHeight - height) / 2
        color: "transparent"
        visible: control.subMenu
        Image {
            anchors.fill: parent
            mirror: control.mirrored
            // 箭头图标由 LunkitUI 自身资源注册，沿用本模块的 qrc:/LunkitUI/assets 路径。
            source: control.subMenu ? "qrc:/LunkitUI/assets/icons/arrow-indicator.svg" : ""
        }
    }

    background: Rectangle {
        height: parent.height
        width: control.width
        color: "transparent"

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width
            height: parent.height - hoverSpacing
            visible: !control.enabled ? false : control.subMenu ? control.highlighted : control.hovered
            color: CustStyle.bgColorHovered
        }

        // 底部下划线
        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.leftMargin: 10
            anchors.rightMargin: 10
            height: control.underlineHeight
            color: control.underlineColor
            visible: control.showUnderline
        }
    }
}
