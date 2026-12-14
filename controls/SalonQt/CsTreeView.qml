import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

// ============================================================================
// CsTreeView —— 纯 QML 多级树形控件（扁平化 ListModel + ListView，所属模块：SalonQt）
// 支持：父子双向三态复选框级联、动态增删重命名节点、层级连接线、关键字过滤、一键展开/折叠
// ============================================================================
Item {
    id: root

    // ---------------- 对外公开属性 ----------------
    property var treeData: []
    property bool checkable: true
    property bool showLines: true
    property string filterKeyword: ""
    property var selectedNodeInfo: null
    property var checkedLeafTitles: []

    property int rowHeight: 34
    property int indentWidth: 22
    property color accentColor: "#2563eb"
    property color borderColor: "#e2e8f0"
    property string selectedNodeId: ""

    // ---------------- 对外信号 ----------------
    signal nodeClicked(var node)
    signal checkedChanged(var checkedList)
    signal treeChanged(string action)

    // ---------------- 内部状态 ----------------
    property var _tree: []
    property int _idSeq: 1

    implicitWidth: 420
    implicitHeight: 360

    ListModel {
        id: flatModel
    }

    // ---------------- 内部树处理方法 ----------------
    function _nextId() {
        const id = "node_" + _idSeq
        _idSeq += 1
        return id
    }

    function _normalizeNodes(srcList, defaultExpand) {
        if (!srcList || !srcList.length)
            return []
        const out = []
        for (let i = 0; i < srcList.length; ++i) {
            const s = srcList[i] || {}
            const kids = _normalizeNodes(s.children, defaultExpand)
            let cs = 0
            if (s.checkState !== undefined)
                cs = Number(s.checkState) || 0
            else if (s.checked)
                cs = 2
            const node = {
                _id: _nextId(),
                title: String(s.title !== undefined ? s.title : "未命名节点"),
                icon: s.icon ? String(s.icon) : "",
                expanded: s.expanded !== undefined ? !!s.expanded : (defaultExpand !== false),
                checkState: cs,
                children: kids
            }
            if (cs === 2 && kids.length > 0)
                _setSubtreeCheck(node, 2)
            out.push(node)
        }
        return out
    }

    function _setSubtreeCheck(node, state) {
        node.checkState = state
        const kids = node.children || []
        for (let i = 0; i < kids.length; ++i)
            _setSubtreeCheck(kids[i], state)
    }

    function _recalcCheckStates(nodes) {
        for (let i = 0; i < nodes.length; ++i) {
            const n = nodes[i]
            const kids = n.children || []
            if (kids.length > 0) {
                _recalcCheckStates(kids)
                let fullCnt = 0
                let zeroCnt = 0
                for (let k = 0; k < kids.length; ++k) {
                    if (kids[k].checkState === 2) fullCnt += 1
                    else if (kids[k].checkState === 0) zeroCnt += 1
                }
                if (fullCnt === kids.length)
                    n.checkState = 2
                else if (zeroCnt === kids.length)
                    n.checkState = 0
                else
                    n.checkState = 1
            } else {
                n.checkState = (n.checkState === 2) ? 2 : 0
            }
        }
    }

    function _findNodeAndParent(nodes, targetId, parentNode, pathArr) {
        for (let i = 0; i < nodes.length; ++i) {
            const n = nodes[i]
            const curPath = pathArr.concat([n.title])
            if (n._id === targetId)
                return { node: n, parent: parentNode, list: nodes, index: i, path: curPath.join(" / "), depth: pathArr.length }
            if (n.children && n.children.length > 0) {
                const found = _findNodeAndParent(n.children, targetId, n, curPath)
                if (found)
                    return found
            }
        }
        return null
    }

    function _subtreeMatches(node, kw) {
        if (!kw)
            return true
        if (node.title.toLowerCase().indexOf(kw) >= 0)
            return true
        const kids = node.children || []
        for (let i = 0; i < kids.length; ++i) {
            if (_subtreeMatches(kids[i], kw))
                return true
        }
        return false
    }

    function _collectCheckedLeaves(nodes, out) {
        for (let i = 0; i < nodes.length; ++i) {
            const n = nodes[i]
            const kids = n.children || []
            if (kids.length === 0) {
                if (n.checkState === 2)
                    out.push(n.title)
            } else {
                _collectCheckedLeaves(kids, out)
            }
        }
    }

    function _defaultIcon(node) {
        if (node.icon && node.icon.length > 0)
            return node.icon
        const hasKids = node.children && node.children.length > 0
        if (hasKids)
            return node.expanded ? "📂" : "📁"
        return "📄"
    }

    function _makeNodeInfo(found) {
        if (!found || !found.node)
            return null
        const n = found.node
        const kids = n.children || []
        return {
            id: n._id,
            title: n.title,
            path: found.path,
            depth: found.depth,
            hasChildren: kids.length > 0,
            childCount: kids.length,
            checkState: n.checkState
        }
    }

    function _rebuildView(emitChecked) {
        _recalcCheckStates(_tree)

        // 1. 汇总已勾选末端节点
        const leaves = []
        _collectCheckedLeaves(_tree, leaves)
        checkedLeafTitles = leaves
        if (emitChecked)
            checkedChanged(leaves)

        // 2. 重建扁平化 ListModel
        const kw = (filterKeyword || "").trim().toLowerCase()
        const rows = []
        function walk(nodes, depth, pathPrefix, ancestorMatched) {
            for (let i = 0; i < nodes.length; ++i) {
                const n = nodes[i]
                const selfMatch = kw.length === 0 || ancestorMatched || n.title.toLowerCase().indexOf(kw) >= 0
                if (kw.length > 0 && !selfMatch && !_subtreeMatches(n, kw))
                    continue
                const fullPath = pathPrefix.length > 0 ? (pathPrefix + " / " + n.title) : n.title
                const kids = n.children || []
                const hasKids = kids.length > 0
                const isExp = kw.length > 0 ? true : !!n.expanded
                rows.push({
                    nodeId: n._id,
                    title: n.title,
                    iconText: _defaultIcon(n),
                    depth: depth,
                    hasChildren: hasKids,
                    expanded: isExp,
                    checkState: n.checkState,
                    pathText: fullPath,
                    childCount: kids.length
                })
                if (hasKids && isExp)
                    walk(kids, depth + 1, fullPath, selfMatch && kw.length > 0)
            }
        }
        walk(_tree, 0, "", false)

        flatModel.clear()
        for (let r = 0; r < rows.length; ++r)
            flatModel.append(rows[r])

        // 3. 同步当前选中节点信息
        if (selectedNodeId.length > 0) {
            const found = _findNodeAndParent(_tree, selectedNodeId, null, [])
            if (found) {
                selectedNodeInfo = _makeNodeInfo(found)
                return
            }
        }
        if (_tree.length > 0) {
            selectedNodeId = _tree[0]._id
            const firstFound = _findNodeAndParent(_tree, selectedNodeId, null, [])
            selectedNodeInfo = _makeNodeInfo(firstFound)
        } else {
            selectedNodeId = ""
            selectedNodeInfo = null
        }
    }

    function _toggleExpand(targetId) {
        const found = _findNodeAndParent(_tree, targetId, null, [])
        if (!found || !found.node.children || found.node.children.length === 0)
            return
        found.node.expanded = !found.node.expanded
        _rebuildView(false)
    }

    function _toggleCheck(targetId) {
        const found = _findNodeAndParent(_tree, targetId, null, [])
        if (!found)
            return
        const nextState = (found.node.checkState === 2) ? 0 : 2
        _setSubtreeCheck(found.node, nextState)
        _rebuildView(true)
    }

    function _selectById(targetId, fireSignal) {
        const found = _findNodeAndParent(_tree, targetId, null, [])
        if (!found)
            return
        selectedNodeId = targetId
        const info = _makeNodeInfo(found)
        selectedNodeInfo = info
        if (fireSignal)
            nodeClicked(info)
    }

    // ---------------- 对外公开方法 ----------------
    function loadTree(data) {
        _tree = _normalizeNodes(data || [], true)
        selectedNodeId = _tree.length > 0 ? _tree[0]._id : ""
        _rebuildView(true)
    }

    function addChildToSelected(title) {
        const cleanTitle = String(title || "").trim()
        if (cleanTitle.length === 0)
            return false
        const newChild = {
            _id: _nextId(),
            title: cleanTitle,
            icon: "",
            expanded: true,
            checkState: 0,
            children: []
        }
        if (selectedNodeId.length > 0) {
            const found = _findNodeAndParent(_tree, selectedNodeId, null, [])
            if (found && found.node) {
                if (!found.node.children)
                    found.node.children = []
                if (found.node.checkState === 2)
                    newChild.checkState = 2
                found.node.children.push(newChild)
                found.node.expanded = true
                selectedNodeId = newChild._id
                _rebuildView(true)
                treeChanged("add")
                return true
            }
        }
        _tree.push(newChild)
        selectedNodeId = newChild._id
        _rebuildView(true)
        treeChanged("add")
        return true
    }

    function renameSelected(newTitle) {
        const cleanTitle = String(newTitle || "").trim()
        if (cleanTitle.length === 0 || selectedNodeId.length === 0)
            return false
        const found = _findNodeAndParent(_tree, selectedNodeId, null, [])
        if (!found)
            return false
        found.node.title = cleanTitle
        _rebuildView(true)
        treeChanged("rename")
        return true
    }

    function removeSelected() {
        if (selectedNodeId.length === 0)
            return false
        const found = _findNodeAndParent(_tree, selectedNodeId, null, [])
        if (!found)
            return false
        found.list.splice(found.index, 1)
        if (found.parent)
            selectedNodeId = found.parent._id
        else if (_tree.length > 0)
            selectedNodeId = _tree[0]._id
        else
            selectedNodeId = ""
        _rebuildView(true)
        treeChanged("remove")
        return true
    }

    function expandAll() {
        function walk(list) {
            for (let i = 0; i < list.length; ++i) {
                if (list[i].children && list[i].children.length > 0) {
                    list[i].expanded = true
                    walk(list[i].children)
                }
            }
        }
        walk(_tree)
        _rebuildView(false)
        treeChanged("expandAll")
    }

    function collapseAll() {
        function walk(list) {
            for (let i = 0; i < list.length; ++i) {
                if (list[i].children && list[i].children.length > 0) {
                    list[i].expanded = false
                    walk(list[i].children)
                }
            }
        }
        walk(_tree)
        _rebuildView(false)
        treeChanged("collapseAll")
    }

    function setAllChecked(checked) {
        const st = checked ? 2 : 0
        for (let i = 0; i < _tree.length; ++i)
            _setSubtreeCheck(_tree[i], st)
        _rebuildView(true)
    }

    onTreeDataChanged: loadTree(treeData)
    onFilterKeywordChanged: _rebuildView(false)
    Component.onCompleted: {
        if (_tree.length === 0 && treeData && treeData.length > 0)
            loadTree(treeData)
    }

    // ---------------- 视觉主体 ----------------
    Rectangle {
        anchors.fill: parent
        radius: 8
        color: "#ffffff"
        border.color: root.borderColor
        clip: true

        ListView {
            id: treeListView
            anchors.fill: parent
            anchors.margins: 6
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            model: flatModel
            ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

            delegate: Item {
                id: rowItem
                required property int index
                required property string nodeId
                required property string title
                required property string iconText
                required property int depth
                required property bool hasChildren
                required property bool expanded
                required property int checkState
                required property string pathText
                required property int childCount

                readonly property bool isSelected: root.selectedNodeId === nodeId

                width: treeListView.width
                height: root.rowHeight

                // 选中与悬停背景
                Rectangle {
                    anchors.fill: parent
                    anchors.leftMargin: 2
                    anchors.rightMargin: 4
                    radius: 6
                    color: rowItem.isSelected ? "#dbeafe" : (rowHover.hovered ? "#f1f5f9" : "transparent")
                    border.color: rowItem.isSelected ? "#93c5fd" : "transparent"
                }

                HoverHandler { id: rowHover }

                // 层级辅助连接线
                Repeater {
                    model: root.showLines ? rowItem.depth : 0
                    delegate: Rectangle {
                        required property int index
                        x: 16 + index * root.indentWidth
                        y: 0
                        width: 1
                        height: rowItem.height
                        color: "#e2e8f0"
                    }
                }

                Rectangle {
                    visible: root.showLines && rowItem.depth > 0
                    x: 16 + (rowItem.depth - 1) * root.indentWidth
                    y: rowItem.height / 2
                    width: 12
                    height: 1
                    color: "#cbd5e1"
                }

                // 点击整行选中节点，双击展开/折叠分支
                MouseArea {
                    anchors.fill: parent
                    onClicked: root._selectById(rowItem.nodeId, true)
                    onDoubleClicked: {
                        if (rowItem.hasChildren)
                            root._toggleExpand(rowItem.nodeId)
                    }
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 8 + rowItem.depth * root.indentWidth
                    anchors.rightMargin: 10
                    spacing: 6

                    // 1. 展开/折叠箭头
                    Item {
                        Layout.preferredWidth: 20
                        Layout.preferredHeight: 20

                        Rectangle {
                            anchors.fill: parent
                            radius: 4
                            visible: rowItem.hasChildren && expMouse.containsMouse
                            color: "#e2e8f0"
                        }

                        Text {
                            anchors.centerIn: parent
                            visible: rowItem.hasChildren
                            text: rowItem.expanded ? "▾" : "▸"
                            font.pixelSize: 13
                            font.bold: true
                            color: "#475569"
                        }

                        MouseArea {
                            id: expMouse
                            anchors.fill: parent
                            enabled: rowItem.hasChildren
                            hoverEnabled: true
                            cursorShape: rowItem.hasChildren ? Qt.PointingHandCursor : Qt.ArrowCursor
                            onClicked: {
                                root._selectById(rowItem.nodeId, false)
                                root._toggleExpand(rowItem.nodeId)
                            }
                        }
                    }

                    // 2. 三态复选框（全选 ✓ / 半选 − / 未选）
                    Item {
                        visible: root.checkable
                        Layout.preferredWidth: 18
                        Layout.preferredHeight: 18

                        Rectangle {
                            anchors.fill: parent
                            radius: 4
                            color: rowItem.checkState === 2 ? root.accentColor
                                 : rowItem.checkState === 1 ? "#dbeafe" : "#ffffff"
                            border.color: rowItem.checkState > 0 ? root.accentColor
                                        : (chkMouse.containsMouse ? "#64748b" : "#cbd5e1")
                            border.width: 1.5

                            Text {
                                anchors.centerIn: parent
                                visible: rowItem.checkState === 2
                                text: "✓"
                                font.pixelSize: 12
                                font.bold: true
                                color: "#ffffff"
                            }

                            Rectangle {
                                anchors.centerIn: parent
                                visible: rowItem.checkState === 1
                                width: 10
                                height: 2.5
                                radius: 1
                                color: root.accentColor
                            }
                        }

                        MouseArea {
                            id: chkMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                root._selectById(rowItem.nodeId, false)
                                root._toggleCheck(rowItem.nodeId)
                            }
                        }
                    }

                    // 3. 节点图标与标题
                    Text {
                        text: rowItem.iconText
                        font.pixelSize: 14
                    }

                    Text {
                        Layout.fillWidth: true
                        text: rowItem.title
                        font.pixelSize: 13
                        font.bold: rowItem.hasChildren || rowItem.isSelected
                        color: rowItem.isSelected ? "#1e3a8a" : "#1e293b"
                        elide: Text.ElideRight
                    }

                    // 4. 子项数量小徽标
                    Rectangle {
                        visible: rowItem.hasChildren
                        Layout.preferredHeight: 18
                        Layout.preferredWidth: cntText.implicitWidth + 12
                        radius: 9
                        color: rowItem.isSelected ? "#bfdbfe" : "#f1f5f9"

                        Text {
                            id: cntText
                            anchors.centerIn: parent
                            text: String(rowItem.childCount)
                            font.pixelSize: 11
                            font.bold: true
                            color: rowItem.isSelected ? "#1d4ed8" : "#64748b"
                        }
                    }
                }
            }

            Text {
                anchors.centerIn: parent
                visible: flatModel.count === 0
                text: root.filterKeyword.length > 0 ? "没有找到包含「" + root.filterKeyword + "」的节点" : "暂无树形数据"
                font.pixelSize: 13
                color: "#94a3b8"
            }
        }
    }
}
