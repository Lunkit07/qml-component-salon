import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import FluentUI
import SalonFluent
import "../.."

// FluProfileForm 交互演示与说明页（通过 import SalonFluent 引入控件）
ControlShowcase {
    id: page
    controlName: "FluProfileForm"
    moduleUri: "SalonFluent"
    brief: "基于 FluentUI 封装的表单输入控件组合：集成文本框、密码框、输入自动联想框、下拉框、区间双滑块与星级评分"
    demoHeight: 500
    darkMode: FluTheme.dark

    guidePoints: [
        "【全国热门城市自动联想】在左侧『所在城市』框输入『北 / 上 / 广 / 深 / 杭 / 成』任意一字，自动弹出对应城市与行政区供点击或键盘上下选择。",
        "【密码查看与滑块微调】在口令框右侧按住眼睛按钮可临时明文查看；拖动字号滑块会实时放大/缩小右侧名片的自我介绍字体；双头滑块可圈定每日可联系时段。",
        "【实时联动名片 & 可框选复制】修改左侧任意输入框或点亮五星好评，右侧《Fluent 个人名片与评价摘要卡片》立即刷新，底部的分享文案基于 FluCopyableText 支持鼠标直接划选右键复制。"
    ]

    codeExample: `import QtQuick
import SalonFluent   // 前置条件：CMake 链接 SalonFluentplugin，main.cpp 使用 QApplication + Basic 风格

FluProfileForm {
    id: profileForm
    width: 460
    height: 440

    userName: "林晓晨"
    city: "杭州市 · 西湖区"
    role: "高级产品设计师"
    workYears: 5
    rating: 5

    // 任意字段变化时实时响应
    onFormChanged: {
        console.log(userName, city, role, "满意度：" + rating + "星")
    }

    // 一键恢复默认值：profileForm.resetForm()
}`

    apiList: [
        { name: "userName / passwordText", kind: "属性 (string)", desc: "姓名（FluTextBox）与名片访问口令（FluPasswordBox，支持按住眼睛显密）" },
        { name: "city / citySuggestions", kind: "属性 (string/array)", desc: "当前城市及自动联想词库（FluAutoSuggestBox，{ title } 数组）" },
        { name: "role / roleOptions", kind: "属性 (string/array)", desc: "当前选中岗位及下拉候选项数组（FluComboBox）" },
        { name: "workYears / fontSizeVal", kind: "属性 (int)", desc: "工作年限（FluSpinBox）与预览正文字号大小（FluSlider，12~20px）" },
        { name: "contactHourMin / contactHourMax", kind: "属性 (int)", desc: "工作日方便联系的起止时间（FluRangeSlider 双滑块，7~23 点）" },
        { name: "rating", kind: "属性 (int)", desc: "服务满意度星级评分（FluRatingControl，1~5 星）" },
        { name: "bio", kind: "属性 (string)", desc: "多行自我介绍与评价文字（FluMultilineTextBox）" },
        { name: "resetForm()", kind: "方法", desc: "一键将所有表单项恢复为初始默认资料并刷新绑定" },
        { name: "formChanged / formReset", kind: "信号", desc: "用户修改任意输入框/滑块/星级或调用 resetForm() 时触发" }
    ]

    readonly property var ratingDescriptions: ["", "1星 · 需大幅改进", "2星 · 基本可用", "3星 · 体验尚可", "4星 · 挺满意的", "5星 · 非常棒，强烈推荐！"]

    ColumnLayout {
        anchors.fill: parent
        spacing: 10

        // ---------------- 1. 顶部快捷预设切换与重置操作栏 ----------------
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            FluText {
                text: "快速填入示例人物："
                font.bold: true
                font.pixelSize: 13
            }

            FluButton {
                text: "设计师 · 林晓晨 (杭州)"
                onClicked: {
                    profileForm.resetForm()
                    page.lastEvent = "已填入示例资料：林晓晨（杭州市 · 西湖区）"
                }
            }

            FluButton {
                text: "工程师 · 周子轩 (深圳)"
                onClicked: {
                    profileForm.userName = "周子轩"
                    profileForm.city = "深圳市 · 南山区"
                    profileForm.role = "客户端开发工程师"
                    profileForm.workYears = 8
                    profileForm.fontSizeVal = 16
                    profileForm.contactHourMin = 10
                    profileForm.contactHourMax = 21
                    profileForm.rating = 5
                    profileForm.bio = "专注跨平台桌面端与流畅交互体验开发，周末喜欢骑行深圳湾与研究数码产品。"
                    profileForm._syncControlsFromProps()
                    page.lastEvent = "已一键切换为『周子轩（深圳市 · 南山区）』的个人资料"
                }
            }

            Item { Layout.fillWidth: true }

            FluFilledButton {
                text: "↺ 恢复默认表单"
                onClicked: profileForm.resetForm()
            }
        }

        // ---------------- 2. 主体左右联动：左侧 FluProfileForm + 右侧实时个人名片与评价摘要卡 ----------------
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 12

            FluProfileForm {
                id: profileForm
                Layout.fillWidth: true
                Layout.fillHeight: true

                onFormChanged: {
                    page.lastEvent = "信号 formChanged -> 姓名：" + userName + " | 城市：" + city
                                     + " | 岗位：" + role + " (" + workYears + "年) | 评分：" + rating + "★"
                }
                onFormReset: {
                    page.lastEvent = "信号 formReset -> 个人资料表单已重置为默认值"
                }
            }

            // 右侧：实时渲染的《Fluent 个人名片与评价摘要卡片》
            Rectangle {
                Layout.preferredWidth: 335
                Layout.maximumWidth: 355
                Layout.fillHeight: true
                radius: 10
                color: FluTheme.dark ? "#202024" : "#ffffff"
                border.color: FluTheme.dark ? "#3f3f46" : "#dbeafe"
                clip: true

                ColumnLayout {
                    anchors.fill: parent
                    spacing: 0

                    // 顶部渐变名片头
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 96
                        gradient: Gradient {
                            orientation: Gradient.Horizontal
                            GradientStop { position: 0.0; color: "#0078d4" }
                            GradientStop { position: 1.0; color: "#2563eb" }
                        }

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 14
                            spacing: 12

                            Rectangle {
                                width: 54
                                height: 54
                                radius: 27
                                color: Qt.rgba(1, 1, 1, 0.22)
                                border.color: Qt.rgba(1, 1, 1, 0.65)
                                border.width: 2

                                Text {
                                    anchors.centerIn: parent
                                    text: profileForm.userName.length > 0 ? profileForm.userName.charAt(0) : "访"
                                    font.pixelSize: 22
                                    font.bold: true
                                    color: "#ffffff"
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 3

                                Text {
                                    Layout.fillWidth: true
                                    text: (profileForm.userName || "未填写姓名") + "  ·  " + profileForm.workYears + " 年经验"
                                    font.pixelSize: 16
                                    font.bold: true
                                    color: "#ffffff"
                                    elide: Text.ElideRight
                                }
                                Text {
                                    Layout.fillWidth: true
                                    text: profileForm.role + "  |  📍 " + (profileForm.city || "未填城市")
                                    font.pixelSize: 12
                                    color: "#e0f2fe"
                                    elide: Text.ElideRight
                                }
                                Text {
                                    text: "🕒 方便联系：" + profileForm.contactHourMin + ":00 - " + profileForm.contactHourMax + ":00"
                                    font.pixelSize: 11
                                    color: "#bae6fd"
                                }
                            }
                        }
                    }

                    // 中部：实时字号自我介绍 + 满意度星级摘要
                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Layout.margins: 14
                        spacing: 10

                        RowLayout {
                            Layout.fillWidth: true
                            FluText {
                                text: "服务满意度评价："
                                font.bold: true
                                font.pixelSize: 12
                            }
                            FluText {
                                text: "★".repeat(profileForm.rating) + "☆".repeat(Math.max(0, 5 - profileForm.rating))
                                color: "#f59e0b"
                                font.pixelSize: 15
                            }
                            FluText {
                                Layout.fillWidth: true
                                text: page.ratingDescriptions[Math.max(1, Math.min(5, profileForm.rating))]
                                font.pixelSize: 12
                                color: FluTheme.primaryColor
                                elide: Text.ElideRight
                            }
                        }

                        Rectangle { Layout.fillWidth: true; height: 1; color: FluTheme.dark ? "#3f3f46" : "#e2e8f0" }

                        FluText {
                            text: "个人简介（实时字号 " + profileForm.fontSizeVal + "px）："
                            font.bold: true
                            font.pixelSize: 12
                            color: FluTheme.dark ? "#a1a1aa" : "#64748b"
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            radius: 6
                            color: FluTheme.dark ? "#18181b" : "#f8fafc"
                            border.color: FluTheme.dark ? "#3f3f46" : "#e2e8f0"

                            FluText {
                                anchors.fill: parent
                                anchors.margins: 10
                                text: profileForm.bio || "（暂无自我介绍）"
                                font.pixelSize: profileForm.fontSizeVal
                                wrapMode: Text.Wrap
                                clip: true
                            }
                        }

                        // 底部可框选复制分享文案（FluCopyableText）
                        FluText {
                            text: "可框选复制分享名片文案 (FluCopyableText)："
                            font.bold: true
                            font.pixelSize: 12
                            color: FluTheme.dark ? "#a1a1aa" : "#64748b"
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: copyShareTxt.implicitHeight + 16
                            radius: 6
                            color: FluTheme.dark ? "#27272a" : "#eff6ff"
                            border.color: FluTheme.dark ? "#3f3f46" : "#bfdbfe"

                            FluCopyableText {
                                id: copyShareTxt
                                anchors.fill: parent
                                anchors.margins: 8
                                wrapMode: TextEdit.Wrap
                                font.pixelSize: 12
                                text: "【个人名片】" + (profileForm.userName || "匿名") + "（" + profileForm.role
                                      + " · " + profileForm.workYears + "年）｜常驻 " + (profileForm.city || "未知")
                                      + "｜联络时段 " + profileForm.contactHourMin + ":00-" + profileForm.contactHourMax
                                      + ":00｜满意度 " + profileForm.rating + " 星好评"
                            }
                        }
                    }
                }
            }
        }
    }
}
