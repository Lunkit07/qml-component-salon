import QtQuick
import QtCharts

// ============================================================================
// CsChartView —— 统一封装的 2D 统计图表组件（所属模块：SalonQt）
// 支持 chartType: "bar" | "line" | "area" | "pie"，动态增改数据实时重绘
// ============================================================================
Rectangle {
    id: root

    implicitWidth: 560
    implicitHeight: 360

    property string chartType: "bar"    // "bar" | "line" | "area" | "pie"
    property string chartTitle: ""
    property var categories: ["1月", "2月", "3月", "4月"]
    property string series1Name: "系列 1"
    property var series1Values: [35, 48, 52, 64]
    property string series2Name: "系列 2"
    property var series2Values: []
    property bool darkTheme: false

    signal itemClicked(string label, real value)

    radius: 10
    color: darkTheme ? "#1e293b" : "#ffffff"
    border.color: darkTheme ? "#334155" : "#e2e8f0"
    border.width: 1
    clip: true

    readonly property var _piePalette: [
        "#3b82f6", "#10b981", "#f59e0b", "#8b5cf6",
        "#ec4899", "#06b6d4", "#f97316", "#6366f1"
    ]

    function _computeAxisMax() {
        let m = 10
        const a1 = root.series1Values || []
        const a2 = root.series2Values || []
        for (let i = 0; i < a1.length; ++i) {
            const v = Number(a1[i]) || 0
            if (v > m) m = v
        }
        for (let j = 0; j < a2.length; ++j) {
            const v2 = Number(a2[j]) || 0
            if (v2 > m) m = v2
        }
        return Math.ceil(m * 1.18 / 10) * 10
    }

    function _emitPointClick(pt, sName, vals) {
        const cats = root.categories || []
        if (cats.length === 0)
            return
        const idx = Math.max(0, Math.min(cats.length - 1, Math.round(pt.x)))
        const val = (vals && idx < vals.length) ? (Number(vals[idx]) || 0) : pt.y
        root.itemClicked(cats[idx] + (sName ? " · " + sName : ""), val)
    }

    function _refreshActiveChart() {
        if (chartLoader.item && chartLoader.item.rebuildSeries)
            chartLoader.item.rebuildSeries()
    }

    // seriesIndex: 0 修改 series1Values，1 修改 series2Values
    function updateValue(index, seriesIndex, newValue) {
        const num = Number(newValue)
        if (isNaN(num))
            return false
        if (seriesIndex === 1 && root.series2Values && root.series2Values.length > 0) {
            if (index < 0 || index >= root.series2Values.length)
                return false
            const next2 = root.series2Values.slice()
            next2[index] = num
            root.series2Values = next2
        } else {
            if (!root.series1Values || index < 0 || index >= root.series1Values.length)
                return false
            const next1 = root.series1Values.slice()
            next1[index] = num
            root.series1Values = next1
        }
        return true
    }

    function appendItem(category, v1, v2) {
        const label = String(category === undefined || category === null ? "" : category).trim()
        if (label === "")
            return false
        const nextCats = (root.categories || []).slice()
        nextCats.push(label)

        const next1 = (root.series1Values || []).slice()
        next1.push(Number(v1) || 0)

        const hasS2 = (root.series2Values && root.series2Values.length > 0) || (v2 !== undefined && v2 !== null && root.chartType !== "pie")
        if (hasS2) {
            const next2 = (root.series2Values || []).slice()
            next2.push(Number(v2) || 0)
            root.series2Values = next2
        }

        root.categories = nextCats
        root.series1Values = next1
        return true
    }

    onCategoriesChanged: _refreshActiveChart()
    onSeries1ValuesChanged: _refreshActiveChart()
    onSeries2ValuesChanged: _refreshActiveChart()
    onSeries1NameChanged: _refreshActiveChart()
    onSeries2NameChanged: _refreshActiveChart()
    onDarkThemeChanged: _refreshActiveChart()

    Loader {
        id: chartLoader
        anchors.fill: parent
        anchors.margins: 2
        sourceComponent: {
            if (root.chartType === "line") return lineComp
            if (root.chartType === "area") return areaComp
            if (root.chartType === "pie")  return pieComp
            return barComp
        }
        onLoaded: root._refreshActiveChart()
    }

    // ---------------- 1. 柱状图 ----------------
    Component {
        id: barComp
        ChartView {
            title: root.chartTitle
            antialiasing: true
            theme: root.darkTheme ? ChartView.ChartThemeDark : ChartView.ChartThemeLight
            backgroundColor: root.darkTheme ? "#1e293b" : "#ffffff"
            legend.alignment: Qt.AlignBottom
            margins.top: 4; margins.bottom: 4; margins.left: 4; margins.right: 4

            BarCategoryAxis {
                id: barAxisX
                categories: (root.categories && root.categories.length > 0) ? root.categories : ["-"]
            }

            ValueAxis {
                id: barAxisY
                min: 0
                max: root._computeAxisMax()
                labelFormat: "%.0f"
            }

            BarSeries {
                id: barSeries
                axisX: barAxisX
                axisY: barAxisY
                onClicked: (index, barset) => {
                    const cats = root.categories || []
                    const cat = (index >= 0 && index < cats.length) ? cats[index] : String(index)
                    const val = barset ? barset.at(index) : 0
                    root.itemClicked(cat + (barset && barset.label ? " · " + barset.label : ""), val)
                }
            }

            function rebuildSeries() {
                barAxisX.categories = (root.categories && root.categories.length > 0) ? root.categories : ["-"]
                barAxisY.max = root._computeAxisMax()
                barSeries.clear()
                const v1 = (root.series1Values || []).map(x => Number(x) || 0)
                if (v1.length > 0) {
                    const s1 = barSeries.append(root.series1Name || "系列 1", v1)
                    s1.color = "#3b82f6"
                    s1.borderColor = "#2563eb"
                }
                const v2 = (root.series2Values || []).map(x => Number(x) || 0)
                if (v2.length > 0) {
                    const s2 = barSeries.append(root.series2Name || "系列 2", v2)
                    s2.color = "#10b981"
                    s2.borderColor = "#059669"
                }
            }
        }
    }

    // ---------------- 2. 折线图 ----------------
    Component {
        id: lineComp
        ChartView {
            title: root.chartTitle
            antialiasing: true
            theme: root.darkTheme ? ChartView.ChartThemeDark : ChartView.ChartThemeLight
            backgroundColor: root.darkTheme ? "#1e293b" : "#ffffff"
            legend.alignment: Qt.AlignBottom
            margins.top: 4; margins.bottom: 4; margins.left: 4; margins.right: 4

            BarCategoryAxis {
                id: lineAxisX
                categories: (root.categories && root.categories.length > 0) ? root.categories : ["-"]
            }

            ValueAxis {
                id: lineAxisY
                min: 0
                max: root._computeAxisMax()
                labelFormat: "%.0f"
            }

            LineSeries {
                id: lineSeries1
                name: root.series1Name
                axisX: lineAxisX
                axisY: lineAxisY
                color: "#3b82f6"
                width: 3
                pointsVisible: true
                onClicked: (point) => root._emitPointClick(point, root.series1Name, root.series1Values)
            }

            LineSeries {
                id: lineSeries2
                name: root.series2Name
                axisX: lineAxisX
                axisY: lineAxisY
                color: "#10b981"
                width: 3
                pointsVisible: true
                visible: root.series2Values && root.series2Values.length > 0
                onClicked: (point) => root._emitPointClick(point, root.series2Name, root.series2Values)
            }

            function rebuildSeries() {
                lineAxisX.categories = (root.categories && root.categories.length > 0) ? root.categories : ["-"]
                lineAxisY.max = root._computeAxisMax()
                lineSeries1.clear()
                lineSeries2.clear()
                const v1 = root.series1Values || []
                for (let i = 0; i < v1.length; ++i)
                    lineSeries1.append(i, Number(v1[i]) || 0)
                const v2 = root.series2Values || []
                for (let j = 0; j < v2.length; ++j)
                    lineSeries2.append(j, Number(v2[j]) || 0)
            }
        }
    }

    // ---------------- 3. 面积图 ----------------
    Component {
        id: areaComp
        ChartView {
            title: root.chartTitle
            antialiasing: true
            theme: root.darkTheme ? ChartView.ChartThemeDark : ChartView.ChartThemeLight
            backgroundColor: root.darkTheme ? "#1e293b" : "#ffffff"
            legend.alignment: Qt.AlignBottom
            margins.top: 4; margins.bottom: 4; margins.left: 4; margins.right: 4

            BarCategoryAxis {
                id: areaAxisX
                categories: (root.categories && root.categories.length > 0) ? root.categories : ["-"]
            }

            ValueAxis {
                id: areaAxisY
                min: 0
                max: root._computeAxisMax()
                labelFormat: "%.0f"
            }

            AreaSeries {
                id: areaSeries1
                name: root.series1Name
                axisX: areaAxisX
                axisY: areaAxisY
                color: "#553b82f6"
                borderColor: "#2563eb"
                borderWidth: 2.5
                upperSeries: LineSeries { id: areaUpper1 }
                onClicked: (point) => root._emitPointClick(point, root.series1Name, root.series1Values)
            }

            AreaSeries {
                id: areaSeries2
                name: root.series2Name
                axisX: areaAxisX
                axisY: areaAxisY
                color: "#6610b981"
                borderColor: "#059669"
                borderWidth: 2.5
                visible: root.series2Values && root.series2Values.length > 0
                upperSeries: LineSeries { id: areaUpper2 }
                onClicked: (point) => root._emitPointClick(point, root.series2Name, root.series2Values)
            }

            function rebuildSeries() {
                areaAxisX.categories = (root.categories && root.categories.length > 0) ? root.categories : ["-"]
                areaAxisY.max = root._computeAxisMax()
                areaUpper1.clear()
                areaUpper2.clear()
                const v1 = root.series1Values || []
                for (let i = 0; i < v1.length; ++i)
                    areaUpper1.append(i, Number(v1[i]) || 0)
                const v2 = root.series2Values || []
                for (let j = 0; j < v2.length; ++j)
                    areaUpper2.append(j, Number(v2[j]) || 0)
            }
        }
    }

    // ---------------- 4. 饼图 ----------------
    Component {
        id: pieComp
        ChartView {
            title: root.chartTitle
            antialiasing: true
            theme: root.darkTheme ? ChartView.ChartThemeDark : ChartView.ChartThemeLight
            backgroundColor: root.darkTheme ? "#1e293b" : "#ffffff"
            legend.alignment: Qt.AlignRight
            margins.top: 4; margins.bottom: 4; margins.left: 4; margins.right: 4

            PieSeries {
                id: pieSeries
                size: 0.74
                holeSize: 0.26
                onClicked: (slice) => {
                    if (!slice)
                        return
                    slice.exploded = !slice.exploded
                    root.itemClicked(slice.label, slice.value)
                }
            }

            function rebuildSeries() {
                pieSeries.clear()
                const cats = root.categories || []
                const vals = root.series1Values || []
                const n = Math.min(cats.length, vals.length)
                for (let i = 0; i < n; ++i) {
                    const v = Math.max(0, Number(vals[i]) || 0)
                    const sl = pieSeries.append(cats[i] + " " + v, v)
                    sl.color = root._piePalette[i % root._piePalette.length]
                    sl.labelVisible = true
                    sl.borderColor = root.darkTheme ? "#1e293b" : "#ffffff"
                    sl.borderWidth = 2
                    sl.explodeDistanceFactor = 0.06
                    if (i === 0)
                        sl.exploded = true
                }
            }
        }
    }
}
