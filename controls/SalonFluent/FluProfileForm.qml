import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import FluentUI

// ============================================================================
// FluProfileForm —— 基于 FluentUI 封装的完整个人资料编辑与满意度评价表单（模块：SalonFluent）
// 其他项目用法：import SalonFluent
//
// 特点：一站式整合单行输入、密码框（按住眼睛查看）、全国城市自动联想词、岗位下拉框、
//       工龄数字微调框、名片字号滑块、可联系时段双滑块、五星好评打分与多行个人简介。
// ============================================================================
Item {
    id: root

    implicitWidth: 480
    implicitHeight: 440

    property string userName: "林晓晨"
    property string passwordText: "Fluent@2026"
    property string city: "杭州市 · 西湖区"
    property string role: "高级产品设计师"
    property int workYears: 5
    property int fontSizeVal: 15
    property int contactHourMin: 9
    property int contactHourMax: 19
    property int rating: 5
    property string bio: "热爱简洁直观的用户界面设计，平时喜欢摄影、手冲咖啡与周末徒步旅行。"

    property var roleOptions: [
        "高级产品设计师",
        "客户端开发工程师",
        "全栈研发工程师",
        "产品运营经理",
        "用户体验研究员",
        "市场品牌策划"
    ]

    property var citySuggestions: [
        { title: "北京市 · 海淀区" },
        { title: "北京市 · 朝阳区" },
        { title: "上海市 · 浦东新区" },
        { title: "上海市 · 徐汇区" },
        { title: "广州市 · 天河区" },
        { title: "广州市 · 越秀区" },
        { title: "深圳市 · 南山区" },
        { title: "深圳市 · 福田区" },
        { title: "杭州市 · 西湖区" },
        { title: "杭州市 · 余杭区" },
        { title: "成都市 · 高新区" },
        { title: "成都市 · 锦江区" },
        { title: "南京市 · 建邺区" },
        { title: "武汉市 · 洪山区" }
    ]

    signal formChanged()
    signal formReset()

    property bool _syncing: false

    Component.onCompleted: {
        _syncControlsFromProps()
    }

    function _syncControlsFromProps() {
        _syncing = true
        nameInput.text = root.userName
        pwdInput.text = root.passwordText
        // 使用 updateText 避免初始化或重置时自动弹出联想下拉层
        cityInput.updateText(root.city)
        const rIdx = root.roleOptions.indexOf(root.role)
        roleCombo.currentIndex = rIdx >= 0 ? rIdx : 0
        yearsSpin.value = root.workYears
        fontSlider.value = root.fontSizeVal
        hourRange.first.value = root.contactHourMin
        hourRange.second.value = root.contactHourMax
        starRating.value = root.rating
        bioInput.text = root.bio
        _syncing = false
    }

    function resetForm() {
        _syncing = true
        userName = "林晓晨"
        passwordText = "Fluent@2026"
        city = "杭州市 · 西湖区"
        role = "高级产品设计师"
        workYears = 5
        fontSizeVal = 15
        contactHourMin = 9
        contactHourMax = 19
        rating = 5
        bio = "热爱简洁直观的用户界面设计，平时喜欢摄影、手冲咖啡与周末徒步旅行。"
        _syncing = false
        _syncControlsFromProps()
        formReset()
        formChanged()
    }

    function _notifyChange() {
        if (!_syncing) {
            formChanged()
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: 8
        color: FluTheme.dark ? "#202024" : "#f8fafc"
        border.color: FluTheme.dark ? "#3f3f46" : "#e2e8f0"

        Flickable {
            id: formFlick
            anchors.fill: parent
            anchors.margins: 12
            contentWidth: width
            contentHeight: formGrid.implicitHeight + 6
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            ScrollBar.vertical: FluScrollBar {}

            ColumnLayout {
                id: formGrid
                width: formFlick.width - 6
                spacing: 10

                // 第 1 行：姓名 + 登录密码
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 4
                        FluText { text: "姓名 / 昵称 (FluTextBox)"; font.pixelSize: 12; color: FluTheme.dark ? "#a1a1aa" : "#64748b" }
                        FluTextBox {
                            id: nameInput
                            Layout.fillWidth: true
                            placeholderText: "请输入姓名"
                            cleanEnabled: true
                            onTextChanged: {
                                if (!root._syncing && root.userName !== text) {
                                    root.userName = text
                                    root._notifyChange()
                                }
                            }
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 4
                        FluText { text: "名片访问口令 (按住眼睛查看)"; font.pixelSize: 12; color: FluTheme.dark ? "#a1a1aa" : "#64748b" }
                        FluPasswordBox {
                            id: pwdInput
                            Layout.fillWidth: true
                            placeholderText: "输入口令"
                            onTextChanged: {
                                if (!root._syncing && root.passwordText !== text) {
                                    root.passwordText = text
                                    root._notifyChange()
                                }
                            }
                        }
                    }
                }

                // 第 2 行：常驻城市（自动联想） + 职业岗位（下拉框）
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 4
                        FluText { text: "所在城市 (试输入 北/上/广/深/杭/成)"; font.pixelSize: 12; color: FluTheme.dark ? "#a1a1aa" : "#64748b" }
                        FluAutoSuggestBox {
                            id: cityInput
                            Layout.fillWidth: true
                            placeholderText: "输入城市关键字自动联想…"
                            emptyText: "未匹配到预设城市，可直接自定义输入"
                            items: root.citySuggestions
                            onTextChanged: {
                                if (!root._syncing && root.city !== text) {
                                    root.city = text
                                    root._notifyChange()
                                }
                            }
                            onItemClicked: (data) => {
                                if (!root._syncing && data && data.title) {
                                    root.city = data.title
                                    root._notifyChange()
                                }
                            }
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 4
                        FluText { text: "当前岗位 (FluComboBox)"; font.pixelSize: 12; color: FluTheme.dark ? "#a1a1aa" : "#64748b" }
                        FluComboBox {
                            id: roleCombo
                            Layout.fillWidth: true
                            model: root.roleOptions
                            onActivated: (idx) => {
                                if (!root._syncing && idx >= 0 && idx < root.roleOptions.length) {
                                    root.role = root.roleOptions[idx]
                                    root._notifyChange()
                                }
                            }
                        }
                    }
                }

                // 第 3 行：工作年限 (SpinBox) + 名片预览字号 (Slider)
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12

                    ColumnLayout {
                        Layout.preferredWidth: 155
                        spacing: 4
                        FluText { text: "工作年限 (年)"; font.pixelSize: 12; color: FluTheme.dark ? "#a1a1aa" : "#64748b" }
                        FluSpinBox {
                            id: yearsSpin
                            Layout.fillWidth: true
                            from: 0
                            to: 35
                            onValueChanged: {
                                if (!root._syncing && root.workYears !== value) {
                                    root.workYears = value
                                    root._notifyChange()
                                }
                            }
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 4
                        FluText {
                            text: "右侧名片介绍字号 (FluSlider)：" + root.fontSizeVal + " px"
                            font.pixelSize: 12
                            color: FluTheme.dark ? "#a1a1aa" : "#64748b"
                        }
                        FluSlider {
                            id: fontSlider
                            Layout.fillWidth: true
                            from: 12
                            to: 20
                            stepSize: 1
                            onValueChanged: {
                                const v = Math.round(value)
                                if (!root._syncing && root.fontSizeVal !== v) {
                                    root.fontSizeVal = v
                                    root._notifyChange()
                                }
                            }
                        }
                    }
                }

                // 第 4 行：方便沟通时段 (FluRangeSlider) + 服务满意度五星评分 (FluRatingControl)
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 4
                        FluText {
                            text: "工作日方便联系时段 (FluRangeSlider)：" + root.contactHourMin + ":00 ~ " + root.contactHourMax + ":00"
                            font.pixelSize: 12
                            color: FluTheme.dark ? "#a1a1aa" : "#64748b"
                        }
                        FluRangeSlider {
                            id: hourRange
                            Layout.fillWidth: true
                            from: 7
                            to: 23
                            stepSize: 1
                            first.onValueChanged: {
                                const v = Math.round(first.value)
                                if (!root._syncing && root.contactHourMin !== v) {
                                    root.contactHourMin = v
                                    root._notifyChange()
                                }
                            }
                            second.onValueChanged: {
                                const v = Math.round(second.value)
                                if (!root._syncing && root.contactHourMax !== v) {
                                    root.contactHourMax = v
                                    root._notifyChange()
                                }
                            }
                        }
                    }

                    ColumnLayout {
                        Layout.preferredWidth: 165
                        spacing: 4
                        FluText {
                            text: "服务满意度：" + root.rating + " 星好评"
                            font.pixelSize: 12
                            color: FluTheme.dark ? "#a1a1aa" : "#64748b"
                        }
                        FluRatingControl {
                            id: starRating
                            number: 5
                            size: 20
                            onValueChanged: {
                                const clamped = Math.max(1, Math.min(number, value))
                                if (value !== clamped) {
                                    value = clamped
                                    return
                                }
                                if (!root._syncing && root.rating !== clamped) {
                                    root.rating = clamped
                                    root._notifyChange()
                                }
                            }
                        }
                    }
                }

                // 第 5 行：多行自我介绍 (FluMultilineTextBox)
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 4
                    FluText {
                        text: "个人简介与服务评价留言 (FluMultilineTextBox)"
                        font.pixelSize: 12
                        color: FluTheme.dark ? "#a1a1aa" : "#64748b"
                    }
                    FluMultilineTextBox {
                        id: bioInput
                        Layout.fillWidth: true
                        Layout.preferredHeight: 74
                        placeholderText: "写一段简短的自我介绍或体验评价…"
                        onTextChanged: {
                            if (!root._syncing && root.bio !== text) {
                                root.bio = text
                                root._notifyChange()
                            }
                        }
                    }
                }
            }
        }
    }
}
