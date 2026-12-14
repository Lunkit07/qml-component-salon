import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import SalonQt
import "../.."

// CsSplitWorkspace & CsTagFlow 交互演示与说明页
ControlShowcase {
    id: page
    controlName: "CsSplitWorkspace / CsTagFlow"
    moduleUri: "SalonQt"
    brief: "可鼠标拖拽调宽的三栏/双栏分栏工作区（随手记备忘录） + 自动换行彩色流式标签管理"
    demoHeight: 510

    guidePoints: [
        "【三栏备忘录拖拽调宽 CsSplitWorkspace】把鼠标移到『笔记分类 | 笔记列表 | 编辑正文』之间的竖向三点分隔条上左右拖动，即可自由改变各栏宽度；也可点击面板右上角的 ◀ / ▶ 一键折叠侧栏。",
        "【真实编辑笔记标题与正文】左栏切换『工作笔记 / 读书摘抄 / 旅行清单』，中栏点击『+ 新建笔记』或选中任意笔记，右栏直接在标题框与多行正文区打字修改，中栏列表实时同步更新！",
        "【流式标签管理 CsTagFlow】在底部标签输入框输入如“周末露营”“摄影技巧”按回车或点『+ 添加标签』即可自动追加彩色圆角标签（宽度不足自动折行），点击标签上的 × 即可删除。"
    ]

    codeExample: `import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import SalonQt   // 若单文件复制 CsSplitWorkspace.qml / CsTagFlow.qml 到同目录，删掉本行即可

ColumnLayout {
    width: 820; height: 460   // 若作为子组件铺满父容器，可改为 anchors.fill: parent
    spacing: 12

    // 1. 可拖拽三栏工作区
    CsSplitWorkspace {
        Layout.fillWidth: true
        Layout.fillHeight: true
        leftTitle: "笔记分类"
        centerTitle: "笔记列表"
        rightTitle: "编辑正文"
        leftRatio: 0.20; centerRatio: 0.28; rightRatio: 0.52

        leftContent: ListView { anchors.fill: parent /* 分类导航 */ }
        centerContent: ListView { anchors.fill: parent /* 笔记列表 */ }
        rightContent: TextArea { anchors.fill: parent; placeholderText: "直接输入笔记正文..." }
    }

    // 2. 自动换行彩色标签流
    CsTagFlow {
        id: tagBox
        Layout.fillWidth: true
        tags: ["工作复盘", "周末露营", "摄影技巧", "旅行清单"]
        onTagAdded: (tag) => console.log("新增标签:", tag)
        onTagRemoved: (tag, idx) => console.log("删除标签:", tag)
    }
}`

    apiList: [
        { name: "CsSplitWorkspace.threeColumns", kind: "属性 (bool)", desc: "true 为左/中/右三栏工作区，false 切换为左/中双栏模式" },
        { name: "leftRatio / centerRatio / rightRatio", kind: "属性 (real)", desc: "左/中/右三栏初始宽度占比（如 0.21 / 0.29 / 0.50），调用 resetRatios() 一键恢复" },
        { name: "leftCollapsed / rightCollapsed", kind: "属性 (bool)", desc: "控制左侧栏或右侧栏折叠/展开，剩余分栏自动撑满空间" },
        { name: "leftContent / centerContent / rightContent", kind: "插槽 (alias)", desc: "直接放入任意 QML 子控件作为左栏、中栏、右栏的业务界面" },
        { name: "CsTagFlow.tags", kind: "属性 (string[])", desc: "当前标签字符串数组，随容器宽度自动流式折行排布" },
        { name: "CsTagFlow.editable / selectable", kind: "属性 (bool)", desc: "是否显示删除 × 按钮、是否允许点击高亮选中某个标签" },
        { name: "CsTagFlow.addTag(text) / removeTag(i)", kind: "方法", desc: "动态追加新标签（自动去重）或按索引移除标签" },
        { name: "tagAdded / tagRemoved / tagClicked", kind: "信号", desc: "标签新增、删除、点击选中时触发的事件信号" }
    ]

    property var categories: [
        { key: "work",   title: "💼 工作笔记" },
        { key: "book",   title: "📚 读书摘抄" },
        { key: "travel", title: "🏕 旅行清单" }
    ]
    property string currentCategory: "work"
    property int currentNoteId: 101
    property int nextIdCounter: 107

    property var notesData: [
        { id: 101, cat: "work",   title: "周五团队周会待办纪要", time: "今天 10:20", content: "1. 梳理下周产品体验优化清单（共 6 项小改进）\n2. 下午三点与设计同学核对新版首页配色\n3. 周五下班前整理好本月阅读分享 PPT" },
        { id: 102, cat: "work",   title: "新同事入职欢迎指南草稿", time: "昨天 16:45", content: "欢迎加入团队！第一天可先领取办公笔记本与显示器，开通企业邮箱和网盘权限，中午 12:00 大家一起在二楼餐厅聚餐。" },
        { id: 103, cat: "book",   title: "《原子习惯》核心金句摘录", time: "05-12", content: "“每天进步 1%，一年后你会进步 37 倍。”\n养成好习惯的四个定律：让它显而易见、让它有吸引力、让它简便易行、让它令人愉悦。" },
        { id: 104, cat: "book",   title: "《苏东坡传》阅读感悟", time: "05-08", content: "竹杖芒鞋轻胜马，谁怕？一蓑烟雨任平生。\n在逆境中依然保持对美食、山水和朋友的热爱，是最难得的豁达。" },
        { id: 105, cat: "travel", title: "端午三天桂林阳朔出行清单", time: "05-15", content: "必备物品：身份证、充电宝、防晒帽、晴雨伞、舒适运动鞋。\n必打卡：遇龙河竹筏漂流、十里画廊骑行、桂林米粉老店。" },
        { id: 106, cat: "travel", title: "周末郊野公园草坪露营装备", time: "05-10", content: "天幕帐篷、折叠蛋卷桌、月亮椅×2、野餐垫、保温箱（冰镇气泡水+西瓜）、蓝牙小音箱。" }
    ]

    readonly property var filteredNotes: {
        const res = []
        for (let i = 0; i < notesData.length; ++i) {
            if (notesData[i].cat === currentCategory)
                res.push(notesData[i])
        }
        return res
    }

    function countForCategory(catKey) {
        let cnt = 0
        for (let i = 0; i < notesData.length; ++i) {
            if (notesData[i].cat === catKey)
                cnt++
        }
        return cnt
    }

    function findCurrentNote() {
        for (let i = 0; i < notesData.length; ++i) {
            if (notesData[i].id === currentNoteId)
                return notesData[i]
        }
        return null
    }

    function syncEditorFields() {
        const n = findCurrentNote()
        if (n) {
            if (noteTitleInput.text !== n.title)
                noteTitleInput.text = n.title
            if (noteContentInput.text !== n.content)
                noteContentInput.text = n.content
        } else {
            noteTitleInput.text = ""
            noteContentInput.text = ""
        }
    }

    function updateCurrentNote(newTitle, newContent) {
        const list = notesData.slice()
        for (let i = 0; i < list.length; ++i) {
            if (list[i].id === currentNoteId) {
                list[i] = {
                    id: list[i].id,
                    cat: list[i].cat,
                    title: newTitle,
                    time: "刚刚修改",
                    content: newContent
                }
                notesData = list
                return
            }
        }
    }

    function selectCategory(catKey) {
        currentCategory = catKey
        const sub = filteredNotes
        currentNoteId = sub.length > 0 ? sub[0].id : -1
        syncEditorFields()
    }

    function createNewNote() {
        const newId = nextIdCounter++
        const item = {
            id: newId,
            cat: currentCategory,
            title: "未命名随手记 #" + (notesData.length + 1),
            time: "刚刚新建",
            content: "在这里直接打字记录你的想法、清单或摘抄..."
        }
        const list = [item].concat(notesData)
        notesData = list
        currentNoteId = newId
        syncEditorFields()
        noteTitleInput.forceActiveFocus()
        noteTitleInput.selectAll()
        page.lastEvent = "已在当前分类新建笔记『" + item.title + "』，可直接在右栏修改标题与正文"
    }

    Component.onCompleted: syncEditorFields()

    ColumnLayout {
        anchors.fill: parent
        spacing: 10

        // ---------------- 顶部：分栏工作区快捷控制栏 ----------------
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Text {
                text: "《随手记三栏备忘录》："
                font.pixelSize: 13
                font.bold: true
                color: "#0f172a"
            }

            CheckBox {
                text: "折叠左栏"
                checked: workspace.leftCollapsed
                onToggled: {
                    workspace.leftCollapsed = checked
                    page.lastEvent = "设置 CsSplitWorkspace.leftCollapsed = " + checked
                }
            }

            CheckBox {
                text: "折叠右栏"
                enabled: workspace.threeColumns
                checked: workspace.rightCollapsed
                onToggled: {
                    workspace.rightCollapsed = checked
                    page.lastEvent = "设置 CsSplitWorkspace.rightCollapsed = " + checked
                }
            }

            CheckBox {
                text: "三栏模式（关闭则变双栏）"
                checked: workspace.threeColumns
                onToggled: {
                    workspace.threeColumns = checked
                    page.lastEvent = "切换三栏/双栏模式：threeColumns = " + checked
                }
            }

            Button {
                text: "↺ 重置分栏宽度比例"
                implicitHeight: 28
                onClicked: {
                    workspace.resetRatios()
                    page.lastEvent = "调用 CsSplitWorkspace.resetRatios() 恢复默认三栏比例"
                }
            }

            Item { Layout.fillWidth: true }

            Text {
                text: "↔ 拖动各栏之间的竖向分隔条可自由调宽"
                font.pixelSize: 12
                color: "#2563eb"
            }
        }

        // ---------------- 上半部分：CsSplitWorkspace 三栏备忘录 ----------------
        CsSplitWorkspace {
            id: workspace
            Layout.fillWidth: true
            Layout.fillHeight: true
            leftTitle: "📁 笔记分类"
            centerTitle: "📝 笔记列表"
            rightTitle: "✎ 实时编辑标题与正文"
            leftRatio: 0.20
            centerRatio: 0.30
            rightRatio: 0.50

            onPaneCollapsedChanged: (pane, collapsed) => {
                page.lastEvent = "信号 paneCollapsedChanged -> " + pane + " 栏折叠状态: " + collapsed
            }

            // 左栏：分类列表
            leftContent: ColumnLayout {
                anchors.fill: parent
                anchors.margins: 8
                spacing: 6

                Repeater {
                    model: page.categories
                    delegate: Rectangle {
                        required property var modelData
                        readonly property bool active: page.currentCategory === modelData.key
                        Layout.fillWidth: true
                        Layout.preferredHeight: 38
                        radius: 7
                        color: active ? "#eff6ff" : (catMouse.containsMouse ? "#f8fafc" : "transparent")
                        border.color: active ? "#93c5fd" : "transparent"

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 10
                            spacing: 6

                            Text {
                                Layout.fillWidth: true
                                text: modelData.title
                                font.pixelSize: 13
                                font.bold: active
                                color: active ? "#1d4ed8" : "#334155"
                                elide: Text.ElideRight
                            }

                            Rectangle {
                                Layout.preferredWidth: 22
                                Layout.preferredHeight: 18
                                radius: 9
                                color: active ? "#2563eb" : "#e2e8f0"
                                Text {
                                    anchors.centerIn: parent
                                    text: String(page.countForCategory(modelData.key))
                                    font.pixelSize: 11
                                    font.bold: true
                                    color: active ? "#ffffff" : "#475569"
                                }
                            }
                        }

                        MouseArea {
                            id: catMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                page.selectCategory(modelData.key)
                                page.lastEvent = "已切换到备忘录分类：" + modelData.title
                            }
                        }
                    }
                }

                Item { Layout.fillHeight: true }
            }

            // 中栏：当前分类下的笔记列表 + 新建按钮
            centerContent: ColumnLayout {
                anchors.fill: parent
                anchors.margins: 8
                spacing: 6

                Button {
                    Layout.fillWidth: true
                    implicitHeight: 32
                    highlighted: true
                    text: "+ 新建笔记"
                    onClicked: page.createNewNote()
                }

                ListView {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    spacing: 6
                    model: page.filteredNotes

                    delegate: Rectangle {
                        required property var modelData
                        readonly property bool selected: page.currentNoteId === modelData.id
                        width: ListView.view.width
                        height: 62
                        radius: 7
                        color: selected ? "#eff6ff" : (noteMouse.containsMouse ? "#f8fafc" : "#ffffff")
                        border.color: selected ? "#3b82f6" : "#e2e8f0"
                        border.width: selected ? 1.5 : 1

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 8
                            spacing: 3

                            RowLayout {
                                Layout.fillWidth: true
                                Text {
                                    Layout.fillWidth: true
                                    text: modelData.title || "（无标题笔记）"
                                    font.pixelSize: 13
                                    font.bold: true
                                    color: selected ? "#1e40af" : "#0f172a"
                                    elide: Text.ElideRight
                                }
                                Text {
                                    text: modelData.time
                                    font.pixelSize: 11
                                    color: "#94a3b8"
                                }
                            }

                            Text {
                                Layout.fillWidth: true
                                text: String(modelData.content || "").replace(/\n/g, " ")
                                font.pixelSize: 12
                                color: "#64748b"
                                elide: Text.ElideRight
                            }
                        }

                        MouseArea {
                            id: noteMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                page.currentNoteId = modelData.id
                                page.syncEditorFields()
                                page.lastEvent = "选中笔记『" + modelData.title + "』，可在右栏直接编辑"
                            }
                        }
                    }
                }
            }

            // 右栏：真实可编辑的标题 TextField + 正文 TextArea
            rightContent: ColumnLayout {
                anchors.fill: parent
                anchors.margins: 10
                spacing: 8

                TextField {
                    id: noteTitleInput
                    Layout.fillWidth: true
                    implicitHeight: 34
                    font.pixelSize: 14
                    font.bold: true
                    selectByMouse: true
                    placeholderText: "输入笔记标题..."
                    onTextEdited: {
                        page.updateCurrentNote(noteTitleInput.text, noteContentInput.text)
                        page.lastEvent = "实时修改笔记标题为：\"" + noteTitleInput.text + "\""
                    }
                }

                ScrollView {
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    TextArea {
                        id: noteContentInput
                        font.pixelSize: 13
                        selectByMouse: true
                        wrapMode: TextEdit.Wrap
                        placeholderText: "在这里输入笔记正文内容..."
                        onTextChanged: {
                            if (activeFocus) {
                                page.updateCurrentNote(noteTitleInput.text, noteContentInput.text)
                                page.lastEvent = "已实时更新笔记正文（当前共 " + noteContentInput.text.length + " 字）"
                            }
                        }
                    }
                }
            }
        }

        // ---------------- 下半部分：CsTagFlow 文章/兴趣标签管理 ----------------
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: tagPanelCol.implicitHeight + 22
            radius: 10
            color: "#f8fafc"
            border.color: "#e2e8f0"

            ColumnLayout {
                id: tagPanelCol
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 11
                spacing: 8

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Text {
                        text: "🏷 《文章/兴趣标签管理》："
                        font.pixelSize: 13
                        font.bold: true
                        color: "#0f172a"
                    }

                    TextField {
                        id: newTagField
                        Layout.preferredWidth: 210
                        implicitHeight: 30
                        text: "居家收纳"
                        placeholderText: "输入新标签（如周末露营）按回车"
                        selectByMouse: true
                        onAccepted: addTagBtn.clicked()
                    }

                    Button {
                        id: addTagBtn
                        text: "+ 添加标签"
                        highlighted: true
                        implicitHeight: 30
                        onClicked: {
                            if (tagFlow.addTag(newTagField.text)) {
                                newTagField.text = ""
                            } else {
                                page.lastEvent = "标签为空或已存在相同标签，请换一个名称试试"
                            }
                        }
                    }

                    CheckBox {
                        text: "允许删除 (×)"
                        checked: tagFlow.editable
                        onToggled: {
                            tagFlow.editable = checked
                            page.lastEvent = "设置 CsTagFlow.editable = " + checked
                        }
                    }

                    Item { Layout.fillWidth: true }

                    Text {
                        text: tagFlow.selectedTag !== ""
                              ? ("当前筛选标签：#" + tagFlow.selectedTag)
                              : ("共 " + tagFlow.tags.length + " 个标签（点击标签可选中，点 × 删除）")
                        font.pixelSize: 12
                        color: "#475569"
                    }
                }

                CsTagFlow {
                    id: tagFlow
                    Layout.fillWidth: true
                    tags: ["工作复盘", "周末露营", "摄影技巧", "读书摘抄", "美食探店", "旅行攻略", "效率工具", "每日运动"]

                    onTagAdded: (tag) => {
                        page.lastEvent = "信号 CsTagFlow.tagAdded -> 已添加新标签『" + tag + "』"
                    }
                    onTagRemoved: (tag, idx) => {
                        page.lastEvent = "信号 CsTagFlow.tagRemoved -> 已移除第 " + (idx + 1) + " 个标签『" + tag + "』"
                    }
                    onTagClicked: (tag, idx) => {
                        page.lastEvent = "信号 CsTagFlow.tagClicked -> 点击了标签『" + tag + "』"
                    }
                }
            }
        }
    }
}
