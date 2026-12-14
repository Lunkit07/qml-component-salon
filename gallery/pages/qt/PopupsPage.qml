import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Dialogs
import SalonQt
import "../.."

// CsToast & CsFormDialog 交互演示与说明页
ControlShowcase {
    id: page
    controlName: "CsToast / CsFormDialog"
    moduleUri: "SalonQt"
    brief: "顶部圆角轻提示消息条 + 通用表单录入弹窗 + 右键快捷菜单与系统颜色/字体/文件对话框"
    demoHeight: 460

    guidePoints: [
        "【顶部轻提示 CsToast】在第一行输入任意提示语（如“保存成功，已同步到云端！”），点击『成功 / 提示 / 警告 / 错误』按钮，顶部立刻滑出对应配色的轻提示条并自动倒计时消失。",
        "【表单弹窗修改卡片 CsFormDialog】点击收货地址卡片上的『✎ 弹窗修改收货地址』，在弹窗中修改收件人、电话、详细地址或配送备注并保存，下方卡片内容立即同步刷新。",
        "【右键菜单与原生对话框】在收货地址卡片上单击鼠标右键（或点击『弹出卡片菜单』）可触发快捷菜单；点击右侧原生对话框按钮可调用系统调色板直接改变卡片主题边框色、更换标题字体或关联配送附件。"
    ]

    codeExample: `import QtQuick
import QtQuick.Controls.Basic
import SalonQt   // 若单文件复制 CsToast.qml / CsFormDialog.qml 到同目录，删掉本行即可

Item {
    width: 600; height: 360

    // 1. 悬浮在父容器顶部的轻提示条
    CsToast { id: toast }

    // 2. 通用表单录入弹窗
    CsFormDialog {
        id: addrDialog
        dialogTitle: "修改默认收货地址"
        fields: [
            { key: "receiver", label: "收件人姓名", placeholder: "请输入姓名" },
            { key: "phone",    label: "手机号码",   placeholder: "请输入 11 位手机号" },
            { key: "address",  label: "详细收货地址", placeholder: "省 / 市 / 区 / 街道门牌号" }
        ]
        onSubmitted: (values) => {
            console.log("保存新地址:", values.receiver, values.phone, values.address)
            toast.show("收货地址已更新为：" + values.receiver, "success")
        }
    }

    Button {
        anchors.centerIn: parent
        text: "✎ 弹窗修改收货地址"
        onClicked: addrDialog.openWithValues({
            receiver: "王小明",
            phone: "13800138000",
            address: "上海市浦东新区世纪大道 100 号"
        })
    }
}`

    apiList: [
        { name: "CsToast.show(message, level)", kind: "方法", desc: "弹出顶部轻提示，level 支持 \"info\" | \"success\" | \"warning\" | \"error\"" },
        { name: "CsToast.duration", kind: "属性 (int)", desc: "轻提示自动停留时长（毫秒），默认 2600ms；也可调用 hide() 立即关闭" },
        { name: "CsFormDialog.dialogTitle", kind: "属性 (string)", desc: "表单弹窗顶部标题文字" },
        { name: "CsFormDialog.fields", kind: "属性 (array)", desc: "表单字段定义数组：[{ key, label, value, placeholder }]" },
        { name: "CsFormDialog.openWithValues(obj)", kind: "方法", desc: "携带当前业务对象初始值打开弹窗，自动回填各输入框" },
        { name: "CsFormDialog.submitted(values)", kind: "信号", desc: "用户点击『确认保存』时触发，参数 values 为按 key 汇总的键值对对象" },
        { name: "ColorDialog / FontDialog / FileDialog", kind: "QtQuick.Dialogs", desc: "系统原生选色、选字体与文件选择对话框，与自定义弹窗无缝配合" }
    ]

    // 当前收货地址卡片动态数据
    property string receiverName: "王小明"
    property string receiverPhone: "13800138000"
    property string receiverAddress: "上海市浦东新区世纪大道 100 号"
    property string receiverRemark: "工作日与周末均可收件，放小区丰巢快递柜即可"
    property string addressTag: "默认住宅"
    property color cardThemeColor: "#2563eb"
    property string cardFontFamily: "Microsoft YaHei"
    property int cardTitlePixelSize: 16
    property string attachedFileName: "尚未选择附件（可点击右侧 FileDialog 选择）"

    function resetAddressCard() {
        receiverName = "王小明"
        receiverPhone = "13800138000"
        receiverAddress = "上海市浦东新区世纪大道 100 号"
        receiverRemark = "工作日与周末均可收件，放小区丰巢快递柜即可"
        addressTag = "默认住宅"
        cardThemeColor = "#2563eb"
        cardFontFamily = "Microsoft YaHei"
        cardTitlePixelSize = 16
        attachedFileName = "尚未选择附件（可点击右侧 FileDialog 选择）"
    }

    Item {
        anchors.fill: parent

        // 悬浮在演示区顶部的可复用 CsToast 控件
        CsToast {
            id: toastBar
            onShown: (msg, lvl) => {
                page.lastEvent = "CsToast.show(\"" + msg + "\", \"" + lvl + "\")"
            }
        }

        ColumnLayout {
            anchors.fill: parent
            spacing: 12

            // ---------------- ① 顶部轻提示交互栏 ----------------
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 54
                radius: 8
                color: "#f8fafc"
                border.color: "#e2e8f0"

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 14
                    anchors.rightMargin: 14
                    spacing: 8

                    Text {
                        text: "① 顶部轻提示："
                        font.pixelSize: 13
                        font.bold: true
                        color: "#0f172a"
                    }

                    TextField {
                        id: toastInput
                        Layout.fillWidth: true
                        implicitHeight: 32
                        text: "保存成功，已同步到云端！"
                        placeholderText: "输入想要弹出的轻提示文字..."
                        selectByMouse: true
                        onAccepted: toastBar.show(toastInput.text, "success")
                    }

                    Button {
                        text: "✓ 成功"
                        implicitHeight: 32
                        onClicked: toastBar.show(toastInput.text, "success")
                    }
                    Button {
                        text: "ℹ 提示"
                        implicitHeight: 32
                        onClicked: toastBar.show(toastInput.text, "info")
                    }
                    Button {
                        text: "⚠ 警告"
                        implicitHeight: 32
                        onClicked: toastBar.show(toastInput.text, "warning")
                    }
                    Button {
                        text: "✕ 错误"
                        implicitHeight: 32
                        onClicked: toastBar.show(toastInput.text, "error")
                    }
                }
            }

            // ---------------- ② & ③ 下半区：左《默认收货地址卡片》 + 右《原生系统对话框面板》 ----------------
            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 14

                // 左侧：默认收货地址卡片（支持表单弹窗编辑 + 右键菜单 + 主题边框变色）
                Rectangle {
                    id: addressCard
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: 12
                    color: "#ffffff"
                    border.color: page.cardThemeColor
                    border.width: 2

                    // 右键点击触发上下文菜单
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.RightButton
                        onClicked: (mouse) => {
                            cardContextMenu.popup()
                            page.lastEvent = "已在收货地址卡片上打开右键快捷菜单 (Menu)"
                        }
                    }

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 18
                        spacing: 12

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 10

                            Rectangle {
                                Layout.preferredWidth: 38
                                Layout.preferredHeight: 38
                                radius: 10
                                color: Qt.rgba(page.cardThemeColor.r, page.cardThemeColor.g, page.cardThemeColor.b, 0.14)

                                Text {
                                    anchors.centerIn: parent
                                    text: "📦"
                                    font.pixelSize: 18
                                }
                            }

                            ColumnLayout {
                                spacing: 2
                                RowLayout {
                                    spacing: 8
                                    Text {
                                        text: "默认收货地址卡片"
                                        font.family: page.cardFontFamily
                                        font.pixelSize: page.cardTitlePixelSize
                                        font.bold: true
                                        color: "#0f172a"
                                    }
                                    Rectangle {
                                        Layout.preferredHeight: 22
                                        Layout.preferredWidth: tagLabel.implicitWidth + 14
                                        radius: 5
                                        color: page.cardThemeColor
                                        Text {
                                            id: tagLabel
                                            anchors.centerIn: parent
                                            text: page.addressTag
                                            font.pixelSize: 11
                                            font.bold: true
                                            color: "#ffffff"
                                        }
                                    }
                                }
                                Text {
                                    text: "提示：点击下方按钮弹窗修改，或在卡片任意空白处点击鼠标右键呼出菜单"
                                    font.pixelSize: 12
                                    color: "#64748b"
                                }
                            }

                            Item { Layout.fillWidth: true }

                            Button {
                                text: "✎ 弹窗修改收货地址"
                                highlighted: true
                                implicitHeight: 34
                                onClicked: {
                                    editAddressDialog.openWithValues({
                                        receiver: page.receiverName,
                                        phone: page.receiverPhone,
                                        address: page.receiverAddress,
                                        remark: page.receiverRemark
                                    })
                                    page.lastEvent = "调用 CsFormDialog.openWithValues(...) 打开收货地址编辑弹窗"
                                }
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            height: 1
                            color: "#e2e8f0"
                        }

                        // 地址核心信息展示网格
                        GridLayout {
                            Layout.fillWidth: true
                            columns: 2
                            rowSpacing: 10
                            columnSpacing: 14

                            Text { text: "收 件 人："; font.pixelSize: 13; color: "#64748b" }
                            RowLayout {
                                spacing: 14
                                Text {
                                    text: page.receiverName
                                    font.family: page.cardFontFamily
                                    font.pixelSize: 15
                                    font.bold: true
                                    color: "#0f172a"
                                }
                                Text {
                                    text: "📞 " + page.receiverPhone
                                    font.pixelSize: 14
                                    font.bold: true
                                    color: page.cardThemeColor
                                }
                            }

                            Text { text: "收货地址："; font.pixelSize: 13; color: "#64748b" }
                            Text {
                                Layout.fillWidth: true
                                text: page.receiverAddress
                                font.family: page.cardFontFamily
                                font.pixelSize: 14
                                color: "#1e293b"
                                wrapMode: Text.Wrap
                            }

                            Text { text: "配送备注："; font.pixelSize: 13; color: "#64748b" }
                            Text {
                                Layout.fillWidth: true
                                text: page.receiverRemark
                                font.pixelSize: 13
                                color: "#475569"
                                elide: Text.ElideRight
                            }

                            Text { text: "关联附件："; font.pixelSize: 13; color: "#64748b" }
                            Text {
                                Layout.fillWidth: true
                                text: "📎 " + page.attachedFileName
                                font.pixelSize: 12
                                color: "#0284c7"
                                elide: Text.ElideMiddle
                            }
                        }

                        Item { Layout.fillHeight: true }

                        // 卡片底部快捷按钮栏
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            Button {
                                text: "☰ 弹出右键菜单"
                                implicitHeight: 30
                                onClicked: {
                                    cardContextMenu.popup()
                                    page.lastEvent = "打开收货地址卡片快捷菜单"
                                }
                            }

                            Button {
                                text: "📋 复制收货信息"
                                implicitHeight: 30
                                onClicked: {
                                    const info = page.receiverName + " " + page.receiverPhone + " " + page.receiverAddress
                                    page.copyText(info)
                                    toastBar.show("已复制收货地址：" + page.receiverName, "success")
                                }
                            }

                            Item { Layout.fillWidth: true }

                            Text {
                                text: "当前边框色：" + String(page.cardThemeColor)
                                font.family: "Consolas"
                                font.pixelSize: 12
                                color: "#64748b"
                            }
                        }
                    }
                }

                // 右侧：原生系统对话框 & 快捷主题色面板
                Rectangle {
                    Layout.preferredWidth: 310
                    Layout.fillHeight: true
                    radius: 12
                    color: "#f8fafc"
                    border.color: "#e2e8f0"

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 16
                        spacing: 10

                        Text {
                            text: "③ 原生系统对话框联动体验"
                            font.pixelSize: 14
                            font.bold: true
                            color: "#0f172a"
                        }

                        Text {
                            Layout.fillWidth: true
                            text: "调用 QtQuick.Dialogs 系统级对话框，选完结果直接作用在左侧收货地址卡片上："
                            font.pixelSize: 12
                            color: "#64748b"
                            wrapMode: Text.Wrap
                        }

                        Button {
                            Layout.fillWidth: true
                            implicitHeight: 36
                            text: "🎨 ColorDialog 选卡片主题边框色"
                            onClicked: {
                                nativeColorDlg.selectedColor = page.cardThemeColor
                                nativeColorDlg.open()
                                page.lastEvent = "已打开系统原生 ColorDialog 调色板"
                            }
                        }

                        // 快捷边框主题色圆点（无需弹窗也可一键预览）
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 6
                            Text { text: "快捷色："; font.pixelSize: 12; color: "#64748b" }
                            Repeater {
                                model: ["#2563eb", "#16a34a", "#ea580c", "#7c3aed", "#db2777", "#0d9488"]
                                delegate: Rectangle {
                                    required property string modelData
                                    width: 24
                                    height: 24
                                    radius: 12
                                    color: modelData
                                    border.color: String(page.cardThemeColor) === modelData ? "#0f172a" : "#ffffff"
                                    border.width: 2

                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            page.cardThemeColor = parent.modelData
                                            toastBar.show("卡片边框主题色已切换为 " + parent.modelData, "info")
                                            page.lastEvent = "卡片主题边框色已更新为 " + parent.modelData
                                        }
                                    }
                                }
                            }
                        }

                        Button {
                            Layout.fillWidth: true
                            implicitHeight: 36
                            text: "🔤 FontDialog 修改卡片标题字体"
                            onClicked: {
                                nativeFontDlg.open()
                                page.lastEvent = "已打开系统原生 FontDialog 字体选择框"
                            }
                        }

                        Button {
                            Layout.fillWidth: true
                            implicitHeight: 36
                            text: "📎 FileDialog 选择门禁图/配送附件"
                            onClicked: {
                                nativeFileDlg.open()
                                page.lastEvent = "已打开系统原生 FileDialog 文件选择框"
                            }
                        }

                        Item { Layout.fillHeight: true }

                        Button {
                            Layout.fillWidth: true
                            implicitHeight: 32
                            text: "↺ 恢复初始卡片数据"
                            onClicked: {
                                page.resetAddressCard()
                                toastBar.show("已恢复默认收货地址卡片数据", "info")
                                page.lastEvent = "已重置收货地址卡片与边框配色"
                            }
                        }
                    }
                }
            }
        }
    }

    // ---------------- 可复用表单录入弹窗实例 ----------------
    CsFormDialog {
        id: editAddressDialog
        dialogTitle: "修改默认收货地址"
        accentColor: page.cardThemeColor
        fields: [
            { key: "receiver", label: "收件人姓名", placeholder: "请输入收件人姓名" },
            { key: "phone",    label: "联系电话",   placeholder: "请输入 11 位手机号码" },
            { key: "address",  label: "详细收货地址", placeholder: "请输入省市区与街道门牌号" },
            { key: "remark",   label: "配送备注",   placeholder: "例如：放丰巢快递柜 / 周末送货" }
        ]
        onSubmitted: (values) => {
            if (values.receiver && values.receiver.trim() !== "")
                page.receiverName = values.receiver.trim()
            if (values.phone && values.phone.trim() !== "")
                page.receiverPhone = values.phone.trim()
            if (values.address && values.address.trim() !== "")
                page.receiverAddress = values.address.trim()
            page.receiverRemark = values.remark !== undefined ? values.remark : ""

            toastBar.show("收货地址已更新！收件人：" + page.receiverName, "success")
            page.lastEvent = "信号 CsFormDialog.submitted -> " + JSON.stringify(values)
        }
        onCanceled: {
            page.lastEvent = "已取消修改收货地址弹窗"
        }
    }

    // ---------------- 右键快捷菜单 ----------------
    Menu {
        id: cardContextMenu

        MenuItem {
            text: "✎ 弹窗编辑收货地址..."
            onTriggered: editAddressDialog.openWithValues({
                receiver: page.receiverName,
                phone: page.receiverPhone,
                address: page.receiverAddress,
                remark: page.receiverRemark
            })
        }
        MenuItem {
            text: "🏷 切换标签（住宅 / 公司 / 父母家）"
            onTriggered: {
                const tags = ["默认住宅", "公司前台", "父母家中"]
                const nextIdx = (tags.indexOf(page.addressTag) + 1) % tags.length
                page.addressTag = tags[nextIdx]
                toastBar.show("地址标签已切换为『" + page.addressTag + "』", "info")
                page.lastEvent = "右键菜单切换地址标签为：" + page.addressTag
            }
        }
        MenuItem {
            text: "📋 复制完整收货人信息"
            onTriggered: {
                page.copyText(page.receiverName + " " + page.receiverPhone + " " + page.receiverAddress)
                toastBar.show("完整地址已复制到剪贴板！", "success")
            }
        }
        MenuSeparator {}
        MenuItem {
            text: "↺ 恢复默认示例地址"
            onTriggered: {
                page.resetAddressCard()
                toastBar.show("已恢复初始收货地址", "warning")
            }
        }
    }

    // ---------------- 原生系统对话框 ----------------
    ColorDialog {
        id: nativeColorDlg
        title: "选择收货地址卡片的主题边框色"
        onAccepted: {
            page.cardThemeColor = selectedColor
            toastBar.show("已应用新卡片主题色：" + selectedColor, "success")
            page.lastEvent = "ColorDialog.accepted -> selectedColor = " + selectedColor
        }
    }

    FontDialog {
        id: nativeFontDlg
        title: "选择收货地址卡片标题字体"
        onAccepted: {
            page.cardFontFamily = selectedFont.family
            if (selectedFont.pointSize > 8)
                page.cardTitlePixelSize = Math.max(13, Math.min(24, Math.round(selectedFont.pointSize * 1.25)))
            toastBar.show("卡片字体已更新为：" + selectedFont.family, "success")
            page.lastEvent = "FontDialog.accepted -> family = " + selectedFont.family
        }
    }

    FileDialog {
        id: nativeFileDlg
        title: "选择配送说明或门禁图片附件"
        nameFilters: ["常见文件 (*.png *.jpg *.jpeg *.pdf *.txt *.docx)", "所有文件 (*)"]
        onAccepted: {
            const pathStr = String(selectedFile)
            const parts = pathStr.split("/")
            page.attachedFileName = decodeURIComponent(parts[parts.length - 1] || pathStr)
            toastBar.show("已关联附件：" + page.attachedFileName, "success")
            page.lastEvent = "FileDialog.accepted -> " + page.attachedFileName
        }
    }
}
