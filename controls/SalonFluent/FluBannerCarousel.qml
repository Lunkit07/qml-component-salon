import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import FluentUI

// ============================================================================
// FluBannerCarousel —— 基于 FluentUI FluCarousel 封装的纯 QML 渐变海报轮播组件（所属模块：SalonFluent）
// 其他项目用法：import SalonFluent（零外部图片依赖，纯 QML 渐变矢量渲染）
// ============================================================================
Rectangle {
    id: root
    implicitWidth: 380
    implicitHeight: 180
    radius: 10
    color: FluTheme.dark ? "#202023" : "#ffffff"
    border.color: FluTheme.dark ? "#38383d" : "#e2e8f0"
    clip: true

    // 海报数组：[{ title: "春季读书节", subtitle: "全场精选好书满100减40", color1: "#2563eb", color2: "#06b6d4" }]
    property var banners: []
    property bool autoPlay: true
    property int loopTime: 2800

    readonly property int bannerCount: _normalizedBanners.length

    signal bannerAdded(string title, string subtitle)
    signal bannerClicked(int index, string title)

    readonly property var _gradientPresets: [
        { c1: "#2563eb", c2: "#06b6d4" },
        { c1: "#7c3aed", c2: "#ec4899" },
        { c1: "#059669", c2: "#14b8a6" },
        { c1: "#ea580c", c2: "#f59e0b" },
        { c1: "#dc2626", c2: "#fb7185" }
    ]

    property var _normalizedBanners: []
    property bool _ready: false

    onBannersChanged: {
        if (_ready) {
            _syncBanners(banners)
        }
    }

    Component.onCompleted: {
        _ready = true
        _syncBanners(banners)
    }

    function _syncBanners(list) {
        const arr = []
        const src = list || []
        for (let i = 0; i < src.length; ++i) {
            const item = src[i] || {}
            const preset = _gradientPresets[i % _gradientPresets.length]
            // 确保每个对象拥有完全一致的字段，便于 FluCarousel 内部 ListModel.append 创建角色
            arr.push({
                title: String(item.title || "精彩活动海报"),
                subtitle: String(item.subtitle || "点击了解活动详情与专属福利"),
                color1: String(item.color1 || preset.c1),
                color2: String(item.color2 || preset.c2)
            })
        }
        _normalizedBanners = arr
    }

    function addBanner(title, subtitle) {
        const cleanTitle = String(title || "").trim() || "新上线主题活动"
        const cleanSub = String(subtitle || "").trim() || "刚刚现场新增的活动轮播海报，立即生效展示"
        const preset = _gradientPresets[_normalizedBanners.length % _gradientPresets.length]
        const next = _normalizedBanners.concat([{
            title: cleanTitle,
            subtitle: cleanSub,
            color1: preset.c1,
            color2: preset.c2
        }])
        _normalizedBanners = next
        // 跳转到新添加的海报页（FluCarousel 首尾各垫了 1 项，因此真实最后一项为 next.length）
        carousel.changedIndex(next.length)
        bannerAdded(cleanTitle, cleanSub)
    }

    FluCarousel {
        id: carousel
        anchors.fill: parent
        autoPlay: root.autoPlay
        loopTime: root.loopTime
        showIndicator: true
        indicatorMarginBottom: 12
        model: root._normalizedBanners

        delegate: Item {
            id: slideDelegate
            // FluCarousel 内部 FluLoader 注入了 model 与 displayIndex 属性
            readonly property string slideTitle: model && model.title ? model.title : ""
            readonly property string slideSubtitle: model && model.subtitle ? model.subtitle : ""
            readonly property color c1: model && model.color1 ? model.color1 : "#2563eb"
            readonly property color c2: model && model.color2 ? model.color2 : "#06b6d4"

            Rectangle {
                anchors.fill: parent
                radius: 10
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: slideDelegate.c1 }
                    GradientStop { position: 1.0; color: slideDelegate.c2 }
                }

                // 纯 QML 几何光晕装饰（不依赖任何外部图片）
                Rectangle {
                    width: 150; height: 150; radius: 75
                    x: parent.width - 95; y: -35
                    color: Qt.rgba(1, 1, 1, 0.14)
                }
                Rectangle {
                    width: 90; height: 90; radius: 45
                    x: parent.width - 140; y: parent.height - 55
                    color: Qt.rgba(1, 1, 1, 0.10)
                }

                ColumnLayout {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.leftMargin: 22
                    anchors.rightMargin: 22
                    spacing: 6

                    Rectangle {
                        width: badgeLbl.implicitWidth + 16
                        height: 22
                        radius: 11
                        color: Qt.rgba(1, 1, 1, 0.22)
                        Text {
                            id: badgeLbl
                            anchors.centerIn: parent
                            text: "精选推荐 · 0" + (displayIndex + 1) + " / 0" + Math.max(1, root.bannerCount)
                            font.pixelSize: 11
                            font.bold: true
                            color: "#ffffff"
                        }
                    }

                    Text {
                        Layout.fillWidth: true
                        text: slideDelegate.slideTitle
                        font.pixelSize: 19
                        font.bold: true
                        color: "#ffffff"
                        elide: Text.ElideRight
                    }

                    Text {
                        Layout.fillWidth: true
                        text: slideDelegate.slideSubtitle
                        font.pixelSize: 12
                        color: Qt.rgba(1, 1, 1, 0.90)
                        wrapMode: Text.Wrap
                        maximumLineCount: 2
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.bannerClicked(displayIndex, slideDelegate.slideTitle)
                }
            }
        }
    }
}
