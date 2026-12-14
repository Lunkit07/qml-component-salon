import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import FluentUI
import SalonFluent
import "../.."

// FluOrgTree 交互演示与说明页（通过 import SalonFluent 引入控件）
ControlShowcase {
    id: page
    controlName: "FluOrgTree"
    moduleUri: "SalonFluent"
    brief: "基于 FluentUI 封装的多列树形表格控件：传入层级数组即可支持父子级联勾选、动态新增节点、连接线与展开折叠"
    demoHeight: 480
    darkMode: FluTheme.dark

    guidePoints: [
        "【父子级联勾选收件人】勾选任意部门（如『研发部』）会自动全选该部门所有成员；也可单独勾选跨部门同事，右侧实时汇总会议通知收件人名单。",
        "【动态添加部门与员工】在顶部输入部门名（已有部门直接归入，新部门名会自动创建新部门）和员工姓名，点击『+ 添加成员到通讯录』即可立即入树并默认勾选。",
        "【展开折叠与连接线】点击『全部展开 / 全部折叠』一键控制树层级，切换『显示连接线』开关可实时对比带树状引导线与极简无线的视觉效果。"
    ]

    codeExample: `import QtQuick
import SalonFluent   // 前置条件：CMake 链接 SalonFluentplugin，main.cpp 使用 QApplication + Basic 风格

FluOrgTree {
    id: orgTree
    width: 760; height: 380   // 若作为子组件铺满父容器，可改为 anchors.fill: parent
    checkable: true
    showLine: true

    // 传入直观的 { title, key, role, contact, checked, children } 层级数组即可渲染
    treeData: [
        {
            title: "公司总部", key: "hq", role: "集团总部", contact: "总机 8000",
            children: [
                {
                    title: "研发部", key: "rd",
                    children: [
                        { title: "张伟", key: "u1", role: "前端工程师", contact: "分机 8101", checked: true },
                        { title: "李娜", key: "u2", role: "后端工程师", contact: "分机 8102", checked: true }
                    ]
                }
            ]
        }
    ]

    // 动态添加成员（若部门不存在会自动创建）：orgTree.addRootChild("法务部", "林涛")
    onCheckedSelectionChanged: (names) => console.log("已选收件人：", names.join("、"))
}`

    apiList: [
        { name: "treeData", kind: "属性 (array)", desc: "简洁层级节点数组：{ title, key, role?, contact?, checked?, children?: [...] }" },
        { name: "checkable / showLine", kind: "属性 (bool)", desc: "是否开启父子级联复选框 / 是否绘制树层级引导连接线" },
        { name: "checkedTitles / checkedCount", kind: "只读属性", desc: "当前所有已勾选的成员姓名数组及人数，可直接用于 UI 绑定" },
        { name: "currentNode", kind: "只读属性 (object)", desc: "当前点击选中的节点详情（含 title、role、contact、isDept）" },
        { name: "expandAll() / collapseAll()", kind: "方法", desc: "一键展开所有层级 / 一键折叠到顶层节点" },
        { name: "getCheckedTitles()", kind: "方法", desc: "返回当前已勾选的全部成员姓名字符串数组" },
        { name: "addRootChild(dept, member)", kind: "方法", desc: "向指定部门添加新成员（若部门名尚不存在，会自动新建该部门）" },
        { name: "nodeClicked / checkedSelectionChanged", kind: "信号", desc: "点击节点或勾选状态改变时触发，携带节点对象或已选名单" }
    ]

    readonly property var defaultOrgData: [
        {
            title: "公司总部",
            key: "hq",
            role: "总公司 (4个部门)",
            contact: "总机 010-8888",
            children: [
                {
                    title: "研发部",
                    key: "dept_rd",
                    role: "下辖 3 人",
                    contact: "3层 A区",
                    children: [
                        { title: "张伟", key: "emp_zw", role: "客户端架构师", contact: "分机 8101", checked: true },
                        { title: "李娜", key: "emp_ln", role: "后端开发主管", contact: "分机 8102", checked: true },
                        { title: "王强", key: "emp_wq", role: "测试工程师",   contact: "分机 8103", checked: false }
                    ]
                },
                {
                    title: "产品设计部",
                    key: "dept_pd",
                    role: "下辖 2 人",
                    contact: "3层 B区",
                    children: [
                        { title: "陈静", key: "emp_cj", role: "高级产品经理", contact: "分机 8201", checked: true },
                        { title: "刘洋", key: "emp_ly", role: "UI/UX 设计师", contact: "分机 8202", checked: false }
                    ]
                },
                {
                    title: "市场部",
                    key: "dept_mk",
                    role: "下辖 2 人",
                    contact: "2层 C区",
                    children: [
                        { title: "赵敏", key: "emp_zm", role: "品牌策划经理", contact: "分机 8301", checked: false },
                        { title: "孙磊", key: "emp_sl", role: "渠道商务专员", contact: "分机 8302", checked: false }
                    ]
                },
                {
                    title: "人事行政部",
                    key: "dept_hr",
                    role: "下辖 2 人",
                    contact: "1层 综合区",
                    children: [
                        { title: "周婷", key: "emp_zt", role: "HRBP 招聘主管", contact: "分机 8401", checked: true },
                        { title: "吴越", key: "emp_wy", role: "行政会务专员", contact: "分机 8402", checked: false }
                    ]
                }
            ]
        }
    ]

    ColumnLayout {
        anchors.fill: parent
        spacing: 10

        // ---------------- 1. 顶部操作栏：添加新部门/新成员 + 展开折叠 + 连接线开关 ----------------
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            FluTextBox {
                id: deptInput
                Layout.preferredWidth: 125
                placeholderText: "部门名称"
                text: "财务部"
            }
            FluTextBox {
                id: memberInput
                Layout.preferredWidth: 110
                placeholderText: "员工姓名"
                text: "郑晓涵"
            }
            FluFilledButton {
                text: "+ 添加成员到通讯录"
                onClicked: {
                    orgTree.addRootChild(deptInput.text, memberInput.text)
                }
            }

            Rectangle { width: 1; height: 22; color: FluTheme.dark ? "#3f3f46" : "#cbd5e1" }

            FluButton {
                text: "全部展开"
                onClicked: {
                    orgTree.expandAll()
                    page.lastEvent = "调用 expandAll() -> 已展开全部部门节点"
                }
            }
            FluButton {
                text: "全部折叠"
                onClicked: {
                    orgTree.collapseAll()
                    page.lastEvent = "调用 collapseAll() -> 已折叠至顶层总部节点"
                }
            }
            FluButton {
                text: "全选人员"
                onClicked: {
                    orgTree.setAllChecked(true)
                    page.lastEvent = "已全选公司通讯录全部成员（共 " + orgTree.checkedCount + " 人）"
                }
            }
            FluButton {
                text: "清空勾选"
                onClicked: {
                    orgTree.setAllChecked(false)
                    page.lastEvent = "已清空全部会议通知收件人勾选"
                }
            }

            Item { Layout.fillWidth: true }

            FluToggleSwitch {
                id: lineSwitch
                checked: true
                text: "显示连接线"
                onClicked: page.lastEvent = "属性 showLine 切换为 " + checked
            }
        }

        // ---------------- 2. 主体左右分栏：左侧 FluOrgTree + 右侧实时状态摘要卡片 ----------------
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 12

            FluOrgTree {
                id: orgTree
                Layout.fillWidth: true
                Layout.fillHeight: true
                showLine: lineSwitch.checked
                checkable: true
                treeData: page.defaultOrgData

                onNodeClicked: (nodeData) => {
                    page.lastEvent = "信号 nodeClicked -> 点击了" + (nodeData.isDept ? "部门【" : "员工【")
                                     + nodeData.title + "】（" + nodeData.role + "，" + nodeData.contact + "）"
                }
                onCheckedSelectionChanged: (titles) => {
                    page.lastEvent = "信号 checkedSelectionChanged -> 已选收件人 " + titles.length
                                     + " 人：" + (titles.length > 0 ? titles.join("、") : "（暂无）")
                }
                onMemberAdded: (deptTitle, memberTitle) => {
                    page.lastEvent = "信号 memberAdded -> 已将『" + memberTitle + "』添加到『" + deptTitle + "』并自动勾选"
                }
            }

            // 右侧：当前点击人员卡片 + 已勾选会议通知收件人名单卡片
            ColumnLayout {
                Layout.preferredWidth: 300
                Layout.maximumWidth: 320
                Layout.fillHeight: true
                spacing: 10

                // 卡片 A：当前点击节点详情
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 146
                    radius: 8
                    color: FluTheme.dark ? "#202024" : "#f8fafc"
                    border.color: FluTheme.dark ? "#3f3f46" : "#e2e8f0"

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 6

                        RowLayout {
                            Layout.fillWidth: true
                            FluIcon {
                                iconSource: (orgTree.currentNode && orgTree.currentNode.isDept) ? FluentIcons.People : FluentIcons.Contact
                                iconSize: 18
                                iconColor: FluTheme.primaryColor
                            }
                            FluText {
                                text: "当前点击人员 / 部门信息"
                                font.bold: true
                                font.pixelSize: 13
                            }
                        }

                        Rectangle { Layout.fillWidth: true; height: 1; color: FluTheme.dark ? "#3f3f46" : "#e2e8f0" }

                        FluText {
                            Layout.fillWidth: true
                            text: orgTree.currentNode
                                  ? ("名称：" + orgTree.currentNode.title + (orgTree.currentNode.isDept ? "（组织节点）" : "（员工）"))
                                  : "请在左侧通讯录树中点击任意员工或部门"
                            font.bold: orgTree.currentNode !== null
                            color: orgTree.currentNode ? (FluTheme.dark ? "#f4f4f5" : "#0f172a") : (FluTheme.dark ? "#a1a1aa" : "#64748b")
                            elide: Text.ElideRight
                        }
                        FluText {
                            visible: orgTree.currentNode !== null
                            text: orgTree.currentNode ? ("岗位 / 规模：" + orgTree.currentNode.role) : ""
                            font.pixelSize: 12
                            color: FluTheme.dark ? "#d4d4d8" : "#475569"
                        }
                        FluText {
                            visible: orgTree.currentNode !== null
                            text: orgTree.currentNode ? ("办公联络：" + orgTree.currentNode.contact) : ""
                            font.pixelSize: 12
                            color: FluTheme.dark ? "#d4d4d8" : "#475569"
                        }
                        Item { Layout.fillHeight: true }
                    }
                }

                // 卡片 B：已勾选的会议通知收件人名单
                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: 8
                    color: FluTheme.dark ? "#202024" : "#f8fafc"
                    border.color: FluTheme.dark ? "#3f3f46" : "#e2e8f0"

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 8

                        RowLayout {
                            Layout.fillWidth: true
                            FluIcon {
                                iconSource: FluentIcons.Mail
                                iconSize: 17
                                iconColor: "#16a34a"
                            }
                            FluText {
                                Layout.fillWidth: true
                                text: "已勾选的会议通知收件人（" + orgTree.checkedCount + " 人）"
                                font.bold: true
                                font.pixelSize: 13
                            }
                        }

                        Rectangle { Layout.fillWidth: true; height: 1; color: FluTheme.dark ? "#3f3f46" : "#e2e8f0" }

                        Flickable {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            contentWidth: width
                            contentHeight: tagFlow.implicitHeight
                            clip: true

                            Flow {
                                id: tagFlow
                                width: parent.width
                                spacing: 6

                                Repeater {
                                    model: orgTree.checkedTitles
                                    delegate: Rectangle {
                                        required property string modelData
                                        width: chipTxt.implicitWidth + 20
                                        height: 26
                                        radius: 13
                                        color: Qt.rgba(FluTheme.primaryColor.r, FluTheme.primaryColor.g, FluTheme.primaryColor.b, 0.14)
                                        border.color: Qt.rgba(FluTheme.primaryColor.r, FluTheme.primaryColor.g, FluTheme.primaryColor.b, 0.35)

                                        FluText {
                                            id: chipTxt
                                            anchors.centerIn: parent
                                            text: "👤 " + modelData
                                            font.pixelSize: 12
                                            color: FluTheme.dark ? "#e4e4e7" : "#1e293b"
                                        }
                                    }
                                }
                            }

                            FluText {
                                visible: orgTree.checkedCount === 0
                                anchors.centerIn: parent
                                text: "暂未勾选任何参会人员\n请在左侧勾选部门或个人"
                                horizontalAlignment: Text.AlignHCenter
                                color: FluTheme.dark ? "#71717a" : "#94a3b8"
                                font.pixelSize: 12
                            }
                        }

                        FluFilledButton {
                            Layout.fillWidth: true
                            text: orgTree.checkedCount > 0
                                  ? ("📨 模拟群发周五例会通知 (" + orgTree.checkedCount + "人)")
                                  : "请先勾选至少 1 位收件人"
                            disabled: orgTree.checkedCount === 0
                            onClicked: {
                                page.lastEvent = "✅ 已向 " + orgTree.checkedCount + " 位同事发送会议通知：" + orgTree.checkedTitles.join("、")
                            }
                        }
                    }
                }
            }
        }
    }
}
