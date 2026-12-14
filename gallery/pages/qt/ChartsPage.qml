import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import SalonQt
import "../.."

// CsChartView 2D 统计图表交互演示与说明页
ControlShowcase {
    id: page
    controlName: "CsChartView"
    moduleUri: "SalonQt"
    brief: "统一封装的 2D 统计图表组件：一键切换柱状图 / 折线图 / 面积图 / 饼图，支持实时拖动改数与新增维度"
    demoHeight: 500

    guidePoints: [
        "【一键切换图表形态】左图展示《甜品店 1~6 月营收与利润对比》，点击左上方『柱状图 / 折线图 / 面积图』按钮，无需改动数据即可秒切图表形态；右图展示《热门饮品销量占比饼图》。",
        "【拖动滑块或输入数字实时跳动】在下方数据修改栏选定『月份 + 营收/利润』或选定『热门饮品』，拖动滑块（或输入新数值点击更新），对应的柱子、曲线节点和饼图扇区立即实时伸缩变化！",
        "【动态追加新月份 & 点击交互】在新增栏填入『7月』与营收、利润点击『+ 新增月份』，图表横轴立刻扩展；用鼠标直接点击任意柱子或饼图扇区，扇区会弹出分离并在底部反馈具体数值。"
    ]

    hasSpecialPrerequisite: true
    integrationBadge: "⚠ 必看前置条件：需链接 Qt6::Charts 且 main.cpp 必须使用 QApplication"
    prerequisites: [
        "【硬性要求 1 · main.cpp 必须使用 QApplication】Qt 6 的 QtCharts 底层基于 QGraphicsScene / QtWidgets，若使用 Qt Quick 新建工程模板默认的 QGuiApplication 会在创建图表时直接崩溃！请务必改为 #include <QApplication> 与 QApplication app(argc, argv);（若用命令行 qml.exe 预览，必须加上 --apptype widget 参数）。",
        "【硬性要求 2 · CMake 链接与部署 Qt6::Charts】宿主工程需在 Qt 安装器中勾选 Qt Charts 模块，CMake 中执行 find_package(Qt6 REQUIRED COMPONENTS Widgets Charts) 并链接 Qt6::Widgets Qt6::Charts。",
        "【支持单文件复制 / QML_IMPORT_PATH / CMake】满足上述两条后，既可整模块 import SalonQt，也可单独将 controls/SalonQt/CsChartView.qml 复制到你工程的 QML 同级目录（去掉 import SalonQt）直接使用。"
    ]
    hostSetupCode: `# --- 1. CMakeLists.txt ---
find_package(Qt6 6.6 REQUIRED COMPONENTS Core Gui Widgets Qml Quick QuickControls2 Charts)
add_subdirectory(3rdparty/qml-component-salon)
target_link_libraries(YourApp PRIVATE SalonQtplugin Qt6::Widgets Qt6::Charts)

// --- 2. main.cpp（关键：必须使用 QApplication，不可用 QGuiApplication！） ---
#include <QApplication>
#include <QQmlApplicationEngine>

int main(int argc, char *argv[]) {
    QApplication app(argc, argv);   // QtCharts 强制依赖 QApplication
    QQmlApplicationEngine engine;
    engine.loadFromModule("YourModule", "Main");
    return app.exec();
}

# --- 3. 若用 qml.exe 免编译直接预览 ---
# qml.exe --apptype widget -I "<qml-component-salon>/install/ninja-release/qml" YourChartPage.qml`

    codeExample: `import QtQuick
import SalonQt   // 若仅单文件复制 CsChartView.qml 到同目录，删掉本行即可

// ⚠ 前置提醒：宿主 main.cpp 必须使用 QApplication（或 qml.exe --apptype widget），并链接 Qt6::Charts
CsChartView {
    id: revenueChart
    width: 560; height: 360   // 若作为子组件铺满父容器，可改为 anchors.fill: parent
    chartType: "bar"          // 可随时改为 "line" | "area" | "pie"
    chartTitle: "甜品店 1~6 月营收与利润对比 (单位：千元)"
    categories: ["1月", "2月", "3月", "4月", "5月", "6月"]
    series1Name: "门店营收"
    series1Values: [42, 48, 56, 53, 65, 74]
    series2Name: "净利润"
    series2Values: [16, 19, 24, 21, 28, 33]

    onItemClicked: (label, value) => {
        console.log("点击了图表项:", label, "数值:", value)
    }
}`

    apiList: [
        { name: "chartType", kind: "属性 (string)", desc: "图表类型：\"bar\"（柱状图）| \"line\"（折线图）| \"area\"（面积图）| \"pie\"（环形饼图）" },
        { name: "chartTitle / darkTheme", kind: "属性", desc: "图表顶部标题文字；darkTheme 为 true 时切换深色背景主题" },
        { name: "categories", kind: "属性 (string[])", desc: "横轴分类标签数组（如月份）或饼图的各扇区名称" },
        { name: "series1Name / series1Values", kind: "属性", desc: "主数据系列名称与数值数组（饼图默认读取 series1Values）" },
        { name: "series2Name / series2Values", kind: "属性", desc: "对比数据系列名称与数值数组（传空数组 [] 则只画单系列）" },
        { name: "updateValue(idx, seriesIdx, val)", kind: "方法", desc: "修改第 idx 项的数值（seriesIdx: 0=系列1, 1=系列2），图表自动重绘" },
        { name: "appendItem(category, v1, v2)", kind: "方法", desc: "在末尾动态追加一个新分类及对应数据点" },
        { name: "itemClicked(label, value)", kind: "信号", desc: "用户点击柱子、折线点或饼图扇区时发出" }
    ]

    property int nextMonthNum: 7

    function syncLeftSlider() {
        const mIdx = monthCombo.currentIndex
        const sIdx = seriesCombo.currentIndex
        if (mIdx < 0)
            return
        const arr = sIdx === 1 ? revenueChart.series2Values : revenueChart.series1Values
        if (arr && mIdx < arr.length) {
            monthValSlider.value = arr[mIdx]
            monthValInput.text = String(arr[mIdx])
        }
    }

    function syncDrinkSlider() {
        const dIdx = drinkCombo.currentIndex
        if (dIdx >= 0 && dIdx < drinkPieChart.series1Values.length) {
            drinkSlider.value = drinkPieChart.series1Values[dIdx]
            drinkValInput.text = String(drinkPieChart.series1Values[dIdx])
        }
    }

    Component.onCompleted: {
        syncLeftSlider()
        syncDrinkSlider()
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 8

        // ---------------- 1. 顶部：图表类型切换 & 新增月份操作栏 ----------------
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 40
            radius: 8
            color: "#f8fafc"
            border.color: "#e2e8f0"

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                spacing: 8

                Text { text: "左图类型："; font.pixelSize: 12; font.bold: true; color: "#0f172a" }

                Button {
                    text: "📊 柱状图"
                    highlighted: revenueChart.chartType === "bar"
                    implicitHeight: 28
                    onClicked: {
                        revenueChart.chartType = "bar"
                        page.lastEvent = "左图切换为柱状图 (chartType = \"bar\")"
                    }
                }
                Button {
                    text: "📈 折线图"
                    highlighted: revenueChart.chartType === "line"
                    implicitHeight: 28
                    onClicked: {
                        revenueChart.chartType = "line"
                        page.lastEvent = "左图切换为折线图 (chartType = \"line\")"
                    }
                }
                Button {
                    text: "⛰ 面积图"
                    highlighted: revenueChart.chartType === "area"
                    implicitHeight: 28
                    onClicked: {
                        revenueChart.chartType = "area"
                        page.lastEvent = "左图切换为面积图 (chartType = \"area\")"
                    }
                }

                Rectangle { width: 1; height: 20; color: "#cbd5e1" }

                Text { text: "新增月份："; font.pixelSize: 12; font.bold: true; color: "#166534" }
                TextField {
                    id: newMonthField
                    Layout.preferredWidth: 58
                    implicitHeight: 28
                    text: "7月"
                    placeholderText: "月份"
                }
                TextField {
                    id: newRevField
                    Layout.preferredWidth: 56
                    implicitHeight: 28
                    text: "82"
                    placeholderText: "营收"
                }
                TextField {
                    id: newProfitField
                    Layout.preferredWidth: 56
                    implicitHeight: 28
                    text: "38"
                    placeholderText: "利润"
                }
                Button {
                    text: "+ 新增月份"
                    highlighted: true
                    implicitHeight: 28
                    onClicked: {
                        const mName = newMonthField.text || (page.nextMonthNum + "月")
                        const v1 = Number(newRevField.text) || 60
                        const v2 = Number(newProfitField.text) || 25
                        revenueChart.appendItem(mName, v1, v2)
                        page.nextMonthNum += 1
                        newMonthField.text = page.nextMonthNum + "月"
                        monthCombo.currentIndex = revenueChart.categories.length - 1
                        page.syncLeftSlider()
                        page.lastEvent = "调用 appendItem(\"" + mName + "\", " + v1 + ", " + v2 + ")，图表已实时扩展！"
                    }
                }

                Item { Layout.fillWidth: true }

                CheckBox {
                    text: "深色图表"
                    checked: revenueChart.darkTheme
                    onToggled: {
                        revenueChart.darkTheme = checked
                        drinkPieChart.darkTheme = checked
                        page.lastEvent = "切换图表深色主题 darkTheme = " + checked
                    }
                }
            }
        }

        // ---------------- 2. 中部：左右并排双 CsChartView ----------------
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 12

            // 左图：甜品店 1~6 月营收与利润对比图
            CsChartView {
                id: revenueChart
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredWidth: 5
                chartType: "bar"
                chartTitle: "🍰 甜品店月度营收与净利润对比 (千元)"
                categories: ["1月", "2月", "3月", "4月", "5月", "6月"]
                series1Name: "营业收入"
                series1Values: [42, 48, 56, 53, 65, 74]
                series2Name: "净利润"
                series2Values: [16, 19, 24, 21, 28, 33]

                onItemClicked: (label, value) => {
                    page.lastEvent = "信号 CsChartView.itemClicked -> 甜品店数据 [" + label + "] = " + value + " 千元"
                }
            }

            // 右图：热门饮品销量占比饼图
            CsChartView {
                id: drinkPieChart
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredWidth: 4
                chartType: "pie"
                chartTitle: "🧋 本周热门饮品销量占比 (杯)"
                categories: ["拿铁", "美式", "杨枝甘露", "茉莉奶绿", "柠檬茶"]
                series1Name: "本周杯数"
                series1Values: [360, 230, 310, 280, 210]

                onItemClicked: (label, value) => {
                    page.lastEvent = "信号 CsChartView.itemClicked -> 点击了饼图扇区 [" + label + "]，已切换分离高亮"
                }
            }
        }

        // ---------------- 3. 底部：左右图表超直观数据实时修改栏 ----------------
        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            // 左图数据修改面板
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredWidth: 5
                Layout.preferredHeight: 42
                radius: 8
                color: "#eff6ff"
                border.color: "#bfdbfe"

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    spacing: 6

                    Text { text: "改月度数据："; font.pixelSize: 12; font.bold: true; color: "#1e40af" }

                    ComboBox {
                        id: monthCombo
                        Layout.preferredWidth: 76
                        implicitHeight: 28
                        model: revenueChart.categories
                        onActivated: page.syncLeftSlider()
                    }

                    ComboBox {
                        id: seriesCombo
                        Layout.preferredWidth: 88
                        implicitHeight: 28
                        model: ["营业收入", "净利润"]
                        onActivated: page.syncLeftSlider()
                    }

                    Slider {
                        id: monthValSlider
                        Layout.fillWidth: true
                        from: 5
                        to: 120
                        stepSize: 1
                        value: 42
                        onMoved: {
                            const v = Math.round(value)
                            monthValInput.text = String(v)
                            revenueChart.updateValue(monthCombo.currentIndex, seriesCombo.currentIndex, v)
                            page.lastEvent = "实时调整 " + monthCombo.currentText + " " + seriesCombo.currentText + " = " + v + " 千元"
                        }
                    }

                    TextField {
                        id: monthValInput
                        Layout.preferredWidth: 48
                        implicitHeight: 28
                        text: "42"
                        onAccepted: updateMonthBtn.clicked()
                    }

                    Button {
                        id: updateMonthBtn
                        text: "更新数据"
                        implicitHeight: 28
                        onClicked: {
                            const v = Math.max(0, Number(monthValInput.text) || 0)
                            monthValSlider.value = Math.min(120, v)
                            revenueChart.updateValue(monthCombo.currentIndex, seriesCombo.currentIndex, v)
                            page.lastEvent = "调用 updateValue -> " + monthCombo.currentText + " " + seriesCombo.currentText + " 更新为 " + v + " 千元"
                        }
                    }
                }
            }

            // 右图饼图数据修改面板
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredWidth: 4
                Layout.preferredHeight: 42
                radius: 8
                color: "#ecfdf5"
                border.color: "#a7f3d0"

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    spacing: 6

                    Text { text: "改饮品销量："; font.pixelSize: 12; font.bold: true; color: "#065f46" }

                    ComboBox {
                        id: drinkCombo
                        Layout.preferredWidth: 96
                        implicitHeight: 28
                        model: drinkPieChart.categories
                        onActivated: page.syncDrinkSlider()
                    }

                    Slider {
                        id: drinkSlider
                        Layout.fillWidth: true
                        from: 50
                        to: 600
                        stepSize: 10
                        value: 360
                        onMoved: {
                            const v = Math.round(value)
                            drinkValInput.text = String(v)
                            drinkPieChart.updateValue(drinkCombo.currentIndex, 0, v)
                            page.lastEvent = "实时调整『" + drinkCombo.currentText + "』销量 = " + v + " 杯，饼图占比已重算"
                        }
                    }

                    TextField {
                        id: drinkValInput
                        Layout.preferredWidth: 48
                        implicitHeight: 28
                        text: "360"
                        onAccepted: updateDrinkBtn.clicked()
                    }

                    Button {
                        id: updateDrinkBtn
                        text: "更新"
                        implicitHeight: 28
                        onClicked: {
                            const v = Math.max(1, Number(drinkValInput.text) || 100)
                            drinkSlider.value = Math.min(600, v)
                            drinkPieChart.updateValue(drinkCombo.currentIndex, 0, v)
                            page.lastEvent = "已将饮品『" + drinkCombo.currentText + "』销量修改为 " + v + " 杯"
                        }
                    }
                }
            }
        }
    }
}
