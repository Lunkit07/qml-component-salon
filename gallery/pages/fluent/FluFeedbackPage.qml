import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import FluentUI
import SalonFluent
import "../.."

// FluFeedbackCenter 交互演示与说明页（通过 import SalonFluent 引入控件）
ControlShowcase {
    id: page
    controlName: "FluFeedbackCenter"
    moduleUri: "SalonFluent"
    brief: "基于 FluentUI 封装的消息弹窗与分步引导控件：含顶部 InfoBar、模态对话框、侧滑抽屉面板、聚光灯引导、角标与四态容器"
    demoHeight: 495
    darkMode: FluTheme.dark

    guidePoints: [
        "【自定义文字弹出顶部消息条】在最上方输入框修改任意提示语（默认『恭喜，您的订单已支付成功！』），点击成功/信息/警告/错误按钮即可在窗口顶部弹出悬浮 FluInfoBar。",
        "【确认对话框、右侧购物车抽屉 & 聚光灯新手引导】点击对应按钮可体验三按钮确认弹窗、从窗口右侧丝滑拉出『我的购物车抽屉』，或点击『✨ 启动 3 步新手功能引导』体验聚光灯高亮挖孔指引。",
        "【微信式未读角标 & 页面四态一键切换】点『新消息 +1 / 清空未读』实时控制图标右上角数字小红点（超过 99 自动显示 99+）；底部可一键切换正常内容 / 加载转圈 / 空数据 / 断网重试四种状态。"
    ]

    codeExample: `import QtQuick
import FluentUI
import SalonFluent   // 前置条件：CMake 链接 SalonFluentplugin，main.cpp 使用 QApplication + Basic 风格（外层窗口建议用 ApplicationWindow）

FluFeedbackCenter {
    id: feedback
    width: 820; height: 430   // 若作为子组件铺满父容器，可改为 anchors.fill: parent
    toastMessage: "恭喜，您的订单已支付成功！"
    unreadCount: 5

    // 1. 主动弹出顶部消息条：feedback.showToast("success", "保存成功！")
    // 2. 打开右侧购物车滑出抽屉：feedback.openCartSheet()
    // 3. 启动 3 步聚光灯新手引导：feedback.startBeginnerTour()
    // 4. 切换页面状态：feedback.setStatusView(FluStatusLayoutType.Loading)
}`

    apiList: [
        { name: "toastMessage", kind: "属性 (string)", desc: "点击成功/信息/警告/错误按钮时默认弹出的顶部 FluInfoBar 提示文字" },
        { name: "unreadCount / badgeAsDot", kind: "属性 (int/bool)", desc: "右上角 FluBadge 未读消息数量（为 0 自动隐藏）及是否显示为纯圆点" },
        { name: "pageStatusMode", kind: "属性 (enum)", desc: "FluStatusLayout 当前状态：Success / Loading / Empty / Error" },
        { name: "showToast(level, customText)", kind: "方法", desc: "弹出顶部提示条，level 支持 'success' | 'info' | 'warning' | 'error'" },
        { name: "openConfirmDialog() / openCartSheet()", kind: "方法", desc: "打开模态确认对话框 / 从右侧滑出购物车抽屉（FluSheetType.Right）" },
        { name: "startBeginnerTour()", kind: "方法", desc: "启动 3 步聚光灯挖孔高亮新手功能引导（FluTour）" },
        { name: "addUnread(delta) / clearUnread()", kind: "方法", desc: "增加未读消息角标数字 / 一键清零隐藏小红点" },
        { name: "infoBarTriggered / dialogResult", kind: "信号", desc: "弹出消息条或用户点击确认弹窗的按钮时触发" }
    ]

    ColumnLayout {
        anchors.fill: parent
        spacing: 10

        // ---------------- 1. 顶部操作栏：自定义提示文案 + 快捷一键弹出 ----------------
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            FluText {
                text: "自定义提示文字："
                font.bold: true
                font.pixelSize: 13
            }

            FluTextBox {
                id: toastInput
                Layout.fillWidth: true
                placeholderText: "输入要弹出的提示文字…"
                text: "恭喜，您的订单已支付成功！"
                cleanEnabled: true
            }

            FluFilledButton {
                text: "立即弹出顶部提示"
                onClicked: feedbackCenter.showToast("success", toastInput.text)
            }

            FluButton {
                text: "打开购物车抽屉"
                onClicked: feedbackCenter.openCartSheet()
            }
        }

        // ---------------- 2. 真正通过 import SalonFluent 实例化的 FluFeedbackCenter 组件 ----------------
        FluFeedbackCenter {
            id: feedbackCenter
            Layout.fillWidth: true
            Layout.fillHeight: true
            toastMessage: toastInput.text !== "" ? toastInput.text : "恭喜，您的订单已支付成功！"

            onInfoBarTriggered: (level, txt) => {
                page.lastEvent = "信号 infoBarTriggered -> 已弹出 [" + level.toUpperCase() + "] 顶部消息条：\"" + txt + "\""
            }
            onDialogResult: (actionName) => {
                page.lastEvent = "信号 dialogResult -> 用户在确认对话框中点击了【" + actionName + "】"
            }
            onCartOpened: () => {
                page.lastEvent = "信号 cartOpened -> 已从窗口右侧滑出『我的购物车抽屉』(FluSheetType.Right)"
            }
            onCartCheckout: (cnt, total) => {
                page.lastEvent = "✅ 信号 cartCheckout -> 已结算购物车 " + cnt + " 款商品，实付合计 ¥" + total
            }
            onTourStarted: () => {
                page.lastEvent = "✨ 信号 tourStarted -> 已启动 3 步聚光灯新手功能引导 (FluTour)"
            }
            onUnreadChanged: (cnt) => {
                page.lastEvent = "信号 unreadChanged -> 未读消息角标数字更新为：" + cnt + (cnt === 0 ? "（已自动隐藏小红点）" : " 条")
            }
            onStatusModeSwitched: (modeName) => {
                page.lastEvent = "信号 statusModeSwitched -> 页面状态容器已切换为【" + modeName + "】"
            }
        }
    }
}
