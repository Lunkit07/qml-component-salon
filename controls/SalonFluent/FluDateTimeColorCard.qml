import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import FluentUI

// ============================================================================
// FluDateTimeColorCard —— 基于 FluentUI 封装的会议日期/时间与主题取色一体化组件（模块：SalonFluent）
// 其他项目用法：import SalonFluent
//
// 特点：整合月历弹窗 FluCalendarPicker、滚轮日期选择器 FluDatePicker、支持 12/24 小时制切换的
//       滚轮时间选择器 FluTimePicker，以及调色盘 FluColorPicker + 快捷预设色块。
// ============================================================================
Item {
    id: root

    implicitWidth: 520
    implicitHeight: 380

    property string meetingTitle: "周五下午茶暨产品分享会"
    property string meetingRoom: "3 楼 · 阳光玻璃会议室"
    property bool use24Hour: true
    property color themeColor: "#0078d4"

    property date _dateValue: new Date(2026, 4, 22)
    property date _startTimeValue: new Date(2026, 4, 22, 15, 0, 0)
    property int durationMinutes: 90

    readonly property string selectedDateText: _formatDate(_dateValue)
    readonly property string selectedTimeText: _formatTimeRange(_startTimeValue, durationMinutes, use24Hour)

    property var presetColors: [
        { name: "经典商务蓝", hex: "#0078d4" },
        { name: "清新翡翠绿", hex: "#059669" },
        { name: "活力珊瑚橙", hex: "#ea580c" },
        { name: "优雅紫罗兰", hex: "#7c3aed" },
        { name: "庆典玫瑰红", hex: "#e11d48" },
        { name: "静谧深海青", hex: "#0891b2" }
    ]

    signal scheduleUpdated(string dateText, string timeText)
    signal colorPicked(color chosenColor)
    signal titleEdited(string newTitle)

    function _pad2(n) {
        return String(n).padStart(2, "0")
    }

    function _weekdayCN(d) {
        const names = ["周日", "周一", "周二", "周三", "周四", "周五", "周六"]
        return names[d.getDay()] || ""
    }

    function _formatDate(d) {
        if (!d || isNaN(d.getTime()))
            return "2026-05-22（周五）"
        return d.getFullYear() + "-" + _pad2(d.getMonth() + 1) + "-" + _pad2(d.getDate()) + "（" + _weekdayCN(d) + "）"
    }

    function _formatSingleTime(h, m, is24) {
        if (is24) {
            return _pad2(h) + ":" + _pad2(m)
        }
        const period = h >= 12 ? "下午 " : "上午 "
        const h12 = (h % 12 === 0) ? 12 : (h % 12)
        return period + _pad2(h12) + ":" + _pad2(m)
    }

    function _formatTimeRange(startD, mins, is24) {
        if (!startD || isNaN(startD.getTime()))
            return "15:00 - 16:30"
        const endD = new Date(startD.getTime() + mins * 60000)
        return _formatSingleTime(startD.getHours(), startD.getMinutes(), is24)
               + " - " + _formatSingleTime(endD.getHours(), endD.getMinutes(), is24)
    }

    function setDate(newDate) {
        if (!newDate || isNaN(newDate.getTime()))
            return
        _dateValue = newDate
        calPicker.current = newDate
        scheduleUpdated(selectedDateText, selectedTimeText)
    }

    function setThemeColor(col) {
        themeColor = col
        fluColorPicker.current = col
        colorPicked(themeColor)
    }

    function _applyPickedTime(dt) {
        if (!dt || isNaN(dt.getTime()))
            return
        _startTimeValue = dt
        scheduleUpdated(selectedDateText, selectedTimeText)
    }

    Component {
        id: comTimePicker24
        FluTimePicker {
            implicitWidth: 210
            implicitHeight: 34
            hourFormat: FluTimePickerType.HH
            current: root._startTimeValue
            hourText: "时"
            minuteText: "分"
            cancelText: "取消"
            okText: "确定"
            onAccepted: root._applyPickedTime(current)
        }
    }

    Component {
        id: comTimePicker12
        FluTimePicker {
            implicitWidth: 230
            implicitHeight: 34
            hourFormat: FluTimePickerType.H
            current: root._startTimeValue
            amText: "上午"
            pmText: "下午"
            hourText: "时"
            minuteText: "分"
            cancelText: "取消"
            okText: "确定"
            onAccepted: root._applyPickedTime(current)
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: 8
        color: FluTheme.dark ? "#202024" : "#f8fafc"
        border.color: FluTheme.dark ? "#3f3f46" : "#e2e8f0"

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 14
            spacing: 12

            // 1. 会议主题与会议室输入
            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 4
                    FluText { text: "会议 / 活动主题"; font.pixelSize: 12; color: FluTheme.dark ? "#a1a1aa" : "#64748b" }
                    FluTextBox {
                        Layout.fillWidth: true
                        text: root.meetingTitle
                        placeholderText: "请输入会议主题"
                        onTextChanged: {
                            if (root.meetingTitle !== text) {
                                root.meetingTitle = text
                                root.titleEdited(text)
                            }
                        }
                    }
                }

                ColumnLayout {
                    Layout.preferredWidth: 190
                    spacing: 4
                    FluText { text: "预约会议室地点"; font.pixelSize: 12; color: FluTheme.dark ? "#a1a1aa" : "#64748b" }
                    FluComboBox {
                        Layout.fillWidth: true
                        model: [
                            "3 楼 · 阳光玻璃会议室",
                            "5 楼 · 星空路演报告厅",
                            "2 楼 · 茶歇休闲讨论区",
                            "线上 · 视频直播会议室"
                        ]
                        onActivated: (idx) => {
                            root.meetingRoom = currentText
                            root.scheduleUpdated(root.selectedDateText, root.selectedTimeText)
                        }
                    }
                }
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: FluTheme.dark ? "#3f3f46" : "#e2e8f0" }

            // 2. 日期选择器（月历弹窗 FluCalendarPicker + 三列滚轮 FluDatePicker）
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 6

                FluText {
                    text: "选择会议日期（方式一：点击弹出月历面板 · 方式二：点击弹出年/月/日三列滚轮）"
                    font.pixelSize: 12
                    font.bold: true
                    color: FluTheme.dark ? "#d4d4d8" : "#334155"
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    FluCalendarPicker {
                        id: calPicker
                        Layout.preferredWidth: 175
                        implicitHeight: 34
                        current: root._dateValue
                        onAccepted: {
                            root._dateValue = current
                            root.scheduleUpdated(root.selectedDateText, root.selectedTimeText)
                        }
                    }

                    FluDatePicker {
                        id: wheelDatePicker
                        Layout.fillWidth: true
                        implicitHeight: 34
                        current: root._dateValue
                        yearText: "年"
                        monthText: "月"
                        dayText: "日"
                        cancelText: "取消"
                        okText: "确定"
                        onAccepted: {
                            root.setDate(current)
                        }
                    }
                }
            }

            // 3. 时间选择器（滚轮 FluTimePicker + 24/12 小时制开关 + 时长选择）
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 6

                RowLayout {
                    Layout.fillWidth: true
                    FluText {
                        text: "选择开始时间与会议时长 (FluTimePicker)"
                        font.pixelSize: 12
                        font.bold: true
                        color: FluTheme.dark ? "#d4d4d8" : "#334155"
                    }
                    Item { Layout.fillWidth: true }
                    FluToggleSwitch {
                        checked: root.use24Hour
                        text: root.use24Hour ? "24 小时制" : "12 小时制 (上午/下午)"
                        clickListener: function () {
                            root.use24Hour = !root.use24Hour
                            root.scheduleUpdated(root.selectedDateText, root.selectedTimeText)
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Loader {
                        id: timePickerLoader
                        sourceComponent: root.use24Hour ? comTimePicker24 : comTimePicker12
                    }

                    FluText {
                        text: "时长："
                        font.pixelSize: 12
                    }

                    FluComboBox {
                        Layout.fillWidth: true
                        model: ["30 分钟", "60 分钟 (1小时)", "90 分钟 (1.5小时)", "120 分钟 (2小时)"]
                        currentIndex: 2
                        onActivated: (idx) => {
                            const minsList = [30, 60, 90, 120]
                            root.durationMinutes = minsList[idx] || 90
                            root.scheduleUpdated(root.selectedDateText, root.selectedTimeText)
                        }
                    }
                }
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: FluTheme.dark ? "#3f3f46" : "#e2e8f0" }

            // 4. 邀请函主题色选择（自由调色盘 FluColorPicker + 6 款快捷主题色块）
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 8

                FluText {
                    text: "定制邀请函主题色（点击左侧彩色方块打开 FluColorPicker 调色盘，或点右侧预设色卡）"
                    font.pixelSize: 12
                    font.bold: true
                    color: FluTheme.dark ? "#d4d4d8" : "#334155"
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    FluColorPicker {
                        id: fluColorPicker
                        width: 38
                        height: 38
                        current: root.themeColor
                        titleText: "自由挑选邀请函主题色"
                        editText: "ARGB 色值"
                        redText: "红色 (R)"
                        greenText: "绿色 (G)"
                        blueText: "蓝色 (B)"
                        opacityText: "不透明度"
                        cancelText: "取消"
                        okText: "应用该颜色"
                        onAccepted: {
                            root.themeColor = current
                            root.colorPicked(current)
                        }
                    }

                    Rectangle {
                        width: 1
                        height: 24
                        color: FluTheme.dark ? "#3f3f46" : "#cbd5e1"
                    }

                    Repeater {
                        model: root.presetColors
                        delegate: Rectangle {
                            required property var modelData
                            width: 30
                            height: 30
                            radius: 15
                            color: modelData.hex
                            border.width: Qt.colorEqual(root.themeColor, modelData.hex) ? 3 : 1
                            border.color: Qt.colorEqual(root.themeColor, modelData.hex)
                                          ? (FluTheme.dark ? "#ffffff" : "#0f172a")
                                          : Qt.rgba(0, 0, 0, 0.15)

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.setThemeColor(modelData.hex)
                            }
                        }
                    }

                    Item { Layout.fillWidth: true }

                    FluText {
                        text: String(root.themeColor).toUpperCase()
                        font.family: "Consolas"
                        font.bold: true
                        font.pixelSize: 13
                        color: root.themeColor
                    }
                }
            }

            Item { Layout.fillHeight: true }
        }
    }
}
