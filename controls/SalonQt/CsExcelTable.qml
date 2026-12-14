import QtQuick
import QtQuick.Controls.Basic

// ============================================================================
// CsExcelTable —— 纯 QML 实现的 Excel 电子表格控件（所属模块：SalonQt）
// 其他项目用法：import SalonQt
// ============================================================================
FocusScope {
    id: table

    implicitWidth: 760
    implicitHeight: 420

    property int rows: 30
    property int columns: 12
    property real defaultColumnWidth: 100
    property real defaultRowHeight: 30
    property real headerHeight: 28
    property real rowHeaderWidth: 46
    property bool readOnly: false
    // 单击已选中的单元格即可直接进入打字编辑（同时保留双击 / F2 / 直接按键编辑）
    property bool clickSelectedToEdit: true

    property color gridColor: "#d9dde3"
    property color headerColor: "#f3f4f6"
    property color headerActiveColor: "#d6e4ff"
    property color headerTextColor: "#4b5563"
    property color accentColor: "#217346"
    property color defaultTextColor: "#1f2937"
    property color defaultBackground: "#ffffff"
    property int defaultFontSize: 13
    property string fontFamily: "Microsoft YaHei"

    property int curRow: 0
    property int curCol: 0
    property var selection: ({ r1: 0, c1: 0, r2: 0, c2: 0 })
    readonly property bool editing: editor.visible
    readonly property alias flickable: flick

    property int revision: 0

    signal cellEdited(int row, int column, string text)
    signal rowInserted(int row)
    signal rowDeleted(int row)
    signal selectionChangedByUser()

    property var _cells: ({})
    property var _merges: []
    property var _cover: ({})
    property var _colW: []
    property var _rowH: []
    property var _colX: [0]
    property var _rowY: [0]
    property var _undo: []
    property var _redo: []
    property int _batch: 0

    function columnName(c) {
        let s = ""
        c = c + 1
        while (c > 0) {
            const m = (c - 1) % 26
            s = String.fromCharCode(65 + m) + s
            c = Math.floor((c - 1) / 26)
        }
        return s
    }
    function cellName(r, c) { return columnName(c) + (r + 1) }
    function selectionName() {
        const s = selection
        if (s.r1 === s.r2 && s.c1 === s.c2)
            return cellName(s.r1, s.c1)
        return cellName(s.r1, s.c1) + ":" + cellName(s.r2, s.c2)
    }

    function cell(r, c) { return _cells[r + "," + c] }
    function cellText(r, c) { const d = cell(r, c); return d && d.text !== undefined ? d.text : "" }
    function cellDisplay(r, c) { return _display(r, c, 0) }
    function cellNumber(r, c) { const v = parseFloat(_rawValue(r, c, 0)); return isNaN(v) ? NaN : v }

    function setCellText(r, c, text) {
        _pushUndo()
        _ensure(r, c).text = String(text)
        _touch()
        cellEdited(r, c, String(text))
    }

    function setCellStyle(r, c, style) {
        _pushUndo()
        const d = _ensure(r, c)
        for (const k in style)
            if (style[k] !== undefined) d[k] = style[k]
        _touch()
    }

    function beginBatch() { if (_batch === 0) _pushUndo(); _batch++ }
    function endBatch() { _batch = Math.max(0, _batch - 1); if (_batch === 0) _touch() }

    function applyStyleToSelection(style) {
        beginBatch()
        _forSelection(function (r, c) {
            const d = _ensure(r, c)
            for (const k in style)
                if (style[k] !== undefined) d[k] = style[k]
        })
        endBatch()
    }
    function setBackground(color) { applyStyleToSelection({ bg: String(color) }) }
    function setForeground(color) { applyStyleToSelection({ fg: String(color) }) }
    function setAlignment(align) { applyStyleToSelection({ align: align }) }
    function setFontSize(size) { applyStyleToSelection({ size: size }) }
    function setNumberFormat(fmt) { applyStyleToSelection({ fmt: fmt }) }
    function toggleBold() { const d = cell(curRow, curCol); applyStyleToSelection({ bold: !(d && d.bold) }) }
    function toggleItalic() { const d = cell(curRow, curCol); applyStyleToSelection({ italic: !(d && d.italic) }) }

    function clearContents() {
        if (readOnly) return
        beginBatch()
        _forSelection(function (r, c) { const d = cell(r, c); if (d) d.text = "" })
        endBatch()
    }
    function clearFormats() {
        beginBatch()
        _forSelection(function (r, c) {
            const key = r + "," + c
            const d = _cells[key]
            if (d) _cells[key] = { text: d.text }
        })
        endBatch()
    }

    function mergeSelection() {
        const s = selection
        if (s.r1 === s.r2 && s.c1 === s.c2)
            return false
        beginBatch()
        _merges = _merges.filter(m => !_intersects(m, s))
        for (let r = s.r1; r <= s.r2; ++r)
            for (let c = s.c1; c <= s.c2; ++c)
                if ((r !== s.r1 || c !== s.c1) && cell(r, c)) cell(r, c).text = ""
        _merges.push({ r: s.r1, c: s.c1, rs: s.r2 - s.r1 + 1, cs: s.c2 - s.c1 + 1 })
        _rebuildCover()
        endBatch()
        select(s.r1, s.c1, s.r2, s.c2)
        return true
    }
    function mergeRange(r1, c1, r2, c2) { select(r1, c1, r2, c2); return mergeSelection() }

    function unmergeSelection() {
        beginBatch()
        const s = selection
        _merges = _merges.filter(m => !_intersects(m, s))
        _rebuildCover()
        endBatch()
    }

    // 在指定行位置插入新行（原 targetRow 及以下所有内容与合并块自动下移 1 行）
    function insertRowAt(targetRow, values) {
        if (readOnly) return
        commitEdit()
        const r0 = Math.max(0, Math.min(rows, targetRow === undefined ? curRow : targetRow))
        beginBatch()
        rows = rows + 1
        const nextCells = {}
        for (const key in _cells) {
            const parts = key.split(",")
            const r = +parts[0], c = +parts[1]
            const nr = r >= r0 ? r + 1 : r
            nextCells[nr + "," + c] = _cells[key]
        }
        _cells = nextCells
        _merges = _merges.map(function (m) {
            if (m.r >= r0) return { r: m.r + 1, c: m.c, rs: m.rs, cs: m.cs }
            if (m.r + m.rs > r0) return { r: m.r, c: m.c, rs: m.rs + 1, cs: m.cs }
            return m
        })
        if (values && values.length) {
            for (let c = 0; c < values.length && c < columns; ++c)
                if (values[c] !== undefined && values[c] !== null)
                    _ensure(r0, c).text = String(values[c])
        }
        _rebuildCover()
        endBatch()
        select(r0, 0)
        _ensureVisible(r0, 0)
        rowInserted(r0)
    }

    // 删除指定行（下方所有内容与合并块自动上移 1 行）
    function deleteRowAt(targetRow) {
        if (readOnly || rows <= 1) return
        commitEdit()
        const r0 = Math.max(0, Math.min(rows - 1, targetRow === undefined ? curRow : targetRow))
        beginBatch()
        const nextCells = {}
        for (const key in _cells) {
            const parts = key.split(",")
            const r = +parts[0], c = +parts[1]
            if (r === r0) continue
            const nr = r > r0 ? r - 1 : r
            nextCells[nr + "," + c] = _cells[key]
        }
        _cells = nextCells
        const nextMerges = []
        for (const m of _merges) {
            if (m.r === r0 && m.rs === 1) continue
            if (m.r > r0) nextMerges.push({ r: m.r - 1, c: m.c, rs: m.rs, cs: m.cs })
            else if (m.r <= r0 && m.r + m.rs > r0) {
                if (m.rs > 1) nextMerges.push({ r: m.r, c: m.c, rs: m.rs - 1, cs: m.cs })
            } else nextMerges.push(m)
        }
        _merges = nextMerges
        rows = Math.max(1, rows - 1)
        _rebuildCover()
        endBatch()
        select(Math.min(r0, rows - 1), curCol)
        rowDeleted(r0)
    }

    function setColumnWidth(c, w) { const a = _colW.slice(); a[c] = Math.max(24, w); _colW = a; _relayout() }
    function setRowHeight(r, h) { const a = _rowH.slice(); a[r] = Math.max(18, h); _rowH = a; _relayout() }
    function columnWidth(c) { return _colW[c] }
    function rowHeight(r) { return _rowH[r] }

    function appendRow(values) { insertRowAt(rows, values) }
    function appendColumn() { columns = columns + 1 }

    function loadData(data, r0, c0) {
        r0 = r0 || 0; c0 = c0 || 0
        beginBatch()
        for (let i = 0; i < data.length; ++i)
            for (let j = 0; j < data[i].length; ++j)
                if (data[i][j] !== undefined && data[i][j] !== null)
                    _ensure(r0 + i, c0 + j).text = String(data[i][j])
        endBatch()
    }

    function clearAll() {
        _pushUndo()
        _cells = ({}); _merges = []; _rebuildCover()
        _touch()
    }

    function undo() {
        if (_undo.length === 0) return
        _redo.push(_snapshot())
        _restore(_undo.pop())
    }
    function redo() {
        if (_redo.length === 0) return
        _undo.push(_snapshot())
        _restore(_redo.pop())
    }
    readonly property bool canUndo: { revision; return _undo.length > 0 }
    readonly property bool canRedo: { revision; return _redo.length > 0 }

    function toCsv() {
        const lines = []
        let maxR = 0, maxC = 0
        for (const key in _cells) {
            const p = key.split(","), d = _cells[key]
            if (d.text !== undefined && d.text !== "") { maxR = Math.max(maxR, +p[0]); maxC = Math.max(maxC, +p[1]) }
        }
        for (let r = 0; r <= maxR; ++r) {
            const row = []
            for (let c = 0; c <= maxC; ++c) {
                let v = String(cellDisplay(r, c))
                if (v.indexOf(",") >= 0 || v.indexOf("\"") >= 0 || v.indexOf("\n") >= 0)
                    v = "\"" + v.replace(/"/g, "\"\"") + "\""
                row.push(v)
            }
            lines.push(row.join(","))
        }
        return lines.join("\n")
    }
    function toJson() { return _snapshot() }
    function fromJson(json) { _pushUndo(); _restore(json) }

    function select(r1, c1, r2, c2) {
        if (r2 === undefined) { r2 = r1; c2 = c1 }
        curRow = Math.max(0, Math.min(rows - 1, r1))
        curCol = Math.max(0, Math.min(columns - 1, c1))
        selection = _expand({
            r1: Math.max(0, Math.min(r1, r2)), c1: Math.max(0, Math.min(c1, c2)),
            r2: Math.min(rows - 1, Math.max(r1, r2)), c2: Math.min(columns - 1, Math.max(c1, c2))
        })
    }

    function copySelection() {
        const s = selection, lines = []
        for (let r = s.r1; r <= s.r2; ++r) {
            const row = []
            for (let c = s.c1; c <= s.c2; ++c) row.push(String(cellDisplay(r, c)))
            lines.push(row.join("\t"))
        }
        clip.text = lines.join("\n")
        clip.selectAll()
        clip.copy()
    }
    function paste() {
        if (readOnly) return
        clip.text = ""
        clip.paste()
        const txt = clip.text.replace(/\r/g, "")
        if (txt === "") return
        const lines = txt.split("\n")
        if (lines.length > 1 && lines[lines.length - 1] === "") lines.pop()
        beginBatch()
        for (let i = 0; i < lines.length; ++i) {
            const parts = lines[i].split("\t")
            for (let j = 0; j < parts.length; ++j) {
                const r = selection.r1 + i, c = selection.c1 + j
                if (r < rows && c < columns) _ensure(r, c).text = parts[j]
            }
        }
        endBatch()
    }

    function beginEdit(initialText) {
        if (readOnly) return
        const m = _masterOf(curRow, curCol)
        editor.row = m.r; editor.col = m.c
        editor.x = _colX[m.c]; editor.y = _rowY[m.r]
        editor.width = _spanW(m.c, m.cs); editor.height = _spanH(m.r, m.rs)
        editor.text = initialText !== undefined ? initialText : cellText(m.r, m.c)
        editor.visible = true
        editor.forceActiveFocus()
        if (initialText === undefined) editor.selectAll()
        else editor.cursorPosition = editor.text.length
    }
    function commitEdit() {
        if (!editor.visible) return
        editor.visible = false
        if (editor.text !== cellText(editor.row, editor.col))
            setCellText(editor.row, editor.col, editor.text)
        table.forceActiveFocus()
    }
    function cancelEdit() { editor.visible = false; table.forceActiveFocus() }

    function _ensure(r, c) {
        const key = r + "," + c
        let d = _cells[key]
        if (!d) { d = {}; _cells[key] = d }
        return d
    }
    function _touch() { if (_batch === 0) revision++ }
    function _snapshot() {
        return JSON.stringify({ rows: rows, columns: columns, cells: _cells, merges: _merges, colW: _colW, rowH: _rowH })
    }
    function _restore(json) {
        const o = JSON.parse(json)
        rows = o.rows; columns = o.columns
        _cells = o.cells || {}
        _merges = o.merges || []
        _colW = o.colW || []; _rowH = o.rowH || []
        _syncSizes()
        _rebuildCover()
        revision++
    }
    function _pushUndo() {
        if (_batch > 0) return
        _undo.push(_snapshot())
        if (_undo.length > 60) _undo.shift()
        _redo = []
    }
    function _forSelection(fn) {
        const s = selection
        for (let r = s.r1; r <= s.r2; ++r)
            for (let c = s.c1; c <= s.c2; ++c)
                fn(r, c)
    }
    function _intersects(m, s) {
        return !(m.r + m.rs - 1 < s.r1 || m.r > s.r2 || m.c + m.cs - 1 < s.c1 || m.c > s.c2)
    }
    function _expand(s) {
        let changed = true
        while (changed) {
            changed = false
            for (const m of _merges) {
                if (_intersects(m, s)) {
                    const r2 = m.r + m.rs - 1, c2 = m.c + m.cs - 1
                    if (m.r < s.r1) { s.r1 = m.r; changed = true }
                    if (m.c < s.c1) { s.c1 = m.c; changed = true }
                    if (r2 > s.r2) { s.r2 = r2; changed = true }
                    if (c2 > s.c2) { s.c2 = c2; changed = true }
                }
            }
        }
        return s
    }
    function _rebuildCover() {
        const cov = {}
        for (let i = 0; i < _merges.length; ++i) {
            const m = _merges[i]
            for (let r = m.r; r < m.r + m.rs; ++r)
                for (let c = m.c; c < m.c + m.cs; ++c)
                    cov[r + "," + c] = i
        }
        _cover = cov
    }
    function _masterOf(r, c) {
        const i = _cover[r + "," + c]
        if (i === undefined) return { r: r, c: c, rs: 1, cs: 1 }
        return _merges[i]
    }
    function _spanW(c, cs) { return _colX[Math.min(columns, c + cs)] - _colX[c] }
    function _spanH(r, rs) { return _rowY[Math.min(rows, r + rs)] - _rowY[r] }

    function _syncSizes() {
        const cw = _colW.slice(0, columns), rh = _rowH.slice(0, rows)
        while (cw.length < columns) cw.push(defaultColumnWidth)
        while (rh.length < rows) rh.push(defaultRowHeight)
        _colW = cw; _rowH = rh
        _relayout()
    }
    function _relayout() {
        const cx = [0], ry = [0]
        for (let c = 0; c < columns; ++c) cx.push(cx[c] + (_colW[c] || defaultColumnWidth))
        for (let r = 0; r < rows; ++r) ry.push(ry[r] + (_rowH[r] || defaultRowHeight))
        _colX = cx; _rowY = ry
    }
    function _indexAt(offsets, count, v) {
        if (v <= 0) return 0
        let lo = 0, hi = count - 1
        while (lo < hi) {
            const mid = (lo + hi + 1) >> 1
            if (offsets[mid] <= v) lo = mid; else hi = mid - 1
        }
        return lo
    }
    function _cellAt(x, y) { return { r: _indexAt(_rowY, rows, y), c: _indexAt(_colX, columns, x) } }

    function _move(dr, dc, extend) {
        let r = curRow, c = curCol
        if (extend) {
            let er = (selection.r1 === curRow) ? selection.r2 : selection.r1
            let ec = (selection.c1 === curCol) ? selection.c2 : selection.c1
            er = Math.max(0, Math.min(rows - 1, er + dr)); ec = Math.max(0, Math.min(columns - 1, ec + dc))
            const keepR = curRow, keepC = curCol
            select(keepR, keepC, er, ec)
            curRow = keepR; curCol = keepC
            _ensureVisible(er, ec)
            return
        }
        const m = _masterOf(r, c)
        if (dc > 0) c = m.c + m.cs
        else if (dc < 0) c = m.c - 1
        if (dr > 0) r = m.r + m.rs
        else if (dr < 0) r = m.r - 1
        r = Math.max(0, Math.min(rows - 1, r)); c = Math.max(0, Math.min(columns - 1, c))
        const t = _masterOf(r, c)
        select(t.r, t.c)
        _ensureVisible(t.r, t.c)
        selectionChangedByUser()
    }
    function _ensureVisible(r, c) {
        const x1 = _colX[c], x2 = _colX[c + 1], y1 = _rowY[r], y2 = _rowY[r + 1]
        if (x1 < flick.contentX) flick.contentX = x1
        else if (x2 > flick.contentX + flick.width) flick.contentX = Math.min(Math.max(0, flick.contentWidth - flick.width), x2 - flick.width)
        if (y1 < flick.contentY) flick.contentY = y1
        else if (y2 > flick.contentY + flick.height) flick.contentY = Math.min(Math.max(0, flick.contentHeight - flick.height), y2 - flick.height)
    }

    function _rawValue(r, c, depth) {
        const t = cellText(r, c)
        if (t.length > 0 && t[0] === "=") {
            if (depth > 40) return "#REF!"
            try { return _evalFormula(t.substring(1), depth + 1) }
            catch (e) { return typeof e === "string" ? e : "#ERR!" }
        }
        return t
    }
    function _display(r, c, depth) {
        const v = _rawValue(r, c, depth)
        const d = cell(r, c)
        const fmt = d && d.fmt ? d.fmt : "general"
        const n = typeof v === "number" ? v : (v !== "" && !isNaN(Number(v)) ? Number(v) : NaN)
        if (isNaN(n)) return v
        if (fmt === "percent") return (n * 100).toFixed(1) + "%"
        if (fmt === "fixed2") return n.toFixed(2)
        if (typeof v === "number") return Math.abs(n - Math.round(n)) < 1e-9 ? String(Math.round(n)) : String(Math.round(n * 10000) / 10000)
        return v
    }
    function _parseRef(letters, digits) {
        let c = 0
        for (let i = 0; i < letters.length; ++i) c = c * 26 + (letters.charCodeAt(i) - 64)
        return { r: parseInt(digits) - 1, c: c - 1 }
    }
    function _evalFormula(expr, depth) {
        const s = expr.toUpperCase()
        let pos = 0
        const self = table
        function ws() { while (pos < s.length && s[pos] === " ") pos++ }
        function num(r, c) {
            const v = self._rawValue(r, c, depth)
            if (typeof v === "string" && v.length > 0 && v[0] === "#") throw v
            const n = Number(v)
            return isNaN(n) || v === "" ? 0 : n
        }
        function rangeVals(a, b, out) {
            for (let r = Math.min(a.r, b.r); r <= Math.max(a.r, b.r); ++r)
                for (let c = Math.min(a.c, b.c); c <= Math.max(a.c, b.c); ++c) {
                    const v = self._rawValue(r, c, depth)
                    if (typeof v === "string" && v.length > 0 && v[0] === "#") throw v
                    if (v !== "" && !isNaN(Number(v))) out.push(Number(v))
                }
        }
        function args() {
            const out = []
            ws()
            if (s[pos] === ")") { pos++; return out }
            for (;;) {
                ws()
                const m = /^([A-Z]+)(\d+):([A-Z]+)(\d+)/.exec(s.substring(pos))
                if (m) { pos += m[0].length; rangeVals(self._parseRef(m[1], m[2]), self._parseRef(m[3], m[4]), out) }
                else out.push(expression())
                ws()
                if (s[pos] === ",") { pos++; continue }
                if (s[pos] === ")") { pos++; return out }
                throw "#ERR!"
            }
        }
        function call(name, a) {
            switch (name) {
            case "SUM": return a.reduce((x, y) => x + y, 0)
            case "AVERAGE": case "AVG": if (a.length === 0) throw "#DIV/0!"; return a.reduce((x, y) => x + y, 0) / a.length
            case "MIN": return a.length ? Math.min.apply(null, a) : 0
            case "MAX": return a.length ? Math.max.apply(null, a) : 0
            case "COUNT": return a.length
            case "ABS": return Math.abs(a[0] || 0)
            case "ROUND": { const p = Math.pow(10, a[1] || 0); return Math.round((a[0] || 0) * p) / p }
            }
            throw "#NAME?"
        }
        function factor() {
            ws()
            const ch = s[pos]
            if (ch === "-") { pos++; return -factor() }
            if (ch === "+") { pos++; return factor() }
            if (ch === "(") {
                pos++
                const v = expression()
                ws()
                if (s[pos] !== ")") throw "#ERR!"
                pos++
                return v
            }
            const rest = s.substring(pos)
            let m = /^\d+(\.\d+)?/.exec(rest)
            if (m) { pos += m[0].length; return parseFloat(m[0]) }
            m = /^([A-Z]+)\(/.exec(rest)
            if (m) { pos += m[0].length; return call(m[1], args()) }
            m = /^([A-Z]+)(\d+)/.exec(rest)
            if (m) { pos += m[0].length; const ref = self._parseRef(m[1], m[2]); return num(ref.r, ref.c) }
            throw "#ERR!"
        }
        function term() {
            let v = factor()
            for (;;) {
                ws()
                if (s[pos] === "*") { pos++; v *= factor() }
                else if (s[pos] === "/") { pos++; const d = factor(); if (d === 0) throw "#DIV/0!"; v /= d }
                else return v
            }
        }
        function expression() {
            let v = term()
            for (;;) {
                ws()
                if (s[pos] === "+") { pos++; v += term() }
                else if (s[pos] === "-") { pos++; v -= term() }
                else return v
            }
        }
        const result = expression()
        ws()
        if (pos < s.length) throw "#ERR!"
        return result
    }

    onRowsChanged: { _syncSizes(); select(Math.min(curRow, rows - 1), Math.min(curCol, columns - 1)) }
    onColumnsChanged: { _syncSizes(); select(Math.min(curRow, rows - 1), Math.min(curCol, columns - 1)) }
    Component.onCompleted: { _syncSizes(); _rebuildCover() }

    TextEdit { id: clip; visible: false }

    focus: true
    Keys.onPressed: (e) => {
        if (editor.visible) return
        const ctrl = (e.modifiers & Qt.ControlModifier)
        const shift = (e.modifiers & Qt.ShiftModifier)
        if (ctrl) {
            switch (e.key) {
            case Qt.Key_C: copySelection(); break
            case Qt.Key_V: paste(); break
            case Qt.Key_Z: undo(); break
            case Qt.Key_Y: redo(); break
            case Qt.Key_B: toggleBold(); break
            case Qt.Key_I: toggleItalic(); break
            case Qt.Key_A: select(0, 0, rows - 1, columns - 1); break
            default: return
            }
            e.accepted = true
            return
        }
        switch (e.key) {
        case Qt.Key_Left: _move(0, -1, shift); break
        case Qt.Key_Right: _move(0, 1, shift); break
        case Qt.Key_Up: _move(-1, 0, shift); break
        case Qt.Key_Down: _move(1, 0, shift); break
        case Qt.Key_Tab: _move(0, 1, false); break
        case Qt.Key_Backtab: _move(0, -1, false); break
        case Qt.Key_Return:
        case Qt.Key_Enter: beginEdit(); break
        case Qt.Key_F2: beginEdit(); break
        case Qt.Key_Delete:
        case Qt.Key_Backspace: clearContents(); break
        default:
            if (e.text.length > 0 && e.text.charCodeAt(0) >= 32) { beginEdit(e.text); break }
            return
        }
        e.accepted = true
    }

    Rectangle { anchors.fill: parent; color: table.defaultBackground; border.color: table.gridColor }

    Rectangle {
        width: table.rowHeaderWidth; height: table.headerHeight
        color: table.headerColor
        border.color: table.gridColor
        Canvas {
            anchors.right: parent.right; anchors.bottom: parent.bottom
            anchors.margins: 3
            width: 10; height: 10
            onPaint: {
                const ctx = getContext("2d")
                ctx.fillStyle = "#b0b6bf"
                ctx.beginPath(); ctx.moveTo(width, 0); ctx.lineTo(width, height); ctx.lineTo(0, height); ctx.closePath(); ctx.fill()
            }
        }
        MouseArea { anchors.fill: parent; onClicked: { table.forceActiveFocus(); table.select(0, 0, table.rows - 1, table.columns - 1) } }
    }

    Item {
        id: colHeader
        x: table.rowHeaderWidth; width: parent.width - x; height: table.headerHeight
        clip: true
        Repeater {
            model: table.columns
            delegate: Rectangle {
                required property int index
                readonly property bool active: index >= table.selection.c1 && index <= table.selection.c2
                x: table._colX[index] - flick.contentX
                width: table._colW[index] || table.defaultColumnWidth
                height: colHeader.height
                color: active ? table.headerActiveColor : table.headerColor
                Rectangle { anchors.right: parent.right; width: 1; height: parent.height; color: table.gridColor }
                Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: active ? 2 : 1; color: active ? table.accentColor : table.gridColor }
                Text {
                    anchors.centerIn: parent
                    text: table.columnName(index)
                    color: active ? table.accentColor : table.headerTextColor
                    font.pixelSize: 12; font.bold: active
                }
                MouseArea {
                    anchors.fill: parent; anchors.rightMargin: 5
                    onPressed: (m) => {
                        table.forceActiveFocus()
                        if (m.modifiers & Qt.ShiftModifier) table.select(0, Math.min(table.curCol, index), table.rows - 1, Math.max(table.curCol, index))
                        else table.select(0, index, table.rows - 1, index)
                    }
                }
                MouseArea {
                    width: 8; height: parent.height; anchors.right: parent.right; anchors.rightMargin: -4
                    cursorShape: Qt.SplitHCursor
                    property real startX: 0
                    property real startW: 0
                    onPressed: (m) => { startX = mapToItem(colHeader, m.x, 0).x; startW = table._colW[index] }
                    onPositionChanged: (m) => { if (pressed) table.setColumnWidth(index, startW + mapToItem(colHeader, m.x, 0).x - startX) }
                    onDoubleClicked: table.setColumnWidth(index, table.defaultColumnWidth)
                }
            }
        }
    }

    Item {
        id: rowHeader
        y: table.headerHeight; width: table.rowHeaderWidth; height: parent.height - y
        clip: true
        Repeater {
            model: table.rows
            delegate: Rectangle {
                required property int index
                readonly property bool active: index >= table.selection.r1 && index <= table.selection.r2
                y: table._rowY[index] - flick.contentY
                height: table._rowH[index] || table.defaultRowHeight
                width: rowHeader.width
                color: active ? table.headerActiveColor : table.headerColor
                Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: table.gridColor }
                Rectangle { anchors.right: parent.right; width: active ? 2 : 1; height: parent.height; color: active ? table.accentColor : table.gridColor }
                Text {
                    anchors.centerIn: parent
                    text: index + 1
                    color: active ? table.accentColor : table.headerTextColor
                    font.pixelSize: 12; font.bold: active
                }
                MouseArea {
                    anchors.fill: parent; anchors.bottomMargin: 4
                    onPressed: (m) => {
                        table.forceActiveFocus()
                        if (m.modifiers & Qt.ShiftModifier) table.select(Math.min(table.curRow, index), 0, Math.max(table.curRow, index), table.columns - 1)
                        else table.select(index, 0, index, table.columns - 1)
                    }
                }
                MouseArea {
                    height: 6; width: parent.width; anchors.bottom: parent.bottom; anchors.bottomMargin: -3
                    cursorShape: Qt.SplitVCursor
                    property real startY: 0
                    property real startH: 0
                    onPressed: (m) => { startY = mapToItem(rowHeader, 0, m.y).y; startH = table._rowH[index] }
                    onPositionChanged: (m) => { if (pressed) table.setRowHeight(index, startH + mapToItem(rowHeader, 0, m.y).y - startY) }
                    onDoubleClicked: table.setRowHeight(index, table.defaultRowHeight)
                }
            }
        }
    }

    Flickable {
        id: flick
        x: table.rowHeaderWidth; y: table.headerHeight
        width: parent.width - x; height: parent.height - y
        clip: true
        contentWidth: table._colX[table.columns] + 1
        contentHeight: table._rowY[table.rows] + 1
        boundsBehavior: Flickable.StopAtBounds
        interactive: false
        ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded; interactive: true }
        ScrollBar.horizontal: ScrollBar { policy: ScrollBar.AsNeeded; interactive: true }

        WheelHandler {
            onWheel: (ev) => {
                const dy = ev.angleDelta.y, dx = ev.angleDelta.x
                if (ev.modifiers & Qt.ShiftModifier || dx !== 0) {
                    flick.contentX = Math.max(0, Math.min(Math.max(0, flick.contentWidth - flick.width), flick.contentX - (dx !== 0 ? dx : dy)))
                } else {
                    flick.contentY = Math.max(0, Math.min(Math.max(0, flick.contentHeight - flick.height), flick.contentY - dy))
                }
            }
        }

        Repeater {
            model: table.rows * table.columns
            delegate: Item {
                id: cellItem
                required property int index
                readonly property int r: Math.floor(index / table.columns)
                readonly property int c: index % table.columns
                readonly property var info: {
                    table.revision
                    table._cover
                    const i = table._cover[r + "," + c]
                    let rs = 1, cs = 1
                    if (i !== undefined) {
                        const m = table._merges[i]
                        if (m.r !== r || m.c !== c) return null
                        rs = m.rs; cs = m.cs
                    }
                    const d = table.cell(r, c) || {}
                    const disp = table.cellDisplay(r, c)
                    const isNum = disp !== "" && (typeof disp === "number" || !isNaN(Number(String(disp).replace("%", ""))))
                    return {
                        rs: rs, cs: cs, d: d, text: String(disp),
                        err: String(disp).length > 0 && String(disp)[0] === "#",
                        align: d.align ? d.align : (isNum ? "right" : "left")
                    }
                }
                visible: info !== null
                x: table._colX[c] || 0
                y: table._rowY[r] || 0
                width: info ? table._spanW(c, info.cs) : 0
                height: info ? table._spanH(r, info.rs) : 0

                Rectangle {
                    anchors.fill: parent
                    color: cellItem.info && cellItem.info.d.bg ? cellItem.info.d.bg : table.defaultBackground
                }
                Rectangle { anchors.right: parent.right; width: 1; height: parent.height; color: table.gridColor }
                Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: table.gridColor }
                Text {
                    anchors.fill: parent
                    anchors.leftMargin: 5; anchors.rightMargin: 6
                    visible: cellItem.info !== null
                    text: cellItem.info ? cellItem.info.text : ""
                    color: cellItem.info ? (cellItem.info.err ? "#dc2626" : (cellItem.info.d.fg ? cellItem.info.d.fg : table.defaultTextColor)) : "black"
                    font.family: table.fontFamily
                    font.pixelSize: cellItem.info && cellItem.info.d.size ? cellItem.info.d.size : table.defaultFontSize
                    font.bold: cellItem.info ? !!cellItem.info.d.bold : false
                    font.italic: cellItem.info ? !!cellItem.info.d.italic : false
                    verticalAlignment: Text.AlignVCenter
                    horizontalAlignment: !cellItem.info ? Text.AlignLeft
                                        : cellItem.info.align === "center" ? Text.AlignHCenter
                                        : cellItem.info.align === "right" ? Text.AlignRight : Text.AlignLeft
                    elide: Text.ElideRight
                    wrapMode: cellItem.info && cellItem.info.rs > 1 ? Text.Wrap : Text.NoWrap
                }
            }
        }

        Rectangle {
            id: selRect
            x: table._colX[table.selection.c1] - 1
            y: table._rowY[table.selection.r1] - 1
            width: table._colX[table.selection.c2 + 1] - table._colX[table.selection.c1] + 1
            height: table._rowY[table.selection.r2 + 1] - table._rowY[table.selection.r1] + 1
            color: Qt.rgba(table.accentColor.r, table.accentColor.g, table.accentColor.b, 0.08)
            border.color: table.accentColor
            border.width: 2
            Rectangle { width: 7; height: 7; color: table.accentColor; border.color: "white"; x: parent.width - 4; y: parent.height - 4 }
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton
            property int anchorR: 0
            property int anchorC: 0
            property bool wasAlreadySelected: false
            property bool didDrag: false
            onPressed: (m) => {
                table.commitEdit()
                table.forceActiveFocus()
                const p = table._cellAt(m.x, m.y)
                didDrag = false
                if (m.modifiers & Qt.ShiftModifier) {
                    wasAlreadySelected = false
                    const kr = table.curRow, kc = table.curCol
                    table.select(kr, kc, p.r, p.c); table.curRow = kr; table.curCol = kc
                } else {
                    const t = table._masterOf(p.r, p.c)
                    wasAlreadySelected = (t.r === table.curRow && t.c === table.curCol
                                          && table.selection.r1 === t.r && table.selection.c1 === t.c
                                          && table.selection.r2 === t.r + t.rs - 1 && table.selection.c2 === t.c + t.cs - 1)
                    anchorR = t.r; anchorC = t.c
                    table.select(t.r, t.c)
                }
                table.selectionChangedByUser()
            }
            onPositionChanged: (m) => {
                if (!pressed) return
                const p = table._cellAt(m.x, m.y)
                const t = table._masterOf(p.r, p.c)
                if (t.r !== anchorR || t.c !== anchorC) didDrag = true
                table.select(anchorR, anchorC, p.r, p.c)
                table.curRow = anchorR; table.curCol = anchorC
                const vx = m.x - flick.contentX, vy = m.y - flick.contentY
                if (vx > flick.width - 10) flick.contentX = Math.min(Math.max(0, flick.contentWidth - flick.width), flick.contentX + 20)
                if (vx < 10) flick.contentX = Math.max(0, flick.contentX - 20)
                if (vy > flick.height - 10) flick.contentY = Math.min(Math.max(0, flick.contentHeight - flick.height), flick.contentY + 20)
                if (vy < 10) flick.contentY = Math.max(0, flick.contentY - 20)
            }
            onReleased: {
                table.selectionChangedByUser()
                if (table.clickSelectedToEdit && wasAlreadySelected && !didDrag)
                    table.beginEdit()
            }
            onDoubleClicked: table.beginEdit()
        }

        TextField {
            id: editor
            property int row: 0
            property int col: 0
            visible: false
            z: 10
            padding: 4
            font.family: table.fontFamily
            font.pixelSize: table.defaultFontSize
            background: Rectangle { color: "white"; border.color: table.accentColor; border.width: 2 }
            Keys.onPressed: (e) => {
                if (e.key === Qt.Key_Escape) { table.cancelEdit(); e.accepted = true }
                else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) { table.commitEdit(); table._move(1, 0, false); e.accepted = true }
                else if (e.key === Qt.Key_Tab) { table.commitEdit(); table._move(0, 1, false); e.accepted = true }
            }
            onActiveFocusChanged: if (!activeFocus && visible) table.commitEdit()
        }
    }
}
