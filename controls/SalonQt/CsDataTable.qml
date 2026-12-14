import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

// ============================================================================
// CsDataTable —— 通用可编辑业务数据表格控件（所属模块：SalonQt）
// 支持：列头点击排序、列宽拖拽、双击原地编辑、状态胶囊点击切换、整行弹窗编辑与删除
// ============================================================================
Item {
    id: root

    // ---------------- 对外公开属性 ----------------
    property var columns: []
    property var initialRows: []
    property bool editable: true
    property bool striped: true
    property string filterKeyword: ""
    property bool showActions: true

    property int rowHeight: 40
    property int headerHeight: 38
    property int actionsColumnWidth: 126
    property color accentColor: "#2563eb"
    property color borderColor: "#e2e8f0"
    property color headerBgColor: "#f1f5f9"

    property string sortKey: ""
    property bool sortAscending: true

    readonly property int rowCount: _rows.length
    readonly property int visibleRowCount: _displayRows.length

    // ---------------- 对外信号 ----------------
    signal cellEdited(int row, string key, var value)
    signal rowAdded(var row)
    signal rowRemoved(var row)

    // ---------------- 内部状态 ----------------
    property var _rows: []
    property var _colWidths: []
    property int _editingSourceRow: -1
    property string _editingKey: ""
    property int _dialogRowIndex: -1
    property var _dialogDraft: ({})

    readonly property var _displayRows: {
        const kw = (root.filterKeyword || "").trim().toLowerCase()
        const list = []
        for (let i = 0; i < root._rows.length; ++i) {
            const item = root._rows[i]
            if (kw.length > 0) {
                let matched = false
                for (let c = 0; c < root.columns.length; ++c) {
                    const k = root.columns[c].key
                    const v = item[k] !== undefined && item[k] !== null ? String(item[k]).toLowerCase() : ""
                    if (v.indexOf(kw) >= 0) {
                        matched = true
                        break
                    }
                }
                if (!matched)
                    continue
            }
            list.push({ sourceIndex: i, data: item })
        }
        return list
    }

    implicitWidth: 760
    implicitHeight: 360

    // ---------------- 内部辅助函数 ----------------
    function _cloneObj(obj) {
        const out = {}
        if (obj) {
            for (const k in obj)
                out[k] = obj[k]
        }
        return out
    }

    function _syncColumnWidths() {
        const next = []
        for (let i = 0; i < columns.length; ++i) {
            const existing = _colWidths[i]
            next.push(existing !== undefined && existing > 30 ? existing : (columns[i].width || 120))
        }
        _colWidths = next
    }

    function _colWidthAt(idx) {
        if (idx >= 0 && idx < _colWidths.length && _colWidths[idx] !== undefined)
            return _colWidths[idx]
        if (idx >= 0 && idx < columns.length && columns[idx].width)
            return columns[idx].width
        return 120
    }

    function _setColWidthAt(idx, w) {
        const next = _colWidths.slice()
        while (next.length < columns.length)
            next.push(120)
        next[idx] = Math.max(56, Math.round(w))
        _colWidths = next
    }

    function _tagOptionsFor(col, currentVal) {
        if (col && col.tagOptions && col.tagOptions.length > 0)
            return col.tagOptions
        const presetA = ["在岗", "出差", "休假"]
        if (presetA.indexOf(String(currentVal)) >= 0)
            return presetA
        const presetB = ["已完成", "进行中", "待处理"]
        if (presetB.indexOf(String(currentVal)) >= 0)
            return presetB
        return ["正常", "待定", "暂停"]
    }

    function _tagStyle(val) {
        const s = String(val || "")
        if (s === "在岗" || s === "已完成" || s === "正常" || s === "启用")
            return { bg: "#dcfce7", fg: "#15803d", border: "#86efac" }
        if (s === "出差" || s === "进行中" || s === "待定")
            return { bg: "#dbeafe", fg: "#1d4ed8", border: "#93c5fd" }
        if (s === "休假" || s === "待处理" || s === "暂停")
            return { bg: "#ffedd5", fg: "#c2410c", border: "#fdba74" }
        return { bg: "#f1f5f9", fg: "#334155", border: "#cbd5e1" }
    }

    function _progressColor(pct) {
        const n = Number(pct) || 0
        if (n >= 85) return "#16a34a"
        if (n >= 50) return "#2563eb"
        return "#ea580c"
    }

    function _openEditDialog(rowIdx) {
        if (!editable || rowIdx < 0 || rowIdx >= _rows.length)
            return
        _editingSourceRow = -1
        _editingKey = ""
        _dialogRowIndex = rowIdx
        _dialogDraft = _cloneObj(_rows[rowIdx])
        rowEditDialog.open()
    }

    // ---------------- 对外公开方法 ----------------
    function resetRows(rowsArray) {
        const list = []
        const src = rowsArray || []
        for (let i = 0; i < src.length; ++i)
            list.push(_cloneObj(src[i]))
        _editingSourceRow = -1
        _editingKey = ""
        _rows = list
    }

    function prependRow(obj) {
        const item = _cloneObj(obj)
        const next = [item].concat(_rows)
        _editingSourceRow = -1
        _editingKey = ""
        _rows = next
        rowAdded(item)
    }

    function appendRow(obj) {
        const item = _cloneObj(obj)
        const next = _rows.concat([item])
        _editingSourceRow = -1
        _editingKey = ""
        _rows = next
        rowAdded(item)
    }

    function updateCell(rowIdx, key, val) {
        if (rowIdx < 0 || rowIdx >= _rows.length || !key)
            return
        const next = _rows.slice()
        const target = _cloneObj(next[rowIdx])
        let normalized = val
        for (let c = 0; c < columns.length; ++c) {
            if (columns[c].key === key && columns[c].type === "progress") {
                const num = Number(String(val).replace("%", "").trim())
                normalized = isNaN(num) ? 0 : Math.max(0, Math.min(100, Math.round(num)))
                break
            }
        }
        target[key] = normalized
        next[rowIdx] = target
        _rows = next
        cellEdited(rowIdx, key, normalized)
    }

    function removeRow(rowIdx) {
        if (rowIdx < 0 || rowIdx >= _rows.length)
            return
        const removed = _cloneObj(_rows[rowIdx])
        const next = _rows.slice()
        next.splice(rowIdx, 1)
        _editingSourceRow = -1
        _editingKey = ""
        _rows = next
        rowRemoved(removed)
    }

    function sortBy(key, asc) {
        if (!key)
            return
        const isAsc = (asc === undefined) ? true : !!asc
        sortKey = key
        sortAscending = isAsc
        const next = _rows.slice()
        next.sort(function(a, b) {
            const va = a[key]
            const vb = b[key]
            const na = Number(va)
            const nb = Number(vb)
            let cmp = 0
            if (va !== "" && vb !== "" && !isNaN(na) && !isNaN(nb))
                cmp = na - nb
            else
                cmp = String(va !== undefined ? va : "").localeCompare(String(vb !== undefined ? vb : ""), "zh-CN")
            return isAsc ? cmp : -cmp
        })
        _editingSourceRow = -1
        _editingKey = ""
        _rows = next
    }

    onColumnsChanged: _syncColumnWidths()
    onInitialRowsChanged: resetRows(initialRows)
    Component.onCompleted: {
        _syncColumnWidths()
        resetRows(initialRows)
    }

    readonly property real _totalColumnsWidth: {
        let sum = 0
        for (let i = 0; i < columns.length; ++i)
            sum += _colWidthAt(i)
        if (showActions)
            sum += actionsColumnWidth
        return Math.max(width, sum)
    }

    // ---------------- 主表格外壳 ----------------
    Rectangle {
        anchors.fill: parent
        radius: 8
        color: "#ffffff"
        border.color: root.borderColor
        clip: true

        Flickable {
            id: hFlick
            anchors.fill: parent
            anchors.margins: 1
            contentWidth: root._totalColumnsWidth
            contentHeight: height
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            flickableDirection: Flickable.HorizontalFlick
            ScrollBar.horizontal: ScrollBar { policy: ScrollBar.AsNeeded }

            Item {
                width: hFlick.contentWidth
                height: hFlick.height

                // ---------------- 1. 表头行（支持点击排序 + 拖拽调整列宽） ----------------
                Rectangle {
                    id: headerBar
                    width: parent.width
                    height: root.headerHeight
                    color: root.headerBgColor

                    Rectangle {
                        anchors.bottom: parent.bottom
                        width: parent.width
                        height: 1
                        color: root.borderColor
                    }

                    Row {
                        id: headerRow
                        height: parent.height

                        Repeater {
                            model: root.columns
                            delegate: Item {
                                required property int index
                                required property var modelData
                                width: root._colWidthAt(index)
                                height: headerBar.height

                                readonly property bool isSorted: root.sortKey === modelData.key

                                Rectangle {
                                    anchors.fill: parent
                                    color: hdrMouse.containsMouse ? "#e2e8f0" : "transparent"
                                }

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.leftMargin: 10
                                    anchors.rightMargin: 10
                                    spacing: 4

                                    Text {
                                        Layout.fillWidth: true
                                        text: modelData.title || modelData.key
                                        font.pixelSize: 13
                                        font.bold: true
                                        color: isSorted ? root.accentColor : "#334155"
                                        elide: Text.ElideRight
                                    }

                                    Text {
                                        text: isSorted ? (root.sortAscending ? "▲" : "▼") : "⇅"
                                        font.pixelSize: 11
                                        color: isSorted ? root.accentColor : "#94a3b8"
                                    }
                                }

                                Rectangle {
                                    anchors.right: parent.right
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: 1
                                    height: parent.height - 12
                                    color: "#cbd5e1"
                                }

                                // 点击列头切换升降序
                                MouseArea {
                                    id: hdrMouse
                                    anchors.fill: parent
                                    anchors.rightMargin: 6
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        const nextAsc = (root.sortKey === modelData.key) ? !root.sortAscending : true
                                        root.sortBy(modelData.key, nextAsc)
                                    }
                                }

                                // 拖拽右侧分割线调整列宽
                                MouseArea {
                                    width: 8
                                    height: parent.height
                                    anchors.right: parent.right
                                    anchors.rightMargin: -4
                                    cursorShape: Qt.SplitHCursor
                                    property real pressGlobalX: 0
                                    property real startW: 0
                                    onPressed: (mouse) => {
                                        pressGlobalX = mapToItem(headerBar, mouse.x, 0).x
                                        startW = root._colWidthAt(index)
                                    }
                                    onPositionChanged: (mouse) => {
                                        if (pressed) {
                                            const curX = mapToItem(headerBar, mouse.x, 0).x
                                            root._setColWidthAt(index, startW + (curX - pressGlobalX))
                                        }
                                    }
                                }
                            }
                        }

                        // 末列：操作列表头
                        Item {
                            visible: root.showActions
                            width: root.showActions ? root.actionsColumnWidth : 0
                            height: headerBar.height

                            Text {
                                anchors.centerIn: parent
                                text: "操作"
                                font.pixelSize: 13
                                font.bold: true
                                color: "#334155"
                            }
                        }
                    }
                }

                // ---------------- 2. 数据行列表 ----------------
                ListView {
                    id: bodyList
                    anchors.top: headerBar.bottom
                    anchors.bottom: parent.bottom
                    width: parent.width
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds
                    model: root._displayRows
                    ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

                    delegate: Rectangle {
                        id: rowDelegate
                        required property int index
                        required property var modelData

                        readonly property int srcRow: modelData.sourceIndex
                        readonly property var rowObj: modelData.data

                        width: bodyList.width
                        height: root.rowHeight
                        color: rowHover.hovered ? "#eff6ff" : (root.striped && (index % 2 === 1) ? "#f8fafc" : "#ffffff")

                        HoverHandler { id: rowHover }

                        Rectangle {
                            anchors.bottom: parent.bottom
                            width: parent.width
                            height: 1
                            color: "#f1f5f9"
                        }

                        Row {
                            id: cellsRow
                            height: parent.height

                            Repeater {
                                model: root.columns
                                delegate: Item {
                                    id: cellBox
                                    required property int index
                                    required property var modelData

                                    readonly property string colKey: modelData.key || ""
                                    readonly property string colType: modelData.type || "text"
                                    readonly property var cellVal: rowDelegate.rowObj && rowDelegate.rowObj[colKey] !== undefined
                                                                   ? rowDelegate.rowObj[colKey] : ""
                                    readonly property bool isInlineEditing: root.editable
                                                                            && root._editingSourceRow === rowDelegate.srcRow
                                                                            && root._editingKey === colKey

                                    width: root._colWidthAt(index)
                                    height: rowDelegate.height

                                    // 2.1 文字单元格 & 双击原地编辑
                                    Item {
                                        anchors.fill: parent
                                        visible: cellBox.colType === "text"

                                        Rectangle {
                                            anchors.fill: parent
                                            anchors.margins: 4
                                            radius: 4
                                            color: txtCellMouse.containsMouse && root.editable ? "#f1f5f9" : "transparent"
                                            border.color: txtCellMouse.containsMouse && root.editable ? "#cbd5e1" : "transparent"
                                        }

                                        Text {
                                            anchors.fill: parent
                                            anchors.leftMargin: 10
                                            anchors.rightMargin: root.editable && txtCellMouse.containsMouse ? 22 : 10
                                            visible: !cellBox.isInlineEditing
                                            text: String(cellBox.cellVal)
                                            verticalAlignment: Text.AlignVCenter
                                            font.pixelSize: 13
                                            color: "#1e293b"
                                            elide: Text.ElideRight
                                        }

                                        Text {
                                            anchors.right: parent.right
                                            anchors.rightMargin: 8
                                            anchors.verticalCenter: parent.verticalCenter
                                            visible: !cellBox.isInlineEditing && root.editable && txtCellMouse.containsMouse
                                            text: "✎"
                                            font.pixelSize: 11
                                            color: root.accentColor
                                        }

                                        MouseArea {
                                            id: txtCellMouse
                                            anchors.fill: parent
                                            visible: !cellBox.isInlineEditing
                                            hoverEnabled: true
                                            cursorShape: root.editable ? Qt.IBeamCursor : Qt.ArrowCursor
                                            onDoubleClicked: {
                                                if (!root.editable)
                                                    return
                                                root._editingSourceRow = rowDelegate.srcRow
                                                root._editingKey = cellBox.colKey
                                            }
                                        }

                                        Loader {
                                            anchors.fill: parent
                                            anchors.margins: 4
                                            active: cellBox.isInlineEditing
                                            sourceComponent: TextField {
                                                text: String(cellBox.cellVal)
                                                font.pixelSize: 13
                                                selectByMouse: true
                                                padding: 4
                                                leftPadding: 6
                                                Component.onCompleted: {
                                                    forceActiveFocus()
                                                    selectAll()
                                                }
                                                onAccepted: {
                                                    const newVal = text
                                                    const targetR = rowDelegate.srcRow
                                                    const targetK = cellBox.colKey
                                                    root._editingSourceRow = -1
                                                    root._editingKey = ""
                                                    if (String(cellBox.cellVal) !== newVal)
                                                        root.updateCell(targetR, targetK, newVal)
                                                }
                                                onActiveFocusChanged: {
                                                    if (!activeFocus && cellBox.isInlineEditing) {
                                                        const newVal = text
                                                        const targetR = rowDelegate.srcRow
                                                        const targetK = cellBox.colKey
                                                        root._editingSourceRow = -1
                                                        root._editingKey = ""
                                                        if (String(cellBox.cellVal) !== newVal)
                                                            root.updateCell(targetR, targetK, newVal)
                                                    }
                                                }
                                                Keys.onEscapePressed: {
                                                    root._editingSourceRow = -1
                                                    root._editingKey = ""
                                                }
                                            }
                                        }
                                    }

                                    // 2.2 状态胶囊单元格（点击直接切换状态）
                                    Item {
                                        id: tagCellItem
                                        anchors.fill: parent
                                        visible: cellBox.colType === "tag"

                                        readonly property var st: root._tagStyle(cellBox.cellVal)

                                        Rectangle {
                                            anchors.verticalCenter: parent.verticalCenter
                                            anchors.left: parent.left
                                            anchors.leftMargin: 10
                                            width: tagLabel.implicitWidth + (root.editable ? 26 : 18)
                                            height: 24
                                            radius: 12
                                            color: tagCellItem.st.bg
                                            border.color: tagMouse.containsMouse && root.editable ? root.accentColor : tagCellItem.st.border

                                            Row {
                                                anchors.centerIn: parent
                                                spacing: 4
                                                Text {
                                                    id: tagLabel
                                                    text: String(cellBox.cellVal)
                                                    font.pixelSize: 12
                                                    font.bold: true
                                                    color: tagCellItem.st.fg
                                                }
                                                Text {
                                                    visible: root.editable
                                                    text: "↻"
                                                    font.pixelSize: 11
                                                    color: tagCellItem.st.fg
                                                }
                                            }

                                            MouseArea {
                                                id: tagMouse
                                                anchors.fill: parent
                                                hoverEnabled: true
                                                cursorShape: root.editable ? Qt.PointingHandCursor : Qt.ArrowCursor
                                                onClicked: {
                                                    if (!root.editable)
                                                        return
                                                    const opts = root._tagOptionsFor(cellBox.modelData, cellBox.cellVal)
                                                    const curIdx = opts.indexOf(String(cellBox.cellVal))
                                                    const nextVal = opts[(curIdx + 1) % opts.length]
                                                    root.updateCell(rowDelegate.srcRow, cellBox.colKey, nextVal)
                                                }
                                            }
                                        }
                                    }

                                    // 2.3 进度条单元格（支持双击输入百分比数字直接改）
                                    Item {
                                        id: progCellItem
                                        anchors.fill: parent
                                        visible: cellBox.colType === "progress"

                                        readonly property int pct: Math.max(0, Math.min(100, Math.round(Number(cellBox.cellVal) || 0)))

                                        RowLayout {
                                            anchors.fill: parent
                                            anchors.leftMargin: 10
                                            anchors.rightMargin: 10
                                            visible: !cellBox.isInlineEditing
                                            spacing: 8

                                            Rectangle {
                                                Layout.fillWidth: true
                                                Layout.preferredHeight: 8
                                                radius: 4
                                                color: "#e2e8f0"

                                                Rectangle {
                                                    width: parent.width * (progCellItem.pct / 100.0)
                                                    height: parent.height
                                                    radius: 4
                                                    color: root._progressColor(progCellItem.pct)
                                                    Behavior on width { NumberAnimation { duration: 160 } }
                                                }
                                            }

                                            Text {
                                                Layout.preferredWidth: 36
                                                text: progCellItem.pct + "%"
                                                font.pixelSize: 12
                                                font.bold: true
                                                horizontalAlignment: Text.AlignRight
                                                color: "#334155"
                                            }
                                        }

                                        MouseArea {
                                            anchors.fill: parent
                                            visible: !cellBox.isInlineEditing
                                            cursorShape: root.editable ? Qt.PointingHandCursor : Qt.ArrowCursor
                                            onDoubleClicked: {
                                                if (!root.editable)
                                                    return
                                                root._editingSourceRow = rowDelegate.srcRow
                                                root._editingKey = cellBox.colKey
                                            }
                                        }

                                        Loader {
                                            anchors.fill: parent
                                            anchors.margins: 4
                                            active: cellBox.isInlineEditing
                                            sourceComponent: TextField {
                                                text: String(Math.round(Number(cellBox.cellVal) || 0))
                                                font.pixelSize: 13
                                                selectByMouse: true
                                                placeholderText: "0-100"
                                                Component.onCompleted: {
                                                    forceActiveFocus()
                                                    selectAll()
                                                }
                                                onAccepted: {
                                                    const newVal = text
                                                    const targetR = rowDelegate.srcRow
                                                    const targetK = cellBox.colKey
                                                    root._editingSourceRow = -1
                                                    root._editingKey = ""
                                                    root.updateCell(targetR, targetK, newVal)
                                                }
                                                onActiveFocusChanged: {
                                                    if (!activeFocus && cellBox.isInlineEditing) {
                                                        const newVal = text
                                                        const targetR = rowDelegate.srcRow
                                                        const targetK = cellBox.colKey
                                                        root._editingSourceRow = -1
                                                        root._editingKey = ""
                                                        root.updateCell(targetR, targetK, newVal)
                                                    }
                                                }
                                                Keys.onEscapePressed: {
                                                    root._editingSourceRow = -1
                                                    root._editingKey = ""
                                                }
                                            }
                                        }
                                    }
                                }
                            }

                            // 2.4 末列「修改 / 删除」操作按钮
                            Item {
                                visible: root.showActions
                                width: root.actionsColumnWidth
                                height: rowDelegate.height

                                Row {
                                    anchors.centerIn: parent
                                    spacing: 6

                                    Rectangle {
                                        width: 48
                                        height: 24
                                        radius: 5
                                        color: !root.editable ? "#f1f5f9" : (editBtnMa.containsMouse ? "#dbeafe" : "#eff6ff")
                                        border.color: !root.editable ? "#e2e8f0" : "#93c5fd"

                                        Text {
                                            anchors.centerIn: parent
                                            text: "修改"
                                            font.pixelSize: 12
                                            font.bold: true
                                            color: !root.editable ? "#94a3b8" : "#1d4ed8"
                                        }

                                        MouseArea {
                                            id: editBtnMa
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            enabled: root.editable
                                            cursorShape: root.editable ? Qt.PointingHandCursor : Qt.ArrowCursor
                                            onClicked: root._openEditDialog(rowDelegate.srcRow)
                                        }
                                    }

                                    Rectangle {
                                        width: 48
                                        height: 24
                                        radius: 5
                                        color: !root.editable ? "#f1f5f9" : (delBtnMa.containsMouse ? "#fee2e2" : "#fef2f2")
                                        border.color: !root.editable ? "#e2e8f0" : "#fca5a5"

                                        Text {
                                            anchors.centerIn: parent
                                            text: "删除"
                                            font.pixelSize: 12
                                            font.bold: true
                                            color: !root.editable ? "#94a3b8" : "#dc2626"
                                        }

                                        MouseArea {
                                            id: delBtnMa
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            enabled: root.editable
                                            cursorShape: root.editable ? Qt.PointingHandCursor : Qt.ArrowCursor
                                            onClicked: root.removeRow(rowDelegate.srcRow)
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // 空状态提示
                    Text {
                        anchors.centerIn: parent
                        visible: root._displayRows.length === 0
                        text: root.filterKeyword.length > 0 ? "未找到匹配「" + root.filterKeyword + "」的数据记录" : "暂无表格数据"
                        font.pixelSize: 13
                        color: "#94a3b8"
                    }
                }
            }
        }
    }

    // ---------------- 3. 整行修改弹窗 ----------------
    Dialog {
        id: rowEditDialog
        title: "修改当前行信息"
        anchors.centerIn: parent
        width: 390
        modal: true
        padding: 16

        contentItem: ColumnLayout {
            spacing: 10

            Repeater {
                model: root.columns
                delegate: ColumnLayout {
                    required property int index
                    required property var modelData

                    readonly property string fKey: modelData.key || ""
                    readonly property string fType: modelData.type || "text"

                    Layout.fillWidth: true
                    spacing: 4

                    Text {
                        text: modelData.title || fKey
                        font.pixelSize: 12
                        font.bold: true
                        color: "#475569"
                    }

                    TextField {
                        Layout.fillWidth: true
                        visible: fType === "text"
                        text: root._dialogDraft[fKey] !== undefined ? String(root._dialogDraft[fKey]) : ""
                        font.pixelSize: 13
                        onTextEdited: {
                            const next = root._cloneObj(root._dialogDraft)
                            next[fKey] = text
                            root._dialogDraft = next
                        }
                    }

                    ComboBox {
                        id: tagCombo
                        Layout.fillWidth: true
                        visible: fType === "tag"
                        model: root._tagOptionsFor(modelData, root._dialogDraft[fKey])
                        currentIndex: {
                            const opts = root._tagOptionsFor(modelData, root._dialogDraft[fKey])
                            const idx = opts.indexOf(String(root._dialogDraft[fKey] || ""))
                            return idx >= 0 ? idx : 0
                        }
                        onActivated: (i) => {
                            const next = root._cloneObj(root._dialogDraft)
                            next[fKey] = tagCombo.textAt(i)
                            root._dialogDraft = next
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        visible: fType === "progress"
                        spacing: 8

                        Slider {
                            id: progSlider
                            Layout.fillWidth: true
                            from: 0
                            to: 100
                            stepSize: 1
                            value: Number(root._dialogDraft[fKey]) || 0
                            onMoved: {
                                const next = root._cloneObj(root._dialogDraft)
                                next[fKey] = Math.round(value)
                                root._dialogDraft = next
                            }
                        }

                        Text {
                            Layout.preferredWidth: 42
                            text: Math.round(Number(root._dialogDraft[fKey]) || 0) + "%"
                            font.pixelSize: 13
                            font.bold: true
                            color: root.accentColor
                            horizontalAlignment: Text.AlignRight
                        }
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.topMargin: 6
                spacing: 8
                Item { Layout.fillWidth: true }
                Button {
                    text: "取消"
                    onClicked: rowEditDialog.close()
                }
                Button {
                    text: "保存修改"
                    highlighted: true
                    onClicked: {
                        const r = root._dialogRowIndex
                        if (r >= 0 && r < root._rows.length) {
                            const orig = root._rows[r]
                            for (let c = 0; c < root.columns.length; ++c) {
                                const k = root.columns[c].key
                                if (String(orig[k]) !== String(root._dialogDraft[k]))
                                    root.updateCell(r, k, root._dialogDraft[k])
                            }
                        }
                        rowEditDialog.close()
                    }
                }
            }
        }
    }
}
