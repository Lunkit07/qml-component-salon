import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import FluentUI

// ============================================================================
// FluBizChart —— 基于 FluentUI FluChart (Chart.js) 封装的动态统计图表卡片（所属模块：SalonFluent）
// 其他项目用法：import SalonFluent
// ============================================================================
Rectangle {
    id: root
    implicitWidth: 420
    implicitHeight: 340
    radius: 10
    color: FluTheme.dark ? "#202023" : "#ffffff"
    border.color: FluTheme.dark ? "#38383d" : "#e2e8f0"

    // 图表类型："doughnut" | "pie" | "bar" | "line" | "radar"
    property string chartType: "doughnut"
    property string title: ""
    property string subtitle: ""
    property var labels: []
    property var values: []
    property var secondValues: []
    property string seriesName: "数值"
    property string secondSeriesName: "对比系列"
    property string valuePrefix: ""
    property string valueSuffix: ""

    // 顶部右侧额外插槽（例如放图表类型切换按钮）
    property alias headerExtra: extraSlot.data

    readonly property real totalValue: {
        let sum = 0
        for (let i = 0; i < (values ? values.length : 0); ++i)
            sum += (Number(values[i]) || 0)
        return sum
    }

    signal itemValueChanged(int index, string label, real newValue)
    signal dataAppended(string label, real value)

    readonly property var _colorPalette: [
        "#3b82f6", "#10b981", "#f59e0b", "#ef4444",
        "#8b5cf6", "#06b6d4", "#ec4899", "#84cc16",
        "#f97316", "#6366f1"
    ]

    property bool _ready: false

    onChartTypeChanged: if (_ready) _syncChart()
    onLabelsChanged: if (_ready) _syncChart()
    onValuesChanged: if (_ready) _syncChart()
    onSecondValuesChanged: if (_ready) _syncChart()
    onSeriesNameChanged: if (_ready) _syncChart()
    onSecondSeriesNameChanged: if (_ready) _syncChart()

    Connections {
        target: FluTheme
        function onDarkChanged() {
            if (root._ready)
                root._syncChart()
        }
    }

    Component.onCompleted: {
        _ready = true
        Qt.callLater(_syncChart)
    }

    function _hexToRgba(hex, alpha) {
        const h = String(hex).replace("#", "")
        if (h.length !== 6) return "rgba(59, 130, 246, " + alpha + ")"
        const r = parseInt(h.substring(0, 2), 16)
        const g = parseInt(h.substring(2, 4), 16)
        const b = parseInt(h.substring(4, 6), 16)
        return "rgba(" + r + ", " + g + ", " + b + ", " + alpha + ")"
    }

    function _buildChartData() {
        const lbls = []
        const vals1 = []
        const count = labels ? labels.length : 0
        for (let i = 0; i < count; ++i) {
            lbls.push(String(labels[i]))
            vals1.push(values && i < values.length ? (Number(values[i]) || 0) : 0)
        }

        const isPieLike = (chartType === "doughnut" || chartType === "pie")
        const isLineOrRadar = (chartType === "line" || chartType === "radar")
        const bgColors = []
        const bdColors = []
        for (let i = 0; i < count; ++i) {
            const baseHex = _colorPalette[i % _colorPalette.length]
            bgColors.push(isPieLike ? _hexToRgba(baseHex, 0.88) : _hexToRgba(baseHex, 0.78))
            bdColors.push(isPieLike ? (FluTheme.dark ? "#202023" : "#ffffff") : baseHex)
        }

        const ds1 = {
            label: seriesName,
            data: vals1,
            backgroundColor: isLineOrRadar ? _hexToRgba("#3b82f6", 0.18) : bgColors,
            borderColor: isLineOrRadar ? "#3b82f6" : bdColors,
            borderWidth: isLineOrRadar ? 2.5 : (isPieLike ? 2 : 1.5),
            pointBackgroundColor: "#3b82f6",
            pointBorderColor: "#ffffff",
            pointRadius: chartType === "line" ? 4 : 3,
            fill: isLineOrRadar
        }

        const datasets = [ds1]

        if (secondValues && secondValues.length > 0 && !isPieLike) {
            const vals2 = []
            for (let i = 0; i < count; ++i) {
                vals2.push(i < secondValues.length ? (Number(secondValues[i]) || 0) : 0)
            }
            datasets.push({
                label: secondSeriesName,
                data: vals2,
                backgroundColor: isLineOrRadar ? _hexToRgba("#10b981", 0.16) : _hexToRgba("#10b981", 0.78),
                borderColor: "#10b981",
                borderWidth: isLineOrRadar ? 2.5 : 1.5,
                pointBackgroundColor: "#10b981",
                pointBorderColor: "#ffffff",
                pointRadius: chartType === "line" ? 4 : 3,
                fill: isLineOrRadar
            })
        }

        return {
            labels: lbls,
            datasets: datasets
        }
    }

    function _buildChartOptions() {
        const textCol = FluTheme.dark ? "#e4e4e7" : "#334155"
        const subCol = FluTheme.dark ? "#a1a1aa" : "#64748b"
        const gridCol = FluTheme.dark ? "rgba(255, 255, 255, 0.10)" : "rgba(15, 23, 42, 0.08)"
        const isPieLike = (chartType === "doughnut" || chartType === "pie")

        const opts = {
            maintainAspectRatio: false,
            legend: {
                display: true,
                position: isPieLike ? "right" : "top",
                labels: {
                    fontColor: textCol,
                    fontSize: 12,
                    boxWidth: 12,
                    padding: 12
                }
            },
            tooltips: {
                enabled: true,
                mode: isPieLike ? "nearest" : "index",
                intersect: isPieLike
            }
        }

        if (chartType === "doughnut") {
            opts.cutoutPercentage = 58
        } else if (chartType === "bar" || chartType === "line") {
            opts.scales = {
                xAxes: [{
                    gridLines: { color: gridCol, zeroLineColor: gridCol },
                    ticks: { fontColor: subCol, fontSize: 11 }
                }],
                yAxes: [{
                    gridLines: { color: gridCol, zeroLineColor: gridCol },
                    ticks: { beginAtZero: true, fontColor: subCol, fontSize: 11 }
                }]
            }
        } else if (chartType === "radar") {
            opts.scale = {
                ticks: { beginAtZero: true, fontColor: subCol, backdropColor: "transparent" },
                pointLabels: { fontColor: textCol, fontSize: 12 },
                gridLines: { color: gridCol },
                angleLines: { color: gridCol }
            }
        }

        return opts
    }

    function _syncChart() {
        if (!_ready) return
        // 传入全新的 JS 对象引用，确保 FluChart.onPaint 重新构建对应 chartType 并播放平滑过渡动画
        innerChart.chartType = root.chartType
        innerChart.chartOptions = _buildChartOptions()
        innerChart.chartData = _buildChartData()
        innerChart.chartAnimationProgress = 0.08
        innerChart.requestPaint()
    }

    function setItemValue(index, val) {
        if (!values || index < 0 || index >= values.length) return
        const next = values.slice()
        const num = Number(val) || 0
        next[index] = num
        values = next
        const lbl = (labels && index < labels.length) ? String(labels[index]) : ""
        itemValueChanged(index, lbl, num)
    }

    function appendData(label, val, secondVal) {
        const cleanLabel = String(label || "").trim()
        if (cleanLabel.length === 0) return
        const num = Number(val) || 0
        const nextLabels = (labels ? labels.slice() : []).concat([cleanLabel])
        const nextValues = (values ? values.slice() : []).concat([num])
        if (secondValues && secondValues.length > 0) {
            const num2 = secondVal !== undefined ? (Number(secondVal) || 0) : Math.round(num * 0.3)
            secondValues = secondValues.slice().concat([num2])
        }
        labels = nextLabels
        values = nextValues
        dataAppended(cleanLabel, num)
    }

    function resetData(newLabels, newValues, newSecondValues) {
        labels = newLabels ? newLabels.slice() : []
        values = newValues ? newValues.slice() : []
        secondValues = newSecondValues ? newSecondValues.slice() : []
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 8

        RowLayout {
            Layout.fillWidth: true
            spacing: 8
            visible: root.title !== "" || extraSlot.children.length > 0

            Column {
                spacing: 2
                FluText {
                    text: root.title
                    font.pixelSize: 14
                    font.bold: true
                }
                FluText {
                    visible: root.subtitle !== ""
                    text: root.subtitle
                    font.pixelSize: 11
                    color: FluTheme.dark ? "#a1a1aa" : "#64748b"
                }
            }

            Rectangle {
                visible: (root.chartType === "doughnut" || root.chartType === "pie") && root.values.length > 0
                height: 22
                width: sumTxt.implicitWidth + 14
                radius: 11
                color: FluTheme.dark ? "#27272a" : "#eff6ff"
                border.color: FluTheme.dark ? "#3f3f46" : "#bfdbfe"
                Text {
                    id: sumTxt
                    anchors.centerIn: parent
                    text: "合计 " + root.valuePrefix + Math.round(root.totalValue) + root.valueSuffix
                    font.pixelSize: 11
                    font.bold: true
                    color: FluTheme.primaryColor
                }
            }

            Item { Layout.fillWidth: true }

            Row {
                id: extraSlot
                spacing: 4
            }
        }

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            FluChart {
                id: innerChart
                anchors.fill: parent
                animationDuration: 340
                animationEasingType: Easing.OutCubic
                chartType: root.chartType
                chartData: ({ labels: [], datasets: [] })
                chartOptions: ({ maintainAspectRatio: false })
            }
        }
    }
}
