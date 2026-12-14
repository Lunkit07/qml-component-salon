import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import FluentUI

// ============================================================================
// FluWorkspaceNav —— 基于 FluentUI 封装的多标签便签工作区 + 云盘路径面包屑导航（模块：SalonFluent）
// 其他项目用法：import SalonFluent
//
// 特点：上半区为支持点 + 新建、点 × 关闭、左右拖拽排序的多标签便签本（每页内嵌可编辑 FluMultilineTextBox）；
//       下半区为支持点击任意层级回退与进入子目录的个人云盘 FluBreadcrumbBar 面包屑路径栏。
//       注意：已针对 FluTabView 默认 anchors.fill: parent 做好独立容器隔离，杜绝布局塌陷与警告。
// ============================================================================
Item {
    id: root

    implicitWidth: 760
    implicitHeight: 380

    property var initialNotes: [
        { title: "今日工作清单", content: "1. 上午 10:00 评审新版通讯录交互稿\n2. 中午帮行政确认下午茶点心清单\n3. 下班前整理本周项目周报并发邮件" },
        { title: "周末采购备忘", content: "• 超市必买：鲜牛奶 2 盒、全麦吐司、草莓、手冲咖啡豆\n• 顺路取干洗店外套" },
        { title: "读书摘抄笔记", content: "“把复杂留给底层封装，把直觉与简单留给每一位日常使用者。” —— 产品设计随笔" }
    ]

    property var folderSegments: ["我的云盘", "2026旅行相册", "云南大理", "洱海精选"]
    property string separator: ">"

    readonly property string currentPathText: folderSegments.join(" " + separator + " ")
    readonly property int folderDepth: folderSegments.length

    signal noteTabAdded(string tabTitle)
    signal noteTextEdited(string tabTitle, string newLengthInfo)
    signal folderNavigated(string fullPath, int depth)

    property int _tabSeq: 3

    Component.onCompleted: {
        _initTabs()
        _syncBreadcrumbs()
    }

    function _initTabs() {
        const list = []
        const src = initialNotes || []
        for (let i = 0; i < src.length; ++i) {
            const item = src[i]
            list.push(tabView.createTab("", String(item.title || ("便签 " + (i + 1))), comNoteEditor, {
                tabTitle: String(item.title || ("便签 " + (i + 1))),
                initialText: String(item.content || "")
            }))
        }
        tabView.setTabList(list)
        _tabSeq = list.length
    }

    function addNoteTab(title, content) {
        _tabSeq += 1
        const t = String(title || "").trim() || ("新建便签 " + _tabSeq)
        const c = content !== undefined
                  ? String(content)
                  : ("这是第 " + _tabSeq + " 页随手便签，可在此直接打字记录灵感或会议纪要…")
        tabView.appendTab("", t, comNoteEditor, {
            tabTitle: t,
            initialText: c
        })
        noteTabAdded(t)
    }

    function tabCount() {
        return tabView.count()
    }

    function _syncBreadcrumbs() {
        const arr = []
        for (let i = 0; i < folderSegments.length; ++i) {
            arr.push({
                title: String(folderSegments[i]),
                levelIndex: i
            })
        }
        breadcrumbBar.items = arr
    }

    function enterFolder(folderName) {
        const name = String(folderName || "").trim()
        if (name === "")
            return
        const next = folderSegments.concat([name])
        folderSegments = next
        _syncBreadcrumbs()
        folderNavigated(currentPathText, folderSegments.length)
    }

    function navigateToLevel(levelIndex) {
        if (levelIndex < 0 || levelIndex >= folderSegments.length)
            return
        folderSegments = folderSegments.slice(0, levelIndex + 1)
        _syncBreadcrumbs()
        folderNavigated(currentPathText, folderSegments.length)
    }

    function resetFolders() {
        folderSegments = ["我的云盘", "2026旅行相册", "云南大理", "洱海精选"]
        _syncBreadcrumbs()
        folderNavigated(currentPathText, folderSegments.length)
    }

    function _previewFilesForCurrentFolder() {
        const cur = folderSegments.length > 0 ? folderSegments[folderSegments.length - 1] : "我的云盘"
        if (cur.indexOf("洱海") >= 0)
            return ["📷 双廊日落全景.jpg", "📷 海舌公园骑行.jpg", "🎬 苍山云海延时.mp4", "📝 大理美食攻略.txt"]
        if (cur.indexOf("大理") >= 0)
            return ["📁 洱海精选", "📁 大理古城夜景", "📷 喜洲麦田合影.jpg"]
        if (cur.indexOf("相册") >= 0)
            return ["📁 云南大理", "📁 川西自驾", "📁 杭州西湖春游"]
        if (cur === "我的云盘")
            return ["📁 2026旅行相册", "📁 家庭账单备份", "📁 常用办公模板"]
        return ["📷 新增照片_01.jpg", "📄 文件夹说明.docx"]
    }

    Component {
        id: comNoteEditor
        Rectangle {
            readonly property string noteTitle: (argument && argument.tabTitle) ? String(argument.tabTitle) : "随手便签"
            readonly property string initContent: (argument && argument.initialText) ? String(argument.initialText) : ""

            color: FluTheme.dark ? "#18181b" : "#ffffff"
            border.color: FluTheme.dark ? "#3f3f46" : "#e2e8f0"
            radius: 6

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 10
                spacing: 6

                RowLayout {
                    Layout.fillWidth: true
                    FluText {
                        text: "📝 正在编辑：《" + noteTitle + "》"
                        font.bold: true
                        font.pixelSize: 12
                        color: FluTheme.primaryColor
                    }
                    Item { Layout.fillWidth: true }
                    FluText {
                        text: "字数：" + editorArea.text.length + " 字（支持拖拽上方标签改变顺序）"
                        font.pixelSize: 11
                        color: FluTheme.dark ? "#a1a1aa" : "#64748b"
                    }
                }

                FluMultilineTextBox {
                    id: editorArea
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    text: initContent
                    placeholderText: "在此直接输入便签备忘内容…"
                    onTextChanged: {
                        root.noteTextEdited(noteTitle, editorArea.text.length + " 字")
                    }
                }
            }
        }
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 10

        // ---------------- 上半区：浏览器式动态多标签便签本（严格包裹在独立定高/伸展 Item 容器中） ----------------
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: 175
            radius: 8
            color: FluTheme.dark ? "#202024" : "#f8fafc"
            border.color: FluTheme.dark ? "#3f3f46" : "#e2e8f0"

            Item {
                anchors.fill: parent
                anchors.margins: 8

                // FluTabView 内部默认设置了 anchors.fill: parent，放置在此独立父 Item 中完美贴合且零警告
                FluTabView {
                    id: tabView
                    tabWidthBehavior: FluTabViewType.Equal
                    closeButtonVisibility: FluTabViewType.Always
                    addButtonVisibility: true
                    onNewPressed: {
                        root.addNoteTab("", undefined)
                    }
                }
            }
        }

        // ---------------- 下半区：个人云盘文件夹面包屑导航栏 + 当前目录文件预览 ----------------
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 112
            radius: 8
            color: FluTheme.dark ? "#202024" : "#f8fafc"
            border.color: FluTheme.dark ? "#3f3f46" : "#e2e8f0"

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 10
                spacing: 8

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Rectangle {
                        width: 26; height: 26; radius: 6
                        color: Qt.rgba(FluTheme.primaryColor.r, FluTheme.primaryColor.g, FluTheme.primaryColor.b, 0.14)
                        FluIcon {
                            anchors.centerIn: parent
                            iconSource: FluentIcons.FolderOpen
                            iconSize: 14
                            iconColor: FluTheme.primaryColor
                        }
                    }

                    FluBreadcrumbBar {
                        id: breadcrumbBar
                        Layout.fillWidth: true
                        separator: root.separator
                        textSize: 14
                        spacing: 6
                        onClickItem: (model) => {
                            root.navigateToLevel(model.levelIndex)
                        }
                    }

                    FluText {
                        text: "点击路径任意一级直接跳转回退"
                        font.pixelSize: 11
                        color: FluTheme.dark ? "#a1a1aa" : "#64748b"
                    }
                }

                Rectangle { Layout.fillWidth: true; height: 1; color: FluTheme.dark ? "#3f3f46" : "#e2e8f0" }

                // 当前文件夹内的通俗文件胶囊预览
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    FluText {
                        text: "当前目录内容："
                        font.pixelSize: 12
                        color: FluTheme.dark ? "#a1a1aa" : "#64748b"
                    }

                    Repeater {
                        model: root._previewFilesForCurrentFolder()
                        delegate: Rectangle {
                            required property string modelData
                            height: 26
                            width: fileChipTxt.implicitWidth + 18
                            radius: 6
                            color: FluTheme.dark ? "#27272a" : "#ffffff"
                            border.color: FluTheme.dark ? "#3f3f46" : "#cbd5e1"

                            FluText {
                                id: fileChipTxt
                                anchors.centerIn: parent
                                text: modelData
                                font.pixelSize: 12
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: modelData.indexOf("📁 ") === 0 ? Qt.PointingHandCursor : Qt.ArrowCursor
                                onClicked: {
                                    if (modelData.indexOf("📁 ") === 0) {
                                        root.enterFolder(modelData.slice(3).trim())
                                    }
                                }
                            }
                        }
                    }

                    Item { Layout.fillWidth: true }
                }
            }
        }
    }
}
