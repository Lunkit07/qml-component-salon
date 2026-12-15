import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Qt.labs.qmlmodels
import LunkitUI
import LunkitUI.Controls
import LunkitUI.Views
import "../.."

// LunkitUI 数据表格与二维表格视图控件演示页：LkDataTable / LkTableView / LkTableItemDelegate
ControlShowcase {
    id: page
    controlName: "LkDataTable / LkTableView / LkTableItemDelegate"
    moduleUri: "LunkitUI.Views"
    brief: "提供轻量级 JSON 列定义驱动数据表（LkDataTable，支持自定义行代理）与高性能二维虚拟化表格视图（LkTableView）"
    demoHeight: 465
    sourceFiles: [
        "controls/LunkitUI/qml/Views/LkDataTable.qml",
        "controls/LunkitUI/qml/Views/LkTableView.qml",
        "controls/LunkitUI/qml/Views/LkTableItemDelegate.qml"
    ]


    guidePoints: [
        "【轻量级 JSON 驱动表格 LkDataTable】左侧直接传入 columns 列数组与 JS 对象数组 model，默认自动渲染文本列；通过 rowDelegate 可自由定制状态开关、标签与删除按钮，适合几十行以内的规则或参数表。",
        "【高性能二维虚拟化表格 LkTableView】右侧基于 Qt Quick TableView + LkTableItemDelegate，支持隔行斑马纹、整行鼠标悬浮高亮（tableCurrentHoverRow）、单击行选中与超长文本悬浮气泡（LkToolTip）。",
        "【实时增删互动】点击左侧『+ 新增判定规则』或行末『删除』，以及点击右侧任意单元格或悬停第二列超长描述文本体验两种表格分工。"
    ]

    codeExample: `// 前置条件：CMake 链接 LunkitUIplugin，且 main.cpp 调用 LunkitUI::registerTypes(&engine)
import QtQuick
import Qt.labs.qmlmodels
import LunkitUI.Views
import LunkitUI.Controls

Row {
    spacing: 16

    // 1. 轻量级列定义驱动数据表（适合配置规则列表）
    LkDataTable {
        width: 380; height: 240
        columns: [
            { text: "规则名称", key: "name", fillWidth: true },
            { text: "阈值", key: "limit", width: 90 },
            { text: "动作", key: "action", width: 80 }
        ]
        model: [
            { name: "划痕面积上限", limit: "1.20 mm²", action: "判 NG" },
            { name: "极耳宽度公差", limit: "±0.08 mm", action: "告警" }
        ]
    }

    // 2. 高性能二维虚拟化表格视图（适合海量检测记录）
    LkTableView {
        id: tv
        width: 420; height: 240
        rowHeightProvider: () => 34
        columnWidthProvider: () => 140
        model: TableModel {
            TableModelColumn { display: "col1" }
            TableModelColumn { display: "col2" }
            rows: [ { col1: "帧 #1001", col2: "OK · 耗时 11.4ms" } ]
        }
        delegate: LkTableItemDelegate {
            textRole: "display"
            tableCurrentRow: tv.currentRow
        }
    }
}`

    apiList: [
        { name: "LkDataTable.columns / model", kind: "属性 (array)", desc: "列定义 [{text, key, width, fillWidth}] 与行对象数组；为空时自动显示 emptyText 提示" },
        { name: "LkDataTable.rowDelegate", kind: "属性 (Component)", desc: "可选自定义行组件（接收 modelData），不设置时使用内置纯文本紧凑行代理" },
        { name: "LkTableView.hoverIndex", kind: "属性 (QModelIndex)", desc: "配合 MouseArea.cellAtPosition 记录当前鼠标所在单元格，实现整行联动悬浮高亮" },
        { name: "LkTableItemDelegate.tableCurrentRow", kind: "属性 (int)", desc: "绑定 tableView.currentRow 后整行呈现 CustStyle.bgColorTableSelect (#CCE4FD) 选中底色" },
        { name: "LkTableItemDelegate.isAlterRowChangeColor", kind: "属性 (bool)", desc: "是否启用奇偶隔行变色斑马纹，默认为 true" }
    ]

    property int nextRuleSeq: 5
    property var ruleRows: [
        { id: 1, name: "表面划痕长度上限", threshold: ">= 2.50 mm", level: "直接判 NG", active: true },
        { id: 2, name: "气泡缺陷面积阈值", threshold: ">= 0.80 mm²", level: "直接判 NG", active: true },
        { id: 3, name: "极耳对齐偏移公差", threshold: ">= 0.12 mm", level: "声光预警", active: true },
        { id: 4, name: "边缘微暗斑置信度", threshold: ">= 0.65", level: "仅记录日志", active: false }
    ]

    RowLayout {
        anchors.fill: parent
        spacing: 14

        // ================ 左侧：列驱动自定义行代理表 LkDataTable ================
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 490
            radius: 8
            color: "#ffffff"
            border.color: "#e2e8f0"

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 10

                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        text: "📊 列驱动规则配置表 (LkDataTable)"
                        font.pixelSize: 14
                        font.bold: true
                        color: "#0f172a"
                    }
                    Item { Layout.fillWidth: true }
                    LkSecondBtn {
                        height: 28
                        text: "清空测试空态"
                        visible: page.ruleRows.length > 0
                        onClicked: {
                            page.ruleRows = []
                            page.lastEvent = "已清空 LkDataTable，展示 emptyText 空状态提示"
                        }
                    }
                    LkPrimaryBtn {
                        height: 28
                        text: "+ 新增规则"
                        onClicked: {
                            var next = page.ruleRows.slice()
                            const seq = page.nextRuleSeq++
                            next.push({
                                id: seq,
                                name: "自定义检测规则 #" + seq,
                                threshold: ">= " + (0.5 + (seq % 5) * 0.3).toFixed(2) + " mm",
                                level: seq % 2 === 0 ? "直接判 NG" : "声光预警",
                                active: true
                            })
                            page.ruleRows = next
                            page.lastEvent = "向 LkDataTable 新增了「自定义检测规则 #" + seq + "」"
                        }
                    }
                }

                LkDataTable {
                    id: ruleDataTable
                    Layout.fillWidth: true
                    Layout.preferredHeight: page.ruleRows.length > 0 ? Math.min(365, 34 + page.ruleRows.length * 42) : 84
                    rowHeight: 38
                    rowSpacing: 4
                    emptyText: "当前暂无缺陷判定规则，请点击右上角「+ 新增规则」添加"
                    columns: [
                        { text: "启用", width: 46 },
                        { text: "规则名称", fillWidth: true },
                        { text: "触发阈值", width: 96 },
                        { text: "处置等级", width: 84 },
                        { text: "操作", width: 64 }
                    ]
                    model: page.ruleRows

                    rowDelegate: Component {
                        Rectangle {
                            property var modelData: ({})
                            radius: 4
                            color: modelData.active ? "#ffffff" : "#f8fafc"
                            border.width: 1
                            border.color: "#e2e8f0"

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 6
                                anchors.rightMargin: 6
                                spacing: 4

                                Item {
                                    Layout.preferredWidth: 46
                                    Layout.fillHeight: true
                                    LkCheckBox {
                                        anchors.centerIn: parent
                                        checked: modelData.active === true
                                        onClicked: {
                                            var arr = page.ruleRows.slice()
                                            for (var i = 0; i < arr.length; ++i) {
                                                if (arr[i].id === modelData.id) {
                                                    arr[i] = Object.assign({}, arr[i], { active: checked })
                                                    break
                                                }
                                            }
                                            page.ruleRows = arr
                                            page.lastEvent = "规则「" + modelData.name + "」启用状态 -> " + checked
                                        }
                                    }
                                }

                                Text {
                                    Layout.fillWidth: true
                                    text: modelData.name || ""
                                    font.pixelSize: 12
                                    color: modelData.active ? "#0f172a" : "#94a3b8"
                                    elide: Text.ElideRight
                                }

                                Text {
                                    Layout.preferredWidth: 96
                                    text: modelData.threshold || ""
                                    font.family: "Consolas"
                                    font.pixelSize: 12
                                    color: "#334155"
                                }

                                Rectangle {
                                    Layout.preferredWidth: 80
                                    Layout.preferredHeight: 22
                                    radius: 4
                                    color: modelData.level === "直接判 NG" ? "#FEF2F2" : "#EFF6FF"
                                    Text {
                                        anchors.centerIn: parent
                                        text: modelData.level || ""
                                        font.pixelSize: 11
                                        font.bold: true
                                        color: modelData.level === "直接判 NG" ? "#DC2626" : "#0176F6"
                                    }
                                }

                                LkDeleteTextBtn {
                                    Layout.preferredWidth: 60
                                    leftRightPadding: 4
                                    text: "删除"
                                    onClicked: {
                                        page.ruleRows = page.ruleRows.filter(r => r.id !== modelData.id)
                                        page.lastEvent = "已从 LkDataTable 删除规则：「" + modelData.name + "」"
                                    }
                                }
                            }
                        }
                    }
                }

                Item { Layout.fillHeight: true }
            }
        }

        // ================ 右侧：高性能二维表格视图 LkTableView ================
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 490
            radius: 8
            color: "#ffffff"
            border.color: "#e2e8f0"

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 8

                Text {
                    text: "📑 二维虚拟化表格 (LkTableView + 整行悬浮 & 气泡提示)"
                    font.pixelSize: 14
                    font.bold: true
                    color: "#0f172a"
                }

                // 固定表头
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 34
                    color: CustStyle.bgColorTableHeader
                    border.color: CustStyle.bgColorTableBorder
                    Row {
                        anchors.fill: parent
                        Repeater {
                            model: [
                                { title: "批次帧号", w: 95 },
                                { title: "缺陷详情描述（悬停看完整气泡）", w: 205 },
                                { title: "耗时", w: 78 },
                                { title: "判定", w: 78 }
                            ]
                            delegate: Item {
                                required property var modelData
                                width: modelData.w
                                height: 34
                                Text {
                                    anchors.centerIn: parent
                                    text: modelData.title
                                    font.pixelSize: 12
                                    font.bold: true
                                    color: "#334155"
                                }
                            }
                        }
                    }
                }

                LkTableView {
                    id: resultTableView
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    readonly property var colWidths: [95, 205, 78, 78]
                    rowHeightProvider: function(row) { return 34 }
                    columnWidthProvider: function(col) { return colWidths[col] || 100 }

                    model: TableModel {
                        id: rawTableModel
                        TableModelColumn { display: "frameId" }
                        TableModelColumn { display: "detail" }
                        TableModelColumn { display: "cost" }
                        TableModelColumn { display: "judge" }
                        rows: [
                            { frameId: "#2026-01", detail: "正极极片左侧边缘检测到长 3.12mm 连续亮划痕（置信度 0.96）", cost: "11.2 ms", judge: "NG" },
                            { frameId: "#2026-02", detail: "表面平整无异常，极耳宽度 45.01mm", cost: "9.8 ms", judge: "OK" },
                            { frameId: "#2026-03", detail: "表面平整无异常，极耳宽度 44.99mm", cost: "10.1 ms", judge: "OK" },
                            { frameId: "#2026-04", detail: "涂布中部发现 2 处微小气泡颗粒，总面积 0.94mm² 超阈值", cost: "12.6 ms", judge: "NG" },
                            { frameId: "#2026-05", detail: "表面平整无异常，极耳宽度 45.00mm", cost: "9.5 ms", judge: "OK" },
                            { frameId: "#2026-06", detail: "极耳定位九点映射正常，边缘无毛刺漏金属", cost: "10.3 ms", judge: "OK" },
                            { frameId: "#2026-07", detail: "底部涂层边缘检出轻微暗斑（面积 0.42mm²，处于预警区间）", cost: "11.9 ms", judge: "WARN" },
                            { frameId: "#2026-08", detail: "表面平整无异常，极耳宽度 45.02mm", cost: "9.7 ms", judge: "OK" }
                        ]
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        acceptedButtons: Qt.NoButton
                        onPositionChanged: function(mouse) {
                            const cell = resultTableView.cellAtPosition(mouse.x, mouse.y)
                            resultTableView.hoverIndex = (cell.x >= 0 && cell.y >= 0)
                                                         ? resultTableView.modelIndex(cell)
                                                         : null
                        }
                        onExited: resultTableView.hoverIndex = null
                    }

                    delegate: LkTableItemDelegate {
                        id: cellDel
                        textRole: "display"
                        tableCurrentRow: resultTableView.currentRow
                        tableCurrentHoverRow: (typeof resultTableView.hoverIndex !== "object" || resultTableView.hoverIndex === null)
                                              ? -1 : resultTableView.hoverIndex.row
                        hoverEnabled: false
                        textColor: display === "NG" ? "#DC2626" : (display === "OK" ? "#16A34A" : CustStyle.textColorEmphasis)

                        onClicked: {
                            let idx = resultTableView.index(row, column)
                            resultTableView.selectionModel.setCurrentIndex(idx, ItemSelectionModel.Current)
                            page.lastEvent = "单击选中 LkTableView 第 " + (row + 1) + " 行第 " + (column + 1) + " 列：「" + display + "」"
                        }
                        onDoubleClicked: {
                            page.lastEvent = "双击 LkTableView 单元格 [" + row + "," + column + "]：「" + display + "」"
                        }

                        LkToolTip {
                            visible: resultTableView.hoverIndex === resultTableView.index(row, column) && String(display).length > 12
                            text: String(display)
                        }
                    }
                }
            }
        }
    }
}
