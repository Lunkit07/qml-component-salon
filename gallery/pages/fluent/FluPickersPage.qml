import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import FluentUI
import SalonFluent
import "../.."

// FluDateTimeColorCard 交互演示与说明页（通过 import SalonFluent 引入控件）
ControlShowcase {
    id: page
    controlName: "FluDateTimeColorCard"
    moduleUri: "SalonFluent"
    brief: "基于 FluentUI 封装的日期/时间与主题取色卡片：支持月历弹窗、三列日期滚轮、12/24h 时间滚轮与自由调色盘"
    demoHeight: 470
    darkMode: FluTheme.dark

    guidePoints: [
        "【双模式选日期】既可点击带日历图标的 FluCalendarPicker 在月历网格中点选日期，也可点击旁边三栏式 FluDatePicker 用滚轮滑动选择年/月/日。",
        "【12 / 24 小时制滚轮选时间】点击时间选择器弹出时/分滚轮，拨动右上角开关可随时切换『24 小时制』与『12 小时制（上午/下午）』，自动推算会议结束时间。",
        "【自由调色盘与实时邀请函】点击左下角方形色块弹出 FluColorPicker HSV 光谱调色盘（也可点 6 个预设圆点），右侧《会议邀请函预览卡》渐变配色实时联动刷新。"
    ]

    codeExample: `import QtQuick
import SalonFluent   // 前置条件：CMake 链接 SalonFluentplugin，main.cpp 使用 QApplication + Basic 风格

FluDateTimeColorCard {
    id: meetingPicker
    width: 480
    height: 400
    meetingTitle: "周五下午茶暨产品分享会"
    themeColor: "#0078d4"
    use24Hour: true

    onScheduleUpdated: (dateTxt, timeTxt) => {
        console.log("预约时间变更：", dateTxt, timeTxt)
    }
    onColorPicked: (col) => {
        console.log("新主题色：", col)
    }
}`

    apiList: [
        { name: "selectedDateText", kind: "只读属性 (string)", desc: "格式化后的当前所选日期字符串，如 '2026-05-22（周五）'" },
        { name: "selectedTimeText", kind: "只读属性 (string)", desc: "根据开始时间与时长自动计算的起止时段，自动适配 12h / 24h 格式" },
        { name: "themeColor", kind: "属性 (color)", desc: "当前选中的主题颜色，绑定 FluColorPicker.current 与预设色卡" },
        { name: "meetingTitle / meetingRoom", kind: "属性 (string)", desc: "会议标题文案与预约会议室名称" },
        { name: "use24Hour / durationMinutes", kind: "属性 (bool/int)", desc: "是否使用 24 小时制显示 / 会议持续分钟数（默认 90 分钟）" },
        { name: "setDate(date) / setThemeColor(col)", kind: "方法", desc: "通过代码设置当前预约日期或切换邀请函主题色" },
        { name: "scheduleUpdated(dateTxt, timeTxt)", kind: "信号", desc: "日期、开始时间、时长或小时制变更时自动发出" },
        { name: "colorPicked(chosenColor)", kind: "信号", desc: "通过调色盘确定新颜色或点击快捷预设色块时发出" }
    ]

    RowLayout {
        anchors.fill: parent
        spacing: 14

        // ---------------- 1. 左侧：真正通过 import SalonFluent 引入的 FluDateTimeColorCard ----------------
        FluDateTimeColorCard {
            id: pickerCard
            Layout.fillWidth: true
            Layout.fillHeight: true

            onScheduleUpdated: (dateTxt, timeTxt) => {
                page.lastEvent = "信号 scheduleUpdated -> 日期：" + dateTxt + " | 时段：" + timeTxt + " | 地点：" + meetingRoom
            }
            onColorPicked: (col) => {
                page.lastEvent = "信号 colorPicked -> 邀请函主题色已更新为 " + String(col).toUpperCase()
            }
            onTitleEdited: (newTitle) => {
                page.lastEvent = "信号 titleEdited -> 会议主题更新为《" + newTitle + "》"
            }
        }

        // ---------------- 2. 右侧：实时渲染的带主题色渐变《会议邀请函预览卡》 ----------------
        Rectangle {
            Layout.preferredWidth: 350
            Layout.maximumWidth: 370
            Layout.fillHeight: true
            radius: 12
            color: FluTheme.dark ? "#202024" : "#ffffff"
            border.width: 1
            border.color: Qt.rgba(pickerCard.themeColor.r, pickerCard.themeColor.g, pickerCard.themeColor.b, 0.45)
            clip: true

            ColumnLayout {
                anchors.fill: parent
                spacing: 0

                // 邀请函顶部动态主题色渐变横幅
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 148
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0.0; color: pickerCard.themeColor }
                        GradientStop { position: 1.0; color: Qt.darker(pickerCard.themeColor, 1.35) }
                    }

                    // 装饰半透明几何圆环
                    Rectangle {
                        width: 120; height: 120; radius: 60
                        x: parent.width - 75; y: -35
                        color: Qt.rgba(1, 1, 1, 0.12)
                    }
                    Rectangle {
                        width: 70; height: 70; radius: 35
                        x: parent.width - 115; y: 85
                        color: Qt.rgba(1, 1, 1, 0.09)
                    }

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 18
                        spacing: 6

                        Rectangle {
                            Layout.preferredWidth: badgeLbl.implicitWidth + 16
                            Layout.preferredHeight: 22
                            radius: 11
                            color: Qt.rgba(1, 1, 1, 0.22)
                            Text {
                                id: badgeLbl
                                anchors.centerIn: parent
                                text: "✨ MEETING INVITATION · 诚挚邀请"
                                font.pixelSize: 11
                                font.bold: true
                                color: "#ffffff"
                            }
                        }

                        Item { Layout.fillHeight: true }

                        Text {
                            Layout.fillWidth: true
                            text: pickerCard.meetingTitle || "（未命名会议）"
                            font.pixelSize: 19
                            font.bold: true
                            color: "#ffffff"
                            wrapMode: Text.Wrap
                            maximumLineCount: 2
                            elide: Text.ElideRight
                        }

                        Text {
                            text: "主题配色：" + String(pickerCard.themeColor).toUpperCase()
                            font.family: "Consolas"
                            font.pixelSize: 11
                            color: Qt.rgba(1, 1, 1, 0.85)
                        }
                    }
                }

                // 邀请函详情列表区
                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.margins: 16
                    spacing: 12

                    // 日期行
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10
                        Rectangle {
                            width: 34; height: 34; radius: 8
                            color: Qt.rgba(pickerCard.themeColor.r, pickerCard.themeColor.g, pickerCard.themeColor.b, 0.14)
                            FluIcon {
                                anchors.centerIn: parent
                                iconSource: FluentIcons.Calendar
                                iconSize: 16
                                iconColor: pickerCard.themeColor
                            }
                        }
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2
                            FluText { text: "会议日期"; font.pixelSize: 11; color: FluTheme.dark ? "#a1a1aa" : "#64748b" }
                            FluText { text: pickerCard.selectedDateText; font.bold: true; font.pixelSize: 14 }
                        }
                    }

                    // 时间行
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10
                        Rectangle {
                            width: 34; height: 34; radius: 8
                            color: Qt.rgba(pickerCard.themeColor.r, pickerCard.themeColor.g, pickerCard.themeColor.b, 0.14)
                            Text {
                                anchors.centerIn: parent
                                text: "🕒"
                                font.pixelSize: 15
                            }
                        }
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2
                            FluText {
                                text: "起止时间（共 " + pickerCard.durationMinutes + " 分钟）"
                                font.pixelSize: 11
                                color: FluTheme.dark ? "#a1a1aa" : "#64748b"
                            }
                            FluText { text: pickerCard.selectedTimeText; font.bold: true; font.pixelSize: 14 }
                        }
                    }

                    // 地点行
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10
                        Rectangle {
                            width: 34; height: 34; radius: 8
                            color: Qt.rgba(pickerCard.themeColor.r, pickerCard.themeColor.g, pickerCard.themeColor.b, 0.14)
                            Text {
                                anchors.centerIn: parent
                                text: "📍"
                                font.pixelSize: 15
                            }
                        }
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2
                            FluText { text: "会议室地点"; font.pixelSize: 11; color: FluTheme.dark ? "#a1a1aa" : "#64748b" }
                            FluText {
                                Layout.fillWidth: true
                                text: pickerCard.meetingRoom
                                font.bold: true
                                font.pixelSize: 14
                                elide: Text.ElideRight
                            }
                        }
                    }

                    Item { Layout.fillHeight: true }

                    // 邀请函底部动态主题色按钮
                    FluFilledButton {
                        Layout.fillWidth: true
                        implicitHeight: 36
                        normalColor: pickerCard.themeColor
                        text: "📩 生成并发送该配色邀请函"
                        onClicked: {
                            page.lastEvent = "✅ 已生成邀请函：《" + pickerCard.meetingTitle + "》 "
                                             + pickerCard.selectedDateText + " " + pickerCard.selectedTimeText
                                             + " @ " + pickerCard.meetingRoom
                        }
                    }
                }
            }
        }
    }
}
