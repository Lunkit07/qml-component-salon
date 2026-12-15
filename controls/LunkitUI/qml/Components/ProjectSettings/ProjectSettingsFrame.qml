import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import LunkitUI
import LunkitUI.Popup
import LunkitUI.Controls
import LunkitUI.Views

FocusScope {
    id: root

    property string title: ""
    // 默认保持预览页提示，真实配置页可覆盖说明。
    property string descriptionText: qsTr("示例数据 · 本页修改不会保存")
    property Component pageContent
    property real minimumContentWidth: 800
    property bool autoCloseOnConfirm: true
    property bool autoCloseOnCancel: true
    property bool confirmEnabled: true
    property bool applyEnabled: false
    // 工程配置写入的运行锁；由具体设置页注入，平台本机设置保持 false。
    property bool projectEditLocked: false
    property bool busy: false
    // 宿主仅为设置分组内的弹窗注入导航；其他使用此外壳的弹窗保持原布局。
    property var navigationItems: []
    // 导航模式下的分组标题，由宿主按分组注入；未注入时沿用工程设置标题。
    property string navigationTitle: qsTr("工程设置")
    property string currentPageId: ""
    property bool hasPendingChanges: false
    readonly property bool navigationEnabled: root.navigationItems.length > 0
    readonly property bool interactionBlocked: root.busy || settingsSync.active || root.navigationPending
        || root.applyingForNavigation || switchConfirmation.visible
    property string pendingPageId: ""
    property bool navigationPending: false
    property bool applyingForNavigation: false
    readonly property bool closeOnBackdropClick: false

    // 页面只表达关闭意图，宿主负责销毁实例及其临时状态。
    signal closeRequested()
    // 无入参、无返回值；离页取消或保存失败时通知宿主停止账号切换。
    signal accountSwitchCloseCancelled()
    property bool closingForAccountSwitch: false
    // 无入参、无返回值；复用三选项草稿处理，忙碌或其他确认占用时拒绝切换。
    function requestAccountSwitchClose() {
        if (root.interactionBlocked) { root.accountSwitchCloseCancelled(); return }
        root.closingForAccountSwitch = true
        root.requestNavigation("__accountSwitch__")
    }
    signal confirmRequested()
    signal cancelRequested()
    signal applyRequested()
    // targetPageId 为已完成离页检查的目标组件标识，由宿主切换；无返回值。
    signal navigationRequested(string targetPageId)

    // 无入参、无返回值；可操作时提交当前页，是否关闭由页面的同步或异步结果决定。
    function requestConfirm() {
        if (root.interactionBlocked || root.projectEditLocked || !root.confirmEnabled)
            return
        root.confirmRequested()
        // 处理者可在信号中进入忙碌状态，异步完成后再主动请求关闭。
        if (root.autoCloseOnConfirm && !root.busy)
            root.closeRequested()
    }

    // 无入参、无返回值；沿用当前页取消回调，忙碌或切页确认期间不关闭外层窗口。
    function requestCancel() {
        if (root.interactionBlocked)
            return
        root.cancelRequested()
        if (root.autoCloseOnCancel && !root.busy)
            root.closeRequested()
    }

    // targetPageId 为目标组件标识；无返回值，先结束字段编辑，再检查离页时是否需要处理草稿。
    function requestNavigation(targetPageId) {
        if (root.interactionBlocked || targetPageId === root.currentPageId)
            return
        root.pendingPageId = targetPageId
        root.navigationPending = true
        root.forceActiveFocus()
        Qt.callLater(function() {
            root.navigationPending = false
            if (root.busy) {
                root.pendingPageId = ""
                if (root.closingForAccountSwitch) {
                    root.closingForAccountSwitch = false
                    root.accountSwitchCloseCancelled()
                }
                return
            }
            if (root.hasPendingChanges)
                switchConfirmation.open()
            else
                root.finishNavigation()
        })
    }

    // 无入参、无返回值；锁定当前页并通知宿主切换，宿主在回调结束后释放页面。
    function finishNavigation() {
        if (root.pendingPageId === "")
            return
        root.navigationPending = true
        if (root.closingForAccountSwitch) {
            root.cancelRequested()
            Qt.callLater(root.closeRequested)
        } else {
            root.navigationRequested(root.pendingPageId)
        }
    }

    // closeOnSuccess 表示确定后关闭，execution 为遮罩绘制后在界面线程发起保存的无参回调。无返回值。
    function beginSettingsSubmission(closeOnSuccess, execution) {
        if (settingsSync.active)
            return
        if (root.busy) {
            root.completeSubmission(false)
            return
        }
        root.forceActiveFocus()
        settingsSync.closeAfterSave = closeOnSuccess
        settingsSync.active = true
        settingsSync.begin(function() {
            try {
                execution()
            } catch (error) {
                root.completeSubmission(false)
                LkNotification.error(qsTr("工程设置同步失败：%1").arg(String(error)))
            }
        })
    }

    // success 是当前页最终提交结果。释放遮罩，成功时完成请求的关闭或切页，失败时保留草稿。无返回值。
    function completeSubmission(success) {
        const closeAfterSave = settingsSync.active && settingsSync.closeAfterSave
        settingsSync.active = false
        if (success && closeAfterSave) {
            Qt.callLater(root.closeRequested)
            return
        }
        if (!root.applyingForNavigation)
            return
        root.applyingForNavigation = false
        if (success)
            root.finishNavigation()
        else {
            root.pendingPageId = ""
            if (root.closingForAccountSwitch) {
                root.closingForAccountSwitch = false
                root.accountSwitchCloseCancelled()
            }
        }
    }

    clip: true
    focus: true
    Component.onCompleted: Qt.callLater(root.forceActiveFocus)

    // 子控件先处理按键，未消费的 Esc 再关闭当前页面。
    Keys.priority: Keys.AfterItem
    Keys.onEscapePressed: function(event) {
        root.requestCancel()
        event.accepted = true
    }

    Rectangle {
        anchors.fill: parent
        color: CustStyle.bgThemeColor
        border.color: CustStyle.borderColorDisable
        radius: 7
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: 64

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 24
                anchors.rightMargin: 24
                spacing: 16

                Text {
                    Layout.fillWidth: true
                    text: root.navigationEnabled ? root.navigationTitle : root.title
                    color: CustStyle.textColorEmphasis
                    font.pixelSize: CustStyle.fontSizeBig
                    font.bold: true
                    elide: Text.ElideRight
                }
                LkSecondBtn {
                    Layout.preferredWidth: 36
                    Layout.preferredHeight: 36
                    text: "×"
                    font.pixelSize: 20
                    leftRightPadding: 0
                    checkable: false
                    tipText: qsTr("关闭")
                    enabled: !root.interactionBlocked
                    onClicked: root.requestCancel()
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 1
            color: CustStyle.titleSeparatorColor
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: 0
            spacing: 0

            Item {
                visible: root.navigationEnabled
                Layout.preferredWidth: 180
                Layout.minimumWidth: 180
                Layout.maximumWidth: 180
                Layout.fillHeight: true

                ListView {
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 4
                    clip: true
                    model: root.navigationItems
                    enabled: !root.interactionBlocked

                    delegate: AbstractButton {
                        id: navigationButton
                        required property var modelData
                        readonly property bool selected: modelData.componentId === root.currentPageId
                        width: ListView.view.width
                        height: 44
                        padding: 12
                        hoverEnabled: true
                        enabled: modelData.available
                        onClicked: root.requestNavigation(modelData.componentId)

                        background: Rectangle {
                            radius: 4
                            color: navigationButton.selected ? "#E6F1FE"
                                : navigationButton.hovered ? "#F5F8FC" : "transparent"
                        }
                        contentItem: RowLayout {
                            spacing: 8
                            Image {
                                Layout.preferredWidth: 20
                                Layout.preferredHeight: 20
                                // 选中态优先使用分组提供的选中图标，未提供时沿用统一图标。
                                source: navigationButton.selected && navigationButton.modelData.selectedIcon
                                        ? navigationButton.modelData.selectedIcon
                                        : navigationButton.modelData.icon
                                fillMode: Image.PreserveAspectFit
                            }
                            Text {
                                Layout.fillWidth: true
                                text: navigationButton.modelData.label
                                color: !navigationButton.enabled ? CustStyle.textSecondaryColor
                                    : navigationButton.selected ? CustStyle.colorPrimary : CustStyle.textColorEmphasis
                                font.pixelSize: CustStyle.fontSize
                                elide: Text.ElideRight
                            }
                        }
                    }
                }
            }

            Rectangle {
                visible: root.navigationEnabled
                Layout.preferredWidth: 1
                Layout.fillHeight: true
                color: CustStyle.titleSeparatorColor
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumWidth: 0
                Layout.minimumHeight: 0
                spacing: 0

                Text {
                    visible: root.navigationEnabled
                    Layout.fillWidth: true
                    Layout.margins: 24
                    Layout.bottomMargin: 12
                    text: root.title
                    color: CustStyle.textColorEmphasis
                    font.pixelSize: CustStyle.fontSizeBig
                    font.bold: true
                }

                Rectangle {
                    visible: root.navigationEnabled
                    Layout.fillWidth: true
                    Layout.leftMargin: 24
                    Layout.rightMargin: 24
                    Layout.preferredHeight: 1
                    color: CustStyle.titleSeparatorColor
                }

                Text {
                    Layout.fillWidth: true
                    Layout.leftMargin: 24
                    Layout.rightMargin: 24
                    Layout.topMargin: 12
                    Layout.bottomMargin: 12
                    visible: root.descriptionText !== ""
                    text: root.descriptionText
                    color: CustStyle.textSecondaryColor
                    font.pixelSize: CustStyle.fontSize
                    wrapMode: Text.Wrap
                }

                LkScrollView {
                    id: contentScroll
                    enabled: !root.interactionBlocked
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.minimumWidth: 0
                    Layout.minimumHeight: 0
                    contentWidth: Math.max(availableWidth, root.minimumContentWidth)
                    contentHeight: Math.max(availableHeight, contentLoader.height + 48)

                    Item {
                        implicitWidth: root.minimumContentWidth
                        implicitHeight: contentLoader.height + 48
                        width: contentScroll.contentWidth
                        height: contentScroll.contentHeight

                        Loader {
                            id: contentLoader
                            x: 24
                            y: 24
                            width: parent.width - 48
                            height: item ? item.implicitHeight : 0
                            sourceComponent: root.pageContent
                        }
                    }
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 1
            color: CustStyle.titleSeparatorColor
        }

        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: 64

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 24
                anchors.rightMargin: 24
                spacing: 12

                Item { Layout.fillWidth: true }
                LkPrimaryBtn {
                    text: qsTr("确定")
                    checkable: false
                    enabled: root.confirmEnabled && !root.interactionBlocked && !root.projectEditLocked
                    onClicked: root.requestConfirm()
                }
                LkSecondBtn {
                    text: qsTr("取消")
                    checkable: false
                    enabled: !root.interactionBlocked
                    onClicked: root.requestCancel()
                }
                LkSecondBtn {
                    text: qsTr("应用")
                    enabled: root.applyEnabled && !root.interactionBlocked && !root.projectEditLocked
                    checkable: false
                    onClicked: root.applyRequested()
                }
            }
        }
    }

    LkDeferredOperationPopup {
        id: settingsSync
        parent: root
        trackFileOperation: false
        property bool closeAfterSave: false
        text: qsTr("正在同步设置，请稍候…")
        onExecutionCancelled: root.completeSubmission(false)
    }

    Popup {
        id: switchConfirmation
        anchors.centerIn: Overlay.overlay
        parent: Overlay.overlay
        width: Math.min(560, root.width - 32)
        padding: 24
        modal: true
        focus: true
        closePolicy: Popup.CloseOnEscape
        enter: Transition {}
        exit: Transition {}

        background: Rectangle {
            color: CustStyle.bgThemeColor
            radius: 7
            border.color: CustStyle.titleSeparatorColor
        }
        onClosed: {
            if (!root.applyingForNavigation && !root.navigationPending) {
                root.pendingPageId = ""
                if (root.closingForAccountSwitch) {
                    root.closingForAccountSwitch = false
                    root.accountSwitchCloseCancelled()
                }
            }
            root.forceActiveFocus()
        }

        contentItem: ColumnLayout {
            spacing: 20
            Text {
                Layout.fillWidth: true
                text: qsTr("处理当前页修改")
                color: CustStyle.textColorEmphasis
                font.pixelSize: CustStyle.fontSizeBig
                font.bold: true
            }
            Text {
                Layout.fillWidth: true
                text: qsTr("“%1”有尚未应用或保存完成的内容。切换前请选择处理方式。\n放弃修改仅丢弃未提交的输入，不撤销已生效的配置和已执行的操作。").arg(root.title)
                color: CustStyle.textColorEmphasis
                font.pixelSize: CustStyle.fontSize
                wrapMode: Text.Wrap
            }
            RowLayout {
                Layout.fillWidth: true
                spacing: 8
                Item { Layout.fillWidth: true }
                LkSecondBtn {
                    text: qsTr("留在本页")
                    checkable: false
                    onClicked: switchConfirmation.close()
                }
                LkSecondBtn {
                    text: qsTr("放弃修改并切换")
                    checkable: false
                    onClicked: {
                        root.navigationPending = true
                        switchConfirmation.close()
                        root.finishNavigation()
                    }
                }
                LkPrimaryBtn {
                    text: qsTr("应用并切换")
                    checkable: false
                    enabled: root.applyEnabled && !root.busy && !root.projectEditLocked
                    onClicked: {
                        root.applyingForNavigation = true
                        switchConfirmation.close()
                        root.applyRequested()
                    }
                }
            }
        }
    }
}
