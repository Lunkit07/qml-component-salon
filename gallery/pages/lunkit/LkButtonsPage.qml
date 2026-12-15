import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import LunkitUI
import LunkitUI.Controls
import "../.."

// LunkitUI 按钮体系控件演示页：主按钮 / 次按钮 / 危险按钮 / 图标按钮 / 工具按钮 / 文字按钮 / 气泡提示
ControlShowcase {
    id: page
    controlName: "LkPrimaryBtn / LkSecondBtn / LkToolBtn / LkImageBtn"
    moduleUri: "LunkitUI.Controls"
    brief: "LunkitUI 桌面工作台全套按钮家族：主色按钮、次级描边按钮、危险警示按钮、多态图标按钮、工具按钮与文字链接按钮"
    demoHeight: 455
    sourceFiles: [
        "controls/LunkitUI/qml/Controls/LkPrimaryBtn.ui.qml",
        "controls/LunkitUI/qml/Controls/LkSecondBtn.ui.qml",
        "controls/LunkitUI/qml/Controls/LkToolBtn.ui.qml",
        "controls/LunkitUI/qml/Controls/LkImageBtn.qml"
    ]


    guidePoints: [
        "【统一 CustStyle 品牌色状态机】在顶部修改按钮文案或切换『全局启用 / 带前置图标』开关，可实时预览正常、悬浮（#67ADFA）、按下（#005CC1）与禁用（#F2F4F8）四种交互视觉态。",
        "【内置 tipText 悬浮气泡提示】继承自 LkBaseBtn 的所有按钮均自带 tipText 与 tipObject 属性，鼠标悬停在下方带提示标识的按钮上即可弹出 LkToolTip 气泡说明。",
        "【多态图标与文字按钮】右侧展示 LkImageBtn（支持独立配置五态图标与旋转角 imgRotation）、LkToolBtn（紧凑工具栏按钮）、LkDangerBtn 以及主要/删除文字按钮。"
    ]

    codeExample: `// 前置条件：CMake 链接 LunkitUIplugin，且 main.cpp 调用 LunkitUI::registerTypes(&engine)
import QtQuick
import QtQuick.Layouts
import LunkitUI
import LunkitUI.Controls

RowLayout {
    spacing: 12

    // 1. 主操作按钮（支持前置图标与悬浮提示）
    LkPrimaryBtn {
        text: "启动单次检测"
        iconUrl: "qrc:/LunkitUI/assets/icons/defaultIcon.png"
        tipText: "按 F5 立即执行一次当前视觉流程"
        onClicked: console.log("启动检测")
    }

    // 2. 次级按钮与危险警示按钮
    LkSecondBtn {
        text: "导出配置"
        iconUrl: "qrc:/LunkitUI/assets/icons/export.svg"
    }
    LkDangerBtn {
        width: 96; height: 32
        text: "复位队列"
    }

    // 3. 文字操作按钮（常用于表格操作列）
    LkPrimaryTextBtn { text: "编辑参数" }
    LkDeleteTextBtn  { text: "删除节点" }
}`

    apiList: [
        { name: "LkPrimaryBtn / LkSecondBtn", kind: "控件 (Controls)", desc: "主品牌蓝填充按钮与次级白底描边按钮，统一继承自 LkBaseBtn" },
        { name: "LkBaseBtn.iconUrl", kind: "属性 (url)", desc: "按钮左侧前置图标路径（如 qrc:/LunkitUI/assets/icons/export.svg），留空时自动纯文字居中" },
        { name: "LkBaseBtn.tipText / tipObject", kind: "属性 (string / LkToolTip)", desc: "鼠标悬停时自动弹出的气泡提示文案，可通过 tipObject.wrapMode 控制自动换行" },
        { name: "LkDangerBtn", kind: "控件 (Controls)", desc: "高危警示描边按钮（默认橙红 #EB5E12 文字与浅橙背景），用于清空、停止或复位操作" },
        { name: "LkImageBtn.iconNormal / imgRotation", kind: "属性 (string / int)", desc: "纯图标按钮，支持分别指定 Normal / Hovered / Press / Checked / Disabled 五态图标及旋转角度" },
        { name: "LkToolBtn", kind: "控件 (Controls)", desc: "工具栏紧凑按钮，支持纯图标（32×32）或图文并排两种形态" },
        { name: "LkPrimaryTextBtn / LkDeleteTextBtn", kind: "控件 (Controls)", desc: "无边框蓝色主操作文字按钮与红色删除文字按钮，适合内嵌在表格行或卡片角落" }
    ]

    property int clickCounter: 0
    property int iconRotation: 0

    RowLayout {
        anchors.fill: parent
        spacing: 14

        // ================ 左侧：核心业务按钮实验台 ================
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 510
            radius: 8
            color: "#ffffff"
            border.color: "#e2e8f0"

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 12

                Text {
                    text: "🔘 主按钮 / 次按钮 / 危险按钮状态联动"
                    font.pixelSize: 14
                    font.bold: true
                    color: "#0f172a"
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10
                    Text { text: "按钮文案："; font.pixelSize: 12; color: "#475569" }
                    LkTextEdit {
                        id: btnLabelInput
                        Layout.fillWidth: true
                        height: 32
                        text: "保存工程"
                        placeholderText: "输入按钮文字..."
                    }
                    LkCheckBox {
                        id: showIconChk
                        text: "带图标"
                        checked: true
                        onClicked: page.lastEvent = "切换按钮前置图标显示: " + checked
                    }
                    LkCheckBox {
                        id: enableAllChk
                        text: "启用状态"
                        checked: true
                        onClicked: page.lastEvent = "全局按钮 enabled = " + checked
                    }
                }

                GroupBox {
                    Layout.fillWidth: true
                    title: "1. 主按钮 (LkPrimaryBtn) 与次按钮 (LkSecondBtn)"
                    ColumnLayout {
                        spacing: 10
                        RowLayout {
                            spacing: 10
                            LkPrimaryBtn {
                                height: 32
                                text: btnLabelInput.text || "主按钮"
                                iconUrl: showIconChk.checked ? "qrc:/LunkitUI/assets/icons/import.svg" : ""
                                enabled: enableAllChk.checked
                                onClicked: {
                                    page.clickCounter++
                                    page.lastEvent = "点击 LkPrimaryBtn「" + text + "」（累计点击 " + page.clickCounter + " 次）"
                                }
                            }
                            LkSecondBtn {
                                height: 32
                                text: (btnLabelInput.text || "次按钮") + " (次级)"
                                iconUrl: showIconChk.checked ? "qrc:/LunkitUI/assets/icons/export.svg" : ""
                                enabled: enableAllChk.checked
                                onClicked: {
                                    page.clickCounter++
                                    page.lastEvent = "点击 LkSecondBtn「" + text + "」"
                                }
                            }
                            LkPrimaryBtn {
                                height: 32
                                text: "固定禁用态"
                                enabled: false
                            }
                        }
                    }
                }

                GroupBox {
                    Layout.fillWidth: true
                    title: "2. 危险警示按钮 (LkDangerBtn) 与悬浮提示气泡 (tipText)"
                    RowLayout {
                        spacing: 12
                        LkDangerBtn {
                            width: 108; height: 32
                            text: "复位运行队列"
                            enabled: enableAllChk.checked
                            onClicked: page.lastEvent = "触发 LkDangerBtn：复位运行队列"
                        }
                        LkSecondBtn {
                            height: 32
                            text: "悬停看单行提示"
                            tipText: "LkBaseBtn 内置 tipText：无需额外包裹 ToolTip 即可悬浮提示"
                            enabled: enableAllChk.checked
                            onClicked: page.lastEvent = "点击带单行气泡提示的 LkSecondBtn"
                        }
                        LkPrimaryBtn {
                            height: 32
                            text: "悬停看自动换行长提示"
                            tipText: "当参数说明较长时，可通过 tipObject.wrapMode = Text.WordWrap 并指定宽度实现多行排版提示。"
                            tipObject.wrapMode: Text.WordWrap
                            tipObject.width: 220
                            enabled: enableAllChk.checked
                            onClicked: page.lastEvent = "点击带多行气泡提示的 LkPrimaryBtn"
                        }
                    }
                }

                Item { Layout.fillHeight: true }
            }
        }

        // ================ 右侧：图标按钮、工具按钮与文字按钮 ================
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 470
            radius: 8
            color: "#ffffff"
            border.color: "#e2e8f0"

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 12

                Text {
                    text: "🛠 工具栏图标按钮与表格文字按钮"
                    font.pixelSize: 14
                    font.bold: true
                    color: "#0f172a"
                }

                GroupBox {
                    Layout.fillWidth: true
                    title: "3. 工具按钮 (LkToolBtn：支持纯图标与图文模式)"
                    RowLayout {
                        spacing: 10
                        LkToolBtn {
                            width: 32; height: 32
                            iconUrl: "qrc:/LunkitUI/assets/icons/add.svg"
                            tipText: "新增节点"
                            enabled: enableAllChk.checked
                            onClicked: page.lastEvent = "点击纯图标 LkToolBtn：新增节点"
                        }
                        LkToolBtn {
                            width: 32; height: 32
                            iconUrl: "qrc:/LunkitUI/assets/icons/rename.svg"
                            tipText: "重命名"
                            enabled: enableAllChk.checked
                            onClicked: page.lastEvent = "点击纯图标 LkToolBtn：重命名"
                        }
                        LkToolBtn {
                            height: 32
                            text: "图像源配置"
                            iconUrl: "qrc:/LunkitUI/assets/icons/imageSourceConfig.svg"
                            enabled: enableAllChk.checked
                            onClicked: page.lastEvent = "点击图文 LkToolBtn：图像源配置"
                        }
                        LkToolBtn {
                            height: 32
                            text: "禁用工具"
                            iconUrl: "qrc:/LunkitUI/assets/icons/logicEditorIcon.svg"
                            enabled: false
                        }
                    }
                }

                GroupBox {
                    Layout.fillWidth: true
                    title: "4. 多态图标按钮 (LkImageBtn：点击测试旋转角度)"
                    RowLayout {
                        spacing: 14
                        LkImageBtn {
                            width: 32; height: 32
                            iconNormal: "qrc:/LunkitUI/assets/icons/arrow-indicator-down.svg"
                            bgColorHovered: "#E6F1FE"
                            imgRotation: page.iconRotation
                            enabled: enableAllChk.checked
                            onClicked: {
                                page.iconRotation = (page.iconRotation + 90) % 360
                                page.lastEvent = "点击 LkImageBtn，图标旋转角 imgRotation = " + page.iconRotation + "°"
                            }
                        }
                        LkImageBtn {
                            width: 32; height: 32
                            iconNormal: "qrc:/LunkitUI/assets/icons/close.svg"
                            iconHovered: "qrc:/LunkitUI/assets/icons/closeHovered.svg"
                            iconPress: "qrc:/LunkitUI/assets/icons/closePressed.svg"
                            enabled: enableAllChk.checked
                            onClicked: page.lastEvent = "点击三态关闭图标按钮 LkImageBtn"
                        }
                        LkImageBtn {
                            width: 32; height: 32
                            iconNormal: "qrc:/LunkitUI/assets/icons/error.svg"
                            enabled: false
                        }
                        Text {
                            text: "← 点击箭头旋转 (" + page.iconRotation + "°)"
                            font.pixelSize: 12
                            color: "#64748b"
                        }
                    }
                }

                GroupBox {
                    Layout.fillWidth: true
                    title: "5. 文字操作按钮 (LkPrimaryTextBtn / LkDeleteTextBtn)"
                    RowLayout {
                        spacing: 18
                        LkPrimaryTextBtn {
                            text: "查看运行详情"
                            enabled: enableAllChk.checked
                            onClicked: page.lastEvent = "点击 LkPrimaryTextBtn：查看运行详情"
                        }
                        LkPrimaryTextBtn {
                            text: "复制工具参数"
                            enabled: enableAllChk.checked
                            onClicked: page.lastEvent = "点击 LkPrimaryTextBtn：复制工具参数"
                        }
                        LkDeleteTextBtn {
                            text: "移除当前工位"
                            enabled: enableAllChk.checked
                            onClicked: page.lastEvent = "点击 LkDeleteTextBtn：移除当前工位"
                        }
                    }
                }

                Item { Layout.fillHeight: true }
            }
        }
    }
}
