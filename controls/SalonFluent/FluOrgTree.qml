import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import FluentUI

// ============================================================================
// FluOrgTree —— 基于 FluentUI FluTreeView 封装的开箱即用部门通讯录/目录树（模块：SalonFluent）
// 其他项目用法：import SalonFluent
//
// 特点：调用方只需传入简洁的 treeData 层级数组 [{ title, key, role, contact, checked, children: [...] }]，
//       内部自动完成节点键补全、父子级联勾选、展开折叠、动态新增部门与成员、获取勾选人员名单。
// ============================================================================
Item {
    id: root

    implicitWidth: 680
    implicitHeight: 360

    // 简洁层级数据：[{ title: "公司总部", key: "hq", children: [{ title: "研发部", children: [...] }] }]
    property var treeData: []
    property bool checkable: true
    property bool showLine: true
    property int cellHeight: 34
    property int depthPadding: 18

    // 列头定义（注意：FluTreeView 内部 TableModel 要求 columnSource 初始化一次以保证零警告）
    property string titleHeader: "部门 / 成员姓名"
    property string roleHeader: "岗位 / 层级"
    property string contactHeader: "工号 / 分机"

    readonly property var checkedTitles: _checkedTitles
    readonly property int checkedCount: _checkedTitles.length
    readonly property var currentNode: _currentNode

    signal nodeClicked(var nodeData)
    signal checkedSelectionChanged(var checkedTitles)
    signal memberAdded(string deptTitle, string memberTitle)

    property var _internalTree: []
    property var _checkedTitles: []
    property var _currentNode: null
    property int _uidCounter: 100
    property bool _ready: false

    onTreeDataChanged: {
        if (_ready) {
            loadTreeData(treeData)
        }
    }

    Component.onCompleted: {
        treeView.columnSource = [
            { title: root.titleHeader,   dataIndex: "title",   width: 230, minimumWidth: 160, maximumWidth: 420, readOnly: true },
            { title: root.roleHeader,    dataIndex: "role",    width: 140, minimumWidth: 90,  maximumWidth: 260, readOnly: true },
            { title: root.contactHeader, dataIndex: "contact", width: 145, minimumWidth: 90,  maximumWidth: 280, readOnly: true }
        ]
        _ready = true
        loadTreeData(treeData)
    }

    function _cloneAndNormalize(nodes, depth) {
        if (!Array.isArray(nodes))
            return []
        const result = []
        for (let i = 0; i < nodes.length; ++i) {
            const src = nodes[i] || {}
            const hasChildrenProp = Array.isArray(src.children)
            const normChildren = hasChildrenProp ? _cloneAndNormalize(src.children, depth + 1) : []
            const isDept = hasChildrenProp || !!src.isDept
            const keyStr = String(src.key || src._key || ("node_" + (++_uidCounter)))
            const nodeObj = {
                _key: keyStr,
                key: keyStr,
                title: String(src.title || "未命名节点"),
                role: src.role !== undefined
                      ? String(src.role)
                      : (isDept ? (depth === 0 ? "总部组织" : ("下辖 " + normChildren.length + " 人")) : "正式员工"),
                contact: src.contact !== undefined ? String(src.contact) : (isDept ? "—" : "分机 8000"),
                checked: !!src.checked,
                isDept: isDept
            }
            if (normChildren.length > 0) {
                nodeObj.children = normChildren
            }
            result.push(nodeObj)
        }
        return result
    }

    function _captureCheckedKeysMap() {
        const map = {}
        const sel = treeView.selectionModel()
        if (sel && sel.length !== undefined) {
            for (let i = 0; i < sel.length; ++i) {
                const node = sel[i]
                if (node && !node.hasChildren() && node.data && node.data.key) {
                    map[String(node.data.key)] = true
                }
            }
        }
        return map
    }

    function _applyCheckedKeys(nodes, checkedMap) {
        if (!Array.isArray(nodes))
            return
        for (let i = 0; i < nodes.length; ++i) {
            const n = nodes[i]
            if (Array.isArray(n.children) && n.children.length > 0) {
                _applyCheckedKeys(n.children, checkedMap)
            } else {
                n.checked = !!checkedMap[String(n.key)]
            }
        }
    }

    function loadTreeData(list) {
        _internalTree = _cloneAndNormalize(list || [], 0)
        treeView.dataSource = _internalTree
        _updateCheckedState(false)
    }

    function expandAll() {
        treeView.allExpand()
    }

    function collapseAll() {
        treeView.allCollapse()
    }

    function getCheckedTitles() {
        const titles = []
        const sel = treeView.selectionModel()
        if (!sel || sel.length === undefined)
            return titles
        for (let i = 0; i < sel.length; ++i) {
            const node = sel[i]
            if (node && !node.hasChildren() && node.data && !node.data.isDept) {
                titles.push(String(node.data.title))
            }
        }
        return titles
    }

    function setAllChecked(checkedVal) {
        function mark(nodes) {
            if (!Array.isArray(nodes)) return
            for (let i = 0; i < nodes.length; ++i) {
                nodes[i].checked = !!checkedVal
                if (Array.isArray(nodes[i].children))
                    mark(nodes[i].children)
            }
        }
        mark(_internalTree)
        _internalTree = _cloneAndNormalize(_internalTree, 0)
        treeView.dataSource = _internalTree
        _updateCheckedState(true)
    }

    function addRootChild(deptTitle, memberTitle, memberRole, memberContact) {
        const dName = String(deptTitle || "").trim() || "综合办公部"
        const mName = String(memberTitle || "").trim() || "新同事"

        // 保留当前用户已勾选的人员状态
        const checkedMap = _captureCheckedKeysMap()
        _applyCheckedKeys(_internalTree, checkedMap)

        const newKey = "emp_" + (++_uidCounter)
        const newMember = {
            _key: newKey,
            key: newKey,
            title: mName,
            role: memberRole ? String(memberRole) : "新入职员工",
            contact: memberContact ? String(memberContact) : ("分机 " + (8100 + (_uidCounter % 800))),
            checked: true,
            isDept: false
        }

        // 若顶层是单一总部节点（如“公司总部”），优先在其下查找或新建部门；否则直接在根数组查找或新建
        let targetList = _internalTree
        if (_internalTree.length === 1 && _internalTree[0].isDept) {
            if (!Array.isArray(_internalTree[0].children))
                _internalTree[0].children = []
            targetList = _internalTree[0].children
        }

        let foundDept = null
        for (let i = 0; i < targetList.length; ++i) {
            if (targetList[i].title === dName) {
                foundDept = targetList[i]
                break
            }
        }

        if (foundDept) {
            if (!Array.isArray(foundDept.children))
                foundDept.children = []
            foundDept.children.push(newMember)
            foundDept.isDept = true
            foundDept.role = "下辖 " + foundDept.children.length + " 人"
        } else {
            const deptKey = "dept_" + (++_uidCounter)
            targetList.push({
                _key: deptKey,
                key: deptKey,
                title: dName,
                role: "下辖 1 人",
                contact: "新增部门",
                checked: false,
                isDept: true,
                children: [newMember]
            })
        }

        _internalTree = _cloneAndNormalize(_internalTree, 0)
        treeView.dataSource = _internalTree
        _currentNode = {
            title: newMember.title,
            key: newMember.key,
            role: newMember.role,
            contact: newMember.contact,
            isDept: false,
            deptName: dName
        }
        _updateCheckedState(true)
        memberAdded(dName, mName)
    }

    function _updateCheckedState(emitSignal) {
        const list = getCheckedTitles()
        _checkedTitles = list
        if (emitSignal) {
            checkedSelectionChanged(list)
        }
    }

    FluTreeView {
        id: treeView
        anchors.fill: parent
        radius: 8
        border.width: 1
        border.color: borderColor
        clip: true
        checkable: root.checkable
        showLine: root.showLine
        cellHeight: root.cellHeight
        depthPadding: root.depthPadding

        onCurrentChanged: {
            if (current && current.data) {
                const d = current.data
                const info = {
                    title: String(d.title || ""),
                    key: String(d.key || d._key || ""),
                    role: String(d.role || ""),
                    contact: String(d.contact || ""),
                    isDept: current.hasChildren() || !!d.isDept,
                    depth: current.depth
                }
                root._currentNode = info
                root.nodeClicked(info)
            }
        }
    }

    Connections {
        target: (treeView.view && treeView.view.model) ? treeView.view.model : null
        function onDataChanged() {
            root._updateCheckedState(true)
        }
    }
}
