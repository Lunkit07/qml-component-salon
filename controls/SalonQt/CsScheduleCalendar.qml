import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

// ============================================================================
// CsScheduleCalendar —— 纯 QML 月度日程日历控件（所属模块：SalonQt，严守 Qt 6.6 规范）
// 支持：7 列星期头 + 6×7 日期网格、日程圆点与条数标记、上月/下月/今天跳转、日程增删改查
// ============================================================================
Item {
    id: root

    // ---------------- 对外公开属性 ----------------
    property int year: (new Date()).getFullYear()
    property int month: (new Date()).getMonth() + 1   // 1 ~ 12
    property string selectedDateStr: ""
    property var schedulesMap: ({})
    property color accentColor: "#2563eb"
    property color borderColor: "#e2e8f0"
    property int revision: 0

    // ---------------- 对外信号 ----------------
    signal dateSelected(string dateStr)
    signal scheduleChanged(string dateStr)

    implicitWidth: 520
    implicitHeight: 400

    readonly property var _weekdays: ["周一", "周二", "周三", "周四", "周五", "周六", "周日"]
    readonly property string _todayStr: {
        const now = new Date()
        return formatDateStr(now.getFullYear(), now.getMonth() + 1, now.getDate())
    }

    // 计算当前月 6×7 = 42 个日期格子的数据
    readonly property var _gridCells: {
        const y = root.year
        const m = root.month
        const firstDay = new Date(y, m - 1, 1)
        const startOffset = (firstDay.getDay() + 6) % 7   // 周一为 0，周日为 6
        const curMonthDays = new Date(y, m, 0).getDate()
        const prevY = (m === 1) ? (y - 1) : y
        const prevM = (m === 1) ? 12 : (m - 1)
        const prevMonthDays = new Date(prevY, prevM, 0).getDate()
        const nextY = (m === 12) ? (y + 1) : y
        const nextM = (m === 12) ? 1 : (m + 1)

        const cells = []
        for (let i = 0; i < 42; ++i) {
            let cy = y, cm = m, cd = 1, inCur = true
            if (i < startOffset) {
                cy = prevY
                cm = prevM
                cd = prevMonthDays - startOffset + 1 + i
                inCur = false
            } else if (i >= startOffset + curMonthDays) {
                cy = nextY
                cm = nextM
                cd = i - (startOffset + curMonthDays) + 1
                inCur = false
            } else {
                cd = i - startOffset + 1
                inCur = true
            }
            const dStr = formatDateStr(cy, cm, cd)
            cells.push({
                year: cy,
                month: cm,
                day: cd,
                dateStr: dStr,
                inCurrentMonth: inCur,
                isWeekend: (i % 7 >= 5)
            })
        }
        return cells
    }

    // ---------------- 辅助与公开方法 ----------------
    function _pad2(n) {
        return n < 10 ? ("0" + n) : String(n)
    }

    function formatDateStr(y, m, d) {
        return String(y) + "-" + _pad2(m) + "-" + _pad2(d)
    }

    function _dotColorForTag(tag) {
        const t = String(tag || "")
        if (t === "会议") return "#2563eb"
        if (t === "提醒") return "#f59e0b"
        if (t === "个人") return "#16a34a"
        return "#7c3aed"
    }

    function _cloneSchedulesMap() {
        const out = {}
        const src = schedulesMap || {}
        for (const k in src) {
            const arr = src[k] || []
            const list = []
            for (let i = 0; i < arr.length; ++i) {
                const it = arr[i] || {}
                list.push({
                    time: String(it.time || "09:00"),
                    title: String(it.title || ""),
                    tag: String(it.tag || "个人")
                })
            }
            if (list.length > 0)
                out[k] = list
        }
        return out
    }

    function prevMonth() {
        if (month <= 1) {
            month = 12
            year -= 1
        } else {
            month -= 1
        }
    }

    function nextMonth() {
        if (month >= 12) {
            month = 1
            year += 1
        } else {
            month += 1
        }
    }

    function goToday() {
        const now = new Date()
        year = now.getFullYear()
        month = now.getMonth() + 1
        selectedDateStr = formatDateStr(year, month, now.getDate())
        dateSelected(selectedDateStr)
    }

    function schedulesFor(dateStr) {
        revision
        const map = schedulesMap || {}
        const list = map[dateStr]
        return list ? list : []
    }

    function addSchedule(dateStr, time, title, tag) {
        const cleanDate = String(dateStr || selectedDateStr).trim()
        const cleanTitle = String(title || "").trim()
        if (cleanDate.length === 0 || cleanTitle.length === 0)
            return false
        const nextMap = _cloneSchedulesMap()
        if (!nextMap[cleanDate])
            nextMap[cleanDate] = []
        nextMap[cleanDate].push({
            time: String(time || "09:00").trim(),
            title: cleanTitle,
            tag: String(tag || "会议")
        })
        nextMap[cleanDate].sort(function(a, b) {
            return String(a.time).localeCompare(String(b.time))
        })
        schedulesMap = nextMap
        revision += 1
        scheduleChanged(cleanDate)
        return true
    }

    function updateSchedule(dateStr, idx, time, title, tag) {
        const cleanDate = String(dateStr || selectedDateStr).trim()
        const cleanTitle = String(title || "").trim()
        const nextMap = _cloneSchedulesMap()
        const list = nextMap[cleanDate]
        if (!list || idx < 0 || idx >= list.length || cleanTitle.length === 0)
            return false
        list[idx] = {
            time: String(time || list[idx].time || "09:00").trim(),
            title: cleanTitle,
            tag: String(tag || list[idx].tag || "会议")
        }
        list.sort(function(a, b) {
            return String(a.time).localeCompare(String(b.time))
        })
        schedulesMap = nextMap
        revision += 1
        scheduleChanged(cleanDate)
        return true
    }

    function removeSchedule(dateStr, idx) {
        const cleanDate = String(dateStr || selectedDateStr).trim()
        const nextMap = _cloneSchedulesMap()
        const list = nextMap[cleanDate]
        if (!list || idx < 0 || idx >= list.length)
            return false
        list.splice(idx, 1)
        if (list.length === 0)
            delete nextMap[cleanDate]
        schedulesMap = nextMap
        revision += 1
        scheduleChanged(cleanDate)
        return true
    }

    Component.onCompleted: {
        if (!selectedDateStr || selectedDateStr.length === 0)
            selectedDateStr = _todayStr
    }

    Rectangle {
        anchors.fill: parent
        radius: 8
        color: "#ffffff"
        border.color: root.borderColor
        clip: true

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 10
            spacing: 6

            // ---------------- 1. 顶部年月切换栏 ----------------
            RowLayout {
                Layout.fillWidth: true
                Layout.preferredHeight: 34
                spacing: 8

                Button {
                    text: "◀ 上个月"
                    implicitHeight: 28
                    onClicked: root.prevMonth()
                }

                Item { Layout.fillWidth: true }

                Text {
                    text: root.year + " 年 " + root._pad2(root.month) + " 月"
                    font.pixelSize: 16
                    font.bold: true
                    color: "#0f172a"
                }

                Item { Layout.fillWidth: true }

                Button {
                    text: "回到今天"
                    implicitHeight: 28
                    onClicked: root.goToday()
                }

                Button {
                    text: "下个月 ▶"
                    implicitHeight: 28
                    onClicked: root.nextMonth()
                }
            }

            // ---------------- 2. 7 列星期表头 ----------------
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 28
                radius: 6
                color: "#f1f5f9"

                Row {
                    anchors.fill: parent

                    Repeater {
                        model: root._weekdays
                        delegate: Item {
                            required property int index
                            required property string modelData
                            width: parent.width / 7
                            height: parent.height

                            Text {
                                anchors.centerIn: parent
                                text: modelData
                                font.pixelSize: 12
                                font.bold: true
                                color: index >= 5 ? "#ea580c" : "#475569"
                            }
                        }
                    }
                }
            }

            // ---------------- 3. 6×7 日期格子区 ----------------
            Item {
                id: cellsArea
                Layout.fillWidth: true
                Layout.fillHeight: true

                readonly property real cellW: width / 7
                readonly property real cellH: height / 6

                Repeater {
                    model: root._gridCells
                    delegate: Item {
                        id: dayCell
                        required property int index
                        required property var modelData

                        readonly property int rowIdx: Math.floor(index / 7)
                        readonly property int colIdx: index % 7
                        readonly property string dStr: modelData.dateStr
                        readonly property bool isSelected: root.selectedDateStr === dStr
                        readonly property bool isToday: root._todayStr === dStr
                        readonly property var dayItems: {
                            root.revision
                            root.schedulesMap
                            return root.schedulesFor(dStr)
                        }
                        readonly property int itemCount: dayItems.length

                        x: colIdx * cellsArea.cellW
                        y: rowIdx * cellsArea.cellH
                        width: cellsArea.cellW
                        height: cellsArea.cellH

                        Rectangle {
                            anchors.fill: parent
                            anchors.margins: 2
                            radius: 7
                            color: dayCell.isSelected ? "#eff6ff"
                                 : (cellMa.containsMouse ? "#f8fafc"
                                 : (dayCell.modelData.inCurrentMonth ? "#ffffff" : "#fafafa"))
                            border.color: dayCell.isSelected ? root.accentColor
                                        : (dayCell.isToday ? "#93c5fd" : "#e2e8f0")
                            border.width: dayCell.isSelected ? 2 : 1

                            // 顶部日期数字与「今」标记
                            RowLayout {
                                id: topDayRow
                                anchors.top: parent.top
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.topMargin: 4
                                anchors.leftMargin: 6
                                anchors.rightMargin: 6
                                spacing: 4

                                Text {
                                    text: String(dayCell.modelData.day)
                                    font.pixelSize: 13
                                    font.bold: dayCell.isSelected || dayCell.isToday
                                    color: !dayCell.modelData.inCurrentMonth ? "#cbd5e1"
                                         : (dayCell.isSelected ? root.accentColor
                                         : (dayCell.modelData.isWeekend ? "#ea580c" : "#1e293b"))
                                }

                                Rectangle {
                                    visible: dayCell.isToday
                                    Layout.preferredWidth: 16
                                    Layout.preferredHeight: 16
                                    radius: 8
                                    color: root.accentColor

                                    Text {
                                        anchors.centerIn: parent
                                        text: "今"
                                        font.pixelSize: 10
                                        font.bold: true
                                        color: "#ffffff"
                                    }
                                }

                                Item { Layout.fillWidth: true }

                                // 日程条数小胶囊
                                Rectangle {
                                    visible: dayCell.itemCount > 0
                                    Layout.preferredHeight: 16
                                    Layout.preferredWidth: cntLbl.implicitWidth + 8
                                    radius: 8
                                    color: dayCell.isSelected ? "#dbeafe" : "#f1f5f9"

                                    Text {
                                        id: cntLbl
                                        anchors.centerIn: parent
                                        text: dayCell.itemCount + "条"
                                        font.pixelSize: 10
                                        font.bold: true
                                        color: dayCell.isSelected ? "#1d4ed8" : "#475569"
                                    }
                                }
                            }

                            // 中部首条日程简短预览
                            Text {
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.top: topDayRow.bottom
                                anchors.topMargin: 2
                                anchors.leftMargin: 6
                                anchors.rightMargin: 6
                                visible: dayCell.itemCount > 0 && parent.height >= 50
                                text: dayCell.itemCount > 0 ? dayCell.dayItems[0].title : ""
                                font.pixelSize: 10
                                color: dayCell.modelData.inCurrentMonth ? "#475569" : "#94a3b8"
                                elide: Text.ElideRight
                            }

                            // 底部彩色日程小圆点
                            Row {
                                anchors.bottom: parent.bottom
                                anchors.bottomMargin: 4
                                anchors.horizontalCenter: parent.horizontalCenter
                                visible: dayCell.itemCount > 0
                                spacing: 4

                                Repeater {
                                    model: Math.min(4, dayCell.itemCount)
                                    delegate: Rectangle {
                                        required property int index
                                        width: 6
                                        height: 6
                                        radius: 3
                                        color: root._dotColorForTag(dayCell.dayItems[index] ? dayCell.dayItems[index].tag : "")
                                    }
                                }
                            }

                            MouseArea {
                                id: cellMa
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    if (!dayCell.modelData.inCurrentMonth) {
                                        root.year = dayCell.modelData.year
                                        root.month = dayCell.modelData.month
                                    }
                                    root.selectedDateStr = dayCell.dStr
                                    root.dateSelected(dayCell.dStr)
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
