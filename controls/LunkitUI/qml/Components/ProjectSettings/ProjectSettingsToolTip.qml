import QtQuick
import QtQuick.Controls
import QtQuick.Window
import LunkitUI.Controls

// 工程设置页共用提示外观，并限制长文本的宽度和换行。
LkToolTip {
    id: tip
    readonly property real maximumPopupWidth: Math.max(1, Math.min(560,
        (parent && parent.Window.window ? parent.Window.window.width : 600) - 40))

    implicitWidth: Math.min(maximumPopupWidth, tipText.implicitWidth + leftPadding + rightPadding)
    implicitHeight: tipText.implicitHeight + topPadding + bottomPadding
    margins: 20
    focus: false
    modal: false
    closePolicy: Popup.NoAutoClose

    contentItem: Text {
        id: tipText
        text: tip.text
        font: tip.font
        color: "#ffffff"
        textFormat: Text.PlainText
        wrapMode: Text.Wrap
    }
}
