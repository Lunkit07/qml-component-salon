import QtQuick
import QtQuick.Controls.Basic
import QtQml
import QtQuick.Layouts
import LunkitUI.Controls
import LunkitUI

LkTextEdit {
    id: control
    width: 200
    height: 32
    implicitWidth: 200
    implicitHeight: 32
    bottomInset: 0
    topInset: 0
    bottomPadding: 0
    topPadding: 0
    leftPadding: 10
    bgColorDefault: "#ffffff"

    verticalAlignment: TextInput.AlignVCenter
    horizontalAlignment: TextInput.AlignHCenter
    placeholderText: ""

    property double from: -9999999.0
    property double to: 9999999.0
    property int decimals: 6
    property double value: 0.0
    property double stepSize: {
        var span = Math.abs(control.to - control.from)
        if (span <= 2.0) return 0.05
        if (span <= 20.0) return 0.5
        return 1.0
    }
    property double realValueFromString: 0.0

    readonly property int __btnWidth: Math.max(22, Math.round(control.height * 0.68))

    property alias toolTipVisible: _toolTip.visible
    property alias toolTipText: _toolTip.text

    signal signalValueChanged(string currentText, string type)
    signal sig_increase()
    signal sig_decrease()

    text: __formatNumber(control.value)
    rightPadding: __btnWidth + 6

    function __formatNumber(num) {
        var d = Math.max(0, Math.min(10, control.decimals))
        return String(Number(Number(num).toFixed(d)))
    }

    function __stepBy(delta) {
        var cur = Number(control.text)
        if (isNaN(cur) || control.text.trim() === "")
            cur = control.value
        var d = Math.max(0, Math.min(10, control.decimals))
        var nextVal = Number(Math.max(control.from, Math.min(control.to, cur + delta)).toFixed(d))
        if (nextVal === control.value && control.text === __formatNumber(nextVal))
            return false
        control.value = nextVal
        control.realValueFromString = nextVal
        var formatted = __formatNumber(nextVal)
        control.text = formatted
        control.signalValueChanged(formatted, "doubleSpinbox")
        return true
    }

    onValueChanged: {
        var formatted = __formatNumber(control.value)
        if (!control.activeFocus && Number(control.text) !== control.value)
            control.text = formatted
    }

    LkToolTip {
        id: _toolTip
        objectName: "LkDoubleSpinbox_ToolTip"
        text: control.text
        visible: control.enabled && control.hovered && _toolTip.text !== ""
    }

    validator: DoubleValidator {
        bottom: Math.min(control.from, control.to)
        top: Math.max(control.from, control.to)
        decimals: control.decimals
        notation: DoubleValidator.StandardNotation
    }

    Keys.onUpPressed: {
        if (__stepBy(control.stepSize))
            sig_increase()
    }
    Keys.onDownPressed: {
        if (__stepBy(-control.stepSize))
            sig_decrease()
    }

    Keys.onPressed: function(event) {
        if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            event.accepted = false
            if (Number(text) > to || Number(text) < from) {
                text = __formatNumber(value)
            }
        }
    }

    onFocusChanged: {
        if (!focus) {
            if (isNaN(Number(text)) || text.trim() === "" || Number(text) > to || Number(text) < from) {
                text = __formatNumber(value)
            }
        }
    }

    onToChanged: {
        if (Number(text) > to) {
            value = to
            text = __formatNumber(value)
        }
    }

    onFromChanged: {
        if (Number(text) < from) {
            value = from
            text = __formatNumber(value)
        }
    }

    onTextChanged: {
        realValueFromString = Number(text)
    }

    onEditingFinished: {
        if (isNaN(realValueFromString))
            return
        var clamped = Math.max(from, Math.min(to, realValueFromString))
        if (clamped === value && text === __formatNumber(clamped))
            return
        value = clamped
        text = __formatNumber(clamped)
        signalValueChanged(text, "doubleSpinbox")
    }

    // Up (+)
    Rectangle {
        id: upBtn
        z: 3
        x: parent.width - width - 1
        y: 1
        width: control.__btnWidth
        height: Math.max(8, Math.floor((parent.height - 2) / 2))
        radius: 2
        color: !control.enabled ? "transparent"
             : (upArea.pressed ? "#DCEBFE" : (upArea.containsMouse ? "#F0F7FF" : "transparent"))

        Rectangle {
            anchors.left: parent.left
            height: parent.height
            width: 1
            color: control.bgBoederColor
        }
        Rectangle {
            anchors.left: parent.left
            anchors.bottom: parent.bottom
            height: 1
            width: parent.width
            color: control.bgBoederColor
        }

        Text {
            text: "+"
            anchors.fill: parent
            font.pixelSize: 13
            font.bold: true
            color: !control.enabled ? CustStyle.placeholderTextColor
                 : (upArea.pressed ? CustStyle.colorPrimaryPressed
                    : (upArea.containsMouse ? CustStyle.colorPrimary : "#6A7A8B"))
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            id: upArea
            anchors.fill: parent
            enabled: control.enabled
            hoverEnabled: true
            cursorShape: control.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: {
                var step = control.stepSize > 0 ? control.stepSize : 0.1
                if (control.__stepBy(step))
                    control.sig_increase()
            }
        }
    }

    // Down (-)
    Rectangle {
        id: downBtn
        z: 3
        x: upBtn.x
        y: upBtn.y + upBtn.height
        width: control.__btnWidth
        height: Math.max(8, parent.height - 2 - upBtn.height)
        radius: 2
        color: !control.enabled ? "transparent"
             : (downArea.pressed ? "#DCEBFE" : (downArea.containsMouse ? "#F0F7FF" : "transparent"))

        Rectangle {
            anchors.left: parent.left
            height: parent.height
            width: 1
            color: control.bgBoederColor
        }

        Text {
            text: "-"
            anchors.fill: parent
            font.pixelSize: 14
            font.bold: true
            color: !control.enabled ? CustStyle.placeholderTextColor
                 : (downArea.pressed ? CustStyle.colorPrimaryPressed
                    : (downArea.containsMouse ? CustStyle.colorPrimary : "#6A7A8B"))
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            id: downArea
            anchors.fill: parent
            enabled: control.enabled
            hoverEnabled: true
            cursorShape: control.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: {
                var step = control.stepSize > 0 ? control.stepSize : 0.1
                if (control.__stepBy(-step))
                    control.sig_decrease()
            }
        }
    }
}
