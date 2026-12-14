import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import SalonQt
import "../.."

// CsTodoList 与 CsCardGrid 交互演示与说明页：《今日待办清单》+《常用办公书签卡片墙》
ControlShowcase {
    id: page
    controlName: "CsTodoList / CsCardGrid"
    moduleUri: "SalonQt"
    brief: "交互式每日待办清单（支持双击改字、勾选划线、置顶/排序/左滑删除）与自适应多列分类卡片网格"
    demoHeight: 485

    guidePoints: [
        "【左侧今日待办 (CsTodoList)】在输入框打字按回车即可添加待办；点击圆圈勾选完成并自动划线；双击任意待办文字可直接修改内容；还支持星标置顶、↑↓ 调整顺序、向左侧滑动露出『置顶 / 删除』或一键清理已完成项。",
        "【右侧办公书签墙 (CsCardGrid)】支持输入应用名称和简介点『+ 添加卡片』动态发新卡，点击分类胶囊可实时按类别筛选，点击『2列 / 3列』可自适应重排卡片宽度。"
    ]

    codeExample: `import QtQuick
import QtQuick.Layouts
import SalonQt   // 若单文件复制 CsTodoList.qml / CsCardGrid.qml 到同目录，删掉本行即可

RowLayout {
    width: 820; height: 420   // 若作为子组件铺满父容器，可改为 anchors.fill: parent
    spacing: 12

    CsTodoList {
        id: myTodo
        Layout.fillWidth: true
        Layout.fillHeight: true
        items: [
            { text: "准备下午周会汇报 PPT", tag: "会议", done: false, pinned: true },
            { text: "报销上月打车发票", tag: "财务", done: true, pinned: false }
        ]
        onTodoChanged: (action, detail) => console.log("待办变更:", action, detail)
    }

    CsCardGrid {
        Layout.fillWidth: true
        Layout.fillHeight: true
        columnsCount: 2
        cards: [
            { title: "企业邮箱", subtitle: "收发部门邮件与通知", category: "沟通", accentColor: "#2563eb" },
            { title: "请假审批", subtitle: "年假与外出电子申请", category: "人事", accentColor: "#16a34a" }
        ]
        onCardClicked: (index, card) => console.log("打开应用:", card.title)
    }
}`

    apiList: [
        { name: "CsTodoList.items", kind: "属性 (array)", desc: "待办列表数组：[{ text, tag, done, pinned }]" },
        { name: "CsTodoList.addTodo(text, tag)", kind: "方法", desc: "新增一条待办事项（自动排在置顶项下方）并触发 todoChanged 信号" },
        { name: "CsTodoList.removeCompleted()", kind: "方法", desc: "一键批量清理所有已勾选完成的待办事项" },
        { name: "CsTodoList.todoChanged(action, detail)", kind: "信号", desc: "新增、双击改字、勾选、置顶、移动或删除待办时触发" },
        { name: "CsCardGrid.cards", kind: "属性 (array)", desc: "卡片数据数组：[{ title, subtitle, category, accentColor, icon }]" },
        { name: "CsCardGrid.columnsCount", kind: "属性 (int)", desc: "网格每行显示的卡片列数（如 2 列或 3 列），宽度自动均分自适应" },
        { name: "CsCardGrid.categoryFilter", kind: "属性 (string)", desc: "当前筛选的卡片分类名（为空或 '全部' 时显示所有卡片）" },
        { name: "CsCardGrid.addCard(...) / removeCard(idx)", kind: "方法", desc: "动态插入新卡片或按索引移除指定卡片" },
        { name: "CsCardGrid.cardClicked(index, card)", kind: "信号", desc: "用户点击某张应用卡片时触发，回传原始索引与卡片对象" }
    ]

    readonly property var defaultTodos: [
        { text: "准备下午周会汇报 PPT", tag: "会议", done: false, pinned: true },
        { text: "预订周五上海出差高铁票", tag: "差旅", done: false, pinned: false },
        { text: "贴票报销上月打车发票", tag: "财务", done: true, pinned: false },
        { text: "给客户张经理回电话确认需求", tag: "客户", done: false, pinned: false },
        { text: "下班前把活动海报备份到网盘", tag: "日常", done: false, pinned: false }
    ]

    readonly property var defaultCards: [
        { title: "企业邮箱", subtitle: "收发部门往来邮件与每周通知公告", category: "沟通", accentColor: "#2563eb", icon: "✉️" },
        { title: "请假审批", subtitle: "年假、调休、加班与外出电子流转", category: "人事", accentColor: "#16a34a", icon: "📝" },
        { title: "会议室预约", subtitle: "查看各楼层空闲会议室并在线预订", category: "行政", accentColor: "#7c3aed", icon: "📅" },
        { title: "员工食堂菜单", subtitle: "今日营养午餐菜谱与特色面食窗口", category: "生活", accentColor: "#ea580c", icon: "🍱" },
        { title: "云端网盘", subtitle: "团队共享宣传资料、表格与安装包", category: "工具", accentColor: "#0284c7", icon: "☁️" },
        { title: "考勤打卡", subtitle: "上下班签到记录与月度出勤汇总表", category: "人事", accentColor: "#0d9488", icon: "⏰" }
    ]

    readonly property var categories: ["全部", "沟通", "人事", "行政", "生活", "工具"]

    RowLayout {
        anchors.fill: parent
        spacing: 14

        // ================ 左栏：《今日待办事项清单 (To-Do)》 ================
        ColumnLayout {
            Layout.preferredWidth: 440
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 8

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Text {
                    text: "📋 今日待办事项清单 (To-Do)"
                    font.pixelSize: 14
                    font.bold: true
                    color: "#0f172a"
                }

                Item { Layout.fillWidth: true }

                Text {
                    text: "已完成 " + todoWidget.completedCount + " / " + todoWidget.totalCount
                    font.pixelSize: 12
                    font.bold: true
                    color: "#16a34a"
                }

                Button {
                    text: "清理已完成"
                    implicitHeight: 26
                    enabled: todoWidget.completedCount > 0
                    onClicked: todoWidget.removeCompleted()
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 6

                TextField {
                    id: todoInput
                    Layout.fillWidth: true
                    implicitHeight: 30
                    placeholderText: "输入新待办按回车添加（双击列表项可直接改字）"
                    font.pixelSize: 12
                    onAccepted: {
                        if (todoWidget.addTodo(text, todoTagCombo.currentText))
                            text = ""
                    }
                }

                ComboBox {
                    id: todoTagCombo
                    Layout.preferredWidth: 78
                    implicitHeight: 30
                    font.pixelSize: 12
                    model: ["工作", "会议", "差旅", "财务", "日常"]
                }

                Button {
                    text: "+ 添加"
                    highlighted: true
                    implicitHeight: 30
                    onClicked: {
                        if (todoWidget.addTodo(todoInput.text, todoTagCombo.currentText))
                            todoInput.text = ""
                        else
                            page.lastEvent = "请先输入待办事项内容"
                    }
                }
            }

            CsTodoList {
                id: todoWidget
                Layout.fillWidth: true
                Layout.fillHeight: true
                items: page.defaultTodos

                onTodoChanged: (action, detail) => {
                    page.lastEvent = "信号 CsTodoList.todoChanged('" + action + "') -> " + detail
                }
            }
        }

        // ================ 右栏：《常用办公应用/书签卡片墙》 ================
        ColumnLayout {
            Layout.preferredWidth: 540
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 8

            RowLayout {
                Layout.fillWidth: true
                spacing: 6

                Text {
                    text: "🗂 常用办公应用 / 书签卡片墙"
                    font.pixelSize: 14
                    font.bold: true
                    color: "#0f172a"
                }

                Item { Layout.fillWidth: true }

                Repeater {
                    model: page.categories
                    delegate: Rectangle {
                        required property int index
                        required property string modelData
                        readonly property bool active: (cardWidget.categoryFilter === "" && modelData === "全部")
                                                       || cardWidget.categoryFilter === modelData
                        Layout.preferredHeight: 24
                        Layout.preferredWidth: fLbl.implicitWidth + 14
                        radius: 12
                        color: active ? "#2563eb" : "#f1f5f9"
                        border.color: active ? "#2563eb" : "#cbd5e1"

                        Text {
                            id: fLbl
                            anchors.centerIn: parent
                            text: modelData
                            font.pixelSize: 11
                            font.bold: true
                            color: active ? "#ffffff" : "#475569"
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                cardWidget.categoryFilter = (modelData === "全部" ? "" : modelData)
                                page.lastEvent = "按分类筛选办公卡片：" + modelData
                            }
                        }
                    }
                }

                Button {
                    text: cardWidget.columnsCount === 3 ? "切换 2 列" : "切换 3 列"
                    implicitHeight: 26
                    onClicked: {
                        cardWidget.columnsCount = (cardWidget.columnsCount === 3 ? 2 : 3)
                        page.lastEvent = "已切换卡片网格每行显示 " + cardWidget.columnsCount + " 列"
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 6

                TextField {
                    id: cardTitleInput
                    Layout.preferredWidth: 120
                    implicitHeight: 30
                    placeholderText: "应用名称"
                    text: "快递代收点"
                    font.pixelSize: 12
                }

                TextField {
                    id: cardSubInput
                    Layout.fillWidth: true
                    implicitHeight: 30
                    placeholderText: "一句话用途说明"
                    text: "园区一楼丰巢与前台包裹查询"
                    font.pixelSize: 12
                }

                ComboBox {
                    id: cardCatCombo
                    Layout.preferredWidth: 76
                    implicitHeight: 30
                    font.pixelSize: 12
                    model: ["生活", "工具", "行政", "沟通", "人事"]
                }

                Button {
                    text: "+ 添加卡片"
                    highlighted: true
                    implicitHeight: 30
                    onClicked: {
                        const colors = ["#2563eb", "#16a34a", "#7c3aed", "#ea580c", "#0284c7"]
                        const col = colors[cardCatCombo.currentIndex % colors.length]
                        if (cardWidget.addCard(cardTitleInput.text, cardSubInput.text, cardCatCombo.currentText, col)) {
                            cardWidget.categoryFilter = ""
                            page.lastEvent = "已新增办公卡片：「" + cardTitleInput.text + "」"
                        } else {
                            page.lastEvent = "请输入要添加的卡片名称"
                        }
                    }
                }
            }

            CsCardGrid {
                id: cardWidget
                Layout.fillWidth: true
                Layout.fillHeight: true
                columnsCount: 3
                cards: page.defaultCards

                onCardClicked: (index, card) => {
                    page.lastEvent = "信号 CsCardGrid.cardClicked -> 点击了第 " + (index + 1) + " 张卡片：「" + card.title + " - " + card.subtitle + "」"
                }
            }
        }
    }
}
