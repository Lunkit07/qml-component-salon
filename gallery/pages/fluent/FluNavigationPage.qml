import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import FluentUI
import SalonFluent
import "../.."

// FluWorkspaceNav 交互演示与说明页（通过 import SalonFluent 引入控件）
ControlShowcase {
    id: page
    controlName: "FluWorkspaceNav"
    moduleUri: "SalonFluent"
    brief: "基于 FluentUI 封装的动态多标签页与路径面包屑导航控件：支持新建/关闭/拖拽排序标签页、路径逐级回退与手风琴折叠面板"
    demoHeight: 545
    darkMode: FluTheme.dark

    guidePoints: [
        "【像浏览器一样的多标签便签本】在顶部输入标题点『+ 新建标签页』（或直接点标签栏右侧的 + 号），每个标签页内均可独立打字记事，支持按住标签左右拖拽调序、点 × 关闭。",
        "【个人云盘面包屑路径导航】在『我的云盘 > 2026旅行相册 > 云南大理 > 洱海精选』路径上点击任意一级即可秒退回该目录；也可输入新文件夹名点『进入子文件夹』或直接点击目录里的 📁 文件夹图标下钻。",
        "【日常 FAQ 手风琴折叠面板】底部搭配 2 个 FluExpander 折叠面板，点击标题栏可平滑展开/收起常见使用问答。"
    ]

    codeExample: `import QtQuick
import SalonFluent   // 前置条件：CMake 链接 SalonFluentplugin，main.cpp 使用 QApplication + Basic 风格

FluWorkspaceNav {
    id: workspace
    width: 800; height: 400   // 若作为子组件铺满父容器，可改为 anchors.fill: parent

    // 1. 预设多标签便签内容
    initialNotes: [
        { title: "今日待办", content: "下午 3 点参加产品评审会" },
        { title: "购物清单", content: "牛奶、咖啡豆、水果" }
    ]

    // 2. 预设网盘路径层级
    folderSegments: ["我的云盘", "2026旅行相册", "云南大理", "洱海精选"]

    // 3. 动态新建标签或进入子目录：
    // workspace.addNoteTab("会议纪要", "记录要点...")
    // workspace.enterFolder("双廊古镇")
}`

    apiList: [
        { name: "initialNotes", kind: "属性 (array)", desc: "初始多标签便签数组：[{ title: '标题', content: '多行正文' }]" },
        { name: "folderSegments / separator", kind: "属性 (array/string)", desc: "面包屑各层级文件夹名数组及分隔符（默认 '>'）" },
        { name: "currentPathText / folderDepth", kind: "只读属性", desc: "完整拼接后的当前云盘路径字符串及目录层级深度" },
        { name: "addNoteTab(title, content)", kind: "方法", desc: "动态新建一个可编辑的多标签便签页" },
        { name: "enterFolder(folderName)", kind: "方法", desc: "向面包屑末尾推入新子文件夹并刷新当前目录视图" },
        { name: "navigateToLevel(index)", kind: "方法", desc: "回退跳转到面包屑指定层级（0 为根目录）" },
        { name: "noteTabAdded / folderNavigated", kind: "信号", desc: "新建便签标签页或云盘路径跳转变化时自动触发" }
    ]

    ColumnLayout {
        anchors.fill: parent
        spacing: 10

        // ---------------- 1. 顶部操作台：新建便签标签 + 进入新云盘子文件夹 ----------------
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            FluTextBox {
                id: tabTitleInput
                Layout.preferredWidth: 145
                placeholderText: "新标签标题"
                text: "周五会议纪要"
            }
            FluFilledButton {
                text: "+ 新建标签页"
                onClicked: {
                    workspaceNav.addNoteTab(tabTitleInput.text, "【" + (tabTitleInput.text || "新便签") + "】\n• 在这里直接打字记录内容…")
                }
            }

            Rectangle { width: 1; height: 22; color: FluTheme.dark ? "#3f3f46" : "#cbd5e1" }

            FluTextBox {
                id: subFolderInput
                Layout.preferredWidth: 140
                placeholderText: "新子文件夹名"
                text: "双廊日落原片"
            }
            FluButton {
                text: "进入子文件夹 →"
                onClicked: {
                    workspaceNav.enterFolder(subFolderInput.text)
                }
            }
            FluButton {
                text: "重置云盘路径"
                onClicked: {
                    workspaceNav.resetFolders()
                }
            }

            Item { Layout.fillWidth: true }
        }

        // ---------------- 2. 中部核心：真正通过 import SalonFluent 引入的 FluWorkspaceNav ----------------
        FluWorkspaceNav {
            id: workspaceNav
            Layout.fillWidth: true
            Layout.fillHeight: true

            onNoteTabAdded: (tabTitle) => {
                page.lastEvent = "信号 noteTabAdded -> 已新建便签标签页《" + tabTitle + "》（当前共 " + workspaceNav.tabCount() + " 个标签）"
            }
            onNoteTextEdited: (tabTitle, lenInfo) => {
                page.lastEvent = "信号 noteTextEdited -> 正在编辑标签《" + tabTitle + "》，当前内容长度：" + lenInfo
            }
            onFolderNavigated: (fullPath, depth) => {
                page.lastEvent = "信号 folderNavigated -> 当前云盘路径（第 " + depth + " 级）：" + fullPath
            }
        }

        // ---------------- 3. 底部：2 个日常 FAQ FluExpander 手风琴折叠面板 ----------------
        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            FluExpander {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignTop
                headerHeight: 38
                contentHeight: 58
                headerText: "💡 常见问题 1：如何调整上方便签标签页的先后顺序？"

                Item {
                    anchors.fill: parent
                    FluText {
                        anchors.fill: parent
                        anchors.margins: 10
                        font.pixelSize: 12
                        wrapMode: Text.Wrap
                        text: "答：像使用 Chrome / Edge 浏览器一样，直接用鼠标左键按住任意便签标签左右拖动即可丝滑交换顺序；点击标签右侧 × 可关闭单页。"
                    }
                }
            }

            FluExpander {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignTop
                headerHeight: 38
                contentHeight: 58
                headerText: "☁️ 常见问题 2：云盘路径太深时怎么一键回到根目录？"

                Item {
                    anchors.fill: parent
                    FluText {
                        anchors.fill: parent
                        anchors.margins: 10
                        font.pixelSize: 12
                        wrapMode: Text.Wrap
                        text: "答：无需连续点返回键，直接点击面包屑导航最左侧的『我的云盘』或中间任意一级文件夹名称，即可一步跨级回退！"
                    }
                }
            }
        }
    }
}
