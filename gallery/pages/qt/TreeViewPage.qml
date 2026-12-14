import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import SalonQt
import "../.."

// CsTreeView 交互演示与说明页：《阳光科技公司部门架构》与《我的电脑工作文件夹》
ControlShowcase {
    id: page
    controlName: "CsTreeView"
    moduleUri: "SalonQt"
    brief: "纯 QML 多级树形组件：支持父子三态复选框双向联动、新增子项、重命名、删除节点、搜索过滤与一键展开折叠"
    demoHeight: 490

    guidePoints: [
        "【父子三态复选联动】勾选任意部门或文件夹，其下属所有员工/文档会自动全选；如果只勾选部分成员，上级部门自动显示『−』半选状态，右侧实时列出所有已勾选名单。",
        "【动态增删改节点】点击左侧任意节点后，在右侧操作卡片输入名称即可『+ 给选中项添加子项』、『✎ 重命名选中项』或『🗑 删除选中项』，树结构实时更新。",
        "【两套日常场景切换】顶部可一键切换『① 阳光科技公司部门架构』与『② 我的电脑工作文件夹』，还支持搜索框实时定位节点、全部展开/折叠及层级连接线开关。"
    ]

    codeExample: `import QtQuick
import SalonQt   // 若单文件复制 CsTreeView.qml 到同目录，删掉本行即可

CsTreeView {
    id: orgTree
    width: 680; height: 420   // 若作为子组件铺满父容器，可改为 anchors.fill: parent
    checkable: true
    showLines: true

    treeData: [
        {
            title: "阳光科技总公司", icon: "🏢", expanded: true,
            children: [
                {
                    title: "研发中心", icon: "💻", expanded: true,
                    children: [
                        { title: "陈晓明", icon: "👤", checked: true },
                        { title: "林婷婷", icon: "👤", checked: false }
                    ]
                },
                { title: "行政人事部", icon: "🤝", children: [{ title: "郑雅文", icon: "👤" }] }
            ]
        }
    ]

    onNodeClicked: (node) => console.log("当前点击路径:", node.path)
    onCheckedChanged: (checkedList) => console.log("已勾选成员:", checkedList.join("、"))
}`

    apiList: [
        { name: "treeData", kind: "属性 (array)", desc: "多级嵌套 JSON 数组：[{ title, icon, expanded, checked, children: [...] }]" },
        { name: "checkable / showLines", kind: "属性 (bool)", desc: "checkable 控制是否显示三态复选框；showLines 控制是否绘制层级辅助线" },
        { name: "filterKeyword", kind: "属性 (string)", desc: "节点过滤关键字，自动保留匹配节点及其上级父路径并自动展开" },
        { name: "selectedNodeInfo", kind: "只读属性 (object)", desc: "当前选中节点详情：{ id, title, path, depth, hasChildren, checkState }" },
        { name: "checkedLeafTitles", kind: "只读属性 (array)", desc: "当前所有已勾选的末端叶子节点（具体员工或文档）名称数组" },
        { name: "loadTree(data)", kind: "方法", desc: "重新加载一套新的层级树数据并自动初始化三态勾选状态" },
        { name: "addChildToSelected(title)", kind: "方法", desc: "向当前选中节点下新增一个子节点并自动展开，触发 treeChanged('add')" },
        { name: "renameSelected(newTitle)", kind: "方法", desc: "修改当前选中节点的名称，触发 treeChanged('rename')" },
        { name: "removeSelected()", kind: "方法", desc: "删除当前选中节点及其子项并重算父级勾选态，触发 treeChanged('remove')" },
        { name: "expandAll() / collapseAll()", kind: "方法", desc: "一键展开或折叠所有带子节点的分支" },
        { name: "nodeClicked / checkedChanged", kind: "信号", desc: "点击节点或复选框状态变化时触发，实时回传节点路径或已选清单" }
    ]

    property int currentPreset: 0

    readonly property var companyTree: [
        {
            title: "阳光科技总公司", icon: "🏢", expanded: true,
            children: [
                {
                    title: "研发中心", icon: "💻", expanded: true,
                    children: [
                        {
                            title: "前端组", icon: "🌐", expanded: true,
                            children: [
                                { title: "陈晓明（前端组长）", icon: "👤", checked: true },
                                { title: "林婷婷（Web开发）", icon: "👤", checked: true },
                                { title: "赵子轩（小程序开发）", icon: "👤", checked: false }
                            ]
                        },
                        {
                            title: "客户端组", icon: "🖥", expanded: true,
                            children: [
                                { title: "张伟（Qt主程）", icon: "👤", checked: true },
                                { title: "刘思远（桌面端开发）", icon: "👤", checked: false },
                                { title: "黄志强（性能优化）", icon: "👤", checked: false }
                            ]
                        }
                    ]
                },
                {
                    title: "产品设计部", icon: "🎨", expanded: true,
                    children: [
                        {
                            title: "产品组", icon: "📋", expanded: false,
                            children: [
                                { title: "王芳（产品总监）", icon: "👤", checked: false },
                                { title: "周浩然（产品经理）", icon: "👤", checked: false }
                            ]
                        },
                        {
                            title: "UI组", icon: "✨", expanded: true,
                            children: [
                                { title: "孙雨晴（资深UI设计）", icon: "👤", checked: true },
                                { title: "吴佳怡（插画动效师）", icon: "👤", checked: false }
                            ]
                        }
                    ]
                },
                {
                    title: "行政人事部", icon: "🤝", expanded: false,
                    children: [
                        { title: "郑雅文（人事主管）", icon: "👤", checked: false },
                        { title: "何俊杰（行政专员）", icon: "👤", checked: false }
                    ]
                }
            ]
        }
    ]

    readonly property var folderTree: [
        {
            title: "工作资料盘 (D:)", icon: "💾", expanded: true,
            children: [
                {
                    title: "年度计划", icon: "📂", expanded: true,
                    children: [
                        { title: "2026上半年工作目标.docx", icon: "📘", checked: true },
                        { title: "部门采购预算汇总表.xlsx", icon: "📗", checked: true }
                    ]
                },
                {
                    title: "客户合同", icon: "📂", expanded: true,
                    children: [
                        { title: "阳光超市年度供货协议.pdf", icon: "📕", checked: true },
                        { title: "星辰书店合作续约合同.pdf", icon: "📕", checked: false }
                    ]
                },
                {
                    title: "会议记录", icon: "📂", expanded: true,
                    children: [
                        { title: "周一部门晨会纪要.md", icon: "📝", checked: false },
                        { title: "新版本产品评审待办.md", icon: "📝", checked: false }
                    ]
                },
                {
                    title: "设计插画", icon: "📂", expanded: false,
                    children: [
                        { title: "春季活动海报主视觉.png", icon: "🖼", checked: false },
                        { title: "公众号推文封面配图.png", icon: "🖼", checked: false }
                    ]
                }
            ]
        }
    ]

    ColumnLayout {
        anchors.fill: parent
        spacing: 8

        // ---------------- 1. 顶部工具栏：切换示例数据、搜索、展开折叠、外观开关 ----------------
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 42
            radius: 6
            color: "#f8fafc"
            border.color: "#e2e8f0"

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 10
                anchors.rightMargin: 10
                spacing: 8

                Button {
                    text: "① 阳光科技公司部门架构"
                    highlighted: page.currentPreset === 0
                    implicitHeight: 28
                    onClicked: {
                        page.currentPreset = 0
                        treeSearch.text = ""
                        demoTree.loadTree(page.companyTree)
                        newNodeField.text = "胡一凡（新入职）"
                        page.lastEvent = "已切换到《阳光科技公司部门架构》树形数据"
                    }
                }

                Button {
                    text: "② 我的电脑工作文件夹"
                    highlighted: page.currentPreset === 1
                    implicitHeight: 28
                    onClicked: {
                        page.currentPreset = 1
                        treeSearch.text = ""
                        demoTree.loadTree(page.folderTree)
                        newNodeField.text = "项目总结汇报.pptx"
                        page.lastEvent = "已切换到《我的电脑工作文件夹》树形数据"
                    }
                }

                Rectangle { width: 1; height: 20; color: "#cbd5e1" }

                TextField {
                    id: treeSearch
                    Layout.preferredWidth: 180
                    implicitHeight: 28
                    placeholderText: "🔍 搜索部门 / 姓名 / 文件..."
                    font.pixelSize: 12
                    onTextChanged: {
                        demoTree.filterKeyword = text
                        page.lastEvent = text.length > 0 ? "正在过滤包含「" + text + "」的树节点" : "已恢复显示完整树结构"
                    }
                }

                Button {
                    text: "全部展开"
                    implicitHeight: 28
                    onClicked: demoTree.expandAll()
                }

                Button {
                    text: "全部折叠"
                    implicitHeight: 28
                    onClicked: demoTree.collapseAll()
                }

                Item { Layout.fillWidth: true }

                CheckBox {
                    text: "三态复选框"
                    checked: demoTree.checkable
                    onToggled: {
                        demoTree.checkable = checked
                        page.lastEvent = "设置 checkable = " + checked
                    }
                }

                CheckBox {
                    text: "连接线"
                    checked: demoTree.showLines
                    onToggled: {
                        demoTree.showLines = checked
                        page.lastEvent = "设置 showLines = " + checked
                    }
                }
            }
        }

        // ---------------- 2. 主体左右分栏：左侧 CsTreeView + 右侧操作与勾选汇总面板 ----------------
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 12

            CsTreeView {
                id: demoTree
                Layout.fillWidth: true
                Layout.fillHeight: true
                treeData: page.companyTree

                onNodeClicked: (node) => {
                    renameField.text = node.title
                    page.lastEvent = "信号 nodeClicked -> 选中路径：「" + node.path + "」"
                }

                onCheckedChanged: (checkedList) => {
                    page.lastEvent = "信号 checkedChanged -> 当前共勾选 " + checkedList.length + " 项"
                                     + (checkedList.length > 0 ? "：" + checkedList.slice(0, 4).join("、") : "")
                }

                onTreeChanged: (action) => {
                    const map = { add: "新增子节点", rename: "重命名节点", remove: "删除节点", expandAll: "全部展开", collapseAll: "全部折叠" }
                    page.lastEvent = "信号 treeChanged('" + action + "') -> 已执行" + (map[action] || action)
                }
            }

            // 右侧：当前选中路径 + 节点增删改 + 已勾选清单卡片
            ColumnLayout {
                Layout.preferredWidth: 350
                Layout.fillHeight: true
                spacing: 10

                // 卡片 A：选中节点路径与增删改操作
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: editCol.implicitHeight + 24
                    radius: 8
                    color: "#ffffff"
                    border.color: "#e2e8f0"

                    ColumnLayout {
                        id: editCol
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 8

                        Text {
                            text: "📍 当前选中节点路径"
                            font.pixelSize: 13
                            font.bold: true
                            color: "#0f172a"
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: pathLbl.implicitHeight + 14
                            radius: 6
                            color: "#eff6ff"
                            border.color: "#bfdbfe"

                            Text {
                                id: pathLbl
                                anchors.fill: parent
                                anchors.margins: 7
                                text: demoTree.selectedNodeInfo ? demoTree.selectedNodeInfo.path : "请先点击左侧任意节点"
                                font.pixelSize: 12
                                font.bold: true
                                color: "#1d4ed8"
                                wrapMode: Text.Wrap
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 6

                            TextField {
                                id: newNodeField
                                Layout.fillWidth: true
                                implicitHeight: 30
                                placeholderText: "输入新成员或子文件夹名"
                                text: "胡一凡（新入职）"
                                font.pixelSize: 12
                                onAccepted: demoTree.addChildToSelected(text)
                            }

                            Button {
                                text: "+ 给选中项添加子项"
                                highlighted: true
                                implicitHeight: 30
                                onClicked: {
                                    if (!demoTree.addChildToSelected(newNodeField.text))
                                        page.lastEvent = "请输入要添加的子项名称"
                                }
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 6

                            TextField {
                                id: renameField
                                Layout.fillWidth: true
                                implicitHeight: 30
                                placeholderText: "输入新名称后点击重命名"
                                text: demoTree.selectedNodeInfo ? demoTree.selectedNodeInfo.title : ""
                                font.pixelSize: 12
                                onAccepted: demoTree.renameSelected(text)
                            }

                            Button {
                                text: "✎ 重命名选中项"
                                implicitHeight: 30
                                onClicked: {
                                    if (!demoTree.renameSelected(renameField.text))
                                        page.lastEvent = "请先选中一个节点并填写新名称"
                                }
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            Button {
                                Layout.fillWidth: true
                                text: "🗑 删除选中项"
                                implicitHeight: 30
                                onClicked: demoTree.removeSelected()
                            }

                            Button {
                                text: "全选"
                                implicitHeight: 30
                                onClicked: demoTree.setAllChecked(true)
                            }

                            Button {
                                text: "清空勾选"
                                implicitHeight: 30
                                onClicked: demoTree.setAllChecked(false)
                            }
                        }
                    }
                }

                // 卡片 B：实时已勾选末端成员 / 文件清单
                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: 8
                    color: "#ffffff"
                    border.color: "#e2e8f0"
                    clip: true

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 8

                        RowLayout {
                            Layout.fillWidth: true

                            Text {
                                text: page.currentPreset === 0 ? "✅ 已勾选的员工名单" : "✅ 已勾选的文档清单"
                                font.pixelSize: 13
                                font.bold: true
                                color: "#0f172a"
                            }

                            Item { Layout.fillWidth: true }

                            Rectangle {
                                Layout.preferredHeight: 20
                                Layout.preferredWidth: badgeTxt.implicitWidth + 14
                                radius: 10
                                color: "#dcfce7"

                                Text {
                                    id: badgeTxt
                                    anchors.centerIn: parent
                                    text: "共 " + demoTree.checkedLeafTitles.length + " 项"
                                    font.pixelSize: 11
                                    font.bold: true
                                    color: "#15803d"
                                }
                            }
                        }

                        ScrollView {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            clip: true

                            Flow {
                                width: 318
                                spacing: 6

                                Repeater {
                                    model: demoTree.checkedLeafTitles
                                    delegate: Rectangle {
                                        required property int index
                                        required property string modelData
                                        width: Math.min(314, chipLbl.implicitWidth + 18)
                                        height: 26
                                        radius: 13
                                        color: "#f0fdf4"
                                        border.color: "#86efac"

                                        Text {
                                            id: chipLbl
                                            anchors.centerIn: parent
                                            width: Math.min(296, implicitWidth)
                                            text: modelData
                                            font.pixelSize: 12
                                            color: "#166534"
                                            elide: Text.ElideRight
                                        }
                                    }
                                }
                            }
                        }

                        Text {
                            visible: demoTree.checkedLeafTitles.length === 0
                            text: "暂未勾选任何项目，请点击左侧树节点的复选框体验级联选择"
                            font.pixelSize: 12
                            color: "#94a3b8"
                            wrapMode: Text.Wrap
                            Layout.fillWidth: true
                        }
                    }
                }
            }
        }
    }
}
