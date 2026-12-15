import QtQuick
import QtQuick.Controls

// 临时阻断已打开浮层的显示和交互，保留 opened 状态及草稿；恢复时还原原有属性绑定。
// 调用页面提供可用性，本控件不查询业务服务，也不执行关闭、取消或保存。
Item {
    id: guard
    visible: false
    property var targetPopup: null
    property bool accessAllowed: true

    Binding {
        target: guard.targetPopup
        property: "enabled"
        value: false
        when: guard.targetPopup !== null && !guard.accessAllowed
        restoreMode: Binding.RestoreBindingOrValue
    }
    Binding {
        target: guard.targetPopup
        property: "opacity"
        value: 0
        when: guard.targetPopup !== null && !guard.accessAllowed
        restoreMode: Binding.RestoreBindingOrValue
    }
    Binding {
        target: guard.targetPopup
        property: "modal"
        value: false
        when: guard.targetPopup !== null && !guard.accessAllowed
        restoreMode: Binding.RestoreBindingOrValue
    }
    Binding {
        target: guard.targetPopup
        property: "dim"
        value: false
        when: guard.targetPopup !== null && !guard.accessAllowed
        restoreMode: Binding.RestoreBindingOrValue
    }
    Binding {
        target: guard.targetPopup
        property: "focus"
        value: false
        when: guard.targetPopup !== null && !guard.accessAllowed
        restoreMode: Binding.RestoreBindingOrValue
    }
    Binding {
        target: guard.targetPopup
        property: "closePolicy"
        value: Popup.NoAutoClose
        when: guard.targetPopup !== null && !guard.accessAllowed
        restoreMode: Binding.RestoreBindingOrValue
    }
    Binding {
        target: guard.targetPopup ? guard.targetPopup.contentItem : null
        property: "visible"
        value: false
        // 弹窗关闭时，内容项继承了隐藏状态，不能把它当作内容项自身的可见性保存并恢复。
        when: guard.targetPopup !== null && !guard.accessAllowed && guard.targetPopup.visible
        restoreMode: Binding.RestoreBindingOrValue
    }
}
