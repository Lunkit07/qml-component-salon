import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import FluentUI

// ============================================================================
// FluQrCard —— 基于 FluentUI FluQRCode 封装的二维码名片与链接卡片组件（所属模块：SalonFluent）
// 其他项目用法：import SalonFluent
// ============================================================================
Rectangle {
    id: root
    implicitWidth: 340
    implicitHeight: 165
    radius: 10
    color: FluTheme.dark ? "#202023" : "#ffffff"
    border.color: FluTheme.dark ? "#38383d" : "#e2e8f0"

    property string qrText: "https://www.qt.io"
    property int qrSize: 112
    property color qrColor: "#0f172a"
    property color qrBgColor: "#ffffff"
    property string cardTitle: "手机扫一扫识别内容"
    property string cardHint: "支持任意网址、Wi-Fi 信息或姓名电话名片"

    readonly property string _safeText: {
        const s = String(qrText || "").trim()
        if (s.length === 0) return " "
        return s.length > 900 ? s.substring(0, 900) : s
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 14

        // 白色静区二维码框（深色模式下也能保证手机摄像头高识别率）
        Rectangle {
            Layout.preferredWidth: root.qrSize + 16
            Layout.preferredHeight: root.qrSize + 16
            Layout.alignment: Qt.AlignVCenter
            radius: 8
            color: root.qrBgColor
            border.color: "#e2e8f0"

            FluQRCode {
                anchors.centerIn: parent
                size: root.qrSize
                text: root._safeText
                color: root.qrColor
                bgColor: root.qrBgColor
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            spacing: 6

            RowLayout {
                Layout.fillWidth: true
                spacing: 6
                FluIcon {
                    iconSource: FluentIcons.QRCode
                    iconSize: 16
                    iconColor: FluTheme.primaryColor
                }
                FluText {
                    Layout.fillWidth: true
                    text: root.cardTitle
                    font.pixelSize: 14
                    font.bold: true
                    elide: Text.ElideRight
                }
            }

            FluText {
                Layout.fillWidth: true
                text: root.cardHint
                font.pixelSize: 11
                color: FluTheme.dark ? "#a1a1aa" : "#64748b"
                wrapMode: Text.Wrap
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: previewText.implicitHeight + 12
                radius: 6
                color: FluTheme.dark ? "#2b2b30" : "#f1f5f9"

                Text {
                    id: previewText
                    anchors.fill: parent
                    anchors.margins: 6
                    text: (root.qrText && root.qrText.trim().length > 0) ? root.qrText : "（请输入要生成二维码的文字）"
                    font.family: "Consolas"
                    font.pixelSize: 11
                    color: FluTheme.dark ? "#e4e4e7" : "#334155"
                    elide: Text.ElideMiddle
                    maximumLineCount: 2
                    wrapMode: Text.WrapAnywhere
                }
            }

            FluText {
                text: "当前编码长度：" + String(root.qrText || "").length + " 字符 · 尺寸 " + root.qrSize + "px"
                font.pixelSize: 11
                color: FluTheme.primaryColor
            }
        }
    }
}
