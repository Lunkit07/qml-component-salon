import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import FluentUI
import SalonFluent
import "../.."

// FluBizChart 交互演示与说明页
ControlShowcase {
    id: page
    controlName: "FluBizChart"
    moduleUri: "SalonFluent"
    brief: "基于 FluentUI FluChart 封装的动态统计图表卡片：支持环形图/饼图/柱状图/折线图/雷达图切换与实时改数重绘"
    demoHeight: 490
    darkMode: FluTheme.dark

    guidePoints: [
        "【现场修改任意分类金额】在顶部下拉框选择家庭开支项（如『餐饮美食』『房租水电』），拖动滑块或直接输入新金额点击『应用修改』，左侧图表立即平滑重绘并自动重新计算总开支。",
        "【动态新增统计分类】在右上角输入新开支名（如『学习充电』）和金额（如『500』），点击『+ 新增分类』，新色块和图例立刻加入图表，同时下拉框也会同步出现该新分类。",
        "【一键切换多种图表形态】左侧家庭月度开支图支持一键在『环形图 / 饼图 / 柱状图』间切换；右侧网店近 7 天双系列趋势图支持在『折线图 / 柱状图 / 雷达图』间自由切换，鼠标悬停在图表上可查看具体数值提示。"
    ]

    codeExample: `import QtQuick
import QtQuick.Layouts
import SalonFluent   // 前置条件：CMake 链接 SalonFluentplugin，main.cpp 使用 QApplication + Basic 风格

RowLayout {
    width: 860; height: 380   // 若作为子组件铺满父容器，可改为 anchors.fill: parent
    spacing: 12

    // 1. 单系列占比/对比图（支持 "doughnut" | "pie" | "bar" | "line" | "radar"）
    FluBizChart {
        id: expenseChart
        Layout.fillWidth: true
        Layout.fillHeight: true
        chartType: "doughnut"
        title: "家庭月度开支构成"
        seriesName: "月度支出(元)"
        valuePrefix: "¥"
        labels: ["餐饮美食", "房租水电", "交通出行", "服饰购物", "休闲娱乐"]
        values: [2200, 3500, 600, 1200, 800]
        // 动态改值：expenseChart.setItemValue(0, 2600)
        // 新增分类：expenseChart.appendData("学习充电", 500)
    }

    // 2. 双系列趋势对比折线图
    FluBizChart {
        Layout.fillWidth: true
        Layout.fillHeight: true
        chartType: "line"
        title: "网店近 7 天访客量与下单量"
        seriesName: "访客人数"
        secondSeriesName: "成交订单数"
        labels: ["周一", "周二", "周三", "周四", "周五", "周六", "周日"]
        values: [320, 360, 410, 395, 530, 690, 650]
        secondValues: [85, 98, 120, 112, 168, 236, 218]
    }
}`

    apiList: [
        { name: "chartType", kind: "属性 (string)", desc: "图表类型：'doughnut'（环形）| 'pie'（饼图）| 'bar'（柱状）| 'line'（折线）| 'radar'（雷达）" },
        { name: "title / subtitle", kind: "属性 (string)", desc: "卡片顶部主标题与副标题说明" },
        { name: "labels", kind: "属性 (array)", desc: "横轴或扇区分类名称字符串数组" },
        { name: "values / secondValues", kind: "属性 (array)", desc: "主数据系列数组 / 可选的第二组对比数据数组" },
        { name: "seriesName / secondSeriesName", kind: "属性 (string)", desc: "主系列图例名称与第二组对比系列图例名称" },
        { name: "setItemValue(index, val)", kind: "方法", desc: "按索引实时修改某一项的数值，自动播放过渡动画重绘" },
        { name: "appendData(label, val)", kind: "方法", desc: "动态新增一个分类与数值，立刻加入图表与图例" },
        { name: "itemValueChanged / dataAppended", kind: "信号", desc: "当分类数值被修改或新增分类时触发" }
    ]

    readonly property var defaultExpenseLabels: ["餐饮美食", "房租水电", "交通出行", "服饰购物", "休闲娱乐"]
    readonly property var defaultExpenseValues: [2200, 3500, 600, 1200, 800]

    readonly property var defaultShopDays: ["周一", "周二", "周三", "周四", "周五", "周六", "周日"]
    readonly property var defaultShopVisitors: [320, 365, 415, 390, 535, 690, 650]
    readonly property var defaultShopOrders: [86, 98, 122, 110, 170, 238, 220]

    ColumnLayout {
        anchors.fill: parent
        spacing: 10

        // ---------------- 1. 顶部超直观数据编辑与新增分类操作栏 ----------------
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: editRow.implicitHeight + 16
            radius: 8
            color: FluTheme.dark ? "#202023" : "#f8fafc"
            border.color: FluTheme.dark ? "#38383d" : "#e2e8f0"

            RowLayout {
                id: editRow
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                spacing: 8

                FluText {
                    text: "修改开支："
                    font.bold: true
                    font.pixelSize: 13
                }

                FluComboBox {
                    id: categoryCombo
                    Layout.preferredWidth: 125
                    model: expenseChart.labels
                    currentIndex: 0
                    onActivated: (idx) => {
                        if (idx >= 0 && idx < expenseChart.values.length) {
                            const v = Number(expenseChart.values[idx]) || 0
                            amountInput.text = String(v)
                            amountSlider.value = Math.min(amountSlider.to, Math.max(amountSlider.from, v))
                        }
                    }
                }

                FluTextBox {
                    id: amountInput
                    Layout.preferredWidth: 82
                    placeholderText: "金额(元)"
                    text: "2200"
                    cleanEnabled: false
                }

                FluSlider {
                    id: amountSlider
                    Layout.preferredWidth: 115
                    from: 100
                    to: 6000
                    stepSize: 50
                    value: 2200
                    onMoved: {
                        const v = Math.round(value)
                        amountInput.text = String(v)
                        const idx = categoryCombo.currentIndex
                        if (idx >= 0 && idx < expenseChart.values.length) {
                            expenseChart.setItemValue(idx, v)
                        }
                    }
                }

                FluFilledButton {
                    text: "应用修改"
                    onClicked: {
                        const idx = categoryCombo.currentIndex
                        const v = Math.max(0, Number(amountInput.text) || 0)
                        if (idx >= 0 && idx < expenseChart.values.length) {
                            amountSlider.value = Math.min(amountSlider.to, Math.max(amountSlider.from, v))
                            expenseChart.setItemValue(idx, v)
                        }
                    }
                }

                Rectangle { width: 1; height: 22; color: FluTheme.dark ? "#3f3f46" : "#cbd5e1" }

                FluTextBox {
                    id: newCatNameInput
                    Layout.preferredWidth: 105
                    placeholderText: "新分类名称"
                    text: "学习充电"
                    cleanEnabled: false
                }

                FluTextBox {
                    id: newCatValInput
                    Layout.preferredWidth: 74
                    placeholderText: "金额"
                    text: "500"
                    cleanEnabled: false
                }

                FluFilledButton {
                    text: "+ 新增分类"
                    onClicked: {
                        const name = (newCatNameInput.text || "").trim() || "其他支出"
                        const val = Math.max(10, Number(newCatValInput.text) || 500)
                        expenseChart.appendData(name, val)
                        categoryCombo.currentIndex = expenseChart.labels.length - 1
                        amountInput.text = String(val)
                    }
                }

                Item { Layout.fillWidth: true }

                FluButton {
                    text: "恢复默认"
                    onClicked: {
                        expenseChart.resetData(page.defaultExpenseLabels, page.defaultExpenseValues, [])
                        shopChart.resetData(page.defaultShopDays, page.defaultShopVisitors, page.defaultShopOrders)
                        categoryCombo.currentIndex = 0
                        amountInput.text = "2200"
                        amountSlider.value = 2200
                        page.lastEvent = "已恢复家庭月度开支与网店 7 天趋势默认数据"
                    }
                }
            }
        }

        // ---------------- 2. 并排双交互 FluBizChart ----------------
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 12

            // 左图：家庭月度开支构成图
            FluBizChart {
                id: expenseChart
                Layout.fillWidth: true
                Layout.fillHeight: true
                chartType: "doughnut"
                title: "🏠 家庭月度开支构成图"
                subtitle: "鼠标移入扇区可看具体金额，支持上方直接改数或新增分类"
                seriesName: "月度开支(元)"
                valuePrefix: "¥"
                labels: page.defaultExpenseLabels
                values: page.defaultExpenseValues

                headerExtra: [
                    FluButton {
                        text: "环形图"
                        implicitHeight: 26
                        onClicked: {
                            expenseChart.chartType = "doughnut"
                            page.lastEvent = "家庭月度开支图已切换为：环形图 (doughnut)"
                        }
                    },
                    FluButton {
                        text: "饼图"
                        implicitHeight: 26
                        onClicked: {
                            expenseChart.chartType = "pie"
                            page.lastEvent = "家庭月度开支图已切换为：饼图 (pie)"
                        }
                    },
                    FluButton {
                        text: "柱状图"
                        implicitHeight: 26
                        onClicked: {
                            expenseChart.chartType = "bar"
                            page.lastEvent = "家庭月度开支图已切换为：柱状图 (bar)"
                        }
                    }
                ]

                onItemValueChanged: (idx, lbl, newVal) => {
                    page.lastEvent = "信号 itemValueChanged -> 『" + lbl + "』修改为 ¥" + newVal + "（家庭月总支出 ¥" + Math.round(expenseChart.totalValue) + "）"
                }
                onDataAppended: (lbl, val) => {
                    page.lastEvent = "信号 dataAppended -> 新增开支项『" + lbl + "：¥" + val + "』（共 " + expenseChart.labels.length + " 项）"
                }
            }

            // 右图：网店近 7 天访客量与下单量趋势图
            FluBizChart {
                id: shopChart
                Layout.fillWidth: true
                Layout.fillHeight: true
                chartType: "line"
                title: "🛍️ 网店近 7 天访客量与下单量趋势"
                subtitle: "双系列对比：蓝色为每日访客人数，绿色为成交订单数"
                seriesName: "访客量(人)"
                secondSeriesName: "下单量(单)"
                labels: page.defaultShopDays
                values: page.defaultShopVisitors
                secondValues: page.defaultShopOrders

                headerExtra: [
                    FluButton {
                        text: "折线图"
                        implicitHeight: 26
                        onClicked: {
                            shopChart.chartType = "line"
                            page.lastEvent = "网店 7 天趋势图已切换为：平滑面积折线图 (line)"
                        }
                    },
                    FluButton {
                        text: "分组柱图"
                        implicitHeight: 26
                        onClicked: {
                            shopChart.chartType = "bar"
                            page.lastEvent = "网店 7 天趋势图已切换为：双系列分组柱状图 (bar)"
                        }
                    },
                    FluButton {
                        text: "促销模拟"
                        implicitHeight: 26
                        onClicked: {
                            const boostedVisitors = [360, 420, 490, 560, 780, 960, 880]
                            const boostedOrders = [98, 130, 165, 195, 290, 385, 340]
                            shopChart.resetData(page.defaultShopDays, boostedVisitors, boostedOrders)
                            page.lastEvent = "已模拟周末满减促销活动：周末访客量飙升至 960 人、下单 385 单！"
                        }
                    }
                ]
            }
        }
    }
}
