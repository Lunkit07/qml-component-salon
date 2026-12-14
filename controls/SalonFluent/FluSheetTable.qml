import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import FluentUI

// ============================================================================
// FluSheetTable —— 基于 FluentUI 封装的开箱即用可编辑数据表（所属模块：SalonFluent）
// 其他项目用法：import SalonFluent
//
// 特点：调用方只需传入简洁的 columns 与 initialRows 数组，无需手写复杂的 customItem 组件；
//       自带复选框列、双击单元格直接修改、行内【编辑/删除】按钮、彩色状态标签、进度条列、关键字筛选与分页！
// ============================================================================
Item {
    id: root

    implicitWidth: 760
    implicitHeight: 400

    // 列定义：[{ title: "书名", key: "name", width: 180, readOnly: false, type: "text"|"tag"|"progress" }]
    property var columns: []
    // 初始行数据数组
    property var initialRows: []
    property bool checkable: true
    property bool showActions: true
    property bool paginationVisible: true
    property int pageSize: 10

    readonly property int rowCount: _allRows.length
    property int checkedCount: 0
    property string filterKeyword: ""

    signal rowAdded(var rowData)
    signal rowUpdated(int rowIndex, string key, var newValue)
    signal rowRemoved(var rowData)

    property var _allRows: []
    property int _currentPage: 1
    property int _allCheckState: Qt.Unchecked
    property string _sortKey: ""
    property bool _sortAsc: true

    property bool _ready: false
    onColumnsChanged: if (_ready) _rebuildColumns()
    onInitialRowsChanged: if (_ready) loadRows(initialRows)
    onFilterKeywordChanged: if (_ready) { _currentPage = 1; _refreshPage() }
    Timer {
        id: deferredInitTimer
        interval: 16
        repeat: false
        onTriggered: {
            root._ready = true
            root._rebuildColumns()
            root.loadRows(root.initialRows)
        }
    }
    Component.onCompleted: deferredInitTimer.start()

    function loadRows(list) {
        const arr = []
        for (let i = 0; i < (list ? list.length : 0); ++i) {
            const copy = Object.assign({}, list[i])
            copy._uid = copy._uid || ("r_" + Date.now() + "_" + i + "_" + Math.floor(Math.random() * 10000))
            copy._checked = !!copy._checked
            arr.push(copy)
        }
        _allRows = arr
        _currentPage = 1
        _refreshPage()
    }

    function prependRow(obj) {
        const copy = Object.assign({}, obj)
        copy._uid = "r_" + Date.now() + "_" + Math.floor(Math.random() * 10000)
        copy._checked = false
        const next = [copy].concat(_allRows)
        _allRows = next
        _currentPage = 1
        _refreshPage()
        rowAdded(copy)
    }

    function appendRow(obj) {
        const copy = Object.assign({}, obj)
        copy._uid = "r_" + Date.now() + "_" + Math.floor(Math.random() * 10000)
        copy._checked = false
        const next = _allRows.concat([copy])
        _allRows = next
        _refreshPage()
        rowAdded(copy)
    }

    function removeByUid(uid) {
        let removed = null
        _allRows = _allRows.filter(function (item) {
            if (item._uid === uid) { removed = item; return false }
            return true
        })
        _refreshPage()
        if (removed) rowRemoved(removed)
    }

    function removeCheckedRows() {
        const removedList = _allRows.filter(item => item._checked)
        if (removedList.length === 0) return 0
        _allRows = _allRows.filter(item => !item._checked)
        _refreshPage()
        for (const r of removedList) rowRemoved(r)
        return removedList.length
    }

    function sortBy(key, ascending) {
        _sortKey = key
        _sortAsc = ascending
        const arr = _allRows.slice()
        arr.sort(function (a, b) {
            const va = a[key], vb = b[key]
            const na = Number(va), nb = Number(vb)
            if (!isNaN(na) && !isNaN(nb) && va !== "" && vb !== "")
                return ascending ? (na - nb) : (nb - na)
            return ascending ? String(va).localeCompare(String(vb)) : String(vb).localeCompare(String(va))
        })
        _allRows = arr
        _refreshPage()
    }

    function _filteredRows() {
        if (!filterKeyword || filterKeyword.trim() === "")
            return _allRows
        const kw = filterKeyword.trim().toLowerCase()
        return _allRows.filter(function (item) {
            for (const col of columns) {
                const v = item[col.key]
                if (v !== undefined && String(v).toLowerCase().indexOf(kw) >= 0)
                    return true
            }
            return false
        })
    }

    function _rebuildColumns() {
        const cols = []
        if (checkable) {
            cols.push({
                title: tableView.customItem(comHeaderCheck, {}),
                dataIndex: "_checkCol",
                width: 54,
                minimumWidth: 54,
                maximumWidth: 54,
                readOnly: true
            })
        }
        for (let i = 0; i < columns.length; ++i) {
            const c = columns[i]
            const isCustom = (c.type === "tag" || c.type === "progress")
            cols.push({
                title: c.title,
                dataIndex: isCustom ? ("_custom_" + c.key) : c.key,
                width: c.width || 130,
                minimumWidth: 70,
                readOnly: isCustom ? true : !!c.readOnly
            })
        }
        if (showActions) {
            cols.push({
                title: "操作",
                dataIndex: "_actionCol",
                width: 140,
                minimumWidth: 140,
                readOnly: true
            })
        }
        tableView.columnSource = cols
    }

    function _syncEditsFromView() {
        // 将用户在 FluTableView 中双击编辑过的值同步回 _allRows
        for (let i = 0; i < tableView.sourceModel.rowCount; ++i) {
            const vr = tableView.getRow(i)
            if (!vr || !vr._uid) continue
            for (let j = 0; j < _allRows.length; ++j) {
                if (_allRows[j]._uid === vr._uid) {
                    for (const c of columns) {
                        if (!c.type || c.type === "text") {
                            if (vr[c.key] !== undefined && _allRows[j][c.key] !== vr[c.key]) {
                                _allRows[j][c.key] = vr[c.key]
                                rowUpdated(j, c.key, vr[c.key])
                            }
                        }
                    }
                    break
                }
            }
        }
    }

    function _refreshPage() {
        if (tableView.columnSource.length === 0 && columns.length > 0)
            _rebuildColumns()

        const filtered = _filteredRows()
        const totalPages = Math.max(1, Math.ceil(filtered.length / Math.max(1, pageSize)))
        if (_currentPage > totalPages) _currentPage = totalPages
        const start = paginationVisible ? (_currentPage - 1) * pageSize : 0
        const end = paginationVisible ? Math.min(filtered.length, start + pageSize) : filtered.length

        const viewRows = []
        for (let i = start; i < end; ++i) {
            const item = filtered[i]
            const rowObj = Object.assign({}, item)
            rowObj._key = item._uid
            if (checkable)
                rowObj._checkCol = tableView.customItem(comRowCheck, { checked: !!item._checked, uid: item._uid })
            for (const c of columns) {
                if (c.type === "tag")
                    rowObj["_custom_" + c.key] = tableView.customItem(comTagCell, { text: String(item[c.key] || ""), colKey: c.key, uid: item._uid })
                else if (c.type === "progress")
                    rowObj["_custom_" + c.key] = tableView.customItem(comProgressCell, { value: Number(item[c.key]) || 0 })
            }
            if (showActions)
                rowObj._actionCol = tableView.customItem(comActionCell, { uid: item._uid })
            viewRows.push(rowObj)
        }

        tableView.startRowIndex = start + 1
        tableView.dataSource = viewRows

        let chk = 0
        for (const r of _allRows) if (r._checked) chk++
        checkedCount = chk
        _allCheckState = (_allRows.length > 0 && chk === _allRows.length) ? Qt.Checked : (chk > 0 ? Qt.PartiallyChecked : Qt.Unchecked)
        pager.itemCount = filtered.length
    }

    Component {
        id: comHeaderCheck
        Item {
            FluCheckBox {
                anchors.centerIn: parent
                checkState: root._allCheckState
                animationEnabled: false
                clickListener: function () {
                    root._syncEditsFromView()
                    const target = (root._allCheckState !== Qt.Checked)
                    for (let i = 0; i < root._allRows.length; ++i)
                        root._allRows[i]._checked = target
                    root._refreshPage()
                }
            }
        }
    }

    Component {
        id: comRowCheck
        Item {
            FluCheckBox {
                anchors.centerIn: parent
                checked: options && options.checked === true
                animationEnabled: false
                clickListener: function () {
                    root._syncEditsFromView()
                    const uid = options.uid
                    for (let i = 0; i < root._allRows.length; ++i) {
                        if (root._allRows[i]._uid === uid) {
                            root._allRows[i]._checked = !root._allRows[i]._checked
                            break
                        }
                    }
                    root._refreshPage()
                }
            }
        }
    }

    Component {
        id: comTagCell
        Item {
            readonly property string txt: options && options.text ? options.text : ""
            readonly property color badgeColor: {
                if (txt.indexOf("可借") >= 0 || txt.indexOf("已完成") >= 0 || txt.indexOf("正常") >= 0) return "#16a34a"
                if (txt.indexOf("借出") >= 0 || txt.indexOf("进行中") >= 0) return "#2563eb"
                return "#d97706"
            }
            Rectangle {
                anchors.centerIn: parent
                width: tagLbl.implicitWidth + 20
                height: 24
                radius: 12
                color: Qt.rgba(parent.badgeColor.r, parent.badgeColor.g, parent.badgeColor.b, 0.14)
                Text {
                    id: tagLbl
                    anchors.centerIn: parent
                    text: parent.parent.txt
                    font.pixelSize: 12
                    font.bold: true
                    color: parent.parent.badgeColor
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        // 点击状态胶囊可直接循环切换状态，直观方便
                        root._syncEditsFromView()
                        const states = ["在馆可借", "已借出", "预约保留"]
                        const cur = options.text || states[0]
                        const nextState = states[(states.indexOf(cur) + 1) % states.length]
                        for (let i = 0; i < root._allRows.length; ++i) {
                            if (root._allRows[i]._uid === options.uid) {
                                root._allRows[i][options.colKey] = nextState
                                root.rowUpdated(i, options.colKey, nextState)
                                break
                            }
                        }
                        root._refreshPage()
                    }
                }
            }
        }
    }

    Component {
        id: comProgressCell
        Item {
            readonly property real pct: Math.max(0, Math.min(100, options ? Number(options.value) : 0))
            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 10; anchors.rightMargin: 10
                spacing: 6
                Rectangle {
                    Layout.fillWidth: true
                    height: 8; radius: 4
                    color: FluTheme.dark ? "#3f3f46" : "#e2e8f0"
                    Rectangle {
                        width: parent.width * (parent.parent.parent.pct / 100.0)
                        height: parent.height; radius: 4
                        color: parent.parent.parent.pct >= 85 ? "#16a34a" : (parent.parent.parent.pct >= 60 ? "#2563eb" : "#ea580c")
                    }
                }
                FluText {
                    text: Math.round(parent.parent.pct) + "%"
                    font.pixelSize: 12
                }
            }
        }
    }

    Component {
        id: comActionCell
        Item {
            Row {
                anchors.centerIn: parent
                spacing: 6
                FluFilledButton {
                    text: "修改"
                    implicitHeight: 26
                    onClicked: {
                        root._syncEditsFromView()
                        const uid = options.uid
                        for (let i = 0; i < root._allRows.length; ++i) {
                            if (root._allRows[i]._uid === uid) {
                                editDialog.openForRow(i, root._allRows[i])
                                break
                            }
                        }
                    }
                }
                FluButton {
                    text: "删除"
                    implicitHeight: 26
                    onClicked: {
                        root._syncEditsFromView()
                        root.removeByUid(options.uid)
                    }
                }
            }
        }
    }

    // 弹窗修改整行所有字段（让不习惯双击单元格的用户点“修改”按钮也能轻松改每一列！）
    Dialog {
        id: editDialog
        title: "修改这一行的数据"
        anchors.centerIn: parent
        width: 380
        modal: true
        standardButtons: Dialog.Ok | Dialog.Cancel

        property int targetIndex: -1
        property var fieldValues: ({})

        function openForRow(idx, rowObj) {
            targetIndex = idx
            const copy = {}
            for (const c of root.columns) copy[c.key] = rowObj[c.key] !== undefined ? String(rowObj[c.key]) : ""
            fieldValues = copy
            open()
        }

        contentItem: ColumnLayout {
            spacing: 10
            Repeater {
                model: root.columns
                delegate: RowLayout {
                    required property var modelData
                    Layout.fillWidth: true
                    spacing: 8
                    FluText { Layout.preferredWidth: 85; text: modelData.title + "：" }
                    FluTextBox {
                        Layout.fillWidth: true
                        text: editDialog.fieldValues[modelData.key] !== undefined ? String(editDialog.fieldValues[modelData.key]) : ""
                        onTextChanged: editDialog.fieldValues[modelData.key] = text
                    }
                }
            }
        }

        onAccepted: {
            if (targetIndex >= 0 && targetIndex < root._allRows.length) {
                for (const c of root.columns) {
                    const v = fieldValues[c.key]
                    root._allRows[targetIndex][c.key] = c.type === "progress" ? (Number(v) || 0) : v
                    root.rowUpdated(targetIndex, c.key, root._allRows[targetIndex][c.key])
                }
                root._refreshPage()
            }
        }
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 8

        FluTableView {
            id: tableView
            Layout.fillWidth: true
            Layout.fillHeight: true
        }

        RowLayout {
            Layout.fillWidth: true
            visible: root.paginationVisible
            FluText {
                text: "共 " + root._filteredRows().length + " 条记录（已勾选 " + root.checkedCount + " 条） · 提示：双击单元格或点击右侧『修改』按钮均可改内容，点击状态标签可切换状态"
                color: FluTheme.dark ? "#a1a1aa" : "#64748b"
                font.pixelSize: 12
            }
            Item { Layout.fillWidth: true }
            FluPagination {
                id: pager
                pageCurrent: root._currentPage
                __itemPerPage: root.pageSize
                previousText: "< 上一页"
                nextText: "下一页 >"
                onRequestPage: (page, count) => {
                    root._syncEditsFromView()
                    root._currentPage = page
                    root._refreshPage()
                }
            }
        }
    }
}
