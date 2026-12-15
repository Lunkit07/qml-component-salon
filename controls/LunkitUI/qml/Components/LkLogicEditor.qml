import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts
import LunkitUI.Popup
import LunkitUI.Controls
import LunkitUI.Components
import LunkitUI

LkTextEdit{
    id:_textEdit
    width: 200
    height: 32
    implicitWidth: 200
    implicitHeight: 32
    padding: 0
    placeholderText:""
    // readOnly: true
    rightPadding: 1+_Btn.width+8
    property bool showErrorBorder: false
    property alias logicEditPopup: logicEditPopup
    property alias descriptionTextItem: descriptionText
    property alias textAreaItem: textArea

    Rectangle{
        width: 1
        height: parent.height - 2
        anchors.verticalCenter: parent.verticalCenter
        border.color: !enabled ? CustStyle.borderColorDisable : isFailText ? CustStyle.colorWarn : _textEdit.activeFocus ? CustStyle.colorPrimary : _textEdit.hovered ? CustStyle.borderColorHovered : CustStyle.borderColorDisable
        anchors.right: _Btn.left
        z:parent.z-1
    }

    LkToolBtn{
        id:_Btn
        objectName: "LkLogicEditor_OpenBtn"
        width: 32
        height: 32
        icon.width: 16
        icon.height: 16
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        iconUrl:"qrc:/LunkitUI/assets/icons/logicEditorIcon.svg"
        bgColorHovered:"transparent"
        bgColorPress:"transparent"
        iconColorPress:"#0176F6"
        iconColorHovered: "#67ADFA"
        onClicked: {
            textArea.text = _textEdit.text
            logicEditPopup.open()
        }
        z:parent.z+1
    }
    Rectangle{
        anchors.fill: parent
        color: "transparent"
        border.color: "#EB5E12"
        radius: 4
        visible:showErrorBorder
    }

    LkPopup {
        id: logicEditPopup
        title: ""
        width: 721
        height: 488
        titleFontPixelSize: CustStyle.fontSizeBig
        titleTextColor: "#D9000000"
        titleFontWeight: 500
        titleIconUrl: ""
        contentBar: Rectangle {
            ColumnLayout {
                anchors.fill: parent
                Text {
                    id: descriptionText
                    Layout.preferredWidth: 673
                    Layout.preferredHeight: 108
                    text: ""
                    wrapMode: Text.WordWrap
                    font.weight: 400
                    font.pixelSize: CustStyle.fontSizeMid
                    color: CustStyle.textColorEmphasis
                }
                LkTextArea {
                    id: textArea
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    // 设置焦点,避免弹窗显示后,然后文本框内容为空时点击文本框,输入光标不显示
                    focus: true
                    placeholderText: qsTranslate("QObject", "请输入")
                }
            }
        }
        bottomBar: Rectangle {
            id: bottomContent
            RowLayout {
                anchors.fill: parent
                anchors.rightMargin: 24
                spacing: 10
                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                }

                LkSecondBtn {
                    objectName: "LkLogicEditor_CanceledBtn"
                    text: qsTranslate("QObject", "取消")
                    width: 61
                    height: 32
                    radius: 4
                    onClicked: {
                        logicEditPopup.canceled()
                    }
                }

                LkPrimaryBtn {
                    objectName: "LkLogicEditor_AppliedBtn"
                    text: qsTranslate("QObject", "确定")
                    width: 61
                    height: 32
                    radius: 4
                    onClicked: {
                        logicEditPopup.applied()
                    }
                }
            }

        }
        // 点击取消按钮或关闭按钮会触发; 1、关闭弹窗; 2、恢复原文
        onCanceled: {
            logicEditPopup.close()
            textArea.text = _textEdit.text
        }
        // 点击确定按钮会触发; 1、关闭弹窗;  2、更新文本并触发完成编辑信号
        onApplied: {
            logicEditPopup.close()
            _textEdit.text = textArea.text
            _textEdit.editingFinished()
            void (function(lkLogParts) {
                if (typeof AppLog !== "undefined" && AppLog) {
                    AppLog.log(AppLog.DebugLevel,
                               lkLogParts.map(String).join(" "),
                               "操作", "Both", "系统与工程",
                               (typeof AppLog.currentOperatorName === "function" ? AppLog.currentOperatorName() : "未登录"));
                }
            })(["editingFinished!!"])
        }
    }

    LkToolTip{
        visible: _textEdit.hovered && _textEdit.enabled && _textEdit.text !== ""
        text: _textEdit.text
    }
}

