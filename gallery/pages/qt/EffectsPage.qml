import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import SalonQt
import "../.."

// CsEffectCard & CsConfettiBox 视觉特效与礼花粒子交互演示与说明页
ControlShowcase {
    id: page
    controlName: "CsEffectCard / CsConfettiBox"
    moduleUri: "SalonQt"
    brief: "基于 MultiEffect 的悬浮阴影/毛玻璃/复古色调特效卡片 + 零图片依赖的纯 QML 缤纷庆祝礼花粒子盒"
    demoHeight: 500

    guidePoints: [
        "【旅行纪念明信片实时改字 + 特效滤镜】在左卡上方输入框直接修改明信片标题与祝福语；点击『立体悬浮阴影 / 毛玻璃隐私遮罩 / 暖阳复古滤镜』预设或拖动滑块，立刻观察 GPU MultiEffect 合成效果。",
        "【点哪里炸哪里的庆祝礼花 CsConfettiBox】在右卡黑色舞台的任意位置直接用鼠标左键点击（或连续点击『🎉 放礼花庆祝』按钮），即可在点击坐标炸开受重力抛物线下落的彩色旋转纸屑！",
        "【零外部图片 + 随时定格】CsConfettiBox 完全采用纯 QML ItemParticle 绘制彩色纸屑，不依赖任何 PNG 资源；关闭右上角『粒子运动』开关还能将漫天礼花一键定格在半空中。"
    ]

    codeExample: `import QtQuick
import QtQuick.Layouts
import SalonQt   // 若单文件复制 CsEffectCard.qml / CsConfettiBox.qml 到同目录，删掉本行即可

RowLayout {
    width: 720; height: 320
    spacing: 16

    // 1. 给任意子卡片施加 GPU 阴影、毛玻璃与色调滤镜
    CsEffectCard {
        Layout.fillWidth: true; Layout.fillHeight: true
        shadowAmount: 0.65
        blurAmount: 0.0      // 调至 0.5 即可变成毛玻璃隐私遮罩
        tintAmount: 0.25
        tintColor: "#f59e0b"

        Rectangle {
            anchors.fill: parent
            radius: 12; color: "#ffffff"
            Text { anchors.centerIn: parent; text: "大理洱海旅行纪念明信片"; font.pixelSize: 16 }
        }
    }

    // 2. 零图片依赖的礼花庆祝容器（支持 celebrate() 或点击任意处喷射）
    CsConfettiBox {
        id: confetti
        Layout.fillWidth: true; Layout.fillHeight: true
        Component.onCompleted: confetti.celebrate()
    }
}`

    apiList: [
        { name: "CsEffectCard.shadowAmount", kind: "属性 (real)", desc: "立体悬浮投影强度（0.0 ~ 1.0），自动联动扩散模糊与垂直偏移" },
        { name: "CsEffectCard.blurAmount", kind: "属性 (real)", desc: "高斯毛玻璃模糊程度（0.0 ~ 1.0），适合会员内容/隐私卡片遮罩" },
        { name: "CsEffectCard.tintAmount / tintColor", kind: "属性", desc: "色调着色滤镜浓度（0.0 ~ 1.0）与滤镜主题色（如暖阳金、清冷蓝）" },
        { name: "CsEffectCard.brightness / contrast", kind: "属性 (real)", desc: "卡片整体亮度偏移（-1.0 ~ 1.0）与对比度偏移（-1.0 ~ 1.0）" },
        { name: "CsConfettiBox.celebrate()", kind: "方法", desc: "自动在舞台左、中、右连续发射三波缤纷庆祝礼花雨" },
        { name: "CsConfettiBox.burstAt(x, y, count)", kind: "方法", desc: "在容器内指定 (x, y) 坐标立即喷射 count 枚彩色旋转纸屑" },
        { name: "CsConfettiBox.running", kind: "属性 (bool)", desc: "粒子物理引擎运行开关（设为 false 可将漫天纸屑瞬间定格在半空）" },
        { name: "CsConfettiBox.burstTriggered", kind: "信号", desc: "每次喷射礼花时触发，携带触发坐标 (x, y) 与粒子数量" }
    ]

    property string postcardTitle: "云南大理 · 苍山洱海慢时光"
    property string postcardWish: "愿你每天都有好心情，迎着微风去见想见的风景！"

    // 页面打开后自动放一轮欢迎礼花，视觉直观生动
    Timer {
        interval: 180
        running: true
        repeat: false
        onTriggered: confettiStage.celebrate()
    }

    RowLayout {
        anchors.fill: parent
        spacing: 14

        // ================ 左卡：CsEffectCard 旅行纪念明信片 ================
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 11
            radius: 12
            color: "#f8fafc"
            border.color: "#e2e8f0"

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 6

                // 明信片文字实时编辑栏
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6
                    Text { text: "明信片："; font.pixelSize: 12; font.bold: true; color: "#334155" }
                    TextField {
                        Layout.preferredWidth: 155
                        implicitHeight: 28
                        text: page.postcardTitle
                        placeholderText: "明信片标题"
                        selectByMouse: true
                        onTextEdited: {
                            page.postcardTitle = text
                            page.lastEvent = "已修改明信片标题为：\"" + text + "\""
                        }
                    }
                    TextField {
                        Layout.fillWidth: true
                        implicitHeight: 28
                        text: page.postcardWish
                        placeholderText: "输入祝福寄语..."
                        selectByMouse: true
                        onTextEdited: {
                            page.postcardWish = text
                            page.lastEvent = "已修改明信片寄语为：\"" + text + "\""
                        }
                    }
                }

                // MultiEffect 特效包裹的《旅行纪念明信片》
                CsEffectCard {
                    id: effectCard
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    shadowAmount: 0.55
                    blurAmount: 0.0
                    tintAmount: 0.0
                    tintColor: "#f59e0b"
                    brightness: 0.0
                    contrast: 0.0

                    Rectangle {
                        anchors.fill: parent
                        radius: 12
                        color: "#ffffff"
                        border.color: "#e2e8f0"
                        clip: true

                        ColumnLayout {
                            anchors.fill: parent
                            spacing: 0

                            // 上半幅：纯 QML 绘制的苍山洱海日落插画风景头图
                            Rectangle {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                clip: true
                                gradient: Gradient {
                                    GradientStop { position: 0.0; color: "#1d4ed8" }
                                    GradientStop { position: 0.55; color: "#38bdf8" }
                                    GradientStop { position: 1.0; color: "#fde68a" }
                                }

                                // 落日圆盘
                                Rectangle {
                                    width: 44; height: 44; radius: 22
                                    x: parent.width * 0.72
                                    y: parent.height * 0.20
                                    color: "#fef08a"
                                    opacity: 0.92
                                }

                                // 远山剪影 1
                                Rectangle {
                                    width: parent.width * 0.75
                                    height: parent.width * 0.75
                                    radius: 16
                                    rotation: 45
                                    x: -parent.width * 0.08
                                    y: parent.height * 0.45
                                    color: "#1e3a8a"
                                    opacity: 0.55
                                }

                                // 近山剪影 2
                                Rectangle {
                                    width: parent.width * 0.70
                                    height: parent.width * 0.70
                                    radius: 18
                                    rotation: 45
                                    x: parent.width * 0.35
                                    y: parent.height * 0.48
                                    color: "#0f172a"
                                    opacity: 0.65
                                }

                                // 右上角纪念邮票
                                Rectangle {
                                    anchors.top: parent.top
                                    anchors.right: parent.right
                                    anchors.margins: 10
                                    width: 56; height: 42
                                    radius: 4
                                    color: "#fffbeb"
                                    border.color: "#f59e0b"
                                    border.width: 1.5

                                    Column {
                                        anchors.centerIn: parent
                                        spacing: 1
                                        Text { anchors.horizontalCenter: parent.horizontalCenter; text: "✈ 80分"; font.pixelSize: 10; font.bold: true; color: "#b45309" }
                                        Text { anchors.horizontalCenter: parent.horizontalCenter; text: "旅行纪念"; font.pixelSize: 9; color: "#78350f" }
                                    }
                                }

                                Text {
                                    anchors.left: parent.left
                                    anchors.bottom: parent.bottom
                                    anchors.margins: 10
                                    text: "📍 POSTCARD · 2026"
                                    font.family: "Consolas"
                                    font.pixelSize: 11
                                    font.bold: true
                                    color: "#ffffff"
                                }
                            }

                            // 下半幅：明信片标题与手写祝福语
                            Rectangle {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 78
                                color: "#ffffff"

                                ColumnLayout {
                                    anchors.fill: parent
                                    anchors.leftMargin: 14
                                    anchors.rightMargin: 14
                                    anchors.topMargin: 8
                                    anchors.bottomMargin: 8
                                    spacing: 4

                                    Text {
                                        Layout.fillWidth: true
                                        text: page.postcardTitle
                                        font.pixelSize: 15
                                        font.bold: true
                                        color: "#0f172a"
                                        elide: Text.ElideRight
                                    }

                                    Text {
                                        Layout.fillWidth: true
                                        text: "“" + page.postcardWish + "”"
                                        font.pixelSize: 12
                                        color: "#475569"
                                        wrapMode: Text.Wrap
                                        maximumLineCount: 2
                                        elide: Text.ElideRight
                                    }
                                }
                            }
                        }
                    }
                }

                // 一键特效预设按钮栏
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    Button {
                        Layout.fillWidth: true
                        implicitHeight: 28
                        text: "✨ 立体悬浮阴影"
                        onClicked: {
                            effectCard.shadowAmount = 0.85
                            effectCard.blurAmount = 0.0
                            effectCard.tintAmount = 0.0
                            effectCard.brightness = 0.0
                            shadowSlider.value = 0.85
                            blurSlider.value = 0.0
                            tintSlider.value = 0.0
                            page.lastEvent = "已应用【立体悬浮阴影】预设：shadowAmount = 0.85"
                        }
                    }

                    Button {
                        Layout.fillWidth: true
                        implicitHeight: 28
                        text: "🌫 毛玻璃隐私遮罩"
                        onClicked: {
                            effectCard.shadowAmount = 0.35
                            effectCard.blurAmount = 0.62
                            effectCard.tintAmount = 0.08
                            effectCard.tintColor = "#38bdf8"
                            shadowSlider.value = 0.35
                            blurSlider.value = 0.62
                            tintSlider.value = 0.08
                            page.lastEvent = "已应用【毛玻璃隐私遮罩】预设：blurAmount = 0.62"
                        }
                    }

                    Button {
                        Layout.fillWidth: true
                        implicitHeight: 28
                        text: "🌅 暖阳复古滤镜"
                        onClicked: {
                            effectCard.shadowAmount = 0.45
                            effectCard.blurAmount = 0.0
                            effectCard.tintAmount = 0.42
                            effectCard.tintColor = "#d97706"
                            effectCard.contrast = 0.12
                            shadowSlider.value = 0.45
                            blurSlider.value = 0.0
                            tintSlider.value = 0.42
                            page.lastEvent = "已应用【暖阳复古滤镜】预设：tintAmount = 0.42, tintColor = #d97706"
                        }
                    }

                    Button {
                        implicitHeight: 28
                        text: "↺ 原图"
                        onClicked: {
                            effectCard.resetEffects()
                            shadowSlider.value = 0.45
                            blurSlider.value = 0.0
                            tintSlider.value = 0.0
                            page.lastEvent = "已恢复明信片默认清晰状态"
                        }
                    }
                }

                // 精细滑块调节栏
                GridLayout {
                    Layout.fillWidth: true
                    columns: 6
                    columnSpacing: 6
                    rowSpacing: 2

                    Text { text: "阴影"; font.pixelSize: 12; color: "#475569" }
                    Slider {
                        id: shadowSlider
                        Layout.fillWidth: true
                        from: 0.0; to: 1.0; value: 0.55
                        onMoved: {
                            effectCard.shadowAmount = value
                            page.lastEvent = "调整投影强度 shadowAmount = " + value.toFixed(2)
                        }
                    }

                    Text { text: "模糊"; font.pixelSize: 12; color: "#475569" }
                    Slider {
                        id: blurSlider
                        Layout.fillWidth: true
                        from: 0.0; to: 1.0; value: 0.0
                        onMoved: {
                            effectCard.blurAmount = value
                            page.lastEvent = "调整毛玻璃模糊度 blurAmount = " + value.toFixed(2)
                        }
                    }

                    Text { text: "滤镜"; font.pixelSize: 12; color: "#475569" }
                    Slider {
                        id: tintSlider
                        Layout.fillWidth: true
                        from: 0.0; to: 1.0; value: 0.0
                        onMoved: {
                            effectCard.tintAmount = value
                            page.lastEvent = "调整色调滤镜强度 tintAmount = " + value.toFixed(2)
                        }
                    }
                }
            }
        }

        // ================ 右卡：CsConfettiBox 礼花庆祝粒子盒 ================
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 9
            radius: 12
            color: "#f8fafc"
            border.color: "#e2e8f0"

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 8

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Text {
                        text: "🎊 完成任务 / 中奖礼花特效"
                        font.pixelSize: 14
                        font.bold: true
                        color: "#0f172a"
                    }

                    Item { Layout.fillWidth: true }

                    Switch {
                        text: "粒子运动"
                        checked: confettiStage.running
                        onToggled: {
                            confettiStage.running = checked
                            page.lastEvent = checked
                                             ? "恢复粒子物理运动 (running = true)"
                                             : "已将漫天礼花粒子定格在半空 (running = false)"
                        }
                    }
                }

                // 礼花互动舞台
                CsConfettiBox {
                    id: confettiStage
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    onBurstTriggered: (bx, by, cnt) => {
                        page.lastEvent = "信号 CsConfettiBox.burstTriggered -> 坐标 (" + Math.round(bx) + ", " + Math.round(by) + ") 喷射 " + cnt + " 枚彩色礼花！"
                    }

                    // 舞台中央庆祝徽章（不阻挡外层点击放礼花）
                    Column {
                        anchors.centerIn: parent
                        spacing: 8

                        Rectangle {
                            width: 66; height: 66; radius: 33
                            anchors.horizontalCenter: parent.horizontalCenter
                            color: "#1e293b"
                            border.color: "#fbbf24"
                            border.width: 2

                            Text {
                                anchors.centerIn: parent
                                text: "🏆"
                                font.pixelSize: 30
                            }
                        }

                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: "恭喜达成今日全部打卡目标！"
                            font.pixelSize: 15
                            font.bold: true
                            color: "#f8fafc"
                        }

                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: "👆 直接用鼠标点击黑色画面任意位置即可在该处炸开礼花"
                            font.pixelSize: 12
                            color: "#94a3b8"
                        }

                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: "累计已燃放礼花：" + confettiStage.totalBursts + " 次"
                            font.family: "Consolas"
                            font.pixelSize: 12
                            color: "#fbbf24"
                        }
                    }
                }

                // 底部燃放控制栏
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Button {
                        Layout.fillWidth: true
                        implicitHeight: 34
                        highlighted: true
                        text: "🎉 放礼花庆祝 (三连发)"
                        onClicked: {
                            if (!confettiStage.running)
                                confettiStage.running = true
                            confettiStage.celebrate()
                        }
                    }

                    Button {
                        implicitHeight: 34
                        text: "💥 中心大礼花 (90枚)"
                        onClicked: {
                            if (!confettiStage.running)
                                confettiStage.running = true
                            confettiStage.burstAt(confettiStage.width * 0.5, confettiStage.height * 0.48, 90)
                        }
                    }
                }
            }
        }
    }
}
