import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

// ============================================================================
// CsStyleCompareBoard —— 汇总 Qt 六套内置控件外观的 3×2 实时对比看板（所属模块：SalonQt）
// 统一双向绑定 sampleText / progressValue，直观同屏对比 Basic / Fusion / Material / Universal / Imagine / Windows
// ============================================================================
Rectangle {
    id: board

    property string sampleText: "你好，Qt 6 六种内置外观！"
    property real progressValue: 0.64
    property bool controlsEnabled: true
    property bool darkPreview: false

    signal actionTriggered(string styleName, string detail)

    implicitWidth: 880
    implicitHeight: 530
    radius: 12
    color: darkPreview ? "#0f172a" : "#f1f5f9"
    border.color: darkPreview ? "#334155" : "#e2e8f0"
    border.width: 1
    clip: true

    Flickable {
        id: flick
        anchors.fill: parent
        anchors.margins: 10
        contentWidth: width
        contentHeight: Math.max(height, grid.implicitHeight)
        boundsBehavior: Flickable.StopAtBounds
        clip: true
        ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

        GridLayout {
            id: grid
            width: flick.width
            columns: 3
            columnSpacing: 10
            rowSpacing: 10

            CsStyleBasicCard {
                Layout.fillWidth: true
                Layout.fillHeight: true
                sampleText: board.sampleText
                progressValue: board.progressValue
                controlsEnabled: board.controlsEnabled
                darkPreview: board.darkPreview
                onSampleTextEdited: (txt) => { board.sampleText = txt }
                onProgressMoved: (val) => { board.progressValue = val }
                onActionTriggered: (st, d) => board.actionTriggered(st, d)
            }

            CsStyleFusionCard {
                Layout.fillWidth: true
                Layout.fillHeight: true
                sampleText: board.sampleText
                progressValue: board.progressValue
                controlsEnabled: board.controlsEnabled
                darkPreview: board.darkPreview
                onSampleTextEdited: (txt) => { board.sampleText = txt }
                onProgressMoved: (val) => { board.progressValue = val }
                onActionTriggered: (st, d) => board.actionTriggered(st, d)
            }

            CsStyleMaterialCard {
                Layout.fillWidth: true
                Layout.fillHeight: true
                sampleText: board.sampleText
                progressValue: board.progressValue
                controlsEnabled: board.controlsEnabled
                darkPreview: board.darkPreview
                onSampleTextEdited: (txt) => { board.sampleText = txt }
                onProgressMoved: (val) => { board.progressValue = val }
                onActionTriggered: (st, d) => board.actionTriggered(st, d)
            }

            CsStyleUniversalCard {
                Layout.fillWidth: true
                Layout.fillHeight: true
                sampleText: board.sampleText
                progressValue: board.progressValue
                controlsEnabled: board.controlsEnabled
                darkPreview: board.darkPreview
                onSampleTextEdited: (txt) => { board.sampleText = txt }
                onProgressMoved: (val) => { board.progressValue = val }
                onActionTriggered: (st, d) => board.actionTriggered(st, d)
            }

            CsStyleImagineCard {
                Layout.fillWidth: true
                Layout.fillHeight: true
                sampleText: board.sampleText
                progressValue: board.progressValue
                controlsEnabled: board.controlsEnabled
                darkPreview: board.darkPreview
                onSampleTextEdited: (txt) => { board.sampleText = txt }
                onProgressMoved: (val) => { board.progressValue = val }
                onActionTriggered: (st, d) => board.actionTriggered(st, d)
            }

            CsStyleWindowsCard {
                Layout.fillWidth: true
                Layout.fillHeight: true
                sampleText: board.sampleText
                progressValue: board.progressValue
                controlsEnabled: board.controlsEnabled
                darkPreview: board.darkPreview
                onSampleTextEdited: (txt) => { board.sampleText = txt }
                onProgressMoved: (val) => { board.progressValue = val }
                onActionTriggered: (st, d) => board.actionTriggered(st, d)
            }
        }
    }
}
