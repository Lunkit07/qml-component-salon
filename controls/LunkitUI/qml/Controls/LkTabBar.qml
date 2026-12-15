import QtQml
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.impl
import QtQuick.Controls
import LunkitUI.Controls
import LunkitUI
Control {
    id: control
    implicitWidth: 360
    implicitHeight: 38
    property string textRole: ""
    property string iconRole: ""
    property int tabItemWidth: 120
    property bool moveable: false
    property string defaultIcon: CustStyle.defaultIcon
    property string backgroundColor: CustStyle.tabBarBackgroundColor

    property alias delegate: view.delegate
    property alias model: view.model
    property alias currentIndex: view.currentIndex
    property alias view: view
    property alias moveViewBar: moveViewBar
    // 选项的删除按钮显示
    property bool deleteBtnShow: false
    // 选项的删除按钮启用
    property bool deleteBtnEnabled: true
    // 开启移动视图按钮栏
    property bool openMoveViewBar: true
    property bool contextMenuEnabled: false

    signal itemClicked(int index)
    signal deleteItem(int index)
    signal itemMoved(int from, int to)
    signal tabContextMenuRequested(int index, point pos)

    function canMoveModel() {
        if (!control.model || view.count <= 1) {
            return false
        }

        if (Array.isArray(control.model)) {
            return true
        }

        return typeof control.model.move === "function"
    }

    function adjustCurrentIndexAfterMove(from, to) {
        if (from === to || view.currentIndex < 0) {
            return
        }

        if (view.currentIndex === from) {
            view.currentIndex = to
        } else if (from < view.currentIndex && to >= view.currentIndex) {
            view.currentIndex--
        } else if (from > view.currentIndex && to <= view.currentIndex) {
            view.currentIndex++
        }
    }

    function moveModelItem(from, to) {
        if (!control.canMoveModel() || from === to || from < 0 || to < 0 || from >= view.count || to >= view.count) {
            return
        }

        control.adjustCurrentIndexAfterMove(from, to)

        if (Array.isArray(control.model)) {
            var items = control.model.slice()
            var movedItem = items.splice(from, 1)[0]
            items.splice(to, 0, movedItem)
            control.model = items
        } else if (typeof control.model.move === "function") {
            control.model.move(from, to, 1)
        }

        control.itemMoved(from, to)
    }

    function positionToIndex(position) {
        var step = Math.max(1, control.tabItemWidth + view.spacing)
        return Math.max(0, Math.min(view.count - 1, Math.floor(position / step)))
    }

    // width: 300
    // height: 40
    // 移动视图按钮有边框为了最右侧的边框(与标签栏的边框拼接)视觉不会更粗一些,灵活控制右边距
    // -1时会重叠起来
    // 如果开启移动视图按钮栏就设置为-1
    rightPadding: openMoveViewBar ? -1 : 0

    //绘制背景色
    background: Rectangle {
        border.width: 0
        color: control.backgroundColor
    }
    // margins: 0
    // padding: 0
    contentItem: RowLayout {
        anchors.fill: parent
        // anchors.margins: 0
        spacing: 0
        ListView {
            id: view
            clip: true
            orientation: ListView.Horizontal
            spacing: -1
            Layout.fillWidth: true
            Layout.preferredHeight: parent.height
            // width: parent.width - moveViewBar.width
            // height: parent.height
            boundsMovement: Flickable.StopAtBounds
            boundsBehavior: Flickable.StopAtBounds
            moveDisplaced: Transition {
                NumberAnimation {
                    properties: "x"
                    duration: 120
                }
            }
            delegate: ItemDelegate {
                id: tabItem
                width: control.tabItemWidth
                height: view.height
                property bool dragEnabled: control.moveable && control.canMoveModel()
                text: control.textRole !== "" ? (Array.isArray(control.model) ? modelData[control.textRole] : model[control.textRole]) : modelData
                highlighted: index === view.currentIndex
                onClicked: {
                    view.currentIndex = index
                    control.itemClicked(index)
                }

                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    cursorShape: Qt.ArrowCursor
                    onPressed: function(mouse) {
                        if (!control.contextMenuEnabled || mouse.button !== Qt.RightButton) {
                            return
                        }

                        view.currentIndex = index
                        control.itemClicked(index)
                        control.tabContextMenuRequested(index, tabItem.mapToItem(control, mouse.x, mouse.y))
                        mouse.accepted = true
                    }
                }

                DragHandler {
                    id: dragHandler
                    enabled: tabItem.dragEnabled
                    target: dragContent
                    xAxis.enabled: tabItem.dragEnabled
                    yAxis.enabled: false

                    onActiveChanged: {
                        view.interactive = !active
                        dragContent.z = active ? 1 : 0
                        if (!active) {
                            dragContent.x = 12
                            dragContent.y = 0
                        } else {
                            view.currentIndex = index
                            control.itemClicked(index)
                        }
                    }

                    onTranslationChanged: {
                        if (!active || !tabItem.dragEnabled) {
                            return
                        }

                        var centerX = tabItem.x + dragContent.x + tabItem.width / 2
                        var targetIndex = control.positionToIndex(centerX)
                        if (targetIndex !== index) {
                            control.moveModelItem(index, targetIndex)
                        }
                    }
                }

                // padding: 0
                leftPadding: 12
                rightPadding: 12
                topPadding: 0
                bottomPadding: 0
                contentItem: Item{
                    id: dragContent
                    width: parent.width
                    height: parent.height
                    opacity: dragHandler.active ? 0.9 : 1.0

                    Rectangle {
                        anchors.fill: parent
                        anchors.leftMargin: -12
                        anchors.rightMargin: -12
                        visible: dragHandler.active
                        color: "#FFFFFF"
                        border.width: 1
                        border.color: CustStyle.tabBarBorderColor
                    }

                    // anchors.fill: parent
                    // anchors.verticalCenter: parent.verticalCenter
                    RowLayout{
                        anchors.fill: parent
                        anchors.leftMargin:control.leftPadding
                        anchors.rightMargin:control.rightPadding
                        spacing: 5
                        Image{
                            id:_iconImage
                            Layout.preferredHeight: 16
                            Layout.preferredWidth: 16
                            fillMode:Image.PreserveAspectFit
                            source: control.iconRole !== "" ? ((Array.isArray(control.model) ? modelData[control.iconRole] : model[control.iconRole])) : control.defaultIcon
                            visible: control.iconRole !== "" || defaultIcon !== ""
                        }
                        Text {
                            Layout.fillHeight: true
                            Layout.fillWidth: true
                            text: control.textRole !== "" ? (Array.isArray(control.model) ? modelData[control.textRole] : model[control.textRole]) : modelData

                            color: !enabled ? CustStyle.textColorDisabled : (tabItem.highlighted ? CustStyle.textColorSelected : (tabItem.hovered ? CustStyle.textColorHover : CustStyle.textColorEmphasis))
                            font.pixelSize: control.font.pixelSize
                            elide: Text.ElideRight
                            verticalAlignment: Text.AlignVCenter
                            horizontalAlignment: Text.AlignHCenter
                            renderType: Text.QtRendering
                        }
                        LkImageBtn{
                            id:item_btn_close
                            Layout.preferredWidth: 16
                            Layout.preferredHeight: 16
                            Layout.alignment: Qt.AlignVCenter
                            visible: control.deleteBtnShow && view.currentIndex == index
                            enabled: control.deleteBtnEnabled
                            iconNormal: "qrc:/LunkitUI/assets/icons/close.svg"
                            iconHovered: "qrc:/LunkitUI/assets/icons/closeHovered.svg"
                            iconChecked: "qrc:/LunkitUI/assets/icons/closePressed.svg"
                            iconPress: "qrc:/LunkitUI/assets/icons/closePressed.svg"
                            iconDisabled: "qrc:/LunkitUI/assets/icons/close.svg"
                            onClicked: {
                                control.deleteItem(index)
                            }
                        }
                    }
                }
                // 绘制选项的背景色和边框
                background: Rectangle {
                    border.width: 1
                    border.color: CustStyle.tabBarBorderColor
                    color: parent.highlighted ? CustStyle.tabBarItemSelectedBackgroundColor : CustStyle.tabBarItemBackgroundColor
                }

                LkToolTip {
                    id: tip
                    text: tabItem.text
                    visible: text !== "" && tabItem.hovered
                }

            }
        }


        Rectangle {
            id: moveViewBar
            color: "#FFFFFF"
            // Layout.fillHeight: true
            // Layout.preferredWidth: 70
            Layout.preferredHeight: parent.height
            Layout.preferredWidth: (view.contentWidth > view.width) && control.openMoveViewBar ? 66 : 0
            // height: parent.height
            border.width: 1
            border.color: "#D1D5DD"
            visible: (view.contentWidth > view.width) && control.openMoveViewBar
            RowLayout {
                anchors.leftMargin: 10
                anchors.rightMargin: 10
                anchors.fill: parent
                spacing: 4

                LkToolBtn {
                    objectName: "LkTabBar_left"
                    Layout.preferredWidth: 22
                    Layout.preferredHeight: 22
                    iconUrl: "qrc:/LunkitUI/assets/icons/tabBar_left_arrow.svg"
                    icon.width: 8
                    icon.height: 14
                    enabled: view.contentX !== 0
                    onClicked: view.contentX = Math.max(0, view.contentX - control.tabItemWidth)
                }

                LkToolBtn {
                    objectName: "LkTabBar_right"
                    Layout.preferredWidth: 22
                    Layout.preferredHeight: 22
                    iconUrl: "qrc:/LunkitUI/assets/icons/tabBar_right_arrow.svg"
                    icon.width: 8
                    icon.height: 14
                    enabled: view.contentX + view.width < view.contentWidth
                    onClicked: view.contentX = Math.min(view.contentWidth - control.tabItemWidth, view.contentX + control.tabItemWidth)
                }
            }
        }
    }
    // 整体边框
    Rectangle {
        anchors.fill: parent
        border.width: 1
        border.color: CustStyle.tabBarBorderColor
        color: "transparent"
    }
    // 绘制选中项的下划线
    Item {
        x:0;
        y:0;
        width:view.width;
        height:parent.height;
        // 为了符合选项部分不显示时仅绘制显示部分的线,启用裁剪
        clip:true
        Rectangle {
            id: selectLine
            x: view.currentItem ? (view.mapToItem(control,Qt.point(view.currentItem.x - view.contentX, view.currentItem.y)).x + 1) : 0
            y: parent.height - 1
            color: CustStyle.tabBarItemSelectedUnderLineColor
            width: view.currentItem ? (view.currentItem.width - 2) : 0
            height: 1
        }
    }

}

