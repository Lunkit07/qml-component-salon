import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import FluentUI
import SalonFluent
import "../.."

// FluThemePanel & FluIconPicker 交互演示与说明页
ControlShowcase {
    id: page
    controlName: "FluThemePanel / FluIconPicker"
    moduleUri: "SalonFluent"
    brief: "一键全局浅色/深色换肤与 8 大主题强调色切换面板 + 内置 1400+ Fluent 矢量图标搜索与代码复制器"
    demoHeight: 520
    darkMode: FluTheme.dark

    guidePoints: [
        "【上半区：一键亮暗换肤与 8 大主题色】点击『☀️ 浅色模式 / 🌙 深色模式』或点击 8 个彩色圆点色板，不仅当前面板内的按钮、开关、复选框、滑块当场变色，整个『开源 FluentUI 控件』标签页下的所有页面都会全局同步换肤！",
        "【下半区：1400+ 矢量图标极速检索】点击『搜索 / 首页 / 邮件 / 日历 / 设置 / 收藏』快捷分类按钮，或在搜索框输入英文关键字（如 Wifi、Camera、Cloud），虚拟化网格实时过滤出匹配图标。",
        "【点击即预览并自动复制枚举代码】在网格中点击任意图标，右侧立即展示 44px 高清矢量大图预览、Unicode 十六进制编码，并自动将 FluentIcons.<名称> 复制到系统剪贴板，可直接粘贴到 QML 代码中使用。"
    ]

    codeExample: `import QtQuick
import QtQuick.Layouts
import FluentUI
import SalonFluent   // 前置条件：CMake 链接 SalonFluentplugin，main.cpp 使用 QApplication + Basic 风格

ColumnLayout {
    width: 820; height: 480   // 若作为子组件铺满父容器，可改为 anchors.fill: parent
    spacing: 12

    // 1. 浅色/深色模式 + 8 大内置强调色切换面板
    FluThemePanel {
        Layout.fillWidth: true
        onThemeChanged: (isDark, primary) => {
            console.log("主题已切换 -> 深色:", isDark, "主色:", primary)
        }
    }

    // 2. 1400+ Fluent 矢量图标搜索选择器
    FluIconPicker {
        Layout.fillWidth: true
        Layout.fillHeight: true
        onIconPicked: (name, code) => {
            console.log("已选中并复制图标: FluentIcons." + name, code)
        }
    }
}`

    apiList: [
        { name: "FluThemePanel.setDarkMode(bool)", kind: "方法", desc: "一键切换 FluentUI 全局浅色模式 (false) 或深色模式 (true)" },
        { name: "FluThemePanel.themeChanged", kind: "信号", desc: "切换亮暗模式或主题强调色后触发 themeChanged(bool isDark, color primary)" },
        { name: "FluIconPicker.selectedIconName", kind: "属性 (string)", desc: "当前选中的 FluentIcons 枚举名称（默认 'Home'）" },
        { name: "FluIconPicker.selectedIconCode", kind: "属性 (int)", desc: "当前选中图标的 Unicode 整数码点，可直接赋给 FluIcon.iconSource" },
        { name: "FluIconPicker.filterKeyword", kind: "属性 (string)", desc: "搜索过滤关键字（不区分大小写）" },
        { name: "FluIconPicker.iconPicked", kind: "信号", desc: "点击选中图标并自动复制枚举名后触发 iconPicked(string name, int code)" }
    ]

    ColumnLayout {
        anchors.fill: parent
        spacing: 10

        FluThemePanel {
            id: themePanel
            Layout.fillWidth: true
            Layout.preferredHeight: 152

            onThemeChanged: (isDark, primary) => {
                page.lastEvent = "信号 themeChanged -> 当前模式：" + (isDark ? "🌙 深色模式" : "☀️ 浅色模式")
                    + "，全局强调色：" + String(primary).toUpperCase() + "（所有 Fluent 页面已同步生效）"
            }
        }

        FluIconPicker {
            id: iconPicker
            Layout.fillWidth: true
            Layout.fillHeight: true

            onIconPicked: (name, code) => {
                page.lastEvent = "信号 iconPicked -> 已选中并复制 FluentIcons." + name
                    + " (Unicode: 0x" + code.toString(16).toUpperCase() + ")"
            }
        }
    }
}
