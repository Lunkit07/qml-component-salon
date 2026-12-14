import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import SalonQt
import "../.."

// CsSpeedGauge & CsSketchPad 交互演示与说明页
ControlShowcase {
    id: page
    controlName: "CsSpeedGauge / CsSketchPad"
    moduleUri: "SalonQt"
    brief: "基于 Shapes 矢量绘制的平滑指针仪表盘（超速自动变红） + 基于 Canvas 路径栈的可撤销电子手写签名板"
    demoHeight: 485

    guidePoints: [
        "【汽车时速表平滑摆针 CsSpeedGauge】拖动左卡下方的『油门滑块』或点击『市区 50 / 高速 110 / 超速 165』，指针会平滑摆动到位；一旦超过警戒值（130 km/h），弧线与读数自动变红并亮起超限告警灯！",
        "【秒变任意物理量仪表】直接修改左卡上方的『表盘标题』与『单位』输入框（或点击『🌡 一键变身室内温度计 ℃』），同一个控件即可作为温度表、电压表或网速表复用。",
        "【电子手写签名板 CsSketchPad】在右卡白色签字区按住鼠标左键直接写名字或画简笔画，支持切换黑/蓝/红/绿墨水与笔迹粗细；每写一笔都独立入栈，点击『↶ 撤销上一笔』可逐笔回退！"
    ]

    codeExample: `import QtQuick
import QtQuick.Layouts
import SalonQt   // 若单文件复制 CsSpeedGauge.qml / CsSketchPad.qml 到同目录，删掉本行即可

RowLayout {
    width: 720; height: 340
    spacing: 16

    // 1. 矢量圆弧指针仪表盘
    CsSpeedGauge {
        Layout.fillWidth: true; Layout.fillHeight: true
        title: "汽车时速表"
        unit: "km/h"
        minValue: 0; maxValue: 200; warningValue: 130
        value: 88   // 修改 value 时指针自动带平滑缓动动画摆动
    }

    // 2. 可逐笔撤销的电子手写签名板
    CsSketchPad {
        id: signPad
        Layout.fillWidth: true; Layout.fillHeight: true
        penColor: "#0f172a"
        penWidth: 3.5
        onStrokeAdded: (count) => console.log("当前已书写笔数:", count)
    }
}`

    apiList: [
        { name: "CsSpeedGauge.value", kind: "属性 (real)", desc: "仪表当前读数，内置平滑过渡动画，超出 warningValue 自动变红告警" },
        { name: "minValue / maxValue / warningValue", kind: "属性 (real)", desc: "量程下限、量程上限与红色告警阈值（默认 0 / 200 / 130）" },
        { name: "CsSpeedGauge.title / unit", kind: "属性 (string)", desc: "表盘标题（如“汽车时速表”“室内温度”）与单位文字（如“km/h”“℃”）" },
        { name: "CsSketchPad.penColor / penWidth", kind: "属性", desc: "当前手写画笔墨水颜色与线条粗细（像素）" },
        { name: "CsSketchPad.strokeCount", kind: "属性 (int)", desc: "画板当前累计笔画数（可用于校验用户是否已完成手写签字）" },
        { name: "CsSketchPad.undoStroke()", kind: "方法", desc: "精准撤销最后一笔手写轨迹并重绘画布" },
        { name: "CsSketchPad.clearPad()", kind: "方法", desc: "一键清空整块签名画板重新书写" },
        { name: "CsSketchPad.strokeAdded(count)", kind: "信号", desc: "用户每松开鼠标完成一笔书写时触发，返回最新总笔画数" }
    ]

    RowLayout {
        anchors.fill: parent
        spacing: 14

        // ================ 左卡：CsSpeedGauge 汽车时速表 ================
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 1
            radius: 12
            color: "#f8fafc"
            border.color: "#e2e8f0"

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 8

                // 表盘标题与单位实时编辑栏
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    Text { text: "表盘标题："; font.pixelSize: 12; font.bold: true; color: "#334155" }
                    TextField {
                        id: titleInput
                        Layout.fillWidth: true
                        implicitHeight: 28
                        text: "汽车时速表"
                        selectByMouse: true
                        onTextEdited: {
                            speedGauge.title = text
                            page.lastEvent = "修改仪表盘标题 title = \"" + text + "\""
                        }
                    }

                    Text { text: "单位："; font.pixelSize: 12; font.bold: true; color: "#334155" }
                    TextField {
                        id: unitInput
                        Layout.preferredWidth: 62
                        implicitHeight: 28
                        text: "km/h"
                        selectByMouse: true
                        onTextEdited: {
                            speedGauge.unit = text
                            page.lastEvent = "修改仪表盘单位 unit = \"" + text + "\""
                        }
                    }

                    Button {
                        text: speedGauge.unit === "℃" ? "🚗 切回时速表" : "🌡 变身温度计 ℃"
                        implicitHeight: 28
                        onClicked: {
                            if (speedGauge.unit !== "℃") {
                                speedGauge.minValue = -10
                                speedGauge.maxValue = 50
                                speedGauge.warningValue = 35
                                speedGauge.title = "室内温度计"
                                speedGauge.unit = "℃"
                                titleInput.text = "室内温度计"
                                unitInput.text = "℃"
                                throttleSlider.from = -10
                                throttleSlider.to = 50
                                throttleSlider.value = 24
                                speedGauge.value = 24
                                page.lastEvent = "已将仪表盘一键切换为《室内温度计 (-10~50 ℃)》"
                            } else {
                                speedGauge.minValue = 0
                                speedGauge.maxValue = 200
                                speedGauge.warningValue = 130
                                speedGauge.title = "汽车时速表"
                                speedGauge.unit = "km/h"
                                titleInput.text = "汽车时速表"
                                unitInput.text = "km/h"
                                throttleSlider.from = 0
                                throttleSlider.to = 200
                                throttleSlider.value = 65
                                speedGauge.value = 65
                                page.lastEvent = "已将仪表盘切回《汽车时速表 (0~200 km/h)》"
                            }
                        }
                    }
                }

                // 仪表盘主体
                CsSpeedGauge {
                    id: speedGauge
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    value: 65
                    minValue: 0
                    maxValue: 200
                    warningValue: 130
                    title: "汽车时速表"
                    unit: "km/h"
                }

                // 油门滑块
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    Text {
                        text: speedGauge.unit === "℃" ? "调节温度：" : "油门滑块："
                        font.pixelSize: 12
                        font.bold: true
                        color: "#0f172a"
                    }
                    Slider {
                        id: throttleSlider
                        Layout.fillWidth: true
                        from: 0
                        to: 200
                        value: 65
                        onMoved: {
                            speedGauge.value = value
                            page.lastEvent = "实时调节仪表读数 value = " + Math.round(value) + " " + speedGauge.unit
                                             + (speedGauge.isWarning ? "（⚠ 已触发超限变红预警！）" : "")
                        }
                    }
                }

                // 快捷档位按钮
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    Button {
                        Layout.fillWidth: true
                        implicitHeight: 30
                        text: "停车 0"
                        onClicked: {
                            speedGauge.minValue = 0; speedGauge.maxValue = 200; speedGauge.warningValue = 130
                            speedGauge.title = "汽车时速表"; speedGauge.unit = "km/h"
                            titleInput.text = "汽车时速表"; unitInput.text = "km/h"
                            throttleSlider.from = 0; throttleSlider.to = 200; throttleSlider.value = 0
                            speedGauge.value = 0
                            page.lastEvent = "时速归零：停车怠速 (0 km/h)"
                        }
                    }
                    Button {
                        Layout.fillWidth: true
                        implicitHeight: 30
                        text: "市区 50"
                        onClicked: {
                            speedGauge.minValue = 0; speedGauge.maxValue = 200; speedGauge.warningValue = 130
                            speedGauge.title = "汽车时速表"; speedGauge.unit = "km/h"
                            titleInput.text = "汽车时速表"; unitInput.text = "km/h"
                            throttleSlider.from = 0; throttleSlider.to = 200; throttleSlider.value = 50
                            speedGauge.value = 50
                            page.lastEvent = "切换市区巡航时速：50 km/h"
                        }
                    }
                    Button {
                        Layout.fillWidth: true
                        implicitHeight: 30
                        text: "高速 110"
                        onClicked: {
                            speedGauge.minValue = 0; speedGauge.maxValue = 200; speedGauge.warningValue = 130
                            speedGauge.title = "汽车时速表"; speedGauge.unit = "km/h"
                            titleInput.text = "汽车时速表"; unitInput.text = "km/h"
                            throttleSlider.from = 0; throttleSlider.to = 200; throttleSlider.value = 110
                            speedGauge.value = 110
                            page.lastEvent = "切换高速公路巡航时速：110 km/h"
                        }
                    }
                    Button {
                        Layout.fillWidth: true
                        implicitHeight: 30
                        highlighted: true
                        text: "⚡ 超速 165"
                        onClicked: {
                            speedGauge.minValue = 0; speedGauge.maxValue = 200; speedGauge.warningValue = 130
                            speedGauge.title = "汽车时速表"; speedGauge.unit = "km/h"
                            titleInput.text = "汽车时速表"; unitInput.text = "km/h"
                            throttleSlider.from = 0; throttleSlider.to = 200; throttleSlider.value = 165
                            speedGauge.value = 165
                            page.lastEvent = "切换超速状态：165 km/h（超过 130 km/h 警戒线，表盘自动变红告警！）"
                        }
                    }
                }
            }
        }

        // ================ 右卡：CsSketchPad 电子手写签名板 ================
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 1
            radius: 12
            color: "#f8fafc"
            border.color: "#e2e8f0"

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 8

                // 顶部墨水选色与状态栏
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Text {
                        text: "✍ 电子手写签名板"
                        font.pixelSize: 14
                        font.bold: true
                        color: "#0f172a"
                    }

                    Item { Layout.fillWidth: true }

                    Text { text: "墨水："; font.pixelSize: 12; color: "#475569" }

                    Repeater {
                        model: [
                            { name: "签字黑", col: "#0f172a" },
                            { name: "钢笔蓝", col: "#2563eb" },
                            { name: "批注红", col: "#dc2626" },
                            { name: "翡翠绿", col: "#16a34a" }
                        ]
                        delegate: Rectangle {
                            required property var modelData
                            readonly property bool selected: String(sketchPad.penColor) === modelData.col
                            width: 24
                            height: 24
                            radius: 12
                            color: modelData.col
                            border.color: selected ? "#f59e0b" : "#ffffff"
                            border.width: selected ? 3 : 1.5

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    sketchPad.penColor = parent.modelData.col
                                    page.lastEvent = "已切换签名墨水颜色为：" + parent.modelData.name + " (" + parent.modelData.col + ")"
                                }
                            }
                        }
                    }
                }

                // 白色签字画板主体
                CsSketchPad {
                    id: sketchPad
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    penColor: "#0f172a"
                    penWidth: 3.5

                    onStrokeAdded: (count) => {
                        page.lastEvent = "信号 CsSketchPad.strokeAdded -> 已完成第 " + count + " 笔手写轨迹"
                    }
                }

                // 笔迹粗细与撤销/清空控制栏
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Text {
                        text: "笔粗 " + sketchPad.penWidth.toFixed(1) + "px"
                        font.pixelSize: 12
                        font.bold: true
                        color: "#334155"
                    }

                    Slider {
                        Layout.fillWidth: true
                        from: 1.5
                        to: 12.0
                        stepSize: 0.5
                        value: 3.5
                        onMoved: {
                            sketchPad.penWidth = value
                            page.lastEvent = "调整签名笔迹粗细 penWidth = " + value.toFixed(1) + " px"
                        }
                    }

                    Text {
                        text: "已写 " + sketchPad.strokeCount + " 笔"
                        font.pixelSize: 12
                        color: "#2563eb"
                    }

                    Button {
                        text: "↶ 撤销上一笔"
                        implicitHeight: 30
                        enabled: sketchPad.strokeCount > 0
                        onClicked: {
                            sketchPad.undoStroke()
                            page.lastEvent = "调用 CsSketchPad.undoStroke() -> 剩余 " + sketchPad.strokeCount + " 笔"
                        }
                    }

                    Button {
                        text: "🗑 清空画板"
                        implicitHeight: 30
                        enabled: sketchPad.strokeCount > 0
                        onClicked: {
                            sketchPad.clearPad()
                            page.lastEvent = "调用 CsSketchPad.clearPad() 已清空全部手写笔迹"
                        }
                    }
                }
            }
        }
    }
}
