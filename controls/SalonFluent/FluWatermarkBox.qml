import QtQuick
import QtQuick.Controls.Basic
import FluentUI

// ============================================================================
// FluWatermarkBox —— 基于 FluentUI FluWatermark 封装的防截图斜向平铺水印容器（所属模块：SalonFluent）
// 其他项目用法：import SalonFluent
// ============================================================================
Rectangle {
    id: root
    implicitWidth: 360
    implicitHeight: 180
    radius: 10
    color: FluTheme.dark ? "#202023" : "#ffffff"
    border.color: FluTheme.dark ? "#38383d" : "#e2e8f0"
    clip: true

    property string watermarkText: "内部资料 · 请勿外传"
    property color watermarkColor: FluTheme.dark ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(15 / 255, 23 / 255, 42 / 255, 0.13)
    property int rotateAngle: -20
    property bool watermarkEnabled: true
    property int watermarkFontSize: 14

    default property alias content: contentContainer.data

    // 空字符串安全保护，避免 FluWatermark 绘制空文本或零步长异常
    readonly property string _safeWatermarkText: {
        const t = String(watermarkText || "").trim()
        return t.length > 0 ? t : ""
    }

    Item {
        id: contentContainer
        anchors.fill: parent
        anchors.margins: 12
        z: 1
    }

    FluWatermark {
        id: watermarkLayer
        anchors.fill: parent
        z: 9999
        visible: root.watermarkEnabled && root._safeWatermarkText.length > 0
        text: root._safeWatermarkText.length > 0 ? root._safeWatermarkText : " "
        textColor: root.watermarkColor
        rotate: root.rotateAngle
        textSize: root.watermarkFontSize
        gap: Qt.point(64, 52)
        offset: Qt.point(24, 22)
    }
}
