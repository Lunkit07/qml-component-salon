import QtQuick
import QtQuick.Controls.impl
import QtQuick.Templates as T
import QtQuick.Controls
import QtQuick.Layouts

import Qt5Compat.GraphicalEffects
import QtQuick.Effects
import LunkitUI
ComboBox {
    id: control

    property string placeholderText: "请选择"
    property var textHorizontalAlignment : Text.AlignLeft
    property var fontColor : "#3A4450"
    property var bgColor: "transparent"
    property string popupColor: "#FFFFFF"
    property int maxPopupHeight: 400 // 最大弹窗高度
    property int itemHeight: 32 // 每个项目的高度
    property string iconRole: "iconSource"
    property bool enableClearBtn: false
    font.pixelSize: CustStyle.fontSize

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding,
                             implicitIndicatorHeight + topPadding + bottomPadding)

    leftPadding: padding + (!control.mirrored || !indicator || !indicator.visible ? 2 : indicator.width + spacing)
    rightPadding: padding + (control.mirrored || !indicator || !indicator.visible ? 12 : indicator.width + spacing)

    delegate: ItemDelegate {
        id: delegate
        padding: 0
        required property var model
        required property int index
        hoverEnabled: control.hoverEnabled
        width: control.width
        contentItem:Item{
            RowLayout{
                id: contentItemLayout
                anchors.fill: parent
                anchors.leftMargin:control.leftPadding
                anchors.rightMargin:control.rightPadding
                spacing: 5
                Rectangle {
                    color: "transparent"
                    width: control.leftPadding < contentItemLayout.spacing ?
                            contentItemLayout.spacing : control.leftPadding - contentItemLayout.spacing
                }

                Image{
                    id:_iconImage
                    visible: model[control.iconRole] !== undefined
                    Layout.preferredHeight:20
                    Layout.preferredWidth:20
                    fillMode:Image.PreserveAspectFit
                    source: model[control.iconRole] === undefined ? "" : model[control.iconRole]
                }
                Text {
                    Layout.fillHeight: true
                    Layout.fillWidth: true
                    text: model[control.textRole]//control.textRole ? (Array.isArray(control.model) ? control.model[index] : model[control.textRole]) : modelData

                    color: control.currentIndex === index ? "#0176F6" : control.fontColor
                    font.pixelSize: control.font.pixelSize
                    elide: Text.ElideRight
                    verticalAlignment: Text.AlignVCenter
                    horizontalAlignment: control.textHorizontalAlignment
                    renderType: Text.QtRendering
                }
            }
        }

        background: Rectangle {
            implicitHeight: itemHeight
            Rectangle{
                width: parent.width - 12
                height: parent.height
                anchors.centerIn: parent
                color: "#E6F1FE"
                visible: delegate.hovered
            }

            color: control.popupColor
        }
    }

    indicator: Image {
        width: 16
        height: 16
        x: control.mirrored ? control.rightPadding : control.width - width - control.leftPadding - 8
        y: control.topPadding + (control.availableHeight - height) / 2
        source: {
            if (!enableClearBtn || control.currentIndex === -1) {
                return control.popup.visible ? "qrc:/LunkitUI/assets/icons/ComboBoxUp.svg" : "qrc:/LunkitUI/assets/icons/ComboBoxDown.svg";
            } else {
                if (control.hovered && !control.popup.visible)
                    return "qrc:/LunkitUI/assets/icons/comboboxClose.png";
                return control.popup.visible ? "qrc:/LunkitUI/assets/icons/ComboBoxUp.svg" : "qrc:/LunkitUI/assets/icons/ComboBoxDown.svg";
            }
        }
        opacity: enabled ? 1 : 0.3
        TapHandler{
            enabled: control.currentIndex !== -1 && enableClearBtn
            onTapped: {
                control.currentIndex = -1
            }
        }
    }

    contentItem: T.TextField {
        leftPadding: !control.mirrored ? 10 : control.editable && activeFocus ? 3 : 1
        rightPadding: control.mirrored ? 10 : control.editable && activeFocus ? 3 : 1
        topPadding: 6 - control.padding
        bottomPadding: 6 - control.padding
        font.pixelSize: control.font.pixelSize
        text: control.editable ? control.editText : control.currentIndex !== -1 ? control.displayText : control.placeholderText

        enabled: control.editable
        autoScroll: control.editable
        readOnly: control.down
        inputMethodHints: control.inputMethodHints
        validator: control.validator
        selectByMouse: control.selectTextByMouse
        //elide: Text.ElideRight
        renderType: Text.QtRendering
        color: (!control.enabled || control.currentIndex === -1) ? CustStyle.placeholderTextColor : control.fontColor
        selectionColor: control.palette.highlight
        selectedTextColor: control.palette.highlightedText
        verticalAlignment: Text.AlignVCenter
        horizontalAlignment: control.textHorizontalAlignment
        background: Rectangle {
            visible: control.enabled && control.editable && !control.flat
            border.width: parent && parent.activeFocus ? 2 : 1
            border.color: parent && parent.activeFocus ? "#0176F6" : "transparent"
            color:"transparent"
        }
    }



    background: Rectangle {
        implicitWidth: 160
        implicitHeight: 32
        border.color: !enabled ? CustStyle.colorBorderDisabledBtn :
                       control.popup.visible ? CustStyle.colorPrimary :
                       control.hovered ? CustStyle.borderColorHovered : CustStyle.borderColorDisable
        border.width: 1
        radius: 4
        color: enabled ? bgColor : CustStyle.bgColorDisable
    }

    // 在组件加载时查找滚动容器并连接信号
    Component.onCompleted: {
        // 查找最近的滚动容器
        var scrollContainer = findScrollableParent(control)
        if (scrollContainer) {
            // 连接滚动容器的滚动信号
            if (scrollContainer.contentY !== undefined) {
                scrollContainer.contentYChanged.connect(function() {
                    if (popup && popup.visible) {
                        popup.close()
                    }
                })
            }
            // 对于Flickable类型
            if (scrollContainer.flicking !== undefined) {
                scrollContainer.flickingChanged.connect(function() {
                    if (popup.visible && scrollContainer.flicking) {
                        popup.close()
                    }
                })
            }
            // 对于ScrollView类型
            if (scrollContainer.ScrollBar && scrollContainer.ScrollBar.vertical) {
                scrollContainer.ScrollBar.vertical.positionChanged.connect(function() {
                    if (popup && popup.visible) {
                        popup.close()
                    }
                })
            }
        }
    }

    // 辅助函数：查找可滚动的父容器
    function findScrollableParent(item) {
        var parent = item.parent
        while (parent) {
            // 检查常见的可滚动容器类型
            if (parent instanceof Flickable ||
                parent instanceof ScrollView ||
                (parent.hasOwnProperty("contentHeight") && parent.hasOwnProperty("contentY")) ||
                (parent.hasOwnProperty("moving") && parent.hasOwnProperty("contentY"))) {
                return parent
            }
            // 如果到达窗口根节点，停止查找
            if (parent === parent.Window || parent === parent.ApplicationWindow) {
                break
            }
            parent = parent.parent
        }
        return null
    }

    popup: Popup {
        id: popup
        x: 0
        y: control.height
        width: control.width
        // height: Math.min(contentItem.implicitHeight, control.Window.height - topMargin - bottomMargin)
        height: Math.min(contentItem.implicitHeight+topPadding+topPadding, control.Window.height - topMargin - bottomMargin)
//        height:  Math.min(contentItem.implicitHeight, control.Window.height - topMargin - bottomMargin) > ApplicationWindow.contentItem.height - (control.height + control.y)
//                            ? ApplicationWindow.contentItem.height - (control.height + control.y)
//                            :  (Math.min(contentItem.implicitHeight, control.Window.height - topMargin - bottomMargin) + 20)

        padding:0

        anchors.centerIn: undefined  // 清除可能的居中锚点


        topPadding: 4
        bottomPadding: 4

        // 动态调整弹窗位置
        onAboutToShow: {
            updatePopupPosition()
        }

        function updatePopupPosition() {
            // 获取控件在窗口中的全局位置
            var globalPos = control.mapToItem(null, 0, 0)

            // 计算可用空间
            var availableHeightBelow = control.Window.height - globalPos.y - control.height - 10
            var availableHeightAbove = globalPos.y - 10

            // 计算内容高度
            var itemCount = control.count
            var contentHeight = Math.min(itemCount * itemHeight, maxPopupHeight) + topPadding + bottomPadding

            // 智能选择弹出方向
            if (contentHeight > availableHeightBelow && availableHeightAbove > availableHeightBelow) {
                // 向上弹出
                y = -contentHeight
                height = Math.min(contentHeight, availableHeightAbove)
            } else {
                // 向下弹出
                y = control.height
                height = Math.min(contentHeight, availableHeightBelow)
            }
        }

        contentItem: ListView {
            id: listView
            clip: true
            // 使用显式计算的高度，避免依赖contentHeight
            implicitHeight: Math.min(control.count * itemHeight, maxPopupHeight)
            model: control.delegateModel
            currentIndex: control.highlightedIndex
            highlightMoveDuration: 0
            interactive: true

            // 防止滚动事件传递给父级
            boundsBehavior: Flickable.StopAtBounds

            T.ScrollIndicator.vertical: ScrollIndicator {
                id: scrollIndicator
                active: true
            }
        }

        background: Rectangle {
            color: control.popupColor
            radius: 4
            layer.enabled: true
            layer.effect: DropShadow {
                horizontalOffset: 0
                verticalOffset: 2
                radius: 8
                samples: 17
                color: "#1A000000"
            }
        }

        // 确保弹窗在正确的位置层级
        parent: control
    }
}
