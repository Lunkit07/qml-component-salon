import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import FluentUI

// 主窗口：三个大 Tab —— Qt 自带控件库 (SalonQt) / 开源控件库 (SalonFluent) / LunkitUI 自研控件库 (LunkitUI.*)
ApplicationWindow {
    id: root
    width: 1480
    height: 920
    minimumWidth: 1120
    minimumHeight: 720
    visible: true
    title: "qml-component-salon v" + Qt.application.version + " · QML 可复用控件库与交互演示 - Qt 6.6.2"
    color: "#f4f6fa"

    // ---------------- Tab 1：SalonQt 模块控件清单（均通过 import SalonQt 引入） ----------------
    readonly property var qtPages: [
        { group: "表格 / 数据", title: "Excel 表格控件", control: "CsExcelTable", file: "pages/qt/ExcelTablePage.qml",
          desc: "电子表格控件：支持直接打字/双击改内容、插入/删除行、单元格上色、合并单元格、自动求和公式" },
        { group: "表格 / 数据", title: "数据表格控件", control: "CsDataTable", file: "pages/qt/DataTablePage.qml",
          desc: "可编辑数据表格控件：支持新增行、双击修改内容、状态点击切换、表头排序、搜索筛选" },
        { group: "表格 / 数据", title: "树形视图控件", control: "CsTreeView", file: "pages/qt/TreeViewPage.qml",
          desc: "多级树形控件：支持新增子节点、重命名、删除节点、父子三态复选框联动" },
        { group: "表格 / 数据", title: "列表与卡片网格控件", control: "CsTodoList / CsCardGrid", file: "pages/qt/ListGridPage.qml",
          desc: "可编辑列表控件（新增、双击改文字、勾选、滑动删除、排序）与自适应卡片网格控件" },

        { group: "基础控件", title: "按钮与胶囊选择控件", control: "CsStyledButton / CsOptionGroup", file: "pages/qt/ButtonsPage.qml",
          desc: "多语义色按钮、异步加载状态、长按防误触确认按钮、单选/多选胶囊选择控件" },
        { group: "基础控件", title: "表单输入控件", control: "CsLabeledInput / CsRangeBar", file: "pages/qt/FormInputsPage.qml",
          desc: "带格式校验提示的输入框、数字步进器、数值区间双滑块控件" },
        { group: "基础控件", title: "环形进度与步骤条控件", control: "CsRingProgress / CsStepBar", file: "pages/qt/ProgressStepsPage.qml",
          desc: "圆环进度条控件与横向流程步骤条控件，支持步骤跳转、动态改名与进度动画" },
        { group: "基础控件", title: "日历日程控件", control: "CsScheduleCalendar", file: "pages/qt/CalendarPage.qml",
          desc: "月历与日程标记控件：支持按日期新增、编辑、删除事件并自动显示彩色标记点" },

        { group: "容器 / 导航", title: "侧边导航与分步向导控件", control: "CsSideNavView / CsStepStack", file: "pages/qt/NavigationPage.qml",
          desc: "可折叠侧边菜单导航容器（支持动态增删菜单）与分步向导页面栈容器" },
        { group: "容器 / 导航", title: "轻提示与对话框控件", control: "CsToast / CsFormDialog", file: "pages/qt/PopupsPage.qml",
          desc: "顶部自动消失轻提示、通用表单弹窗、右键上下文菜单及系统原生选择器" },
        { group: "容器 / 导航", title: "分栏布局与标签流控件", control: "CsSplitWorkspace / CsTagFlow", file: "pages/qt/LayoutsPage.qml",
          desc: "可鼠标拖拽调宽的多栏分割布局容器与可动态增删的自动换行标签流控件" },

        { group: "图表 / 可视化", title: "2D 统计图表控件", control: "CsChartView", file: "pages/qt/ChartsPage.qml",
          desc: "柱状图 / 折线图 / 面积图 / 饼图统一图表控件，支持动态修改数据与追加分类" },
        { group: "图表 / 可视化", title: "3D 柱状与曲面图控件", control: "CsBars3DView", file: "pages/qt/DataVis3DPage.qml",
          desc: "三维柱状图与三维曲面图控件：支持鼠标 360° 旋转缩放与实时修改任意三维数据点" },
        { group: "图表 / 可视化", title: "3D 模型预览控件", control: "CsModel3DViewer", file: "pages/qt/Model3DPage.qml",
          desc: "三维几何体与 PBR 材质灯光交互预览控件，支持轨道相机旋转、配色与金属粗糙度调节" },
        { group: "图表 / 可视化", title: "仪表盘与手绘板控件", control: "CsSpeedGauge / CsSketchPad", file: "pages/qt/GaugeSketchPage.qml",
          desc: "平滑指针圆弧仪表盘控件与支持多色画笔、逐笔撤销的手绘签名画板控件" },

        { group: "效果 / 风格", title: "视觉特效与粒子控件", control: "CsEffectCard / CsConfettiBox", file: "pages/qt/EffectsPage.qml",
          desc: "阴影/毛玻璃模糊/色调滤镜特效容器控件与彩色纸屑粒子发射控件" },
        { group: "效果 / 风格", title: "内置控件风格对比", control: "CsStyleCompareBoard", file: "pages/qt/StyleComparePage.qml",
          desc: "Basic / Fusion / Material / Universal / Imagine / Windows 六套内置风格同屏对比控件" }
    ]

    // ---------------- Tab 2：SalonFluent 模块控件清单（均通过 import SalonFluent 引入） ----------------
    readonly property var openSourcePages: [
        { group: "表格 / 数据", title: "数据表格控件", control: "FluSheetTable", file: "pages/fluent/FluTablePage.qml",
          desc: "可编辑高级数据表控件：支持新增行、双击或弹窗编辑、勾选批量删除、搜索排序与分页" },
        { group: "表格 / 数据", title: "树形表格控件", control: "FluOrgTree", file: "pages/fluent/FluTreePage.qml",
          desc: "多列树形控件：支持动态添加节点、父子复选框级联勾选、连接线与展开折叠" },

        { group: "基础控件", title: "按钮与开关控件", control: "FluActionButtons", file: "pages/fluent/FluButtonsPage.qml",
          desc: "主题按钮、异步加载转圈按钮、进度填充按钮、下拉菜单按钮、开关与三态复选框控件" },
        { group: "基础控件", title: "表单输入控件", control: "FluProfileForm", file: "pages/fluent/FluInputsPage.qml",
          desc: "文本框、密码框、输入自动联想框、下拉框、区间双滑块与星级评分表单控件" },
        { group: "基础控件", title: "日期时间与颜色选择器", control: "FluDateTimeColorCard", file: "pages/fluent/FluPickersPage.qml",
          desc: "弹出式月历、年月日滚轮、12/24 小时时间选择器与带透明度调色盘控件" },

        { group: "容器 / 导航", title: "多标签页与面包屑导航", control: "FluWorkspaceNav", file: "pages/fluent/FluNavigationPage.qml",
          desc: "动态新建/关闭/拖拽排序的多标签页控件、路径面包屑导航控件与手风琴折叠面板" },
        { group: "容器 / 导航", title: "消息弹窗与抽屉引导控件", control: "FluFeedbackCenter", file: "pages/fluent/FluFeedbackPage.qml",
          desc: "顶部消息提示条、模态确认对话框、侧滑抽屉面板、聚光灯分步引导、角标与状态页控件" },
        { group: "容器 / 导航", title: "时间轴与瀑布流控件", control: "FluOrderTimeline / FluMasonryGrid", file: "pages/fluent/FluLayoutPage.qml",
          desc: "多对齐模式时间轴控件（支持动态追加节点）与不等高卡片自适应瀑布流布局控件" },

        { group: "图表 / 可视化", title: "2D 统计图表控件", control: "FluBizChart", file: "pages/fluent/FluChartsPage.qml",
          desc: "环形图 / 饼图 / 柱状图 / 折线图 / 雷达图控件，支持动态修改数据并平滑重绘动画" },
        { group: "图表 / 可视化", title: "实时曲线图控件", control: "FluLiveMonitor", file: "pages/fluent/FluRealtimePlotPage.qml",
          desc: "双通道高频实时监控曲线图控件：支持暂停/继续、刷新率切换与坐标轴缩放" },

        { group: "效果 / 风格", title: "轮播 / 二维码 / 验证码 / 水印", control: "FluQrCard / FluWatermarkBox", file: "pages/fluent/FluMediaPage.qml",
          desc: "二维码生成控件、图形验证码校验控件、斜向平铺防截屏水印容器与轮播图控件" },
        { group: "效果 / 风格", title: "主题切换与图标选择器", control: "FluThemePanel / FluIconPicker", file: "pages/fluent/FluThemePage.qml",
          desc: "全局浅色/深色与主题色切换面板控件，以及 1400+ 矢量图标搜索选择器控件" }
    ]

    // ---------------- Tab 3：LunkitUI 模块族控件清单（均通过 import LunkitUI.* 引入） ----------------
    readonly property var lunkitPages: [
        { group: "基础控件", title: "按钮体系控件", control: "LkPrimaryBtn / LkSecondBtn / LkToolBtn", file: "pages/lunkit/LkButtonsPage.qml",
          desc: "主按钮、次按钮、危险按钮、图标状态按钮、工具按钮、主要/删除文字按钮及悬浮气泡提示" },
        { group: "基础控件", title: "复选、单选与开关控件", control: "LkCheckBox / LkSwitch / LkSegmentedButton", file: "pages/lunkit/LkSelectionPage.qml",
          desc: "父子三态联动复选框、单选按钮组、滑动开关与双态分段切换按钮控件" },
        { group: "基础控件", title: "文本、数值与 IP 输入控件", control: "LkTextEdit / LkIntSpinbox / LkIpAddrInput", file: "pages/lunkit/LkInputsPage.qml",
          desc: "带校验状态输入框、字数统计多行文本域、搜索框、整数/浮点步进器与四段式 IPv4 地址输入控件" },
        { group: "基础控件", title: "带标签复合表单行控件", control: "LkLabelTextField / LkLabelComBobox", file: "pages/lunkit/LkLabeledFormsPage.qml",
          desc: "左标签右控件对齐的标准参数配置行：文本行、下拉行、整数/浮点步进行与文件选择行" },
        { group: "基础控件", title: "上层输入与手动输入切换", control: "LkUpperInputSwitchBtn / LkUpperInputRow", file: "pages/lunkit/LkUpperInputPage.qml",
          desc: "工作流节点标志性的上层输入/手动输入一键切换按钮与双模参数行（手动编辑控件 ⇄ 上游级联选择器）" },

        { group: "选择器控件", title: "下拉、级联与拼音搜索下拉", control: "LkComboBox / LkCascadeComboBox / LkSearchComboBox", file: "pages/lunkit/LkComboSearchPage.qml",
          desc: "支持清除与图标的下拉框、三态多选下拉、多级参数级联选择器及拼音/简拼高亮搜索下拉框" },
        { group: "选择器控件", title: "日期时间、路径与取色器", control: "LkDateTimePicker / LkFileSelector / LkColorPicker", file: "pages/lunkit/LkDateFileColorPage.qml",
          desc: "三种精度日期时间选择器、文件/文件夹路径选择框、颜色块与 HSV+透明度取色面板控件" },

        { group: "容器 / 导航", title: "多标签栏、多级菜单与翻页", control: "LkTabBar / LkMenu / LkTurnPageItem", file: "pages/lunkit/LkNavMenuPage.qml",
          desc: "可关闭带图标动态标签栏、支持勾选与子菜单的上下文菜单（含汉字转全拼/简拼）及分页跳转条" },
        { group: "容器 / 导航", title: "分栏、折叠抽屉与逻辑编辑器", control: "LkSplitViewBase / LkDrawerRect / LkLogicEditor", file: "pages/lunkit/LkLayoutSettingsPage.qml",
          desc: "可拖拽分割视图、滚动容器、折叠抽屉面板、工程设置卡片框及多条件规则逻辑表达式编辑器" },

        { group: "弹窗与反馈", title: "消息确认、配置窗与轻提示", control: "LkMessagePopup / LkPopup / LkHoverPopup", file: "pages/lunkit/LkPopupsPage.qml",
          desc: "信息/警告/错误/二次确认弹窗、带应用按钮的配置大弹窗、非模态独立窗、四态顶部悬浮提示与加载遮罩" },

        { group: "表格 / 数据", title: "数据表格与表格视图控件", control: "LkDataTable / LkTableView", file: "pages/lunkit/LkTableViewsPage.qml",
          desc: "列驱动自定义行代理数据表（LkDataTable）与高性能二维表格视图（LkTableView + 行悬浮高亮气泡）" },
        { group: "表格 / 数据", title: "多级树视图与列表视图控件", control: "LkTreeView / LkListView / LkTreeFilterProxyModel", file: "pages/lunkit/LkTreeListViewsPage.qml",
          desc: "支持叶子关键字递归过滤与动态增删节点的多级工具树（LkTreeView）及斑马纹列表视图（LkListView）" }
    ]

    header: Column {
        width: root.width

        // 1. 顶部深色简洁应用标题栏（中性深色，不喧宾夺主）
        Rectangle {
            width: parent.width
            height: 40
            color: "#0f172a"

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 18
                anchors.rightMargin: 18
                spacing: 12

                Rectangle {
                    width: 8; height: 8; radius: 4
                    color: mainStack.currentIndex === 0 ? "#22c55e" : (mainStack.currentIndex === 1 ? "#a855f7" : "#38bdf8")
                }
                Label {
                    text: "qml-component-salon · QML 可复用控件库与交互演示"
                    color: "#f8fafc"
                    font.pixelSize: 15
                    font.bold: true
                }
                Label {
                    text: "（所有控件均可直接 import 引入其他项目，含实时交互试用、说明与调用代码）"
                    color: "#94a3b8"
                    font.pixelSize: 12
                }
                Item { Layout.fillWidth: true }
                Label {
                    text: "v" + Qt.application.version + " · Qt 6.6.2 · MSVC2019 x64"
                    color: "#cbd5e1"
                    font.family: "Consolas"
                    font.pixelSize: 12
                }
            }
        }

        // 2. 独立醒目的主分页栏（左对齐紧贴导航区上方，三色体系一眼区分 Qt 自带 / 开源 FluentUI / LunkitUI 自研控件）
        Rectangle {
            width: parent.width
            height: 56
            color: "#e2e8f0"

            readonly property color activeThemeColor: mainStack.currentIndex === 0
                                                      ? "#15803d"
                                                      : (mainStack.currentIndex === 1 ? "#6d28d9" : "#0176F6")

            Row {
                id: tabsRow
                anchors.left: parent.left
                anchors.leftMargin: 14
                anchors.bottom: bottomAccentLine.top
                spacing: 8

                Repeater {
                    model: [
                        {
                            badge: "Qt",
                            tag: "Qt 官方原生",
                            title: "Qt 自带控件库",
                            mod: "import SalonQt",
                            theme: "#15803d",
                            lightBg: "#f0fdf4"
                        },
                        {
                            badge: "OS",
                            tag: "第三方开源 MIT",
                            title: "开源控件库 · FluentUI",
                            mod: "import SalonFluent",
                            theme: "#6d28d9",
                            lightBg: "#f5f3ff"
                        },
                        {
                            badge: "LK",
                            tag: "个人自研 UI 套件",
                            title: "LunkitUI 自研控件库",
                            mod: "import LunkitUI.*",
                            theme: "#0176F6",
                            lightBg: "#eff6ff"
                        }
                    ]

                    delegate: Rectangle {
                        id: tabCard
                        required property int index
                        required property var modelData
                        readonly property bool isCurrent: mainStack.currentIndex === index

                        width: 292
                        height: isCurrent ? 49 : 44
                        anchors.bottom: parent.bottom
                        radius: 8
                        color: isCurrent ? "#ffffff" : (tabHover.containsMouse ? "#f8fafc" : "#cbd5e1")
                        border.color: isCurrent ? modelData.theme : "#94a3b8"
                        border.width: isCurrent ? 2 : 1

                        // 遮住底部圆角使其与下方内容区连成一体文件夹页签效果
                        Rectangle {
                            visible: tabCard.isCurrent
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.bottom: parent.bottom
                            anchors.leftMargin: 2
                            anchors.rightMargin: 2
                            height: 6
                            color: "#ffffff"
                        }

                        // 顶部彩色高亮条
                        Rectangle {
                            visible: tabCard.isCurrent
                            anchors.top: parent.top
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.margins: 2
                            height: 4
                            radius: 2
                            color: tabCard.modelData.theme
                        }

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: 12
                            anchors.topMargin: tabCard.isCurrent ? 4 : 0
                            spacing: 9

                            // 左侧醒目色块标识
                            Rectangle {
                                Layout.preferredWidth: 32
                                Layout.preferredHeight: 32
                                radius: 7
                                color: tabCard.isCurrent ? tabCard.modelData.theme : "#64748b"
                                Text {
                                    anchors.centerIn: parent
                                    text: tabCard.modelData.badge
                                    color: "white"
                                    font.pixelSize: 13
                                    font.bold: true
                                }
                            }

                            Column {
                                Layout.fillWidth: true
                                spacing: 1
                                Row {
                                    spacing: 6
                                    Text {
                                        text: tabCard.modelData.title
                                        font.pixelSize: 14
                                        font.bold: true
                                        color: tabCard.isCurrent ? tabCard.modelData.theme : "#334155"
                                    }
                                    Rectangle {
                                        height: 18
                                        width: tagTxt.implicitWidth + 10
                                        radius: 9
                                        anchors.verticalCenter: parent.verticalCenter
                                        color: tabCard.isCurrent ? tabCard.modelData.lightBg : "#e2e8f0"
                                        border.color: tabCard.isCurrent ? tabCard.modelData.theme : "transparent"
                                        Text {
                                            id: tagTxt
                                            anchors.centerIn: parent
                                            text: tabCard.modelData.tag
                                            font.pixelSize: 10
                                            font.bold: true
                                            color: tabCard.isCurrent ? tabCard.modelData.theme : "#475569"
                                        }
                                    }
                                }
                                Text {
                                    text: tabCard.modelData.mod
                                    font.family: "Consolas"
                                    font.pixelSize: 11
                                    color: tabCard.isCurrent ? "#475569" : "#64748b"
                                }
                            }
                        }

                        MouseArea {
                            id: tabHover
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: mainStack.currentIndex = tabCard.index
                        }
                    }
                }
            }

            // 右侧当前所在库状态说明提示（窗口缩窄时自动裁剪避免与三页签重叠）
            Text {
                anchors.left: tabsRow.right
                anchors.leftMargin: 16
                anchors.right: parent.right
                anchors.rightMargin: 20
                anchors.verticalCenter: parent.verticalCenter
                horizontalAlignment: Text.AlignRight
                elide: Text.ElideRight
                visible: width > 120
                text: mainStack.currentIndex === 0
                      ? "当前正在浏览：【Qt 自带控件库】（绿色标识 · 仅依赖 Qt 官方模块）"
                      : (mainStack.currentIndex === 1
                         ? "当前正在浏览：【开源控件库 · FluentUI】（紫色标识 · 微软 Fluent Design 风格）"
                         : "当前正在浏览：【LunkitUI 自研控件库】（蓝色标识 · 专业桌面工作台 UI 套件）")
                font.pixelSize: 12
                font.bold: true
                color: parent.activeThemeColor
            }

            // 贯穿全宽的当前分页主题色分隔线
            Rectangle {
                id: bottomAccentLine
                anchors.bottom: parent.bottom
                width: parent.width
                height: 3
                color: parent.activeThemeColor
            }
        }
    }

    StackLayout {
        id: mainStack
        anchors.fill: parent
        currentIndex: 0

        GalleryTab {
            pages: root.qtPages
            accent: "#15803d"
            accentEnd: "#16a34a"
            tabTitle: "Qt 自带控件库"
            tabBadge: "Qt 官方原生"
            pageBackground: "#f2f7f4"
            moduleBanner: "import SalonQt"
        }

        GalleryTab {
            pages: root.openSourcePages
            accent: "#6d28d9"
            accentEnd: "#7c3aed"
            tabTitle: "开源控件库 · FluentUI"
            tabBadge: "开源 MIT"
            pageBackground: FluTheme.dark ? "#18181b" : "#f5f3ff"
            moduleBanner: "import SalonFluent"
        }

        GalleryTab {
            pages: root.lunkitPages
            accent: "#0176F6"
            accentEnd: "#2563eb"
            tabTitle: "LunkitUI 自研控件库"
            tabBadge: "LunkitUI"
            pageBackground: "#f4f7fb"
            moduleBanner: "import LunkitUI.*"
        }
    }

    Timer {
        id: verifyTimer
        interval: 60
        repeat: true
        property var queue: []
        property int cursor: -1
        property int failCount: 0
        property int waitTicks: 0

        onTriggered: {
            if (cursor >= 0 && cursor < queue.length) {
                const cur = queue[cursor]
                const tabItem = mainStack.children[cur.tab]
                if (tabItem.loaderStatus === Loader.Loading && waitTicks < 50) {
                    waitTicks++
                    return
                }
                if (tabItem.loaderStatus !== Loader.Ready) {
                    console.error("[VERIFY-FAIL]", cur.file, "status=", tabItem.loaderStatus)
                    failCount++
                } else {
                    console.info("[VERIFY-OK]", cur.file)
                }
            }
            cursor++
            waitTicks = 0
            if (cursor >= queue.length) {
                stop()
                console.info("[VERIFY-DONE] total=", queue.length, "failed=", failCount)
                Qt.exit(failCount > 0 ? 2 : 0)
                return
            }
            const next = queue[cursor]
            mainStack.currentIndex = next.tab
            const nextTab = mainStack.children[next.tab]
            nextTab.activated = true
            nextTab.currentIndex = next.idx
        }
    }

    Component.onCompleted: {
        if (typeof verifyAllPages !== "undefined" && verifyAllPages) {
            const q = []
            for (let t = 0; t < mainStack.children.length; ++t) {
                const tabObj = mainStack.children[t]
                for (let i = 0; i < tabObj.pages.length; ++i)
                    q.push({ tab: t, idx: i, file: tabObj.pages[i].file })
            }
            verifyTimer.queue = q
            verifyTimer.start()
            return
        }
        if (typeof startupPage === "undefined" || startupPage === "")
            return
        for (let tab = 0; tab < mainStack.children.length; ++tab) {
            const t = mainStack.children[tab]
            if (t.selectByFile && t.selectByFile(startupPage)) {
                mainStack.currentIndex = tab
                return
            }
        }
        console.warn("startup page not registered:", startupPage)
    }
}
