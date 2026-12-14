import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import FluentUI
import SalonFluent
import "../.."

// FluLiveMonitor 交互演示与说明页
ControlShowcase {
    id: page
    controlName: "FluLiveMonitor"
    moduleUri: "SalonFluent"
    brief: "基于 QCustomPlot (TimePlot) 封装的双通道高频实时曲线图控件：支持定时采样推流、暂停/继续、多档采样率与滚轮缩放"
    demoHeight: 500
    darkMode: FluTheme.dark

    guidePoints: [
        "【一键制造 CPU 负载波峰】点击醒目的『🔥 模拟运行大型软件（制造 CPU 飙升波峰）』按钮，CPU 实时曲线会立即冲高到 90% 以上并持续数秒，随后平滑回落到日常待机水平，顶部读数卡片同步变色预警！",
        "【暂停/继续与多档采样率】支持随时『暂停 / 继续监控』定格观察波形，或一键切换『快 40ms / 标准 100ms / 慢 250ms』三种采样刷新速度。",
        "【双通道独立显隐与滚轮缩放】通过开关单独显示/隐藏 CPU 或内存曲线；在曲线区域滚动鼠标滚轮可缩放坐标轴，点击『重置坐标』一键恢复 0~100% 视图。"
    ]

    codeExample: `import QtQuick
import SalonFluent   // 前置条件：CMake 链接 SalonFluentplugin，main.cpp 使用 QApplication + Basic 风格

FluLiveMonitor {
    id: perfMonitor
    width: 760; height: 360   // 若作为子组件铺满父容器，可改为 anchors.fill: parent
    running: true
    refreshInterval: 80       // 采样刷新周期（毫秒）
    timeWindowSeconds: 20     // 横轴滚动时间窗口（秒）
    ch1Name: "CPU 使用率"
    ch2Name: "内存占用率"
    ch1Color: "#0ea5e9"
    ch2Color: "#10b981"

    // 外部随时读取实时数值：perfMonitor.latestCh1 / perfMonitor.latestCh2
    // 模拟一次高负载脉冲波峰：perfMonitor.triggerSpike()
}`

    apiList: [
        { name: "running", kind: "属性 (bool)", desc: "是否开启实时连续采样与滚动刷新（默认 true）" },
        { name: "refreshInterval", kind: "属性 (int)", desc: "采样间隔毫秒数（默认 80ms，支持 40ms 高刷模式）" },
        { name: "timeWindowSeconds", kind: "属性 (int)", desc: "横轴显示的最近时间窗口秒数（默认 20s）" },
        { name: "ch1Name / ch2Name", kind: "属性 (string)", desc: "通道 1 与通道 2 的显示名称" },
        { name: "ch1Visible / ch2Visible", kind: "属性 (bool)", desc: "独立控制通道 1 或通道 2 曲线显隐" },
        { name: "latestCh1 / latestCh2", kind: "只读属性 (real)", desc: "最新的双通道实时采样百分比数值，便于外部绑定大字仪表卡" },
        { name: "triggerSpike()", kind: "方法", desc: "立即触发一次持续数秒的负载飙升波峰并平滑衰减回落" },
        { name: "clearCurves() / resetRange()", kind: "方法", desc: "清空历史采样点 / 重置鼠标缩放后的坐标轴范围" }
    ]

    ColumnLayout {
        anchors.fill: parent
        spacing: 10

        // ---------------- 1. 顶部任务管理器风格大字实时读数卡片 ----------------
        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            // CPU 使用率卡片
            Rectangle {
                Layout.fillWidth: true
                height: 76
                radius: 10
                color: FluTheme.dark ? "#202023" : "#f8fafc"
                border.color: monitor.latestCh1 >= 75 ? "#ef4444" : (FluTheme.dark ? "#38383d" : "#e2e8f0")

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 16
                    anchors.rightMargin: 16
                    spacing: 12

                    Rectangle {
                        width: 42; height: 42; radius: 10
                        color: monitor.latestCh1 >= 75 ? Qt.rgba(0.94, 0.27, 0.27, 0.16) : Qt.rgba(0.05, 0.65, 0.91, 0.15)
                        FluIcon {
                            anchors.centerIn: parent
                            iconSource: FluentIcons.SpeedHigh
                            iconSize: 22
                            iconColor: monitor.latestCh1 >= 75 ? "#ef4444" : "#0ea5e9"
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 4
                        RowLayout {
                            Layout.fillWidth: true
                            FluText { text: "CPU 当前使用率"; font.pixelSize: 12; color: FluTheme.dark ? "#a1a1aa" : "#64748b" }
                            Item { Layout.fillWidth: true }
                            Rectangle {
                                height: 20
                                width: cpuStateTxt.implicitWidth + 14
                                radius: 10
                                color: monitor.latestCh1 >= 75 ? Qt.rgba(0.94, 0.27, 0.27, 0.16) : Qt.rgba(0.06, 0.73, 0.51, 0.15)
                                Text {
                                    id: cpuStateTxt
                                    anchors.centerIn: parent
                                    text: monitor.latestCh1 >= 75 ? "🔥 高负载运行中" : "✓ 日常流畅待机"
                                    font.pixelSize: 11
                                    font.bold: true
                                    color: monitor.latestCh1 >= 75 ? "#ef4444" : "#10b981"
                                }
                            }
                        }
                        Rectangle {
                            Layout.fillWidth: true
                            height: 7; radius: 3.5
                            color: FluTheme.dark ? "#3f3f46" : "#e2e8f0"
                            Rectangle {
                                width: parent.width * Math.min(1, monitor.latestCh1 / 100.0)
                                height: parent.height; radius: 3.5
                                color: monitor.latestCh1 >= 75 ? "#ef4444" : "#0ea5e9"
                            }
                        }
                    }

                    Text {
                        text: monitor.latestCh1.toFixed(1) + "%"
                        font.family: "Consolas"
                        font.pixelSize: 26
                        font.bold: true
                        color: monitor.latestCh1 >= 75 ? "#ef4444" : "#0ea5e9"
                    }
                }
            }

            // 内存占用率卡片
            Rectangle {
                Layout.fillWidth: true
                height: 76
                radius: 10
                color: FluTheme.dark ? "#202023" : "#f8fafc"
                border.color: FluTheme.dark ? "#38383d" : "#e2e8f0"

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 16
                    anchors.rightMargin: 16
                    spacing: 12

                    Rectangle {
                        width: 42; height: 42; radius: 10
                        color: Qt.rgba(0.06, 0.73, 0.51, 0.15)
                        FluIcon {
                            anchors.centerIn: parent
                            iconSource: FluentIcons.HardDrive
                            iconSize: 22
                            iconColor: "#10b981"
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 4
                        RowLayout {
                            Layout.fillWidth: true
                            FluText { text: "内存当前占用率"; font.pixelSize: 12; color: FluTheme.dark ? "#a1a1aa" : "#64748b" }
                            Item { Layout.fillWidth: true }
                            FluText {
                                text: "已用 " + (16.0 * monitor.latestCh2 / 100.0).toFixed(1) + " / 16.0 GB"
                                font.pixelSize: 11
                                color: FluTheme.dark ? "#a1a1aa" : "#64748b"
                            }
                        }
                        Rectangle {
                            Layout.fillWidth: true
                            height: 7; radius: 3.5
                            color: FluTheme.dark ? "#3f3f46" : "#e2e8f0"
                            Rectangle {
                                width: parent.width * Math.min(1, monitor.latestCh2 / 100.0)
                                height: parent.height; radius: 3.5
                                color: "#10b981"
                            }
                        }
                    }

                    Text {
                        text: monitor.latestCh2.toFixed(1) + "%"
                        font.family: "Consolas"
                        font.pixelSize: 26
                        font.bold: true
                        color: "#10b981"
                    }
                }
            }
        }

        // ---------------- 2. 工具控制栏 ----------------
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            FluFilledButton {
                text: "🔥 模拟运行大型软件（制造 CPU 飙升波峰）"
                onClicked: {
                    monitor.triggerSpike()
                    page.lastEvent = "已触发大型软件启动负载：CPU 使用率正在冲向 90%+ 波峰，随后将平滑回落！"
                }
            }

            FluButton {
                text: monitor.running ? "⏸ 暂停监控" : "▶ 继续监控"
                onClicked: {
                    monitor.running = !monitor.running
                    page.lastEvent = monitor.running ? "已恢复实时性能曲线采样" : "已暂停监控曲线，方便定格查看细节"
                }
            }

            Rectangle { width: 1; height: 22; color: FluTheme.dark ? "#3f3f46" : "#cbd5e1" }

            FluText { text: "速度："; font.pixelSize: 12 }
            FluButton {
                text: "快 40ms"
                implicitHeight: 28
                onClicked: {
                    monitor.refreshInterval = 40
                    page.lastEvent = "采样刷新率已切换为：高速模式 (40ms / 约 25 点每秒)"
                }
            }
            FluButton {
                text: "标准 100ms"
                implicitHeight: 28
                onClicked: {
                    monitor.refreshInterval = 100
                    page.lastEvent = "采样刷新率已切换为：标准模式 (100ms / 10 点每秒)"
                }
            }
            FluButton {
                text: "慢 250ms"
                implicitHeight: 28
                onClicked: {
                    monitor.refreshInterval = 250
                    page.lastEvent = "采样刷新率已切换为：省电慢速模式 (250ms)"
                }
            }

            Item { Layout.fillWidth: true }

            FluToggleSwitch {
                text: "CPU"
                checked: monitor.ch1Visible
                clickListener: function () {
                    monitor.ch1Visible = !monitor.ch1Visible
                    page.lastEvent = "CPU 曲线已" + (monitor.ch1Visible ? "显示" : "隐藏")
                }
            }

            FluToggleSwitch {
                text: "内存"
                checked: monitor.ch2Visible
                clickListener: function () {
                    monitor.ch2Visible = !monitor.ch2Visible
                    page.lastEvent = "内存曲线已" + (monitor.ch2Visible ? "显示" : "隐藏")
                }
            }

            FluButton {
                text: "清空"
                implicitHeight: 28
                onClicked: {
                    monitor.clearCurves()
                    page.lastEvent = "已清空历史监控波形，重新开始绘制"
                }
            }

            FluButton {
                text: "重置视图"
                implicitHeight: 28
                onClicked: {
                    monitor.resetRange()
                    page.lastEvent = "已重置坐标轴范围至 0% ~ 100%"
                }
            }
        }

        // ---------------- 3. 真正通过 import SalonFluent 实例化的 FluLiveMonitor ----------------
        FluLiveMonitor {
            id: monitor
            Layout.fillWidth: true
            Layout.fillHeight: true
            refreshInterval: 100
            timeWindowSeconds: 20
            ch1Name: "CPU 使用率"
            ch2Name: "内存占用率"
        }
    }
}
