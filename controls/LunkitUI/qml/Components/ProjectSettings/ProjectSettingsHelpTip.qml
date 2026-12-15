import QtQuick

// 仅响应悬停，不参与焦点和点击处理，避免改变表单的输入目标。
Item {
    id: root
    property string helpText: ""
    implicitWidth: 20
    implicitHeight: 20

    Image {
        anchors.centerIn: parent
        width: 16
        height: 16
        source: "qrc:/LunkitUI/assets/icons/help_Icon.svg"
        fillMode: Image.PreserveAspectFit
    }
    HoverHandler { id: helpHover }
    ProjectSettingsToolTip {
        text: root.helpText
        visible: root.visible && root.enabled && helpHover.hovered && text !== ""
    }
}
