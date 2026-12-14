import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import SalonQt
import "../.."

// CsBars3DView 3D 立体柱状图与曲面图交互演示与说明页
ControlShowcase {
    id: page
    controlName: "CsBars3DView"
    moduleUri: "SalonQt"
    brief: "3D 立体柱状图与山峰波浪曲面切换控件：支持鼠标拖拽 360° 旋转、滚轮缩放、选定城市季度实时拔高柱体"
    demoHeight: 500

    guidePoints: [
        "【360° 自由旋转与滚轮缩放】在下方 3D 视图中按住鼠标左键（或右键）任意拖动即可旋转立体视角，滚动鼠标滚轮远近缩放；单击任意一根 3D 柱子即可高亮显示该城市当季销量标签。",
        "【实时让指定柱子长高或变矮】在顶部选择『城市（北京 / 上海 / 广州 / 深圳）』+『季度（第1~4季度）』，左右拖动销量滑块（或输入数字回车），对应的那根 3D 柱体立刻同步长高或变矮！",
        "【一键切换 3D 山峰波浪曲面】点击右上角『⛰ 3D 山峰曲面模式』即可把同一组门店季度销量渲染成平滑彩色等高曲面，此时拖动销量滑块同样能实时抬升对应山峰。"
    ]

    hasSpecialPrerequisite: true
    integrationBadge: "⚠ 必看前置条件：需安装 Qt DataVisualization 且强制开启 OpenGL 渲染后端"
    prerequisites: [
        "【硬性要求 1 · 必须在创建窗口前开启 OpenGL 渲染后端】Qt 6 在 Windows 下默认使用 Direct3D 11，而 Qt 6.6 的 Bars3D / Surface3D 强制依赖 OpenGL！宿主 main.cpp 必须调用 QQuickWindow::setGraphicsApi(QSGRendererInterface::OpenGL);（或设置环境变量 QSG_RHI_BACKEND=opengl），否则运行时会直接崩溃。",
        "【硬性要求 2 · 安装并链接 Qt6::DataVisualization】需在 Qt 安装器勾选 Qt Data Visualization 扩展模块，CMake 中 find_package(Qt6 REQUIRED COMPONENTS DataVisualization) 并链接 Qt6::DataVisualization。",
        "【支持单文件复制 / QML_IMPORT_PATH / CMake】满足上述两条后，既可 import SalonQt，也可单独复制 controls/SalonQt/CsBars3DView.qml 到你工程的 QML 同级目录（去掉 import SalonQt）直接使用。"
    ]
    hostSetupCode: `# --- 1. CMakeLists.txt ---
find_package(Qt6 6.6 REQUIRED COMPONENTS Core Gui Qml Quick QuickControls2 DataVisualization)
add_subdirectory(3rdparty/qml-component-salon)
target_link_libraries(YourApp PRIVATE SalonQtplugin Qt6::DataVisualization)

// --- 2. main.cpp（关键：必须在创建窗口前切换为 OpenGL 渲染后端！） ---
#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQuickWindow>

int main(int argc, char *argv[]) {
    QQuickWindow::setGraphicsApi(QSGRendererInterface::OpenGL); // QtDataVisualization 必配
    QGuiApplication app(argc, argv);
    QQmlApplicationEngine engine;
    engine.loadFromModule("YourModule", "Main");
    return app.exec();
}

# --- 3. 若用 qml.exe 免编译直接预览（PowerShell） ---
# $env:QSG_RHI_BACKEND="opengl"; qml.exe -I "<qml-component-salon>/install/ninja-release/qml" Your3DPage.qml`

    codeExample: `import QtQuick
import SalonQt   // 若仅单文件复制 CsBars3DView.qml 到同目录，删掉本行即可

// ⚠ 前置提醒：main.cpp 必须调用 QQuickWindow::setGraphicsApi(QSGRendererInterface::OpenGL)（或设环境变量 QSG_RHI_BACKEND=opengl）
CsBars3DView {
    id: sales3D
    width: 680; height: 420   // 若作为子组件铺满父容器，可改为 anchors.fill: parent
    viewMode: "bars"          // "bars"（立体柱状图）或 "surface"（3D 山峰波浪曲面）
    valueUnit: "万元"
    rowLabels: ["北京", "上海", "广州", "深圳"]
    columnLabels: ["第1季度", "第2季度", "第3季度", "第4季度"]
    dataMatrix: [
        [135, 162, 178, 215],
        [158, 185, 210, 248],
        [118, 140, 165, 192],
        [142, 168, 195, 232]
    ]

    // 动态修改上海（行 1）第4季度（列 3）销量为 280 万元
    Component.onCompleted: sales3D.setCellValue(1, 3, 280)

    onBarSelected: (rowLabel, colLabel, value) => {
        console.log("选中门店:", rowLabel, colLabel, "销量:", value, "万元")
    }
}`

    apiList: [
        { name: "viewMode", kind: "属性 (string)", desc: "3D 渲染模式：\"bars\" 为立体柱状图，\"surface\" 为平滑插值山峰波浪曲面" },
        { name: "rowLabels / columnLabels", kind: "属性 (string[])", desc: "3D 行坐标标签（如四大城市）与列坐标标签（如四个季度）" },
        { name: "dataMatrix", kind: "属性 (number[][])", desc: "二维数值矩阵 dataMatrix[rowIdx][colIdx]，决定每根柱体或曲面顶点高度" },
        { name: "valueUnit", kind: "属性 (string)", desc: "数值单位后缀（如 \"万元\"），自动显示在 Y 轴刻度与选中标签上" },
        { name: "setCellValue(row, col, val)", kind: "方法", desc: "精准更新某一行某一列的高度值，3D 柱体或曲面山峰立即实时升降" },
        { name: "resetCamera()", kind: "方法", desc: "一键将 3D 摄像机旋转角度与缩放比例恢复到最佳默认等轴视角" },
        { name: "barSelected(row, col, val)", kind: "信号", desc: "用户在 3D 场景中点击选中某根柱子或曲面顶点时触发" }
    ]

    readonly property var defaultMatrix: [
        [135, 162, 178, 215],
        [158, 185, 210, 248],
        [118, 140, 165, 192],
        [142, 168, 195, 232]
    ]

    function syncSelectedCellToControls() {
        const r = cityCombo.currentIndex
        const c = quarterCombo.currentIndex
        if (r < 0 || c < 0)
            return
        const m = chart3D.dataMatrix
        if (m && m[r] && m[r][c] !== undefined) {
            const v = Number(m[r][c]) || 0
            salesSlider.value = Math.min(360, Math.max(20, v))
            salesInput.text = String(v)
        }
    }

    Component.onCompleted: syncSelectedCellToControls()

    ColumnLayout {
        anchors.fill: parent
        spacing: 8

        // ---------------- 顶部：选城市 + 选季度 + 实时改高度 + 模式切换工具栏 ----------------
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 44
            radius: 8
            color: "#f8fafc"
            border.color: "#e2e8f0"

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                spacing: 8

                Text {
                    text: "调整门店销量："
                    font.pixelSize: 12
                    font.bold: true
                    color: "#0f172a"
                }

                ComboBox {
                    id: cityCombo
                    Layout.preferredWidth: 88
                    implicitHeight: 30
                    model: chart3D.rowLabels
                    onActivated: page.syncSelectedCellToControls()
                }

                ComboBox {
                    id: quarterCombo
                    Layout.preferredWidth: 102
                    implicitHeight: 30
                    model: chart3D.columnLabels
                    onActivated: page.syncSelectedCellToControls()
                }

                Slider {
                    id: salesSlider
                    Layout.fillWidth: true
                    from: 20
                    to: 360
                    stepSize: 1
                    value: 135
                    onMoved: {
                        const v = Math.round(value)
                        salesInput.text = String(v)
                        chart3D.setCellValue(cityCombo.currentIndex, quarterCombo.currentIndex, v)
                        page.lastEvent = "实时调整【" + cityCombo.currentText + " · " + quarterCombo.currentText + "】销量 = " + v + " 万元"
                    }
                }

                TextField {
                    id: salesInput
                    Layout.preferredWidth: 56
                    implicitHeight: 30
                    text: "135"
                    selectByMouse: true
                    onAccepted: applyValBtn.clicked()
                }

                Text { text: "万元"; font.pixelSize: 12; color: "#64748b" }

                Button {
                    id: applyValBtn
                    text: "应用数值"
                    implicitHeight: 30
                    onClicked: {
                        const v = Math.max(0, Number(salesInput.text) || 100)
                        salesSlider.value = Math.min(360, Math.max(20, v))
                        chart3D.setCellValue(cityCombo.currentIndex, quarterCombo.currentIndex, v)
                        page.lastEvent = "调用 setCellValue(" + cityCombo.currentIndex + ", " + quarterCombo.currentIndex + ", " + v + ") -> " + cityCombo.currentText + quarterCombo.currentText + " = " + v + " 万元"
                    }
                }

                Rectangle { width: 1; height: 22; color: "#cbd5e1" }

                Button {
                    text: "🧊 3D 柱状图"
                    highlighted: chart3D.viewMode === "bars"
                    implicitHeight: 30
                    onClicked: {
                        chart3D.viewMode = "bars"
                        page.lastEvent = "切换为 3D 立体柱状图模式 (viewMode = \"bars\")"
                    }
                }

                Button {
                    text: "⛰ 3D 山峰曲面"
                    highlighted: chart3D.viewMode === "surface"
                    implicitHeight: 30
                    onClicked: {
                        chart3D.viewMode = "surface"
                        page.lastEvent = "切换为 3D 山峰波浪曲面模式 (viewMode = \"surface\")"
                    }
                }

                Button {
                    text: "↺ 重置视角"
                    implicitHeight: 30
                    onClicked: {
                        chart3D.resetCamera()
                        page.lastEvent = "调用 CsBars3DView.resetCamera() 恢复默认等轴 3D 视角"
                    }
                }
            }
        }

        // ---------------- 主体：四大城市 Q1~Q4 季度销量 3D 立体视图 ----------------
        CsBars3DView {
            id: chart3D
            Layout.fillWidth: true
            Layout.fillHeight: true
            viewMode: "bars"
            valueUnit: "万元"
            rowLabels: ["北京", "上海", "广州", "深圳"]
            columnLabels: ["第1季度", "第2季度", "第3季度", "第4季度"]
            dataMatrix: [
                [135, 162, 178, 215],
                [158, 185, 210, 248],
                [118, 140, 165, 192],
                [142, 168, 195, 232]
            ]

            onBarSelected: (rowLabel, colLabel, value) => {
                const rIdx = chart3D.rowLabels.indexOf(rowLabel)
                const cIdx = chart3D.columnLabels.indexOf(colLabel)
                if (rIdx >= 0) cityCombo.currentIndex = rIdx
                if (cIdx >= 0) quarterCombo.currentIndex = cIdx
                page.syncSelectedCellToControls()
                page.lastEvent = "信号 CsBars3DView.barSelected -> 选中【" + rowLabel + "门店 · " + colLabel + "】销量：" + value + " 万元"
            }
        }
    }
}
