import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import FluentUI
import SalonFluent
import "../.."

// FluActionButtons 交互演示与说明页（通过 import SalonFluent 引入控件）
ControlShowcase {
    id: page
    controlName: "FluActionButtons"
    moduleUri: "SalonFluent"
    brief: "基于 FluentUI 封装的现代交互按钮全家桶：支持动态文案、异步转圈保存、进度填充下载、下拉导出菜单与三态全选"
    demoHeight: 440
    darkMode: FluTheme.dark

    guidePoints: [
        "【实时改按钮文字 & 禁用态】在顶部输入框直接修改文字，下方主按钮文案立即同步变化；拨动『全局禁用态』开关可一键测试所有按钮的禁用视觉效果。",
        "【异步保存与进度下载】点击『保存个人设置』会自动触发 1.5 秒旋转加载圆环并锁定防连点；点击『下载电子发票 PDF』底部进度条从 0% 平滑推进到 100% 后自动变色填满。",
        "【下拉菜单与三态全选】点击下拉按钮可选择导出为 Word / Excel / PDF；点击『全选通知方式』复选框可在全选、半选横杠（部分勾选）与全不选三种状态间自动联动。"
    ]

    codeExample: `import QtQuick
import SalonFluent   // 前置条件：CMake 链接 SalonFluentplugin，main.cpp 使用 QApplication + Basic 风格

FluActionButtons {
    id: actionBar
    width: 680
    primaryText: "提交报销单"
    disabled: false

    onPrimaryClicked: (txt) => console.log("点击主按钮：", txt)
    onAsyncSaveFinished: () => console.log("1.5s 异步保存完成！")
    onDownloadFinished: () => console.log("电子发票 PDF 下载 100% 完成！")
    onExportSelected: (fmt) => console.log("选择导出格式：", fmt)
    onChannelsChanged: (list) => console.log("已选通知方式：", list.join(", "))
}`

    apiList: [
        { name: "primaryText", kind: "属性 (string)", desc: "主强调按钮（FluFilledButton）显示的文字，支持双向动态绑定" },
        { name: "disabled", kind: "属性 (bool)", desc: "一键控制面板内所有按钮、开关、复选框与单选框的禁用状态" },
        { name: "loading", kind: "属性 (bool)", desc: "异步保存按钮（FluLoadingButton）是否处于转圈加载中" },
        { name: "downloadProgress", kind: "属性 (real)", desc: "进度按钮（FluProgressButton）当前进度值，范围 0.0 ~ 1.0" },
        { name: "switchChecked", kind: "属性 (bool)", desc: "Fluent 滑动开关（FluToggleSwitch）当前开关状态" },
        { name: "checkedChannels", kind: "属性 (array)", desc: "当前已勾选的通知方式列表，与三态全选框实时联动" },
        { name: "startAsyncSave() / startDownload()", kind: "方法", desc: "代码主动触发 1.5s 异步加载流程 / 触发 0%~100% 下载动画" },
        { name: "primaryClicked / exportSelected", kind: "信号", desc: "点击主按钮或从下拉菜单选择 Word / Excel / PDF 时触发" },
        { name: "asyncSaveFinished / downloadFinished", kind: "信号", desc: "异步保存结束或进度按钮推进至 100% 时自动发出完成通知" }
    ]

    ColumnLayout {
        anchors.fill: parent
        spacing: 10

        // ---------------- 1. 顶部实时配置栏：改主按钮文案 + 切换全局禁用 + 快捷触发 ----------------
        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            FluText {
                text: "主按钮文字："
                font.bold: true
                font.pixelSize: 13
            }

            FluTextBox {
                id: primaryTextInput
                Layout.preferredWidth: 180
                placeholderText: "输入主按钮文字"
                text: "立即提交申请"
                onTextChanged: page.lastEvent = "已将 primaryText 实时修改为『" + text + "』"
            }

            FluButton {
                text: "主动触发保存(1.5s)"
                disabled: disableSwitch.checked || actionPanel.loading
                onClicked: actionPanel.startAsyncSave()
            }

            FluButton {
                text: "主动触发发票下载"
                disabled: disableSwitch.checked
                onClicked: actionPanel.startDownload()
            }

            Item { Layout.fillWidth: true }

            FluToggleSwitch {
                id: disableSwitch
                checked: false
                text: "全局禁用态 (disabled)"
                onClicked: page.lastEvent = "属性 disabled 切换为 " + checked + (checked ? "（所有按钮已锁定禁用）" : "（所有按钮已恢复可用）")
            }
        }

        // ---------------- 2. 真正通过 import SalonFluent 实例化的 FluActionButtons 组件 ----------------
        FluActionButtons {
            id: actionPanel
            Layout.fillWidth: true
            Layout.fillHeight: true
            primaryText: primaryTextInput.text !== "" ? primaryTextInput.text : "未命名按钮"
            disabled: disableSwitch.checked

            onPrimaryClicked: (txt) => page.lastEvent = "信号 primaryClicked -> 点击了主按钮【" + txt + "】"
            onSecondaryClicked: () => page.lastEvent = "信号 secondaryClicked -> 点击了次要按钮【保存草稿】"
            onAsyncSaveStarted: () => page.lastEvent = "信号 asyncSaveStarted -> 开始保存个人设置（转圈加载 1.5 秒）…"
            onAsyncSaveFinished: () => page.lastEvent = "✅ 信号 asyncSaveFinished -> 个人设置已保存成功！"
            onDownloadStarted: () => page.lastEvent = "信号 downloadStarted -> 正在下载电子发票 PDF（0% -> 100%）…"
            onDownloadFinished: () => page.lastEvent = "✅ 信号 downloadFinished -> 电子发票 PDF 下载达 100%，按钮已自动填满高亮！"
            onExportSelected: (fmt) => page.lastEvent = "信号 exportSelected -> 从下拉菜单选择了导出格式【" + fmt + "】"
            onSwitchToggled: (chk) => page.lastEvent = "信号 switchToggled -> 消息免打扰开关切换为：" + (chk ? "开启" : "关闭")
            onPinToggled: (chk) => page.lastEvent = "信号 pinToggled -> 页面置顶切换按钮状态：" + (chk ? "已置顶" : "未置顶")
            onChannelsChanged: (list) => page.lastEvent = "信号 channelsChanged -> 已勾选 " + list.length + " 项通知方式：" + (list.length > 0 ? list.join("、") : "无")
            onPriorityChanged: (name) => page.lastEvent = "信号 priorityChanged -> 单选框切换紧急程度为【" + name + "】"
        }
    }
}
