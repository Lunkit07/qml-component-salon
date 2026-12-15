import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import LunkitUI
import LunkitUI.Controls
import LunkitUI.Components
import LunkitUI.Popup
import "../.."

// LunkitUI 弹窗与轻提示反馈体系演示页
ControlShowcase {
    id: page
    controlName: "LkMessagePopup / LkConfirmPopup / LkPopup / LkHoverPopup / LkLoadingPopup"
    moduleUri: "LunkitUI.Popup"
    brief: "警告/错误/二次确认对话框、删除确认弹窗、带确定/取消/应用三键的模态配置窗、非模态独立工具窗、四态悬浮提示与忙碌遮罩"
    demoHeight: 455
    sourceFiles: [
        "controls/LunkitUI/qml/Popup/LkMessagePopup.qml",
        "controls/LunkitUI/qml/Popup/LkConfirmPopup.qml",
        "controls/LunkitUI/qml/Popup/LkPopup.qml",
        "controls/LunkitUI/qml/Popup/LkHoverPopup.qml",
        "controls/LunkitUI/qml/Popup/LkLoadingPopup.qml"
    ]


    guidePoints: [
        "【消息与二次确认弹窗】左侧点击对应按钮即可呼出 LkMessagePopup（支持 WARNING、ERROR 与双键确认模式）以及专门针对高危删除防误操作的 LkConfirmPopup。",
        "【模态配置窗 vs 非模态独立窗】点击『模态配置弹窗 (LkPopup)』体验内置确定/取消/应用底部栏与副标题的业务设置窗；点击『非模态浮动窗 (LkWindowPopup)』可打开不阻塞主界面的独立系统子窗口。",
        "【四态自动消失轻提示 & 加载遮罩】右侧 LkHoverPopup 提供 showSuccessTip / showWarningTip / showErrorTip / showInfoTip 一行代码调用，下方同时展示局部 LkBusyIndicator 与全区 LkLoadingPopup 忙碌遮罩。"
    ]

    codeExample: `// 前置条件：CMake 链接 LunkitUIplugin，且 main.cpp 调用 LunkitUI::registerTypes(&engine)
import QtQuick
import LunkitUI.Controls
import LunkitUI.Popup

Item {
    width: 640; height: 360
    LkMessagePopup {
        id: msgPopup
        onConfirmed: console.log("用户确认执行")
    }
    LkHoverPopup { id: hoverToast }

    Row {
        spacing: 12
        LkPrimaryBtn {
            text: "二次确认弹窗"
            onClicked: msgPopup.showPopup("", "复位工程", "确认停止当前检测并复位？", "未保存缓存将被清空")
        }
        LkSecondBtn {
            text: "成功轻提示"
            onClicked: hoverToast.showSuccessTip("相机标定参数已保存并下发成功！")
        }
    }
}`

    apiList: [
        { name: "LkMessagePopup.showPopup()", kind: "方法 & 信号", desc: "showPopup(status, title, firstText, secondText)：status 支持 'WARNING' | 'ERROR' | ''（双按钮二次确认），确认触发 confirmed()" },
        { name: "LkConfirmPopup.text / accepted()", kind: "属性 (string) & 信号", desc: "轻量级危险删除二次确认弹窗，内置防连点保护，确认触发 accepted()、取消触发 rejected()" },
        { name: "LkPopup.contentBar / applied()", kind: "属性 (Item) & 信号", desc: "通用模态大配置弹窗基类，自带主/副标题栏与底部『确定 / 取消 / 应用』三按钮信号" },
        { name: "LkWindowPopup.show()", kind: "独立窗口 (Window)", desc: "非模态独立浮动对话框窗口，打开期间仍可自由操作主窗口其他控件" },
        { name: "LkHoverPopup.showSuccessTip()", kind: "方法 (Popup)", desc: "还提供 showWarningTip / showErrorTip / showInfoTip，居中弹出带彩色状态图标并在 interval(3s) 后自动消失" },
        { name: "LkLoadingPopup / LkBusyIndicator", kind: "加载反馈控件", desc: "LkLoadingPopup 为带文字的半透明阻塞加载遮罩；LkBusyIndicator 为局部 6 圆点旋转指示器" }
    ]

    property bool areaLoading: false

    Timer {
        id: loadingAutoClose
        interval: 2000
            onTriggered: {
                page.areaLoading = false
                demoLoadingPopup.close()
                page.lastEvent = "2 秒模拟耗时任务结束，LkLoadingPopup 已自动关闭"
            }
    }

    LkMessagePopup {
        id: warnMsgPopup
    }
    LkMessagePopup {
        id: errMsgPopup
    }
    LkMessagePopup {
        id: confirmMsgPopup
        onConfirmed: page.lastEvent = "LkMessagePopup -> 用户点击了【是】，已确认执行产线复位"
        onCanceled: page.lastEvent = "LkMessagePopup -> 用户点击了【否】，已取消复位操作"
    }

    LkConfirmPopup {
        id: deleteConfirmPopup
        title: "删除算子节点"
        text: "确定删除「深度学习分割_02」节点吗？下游级联引用将自动解除绑定。"
        confirmText: "确认删除"
        cancelText: "保留节点"
        onAccepted: page.lastEvent = "LkConfirmPopup.accepted() -> 已删除目标节点"
        onRejected: page.lastEvent = "LkConfirmPopup.rejected() -> 已取消删除"
    }

    LkPopup {
        id: configModalPopup
        width: 580
        height: 360
        title: "通信与寄存器映射配置"
        subtitle: "Modbus TCP · 主站工位 01"
        contentBar: Rectangle {
            color: "#F8FAFC"
            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 18
                spacing: 12
                LkLabelTextField {
                    Layout.fillWidth: true; Layout.preferredHeight: 36
                    labelText: "PLC 目标地址"; labelWidth: 100
                    textFieldText: "192.168.10.20:502"
                }
                LkLabelIntSpinbox {
                    Layout.fillWidth: true; Layout.preferredHeight: 36
                    labelText: "心跳超时 (ms)"; labelWidth: 100
                    min: 100; max: 10000; realValue: 1500
                }
                LkSwitch {
                    text: "断线后自动后台重连并缓存 NG 结果"
                    checked: true
                }
                Item { Layout.fillHeight: true }
            }
        }
        onConfirmed: {
            configModalPopup.close()
            page.lastEvent = "LkPopup.confirmed() -> 点击确定并关闭配置弹窗"
        }
        onCanceled: {
            configModalPopup.close()
            page.lastEvent = "LkPopup.canceled() -> 取消修改并关闭配置弹窗"
        }
        onApplied: {
            hoverToast.showSuccessTip("Modbus 配置已即时应用（窗口保持打开）")
            page.lastEvent = "LkPopup.applied() -> 已即时应用最新配置"
        }
    }

    LkWindowPopup {
        id: floatingToolWin
        width: 460
        height: 280
        title: "实时相机帧率诊断（非模态独立窗 LkWindowPopup）"
        bottomItemShow: true
        contentItem: Rectangle {
            color: "#F0F7FF"
            radius: 6
            ColumnLayout {
                anchors.centerIn: parent
                spacing: 10
                Text {
                    text: "此窗口为非模态 Window，打开时仍可自由点击后方主窗口！"
                    font.pixelSize: 13; font.bold: true; color: "#0176F6"
                }
                LkComboBox {
                    Layout.alignment: Qt.AlignHCenter
                    width: 240; height: 32
                    model: ["监控通道 1：正极面阵相机", "监控通道 2：负极线阵相机"]
                }
            }
        }
    }

    LkHoverPopup {
        id: hoverToast
        interval: 2500
    }

    RowLayout {
        anchors.fill: parent
        spacing: 14

        // ================ 左侧：模态弹窗与非模态窗口触发台 ================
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
                spacing: 12

                Text {
                    text: "💬 消息确认弹窗与模态/非模态配置窗口"
                    font.pixelSize: 14
                    font.bold: true
                    color: "#0f172a"
                }

                GroupBox {
                    Layout.fillWidth: true
                    title: "1. 标准消息与二次确认对话框 (LkMessagePopup / LkConfirmPopup)"
                    Flow {
                        width: parent.width
                        spacing: 10

                        LkSecondBtn {
                            height: 32
                            text: "⚠️ 警告弹窗"
                            onClicked: {
                                warnMsgPopup.showPopup("WARNING", "运行性能告警", "检测队列缓存占用超过 80%", "建议降低采图触发频率或开启 GPU TensorRT 半精度加速。")
                                page.lastEvent = "打开 LkMessagePopup (WARNING 模式)"
                            }
                        }
                        LkDangerBtn {
                            width: 104; height: 32
                            text: "⛔ 错误弹窗"
                            onClicked: {
                                errMsgPopup.showPopup("ERROR", "打开工程失败", "模型权重文件无读取权限", "请检查 D:/models/coating_v3.engine 是否被其他进程独占锁定。")
                                page.lastEvent = "打开 LkMessagePopup (ERROR 模式)"
                            }
                        }
                        LkPrimaryBtn {
                            height: 32
                            text: "❓ 二次确认弹窗"
                            onClicked: {
                                confirmMsgPopup.iconUrl = CustStyle.questionIcon
                                confirmMsgPopup.firstTextColor = CustStyle.textColorEmphasis
                                confirmMsgPopup.showPopup("", "产线复位确认", "是否确认复位当前流程？", "执行复位将立即停止连续采图并清空排队帧。")
                                page.lastEvent = "打开 LkMessagePopup (双按钮确认模式)"
                            }
                        }
                        LkDeleteTextBtn {
                            height: 32
                            text: "🗑 删除确认 (LkConfirmPopup)"
                            onClicked: {
                                deleteConfirmPopup.open()
                                page.lastEvent = "打开轻量删除确认窗 LkConfirmPopup"
                            }
                        }
                    }
                }

                GroupBox {
                    Layout.fillWidth: true
                    title: "2. 模态业务配置窗 (LkPopup) 与非模态浮动窗 (LkWindowPopup)"
                    RowLayout {
                        spacing: 12
                        LkPrimaryBtn {
                            height: 34
                            text: "打开模态配置弹窗 (含确定/取消/应用)"
                            onClicked: {
                                configModalPopup.open()
                                page.lastEvent = "打开模态配置大弹窗 LkPopup"
                            }
                        }
                        LkSecondBtn {
                            height: 34
                            text: "打开非模态独立窗"
                            onClicked: {
                                floatingToolWin.show()
                                floatingToolWin.raise()
                                page.lastEvent = "打开非模态浮动窗口 LkWindowPopup"
                            }
                        }
                    }
                }

                Item { Layout.fillHeight: true }
            }
        }

        // ================ 右侧：四态悬浮提示与加载遮罩演示区 ================
        Rectangle {
            id: rightCard
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 480
            radius: 8
            color: "#ffffff"
            border.color: "#e2e8f0"
            clip: true

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 12

                Text {
                    text: "🔔 四态自动消失悬浮提示与忙碌加载遮罩"
                    font.pixelSize: 14
                    font.bold: true
                    color: "#0f172a"
                }

                GroupBox {
                    Layout.fillWidth: true
                    title: "3. 四态悬浮轻提示 (LkHoverPopup，2.5s 自动消失)"
                    Flow {
                        width: parent.width
                        spacing: 10

                        LkPrimaryBtn {
                            height: 32; text: "成功提示 (SUCCESS)"
                            onClicked: {
                                hoverToast.showSuccessTip("工程保存成功，已同步写入备份快照！")
                                page.lastEvent = "触发 LkHoverPopup.showSuccessTip()"
                            }
                        }
                        LkSecondBtn {
                            height: 32; text: "警告提示 (WARNING)"
                            onClicked: {
                                hoverToast.showWarningTip("磁盘 D: 剩余空间不足 15%，请注意清理！")
                                page.lastEvent = "触发 LkHoverPopup.showWarningTip()"
                            }
                        }
                        LkDangerBtn {
                            width: 128; height: 32; text: "错误提示 (ERROR)"
                            onClicked: {
                                hoverToast.showErrorTip("海康相机连接超时，请检查网线与 IP 网段！")
                                page.lastEvent = "触发 LkHoverPopup.showErrorTip()"
                            }
                        }
                        LkSecondBtn {
                            height: 32; text: "普通消息 (MESSAGE)"
                            onClicked: {
                                hoverToast.showInfoTip("正在后台导出 CSV 统计报表，请稍候...")
                                page.lastEvent = "触发 LkHoverPopup.showInfoTip()"
                            }
                        }
                    }
                }

                GroupBox {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    title: "4. 局部旋转指示器 (LkBusyIndicator) 与阻塞加载遮罩 (LkLoadingPopup)"

                    RowLayout {
                        anchors.fill: parent
                        spacing: 18

                        LkBusyIndicator {
                            id: localSpinner
                            implicitdiameter: 44
                            running: spinnerChk.checked
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 8
                            LkCheckBox {
                                id: spinnerChk
                                text: "运行局部 LkBusyIndicator 动画"
                                checked: true
                            }
                            LkPrimaryBtn {
                                height: 32
                                text: "模拟 2 秒阻塞加载遮罩 (LkLoadingPopup)"
                                onClicked: {
                                    page.areaLoading = true
                                    demoLoadingPopup.open()
                                    loadingAutoClose.restart()
                                    page.lastEvent = "开启 LkLoadingPopup 阻塞加载遮罩（2 秒后自动关闭）"
                                }
                            }
                        }
                    }
                }
            }

            // 覆盖在右侧卡片上的加载遮罩弹窗演示
            LkLoadingPopup {
                id: demoLoadingPopup
                parent: rightCard
                x: 0
                y: 0
                width: rightCard.width
                height: rightCard.height
                modal: false
                text: "正在编译 TensorRT 推理引擎，请稍候 (2s)..."
            }
        }
    }
}
