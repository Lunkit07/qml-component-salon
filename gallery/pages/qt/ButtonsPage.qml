import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import SalonQt
import "../.."

// CsStyledButton 与 CsOptionGroup 交互演示与说明页：多主题按钮台 + 《下午茶饮品点单选择器》
ControlShowcase {
    id: page
    controlName: "CsStyledButton / CsOptionGroup"
    moduleUri: "SalonQt"
    brief: "五种语义色按钮、加载中转圈状态、长按进度条防误触确认按钮，以及单选/多选胶囊标签组"
    demoHeight: 495

    guidePoints: [
        "【实时修改按钮文案与外观】在左侧输入框打字，下方 5 种主题色按钮的文字会立刻同步变化；勾选『胶囊圆角 (pill)』可一键切换圆角矩形与全圆胶囊风格。",
        "【转圈加载 & 长按防误触】点击『提交报销单』按钮可体验 1.5 秒转圈加载锁定；鼠标按住『长按 1.2 秒清空回收站』不松手，待红色进度条走满才会真正触发清空（中途松手自动取消）。",
        "【下午茶点单胶囊组】右侧用 CsOptionGroup 分别组合单选杯型、单选甜度与多选小料，底部实时汇总已选搭配并自动算出每杯价格。"
    ]

    codeExample: `import QtQuick
import QtQuick.Layouts
import SalonQt   // 若单文件复制 CsStyledButton.qml / CsOptionGroup.qml 到同目录，删掉本行即可

ColumnLayout {
    width: 520
    spacing: 16

    // 1. 长按 1.2 秒防误触危险操作按钮
    CsStyledButton {
        text: "长按 1.2 秒清空回收站"
        variant: "danger"
        holdToConfirm: true
        holdDuration: 1200
        pill: true
        onConfirmed: console.log("长按确认完成，已安全清空！")
    }

    // 2. 多选胶囊标签组（例如奶茶加小料）
    CsOptionGroup {
        Layout.fillWidth: true
        multiSelect: true
        options: ["黑糖珍珠", "椰果", "焦糖布丁", "芝士奶盖"]
        selectedValues: ["黑糖珍珠", "芝士奶盖"]
        onSelectionChanged: (vals) => console.log("已选小料:", vals.join("、"))
    }
}`

    apiList: [
        { name: "CsStyledButton.variant", kind: "属性 (string)", desc: "按钮语义主题：'primary' | 'success' | 'warning' | 'danger' | 'ghost'" },
        { name: "CsStyledButton.loading", kind: "属性 (bool)", desc: "开启后显示平滑旋转小圆环并自动禁止重复点击" },
        { name: "CsStyledButton.holdToConfirm", kind: "属性 (bool)", desc: "长按确认防误触模式：需持续按住 holdDuration 毫秒走满进度才触发 confirmed" },
        { name: "CsStyledButton.pill", kind: "属性 (bool)", desc: "为 true 时渲染为半圆胶囊按钮，为 false 时为常规圆角矩形按钮" },
        { name: "CsStyledButton.confirmed()", kind: "信号", desc: "普通模式下点击即触发；长按模式下按满进度条后触发" },
        { name: "CsOptionGroup.options", kind: "属性 (array)", desc: "候选项数组，支持字符串数组 ['中杯','大杯'] 或对象数组 [{label, value}]" },
        { name: "CsOptionGroup.multiSelect", kind: "属性 (bool)", desc: "false 为单选胶囊组（更新 selectedValue），true 为多选胶囊组（更新 selectedValues）" },
        { name: "CsOptionGroup.selectedValue / selectedValues", kind: "属性", desc: "当前单选选中的值（string）或多选选中的值数组（array）" },
        { name: "CsOptionGroup.selectionChanged(current)", kind: "信号", desc: "用户切换单选或多选胶囊项后触发，回传最新选中结果" }
    ]

    property bool orderLoading: false
    property string orderDoneMsg: "点击左侧按钮模拟网络请求 1.5s 转圈加载"
    property int trashCount: 18

    readonly property int cupBasePrice: {
        if (cupGroup.selectedValue === "超大杯") return 19
        if (cupGroup.selectedValue === "大杯") return 16
        return 13
    }
    readonly property int toppingsPrice: (toppingGroup.selectedValues ? toppingGroup.selectedValues.length : 0) * 2
    readonly property int totalDrinkPrice: cupBasePrice + toppingsPrice

    Timer {
        id: submitTimer
        interval: 1500
        onTriggered: {
            page.orderLoading = false
            page.orderDoneMsg = "✓ 提交完成（1.5秒异步响应成功）"
            page.lastEvent = "模拟异步提交结束：loading 已恢复为 false"
        }
    }

    RowLayout {
        anchors.fill: parent
        spacing: 14

        // ================ 左侧卡片：① 多主题色按钮交互实验室 ================
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 480
            radius: 8
            color: "#ffffff"
            border.color: "#e2e8f0"

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 12

                Text {
                    text: "🎨 多主题按钮与防误触交互 (CsStyledButton)"
                    font.pixelSize: 14
                    font.bold: true
                    color: "#0f172a"
                }

                // 实时改字与圆角开关
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Text { text: "按钮文字："; font.pixelSize: 12; color: "#475569" }

                    TextField {
                        id: liveBtnText
                        Layout.fillWidth: true
                        implicitHeight: 30
                        text: "保存设置"
                        placeholderText: "输入文字实时改变下方按钮"
                        font.pixelSize: 12
                    }

                    CheckBox {
                        id: pillSwitch
                        text: "胶囊圆角"
                        checked: false
                        onToggled: page.lastEvent = "设置 CsStyledButton.pill = " + checked
                    }

                    CheckBox {
                        id: enableSwitch
                        text: "启用"
                        checked: true
                        onToggled: page.lastEvent = "设置按钮 enabled = " + checked
                    }
                }

                // 5 种语义主题并排展示
                Flow {
                    Layout.fillWidth: true
                    spacing: 8

                    Repeater {
                        model: [
                            { v: "primary", prefix: "主按钮 · " },
                            { v: "success", prefix: "成功 · " },
                            { v: "warning", prefix: "提醒 · " },
                            { v: "danger",  prefix: "危险 · " },
                            { v: "ghost",   prefix: "幽灵 · " }
                        ]
                        delegate: CsStyledButton {
                            required property int index
                            required property var modelData
                            variant: modelData.v
                            text: modelData.prefix + (liveBtnText.text || "按钮")
                            pill: pillSwitch.checked
                            enabled: enableSwitch.checked
                            onConfirmed: {
                                page.lastEvent = "点击了 [" + modelData.v + "] 主题按钮：「" + text + "」"
                            }
                        }
                    }
                }

                Rectangle { Layout.fillWidth: true; height: 1; color: "#f1f5f9" }

                // 场景 A：异步加载转圈 1.5s
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 68
                    radius: 8
                    color: "#f8fafc"
                    border.color: "#e2e8f0"

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 10

                        CsStyledButton {
                            text: page.orderLoading ? "正在提交订单..." : "📤 提交采购订单 (模拟1.5s)"
                            variant: "primary"
                            pill: pillSwitch.checked
                            loading: page.orderLoading
                            onConfirmed: {
                                page.orderLoading = true
                                page.orderDoneMsg = "正在连接服务器提交，按钮已自动防连点..."
                                page.lastEvent = "设置 loading = true，启动 1.5 秒转圈动画"
                                submitTimer.restart()
                            }
                        }

                        Text {
                            Layout.fillWidth: true
                            text: page.orderDoneMsg
                            font.pixelSize: 12
                            color: page.orderDoneMsg.indexOf("✓") === 0 ? "#16a34a" : "#64748b"
                            font.bold: page.orderDoneMsg.indexOf("✓") === 0
                            wrapMode: Text.Wrap
                        }
                    }
                }

                // 场景 B：长按 1.2 秒清空回收站防误触
                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: 8
                    color: "#fef2f2"
                    border.color: "#fecaca"

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 8

                        RowLayout {
                            Layout.fillWidth: true
                            Text {
                                text: "🛡 防误触模式：当前回收站有 " + page.trashCount + " 个旧文件"
                                font.pixelSize: 13
                                font.bold: true
                                color: "#991b1b"
                            }
                            Item { Layout.fillWidth: true }
                            Button {
                                visible: page.trashCount === 0
                                text: "放入测试文件"
                                implicitHeight: 24
                                onClicked: {
                                    page.trashCount = 18
                                    page.lastEvent = "已向回收站恢复 18 个测试文件"
                                }
                            }
                        }

                        Text {
                            Layout.fillWidth: true
                            text: "普通单击不会误删，请用鼠标持续按住下方按钮满 1.2 秒完成确认："
                            font.pixelSize: 12
                            color: "#7f1d1d"
                            wrapMode: Text.Wrap
                        }

                        CsStyledButton {
                            text: page.trashCount > 0 ? "🗑 按住 1.2 秒彻底清空回收站" : "✓ 回收站已清空"
                            variant: page.trashCount > 0 ? "danger" : "success"
                            pill: pillSwitch.checked
                            enabled: page.trashCount > 0
                            holdToConfirm: page.trashCount > 0
                            holdDuration: 1200
                            onConfirmed: {
                                page.trashCount = 0
                                page.lastEvent = "信号 confirmed() -> 长按满 1.2 秒，已安全清空回收站全部文件！"
                            }
                        }
                    }
                }
            }
        }

        // ================ 右侧卡片：② 《下午茶饮品点单选择器》 ================
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 500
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
                        text: "🧋 下午茶饮品点单选择器 (CsOptionGroup)"
                        font.pixelSize: 14
                        font.bold: true
                        color: "#0f172a"
                    }
                    Item { Layout.fillWidth: true }
                    Button {
                        text: "清空小料"
                        implicitHeight: 26
                        onClicked: {
                            toppingGroup.clearSelection()
                            page.lastEvent = "已清空所有加料多选项"
                        }
                    }
                }

                // 1. 饮品款式（单选）
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 4
                    Text { text: "1. 选择饮品（单选）"; font.pixelSize: 12; font.bold: true; color: "#475569" }
                    CsOptionGroup {
                        id: drinkGroup
                        Layout.fillWidth: true
                        multiSelect: false
                        accentColor: "#2563eb"
                        options: ["茉莉奶绿", "杨枝甘露", "生椰拿铁", "芝士多肉葡萄"]
                        selectedValue: "茉莉奶绿"
                        onSelectionChanged: (val) => page.lastEvent = "已选择饮品：「" + val + "」"
                    }
                }

                // 2. 杯型（单选）
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 4
                    Text { text: "2. 选择杯型（单选：中杯13元 / 大杯16元 / 超大杯19元）"; font.pixelSize: 12; font.bold: true; color: "#475569" }
                    CsOptionGroup {
                        id: cupGroup
                        Layout.fillWidth: true
                        multiSelect: false
                        accentColor: "#0284c7"
                        options: ["中杯", "大杯", "超大杯"]
                        selectedValue: "大杯"
                        onSelectionChanged: (val) => page.lastEvent = "切换杯型为：「" + val + "」"
                    }
                }

                // 3. 甜度（单选）
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 4
                    Text { text: "3. 选择甜度（单选）"; font.pixelSize: 12; font.bold: true; color: "#475569" }
                    CsOptionGroup {
                        id: sweetGroup
                        Layout.fillWidth: true
                        multiSelect: false
                        accentColor: "#16a34a"
                        options: ["全糖", "半糖", "无糖"]
                        selectedValue: "半糖"
                        onSelectionChanged: (val) => page.lastEvent = "切换甜度为：「" + val + "」"
                    }
                }

                // 4. 加小料（多选）
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 4
                    Text { text: "4. 加选小料（多选，每份 +2 元）"; font.pixelSize: 12; font.bold: true; color: "#475569" }
                    CsOptionGroup {
                        id: toppingGroup
                        Layout.fillWidth: true
                        multiSelect: true
                        accentColor: "#7c3aed"
                        options: ["珍珠", "椰果", "布丁", "奶盖"]
                        selectedValues: ["珍珠", "奶盖"]
                        onSelectionChanged: (vals) => {
                            page.lastEvent = "多选小料变更：" + (vals.length > 0 ? vals.join("、") : "不加小料")
                        }
                    }
                }

                Item { Layout.fillHeight: true }

                // 底部实时点单汇总条
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 74
                    radius: 8
                    color: "#f0fdf4"
                    border.color: "#86efac"

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 10

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 3

                            Text {
                                Layout.fillWidth: true
                                text: "🧾 已点：" + drinkGroup.selectedValue + "（" + cupGroup.selectedValue + " · " + sweetGroup.selectedValue + "）"
                                font.pixelSize: 13
                                font.bold: true
                                color: "#14532d"
                                elide: Text.ElideRight
                            }

                            Text {
                                Layout.fillWidth: true
                                text: "加小料：" + (toppingGroup.selectedValues && toppingGroup.selectedValues.length > 0
                                                   ? toppingGroup.selectedValues.join(" + ")
                                                   : "无额外小料")
                                font.pixelSize: 12
                                color: "#166534"
                                elide: Text.ElideRight
                            }
                        }

                        Text {
                            text: "¥" + page.totalDrinkPrice
                            font.pixelSize: 22
                            font.bold: true
                            color: "#15803d"
                        }

                        CsStyledButton {
                            text: "确认点单"
                            variant: "success"
                            pill: true
                            onConfirmed: {
                                page.lastEvent = "🎉 点单成功：" + cupGroup.selectedValue + drinkGroup.selectedValue
                                                 + "（" + sweetGroup.selectedValue + "），合计 " + page.totalDrinkPrice + " 元！"
                            }
                        }
                    }
                }
            }
        }
    }
}
