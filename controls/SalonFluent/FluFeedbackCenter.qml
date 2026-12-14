import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import QtQuick.Window
import FluentUI

// ============================================================================
// FluFeedbackCenter —— 基于 FluentUI 封装的统一消息提示、弹窗抽屉、新手引导与状态页组件（模块：SalonFluent）
// 其他项目用法：import SalonFluent
//
// 特点：一站式集成顶部悬浮消息条 FluInfoBar、模态确认对话框 FluContentDialog、右侧购物车滑出抽屉 FluSheet、
//       3 步聚光灯新手功能引导 FluTour、微信式右上角未读红点 FluBadge 与四态切换容器 FluStatusLayout。
// ============================================================================
Item {
    id: feedbackRoot

    implicitWidth: 780
    implicitHeight: 420

    property string toastMessage: "恭喜，您的订单已支付成功！"
    property int unreadCount: 5
    property bool badgeAsDot: false
    property int pageStatusMode: FluStatusLayoutType.Success

    property var cartItems: [
        { name: "无线降噪蓝牙耳机", spec: "云岩白 · 官方标配", price: 399, qty: 1 },
        { name: "人体工学护腰靠垫", spec: "透气网布 · 深空灰", price: 129, qty: 1 },
        { name: "精品挂耳手冲咖啡", spec: "中深烘 20袋礼盒装", price: 68,  qty: 2 }
    ]

    signal infoBarTriggered(string level, string text)
    signal dialogResult(string actionName)
    signal cartOpened()
    signal cartCheckout(int itemCount, int totalAmount)
    signal tourStarted()
    signal unreadChanged(int count)
    signal statusModeSwitched(string modeName)

    function showToast(level, customText) {
        const msg = String(customText !== undefined ? customText : toastMessage) || "系统提示消息"
        infoBar.clearAllInfo()
        if (level === "success") {
            infoBar.showSuccess(msg, 2200)
        } else if (level === "info") {
            infoBar.showInfo(msg, 2200)
        } else if (level === "warning") {
            infoBar.showWarning(msg, 2500)
        } else if (level === "error") {
            infoBar.showError(msg, 2800)
        }
        infoBarTriggered(level, msg)
    }

    function openConfirmDialog() {
        confirmDialog.open()
    }

    function openCartSheet() {
        cartSheet.open(FluSheetType.Right)
        cartOpened()
    }

    function startBeginnerTour() {
        featureTour.open()
        tourStarted()
    }

    function addUnread(delta) {
        unreadCount = Math.max(0, unreadCount + delta)
        unreadChanged(unreadCount)
    }

    function clearUnread() {
        unreadCount = 0
        unreadChanged(0)
    }

    function setStatusView(mode) {
        pageStatusMode = mode
        if (mode === FluStatusLayoutType.Success)
            statusModeSwitched("正常内容 (Success)")
        else if (mode === FluStatusLayoutType.Loading)
            statusModeSwitched("正在加载转圈 (Loading)")
        else if (mode === FluStatusLayoutType.Empty)
            statusModeSwitched("暂无收藏数据 (Empty)")
        else if (mode === FluStatusLayoutType.Error)
            statusModeSwitched("网络断开重试 (Error)")
    }

    function _cartTotalPrice() {
        let sum = 0
        for (let i = 0; i < cartItems.length; ++i) {
            sum += (Number(cartItems[i].price) || 0) * (Number(cartItems[i].qty) || 1)
        }
        return sum
    }

    // 1. 顶部全局悬浮消息条（绑定到当前窗口 contentItem，适配标准 ApplicationWindow）
    FluInfoBar {
        id: infoBar
        root: Window.contentItem ? Window.contentItem : feedbackRoot
        layoutY: 56
    }

    // 2. 模态确认对话框
    FluContentDialog {
        id: confirmDialog
        title: "确认提交并派送该订单？"
        message: "核对无误后将立即为您安排顺丰次日达发货，同时通过短信发送物流单号。您也可以选择先暂存到草稿箱。"
        neutralText: "暂存草稿"
        negativeText: "再看看"
        positiveText: "立即确认发货"
        buttonFlags: FluContentDialogType.NeutralButton | FluContentDialogType.NegativeButton | FluContentDialogType.PositiveButton
        onNeutralClicked: {
            feedbackRoot.dialogResult("暂存草稿 (Neutral)")
            feedbackRoot.showToast("info", "订单已为您暂存至草稿箱")
        }
        onNegativeClicked: {
            feedbackRoot.dialogResult("取消操作 (Negative)")
        }
        onPositiveClicked: {
            feedbackRoot.dialogResult("立即确认发货 (Positive)")
            feedbackRoot.showToast("success", "订单已确认发货，预计明天上午送达！")
        }
    }

    // 3. 右侧滑出式“我的购物车抽屉”
    FluSheet {
        id: cartSheet
        title: "🛒 我的购物车（共 " + feedbackRoot.cartItems.length + " 款好物）"
        size: 336

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 14
            spacing: 10

            Repeater {
                model: feedbackRoot.cartItems
                delegate: Rectangle {
                    required property var modelData
                    Layout.fillWidth: true
                    Layout.preferredHeight: 68
                    radius: 8
                    color: FluTheme.dark ? "#27272a" : "#ffffff"
                    border.color: FluTheme.dark ? "#3f3f46" : "#e2e8f0"

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 10

                        Rectangle {
                            width: 42; height: 42; radius: 8
                            color: Qt.rgba(FluTheme.primaryColor.r, FluTheme.primaryColor.g, FluTheme.primaryColor.b, 0.14)
                            Text { anchors.centerIn: parent; text: "🎁"; font.pixelSize: 18 }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2
                            FluText { text: modelData.name; font.bold: true; font.pixelSize: 13; elide: Text.ElideRight; Layout.fillWidth: true }
                            FluText { text: modelData.spec + "  × " + modelData.qty; font.pixelSize: 11; color: FluTheme.dark ? "#a1a1aa" : "#64748b" }
                        }

                        FluText {
                            text: "¥" + (modelData.price * modelData.qty)
                            font.bold: true
                            font.pixelSize: 14
                            color: "#ea580c"
                        }
                    }
                }
            }

            Item { Layout.fillHeight: true }

            Rectangle { Layout.fillWidth: true; height: 1; color: FluTheme.dark ? "#3f3f46" : "#e2e8f0" }

            RowLayout {
                Layout.fillWidth: true
                FluText { text: "应付合计："; font.pixelSize: 13 }
                FluText {
                    text: "¥ " + feedbackRoot._cartTotalPrice() + ".00"
                    font.bold: true
                    font.pixelSize: 18
                    color: "#ea580c"
                }
                Item { Layout.fillWidth: true }
            }

            FluFilledButton {
                Layout.fillWidth: true
                implicitHeight: 36
                text: "去结算并支付 (¥" + feedbackRoot._cartTotalPrice() + ")"
                onClicked: {
                    cartSheet.visible = false
                    feedbackRoot.cartCheckout(feedbackRoot.cartItems.length, feedbackRoot._cartTotalPrice())
                    feedbackRoot.showToast("success", "购物车结算成功，共支付 ¥" + feedbackRoot._cartTotalPrice() + "！")
                }
            }
        }
    }

    // 4. 3 步聚光灯高亮新手引导
    FluTour {
        id: featureTour
        targetMargins: 6
        targetRadius: 8
        previousText: "← 上一步"
        nextText: "下一步 →"
        finishText: "开始体验 ✓"
        steps: [
            {
                title: "第 1 步：四种顶部悬浮消息条 (FluInfoBar)",
                description: "点击这里的成功、信息、警告或错误按钮，可在窗口顶部弹出自动消失的轻量提示条，不打断用户当前手头操作。",
                target: () => toastBtnGroup
            },
            {
                title: "第 2 步：模态对话框与右侧滑出抽屉 (Dialog & Sheet)",
                description: "重要决定使用『确认弹窗』二次核实；浏览购物车或详情则可从窗口右侧平滑拉出『购物车抽屉』。",
                target: () => popupBtnGroup
            },
            {
                title: "第 3 步：未读消息角标与页面四态切换 (Badge & StatusLayout)",
                description: "支持微信式右上角未读数字小红点，以及一行代码切换『正常数据 / 加载转圈 / 空收藏夹 / 断网重试』四种常见页面状态！",
                target: () => badgeAndStatusHeader
            }
        ]
    }

    // 模拟断网重连自动恢复定时器
    Timer {
        id: retryReloadTimer
        interval: 900
        repeat: false
        onTriggered: {
            feedbackRoot.setStatusView(FluStatusLayoutType.Success)
            feedbackRoot.showToast("success", "网络重连成功，已恢复显示您的收藏夹！")
        }
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 10

        // ---------------- 上半区：消息条 + 弹窗/抽屉/新手引导 + 微信式小红点角标 ----------------
        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            // 左卡：FluInfoBar + 对话框/购物车抽屉/新手引导
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 138
                radius: 8
                color: FluTheme.dark ? "#202024" : "#f8fafc"
                border.color: FluTheme.dark ? "#3f3f46" : "#e2e8f0"

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 10

                    RowLayout {
                        id: toastBtnGroup
                        Layout.fillWidth: true
                        spacing: 8

                        FluText {
                            text: "顶部消息条："
                            font.bold: true
                            font.pixelSize: 12
                        }
                        FluFilledButton {
                            text: "✓ 成功提示"
                            normalColor: "#16a34a"
                            onClicked: feedbackRoot.showToast("success")
                        }
                        FluButton {
                            text: "ℹ 普通信息"
                            onClicked: feedbackRoot.showToast("info")
                        }
                        FluButton {
                            text: "⚠ 警告提醒"
                            onClicked: feedbackRoot.showToast("warning")
                        }
                        FluButton {
                            text: "✕ 错误警报"
                            onClicked: feedbackRoot.showToast("error")
                        }
                        Item { Layout.fillWidth: true }
                    }

                    Rectangle { Layout.fillWidth: true; height: 1; color: FluTheme.dark ? "#3f3f46" : "#e2e8f0" }

                    RowLayout {
                        id: popupBtnGroup
                        Layout.fillWidth: true
                        spacing: 8

                        FluText {
                            text: "弹窗与引导："
                            font.bold: true
                            font.pixelSize: 12
                        }
                        FluButton {
                            text: "弹出确认对话框"
                            onClicked: feedbackRoot.openConfirmDialog()
                        }
                        FluButton {
                            text: "🛒 右侧滑出购物车抽屉"
                            onClicked: feedbackRoot.openCartSheet()
                        }
                        FluFilledButton {
                            text: "✨ 启动 3 步新手功能引导"
                            onClicked: feedbackRoot.startBeginnerTour()
                        }
                        Item { Layout.fillWidth: true }
                    }
                }
            }

            // 右卡：微信式右上角未读数字小红点 FluBadge
            Rectangle {
                Layout.preferredWidth: 275
                Layout.preferredHeight: 138
                radius: 8
                color: FluTheme.dark ? "#202024" : "#f8fafc"
                border.color: FluTheme.dark ? "#3f3f46" : "#e2e8f0"

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 10

                    FluText {
                        text: "右上角未读消息角标 (FluBadge)"
                        font.bold: true
                        font.pixelSize: 12
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 14

                        // 模拟微信消息图标容器，FluBadge 作为子元素自动吸附右上角
                        Rectangle {
                            width: 52
                            height: 52
                            radius: 12
                            color: Qt.rgba(FluTheme.primaryColor.r, FluTheme.primaryColor.g, FluTheme.primaryColor.b, 0.15)
                            border.color: Qt.rgba(FluTheme.primaryColor.r, FluTheme.primaryColor.g, FluTheme.primaryColor.b, 0.35)

                            FluIcon {
                                anchors.centerIn: parent
                                iconSource: FluentIcons.Message
                                iconSize: 22
                                iconColor: FluTheme.primaryColor
                            }

                            FluBadge {
                                position: "topRight"
                                count: feedbackRoot.unreadCount
                                isDot: feedbackRoot.badgeAsDot
                                max: 99
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 6

                            RowLayout {
                                spacing: 6
                                FluFilledButton {
                                    text: "新消息 +1"
                                    implicitHeight: 28
                                    onClicked: feedbackRoot.addUnread(1)
                                }
                                FluButton {
                                    text: "+15"
                                    implicitHeight: 28
                                    onClicked: feedbackRoot.addUnread(15)
                                }
                                FluButton {
                                    text: "清空未读"
                                    implicitHeight: 28
                                    disabled: feedbackRoot.unreadCount === 0
                                    onClicked: feedbackRoot.clearUnread()
                                }
                            }

                            FluCheckBox {
                                text: "切换为纯红点模式 (isDot)"
                                checked: feedbackRoot.badgeAsDot
                                clickListener: function () {
                                    feedbackRoot.badgeAsDot = checked
                                }
                            }
                        }
                    }
                }
            }
        }

        // ---------------- 下半区：FluStatusLayout 四种常见页面状态一键切换容器 ----------------
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: 8
            color: FluTheme.dark ? "#202024" : "#f8fafc"
            border.color: FluTheme.dark ? "#3f3f46" : "#e2e8f0"

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 10

                RowLayout {
                    id: badgeAndStatusHeader
                    Layout.fillWidth: true
                    spacing: 8

                    FluText {
                        text: "页面四态容器 (FluStatusLayout)："
                        font.bold: true
                        font.pixelSize: 12
                    }

                    FluToggleButton {
                        checked: feedbackRoot.pageStatusMode === FluStatusLayoutType.Success
                        text: "正常内容"
                        clickListener: function () { feedbackRoot.setStatusView(FluStatusLayoutType.Success) }
                    }
                    FluToggleButton {
                        checked: feedbackRoot.pageStatusMode === FluStatusLayoutType.Loading
                        text: "正在加载转圈"
                        clickListener: function () { feedbackRoot.setStatusView(FluStatusLayoutType.Loading) }
                    }
                    FluToggleButton {
                        checked: feedbackRoot.pageStatusMode === FluStatusLayoutType.Empty
                        text: "暂无收藏数据"
                        clickListener: function () { feedbackRoot.setStatusView(FluStatusLayoutType.Empty) }
                    }
                    FluToggleButton {
                        checked: feedbackRoot.pageStatusMode === FluStatusLayoutType.Error
                        text: "网络断开重试"
                        clickListener: function () { feedbackRoot.setStatusView(FluStatusLayoutType.Error) }
                    }

                    Item { Layout.fillWidth: true }
                }

                Rectangle { Layout.fillWidth: true; height: 1; color: FluTheme.dark ? "#3f3f46" : "#e2e8f0" }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: 8
                    color: FluTheme.dark ? "#18181b" : "#ffffff"
                    border.color: FluTheme.dark ? "#3f3f46" : "#e2e8f0"
                    clip: true

                    FluStatusLayout {
                        id: statusContainer
                        anchors.fill: parent
                        statusMode: feedbackRoot.pageStatusMode
                        loadingText: "正在从云端同步『我的好物收藏夹』，请稍候…"
                        emptyText: "📭 收藏夹还是空的，快去首页逛逛心仪的商品吧"
                        errorText: "⚠️ 网络连接暂时中断，无法获取收藏夹列表"
                        errorButtonText: "🔄 点击重新连接加载"
                        onErrorClicked: {
                            feedbackRoot.setStatusView(FluStatusLayoutType.Loading)
                            retryReloadTimer.restart()
                        }

                        // Success 状态下展示的日常收藏夹商品卡片
                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 14
                            spacing: 12

                            Repeater {
                                model: [
                                    { icon: "🎧", title: "头戴式降噪耳机", tag: "数码影音 · 已降价 ¥50", price: "¥ 399" },
                                    { icon: "☕", title: "云南庄园手冲咖啡豆", tag: "日常饮品 · 好评率 99%", price: "¥ 68" },
                                    { icon: "🪴", title: "桌面北欧风琴叶榕绿植", tag: "家居装饰 · 顺丰包邮", price: "¥ 89" }
                                ]
                                delegate: Rectangle {
                                    required property var modelData
                                    Layout.fillWidth: true
                                    Layout.fillHeight: true
                                    radius: 8
                                    color: FluTheme.dark ? "#27272a" : "#f8fafc"
                                    border.color: FluTheme.dark ? "#3f3f46" : "#e2e8f0"

                                    ColumnLayout {
                                        anchors.fill: parent
                                        anchors.margins: 12
                                        spacing: 6

                                        RowLayout {
                                            Layout.fillWidth: true
                                            Text { text: modelData.icon; font.pixelSize: 24 }
                                            Item { Layout.fillWidth: true }
                                            FluText { text: modelData.price; font.bold: true; font.pixelSize: 15; color: "#ea580c" }
                                        }
                                        FluText { text: modelData.title; font.bold: true; font.pixelSize: 14; elide: Text.ElideRight; Layout.fillWidth: true }
                                        FluText { text: modelData.tag; font.pixelSize: 12; color: FluTheme.dark ? "#a1a1aa" : "#64748b" }
                                        Item { Layout.fillHeight: true }
                                        FluButton {
                                            Layout.fillWidth: true
                                            implicitHeight: 28
                                            text: "查看购物车抽屉 →"
                                            onClicked: feedbackRoot.openCartSheet()
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
