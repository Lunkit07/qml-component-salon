import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import FluentUI
import SalonFluent
import "../.."

// FluQrCard / FluVerifyCaptcha / FluWatermarkBox / FluBannerCarousel 2×2 交互演示与说明页
ControlShowcase {
    id: page
    controlName: "FluQrCard / FluVerifyCaptcha / FluWatermarkBox / FluBannerCarousel"
    moduleUri: "SalonFluent"
    brief: "四大高频实用媒体组件合集：网址/名片二维码生成、登录图形验证码、防截图公文斜向水印、渐变活动轮播海报"
    demoHeight: 520
    darkMode: FluTheme.dark

    guidePoints: [
        "【左上：二维码电子名片 FluQrCard】在输入框键入任意网址、手机号或姓名名片，二维码图案每个字符都实时重新生成，还可一键切换二维码前景色。",
        "【右上：图形登录验证码 FluVerifyCaptcha】看图输入 4 位随机数字/字母点『立即校验』（或直接回车）即可看到绿色通过或红色错误提示，点击验证码图片可随时换一张。",
        "【左下：防截图文档水印容器 FluWatermarkBox】输入自己的姓名或部门（如『内部资料 · 张三』），下方公司放假通知卡片上的斜向平铺水印实时同步变化，清空文字也不会报错。",
        "【右下：纯 QML 活动海报轮播 FluBannerCarousel】无需外部图片资源，输入新活动标题点『+ 添加轮播海报』立即生成渐变海报加入轮播并自动跳转展示！"
    ]

    codeExample: `import QtQuick
import QtQuick.Layouts
import SalonFluent   // 前置条件：CMake 链接 SalonFluentplugin，main.cpp 使用 QApplication + Basic 风格

GridLayout {
    width: 820; height: 420   // 若作为子组件铺满父容器，可改为 anchors.fill: parent
    columns: 2

    // 1. 实时二维码名片
    FluQrCard {
        qrText: "https://www.qt.io"
        qrSize: 110
        qrColor: "#0f172a"
    }

    // 2. 登录图形验证码（带输入框与结果提示）
    FluVerifyCaptcha {
        ignoreCase: true
        onVerifyResult: (ok) => console.log("验证码校验结果:", ok)
    }

    // 3. 防截图斜向平铺水印容器（包裹任意子控件）
    FluWatermarkBox {
        watermarkText: "内部资料 · 张三"
        Text { text: "需要保护的内部文档或报表内容" }
    }

    // 4. 纯 QML 渐变海报轮播
    FluBannerCarousel {
        autoPlay: true
        banners: [
            { title: "春季读书节", subtitle: "精选图书满 100 减 40", color1: "#2563eb", color2: "#06b6d4" },
            { title: "周末数码特惠", subtitle: "耳机键盘限时秒杀", color1: "#7c3aed", color2: "#ec4899" }
        ]
    }
}`

    apiList: [
        { name: "FluQrCard.qrText / qrSize / qrColor", kind: "属性", desc: "二维码编码字符串、二维码像素尺寸与前景色" },
        { name: "FluVerifyCaptcha.ignoreCase / verified", kind: "属性 (bool)", desc: "是否忽略字母大小写 / 当前是否已通过校验" },
        { name: "FluVerifyCaptcha.refresh() / verifyResult", kind: "方法 / 信号", desc: "重新生成 4 位随机验证码 / 点击校验后发出 verifyResult(bool ok) 信号" },
        { name: "FluWatermarkBox.watermarkText / rotateAngle", kind: "属性", desc: "斜向平铺水印文字（内置空字符串保护）与旋转角度" },
        { name: "FluWatermarkBox.watermarkEnabled / content", kind: "属性", desc: "水印开关与默认子控件容器属性，可直接包裹任意业务界面" },
        { name: "FluBannerCarousel.banners / autoPlay", kind: "属性", desc: "海报数组 [{ title, subtitle, color1, color2 }] 与自动轮播开关" },
        { name: "FluBannerCarousel.addBanner(title, subtitle)", kind: "方法", desc: "现场追加一张新渐变活动海报并立即跳转到该页" }
    ]

    readonly property var defaultBanners: [
        { title: "📚 春季全民阅读读书节", subtitle: "精选社科文学与技术好书满 100 减 40，会员再享包邮", color1: "#2563eb", color2: "#06b6d4" },
        { title: "🎧 周末数码好物焕新季", subtitle: "降噪耳机、机械键盘与护眼台灯限时直降，享 12 期免息", color1: "#7c3aed", color2: "#ec4899" },
        { title: "🏕️ 城市郊野露营生活周", subtitle: "报名周末草坪音乐会与手冲咖啡沙龙，领取限定周边礼袋", color1: "#059669", color2: "#14b8a6" }
    ]

    GridLayout {
        anchors.fill: parent
        columns: 2
        rowSpacing: 12
        columnSpacing: 12

        // ====================== ① 左上：FluQrCard 实时二维码名片 ======================
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 1
            Layout.preferredHeight: 1
            spacing: 6

            RowLayout {
                Layout.fillWidth: true
                spacing: 6
                FluText { text: "① 实时二维码生成"; font.bold: true; font.pixelSize: 13 }
                FluTextBox {
                    id: qrInput
                    Layout.fillWidth: true
                    placeholderText: "输入任意网址或姓名电话…"
                    text: "https://www.qt.io  |  李明 138-0013-8000"
                    cleanEnabled: true
                    onTextChanged: page.lastEvent = "二维码内容已实时更新为：\"" + text + "\""
                }
                FluButton {
                    text: "商务蓝"
                    implicitHeight: 28
                    onClicked: {
                        qrCard.qrColor = "#1d4ed8"
                        page.lastEvent = "二维码前景色已切换为：商务蓝 (#1d4ed8)"
                    }
                }
                FluButton {
                    text: "经典黑"
                    implicitHeight: 28
                    onClicked: {
                        qrCard.qrColor = "#0f172a"
                        page.lastEvent = "二维码前景色已切换为：经典深黑 (#0f172a)"
                    }
                }
            }

            FluQrCard {
                id: qrCard
                Layout.fillWidth: true
                Layout.fillHeight: true
                qrText: qrInput.text
                qrSize: 108
            }
        }

        // ====================== ② 右上：FluVerifyCaptcha 登录验证码 ======================
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 1
            Layout.preferredHeight: 1
            spacing: 6

            RowLayout {
                Layout.fillWidth: true
                spacing: 8
                FluText { text: "② 图形登录验证码校验"; font.bold: true; font.pixelSize: 13 }
                Item { Layout.fillWidth: true }
                FluToggleSwitch {
                    text: "忽略大小写"
                    checked: captchaBox.ignoreCase
                    clickListener: function () {
                        captchaBox.ignoreCase = !captchaBox.ignoreCase
                        page.lastEvent = "验证码大小写模式：" + (captchaBox.ignoreCase ? "忽略大小写" : "严格区分大小写")
                    }
                }
            }

            FluVerifyCaptcha {
                id: captchaBox
                Layout.fillWidth: true
                Layout.fillHeight: true
                onVerifyResult: (ok) => {
                    page.lastEvent = ok
                        ? "信号 verifyResult(true) -> 恭喜，4 位图形验证码校验通过！"
                        : "信号 verifyResult(false) -> 验证码不匹配，已自动刷新下一张验证码"
                }
            }
        }

        // ====================== ③ 左下：FluWatermarkBox 防截图公文水印 ======================
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 1
            Layout.preferredHeight: 1
            spacing: 6

            RowLayout {
                Layout.fillWidth: true
                spacing: 6
                FluText { text: "③ 防截图文档水印"; font.bold: true; font.pixelSize: 13 }
                FluTextBox {
                    id: wmInput
                    Layout.fillWidth: true
                    placeholderText: "输入水印姓名（如：内部资料 · 张三）"
                    text: "内部资料 · 张三"
                    cleanEnabled: true
                    onTextChanged: page.lastEvent = "文档平铺水印已更新为：\"" + text + "\""
                }
                FluToggleSwitch {
                    text: "开启"
                    checked: wmBox.watermarkEnabled
                    clickListener: function () {
                        wmBox.watermarkEnabled = !wmBox.watermarkEnabled
                        page.lastEvent = "文档防截图水印已" + (wmBox.watermarkEnabled ? "开启" : "关闭")
                    }
                }
            }

            FluWatermarkBox {
                id: wmBox
                Layout.fillWidth: true
                Layout.fillHeight: true
                watermarkText: wmInput.text

                ColumnLayout {
                    anchors.fill: parent
                    spacing: 6

                    RowLayout {
                        Layout.fillWidth: true
                        Rectangle {
                            height: 20; width: docBadge.implicitWidth + 12; radius: 4
                            color: Qt.rgba(0.15, 0.39, 0.92, 0.14)
                            Text {
                                id: docBadge
                                anchors.centerIn: parent
                                text: "行政办公通知"
                                font.pixelSize: 11
                                font.bold: true
                                color: "#2563eb"
                            }
                        }
                        FluText {
                            text: "《2026 年端午节放假与值班安排通知》"
                            font.pixelSize: 13
                            font.bold: true
                        }
                    }

                    FluText {
                        Layout.fillWidth: true
                        text: "各位同事：端午节假期为 6 月 19 日至 6 月 21 日共 3 天。请各部门下班前关闭办公区电源门窗，客服与技术支持值班表已同步至内部通讯录。"
                        font.pixelSize: 12
                        color: FluTheme.dark ? "#d4d4d8" : "#475569"
                        wrapMode: Text.Wrap
                    }

                    Item { Layout.fillHeight: true }

                    FluText {
                        text: "签发部门：综合行政部  ·  当前查阅人水印实时叠加保护中"
                        font.pixelSize: 11
                        color: FluTheme.dark ? "#a1a1aa" : "#64748b"
                    }
                }
            }
        }

        // ====================== ④ 右下：FluBannerCarousel 活动海报轮播 ======================
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 1
            Layout.preferredHeight: 1
            spacing: 6

            RowLayout {
                Layout.fillWidth: true
                spacing: 6
                FluText { text: "④ 活动海报轮播"; font.bold: true; font.pixelSize: 13 }
                FluTextBox {
                    id: bannerTitleInput
                    Layout.fillWidth: true
                    placeholderText: "输入新活动海报标题…"
                    text: "🎉 周年庆全场五折限时狂欢"
                    cleanEnabled: true
                }
                FluFilledButton {
                    text: "+ 添加轮播海报"
                    onClicked: {
                        bannerCarousel.addBanner(
                            bannerTitleInput.text,
                            "现场动态添加的新活动海报（当前共 " + (bannerCarousel.bannerCount + 1) + " 张轮播页）"
                        )
                    }
                }
                FluToggleSwitch {
                    text: "自动"
                    checked: bannerCarousel.autoPlay
                    clickListener: function () {
                        bannerCarousel.autoPlay = !bannerCarousel.autoPlay
                        page.lastEvent = "海报自动轮播已" + (bannerCarousel.autoPlay ? "开启" : "暂停")
                    }
                }
            }

            FluBannerCarousel {
                id: bannerCarousel
                Layout.fillWidth: true
                Layout.fillHeight: true
                banners: page.defaultBanners

                onBannerAdded: (title, sub) => {
                    page.lastEvent = "信号 bannerAdded -> 已新增轮播海报《" + title + "》（共 " + bannerCarousel.bannerCount + " 张）"
                }
                onBannerClicked: (idx, title) => {
                    page.lastEvent = "信号 bannerClicked -> 点击了第 " + (idx + 1) + " 张活动海报《" + title + "》"
                }
            }
        }
    }
}
