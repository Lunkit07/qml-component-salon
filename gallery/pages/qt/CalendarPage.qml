import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import SalonQt
import "../.."

// CsScheduleCalendar 交互演示与说明页：《团队与个人月度日程日历》
ControlShowcase {
    id: page
    controlName: "CsScheduleCalendar"
    moduleUri: "SalonQt"
    brief: "纯 QML 月历日程控件：7 列星期头 + 6×7 日期网格，自动显示彩色日程小圆点与条数，点击任意日期即可增删改当天日程"
    demoHeight: 500

    guidePoints: [
        "【点击任意日期查看日程】当月已预置 10号『发工资提醒』、14号『下午茶分享会』、18号『项目阶段评审』、25号『聚餐团建』等生活化日程，有安排的日期底部自动标出彩色小圆点与条数。",
        "【新增、修改与删除日程】点击任意一天后，在右侧选择时间、填写内容、选择分类（会议/提醒/个人）点击『+ 添加到当天』即可立即新增；已有的日程支持点击『改』直接编辑保存或点『删』移除。",
        "【跨月翻页与回到今天】支持点击日历顶部的『◀ 上个月 / 下个月 ▶』或直接点击灰色跨月格子自动切月，点击『回到今天』一键定位今日。"
    ]

    codeExample: `import QtQuick
import SalonQt   // 若单文件复制 CsScheduleCalendar.qml 到同目录，删掉本行即可

CsScheduleCalendar {
    id: calendar
    width: 780; height: 420   // 若作为子组件铺满父容器，可改为 anchors.fill: parent
    year: 2026
    month: 12
    selectedDateStr: "2026-12-14"

    schedulesMap: ({
        "2026-12-10": [{ time: "10:00", title: "发工资提醒", tag: "提醒" }],
        "2026-12-14": [{ time: "15:30", title: "下午茶分享会", tag: "个人" }],
        "2026-12-18": [{ time: "14:00", title: "项目阶段评审", tag: "会议" }]
    })

    onDateSelected: (dateStr) => {
        console.log("选中日期:", dateStr, "当天日程数:", calendar.schedulesFor(dateStr).length)
    }
}`

    apiList: [
        { name: "year / month", kind: "属性 (int)", desc: "当前显示的年份（如 2026）与月份（1 ~ 12）" },
        { name: "selectedDateStr", kind: "属性 (string)", desc: "当前选中的标准日期字符串，格式 'YYYY-MM-DD'" },
        { name: "schedulesMap", kind: "属性 (object)", desc: "按日期键存储的日程字典：{ 'YYYY-MM-DD': [{ time, title, tag }] }" },
        { name: "prevMonth() / nextMonth() / goToday()", kind: "方法", desc: "切换到上一个月、下一个月，或一键定位并选中今天" },
        { name: "addSchedule(dateStr, time, title, tag)", kind: "方法", desc: "向指定日期添加一条新日程（自动按时间排序）并触发 scheduleChanged" },
        { name: "removeSchedule(dateStr, idx)", kind: "方法", desc: "删除指定日期下的第 idx 条日程；updateSchedule(...) 修改已有日程" },
        { name: "schedulesFor(dateStr)", kind: "方法", desc: "获取指定日期下的所有日程数组" },
        { name: "dateSelected / scheduleChanged", kind: "信号", desc: "点击切换选中日期或当天日程发生增删改时触发" }
    ]

    property int editingIdx: -1

    readonly property var currentDayList: {
        cal.revision
        cal.selectedDateStr
        return cal.schedulesFor(cal.selectedDateStr)
    }

    function tagStyle(tag) {
        if (tag === "会议") return { bg: "#dbeafe", fg: "#1d4ed8" }
        if (tag === "提醒") return { bg: "#fef3c7", fg: "#b45309" }
        return { bg: "#dcfce7", fg: "#15803d" }
    }

    function initDefaultSchedules() {
        const now = new Date()
        const y = now.getFullYear()
        const m = now.getMonth() + 1
        const d = now.getDate()
        const d10 = cal.formatDateStr(y, m, 10)
        const d14 = cal.formatDateStr(y, m, 14)
        const d18 = cal.formatDateStr(y, m, 18)
        const d25 = cal.formatDateStr(y, m, 25)
        const dToday = cal.formatDateStr(y, m, d)

        const map = {}
        map[d10] = [
            { time: "10:00", title: "发工资提醒 & 查收电子工资条", tag: "提醒" }
        ]
        map[d14] = [
            { time: "10:30", title: "产品与设计双周沟通会", tag: "会议" },
            { time: "15:30", title: "部门水果蛋糕下午茶分享会", tag: "个人" }
        ]
        map[d18] = [
            { time: "14:00", title: "新版本项目阶段成果评审", tag: "会议" }
        ]
        map[d25] = [
            { time: "18:30", title: "周五团队火锅聚餐团建", tag: "个人" }
        ]
        if (!map[dToday])
            map[dToday] = []
        map[dToday].unshift({ time: "09:30", title: "今日重点待办与邮件梳理", tag: "提醒" })

        cal.year = y
        cal.month = m
        cal.schedulesMap = map
        cal.selectedDateStr = d14
        cal.revision += 1
        page.editingIdx = -1
    }

    Component.onCompleted: initDefaultSchedules()

    RowLayout {
        anchors.fill: parent
        spacing: 14

        // ================ 左侧：CsScheduleCalendar 月历主体 ================
        CsScheduleCalendar {
            id: cal
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 560

            onDateSelected: (dateStr) => {
                page.editingIdx = -1
                page.lastEvent = "信号 dateSelected('" + dateStr + "') -> 当天共有 "
                                 + cal.schedulesFor(dateStr).length + " 条日程安排"
            }

            onScheduleChanged: (dateStr) => {
                page.lastEvent = "信号 scheduleChanged('" + dateStr + "') -> 当天日程已更新（现共 "
                                 + cal.schedulesFor(dateStr).length + " 条）"
            }
        }

        // ================ 右侧：选中日期的日程详情 & 新增/编辑表单 ================
        Rectangle {
            Layout.preferredWidth: 400
            Layout.fillHeight: true
            radius: 8
            color: "#ffffff"
            border.color: "#e2e8f0"

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 10

                // 顶部选中日期标题栏
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    Text {
                        text: "📅 " + cal.selectedDateStr + " 日程安排"
                        font.pixelSize: 14
                        font.bold: true
                        color: "#0f172a"
                    }

                    Rectangle {
                        Layout.preferredHeight: 20
                        Layout.preferredWidth: cntBadge.implicitWidth + 12
                        radius: 10
                        color: "#eff6ff"

                        Text {
                            id: cntBadge
                            anchors.centerIn: parent
                            text: page.currentDayList.length + " 条"
                            font.pixelSize: 11
                            font.bold: true
                            color: "#2563eb"
                        }
                    }

                    Item { Layout.fillWidth: true }

                    Button {
                        text: "重置示例"
                        implicitHeight: 26
                        onClicked: {
                            page.initDefaultSchedules()
                            page.lastEvent = "已恢复当月默认团队与个人日程"
                        }
                    }
                }

                // 图例说明条
                Row {
                    spacing: 14
                    Row {
                        spacing: 4
                        Rectangle { width: 8; height: 8; radius: 4; color: "#2563eb"; anchors.verticalCenter: parent.verticalCenter }
                        Text { text: "会议"; font.pixelSize: 11; color: "#64748b" }
                    }
                    Row {
                        spacing: 4
                        Rectangle { width: 8; height: 8; radius: 4; color: "#f59e0b"; anchors.verticalCenter: parent.verticalCenter }
                        Text { text: "提醒"; font.pixelSize: 11; color: "#64748b" }
                    }
                    Row {
                        spacing: 4
                        Rectangle { width: 8; height: 8; radius: 4; color: "#16a34a"; anchors.verticalCenter: parent.verticalCenter }
                        Text { text: "个人"; font.pixelSize: 11; color: "#64748b" }
                    }
                }

                // 当天日程列表（支持原地修改或删除）
                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: 8
                    color: "#f8fafc"
                    border.color: "#e2e8f0"
                    clip: true

                    ListView {
                        id: dayScheduleList
                        anchors.fill: parent
                        anchors.margins: 8
                        spacing: 8
                        clip: true
                        model: page.currentDayList
                        ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

                        delegate: Rectangle {
                            id: schedCard
                            required property int index
                            required property var modelData

                            readonly property bool isEditingRow: page.editingIdx === index
                            readonly property var st: page.tagStyle(modelData.tag)

                            width: dayScheduleList.width
                            height: isEditingRow ? 74 : 44
                            radius: 7
                            color: "#ffffff"
                            border.color: isEditingRow ? "#2563eb" : "#e2e8f0"

                            // 常规显示态
                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 10
                                anchors.rightMargin: 8
                                visible: !schedCard.isEditingRow
                                spacing: 8

                                Text {
                                    text: schedCard.modelData.time
                                    font.family: "Consolas"
                                    font.pixelSize: 13
                                    font.bold: true
                                    color: "#0f172a"
                                }

                                Rectangle {
                                    Layout.preferredHeight: 20
                                    Layout.preferredWidth: tLbl.implicitWidth + 10
                                    radius: 10
                                    color: schedCard.st.bg

                                    Text {
                                        id: tLbl
                                        anchors.centerIn: parent
                                        text: schedCard.modelData.tag
                                        font.pixelSize: 11
                                        font.bold: true
                                        color: schedCard.st.fg
                                    }
                                }

                                Text {
                                    Layout.fillWidth: true
                                    text: schedCard.modelData.title
                                    font.pixelSize: 13
                                    color: "#1e293b"
                                    elide: Text.ElideRight
                                }

                                Button {
                                    text: "修改"
                                    implicitHeight: 24
                                    implicitWidth: 46
                                    onClicked: page.editingIdx = schedCard.index
                                }

                                Button {
                                    text: "删除"
                                    implicitHeight: 24
                                    implicitWidth: 46
                                    onClicked: {
                                        page.editingIdx = -1
                                        cal.removeSchedule(cal.selectedDateStr, schedCard.index)
                                    }
                                }
                            }

                            // 原地编辑态
                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 8
                                visible: schedCard.isEditingRow
                                spacing: 6

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 6

                                    TextField {
                                        id: editTimeBox
                                        Layout.preferredWidth: 64
                                        implicitHeight: 26
                                        text: schedCard.modelData.time
                                        font.pixelSize: 12
                                    }

                                    TextField {
                                        id: editTitleBox
                                        Layout.fillWidth: true
                                        implicitHeight: 26
                                        text: schedCard.modelData.title
                                        font.pixelSize: 12
                                        onAccepted: {
                                            cal.updateSchedule(cal.selectedDateStr, schedCard.index, editTimeBox.text, editTitleBox.text, schedCard.modelData.tag)
                                            page.editingIdx = -1
                                        }
                                    }

                                    Button {
                                        text: "保存"
                                        highlighted: true
                                        implicitHeight: 26
                                        onClicked: {
                                            cal.updateSchedule(cal.selectedDateStr, schedCard.index, editTimeBox.text, editTitleBox.text, schedCard.modelData.tag)
                                            page.editingIdx = -1
                                        }
                                    }

                                    Button {
                                        text: "取消"
                                        implicitHeight: 26
                                        onClicked: page.editingIdx = -1
                                    }
                                }
                            }
                        }

                        Text {
                            anchors.centerIn: parent
                            visible: page.currentDayList.length === 0
                            text: "当天暂无日程安排\n可在下方填写时间与内容添加到今天"
                            horizontalAlignment: Text.AlignHCenter
                            font.pixelSize: 12
                            color: "#94a3b8"
                        }
                    }
                }

                // 底部：添加新日程到当前选中日期
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: addFormCol.implicitHeight + 20
                    radius: 8
                    color: "#eff6ff"
                    border.color: "#bfdbfe"

                    ColumnLayout {
                        id: addFormCol
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 8

                        Text {
                            text: "➕ 新增日程到 " + cal.selectedDateStr
                            font.pixelSize: 12
                            font.bold: true
                            color: "#1e40af"
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 6

                            ComboBox {
                                id: newTimeCombo
                                Layout.preferredWidth: 84
                                implicitHeight: 30
                                font.pixelSize: 12
                                model: ["09:30", "10:30", "14:00", "15:30", "17:00", "19:00"]
                                currentIndex: 2
                            }

                            ComboBox {
                                id: newTagCombo
                                Layout.preferredWidth: 78
                                implicitHeight: 30
                                font.pixelSize: 12
                                model: ["会议", "提醒", "个人"]
                            }

                            TextField {
                                id: newTitleInput
                                Layout.fillWidth: true
                                implicitHeight: 30
                                placeholderText: "输入日程事项..."
                                text: "客户方案线上对齐会"
                                font.pixelSize: 12
                                onAccepted: {
                                    if (cal.addSchedule(cal.selectedDateStr, newTimeCombo.currentText, newTitleInput.text, newTagCombo.currentText))
                                        page.editingIdx = -1
                                }
                            }
                        }

                        Button {
                            id: addBtn
                            Layout.fillWidth: true
                            highlighted: true
                            implicitHeight: 30
                            text: "+ 添加到当天 (" + cal.selectedDateStr + ")"
                            onClicked: {
                                if (cal.addSchedule(cal.selectedDateStr, newTimeCombo.currentText, newTitleInput.text, newTagCombo.currentText)) {
                                    page.editingIdx = -1
                                } else {
                                    page.lastEvent = "请输入有效的日程标题内容"
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
