import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import SalonQt
import "../.."

// CsDataTable 交互演示与说明页：《公司员工通讯录与工作进度表》
ControlShowcase {
    id: page
    controlName: "CsDataTable"
    moduleUri: "SalonQt"
    brief: "通用可编辑业务数据表格：支持双击原地修改文字/进度、点击状态胶囊直接切换状态、拖拽列宽、表头排序与关键词搜索"
    demoHeight: 480

    guidePoints: [
        "【三种超直观改法】① 双击任意姓名、职位、电话或进度条格子，原地弹出输入框按回车立即保存；② 直接单击『在岗 / 出差 / 休假』彩色胶囊即可一键切换状态；③ 点击行尾『修改』按钮可弹窗修改整行所有字段。",
        "【快速添加与删除】在顶部填写姓名、选择部门、填写电话后点击『+ 添加新员工』，新记录立刻插入第一行；点击行尾『删除』即可移除该行。",
        "【排序、列宽与搜索】点击任意列头可按中文拼音或数值升/降序排列；拖动列头右侧竖线可自由调节列宽；右上角搜索框输入关键字可实时过滤数据。"
    ]

    codeExample: `import QtQuick
import SalonQt   // 若单文件复制 CsDataTable.qml 到同目录，删掉本行即可

CsDataTable {
    id: empTable
    width: 780; height: 420   // 若作为子组件铺满父容器，可改为 anchors.fill: parent
    striped: true
    editable: true

    columns: [
        { title: "姓名", key: "name", width: 100, type: "text" },
        { title: "部门", key: "dept", width: 110, type: "text" },
        { title: "本周进度", key: "progress", width: 160, type: "progress" },
        { title: "在岗状态", key: "status", width: 110, type: "tag", tagOptions: ["在岗", "出差", "休假"] }
    ]

    initialRows: [
        { name: "张三", dept: "研发部", progress: 85, status: "在岗" },
        { name: "李四", dept: "产品部", progress: 60, status: "出差" }
    ]

    onCellEdited: (row, key, value) => {
        console.log("第", row + 1, "行字段", key, "已更新为:", value)
    }
}`

    apiList: [
        { name: "columns", kind: "属性 (array)", desc: "列定义数组：[{ title, key, width, type: 'text'|'tag'|'progress', tagOptions }]" },
        { name: "initialRows", kind: "属性 (array)", desc: "初始业务数据对象数组，赋值后自动深拷贝加载到表格中" },
        { name: "editable / striped", kind: "属性 (bool)", desc: "editable 控制是否允许编辑与删除；striped 控制奇偶斑马纹背景" },
        { name: "filterKeyword", kind: "属性 (string)", desc: "搜索关键字，非空时自动跨所有列实时匹配过滤显示" },
        { name: "showActions", kind: "属性 (bool)", desc: "是否在最右侧显示『修改 / 删除』快捷操作列" },
        { name: "prependRow(obj) / appendRow(obj)", kind: "方法", desc: "在表格首行插入或末尾追加一条新记录对象，并触发 rowAdded 信号" },
        { name: "updateCell(rowIdx, key, val)", kind: "方法", desc: "更新指定行的某个字段值，并触发 cellEdited 信号" },
        { name: "removeRow(rowIdx)", kind: "方法", desc: "删除指定行数据，并触发 rowRemoved 信号" },
        { name: "sortBy(key, asc)", kind: "方法", desc: "按指定列字段升序(true)或降序(false)排序（自动识别数字与中文）" },
        { name: "cellEdited(row, key, value)", kind: "信号", desc: "用户通过双击、点击状态胶囊或修改弹窗更新单元格后触发" },
        { name: "rowAdded(row) / rowRemoved(row)", kind: "信号", desc: "新增数据行或删除数据行后触发，携带对应行对象" }
    ]

    readonly property var defaultEmployees: [
        { name: "张三", dept: "研发部", role: "客户端工程师", phone: "138-0013-8101", progress: 92, status: "在岗" },
        { name: "李四", dept: "产品部", role: "高级产品经理", phone: "139-2210-5602", progress: 78, status: "出差" },
        { name: "王五", dept: "设计部", role: "UI 视觉设计师", phone: "136-5188-3309", progress: 85, status: "在岗" },
        { name: "赵六", dept: "研发部", role: "前端开发工程师", phone: "137-6680-1920", progress: 65, status: "在岗" },
        { name: "陈静", dept: "行政部", role: "人事行政专员", phone: "135-0192-7741", progress: 100, status: "在岗" },
        { name: "周明", dept: "市场部", role: "渠道拓展主管", phone: "186-1105-4822", progress: 50, status: "出差" },
        { name: "林雪", dept: "设计部", role: "交互体验设计师", phone: "158-9023-6115", progress: 40, status: "休假" },
        { name: "吴刚", dept: "研发部", role: "测试质量工程师", phone: "189-3341-0988", progress: 88, status: "在岗" }
    ]

    ColumnLayout {
        anchors.fill: parent
        spacing: 8

        // ---------------- 1. 顶部操作栏第 1 行：快捷新增员工 ----------------
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 42
            radius: 6
            color: "#eff6ff"
            border.color: "#bfdbfe"

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 10
                anchors.rightMargin: 10
                spacing: 8

                Text {
                    text: "新增员工："
                    font.pixelSize: 12
                    font.bold: true
                    color: "#1e40af"
                }

                TextField {
                    id: nameInput
                    Layout.preferredWidth: 96
                    implicitHeight: 28
                    placeholderText: "员工姓名"
                    text: "刘洋"
                    font.pixelSize: 12
                }

                ComboBox {
                    id: deptCombo
                    Layout.preferredWidth: 102
                    implicitHeight: 28
                    font.pixelSize: 12
                    model: ["研发部", "产品部", "设计部", "市场部", "行政部"]
                }

                TextField {
                    id: roleInput
                    Layout.preferredWidth: 118
                    implicitHeight: 28
                    placeholderText: "职位名称"
                    text: "项目协调员"
                    font.pixelSize: 12
                }

                TextField {
                    id: phoneInput
                    Layout.preferredWidth: 128
                    implicitHeight: 28
                    placeholderText: "联系电话"
                    text: "131-8899-2026"
                    font.pixelSize: 12
                }

                Button {
                    text: "+ 添加新员工"
                    highlighted: true
                    implicitHeight: 28
                    onClicked: {
                        const empName = nameInput.text.trim() || "新同事"
                        empTable.prependRow({
                            name: empName,
                            dept: deptCombo.currentText,
                            role: roleInput.text.trim() || "部门专员",
                            phone: phoneInput.text.trim() || "138-0000-0000",
                            progress: 35,
                            status: "在岗"
                        })
                    }
                }

                Item { Layout.fillWidth: true }

                Text {
                    text: "共 " + empTable.visibleRowCount + " / " + empTable.rowCount + " 人"
                    font.pixelSize: 12
                    font.bold: true
                    color: "#1e40af"
                }
            }
        }

        // ---------------- 2. 顶部操作栏第 2 行：搜索、开关属性、提示与重置 ----------------
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 38
            radius: 6
            color: "#f8fafc"
            border.color: "#e2e8f0"

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 10
                anchors.rightMargin: 10
                spacing: 10

                TextField {
                    id: searchInput
                    Layout.preferredWidth: 220
                    implicitHeight: 28
                    placeholderText: "🔍 搜索姓名 / 部门 / 职位 / 状态..."
                    font.pixelSize: 12
                    onTextChanged: {
                        empTable.filterKeyword = text
                        page.lastEvent = text.length > 0
                                         ? "实时筛选关键字「" + text + "」，匹配到 " + empTable.visibleRowCount + " 条记录"
                                         : "已清空搜索筛选，显示全部 " + empTable.rowCount + " 名员工"
                    }
                }

                CheckBox {
                    text: "斑马纹"
                    checked: empTable.striped
                    onToggled: {
                        empTable.striped = checked
                        page.lastEvent = "切换属性 striped = " + checked
                    }
                }

                CheckBox {
                    text: "允许编辑"
                    checked: empTable.editable
                    onToggled: {
                        empTable.editable = checked
                        page.lastEvent = "切换属性 editable = " + checked
                    }
                }

                CheckBox {
                    text: "显示操作列"
                    checked: empTable.showActions
                    onToggled: {
                        empTable.showActions = checked
                        page.lastEvent = "切换属性 showActions = " + checked
                    }
                }

                Item { Layout.fillWidth: true }

                Text {
                    text: "💡 提示：双击单元格直接改字，单击状态胶囊直接切换"
                    font.pixelSize: 12
                    color: "#64748b"
                }

                Button {
                    text: "重置表格"
                    implicitHeight: 28
                    onClicked: {
                        searchInput.text = ""
                        empTable.resetRows(page.defaultEmployees)
                        page.lastEvent = "已恢复《公司员工通讯录与工作进度表》默认 8 名员工数据"
                    }
                }
            }
        }

        // ---------------- 3. 真正实例化的 SalonQt.CsDataTable ----------------
        CsDataTable {
            id: empTable
            Layout.fillWidth: true
            Layout.fillHeight: true

            columns: [
                { title: "姓名", key: "name", width: 96, type: "text" },
                { title: "所属部门", key: "dept", width: 104, type: "text" },
                { title: "职位", key: "role", width: 145, type: "text" },
                { title: "联系电话", key: "phone", width: 138, type: "text" },
                { title: "本周任务进度", key: "progress", width: 175, type: "progress" },
                { title: "在岗状态", key: "status", width: 112, type: "tag", tagOptions: ["在岗", "出差", "休假"] }
            ]

            initialRows: page.defaultEmployees

            onCellEdited: (row, key, value) => {
                page.lastEvent = "信号 cellEdited -> 第 " + (row + 1) + " 行字段 [" + key + "] 已修改为：「" + value + "」"
            }

            onRowAdded: (row) => {
                page.lastEvent = "信号 rowAdded -> 已添加员工「" + row.name + "（" + row.dept + " · " + row.role + "）」到第一行"
            }

            onRowRemoved: (row) => {
                page.lastEvent = "信号 rowRemoved -> 已删除员工「" + row.name + "」的通讯录记录"
            }
        }
    }
}
