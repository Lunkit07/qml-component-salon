import QtQuick
import QtQuick.Effects

// ============================================================================
// CsEffectCard —— GPU 多重视觉特效包裹容器（所属模块：SalonQt）
// 基于 QtQuick.Effects (MultiEffect) 对任意子卡片施加悬浮阴影、毛玻璃模糊、色调滤镜与亮对比度
// ============================================================================
Item {
    id: root

    property real shadowAmount: 0.45        // 0.0 ~ 1.0 立体投影强度
    property real blurAmount: 0.0           // 0.0 ~ 1.0 毛玻璃高斯模糊强度
    property real tintAmount: 0.0           // 0.0 ~ 1.0 色调着色强度
    property color tintColor: "#f59e0b"     // 色调滤镜颜色
    property real brightness: 0.0           // -1.0 ~ 1.0 亮度偏移
    property real contrast: 0.0             // -1.0 ~ 1.0 对比度偏移
    property real effectPadding: 16         // 四周留给阴影扩散的内边距

    default property alias cardContent: sourceContainer.data

    implicitWidth: 320
    implicitHeight: 220

    function resetEffects() {
        shadowAmount = 0.45
        blurAmount = 0.0
        tintAmount = 0.0
        brightness = 0.0
        contrast = 0.0
    }

    Item {
        id: sourceContainer
        anchors.fill: parent
        anchors.margins: root.effectPadding
        layer.enabled: true
        layer.smooth: true
        visible: false
    }

    MultiEffect {
        anchors.fill: sourceContainer
        source: sourceContainer
        autoPaddingEnabled: true

        // 1. 立体悬浮投影
        shadowEnabled: root.shadowAmount > 0.005
        shadowBlur: Math.max(0.05, Math.min(1.0, root.shadowAmount))
        shadowOpacity: Math.max(0.0, Math.min(0.85, root.shadowAmount * 0.68))
        shadowColor: "#0f172a"
        shadowVerticalOffset: 3 + root.shadowAmount * 11
        shadowHorizontalOffset: 0

        // 2. 毛玻璃模糊
        blurEnabled: root.blurAmount > 0.005
        blurMax: 48
        blur: Math.max(0.0, Math.min(1.0, root.blurAmount))

        // 3. 色调滤镜
        colorization: Math.max(0.0, Math.min(1.0, root.tintAmount))
        colorizationColor: root.tintColor

        // 4. 亮度与对比度
        brightness: Math.max(-1.0, Math.min(1.0, root.brightness))
        contrast: Math.max(-1.0, Math.min(1.0, root.contrast))
    }
}
