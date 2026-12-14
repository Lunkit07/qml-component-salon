import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import SalonQt
import "../.."

// CsSideNavView 与 CsStepStack 交互演示与说明页：《桌面软件设置导航栏》+《三步新建项目向导》
ControlShowcase {
    id: page
    controlName: "CsSideNavView / CsStepStack"
    moduleUri: "SalonQt"
    brief: "桌面应用常见的可折叠左侧图标导航栏（支持动态新增菜单项）与带平滑推入/淡入动画的分步向导栈容器"
    demoHeight: 500

    guidePoints: [
        "【可折叠左侧导航栏 (CsSideNavView)】点击深色导航栏左上角『◧ / ☰』按钮或上方折叠按钮，可将导航栏平滑收缩为紧凑窄图标栏；输入新菜单名点击『+ 动态添加菜单项』可实时往导航栏追加新模块。",
        "【分步动画向导栈 (CsStepStack)】右侧演示『三步新建协作空间向导』：第 1 步填写空间名称 → 第 2 步点选空间模板 → 第 3 步实时汇总确认，点击『下一步 / 上一步』即可体验左右推入+淡入的丝滑转场动画，且各步填写的数据全程保留。"
    ]

    codeExample: `import QtQuick
import QtQuick.Layouts
import SalonQt   // 若单文件复制 CsSideNavView.qml / CsStepStack.qml 到同目录，删掉本行即可

RowLayout {
    width: 820; height: 420   // 若作为子组件铺满父容器，可改为 anchors.fill: parent
    spacing: 12

    // 1. 可折叠桌面侧边导航容器
    CsSideNavView {
        Layout.fillWidth: true
        Layout.fillHeight: true
        collapsed: false
        menuItems: [
            { iconText: "👤", title: "个人账号", contentSummary: "管理昵称、手机号与账号安全" },
            { iconText: "🎨", title: "外观主题", contentSummary: "切换字号、配色与界面密度" },
            { iconText: "🔔", title: "消息提醒", contentSummary: "配置桌面弹窗与免打扰时段" }
        ]
        onMenuSelected: (index, item) => console.log("切换到菜单:", item.title)
    }

    // 2. 带左右推入淡入动画的多步向导容器
    CsStepStack {
        id: wizard
        Layout.fillWidth: true
        Layout.fillHeight: true
        stepTitles: ["填写名称", "选择模板", "完成确认"]
        Item { /* 第 1 步界面 */ }
        Item { /* 第 2 步界面 */ }
        Item { /* 第 3 步界面 */ }
    }
}`

    apiList: [
        { name: "CsSideNavView.menuItems", kind: "属性 (array)", desc: "左侧菜单项数组：[{ iconText, title, contentSummary }]" },
        { name: "CsSideNavView.currentIndex", kind: "属性 (int)", desc: "当前激活的导航菜单下标" },
        { name: "CsSideNavView.collapsed", kind: "属性 (bool)", desc: "是否折叠为窄图标导航栏（内置 200ms 平滑宽度过渡动画）" },
        { name: "CsSideNavView.addMenuItem(icon, title, summary)", kind: "方法", desc: "动态往左侧导航栏追加新菜单项并自动选中" },
        { name: "CsSideNavView.menuSelected(index, item)", kind: "信号", desc: "用户点击切换左侧菜单项时触发" },
        { name: "CsStepStack.currentIndex / count", kind: "属性 (int)", desc: "当前显示的步骤页下标与子步骤页总数" },
        { name: "CsStepStack.stepTitles", kind: "属性 (array)", desc: "顶部步骤指示条标题数组（如 ['填写名称', '选择模板', '完成确认']）" },
        { name: "CsStepStack.next() / previous() / goTo(i)", kind: "方法", desc: "带自动方向识别的左右平滑推入+淡入动画切换步骤页" },
        { name: "CsStepStack.stepChanged(index)", kind: "信号", desc: "步骤切换完成后触发" }
    ]

    property int selectedTemplateIdx: 0
    property bool wizardCompleted: false

    readonly property var templateOptions: [
        { icon: "📅", name: "日常任务看板", desc: "适合周计划、待办跟进与团队进度同步" },
        { icon: "📚", name: "团队知识文档库", desc: "适合规章制度、会议纪要与新人手册沉淀" },
        { icon: "🎯", name: "市场活动排期表", desc: "适合节日策划、物料清单与预算节点管理" }
    ]

    RowLayout {
        anchors.fill: parent
        spacing: 14

        // ================ 左半区：CsSideNavView《软件设置导航栏》 ================
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 520
            spacing: 8

            // 顶部快捷操作条：折叠开关 + 动态添加菜单项
            RowLayout {
                Layout.fillWidth: true
                spacing: 6

                Button {
                    text: sideNav.collapsed ? "◧ 展开导航栏" : "☰ 折叠成窄图标栏"
                    implicitHeight: 30
                    onClicked: {
                        sideNav.collapsed = !sideNav.collapsed
                        page.lastEvent = "设置 CsSideNavView.collapsed = " + sideNav.collapsed
                    }
                }

                ComboBox {
                    id: newMenuIcon
                    Layout.preferredWidth: 64
                    implicitHeight: 30
                    font.pixelSize: 13
                    model: ["⭐", "🔒", "🌐", "🎧", "📁"]
                }

                TextField {
                    id: newMenuTitle
                    Layout.fillWidth: true
                    implicitHeight: 30
                    placeholderText: "输入新菜单名"
                    text: "快捷键设置"
                    font.pixelSize: 12
                    onAccepted: {
                        if (sideNav.addMenuItem(
                                newMenuIcon.currentText,
                                newMenuTitle.text,
                                "自定义模块「" + newMenuTitle.text + "」的个性化偏好配置面板")) {
                            page.lastEvent = "已向左侧导航栏动态添加并切换到菜单：「" + newMenuTitle.text + "」"
                        }
                    }
                }

                Button {
                    id: addMenuBtn
                    text: "+ 动态添加菜单项"
                    highlighted: true
                    implicitHeight: 30
                    onClicked: {
                        if (sideNav.addMenuItem(
                                newMenuIcon.currentText,
                                newMenuTitle.text,
                                "自定义模块「" + newMenuTitle.text + "」的个性化偏好配置面板")) {
                            page.lastEvent = "已向左侧导航栏动态添加并切换到菜单：「" + newMenuTitle.text + "」"
                        } else {
                            page.lastEvent = "请先输入新菜单名称"
                        }
                    }
                }
            }

            CsSideNavView {
                id: sideNav
                Layout.fillWidth: true
                Layout.fillHeight: true

                menuItems: [
                    { iconText: "👤", title: "个人账号", contentSummary: "修改昵称签名、绑定工作手机与多端登录管理" },
                    { iconText: "🎨", title: "外观主题", contentSummary: "自定义界面主题色、字体大小与紧凑/宽松布局" },
                    { iconText: "🔔", title: "消息提醒", contentSummary: "配置桌面右下角通知弹窗、提示铃声与午休免打扰" },
                    { iconText: "💾", title: "存储空间", contentSummary: "本地图文缓存已使用 128 MB，支持一键释放临时文件" },
                    { iconText: "ℹ️", title: "关于软件", contentSummary: "阳光桌面办公助手 v2.6.0 · 当前已是最新正式版本" }
                ]

                onMenuSelected: (index, item) => {
                    page.lastEvent = "信号 CsSideNavView.menuSelected(" + index + ") -> 切换至「" + item.title + "」"
                }

                // 嵌入到导航容器右侧内容区的实时设置项示例
                Rectangle {
                    anchors.fill: parent
                    radius: 8
                    color: "#ffffff"
                    border.color: "#e2e8f0"

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 14
                        spacing: 10

                        Text {
                            text: "当前面板快捷选项（随左侧菜单联动）"
                            font.pixelSize: 13
                            font.bold: true
                            color: "#334155"
                        }

                        CheckBox {
                            checked: true
                            text: sideNav.currentIndex === 0 ? "开启异地登录短信安全提醒"
                                : sideNav.currentIndex === 1 ? "跟随系统时间自动切换护眼暖色"
                                : sideNav.currentIndex === 2 ? "每天 12:00 ~ 13:30 午休时段自动静音"
                                : sideNav.currentIndex === 3 ? "退出软件时自动清理超过 30 天的临时缓存"
                                : "有新功能更新时自动在后台静默下载"
                            onToggled: page.lastEvent = "在「" + (sideNav.currentItem ? sideNav.currentItem.title : "") + "」中切换了首选项开关"
                        }

                        CheckBox {
                            checked: false
                            text: sideNav.currentIndex === 0 ? "在同事通讯录中公开我的工位分机号"
                                : sideNav.currentIndex === 1 ? "使用大字号高对比度阅读模式"
                                : sideNav.currentIndex === 2 ? "收到 @我的 重要消息时播放清脆提示音"
                                : sideNav.currentIndex === 3 ? "将接收到的共享文档默认保存到 D 盘资料库"
                                : "参与新版本体验改进计划"
                            onToggled: page.lastEvent = "在「" + (sideNav.currentItem ? sideNav.currentItem.title : "") + "」中更新了第二项配置"
                        }

                        Item { Layout.fillHeight: true }

                        RowLayout {
                            Layout.fillWidth: true
                            Text {
                                text: "菜单总数：" + sideNav.menuItems.length + " 项 · 状态：" + (sideNav.collapsed ? "已折叠窄栏" : "已展开宽栏")
                                font.pixelSize: 12
                                color: "#64748b"
                            }
                            Item { Layout.fillWidth: true }
                        }
                    }
                }
            }
        }

        // ================ 右半区：CsStepStack《三步新建项目/开通服务向导》 ================
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 460
            spacing: 8

            RowLayout {
                Layout.fillWidth: true
                Text {
                    text: "🧭 三步新建团队协作空间向导 (CsStepStack)"
                    font.pixelSize: 14
                    font.bold: true
                    color: "#0f172a"
                }
                Item { Layout.fillWidth: true }
                Text {
                    text: "第 " + (wizard.currentIndex + 1) + " / " + wizard.count + " 步"
                    font.pixelSize: 12
                    font.bold: true
                    color: "#2563eb"
                }
            }

            CsStepStack {
                id: wizard
                Layout.fillWidth: true
                Layout.fillHeight: true
                stepTitles: ["1. 填写名称", "2. 选择模板", "3. 完成确认"]

                onStepChanged: (idx) => {
                    page.lastEvent = "信号 CsStepStack.stepChanged(" + idx + ") -> 平滑转场至「" + wizard.stepTitles[idx] + "」"
                }

                // ---------- 第 1 步：填写空间名称与团队规模 ----------
                Item {
                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 18
                        spacing: 12

                        Text {
                            text: "第一步：填写协作空间基本信息"
                            font.pixelSize: 15
                            font.bold: true
                            color: "#0f172a"
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 4
                            Text { text: "空间名称"; font.pixelSize: 12; font.bold: true; color: "#475569" }
                            TextField {
                                id: projNameField
                                Layout.fillWidth: true
                                implicitHeight: 34
                                text: "春季新品宣传协作空间"
                                placeholderText: "请输入项目或会员空间名称"
                                font.pixelSize: 13
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 4
                            Text { text: "适用团队规模 / 套餐等级"; font.pixelSize: 12; font.bold: true; color: "#475569" }
                            ComboBox {
                                id: teamTierCombo
                                Layout.fillWidth: true
                                implicitHeight: 34
                                font.pixelSize: 13
                                model: ["标准团队版（5 ~ 15 人免费）", "专业部门版（50 人 + 100GB 云盘）", "旗舰企业会员（不限人数 + 专属客服）"]
                                currentIndex: 1
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 4
                            Text { text: "空间负责人"; font.pixelSize: 12; font.bold: true; color: "#475569" }
                            TextField {
                                id: ownerField
                                Layout.fillWidth: true
                                implicitHeight: 34
                                text: "陈静（行政与项目协调）"
                                font.pixelSize: 13
                            }
                        }

                        Item { Layout.fillHeight: true }
                    }
                }

                // ---------- 第 2 步：选择工作模板 ----------
                Item {
                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 18
                        spacing: 10

                        Text {
                            text: "第二步：为「" + (projNameField.text || "新空间") + "」选择预置模板"
                            font.pixelSize: 15
                            font.bold: true
                            color: "#0f172a"
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }

                        Repeater {
                            model: page.templateOptions
                            delegate: Rectangle {
                                id: tplCard
                                required property int index
                                required property var modelData
                                readonly property bool chosen: page.selectedTemplateIdx === index

                                Layout.fillWidth: true
                                Layout.preferredHeight: 68
                                radius: 8
                                color: chosen ? "#eff6ff" : (tplMa.containsMouse ? "#f8fafc" : "#ffffff")
                                border.color: chosen ? "#2563eb" : "#cbd5e1"
                                border.width: chosen ? 2 : 1

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.margins: 12
                                    spacing: 12

                                    Text {
                                        text: tplCard.modelData.icon
                                        font.pixelSize: 24
                                    }

                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        spacing: 2
                                        Text {
                                            text: tplCard.modelData.name
                                            font.pixelSize: 14
                                            font.bold: true
                                            color: tplCard.chosen ? "#1d4ed8" : "#0f172a"
                                        }
                                        Text {
                                            Layout.fillWidth: true
                                            text: tplCard.modelData.desc
                                            font.pixelSize: 12
                                            color: "#64748b"
                                            elide: Text.ElideRight
                                        }
                                    }

                                    Text {
                                        text: tplCard.chosen ? "● 已选" : "○"
                                        font.pixelSize: 12
                                        font.bold: true
                                        color: tplCard.chosen ? "#2563eb" : "#94a3b8"
                                    }
                                }

                                MouseArea {
                                    id: tplMa
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        page.selectedTemplateIdx = tplCard.index
                                        page.lastEvent = "已选择空间模板：「" + tplCard.modelData.name + "」"
                                    }
                                }
                            }
                        }

                        Item { Layout.fillHeight: true }
                    }
                }

                // ---------- 第 3 步：完成确认 ----------
                Item {
                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 18
                        spacing: 12

                        Text {
                            text: page.wizardCompleted ? "🎉 协作空间已成功开通！" : "第三步：核对创建信息"
                            font.pixelSize: 15
                            font.bold: true
                            color: page.wizardCompleted ? "#15803d" : "#0f172a"
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: sumCol.implicitHeight + 24
                            radius: 8
                            color: page.wizardCompleted ? "#f0fdf4" : "#f8fafc"
                            border.color: page.wizardCompleted ? "#86efac" : "#e2e8f0"

                            ColumnLayout {
                                id: sumCol
                                anchors.fill: parent
                                anchors.margins: 12
                                spacing: 8

                                Text {
                                    Layout.fillWidth: true
                                    text: "📌 空间名称：" + (projNameField.text || "未命名空间")
                                    font.pixelSize: 13
                                    font.bold: true
                                    color: "#0f172a"
                                    elide: Text.ElideRight
                                }

                                Text {
                                    Layout.fillWidth: true
                                    text: "👥 会员等级：" + teamTierCombo.currentText
                                    font.pixelSize: 13
                                    color: "#334155"
                                    elide: Text.ElideRight
                                }

                                Text {
                                    Layout.fillWidth: true
                                    text: "👤 负责人：" + (ownerField.text || "未填写")
                                    font.pixelSize: 13
                                    color: "#334155"
                                    elide: Text.ElideRight
                                }

                                Text {
                                    Layout.fillWidth: true
                                    text: "🗂 初始化模板：" + page.templateOptions[page.selectedTemplateIdx].icon + " "
                                          + page.templateOptions[page.selectedTemplateIdx].name
                                    font.pixelSize: 13
                                    color: "#2563eb"
                                    font.bold: true
                                    elide: Text.ElideRight
                                }
                            }
                        }

                        Button {
                            Layout.fillWidth: true
                            highlighted: true
                            implicitHeight: 36
                            text: page.wizardCompleted ? "✓ 已成功创建（可点击下方重新体验）" : "🚀 确认开通并立即创建"
                            onClicked: {
                                page.wizardCompleted = true
                                page.lastEvent = "🎉 向导流程完成：已成功创建「" + projNameField.text + "」！"
                            }
                        }

                        Item { Layout.fillHeight: true }
                    }
                }
            }

            // 底部前进 / 后退操作栏
            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Button {
                    text: "◀ 上一步"
                    implicitHeight: 32
                    enabled: wizard.currentIndex > 0
                    onClicked: {
                        page.wizardCompleted = false
                        wizard.previous()
                    }
                }

                Item { Layout.fillWidth: true }

                Button {
                    visible: wizard.currentIndex === wizard.count - 1
                    text: "↺ 回到第 1 步重新体验"
                    implicitHeight: 32
                    onClicked: {
                        page.wizardCompleted = false
                        wizard.goTo(0)
                    }
                }

                Button {
                    visible: wizard.currentIndex < wizard.count - 1
                    text: "下一步 ▶"
                    highlighted: true
                    implicitHeight: 32
                    onClicked: wizard.next()
                }
            }
        }
    }
}
