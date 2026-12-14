import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import FluentUI
import SalonFluent
import "../.."

// FluSheetTable 交互演示与说明页（通过 import SalonFluent 引入控件）
ControlShowcase {
    id: page
    controlName: "FluSheetTable"
    moduleUri: "SalonFluent"
    brief: "基于 FluentUI 封装的可编辑数据表：传入列与数据即可拥有双击改字、弹窗编辑、勾选删除、状态切换、搜索与分页"
    demoHeight: 490
    darkMode: FluTheme.dark

    guidePoints: [
        "【三种超简单改内容方式】① 直接双击任意单元格打字回车；② 点击每行右侧的『修改』按钮弹窗修改整行；③ 直接点击『借阅状态』彩色胶囊即可切换（在馆可借 / 已借出 / 预约保留）。",
        "【添加与删除数据】在上方输入书名、作者、库存，点『+ 添加新书』立即插入到第一行；勾选左侧复选框点『删除已勾选』或点行内『删除』均可删除。",
        "【搜索、排序与分页】在搜索框输入书名或作者自动实时过滤；点击『按库存排序 / 按好评率排序』一键排序；底部自带分页器。"
    ]

    codeExample: `import QtQuick
import SalonFluent   // 前置条件：CMake 链接 SalonFluentplugin，main.cpp 使用 QApplication + Basic 风格

FluSheetTable {
    id: bookTable
    width: 820; height: 420   // 若作为子组件铺满父容器，可改为 anchors.fill: parent
    pageSize: 8

    // 1. 声明列（type 支持 "text" 普通可编辑列、"tag" 彩色状态列、"progress" 进度条列）
    columns: [
        { title: "图书名称", key: "title", width: 200 },
        { title: "作者",     key: "author", width: 130 },
        { title: "库存(本)", key: "stock", width: 100 },
        { title: "读者好评率", key: "rating", width: 150, type: "progress" },
        { title: "借阅状态", key: "status", width: 120, type: "tag" }
    ]

    // 2. 传入初始数据，即可自动支持编辑、勾选、删除与分页
    initialRows: [
        { title: "活着", author: "余华", stock: 12, rating: 96, status: "在馆可借" },
        { title: "三体全集", author: "刘慈欣", stock: 5, rating: 98, status: "已借出" }
    ]

    // 3. 动态添加一行：bookTable.prependRow({ title: "新书", author: "佚名", stock: 3, rating: 90, status: "在馆可借" })
}`

    apiList: [
        { name: "columns", kind: "属性 (array)", desc: "列配置数组：{ title, key, width, readOnly, type: 'text'|'tag'|'progress' }" },
        { name: "initialRows", kind: "属性 (array)", desc: "初始行对象数组，也可随时调用 loadRows(list) 重新加载" },
        { name: "filterKeyword", kind: "属性 (string)", desc: "搜索关键字，绑定搜索框后自动按所有列实时过滤" },
        { name: "checkable / showActions", kind: "属性 (bool)", desc: "是否显示首列全选复选框 / 是否显示末列『修改·删除』操作按钮" },
        { name: "pageSize / paginationVisible", kind: "属性 (int/bool)", desc: "每页显示条数（默认 10）以及是否显示底部分页条" },
        { name: "prependRow(obj) / appendRow(obj)", kind: "方法", desc: "在表格顶部或末尾新增一行数据" },
        { name: "removeCheckedRows()", kind: "方法", desc: "批量删除所有已勾选的行，返回删除条数" },
        { name: "sortBy(key, ascending)", kind: "方法", desc: "按指定字段进行数字或中文升序/降序排列" },
        { name: "rowAdded / rowUpdated / rowRemoved", kind: "信号", desc: "新增、修改或删除行时自动触发，便于同步保存到后端" }
    ]

    readonly property var defaultBooks: [
        { title: "三体全集",         author: "刘慈欣",   category: "科幻小说", stock: 8,  rating: 98, status: "在馆可借", note: "热门畅销图书" },
        { title: "活着",             author: "余华",     category: "现代文学", stock: 15, rating: 96, status: "在馆可借", note: "经典必读书目" },
        { title: "明朝那些事儿",     author: "当年明月", category: "历史读物", stock: 3,  rating: 95, status: "已借出",   note: "预计周五归还" },
        { title: "平凡的世界",       author: "路遥",     category: "现代文学", stock: 10, rating: 97, status: "在馆可借", note: "全三册套装" },
        { title: "人类简史",         author: "尤瓦尔",   category: "科普社科", stock: 6,  rating: 91, status: "预约保留", note: "新书上架区" },
        { title: "深入理解计算机系统", author: "兰德尔", category: "技术编程", stock: 4,  rating: 94, status: "已借出",   note: "研发部常借" },
        { title: "小王子（插画版）", author: "圣埃克苏佩里", category: "童话绘本", stock: 20, rating: 93, status: "在馆可借", note: "精装全彩版" },
        { title: "红楼梦",           author: "曹雪芹",   category: "古典名著", stock: 9,  rating: 99, status: "在馆可借", note: "人民文学版" },
        { title: "经济学原理",       author: "曼昆",     category: "经济管理", stock: 5,  rating: 89, status: "在馆可借", note: "第8版上下册" },
        { title: "蛤蟆先生去看心理医生", author: "罗伯特", category: "心理成长", stock: 11, rating: 88, status: "已借出", note: "轻松入门心理学" },
        { title: "唐诗三百首详注",   author: "蘅塘退士", category: "诗词国学", stock: 14, rating: 92, status: "在馆可借", note: "含白话译文" },
        { title: "长安的荔枝",       author: "马伯庸",   category: "历史小说", stock: 7,  rating: 95, status: "在馆可借", note: "短篇口碑佳作" }
    ]

    property bool stockAsc: false
    property bool ratingAsc: false

    ColumnLayout {
        anchors.fill: parent
        spacing: 8

        // ---------------- 1. 顶部操作台：新增图书 + 搜索 + 排序 + 批量删除 ----------------
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            FluTextBox { id: bookTitleInput; Layout.preferredWidth: 140; placeholderText: "输入书名"; text: "西游记" }
            FluTextBox { id: bookAuthorInput; Layout.preferredWidth: 100; placeholderText: "作者"; text: "吴承恩" }
            FluSpinBox { id: bookStockSpin; from: 1; to: 100; value: 6; Layout.preferredWidth: 100 }
            FluFilledButton {
                text: "+ 添加新书"
                onClicked: {
                    bookTable.prependRow({
                        title: bookTitleInput.text || "未命名图书",
                        author: bookAuthorInput.text || "佚名",
                        category: "新书入库",
                        stock: bookStockSpin.value,
                        rating: 95,
                        status: "在馆可借",
                        note: "刚刚手动添加"
                    })
                }
            }

            Rectangle { width: 1; height: 22; color: "#cbd5e1" }

            FluTextBox {
                id: searchBox
                Layout.fillWidth: true
                placeholderText: "搜索书名 / 作者 / 分类 / 备注…"
                cleanEnabled: true
            }

            FluButton {
                text: page.stockAsc ? "库存 ↑" : "库存 ↓"
                onClicked: {
                    page.stockAsc = !page.stockAsc
                    bookTable.sortBy("stock", page.stockAsc)
                    page.lastEvent = "已按『库存数量』" + (page.stockAsc ? "升序" : "降序") + "排列"
                }
            }
            FluButton {
                text: "删除已勾选 (" + bookTable.checkedCount + ")"
                enabled: bookTable.checkedCount > 0
                onClicked: {
                    const n = bookTable.removeCheckedRows()
                    page.lastEvent = "已批量删除 " + n + " 本勾选的图书"
                }
            }
            FluButton {
                text: "恢复初始数据"
                onClicked: {
                    bookTable.loadRows(page.defaultBooks)
                    page.lastEvent = "已恢复 12 本默认图书数据"
                }
            }
        }

        // ---------------- 2. 真正通过 import SalonFluent 引入的 FluSheetTable 控件 ----------------
        FluSheetTable {
            id: bookTable
            Layout.fillWidth: true
            Layout.fillHeight: true
            pageSize: 8
            filterKeyword: searchBox.text

            columns: [
                { title: "图书名称(双击改)", key: "title", width: 175 },
                { title: "作者(双击改)",     key: "author", width: 115 },
                { title: "图书分类",         key: "category", width: 105 },
                { title: "库存(本)",         key: "stock", width: 85 },
                { title: "读者好评率",       key: "rating", width: 145, type: "progress" },
                { title: "借阅状态(点击切)", key: "status", width: 115, type: "tag" },
                { title: "备注(双击改)",     key: "note", width: 165 }
            ]

            initialRows: page.defaultBooks

            onRowAdded: (rowData) => page.lastEvent = "信号 rowAdded -> 新增图书《" + rowData.title + "》（作者：" + rowData.author + "）"
            onRowUpdated: (idx, key, val) => page.lastEvent = "信号 rowUpdated -> 第 " + (idx + 1) + " 行字段 " + key + " 修改为 \"" + val + "\""
            onRowRemoved: (rowData) => page.lastEvent = "信号 rowRemoved -> 已删除图书《" + rowData.title + "》"
        }
    }
}
