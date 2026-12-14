import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import SalonQt
import "../.."

// CsExcelTable 交互演示与说明页（通过 import SalonQt 引入控件）
ControlShowcase {
    id: page
    controlName: "CsExcelTable"
    moduleUri: "SalonQt"
    brief: "像 Excel 一样的电子表格控件：支持直接打字改内容、插入/删除行、单元格涂色、合并拆分、自动求和公式"
    demoHeight: 500

    guidePoints: [
        "【直接修改内容】双击任意格子（或再点一下当前选中的格子、或直接敲键盘打字、或在上方 fx 公式栏输入）都能直接改名称、单价、数量，后面的金额小计与底部总金额会自动重算。",
        "【插入与删除行】在顶部快捷输入框填好『物品名称、单价、数量』点『+ 添加这一行』，或点『在当前行上方插入空行 / 删除当前行』，表格内容立刻更新。",
        "【单元格涂色与合并】鼠标按住拖拽框选多个单元格后，点击『合并后居中』即可合并，点击『A 文字颜色 / ▦ 填充背景色』即可给单元格上色。",
        "【与真 Excel 互通】选中区域按 Ctrl+C / Ctrl+V 可直接和电脑上的 Microsoft Excel 互相复制粘贴；Ctrl+Z 随时撤销。"
    ]

    codeExample: `import QtQuick
import SalonQt   // 若单文件复制 CsExcelTable.qml 到同目录，删掉本行即可

CsExcelTable {
    id: sheet
    width: 820; height: 440   // 若作为子组件铺满父容器，可改为 anchors.fill: parent
    rows: 20
    columns: 8

    Component.onCompleted: {
        // 1. 批量加载二维表格数据（支持 =SUM / =AVERAGE / 四则运算公式）
        sheet.loadData([
            ["部门办公采购清单"],
            ["物品名称", "单价(元)", "数量", "小计(元)"],
            ["办公笔记本", 4500, 2, "=B3*C3"],
            ["高清显示器", 1200, 3, "=B4*C4"],
            ["合计金额", "", "", "=SUM(D3:D4)"]
        ])
        // 2. 合并标题单元格并设置绿色表头背景
        sheet.mergeRange(0, 0, 0, 3)
        sheet.setCellStyle(0, 0, { bg: "#217346", fg: "#ffffff", bold: true, size: 16, align: "center" })
    }

    onCellEdited: (row, column, text) => {
        console.log("用户修改了单元格:", sheet.cellName(row, column), "新内容:", text)
    }
}`

    apiList: [
        { name: "rows / columns", kind: "属性 (int)", desc: "表格总行数与总列数，默认 30 × 12" },
        { name: "readOnly", kind: "属性 (bool)", desc: "是否只读（开启后禁止修改单元格内容）" },
        { name: "loadData(array2D, r0, c0)", kind: "方法", desc: "把二维数组一次性填入表格，字符串以 '=' 开头即自动作为公式计算" },
        { name: "setCellText(r, c, text)", kind: "方法", desc: "修改指定行列的文本或公式（如 '=D3*E3'、'=SUM(F3:F8)'）" },
        { name: "setCellStyle(r, c, style)", kind: "方法", desc: "设置单元格样式：{ bg, fg, bold, italic, size, align, fmt }" },
        { name: "mergeRange(r1, c1, r2, c2)", kind: "方法", desc: "合并指定矩形范围的单元格；unmergeSelection() 取消当前选区合并" },
        { name: "insertRowAt(row, values)", kind: "方法", desc: "在指定行插入一行数据，下方内容自动下移；deleteRowAt(row) 删除指定行" },
        { name: "setBackground(color)", kind: "方法", desc: "给当前框选区域涂背景色；setForeground(color) 修改文字颜色" },
        { name: "toCsv() / toJson()", kind: "方法", desc: "导出为 CSV 文本或含完整颜色/合并信息的 JSON 字符串" },
        { name: "cellEdited(row, col, text)", kind: "信号", desc: "用户在界面上修改任意单元格内容后触发" }
    ]

    property int dataEndRow: 7   // 当前采购明细最后一行下标（0=大标题, 1=表头, 2..dataEndRow=明细, dataEndRow+1=合计）

    component ColorBtn: ToolButton {
        id: cpb
        property string label: "A"
        property color current: "#c00000"
        property bool fillMode: false
        signal picked(color c)
        implicitWidth: 42
        contentItem: Column {
            spacing: 1
            Text { anchors.horizontalCenter: parent.horizontalCenter; text: cpb.label; font.pixelSize: 13; font.bold: !cpb.fillMode; color: "#1e293b" }
            Rectangle { width: 20; height: 4; color: cpb.current; anchors.horizontalCenter: parent.horizontalCenter; border.color: "#94a3b8"; border.width: 0.5 }
        }
        onClicked: palPop.open()
        Popup {
            id: palPop
            y: cpb.height
            padding: 8
            readonly property var colors: [
                "#000000", "#475569", "#dc2626", "#ea580c", "#ca8a04", "#16a34a", "#0284c7", "#7c3aed",
                "#ffffff", "#f1f5f9", "#fee2e2", "#ffedd5", "#fef9c3", "#dcfce7", "#e0f2fe", "#f3e8ff"
            ]
            contentItem: Grid {
                columns: 8; spacing: 4
                Repeater {
                    model: palPop.colors
                    delegate: Rectangle {
                        required property string modelData
                        width: 22; height: 22; radius: 3; color: modelData
                        border.color: sm.containsMouse ? "#217346" : "#cbd5e1"
                        border.width: sm.containsMouse ? 2 : 1
                        MouseArea {
                            id: sm; anchors.fill: parent; hoverEnabled: true
                            onClicked: { cpb.current = parent.modelData; cpb.picked(parent.modelData); palPop.close() }
                        }
                    }
                }
            }
        }
    }

    function loadPurchaseDemo() {
        sheet.clearAll()
        sheet.rows = 22
        sheet.columns = 9
        page.dataEndRow = 7
        sheet.beginBatch()
        const widths = [54, 100, 150, 95, 90, 110, 160, 90, 90]
        for (let i = 0; i < widths.length; ++i) sheet.setColumnWidth(i, widths[i])
        sheet.setRowHeight(0, 38)

        sheet.loadData([
            ["2026 年部门办公用品采购预算清单（点击任意单元格可直接修改）"],
            ["序号", "物品分类", "物品名称", "单价(元)", "采购数量", "金额小计(元)", "用途备注"],
            [1, "电脑数码", "轻薄办公笔记本", 4500, 2, "=D3*E3", "新入职同事配发"],
            [2, "",         "27寸高清显示器", 1200, 3, "=D4*E4", "双屏办公提升效率"],
            [3, "办公家具", "人体工学办公椅", 680,  4, "=D5*E5", "替换会议室旧椅"],
            [4, "",         "电动升降办公桌", 1500, 2, "=D6*E6", "站立办公区使用"],
            [5, "日常耗材", "A4 打印纸(整箱)", 120, 5, "=D7*E7", "日常文档打印"],
            [6, "",         "无线静音鼠标",   89,   6, "=D8*E8", "公共备品库补充"],
            ["采购总计", "", "", "", "=SUM(E3:E8)", "=SUM(F3:F8)", "修改单价或数量自动重算总价"]
        ], 0, 0)

        sheet.mergeRange(0, 0, 0, 6)
        sheet.setCellStyle(0, 0, { bg: "#217346", fg: "#ffffff", bold: true, size: 17, align: "center" })

        for (let c = 0; c < 7; ++c)
            sheet.setCellStyle(1, c, { bg: "#e2efda", fg: "#1e4620", bold: true, align: "center" })

        sheet.mergeRange(2, 1, 3, 1); sheet.setCellStyle(2, 1, { align: "center", bold: true, bg: "#eff6ff" })
        sheet.mergeRange(4, 1, 5, 1); sheet.setCellStyle(4, 1, { align: "center", bold: true, bg: "#fefce8" })
        sheet.mergeRange(6, 1, 7, 1); sheet.setCellStyle(6, 1, { align: "center", bold: true, bg: "#f0fdf4" })

        for (let r = 2; r <= 7; ++r) {
            sheet.setCellStyle(r, 0, { align: "center" })
            sheet.setCellStyle(r, 5, { bold: true, fg: "#1d4ed8", fmt: "fixed2" })
        }

        sheet.mergeRange(8, 0, 8, 3)
        for (let c = 0; c < 7; ++c)
            sheet.setCellStyle(8, c, { bg: "#fff2cc", bold: true, align: c === 0 ? "center" : undefined, fmt: c === 5 ? "fixed2" : undefined })

        sheet.endBatch()
        sheet.select(2, 2)
        sheet._undo = []; sheet._redo = []; sheet.revision++
    }

    function refreshSumRow() {
        const sumRow = page.dataEndRow + 1
        const endExcelRow = page.dataEndRow + 1
        sheet.setCellText(sumRow, 4, "=SUM(E3:E" + endExcelRow + ")")
        sheet.setCellText(sumRow, 5, "=SUM(F3:F" + endExcelRow + ")")
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 6

        // ---------------- 1. 快捷添加/编辑数据栏（直接体现表格动态增删改） ----------------
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 38
            radius: 6
            color: "#f0fdf4"
            border.color: "#bbf7d0"

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 10; anchors.rightMargin: 10
                spacing: 8

                Text { text: "快速添加采购项："; font.pixelSize: 12; font.bold: true; color: "#166534" }
                TextField { id: newNameField; Layout.preferredWidth: 130; implicitHeight: 28; placeholderText: "物品名称"; text: "激光打印机" }
                TextField { id: newPriceField; Layout.preferredWidth: 80; implicitHeight: 28; placeholderText: "单价"; text: "1399" }
                SpinBox { id: newQtySpin; from: 1; to: 999; value: 1; editable: true; implicitHeight: 28; Layout.preferredWidth: 96 }
                Button {
                    text: "+ 添加到表格"
                    highlighted: true
                    implicitHeight: 28
                    onClicked: {
                        const insertR = page.dataEndRow + 1
                        const excelRowNum = insertR + 1
                        const seq = insertR - 1
                        sheet.insertRowAt(insertR, [seq, "新增物品", newNameField.text || "新物品", Number(newPriceField.text) || 100, newQtySpin.value, "=D" + excelRowNum + "*E" + excelRowNum, "刚刚新增"])
                        sheet.setCellStyle(insertR, 0, { align: "center" })
                        sheet.setCellStyle(insertR, 1, { align: "center", bg: "#f8fafc" })
                        sheet.setCellStyle(insertR, 5, { bold: true, fg: "#1d4ed8", fmt: "fixed2" })
                        page.dataEndRow += 1
                        page.refreshSumRow()
                        sheet.select(insertR, 2)
                        page.lastEvent = "已插入第 " + excelRowNum + " 行『" + newNameField.text + "』，采购总金额已自动更新！"
                    }
                }
                Button {
                    text: "✎ 编辑当前格"
                    implicitHeight: 28
                    onClicked: sheet.beginEdit()
                }
                Button {
                    text: "🗑 删除当前行"
                    implicitHeight: 28
                    onClicked: {
                        const r = sheet.curRow
                        sheet.deleteRowAt(r)
                        if (r >= 2 && r <= page.dataEndRow && page.dataEndRow > 2) {
                            page.dataEndRow -= 1
                            page.refreshSumRow()
                        }
                        page.lastEvent = "已删除第 " + (r + 1) + " 行"
                    }
                }
                Item { Layout.fillWidth: true }
                CheckBox {
                    text: "只读锁定"
                    checked: sheet.readOnly
                    onToggled: {
                        sheet.readOnly = checked
                        page.lastEvent = "设置属性 readOnly = " + checked
                    }
                }
            }
        }

        // ---------------- 2. 格式、上色、合并工具栏 ----------------
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 36
            color: "#f8fafc"
            border.color: "#e2e8f0"
            radius: 6

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 8; anchors.rightMargin: 8
                spacing: 4

                ToolButton { text: "↶ 撤销"; enabled: sheet.canUndo; onClicked: { sheet.undo(); page.lastEvent = "执行 undo() 撤销" } }
                ToolButton { text: "↷ 重做"; enabled: sheet.canRedo; onClicked: { sheet.redo(); page.lastEvent = "执行 redo() 重做" } }
                Rectangle { width: 1; height: 20; color: "#cbd5e1" }
                ToolButton { text: "B 加粗"; font.bold: true; onClicked: { sheet.toggleBold(); page.lastEvent = "切换选中单元格加粗" } }
                ToolButton { text: "I 斜体"; font.italic: true; onClicked: { sheet.toggleItalic(); page.lastEvent = "切换选中单元格斜体" } }
                ColorBtn { label: "A 字色"; current: "#dc2626"; onPicked: (c) => { sheet.setForeground(c); page.lastEvent = "设置文字颜色 " + c } }
                ColorBtn { label: "▦ 涂色"; fillMode: true; current: "#fef9c3"; onPicked: (c) => { sheet.setBackground(c); page.lastEvent = "给单元格涂背景色 " + c } }
                Rectangle { width: 1; height: 20; color: "#cbd5e1" }
                ToolButton { text: "左对齐"; onClicked: sheet.setAlignment("left") }
                ToolButton { text: "居中"; onClicked: sheet.setAlignment("center") }
                ToolButton { text: "右对齐"; onClicked: sheet.setAlignment("right") }
                Rectangle { width: 1; height: 20; color: "#cbd5e1" }
                Button {
                    text: "合并后居中"
                    implicitHeight: 28
                    onClicked: {
                        if (sheet.mergeSelection()) {
                            sheet.setAlignment("center")
                            page.lastEvent = "已合并选区 " + sheet.selectionName()
                        } else {
                            page.lastEvent = "请先按住鼠标拖拽框选 2 个以上单元格再点击合并"
                        }
                    }
                }
                ToolButton { text: "取消合并"; onClicked: { sheet.unmergeSelection(); page.lastEvent = "已取消选区合并" } }
                ToolButton {
                    text: "标红超 3000 元项"
                    onClicked: {
                        sheet.beginBatch()
                        for (let r = 2; r <= page.dataEndRow; ++r) {
                            const v = sheet.cellNumber(r, 5)
                            if (!isNaN(v) && v >= 3000) {
                                sheet._ensure(r, 5).bg = "#fee2e2"
                                sheet._ensure(r, 5).fg = "#dc2626"
                            }
                        }
                        sheet.endBatch()
                        page.lastEvent = "已自动把小计 ≥ 3000 元的单元格涂红高亮"
                    }
                }
                Item { Layout.fillWidth: true }
                ToolButton { text: "导出 CSV"; onClicked: { csvArea.text = sheet.toCsv(); csvDialog.open() } }
                ToolButton { text: "重置示例"; onClicked: { page.loadPurchaseDemo(); page.lastEvent = "已重置采购预算示例表" } }
            }
        }

        // ---------------- 3. 地址与公式编辑栏 ----------------
        RowLayout {
            Layout.fillWidth: true
            spacing: 6
            Rectangle {
                Layout.preferredWidth: 82; Layout.preferredHeight: 28
                border.color: "#cbd5e1"; radius: 4; color: "#f8fafc"
                Text {
                    anchors.centerIn: parent
                    text: { sheet.selection; return sheet.selectionName() }
                    font.bold: true; font.pixelSize: 12; color: "#217346"
                }
            }
            Text { text: "fx"; font.italic: true; font.bold: true; color: "#64748b" }
            TextField {
                Layout.fillWidth: true
                Layout.preferredHeight: 28
                placeholderText: "直接输入文字、数字或公式（例如 =D3*E3 或 =SUM(F3:F8)）按回车确认"
                text: { sheet.revision; return sheet.cellText(sheet.curRow, sheet.curCol) }
                onAccepted: {
                    sheet.setCellText(sheet.curRow, sheet.curCol, text)
                    sheet.forceActiveFocus()
                }
            }
        }

        // ---------------- 4. 真正通过 import SalonQt 引入的 CsExcelTable 控件 ----------------
        CsExcelTable {
            id: sheet
            Layout.fillWidth: true
            Layout.fillHeight: true
            Component.onCompleted: page.loadPurchaseDemo()
            onCellEdited: (row, column, text) => {
                page.lastEvent = "信号 cellEdited -> 单元格 " + sheet.cellName(row, column) + " 内容修改为 \"" + text + "\""
            }
        }
    }

    Dialog {
        id: csvDialog
        title: "导出的 CSV 文本（可直接复制到 Excel）"
        anchors.centerIn: parent
        width: 680; height: 420
        modal: true
        standardButtons: Dialog.Close
        ScrollView {
            anchors.fill: parent
            TextArea { id: csvArea; readOnly: true; selectByMouse: true; font.family: "Consolas"; font.pixelSize: 13 }
        }
    }
}
