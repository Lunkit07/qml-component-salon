import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import SalonQt
import "../.."

// CsLabeledInput 与 CsRangeBar 交互演示与说明页：《新员工名片信息录入 & 租房预算区间筛选》
ControlShowcase {
    id: page
    controlName: "CsLabeledInput / CsRangeBar"
    moduleUri: "SalonQt"
    brief: "带必填星号、手机号/邮箱实时校验、密码显隐切换的通用表单输入组件，以及带双气泡数值提示的区间滑块"
    demoHeight: 500

    guidePoints: [
        "【实时格式校验提示】修改左侧『手机号码』或『工作邮箱』，一旦格式不对或清空必填项，输入框边框立刻变红并显示具体原因；修正后自动显示绿色『✓ 格式正确』。",
        "【密码显隐与一键清空】『门禁初始密码』支持点击右侧小眼睛图标切换明文/圆点掩码；任意非空输入框右侧自带『✕』一键清空按钮。",
        "【双滑块区间 & 电子名片实时联动】拖动左下角『租房月租预算』双滑块或修改任意一个字，右侧的《个人电子名片预览卡》与租房房型推荐会毫秒级同步变化！"
    ]

    codeExample: `import QtQuick
import QtQuick.Layouts
import SalonQt   // 若单文件复制 CsLabeledInput.qml / CsRangeBar.qml 到同目录，删掉本行即可

ColumnLayout {
    width: 340
    spacing: 12

    CsLabeledInput {
        id: phoneField
        Layout.fillWidth: true
        label: "联系电话"
        required: true
        validationMode: "phone"
        placeholder: "请输入 11 位手机号码"
        text: "13810689527"
    }

    CsRangeBar {
        Layout.fillWidth: true
        from: 1000
        to: 9000
        stepSize: 100
        firstValue: 2000
        secondValue: 5500
        unit: "元"
        onRangeModified: (v1, v2) => console.log("月租预算:", v1, "~", v2)
    }
}`

    apiList: [
        { name: "CsLabeledInput.label / text / placeholder", kind: "属性 (string)", desc: "表单字段标题、当前输入文本（双向绑定）以及空值占位提示语" },
        { name: "CsLabeledInput.required", kind: "属性 (bool)", desc: "是否必填项，开启后显示红色星号并在空值时给出必填错误提示" },
        { name: "CsLabeledInput.validationMode", kind: "属性 (string)", desc: "内置格式校验模式：'none' | 'phone' | 'email' | 'number'" },
        { name: "CsLabeledInput.passwordMode", kind: "属性 (bool)", desc: "密码模式开关，开启后默认掩码显示并附带小眼睛明文切换按钮" },
        { name: "CsLabeledInput.valid / errorText", kind: "只读属性", desc: "当前输入内容是否通过全部校验（bool），以及未通过时的具体错误文案" },
        { name: "CsRangeBar.from / to / stepSize", kind: "属性 (real)", desc: "区间选择器的最小值、最大值与拖动吸附步长" },
        { name: "CsRangeBar.firstValue / secondValue", kind: "属性 (real)", desc: "左滑块起始值与右滑块结束值，上方气泡实时同步跟随" },
        { name: "CsRangeBar.unit", kind: "属性 (string)", desc: "数值单位后缀（如 '元'、'㎡'、'℃'）" },
        { name: "CsRangeBar.rangeModified(v1, v2)", kind: "信号", desc: "用户拖动左/右滑块或点击轨道修改区间后触发" }
    ]

    readonly property bool allFormValid: nameInput.valid && phoneInput.valid && emailInput.valid

    readonly property string rentSuggestion: {
        const avg = (rentRange.firstValue + rentRange.secondValue) / 2
        if (rentRange.secondValue <= 2500)
            return "推荐房型：园区青年公寓合租主卧 / 地铁沿线精装单间"
        if (avg <= 4500)
            return "推荐房型：步行 15 分钟内独立电梯一居室 / 品质品牌公寓"
        return "推荐房型：园区旁南北通透两居室 / 高层景观精装套房"
    }

    RowLayout {
        anchors.fill: parent
        spacing: 16

        // ================ 左侧：表单信息录入面板 ================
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
                spacing: 8

                RowLayout {
                    Layout.fillWidth: true

                    Text {
                        text: "📝 新员工名片资料录入 & 租房预算筛选"
                        font.pixelSize: 14
                        font.bold: true
                        color: "#0f172a"
                    }

                    Item { Layout.fillWidth: true }

                    Button {
                        text: "测试错误格式"
                        implicitHeight: 26
                        onClicked: {
                            phoneInput.text = "12345"
                            emailInput.text = "linxiaoyu#company"
                            page.lastEvent = "已填入错误格式手机号与邮箱，请观察红色实时校验提示"
                        }
                    }

                    Button {
                        text: "恢复标准资料"
                        implicitHeight: 26
                        onClicked: {
                            nameInput.text = "林小雨"
                            phoneInput.text = "13810689527"
                            emailInput.text = "linxiaoyu@sunshine.cn"
                            pwdInput.text = "Sun2026!"
                            rentRange.setRange(2000, 5500)
                            page.lastEvent = "已恢复有效的新员工名片资料"
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    CsLabeledInput {
                        id: nameInput
                        Layout.fillWidth: true
                        label: "员工姓名"
                        required: true
                        text: "林小雨"
                        placeholder: "请输入姓名"
                        onTextEditedByUser: (t) => page.lastEvent = "姓名实时更新为：「" + t + "」"
                    }

                    CsLabeledInput {
                        id: pwdInput
                        Layout.fillWidth: true
                        label: "门禁初始口令"
                        passwordMode: true
                        text: "Sun2026!"
                        placeholder: "点击眼睛显隐口令"
                        onTextEditedByUser: page.lastEvent = "已修改门禁初始口令"
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    CsLabeledInput {
                        id: phoneInput
                        Layout.fillWidth: true
                        label: "手机号码（11位校验）"
                        required: true
                        validationMode: "phone"
                        text: "13810689527"
                        placeholder: "例如 13800138000"
                        onTextEditedByUser: (t) => {
                            page.lastEvent = phoneInput.valid
                                             ? "手机号校验通过：" + t
                                             : "手机号校验未通过：" + phoneInput.errorText
                        }
                    }

                    CsLabeledInput {
                        id: emailInput
                        Layout.fillWidth: true
                        label: "企业邮箱（格式校验）"
                        required: true
                        validationMode: "email"
                        text: "linxiaoyu@sunshine.cn"
                        placeholder: "name@company.com"
                        onTextEditedByUser: (t) => {
                            page.lastEvent = emailInput.valid
                                             ? "邮箱格式校验通过：" + t
                                             : "邮箱校验未通过：" + emailInput.errorText
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 3
                        Text { text: "办公城市园区"; font.pixelSize: 12; font.bold: true; color: "#334155" }
                        ComboBox {
                            id: cityCombo
                            Layout.fillWidth: true
                            implicitHeight: 32
                            font.pixelSize: 12
                            model: ["上海 · 浦东张江园区", "北京 · 海淀软件园", "深圳 · 南山科技园", "杭州 · 西溪创意园"]
                            onActivated: page.lastEvent = "切换办公城市为：" + currentText
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 3
                        Text { text: "所属部门与岗位"; font.pixelSize: 12; font.bold: true; color: "#334155" }
                        ComboBox {
                            id: deptRoleCombo
                            Layout.fillWidth: true
                            implicitHeight: 32
                            font.pixelSize: 12
                            model: [
                                "产品设计部 · 高级体验设计师",
                                "研发中心 · 客户端开发工程师",
                                "市场品牌部 · 活动策划主管",
                                "行政人事部 · 员工关怀专员"
                            ]
                            onActivated: page.lastEvent = "切换部门与岗位为：" + currentText
                        }
                    }
                }

                Rectangle { Layout.fillWidth: true; height: 1; color: "#f1f5f9" }

                // 租房预算区间选择器 CsRangeBar
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 4

                    RowLayout {
                        Layout.fillWidth: true
                        Text {
                            text: "🏠 新员工安居租房月租预算区间 (CsRangeBar)"
                            font.pixelSize: 12
                            font.bold: true
                            color: "#334155"
                        }
                        Item { Layout.fillWidth: true }
                        Text {
                            text: "当前区间：" + Math.round(rentRange.firstValue) + " ~ " + Math.round(rentRange.secondValue) + " 元/月"
                            font.pixelSize: 12
                            font.bold: true
                            color: "#2563eb"
                        }
                    }

                    CsRangeBar {
                        id: rentRange
                        Layout.fillWidth: true
                        from: 1000
                        to: 9000
                        stepSize: 100
                        firstValue: 2000
                        secondValue: 5500
                        unit: "元"
                        onRangeModified: (v1, v2) => {
                            page.lastEvent = "信号 rangeModified -> 租房月租预算调整为 " + v1 + " 元 ~ " + v2 + " 元"
                        }
                    }
                }
            }
        }

        // ================ 右侧：实时《个人电子名片预览卡》 ================
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 440
            spacing: 12

            RowLayout {
                Layout.fillWidth: true
                Text {
                    text: "🪪 个人电子名片实时预览"
                    font.pixelSize: 14
                    font.bold: true
                    color: "#0f172a"
                }
                Item { Layout.fillWidth: true }
                Rectangle {
                    Layout.preferredHeight: 24
                    Layout.preferredWidth: statusTxt.implicitWidth + 16
                    radius: 12
                    color: page.allFormValid ? "#dcfce7" : "#fee2e2"
                    border.color: page.allFormValid ? "#86efac" : "#fca5a5"

                    Text {
                        id: statusTxt
                        anchors.centerIn: parent
                        text: page.allFormValid ? "✓ 资料校验全部通过" : "⚠ 存在待修正字段"
                        font.pixelSize: 11
                        font.bold: true
                        color: page.allFormValid ? "#15803d" : "#dc2626"
                    }
                }
            }

            // 精美电子名片主体
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 256
                radius: 14
                color: "#ffffff"
                border.color: page.allFormValid ? "#bfdbfe" : "#fecaca"
                border.width: 1.5
                clip: true

                // 顶部渐变名片头
                Rectangle {
                    id: cardBanner
                    width: parent.width
                    height: 94
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0.0; color: "#1e3a8a" }
                        GradientStop { position: 1.0; color: "#2563eb" }
                    }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 20
                        anchors.rightMargin: 20
                        spacing: 14

                        // 姓氏圆形头像
                        Rectangle {
                            Layout.preferredWidth: 56
                            Layout.preferredHeight: 56
                            radius: 28
                            color: "#ffffff"

                            Text {
                                anchors.centerIn: parent
                                text: nameInput.text.trim().length > 0 ? nameInput.text.trim().charAt(0) : "?"
                                font.pixelSize: 24
                                font.bold: true
                                color: "#1d4ed8"
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 4

                            Text {
                                Layout.fillWidth: true
                                text: nameInput.text.trim().length > 0 ? nameInput.text.trim() : "（未填写姓名）"
                                font.pixelSize: 20
                                font.bold: true
                                color: "#ffffff"
                                elide: Text.ElideRight
                            }

                            Text {
                                Layout.fillWidth: true
                                text: deptRoleCombo.currentText
                                font.pixelSize: 12
                                color: "#dbeafe"
                                elide: Text.ElideRight
                            }
                        }

                        Rectangle {
                            Layout.preferredHeight: 24
                            Layout.preferredWidth: 78
                            radius: 12
                            color: "#33ffffff"

                            Text {
                                anchors.centerIn: parent
                                text: "阳光科技"
                                font.pixelSize: 11
                                font.bold: true
                                color: "#ffffff"
                            }
                        }
                    }
                }

                // 名片信息详情区
                ColumnLayout {
                    anchors.top: cardBanner.bottom
                    anchors.bottom: parent.bottom
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.margins: 18
                    spacing: 10

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8
                        Text { text: "📱 手机："; font.pixelSize: 13; color: "#64748b" }
                        Text {
                            Layout.fillWidth: true
                            text: phoneInput.text.trim().length > 0 ? phoneInput.text : "未填写"
                            font.pixelSize: 13
                            font.bold: true
                            color: phoneInput.valid ? "#0f172a" : "#dc2626"
                            elide: Text.ElideRight
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8
                        Text { text: "✉️ 邮箱："; font.pixelSize: 13; color: "#64748b" }
                        Text {
                            Layout.fillWidth: true
                            text: emailInput.text.trim().length > 0 ? emailInput.text : "未填写"
                            font.pixelSize: 13
                            font.bold: true
                            color: emailInput.valid ? "#0f172a" : "#dc2626"
                            elide: Text.ElideRight
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8
                        Text { text: "📍 办公地："; font.pixelSize: 13; color: "#64748b" }
                        Text {
                            Layout.fillWidth: true
                            text: cityCombo.currentText
                            font.pixelSize: 13
                            color: "#1e293b"
                            elide: Text.ElideRight
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8
                        Text { text: "🔑 门禁码："; font.pixelSize: 13; color: "#64748b" }
                        Text {
                            Layout.fillWidth: true
                            text: pwdInput.text.length > 0 ? ("已配置（共 " + pwdInput.text.length + " 位字符）") : "暂未设置口令"
                            font.pixelSize: 12
                            color: "#475569"
                        }
                    }
                }
            }

            // 租房预算实时联动推荐卡
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 10
                color: "#eff6ff"
                border.color: "#bfdbfe"

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 6

                    RowLayout {
                        Layout.fillWidth: true
                        Text {
                            text: "🏘 园区周边安居房源匹配结果"
                            font.pixelSize: 13
                            font.bold: true
                            color: "#1e3a8a"
                        }
                        Item { Layout.fillWidth: true }
                        Text {
                            text: "¥" + Math.round(rentRange.firstValue) + " ~ ¥" + Math.round(rentRange.secondValue) + " /月"
                            font.pixelSize: 14
                            font.bold: true
                            color: "#2563eb"
                        }
                    }

                    Text {
                        Layout.fillWidth: true
                        text: page.rentSuggestion
                        font.pixelSize: 13
                        color: "#1e40af"
                        wrapMode: Text.Wrap
                    }

                    Text {
                        Layout.fillWidth: true
                        text: "办公地点：" + cityCombo.currentText + "（拖动左侧区间双滑块可实时更新推荐方案）"
                        font.pixelSize: 12
                        color: "#64748b"
                        wrapMode: Text.Wrap
                    }
                }
            }
        }
    }
}
