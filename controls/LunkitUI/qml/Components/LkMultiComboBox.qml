import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import QtQml
import LunkitUI
import LunkitUI.Controls

LkComboBox {
    id: _comboBox
    width: 200
    height: 32
    implicitWidth: 200
    implicitHeight: 32

    property string m_displayText: ""
    property int m_leftPadding: 12
    rightPadding: 28

    signal sig_checkedBoxClicked(var index, var checkState)
    currentIndex: 0

    delegate: ItemDelegate {
        id: delegate
        width: _comboBox.width
        height: 36

        RowLayout {
            id: contentItemLayout
            anchors.fill: parent
            anchors.leftMargin: _comboBox.m_leftPadding
            anchors.rightMargin: 12
            LkCheckBox {
                id: lkCheckBox
                Layout.fillWidth: true
                checkState: modelData.checkState
                text: modelData.name
                onToggled: {
                    sig_checkedBoxClicked(index, lkCheckBox.checkState)
                }
            }
        }

        highlighted: _comboBox.currentIndex === index
        background: Rectangle {
            implicitHeight: 36
            color: "#E6F1FE"
            visible: delegate.hovered
        }
    }

    contentItem: Text {
        text: m_displayText === "" ? placeholderText : m_displayText
        font.pixelSize: CustStyle.fontSizeMid
        color: (m_displayText === "" || !enabled) ? CustStyle.placeholderTextColor : CustStyle.textColorTitle
        verticalAlignment: Text.AlignVCenter
        horizontalAlignment: _comboBox.textHorizontalAlignment
        elide: Text.ElideRight
        renderType: Text.QtRendering
        leftPadding: _comboBox.m_leftPadding
        rightPadding: 4
    }

    background: Rectangle {
        implicitWidth: 200
        implicitHeight: 32
        color: _comboBox.enabled ? "#FFFFFF" : CustStyle.colorSecondaryBackgroundDisabledBtn
        border.color: !_comboBox.enabled ? CustStyle.colorBorderDisabledBtn
                      : ((_comboBox.popup.visible || hoverH.hovered) ? "#0176F6" : "#D1D5DD")
        border.width: 1
        radius: 4
        opacity: _comboBox.enabled ? 1 : 0.3

        HoverHandler {
            id: hoverH
        }
        LkToolTip {
            id: lkToolTip
            text: _comboBox.m_displayText
            visible: hoverH.hovered && lkToolTip.text !== ""
        }
    }
}
