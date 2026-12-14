import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import SalonQt
import "../.."

// CsRingProgress 与 CsStepBar 交互演示与说明页：《网购订单物流步骤条》+《多场景环形仪表》
ControlShowcase {
    id: page
    controlName: "CsRingProgress / CsStepBar"
    moduleUri: "SalonQt"
    brief: "网购订单式横向流程步骤条（支持跳步、改标题、加步骤）与平滑 Canvas 圆环进度仪表（支持模拟下载动画）"
    demoHeight: 500

    guidePoints: [
        "【网购订单步骤条 (CsStepBar)】上半部分可点击『◀ 上一步 / 下一步 ▶』推进物流状态，也可直接点击任意步骤圆圈跳步；在右侧输入框输入文字可实时修改当前步骤标题，或点『+ 新增步骤』动态扩充流程！",
        "【三色圆环进度仪表 (CsRingProgress)】下半部分展示了『安装包下载进度、我的手机电量、今日步数目标』三块环形仪表：拖动右侧滑块可实时调节各环数值与线条粗细，点击『▶ 模拟下载文件 (0%→100%)』可体验平滑自动加载动画。"
    ]

    codeExample: `import QtQuick
import QtQuick.Layouts
import SalonQt   // 若单文件复制 CsStepBar.qml / CsRingProgress.qml 到同目录，删掉本行即可

ColumnLayout {
    width: 620
    spacing: 20

    // 1. 横向流程步骤条
    CsStepBar {
        id: orderBar
        Layout.fillWidth: true
        steps: ["提交订单", "付款成功", "仓库打包", "快递派送", "确认收货"]
        currentStep: 2
        onStepClicked: (idx) => console.log("跳转到步骤:", orderBar.steps[idx])
    }

    // 2. 圆环进度仪表
    CsRingProgress {
        width: 150; height: 150
        value: 76
        ringWidth: 12
        ringColor: "#2563eb"
        subTitle: "安装包下载中"
    }
}`

    apiList: [
        { name: "CsStepBar.steps", kind: "属性 (array)", desc: "步骤标题字符串数组，例如 ['提交订单', '付款成功', '确认收货']" },
        { name: "CsStepBar.currentStep", kind: "属性 (int)", desc: "当前所处步骤下标（从 0 开始），小于它的步骤自动标绿打勾" },
        { name: "CsStepBar.clickable", kind: "属性 (bool)", desc: "是否允许用户直接点击步骤圆圈跳转并触发 stepClicked(index)" },
        { name: "CsStepBar.nextStep() / prevStep()", kind: "方法", desc: "向前推进一个步骤或回退一个步骤" },
        { name: "CsStepBar.setStepTitle(idx, text)", kind: "方法", desc: "动态修改第 idx 步的标题文字；addStep(text) 在末尾追加新步骤" },
        { name: "CsRingProgress.value", kind: "属性 (real)", desc: "当前圆环百分比数值（0 ~ 100），内置平滑过渡动画" },
        { name: "CsRingProgress.ringWidth / ringColor", kind: "属性", desc: "圆环线条粗细像素（默认 12）与主进度弧颜色" },
        { name: "CsRingProgress.centerTitle / subTitle", kind: "属性 (string)", desc: "圆环中心大字文案（留空则自动显示百分比）与下方小字副标题" }
    ]

    property real downloadPct: 68
    property real batteryPct: 82
    property real stepsGoalPct: 74
    property bool downloading: false

    Timer {
        id: downloadTimer
        interval: 60
        repeat: true
        onTriggered: {
            if (page.downloadPct >= 100) {
                page.downloadPct = 100
                page.downloading = false
                stop()
                page.lastEvent = "✓ 安装包模拟下载完成 (100%)！"
            } else {
                page.downloadPct = Math.min(100, page.downloadPct + 2)
            }
        }
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 12

        // ================ 上半部分：CsStepBar《网购订单物流进度条》 ================
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 196
            radius: 8
            color: "#ffffff"
            border.color: "#e2e8f0"

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 10

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Text {
                        text: "📦 网购订单物流进度条 (CsStepBar)"
                        font.pixelSize: 14
                        font.bold: true
                        color: "#0f172a"
                    }

                    Rectangle {
                        Layout.preferredHeight: 22
                        Layout.preferredWidth: curStepTag.implicitWidth + 14
                        radius: 11
                        color: "#eff6ff"

                        Text {
                            id: curStepTag
                            anchors.centerIn: parent
                            text: "当前状态：第 " + (orderStepBar.currentStep + 1) + " 步 · "
                                  + (orderStepBar.steps[orderStepBar.currentStep] || "")
                            font.pixelSize: 11
                            font.bold: true
                            color: "#2563eb"
                        }
                    }

                    Item { Layout.fillWidth: true }

                    CheckBox {
                        text: "允许点击圆圈跳步"
                        checked: orderStepBar.clickable
                        onToggled: {
                            orderStepBar.clickable = checked
                            page.lastEvent = "设置 CsStepBar.clickable = " + checked
                        }
                    }
                }

                CsStepBar {
                    id: orderStepBar
                    Layout.fillWidth: true
                    Layout.preferredHeight: 74
                    steps: ["提交订单", "付款成功", "仓库打包", "快递派送", "确认收货"]
                    currentStep: 2
                    onCurrentStepChanged: {
                        editStepInput.text = steps[currentStep] || ""
                    }
                    onStepClicked: (idx) => {
                        page.lastEvent = "信号 stepClicked(" + idx + ") -> 点击跳转到步骤「" + steps[idx] + "」"
                    }
                }

                // 步骤操作栏
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Button {
                        text: "◀ 上一步"
                        implicitHeight: 28
                        enabled: orderStepBar.currentStep > 0
                        onClicked: {
                            orderStepBar.prevStep()
                            page.lastEvent = "执行 prevStep() -> 回退至「" + orderStepBar.steps[orderStepBar.currentStep] + "」"
                        }
                    }

                    Button {
                        text: "下一步 ▶"
                        highlighted: true
                        implicitHeight: 28
                        enabled: orderStepBar.currentStep < orderStepBar.steps.length - 1
                        onClicked: {
                            orderStepBar.nextStep()
                            page.lastEvent = "执行 nextStep() -> 推进至「" + orderStepBar.steps[orderStepBar.currentStep] + "」"
                        }
                    }

                    Rectangle { width: 1; height: 20; color: "#cbd5e1" }

                    TextField {
                        id: editStepInput
                        Layout.preferredWidth: 120
                        implicitHeight: 28
                        text: "仓库打包"
                        placeholderText: "修改当前步名称"
                        font.pixelSize: 12
                    }

                    Button {
                        text: "✎ 改当前步标题"
                        implicitHeight: 28
                        onClicked: {
                            if (orderStepBar.setStepTitle(orderStepBar.currentStep, editStepInput.text))
                                page.lastEvent = "已将第 " + (orderStepBar.currentStep + 1) + " 步标题修改为「" + editStepInput.text + "」"
                        }
                    }

                    TextField {
                        id: newStepInput
                        Layout.preferredWidth: 110
                        implicitHeight: 28
                        text: "晒单好评"
                        placeholderText: "新步骤名称"
                        font.pixelSize: 12
                    }

                    Button {
                        text: "+ 新增步骤"
                        implicitHeight: 28
                        enabled: orderStepBar.steps.length < 8
                        onClicked: {
                            if (orderStepBar.addStep(newStepInput.text))
                                page.lastEvent = "已在末尾新增流程步骤：「" + newStepInput.text + "」"
                        }
                    }

                    Item { Layout.fillWidth: true }

                    Button {
                        text: "重置流程"
                        implicitHeight: 28
                        onClicked: {
                            orderStepBar.steps = ["提交订单", "付款成功", "仓库打包", "快递派送", "确认收货"]
                            orderStepBar.currentStep = 2
                            editStepInput.text = "仓库打包"
                            page.lastEvent = "已恢复默认 5 步网购订单流程"
                        }
                    }
                }
            }
        }

        // ================ 下半部分：CsRingProgress 三个日常环形仪表 + 实时控制 ================
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: 8
            color: "#ffffff"
            border.color: "#e2e8f0"

            RowLayout {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 18

                // 三个不同主题色的环形进度条
                RowLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: 16

                    // 环 1：安装包下载进度
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 6
                        CsRingProgress {
                            Layout.alignment: Qt.AlignHCenter
                            width: 148
                            height: 148
                            value: page.downloadPct
                            ringWidth: ringWidthSlider.value
                            ringColor: page.downloadPct >= 100 ? "#16a34a" : "#2563eb"
                            subTitle: page.downloadPct >= 100 ? "✓ 下载已完成" : "安装包下载中"
                        }
                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            text: "💻 桌面客户端安装包"
                            font.pixelSize: 12
                            font.bold: true
                            color: "#334155"
                        }
                    }

                    // 环 2：手机电量
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 6
                        CsRingProgress {
                            Layout.alignment: Qt.AlignHCenter
                            width: 148
                            height: 148
                            value: page.batteryPct
                            ringWidth: ringWidthSlider.value
                            ringColor: page.batteryPct < 20 ? "#dc2626" : (page.batteryPct < 45 ? "#f59e0b" : "#16a34a")
                            subTitle: page.batteryPct < 20 ? "低电量请充电" : ("续航约 " + Math.max(1, Math.round(page.batteryPct * 0.16)) + " 小时")
                        }
                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            text: "🔋 我的手机剩余电量"
                            font.pixelSize: 12
                            font.bold: true
                            color: "#334155"
                        }
                    }

                    // 环 3：今日健走步数目标
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 6
                        CsRingProgress {
                            Layout.alignment: Qt.AlignHCenter
                            width: 148
                            height: 148
                            value: page.stepsGoalPct
                            ringWidth: ringWidthSlider.value
                            ringColor: "#7c3aed"
                            centerTitle: Math.round(page.stepsGoalPct * 100) + "步"
                            subTitle: "目标1万步 (" + Math.round(page.stepsGoalPct) + "%)"
                        }
                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            text: "👟 今日健走步数目标"
                            font.pixelSize: 12
                            font.bold: true
                            color: "#334155"
                        }
                    }
                }

                Rectangle { width: 1; Layout.fillHeight: true; color: "#e2e8f0" }

                // 右侧交互调节台
                ColumnLayout {
                    Layout.preferredWidth: 340
                    Layout.fillHeight: true
                    spacing: 8

                    Button {
                        Layout.fillWidth: true
                        highlighted: true
                        implicitHeight: 32
                        text: page.downloading ? "⏸ 正在模拟下载 (" + Math.round(page.downloadPct) + "%)" : "▶ 模拟下载文件 (0% → 100%)"
                        onClicked: {
                            if (page.downloading) {
                                downloadTimer.stop()
                                page.downloading = false
                                page.lastEvent = "已暂停模拟下载，当前进度 " + Math.round(page.downloadPct) + "%"
                            } else {
                                page.downloadPct = 0
                                page.downloading = true
                                downloadTimer.start()
                                page.lastEvent = "开始模拟下载文件：0% -> 100% 动态递增"
                            }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8
                        Text { Layout.preferredWidth: 74; text: "下载进度："; font.pixelSize: 12; color: "#475569" }
                        Slider {
                            Layout.fillWidth: true
                            from: 0; to: 100; value: page.downloadPct
                            onMoved: {
                                downloadTimer.stop()
                                page.downloading = false
                                page.downloadPct = Math.round(value)
                                page.lastEvent = "拖动调节安装包下载进度 = " + Math.round(value) + "%"
                            }
                        }
                        Text { Layout.preferredWidth: 36; text: Math.round(page.downloadPct) + "%"; font.pixelSize: 12; font.bold: true; color: "#2563eb" }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8
                        Text { Layout.preferredWidth: 74; text: "手机电量："; font.pixelSize: 12; color: "#475569" }
                        Slider {
                            Layout.fillWidth: true
                            from: 0; to: 100; value: page.batteryPct
                            onMoved: {
                                page.batteryPct = Math.round(value)
                                page.lastEvent = "拖动调节手机电量 = " + Math.round(value) + "%（低于20%自动变红预警）"
                            }
                        }
                        Text { Layout.preferredWidth: 36; text: Math.round(page.batteryPct) + "%"; font.pixelSize: 12; font.bold: true; color: "#16a34a" }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8
                        Text { Layout.preferredWidth: 74; text: "今日步数："; font.pixelSize: 12; color: "#475569" }
                        Slider {
                            Layout.fillWidth: true
                            from: 0; to: 100; value: page.stepsGoalPct
                            onMoved: {
                                page.stepsGoalPct = Math.round(value)
                                page.lastEvent = "拖动调节今日步数 = " + (Math.round(value) * 100) + " 步"
                            }
                        }
                        Text { Layout.preferredWidth: 36; text: Math.round(page.stepsGoalPct) + "%"; font.pixelSize: 12; font.bold: true; color: "#7c3aed" }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8
                        Text { Layout.preferredWidth: 74; text: "圆环粗细："; font.pixelSize: 12; color: "#475569" }
                        Slider {
                            id: ringWidthSlider
                            Layout.fillWidth: true
                            from: 6; to: 22; stepSize: 1; value: 12
                            onMoved: page.lastEvent = "设置 CsRingProgress.ringWidth = " + value + " px"
                        }
                        Text { Layout.preferredWidth: 36; text: Math.round(ringWidthSlider.value) + "px"; font.pixelSize: 12; color: "#475569" }
                    }
                }
            }
        }
    }
}
