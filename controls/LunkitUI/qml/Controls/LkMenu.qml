import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQml
import Qt5Compat.GraphicalEffects
import LunkitUI.Controls
import LunkitUI

// import QtQuick.Controls.Styles 1.4
Menu {
    id: menu
    implicitWidth: menuWidth
    font.pixelSize: CustStyle.fontSize
    topPadding: 4
    bottomPadding: 4
    spacing: 0
    property int menuWidth: 200
    property int menuItemHeight: 40
    // 是否允许"子菜单标题项"点击触发动作（不展开子菜单）
    property bool titleClickEnabled: false
    // 子菜单标题项被点击时抛出信号
    signal sigTitleClicked()

    // 为子菜单标题项添加快捷键文本属性
    property string shortcutText: ""

    // 快捷键颜色
    property string shortcutTextItemColor: "gray"

    delegate: LkMenuItem{
        implicitWidth: menuWidth
        implicitHeight: menuItemHeight
        // 将父菜单的shortcutText传递给菜单项
        shortcutText: menu.shortcutText
        shortcutTextItemColor: menu.shortcutTextItemColor
    }
    // delegate: LkMenuItem {
    //     implicitWidth: menuWidth
    //     implicitHeight: menuItemHeight
    // }
    contentItem: ListView {
        implicitHeight: contentHeight
        model: menu.contentModel
        interactive: Window.window ? contentHeight + menu.topPadding
                                     + menu.bottomPadding > menu.height : false
        clip: true
        currentIndex: menu.currentIndex
        spacing: menu.spacing
        ScrollIndicator.vertical: ScrollIndicator {}
    }
    //定制整个菜单的背景
    background: Rectangle {
        implicitWidth: menu.implicitWidth
        color: CustStyle.bgThemeColor
        border.width: 0
        radius: 4
        //阴影层
        LkShadow {}
        // Rectangle {
        //     id: shadow
        //     anchors.fill: parent
        //     anchors.margins: 2  // 阴影外扩
        //     anchors.rightMargin: -2  // 阴影外扩
        //     anchors.leftMargin: -2  // 阴影外扩
        //     radius: parent.radius
        //     color: "transparent"
        //     border.width: 1
        //     border.color: "#225A6638"    // 阴影颜色
        // }
    }
    // 当Menu作为子菜单时，设置包装它的MenuItem的属性
    Component.onCompleted: {
        // 当这个Menu被用作子菜单时，它的parent是包装它的MenuItem
        if (menu.parent && menu.parent.shortcutText !== undefined) {
            menu.parent.shortcutText = menu.shortcutText;
        }
    }
}
