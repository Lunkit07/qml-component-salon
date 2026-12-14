import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import FluentUI

// ============================================================================
// FluLiveMonitor —— 基于 FluentUI TimePlot (QCustomPlot) 封装的双通道实时性能监控曲线（所属模块：SalonFluent）
// 其他项目用法：import SalonFluent
// ============================================================================
Rectangle {
    id: root
    implicitWidth: 560
    implicitHeight: 300
    radius: 10
    color: FluTheme.dark ? "#1e1e22" : "#ffffff"
    border.color: FluTheme.dark ? "#38383d" : "#e2e8f0"

    property bool running: true
    property int refreshInterval: 80
    property int timeWindowSeconds: 20

    property string ch1Name: "CPU 使用率 (%)"
    property string ch2Name: "内存占用率 (%)"
    property bool ch1Visible: true
    property bool ch2Visible: true
    property color ch1Color: "#0ea5e9"
    property color ch2Color: "#10b981"

    property real latestCh1: 28.5
    property real latestCh2: 54.2

    signal sampleUpdated(real ch1Value, real ch2Value)
    signal spikeTriggered()

    // 内部波形模拟状态与飙升波峰剩余能量
    property real _phase: 0.0
    property real _spikeBoost: 0.0
    property int _spikeHoldTicks: 0
    property bool _ready: false

    onCh1VisibleChanged: _syncGraphStyles()
    onCh2VisibleChanged: _syncGraphStyles()
    onCh1ColorChanged: _syncGraphStyles()
    onCh2ColorChanged: _syncGraphStyles()
    onCh1NameChanged: _syncGraphStyles()
    onCh2NameChanged: _syncGraphStyles()

    Connections {
        target: FluTheme
        function onDarkChanged() {
            root._applyThemeColors()
        }
    }

    Component.onCompleted: {
        livePlot.addGraph("ch1")
        livePlot.addGraph("ch2")
        _ready = true
        _applyThemeColors()
        _syncGraphStyles()
        _prefillHistory()
    }

    function _secondsSinceMidnight() {
        const now = new Date()
        return now.getHours() * 3600 + now.getMinutes() * 60 + now.getSeconds() + now.getMilliseconds() / 1000.0
    }

    function _applyThemeColors() {
        if (!_ready) return
        const bg = FluTheme.dark ? "#1e1e22" : "#ffffff"
        const lbl = FluTheme.dark ? "#d4d4d8" : "#334155"
        const axisBase = FluTheme.dark ? "#52525b" : "#94a3b8"
        const gridCol = FluTheme.dark ? "#2e2e36" : "#e2e8f0"

        livePlot.backgroundColor = bg
        livePlot.labelColor = lbl
        livePlot.baseColor = axisBase
        if (livePlot.xAxis && livePlot.xAxis.grid) {
            livePlot.xAxis.grid.visible = true
            livePlot.xAxis.grid.lineColor = gridCol
        }
        if (livePlot.yAxis && livePlot.yAxis.grid) {
            livePlot.yAxis.grid.visible = true
            livePlot.yAxis.grid.lineColor = gridCol
        }
        if (livePlot.yAxis) {
            livePlot.yAxis.label = "占用率 (%)"
            livePlot.yAxis.setRange(0, 100)
        }
        livePlot.requestRepaint()
    }

    function _syncGraphStyles() {
        if (!_ready) return
        const gMap = livePlot.graphs
        const g1 = gMap ? gMap["ch1"] : null
        const g2 = gMap ? gMap["ch2"] : null
        if (g1) {
            g1.name = root.ch1Name
            g1.visible = root.ch1Visible
            g1.antialiased = true
            g1.graphWidth = 2
            g1.graphColor = root.ch1Color
        }
        if (g2) {
            g2.name = root.ch2Name
            g2.visible = root.ch2Visible
            g2.antialiased = true
            g2.graphWidth = 2
            g2.graphColor = root.ch2Color
        }
        livePlot.requestRepaint()
    }

    function _nextSamplePair(stepPhase) {
        _phase += stepPhase
        if (_spikeHoldTicks > 0) {
            _spikeHoldTicks -= 1
            _spikeBoost = Math.min(64.0, _spikeBoost + 14.0)
        } else if (_spikeBoost > 0.2) {
            _spikeBoost *= 0.88
        } else {
            _spikeBoost = 0.0
        }

        const baseCpu = 27.0 + 8.5 * Math.sin(_phase * 0.9) + 4.2 * Math.cos(_phase * 2.3) + (Math.random() - 0.5) * 4.5
        const cpu = Math.max(4.0, Math.min(98.5, baseCpu + _spikeBoost))

        const memSpike = _spikeBoost * 0.22
        const baseMem = 54.0 + 3.2 * Math.sin(_phase * 0.35 + 1.1) + (Math.random() - 0.5) * 1.4
        const mem = Math.max(15.0, Math.min(95.0, baseMem + memSpike))

        return { ch1: Math.round(cpu * 10) / 10, ch2: Math.round(mem * 10) / 10 }
    }

    function _prefillHistory() {
        const gMap = livePlot.graphs
        const g1 = gMap ? gMap["ch1"] : null
        const g2 = gMap ? gMap["ch2"] : null
        if (!g1 || !g2) return

        const nowSec = _secondsSinceMidnight()
        const count = 25
        const stepSec = root.timeWindowSeconds / count
        let lastPair = { ch1: 28.5, ch2: 54.2 }
        for (let i = count; i >= 0; --i) {
            const t = nowSec - i * stepSec
            lastPair = _nextSamplePair(0.26)
            g1.addData(t, lastPair.ch1)
            g2.addData(t, lastPair.ch2)
        }
        root.latestCh1 = lastPair.ch1
        root.latestCh2 = lastPair.ch2
        if (livePlot.xAxis)
            livePlot.xAxis.setRange(nowSec - root.timeWindowSeconds, nowSec)
        if (livePlot.yAxis)
            livePlot.yAxis.setRange(0, 100)
        livePlot.requestRepaint()
    }

    function triggerSpike() {
        _spikeHoldTicks = Math.max(14, Math.round(2200 / Math.max(30, refreshInterval)))
        _spikeBoost = Math.max(_spikeBoost, 48.0)
        if (!running) {
            // 若当前处于暂停状态，立即补采一个高负载点并刷新画面
            const pair = _nextSamplePair(0.25)
            latestCh1 = pair.ch1
            latestCh2 = pair.ch2
            livePlot.addCurrentTimeValue("ch1", pair.ch1)
            livePlot.addCurrentTimeValue("ch2", pair.ch2)
            livePlot.updatePlot()
        }
        spikeTriggered()
    }

    function clearCurves() {
        const gMap = livePlot.graphs
        if (gMap && gMap["ch1"]) gMap["ch1"].clearData()
        if (gMap && gMap["ch2"]) gMap["ch2"].clearData()
        _spikeBoost = 0
        _spikeHoldTicks = 0
        livePlot.updatePlot()
    }

    function resetRange() {
        const nowSec = _secondsSinceMidnight()
        if (livePlot.xAxis)
            livePlot.xAxis.setRange(nowSec - root.timeWindowSeconds, nowSec)
        if (livePlot.yAxis)
            livePlot.yAxis.setRange(0, 100)
        livePlot.updatePlot()
    }

    Timer {
        id: sampleTimer
        interval: Math.max(25, root.refreshInterval)
        running: root.running && root._ready
        repeat: true
        onTriggered: {
            const pair = root._nextSamplePair(0.24)
            root.latestCh1 = pair.ch1
            root.latestCh2 = pair.ch2
            livePlot.addCurrentTimeValue("ch1", pair.ch1)
            livePlot.addCurrentTimeValue("ch2", pair.ch2)
            root.sampleUpdated(pair.ch1, pair.ch2)
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 10
        spacing: 6

        // 顶部图例与状态指示栏
        RowLayout {
            Layout.fillWidth: true
            spacing: 14

            Row {
                spacing: 6
                visible: root.ch1Visible
                Rectangle { width: 12; height: 4; radius: 2; color: root.ch1Color; anchors.verticalCenter: parent.verticalCenter }
                FluText { text: root.ch1Name + "：" + root.latestCh1.toFixed(1) + "%"; font.pixelSize: 12; font.bold: true }
            }

            Row {
                spacing: 6
                visible: root.ch2Visible
                Rectangle { width: 12; height: 4; radius: 2; color: root.ch2Color; anchors.verticalCenter: parent.verticalCenter }
                FluText { text: root.ch2Name + "：" + root.latestCh2.toFixed(1) + "%"; font.pixelSize: 12; font.bold: true }
            }

            Item { Layout.fillWidth: true }

            FluText {
                text: (root.running ? "● 实时采集中 (" + root.refreshInterval + "ms)" : "⏸ 已暂停采样") + " · 时间窗 " + root.timeWindowSeconds + "s"
                font.pixelSize: 11
                color: root.running ? "#10b981" : "#f59e0b"
            }
        }

        // QCustomPlot 高刷实时时间曲线核心区
        TimePlot {
            id: livePlot
            Layout.fillWidth: true
            Layout.fillHeight: true
            // 注：TimePlot.cpp 内部 m_currentTimeKey 单位为秒，因此 plotTimeRangeInMilliseconds 实际对应秒数
            plotTimeRangeInMilliseconds: root.timeWindowSeconds
            initialYRange: ({ lower: 0, upper: 100 })
            paused: !root.running
            refreshMs: root.running ? Math.max(30, root.refreshInterval) : 3600000
        }
    }
}
