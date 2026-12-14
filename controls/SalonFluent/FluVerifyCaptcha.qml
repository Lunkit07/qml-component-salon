import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import FluentUI

// ============================================================================
// FluVerifyCaptcha —— 基于 FluentUI FluCaptcha 封装的图形验证码输入校验组件（所属模块：SalonFluent）
// 其他项目用法：import SalonFluent
// ============================================================================
Rectangle {
    id: root
    implicitWidth: 360
    implicitHeight: 165
    radius: 10
    color: FluTheme.dark ? "#202023" : "#ffffff"
    border.color: FluTheme.dark ? "#38383d" : "#e2e8f0"

    property bool ignoreCase: true
    property bool verified: false
    // 0: 待输入, 1: 验证通过, -1: 验证失败
    property int _statusState: 0

    signal verifyResult(bool ok)

    function refresh() {
        captchaItem.refresh()
        codeInput.text = ""
        verified = false
        _statusState = 0
    }

    function submitVerify() {
        const input = String(codeInput.text || "").trim()
        if (input.length === 0) {
            verified = false
            _statusState = -1
            verifyResult(false)
            return false
        }
        const ok = captchaItem.verify(input)
        verified = ok
        _statusState = ok ? 1 : -1
        verifyResult(ok)
        if (!ok) {
            captchaItem.refresh()
        }
        return ok
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 10

        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            // 固定正宽高容器，避免 FluCaptcha 在 0x0 尺寸下调用 randInt(0)
            Rectangle {
                Layout.preferredWidth: 144
                Layout.preferredHeight: 54
                radius: 6
                color: "#ffffff"
                border.color: "#cbd5e1"
                clip: true

                FluCaptcha {
                    id: captchaItem
                    anchors.centerIn: parent
                    width: 140
                    height: 50
                    ignoreCase: root.ignoreCase
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.refresh()
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 4
                FluText {
                    text: "点击左侧图片可刷新验证码"
                    font.pixelSize: 12
                    font.bold: true
                }
                FluText {
                    text: root.ignoreCase ? "当前模式：不区分大小写（输入更轻松）" : "当前模式：严格区分大小写字母"
                    font.pixelSize: 11
                    color: FluTheme.dark ? "#a1a1aa" : "#64748b"
                }
                FluButton {
                    text: "↻ 换一张验证码"
                    implicitHeight: 26
                    onClicked: root.refresh()
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            FluTextBox {
                id: codeInput
                Layout.fillWidth: true
                placeholderText: "请输入图中 4 位字符…"
                cleanEnabled: true
                onCommit: root.submitVerify()
            }

            FluFilledButton {
                text: "立即校验"
                onClicked: root.submitVerify()
            }
        }

        // 校验状态提示条
        Rectangle {
            Layout.fillWidth: true
            height: 28
            radius: 6
            color: {
                if (root._statusState === 1) return Qt.rgba(0.09, 0.64, 0.29, 0.16)
                if (root._statusState === -1) return Qt.rgba(0.94, 0.27, 0.27, 0.16)
                return FluTheme.dark ? "#2b2b30" : "#f1f5f9"
            }
            border.color: {
                if (root._statusState === 1) return "#16a34a"
                if (root._statusState === -1) return "#ef4444"
                return "transparent"
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: parent.left
                anchors.leftMargin: 10
                text: {
                    if (root._statusState === 1) return "✓ 验证通过！人机校验成功"
                    if (root._statusState === -1) return "✗ 验证码输入有误，已自动刷新图片请重试"
                    return "• 请输入上方 4 位数字或字母后点击『立即校验』"
                }
                font.pixelSize: 12
                font.bold: root._statusState !== 0
                color: {
                    if (root._statusState === 1) return "#16a34a"
                    if (root._statusState === -1) return "#ef4444"
                    return FluTheme.dark ? "#a1a1aa" : "#64748b"
                }
            }
        }
    }
}
