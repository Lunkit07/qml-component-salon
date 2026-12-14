import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import FluentUI

// ============================================================================
// FluOrderTimeline —— 基于 FluentUI FluTimeline 封装的物流/进度时间轴组件（所属模块：SalonFluent）
// 其他项目用法：import SalonFluent
// ============================================================================
Rectangle {
    id: root
    implicitWidth: 380
    implicitHeight: 340
    radius: 8
    color: FluTheme.dark ? "#202023" : "#ffffff"
    border.color: FluTheme.dark ? "#38383d" : "#e2e8f0"

    // 时间轴节点数组：[{ time: "2026-05-12 14:20", text: "派送员王师傅正在派件中" }, ...]
    property var events: []
    // 对齐模式：FluTimelineType.Left | FluTimelineType.Alternate | FluTimelineType.Right
    property int timelineMode: FluTimelineType.Left

    readonly property int eventCount: _currentEvents.length

    signal eventPrepended(string timeStr, string text)
    signal eventsReset()

    property var _initialSnapshot: []
    property var _currentEvents: []
    property bool _ready: false

    ListModel {
        id: timelineModel
    }

    onEventsChanged: {
        if (_ready) {
            _initialSnapshot = _cloneList(events)
            _currentEvents = _cloneList(events)
            _rebuildModel()
        }
    }

    Connections {
        target: FluTheme
        function onDarkChanged() {
            if (root._ready)
                root._rebuildModel()
        }
        function onPrimaryColorChanged() {
            if (root._ready)
                root._rebuildModel()
        }
    }

    Component.onCompleted: {
        _initialSnapshot = _cloneList(events)
        _currentEvents = _cloneList(events)
        _ready = true
        Qt.callLater(_rebuildModel)
    }

    function _cloneList(list) {
        const arr = []
        if (!list) return arr
        for (let i = 0; i < list.length; ++i) {
            const item = list[i]
            if (typeof item === "string") {
                arr.push({ time: "", text: item })
            } else if (item) {
                arr.push({
                    time: item.time !== undefined ? String(item.time) : (item.timeStr !== undefined ? String(item.timeStr) : ""),
                    text: item.text !== undefined ? String(item.text) : ""
                })
            }
        }
        return arr
    }

    function _escapeHtml(str) {
        return String(str)
            .replace(/&/g, "&amp;")
            .replace(/</g, "&lt;")
            .replace(/>/g, "&gt;")
    }

    function _formatRichItem(item, isLatest) {
        const timeColor = isLatest
            ? "#16a34a"
            : (FluTheme.dark ? "#a1a1aa" : "#64748b")
        const textColor = isLatest
            ? (FluTheme.dark ? "#ffffff" : "#0f172a")
            : (FluTheme.dark ? "#d4d4d8" : "#334155")
        const badge = isLatest
            ? "<span style='color:#16a34a; font-weight:bold;'>[最新进展] </span>"
            : ""
        const timeHtml = item.time
            ? ("<span style='font-size:12px; color:" + timeColor + ";'>" + _escapeHtml(item.time) + "</span><br/>")
            : ""
        const bodyWeight = isLatest ? "font-weight:bold;" : ""
        const bodyHtml = "<span style='font-size:13px; color:" + textColor + "; " + bodyWeight + "'>"
            + badge + _escapeHtml(item.text) + "</span>"
        return timeHtml + bodyHtml
    }

    function _rebuildModel() {
        if (!_ready) return
        timelineModel.clear()
        for (let i = 0; i < _currentEvents.length; ++i) {
            // 注意：不传 lable 字段，避免 FluTimeline 内部 hasLable 恒为 true 导致 Left/Right 模式失效
            timelineModel.append({
                text: _formatRichItem(_currentEvents[i], i === 0)
            })
        }
    }

    function prependEvent(timeStr, text) {
        const cleanText = String(text || "").trim()
        if (cleanText.length === 0) return
        let cleanTime = String(timeStr || "").trim()
        if (cleanTime.length === 0) {
            const now = new Date()
            const pad = n => (n < 10 ? "0" + n : String(n))
            cleanTime = pad(now.getMonth() + 1) + "-" + pad(now.getDate()) + " "
                + pad(now.getHours()) + ":" + pad(now.getMinutes()) + ":" + pad(now.getSeconds())
        }
        const entry = { time: cleanTime, text: cleanText }
        _currentEvents = [entry].concat(_currentEvents)
        _rebuildModel()
        timelineFlick.contentY = 0
        eventPrepended(cleanTime, cleanText)
    }

    function resetEvents() {
        _currentEvents = _cloneList(_initialSnapshot)
        _rebuildModel()
        timelineFlick.contentY = 0
        eventsReset()
    }

    Flickable {
        id: timelineFlick
        anchors.fill: parent
        anchors.margins: 14
        contentWidth: width
        contentHeight: Math.max(height, innerTimeline.implicitHeight + 12)
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

        FluTimeline {
            id: innerTimeline
            x: 4
            y: 6
            width: Math.max(120, timelineFlick.width - 16)
            mode: root.timelineMode
            model: timelineModel
            visible: timelineModel.count > 0
        }

        FluText {
            anchors.centerIn: parent
            visible: timelineModel.count === 0
            text: "暂无时间轴记录"
            color: FluTheme.dark ? "#71717a" : "#94a3b8"
        }
    }
}
