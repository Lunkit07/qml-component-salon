import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import FluentUI

// ============================================================================
// FluActionButtons —— 基于 FluentUI 封装的现代交互按钮组与选择面板（模块：SalonFluent）
// 其他项目用法：import SalonFluent
//
// 特点：集成主/次按钮、1.5s 异步保存加载按钮、0%~100% 进度下载按钮、下拉导出菜单按钮、
//       状态切换按钮、Fluent 滑动开关、三态全选通知复选框组与单选按钮组，所有状态与信号开箱即用。
// ============================================================================
Item {
    id: root

    property string primaryText: "立即提交申请"
    property string secondaryText: "保存草稿"
    property string saveButtonText: "保存个人设置"
    property string downloadButtonText: "下载电子发票 PDF"
    property string exportFormat: "PDF (.pdf)"

    property bool disabled: false
    property bool loading: false
    property real downloadProgress: 0.0   // 0.0 ~ 1.0
    property bool switchChecked: true
    property bool pinChecked: false

    property var channelOptions: ["邮件通知", "短信通知", "微信通知"]
    property var checkedChannels: ["邮件通知", "微信通知"]
    property int priorityIndex: 1         // 0: 普通, 1: 重要, 2: 紧急

    implicitWidth: 680
    implicitHeight: mainLayout.implicitHeight

    signal primaryClicked(string buttonText)
    signal secondaryClicked()
    signal asyncSaveStarted()
    signal asyncSaveFinished()
    signal downloadStarted()
    signal downloadFinished()
    signal exportSelected(string formatName)
    signal switchToggled(bool checked)
    signal pinToggled(bool checked)
    signal channelsChanged(var selectedList)
    signal priorityChanged(string priorityName)

    readonly property var _priorityNames: ["普通事项", "重要待办", "紧急加急"]

    function startAsyncSave() {
        if (loading || disabled)
            return
        loading = true
        asyncSaveStarted()
        saveTimer.restart()
    }

    function startDownload() {
        if (disabled)
            return
        if (downloadTimer.running)
            return
        downloadProgress = 0.0
        downloadStarted()
        downloadTimer.restart()
    }

    function resetDownload() {
        downloadTimer.stop()
        downloadProgress = 0.0
    }

    function toggleAllChannels(selectAll) {
        if (selectAll) {
            checkedChannels = channelOptions.slice()
        } else {
            checkedChannels = []
        }
        _syncMasterCheckState()
        channelsChanged(checkedChannels)
    }

    function setChannelChecked(channelName, isChecked) {
        const list = checkedChannels.filter(item => item !== channelName)
        if (isChecked) {
            const ordered = []
            for (let i = 0; i < channelOptions.length; ++i) {
                const opt = channelOptions[i]
                if (opt === channelName || list.indexOf(opt) >= 0)
                    ordered.push(opt)
            }
            checkedChannels = ordered
        } else {
            checkedChannels = list
        }
        _syncMasterCheckState()
        channelsChanged(checkedChannels)
    }

    function _syncMasterCheckState() {
        const total = channelOptions ? channelOptions.length : 0
        const count = checkedChannels ? checkedChannels.length : 0
        if (total > 0 && count >= total) {
            masterCheckBox.checkState = Qt.Checked
        } else if (count > 0) {
            masterCheckBox.checkState = Qt.PartiallyChecked
        } else {
            masterCheckBox.checkState = Qt.Unchecked
        }
        for (let i = 0; i < channelRepeater.count; ++i) {
            const box = channelRepeater.itemAt(i)
            if (box && i < total) {
                const shouldCheck = checkedChannels.indexOf(channelOptions[i]) >= 0
                if (box.checked !== shouldCheck)
                    box.checked = shouldCheck
            }
        }
    }

    onCheckedChannelsChanged: _syncMasterCheckState()
    Component.onCompleted: _syncMasterCheckState()

    Timer {
        id: saveTimer
        interval: 1500
        repeat: false
        onTriggered: {
            root.loading = false
            root.asyncSaveFinished()
        }
    }

    Timer {
        id: downloadTimer
        interval: 65
        repeat: true
        onTriggered: {
            const nextVal = Math.min(1.0, Math.round((root.downloadProgress + 0.05) * 100) / 100)
            root.downloadProgress = nextVal
            if (nextVal >= 1.0) {
                stop()
                root.downloadFinished()
            }
        }
    }

    ColumnLayout {
        id: mainLayout
        anchors.fill: parent
        spacing: 12

        // ---------------- 第一区：主按钮、次按钮、下拉导出菜单与切换按钮 ----------------
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 88
            radius: 8
            color: FluTheme.dark ? "#202024" : "#f8fafc"
            border.color: FluTheme.dark ? "#3f3f46" : "#e2e8f0"

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 8

                FluText {
                    text: "1. 核心操作按钮组（主按钮 FluFilledButton · 标准按钮 FluButton · 下拉菜单 FluDropDownButton · 切换按钮 FluToggleButton）"
                    font.pixelSize: 12
                    font.bold: true
                    color: FluTheme.dark ? "#a1a1aa" : "#64748b"
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    FluFilledButton {
                        text: root.primaryText
                        disabled: root.disabled
                        implicitHeight: 34
                        onClicked: root.primaryClicked(root.primaryText)
                    }

                    FluButton {
                        text: root.secondaryText
                        disabled: root.disabled
                        implicitHeight: 34
                        onClicked: root.secondaryClicked()
                    }

                    FluDropDownButton {
                        Layout.preferredWidth: 190
                        implicitHeight: 34
                        disabled: root.disabled
                        text: "导出文档：" + root.exportFormat

                        FluMenuItem {
                            iconDelegate: null
                            text: "导出为 Word (.docx)"
                            onClicked: {
                                root.exportFormat = "Word (.docx)"
                                root.exportSelected(root.exportFormat)
                            }
                        }
                        FluMenuItem {
                            iconDelegate: null
                            text: "导出为 Excel (.xlsx)"
                            onClicked: {
                                root.exportFormat = "Excel (.xlsx)"
                                root.exportSelected(root.exportFormat)
                            }
                        }
                        FluMenuItem {
                            iconDelegate: null
                            text: "导出为 PDF (.pdf)"
                            onClicked: {
                                root.exportFormat = "PDF (.pdf)"
                                root.exportSelected(root.exportFormat)
                            }
                        }
                    }

                    FluToggleButton {
                        implicitHeight: 34
                        disabled: root.disabled
                        checked: root.pinChecked
                        text: root.pinChecked ? "📌 已置顶该页面" : "置顶该页面"
                        clickListener: function () {
                            root.pinChecked = !root.pinChecked
                            root.pinToggled(root.pinChecked)
                        }
                    }

                    Item { Layout.fillWidth: true }
                }
            }
        }

        // ---------------- 第二区：异步转圈加载按钮 & 进度填充下载按钮 ----------------
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 94
            radius: 8
            color: FluTheme.dark ? "#202024" : "#f8fafc"
            border.color: FluTheme.dark ? "#3f3f46" : "#e2e8f0"

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 8

                FluText {
                    text: "2. 异步反馈按钮（FluLoadingButton 1.5s 转圈保存 · FluProgressButton 0%~100% 底部进度填充下载）"
                    font.pixelSize: 12
                    font.bold: true
                    color: FluTheme.dark ? "#a1a1aa" : "#64748b"
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12

                    FluLoadingButton {
                        implicitHeight: 36
                        loading: root.loading
                        disabled: root.disabled || root.loading
                        text: root.loading ? ("正在" + root.saveButtonText + "...") : root.saveButtonText
                        onClicked: root.startAsyncSave()
                    }

                    FluProgressButton {
                        Layout.preferredWidth: 235
                        implicitHeight: 36
                        disabled: root.disabled
                        progress: root.downloadProgress
                        text: {
                            if (downloadTimer.running)
                                return root.downloadButtonText + " (" + Math.round(root.downloadProgress * 100) + "%)"
                            if (root.downloadProgress >= 1.0)
                                return "✓ 发票 PDF 下载完成（点此重下）"
                            return root.downloadButtonText
                        }
                        onClicked: root.startDownload()
                    }

                    FluButton {
                        visible: root.downloadProgress > 0
                        implicitHeight: 34
                        disabled: root.disabled
                        text: "重置下载进度"
                        onClicked: root.resetDownload()
                    }

                    Item { Layout.fillWidth: true }

                    FluText {
                        text: root.loading
                              ? "⏳ 正在同步设置到云端…"
                              : (root.downloadProgress >= 1.0 ? "✅ PDF 文件已就绪" : "点击左侧按钮体验异步状态动画")
                        font.pixelSize: 12
                        color: FluTheme.primaryColor
                    }
                }
            }
        }

        // ---------------- 第三区：Fluent 开关 + 三态全选复选框 + 单选组 ----------------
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

                FluText {
                    text: "3. 开关与多选/单选组（FluToggleSwitch · 三态联动 FluCheckBox · FluRadioButtons）"
                    font.pixelSize: 12
                    font.bold: true
                    color: FluTheme.dark ? "#a1a1aa" : "#64748b"
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 16

                    FluToggleSwitch {
                        disabled: root.disabled
                        checked: root.switchChecked
                        text: root.switchChecked ? "消息免打扰：已开启" : "消息免打扰：已关闭"
                        clickListener: function () {
                            root.switchChecked = !root.switchChecked
                            root.switchToggled(root.switchChecked)
                        }
                    }

                    Rectangle { width: 1; height: 22; color: FluTheme.dark ? "#3f3f46" : "#cbd5e1" }

                    FluCheckBox {
                        id: masterCheckBox
                        disabled: root.disabled
                        text: "全选通知方式 (" + root.checkedChannels.length + "/" + root.channelOptions.length + ")"
                        nextCheckState: function () {
                            const selectAll = root.checkedChannels.length < root.channelOptions.length
                            root.toggleAllChannels(selectAll)
                            return masterCheckBox.checkState
                        }
                    }

                    Repeater {
                        id: channelRepeater
                        model: root.channelOptions
                        delegate: FluCheckBox {
                            required property string modelData
                            disabled: root.disabled
                            text: modelData
                            checked: root.checkedChannels.indexOf(modelData) >= 0
                            clickListener: function () {
                                root.setChannelChecked(modelData, checked)
                            }
                        }
                    }

                    Item { Layout.fillWidth: true }
                }

                Rectangle { Layout.fillWidth: true; height: 1; color: FluTheme.dark ? "#3f3f46" : "#e2e8f0" }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12

                    FluText {
                        text: "提醒紧急程度："
                        font.pixelSize: 13
                    }

                    FluRadioButtons {
                        orientation: Qt.Horizontal
                        spacing: 18
                        disabled: root.disabled
                        currentIndex: root.priorityIndex
                        onCurrentIndexChanged: {
                            if (currentIndex >= 0 && currentIndex < root._priorityNames.length && root.priorityIndex !== currentIndex) {
                                root.priorityIndex = currentIndex
                                root.priorityChanged(root._priorityNames[currentIndex])
                            }
                        }

                        FluRadioButton { text: "普通事项" }
                        FluRadioButton { text: "重要待办" }
                        FluRadioButton { text: "紧急加急" }
                    }

                    Item { Layout.fillWidth: true }

                    FluText {
                        text: "当前已启用渠道：" + (root.checkedChannels.length > 0 ? root.checkedChannels.join(" + ") : "无")
                        font.pixelSize: 12
                        color: FluTheme.dark ? "#a1a1aa" : "#64748b"
                    }
                }
            }
        }
    }
}
