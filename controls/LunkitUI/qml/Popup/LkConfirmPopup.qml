import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import LunkitUI
import LunkitUI.Controls

// 通用二次确认弹窗：只展示提示并通知用户选择，业务预览和提交由调用页面负责。
LkPopup {
    id: control

    // 正文按纯文本显示；调用方负责提供完整、真实的操作影响。
    property string text: ""
    property url iconUrl: "qrc:/LunkitUI/assets/icons/delete_title.svg"
    property string confirmText: qsTr("确认")
    property string cancelText: qsTr("取消")
    // 预览失败或业务暂不可操作时禁用确认，取消和关闭仍然可用。
    property bool confirmEnabled: true

    // 每次打开最多通知一次选择；确认通知在弹窗关闭及调用方清理之前发出。
    signal accepted()
    signal rejected()

    title: qsTr("提示")
    titleIconUrl: ""
    titleFontPixelSize: CustStyle.fontSizeMid
    bottomAreaPreferredHeight: 52
    closePolicy: Popup.CloseOnEscape
    width: Math.min(584, parent ? Math.max(0, parent.width - 32) : 584)
    // 底座标题栏为 50，两条分隔线为 2，正文上下边距共 48；长文仅滚动正文。
    height: Math.min(Math.max(200, 50 + 2 + bottomAreaPreferredHeight + 48
                             + Math.max(promptIcon.visible ? 22 : 0, messageText.implicitHeight)),
                     parent ? Math.max(0, parent.height - 32) : 200)

    QtObject {
        id: interaction
        property bool pending: false
    }

    // 先消费本轮确认，再调用业务，避免同步刷新选择或连续点击导致重复提交。
    function accept() {
        if (!visible || !interaction.pending || !confirmEnabled)
            return
        interaction.pending = false
        accepted()
        close()
    }

    function reject() {
        if (!interaction.pending)
            return
        interaction.pending = false
        rejected()
        close()
    }

    // 底座关闭按钮沿用 canceled；本组件对外统一发出 rejected。
    onCanceled: reject()
    onOpened: cancelButton.forceActiveFocus(Qt.PopupFocusReason)

    Connections {
        target: control
        function onAboutToShow() {
            interaction.pending = true
            messageFlickable.contentY = 0
        }
        function onAboutToHide() {
            // Esc 或调用方直接关闭也视为取消，确认后的关闭不再通知取消。
            if (interaction.pending) {
                interaction.pending = false
                control.rejected()
            }
        }
    }

    contentBar: Item {
        Image {
            id: promptIcon
            width: 22
            height: 22
            y: Math.max(0, Math.min(6, (parent.height - height) / 2))
            source: control.iconUrl
            visible: control.iconUrl.toString().length > 0
            fillMode: Image.PreserveAspectFit
        }

        Flickable {
            id: messageFlickable
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.left: promptIcon.visible ? promptIcon.right : parent.left
            anchors.leftMargin: promptIcon.visible ? 12 : 0
            anchors.right: parent.right
            contentWidth: width
            contentHeight: messageText.implicitHeight
            flickableDirection: Flickable.VerticalFlick
            boundsBehavior: Flickable.StopAtBounds
            clip: true

            Text {
                id: messageText
                // 始终留出滚动条位置，避免滚动条出现时宽度变化造成高度循环计算。
                width: Math.max(0, messageFlickable.width - 12)
                text: control.text
                textFormat: Text.PlainText
                wrapMode: Text.Wrap
                font.pixelSize: CustStyle.fontSizeMid
                color: CustStyle.textColorEmphasis
            }

            ScrollBar.vertical: ScrollBar {
                policy: ScrollBar.AsNeeded
            }
        }
    }

    bottomBar: Item {
        RowLayout {
            anchors.fill: parent
            anchors.rightMargin: 16
            spacing: 8

            Item { Layout.fillWidth: true }

            LkSecondBtn {
                id: cancelButton
                objectName: "LkConfirmPopup_cancelButton"
                text: control.cancelText
                Layout.preferredWidth: Math.max(60, implicitWidth)
                Layout.preferredHeight: 32
                radius: 4
                KeyNavigation.tab: confirmButton.enabled ? confirmButton : cancelButton
                KeyNavigation.backtab: confirmButton.enabled ? confirmButton : cancelButton
                onClicked: control.reject()
                Keys.onReturnPressed: control.reject()
                Keys.onEnterPressed: control.reject()
            }

            LkPrimaryBtn {
                id: confirmButton
                objectName: "LkConfirmPopup_confirmButton"
                text: control.confirmText
                enabled: control.confirmEnabled && interaction.pending
                Layout.preferredWidth: Math.max(60, implicitWidth)
                Layout.preferredHeight: 32
                radius: 4
                KeyNavigation.tab: cancelButton
                KeyNavigation.backtab: cancelButton
                onClicked: control.accept()
                Keys.onReturnPressed: control.accept()
                Keys.onEnterPressed: control.accept()
            }
        }
    }
}
