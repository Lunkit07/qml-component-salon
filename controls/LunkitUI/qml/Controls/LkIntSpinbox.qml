import QtQuick
import QtQuick.Controls.Basic
import LunkitUI.Controls
import LunkitUI

SpinBox {
    id: control
    value: 50
    editable: true
    width: 200
    height: 32
    implicitWidth: 200
    implicitHeight: 32
    wheelEnabled: true

    font.pixelSize: CustStyle.fontSizeMid
    property color borderColor: "#D1D5DD"
    property string bgColor: "#FFFFFF"
    property bool in_errBorderColor: false

    property alias toolTipVisible: _toolTip.visible
    property alias toolTipText: _toolTip.text

    property int horizontalAlignmentFlag: Qt.AlignHCenter
    property int verticalAlignmentFlag: Qt.AlignVCenter

    property alias m_textInput: textInput

    readonly property int __btnWidth: Math.max(22, Math.round(control.height * 0.68))

    signal sig_increase()
    signal sig_decrease()
    signal sig_editingFinished(var text)
    signal sig_accepted(var text)
    signal sig_textEdited(var text)
    signal signalValueChanged(var text)

    leftPadding: 10
    rightPadding: __btnWidth + 6
    topPadding: 0
    bottomPadding: 0

    function __commitTextAndStep(deltaSteps) {
        var cur = control.value
        if (textInput.text.trim() !== "") {
            var parsed = Number.fromLocaleString(control.locale, textInput.text)
            if (isNaN(parsed))
                parsed = Number(textInput.text)
            if (!isNaN(parsed))
                cur = Math.round(parsed)
        }
        var step = control.stepSize > 0 ? control.stepSize : 1
        var nextVal = Math.max(control.from, Math.min(control.to, cur + deltaSteps * step))
        if (nextVal === control.value && textInput.text === control.displayText)
            return false
        control.value = nextVal
        textInput.text = Qt.binding(function() { return control.textFromValue(control.value, control.locale) })
        control.signalValueChanged(textInput.text)
        return true
    }

    onValueModified: {
        textInput.text = Qt.binding(function() { return control.textFromValue(control.value, control.locale) })
        control.signalValueChanged(textInput.text)
    }

    LkToolTip {
        id: _toolTip
        objectName: "LkIntSpinbox_ToolTip"
        text: textInput.text
        visible: control.enabled && control.hovered && _toolTip.text !== ""
    }

    textFromValue: function(value, locale) {
        return String(Math.round(Number(value)))
    }
    valueFromText: function(text, locale) {
        var num = Number.fromLocaleString(locale, text)
        if (isNaN(num))
            num = Number(text)
        if (isNaN(num))
            return control.value
        return Math.max(control.from, Math.min(control.to, Math.round(num)))
    }

    contentItem: TextInput {
        id: textInput
        z: 1
        text: control.textFromValue(control.value, control.locale)
        font: control.font
        color: control.enabled ? CustStyle.textColorTitle : CustStyle.placeholderTextColor
        selectionColor: CustStyle.colorPrimary
        selectedTextColor: CustStyle.textColorWhite
        horizontalAlignment: control.horizontalAlignmentFlag
        verticalAlignment: control.verticalAlignmentFlag
        clip: true
        readOnly: !control.editable
        validator: control.validator
        inputMethodHints: Qt.ImhFormattedNumbersOnly
        renderType: Text.QtRendering
        onAccepted: {
            var v = control.valueFromText(textInput.text, control.locale)
            control.value = v
            textInput.text = Qt.binding(function() { return control.textFromValue(control.value, control.locale) })
            control.sig_accepted(textInput.text)
            control.signalValueChanged(textInput.text)
        }
        onEditingFinished: {
            var v = control.valueFromText(textInput.text, control.locale)
            control.value = v
            textInput.text = Qt.binding(function() { return control.textFromValue(control.value, control.locale) })
            control.sig_editingFinished(textInput.text)
            control.signalValueChanged(textInput.text)
        }
        onTextEdited: {
            control.sig_textEdited(textInput.text)
        }
    }

    up.indicator: Rectangle {
        id: upBtn
        z: 3
        x: control.mirrored ? 1 : control.width - width - 1
        y: 1
        width: control.__btnWidth
        height: Math.max(8, Math.floor((control.height - 2) / 2))
        radius: 2
        color: !control.enabled ? "transparent"
             : (upArea.pressed ? "#DCEBFE" : (upArea.containsMouse ? "#F0F7FF" : "transparent"))

        Rectangle {
            anchors.left: parent.left
            height: parent.height
            width: 1
            color: bg.border.color
        }
        Rectangle {
            anchors.left: parent.left
            anchors.bottom: parent.bottom
            height: 1
            width: parent.width
            color: bg.border.color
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
            renderType: Text.QtRendering
        }

        MouseArea {
            id: upArea
            anchors.fill: parent
            enabled: control.enabled
            hoverEnabled: true
            cursorShape: control.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: {
                if (control.__commitTextAndStep(1))
                    control.sig_increase()
            }
        }
    }

    down.indicator: Rectangle {
        id: downBtn
        z: 3
        x: upBtn.x
        y: upBtn.y + upBtn.height
        width: control.__btnWidth
        height: Math.max(8, control.height - 2 - upBtn.height)
        radius: 2
        color: !control.enabled ? "transparent"
             : (downArea.pressed ? "#DCEBFE" : (downArea.containsMouse ? "#F0F7FF" : "transparent"))

        Rectangle {
            anchors.left: parent.left
            height: parent.height
            width: 1
            color: bg.border.color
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
            renderType: Text.QtRendering
        }

        MouseArea {
            id: downArea
            anchors.fill: parent
            enabled: control.enabled
            hoverEnabled: true
            cursorShape: control.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: {
                if (control.__commitTextAndStep(-1))
                    control.sig_decrease()
            }
        }
    }

    background: Rectangle {
        id: bg
        implicitWidth: 200
        implicitHeight: 32
        color: control.enabled ? control.bgColor : CustStyle.bgColorDisable
        border.color: !control.enabled ? CustStyle.borderColorDisable
                      : control.in_errBorderColor ? CustStyle.colorFail
                      : control.activeFocus ? CustStyle.colorPrimary
                      : control.hovered ? CustStyle.borderColorHovered
                      : control.borderColor
        radius: 4
    }
}
