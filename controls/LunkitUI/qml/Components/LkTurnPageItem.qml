import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import LunkitUI.Controls
import LunkitUI

Item {
    id: root
    height: 32
    implicitWidth: 460
    implicitHeight: 32

    signal sig_pageCountChange(var count)
    signal sig_jumpPage(var page)
    signal sig_nextBtnClick()
    signal sig_lastBtnClick()


    property int curentPage: 1
    property int tatalPage: 10
    property int pageCount: 15

    property alias maxRowCountComboBoxItem: maxRowCountComboBox

    RowLayout{
        anchors.fill: parent
        spacing: 8
        Item {
            Layout.fillHeight: true
            Layout.fillWidth: true
        }

        LkToolBtn{
            objectName: "LkTurnPageItem_lastBtn"
            Layout.preferredHeight: 30
            Layout.preferredWidth: 30
            Layout.alignment: Qt.AlignVCenter
            radius:4
            iconUrl: "qrc:/LunkitUI/assets/icons/lastIcon.svg"
            enabled: root.curentPage > 1?true:false

            textColor: CustStyle.colorSecondaryFontBtn
            textColorHovered: CustStyle.colorSecondaryFontHoveredBtn
            textColorPress: CustStyle.colorSecondaryFontPressedBtn
            textColorDisabled: CustStyle.colorSecondaryFontDisabledBtn

            iconColor: textColor
            iconColorHovered:textColorHovered
            iconColorPress:textColorPress
            iconColorChecked: textColorChecked
            iconColorDisabled:textColorDisabled

            bgColorNormal:"transparent"
            bgColorHovered:"transparent"
            bgColorChecked: "transparent"
            bgColorPress: "transparent"
            bgColorDisabled:CustStyle.colorSecondaryBackgroundDisabledBtn

            borderColor:CustStyle.colorSecondaryBorderBtn
            borderColorHovered: CustStyle.colorSecondaryBorderHoveredBtn
            borderColorChecked: CustStyle.colorSecondaryBorderPressedBtn
            borderColorPress: CustStyle.colorSecondaryBorderPressedBtn
            borderColorDisabled:CustStyle.colorSecondaryBorderDisabledBtn

            onClicked: {
                sig_lastBtnClick()
                curentPage--
            }
        }

        LkTextEdit{
            id: currentLabel
            text: root.curentPage
            Layout.preferredHeight: 30
            Layout.preferredWidth: 60
            Layout.alignment: Qt.AlignVCenter
            placeholderText: ""
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: Text.AlignHCenter
            validator: RegularExpressionValidator { regularExpression: /^[0-9]{0,}$/}

            onTextEdited: {
                if (Number(text) > root.tatalPage) {
                    root.curentPage = root.tatalPage
                } else if (Number(text) <= 0) {
                    root.curentPage = 1;
                } else {
                    root.curentPage = Number(text)
                }
                // text = root.curentPage
                sig_jumpPage(root.curentPage);
            }
        }

        Label{
            Layout.preferredHeight: 30
            Layout.preferredWidth: 8
            Layout.alignment: Qt.AlignVCenter
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: Text.AlignHCenter
            text: "/"
            font.pixelSize: CustStyle.fontSizeMid
            color: "#BBBDBF"
        }

        Label{
            id: totleLabel
            Layout.preferredHeight: 30
            Layout.preferredWidth: 30
            Layout.alignment: Qt.AlignVCenter
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: Text.AlignHCenter
            font.pixelSize: CustStyle.fontSizeMid
            color: "#3A4450"
            text: root.tatalPage
        }

        LkToolBtn{
            objectName: "LkTurnPageItem_nextBtn"
            Layout.preferredHeight: 30
            Layout.preferredWidth: 30
            Layout.alignment: Qt.AlignVCenter
            radius:4
            iconUrl: "qrc:/LunkitUI/assets/icons/nextIcon.svg"
            enabled: root.curentPage >= root.tatalPage ? false: true
            onEnabledChanged: {
                // console.log("onEnabledChanged ",root.curentPage,root.tatalPage)
            }

            textColor: CustStyle.colorSecondaryFontBtn
            textColorHovered: CustStyle.colorSecondaryFontHoveredBtn
            textColorPress: CustStyle.colorSecondaryFontPressedBtn
            textColorDisabled: CustStyle.colorSecondaryFontDisabledBtn

            iconColor: textColor
            iconColorHovered:textColorHovered
            iconColorPress:textColorPress
            iconColorChecked: textColorChecked
            iconColorDisabled:textColorDisabled

            bgColorNormal:"transparent"
            bgColorHovered:"transparent"
            bgColorChecked: "transparent"
            bgColorPress: "transparent"
            bgColorDisabled:CustStyle.colorSecondaryBackgroundDisabledBtn

            borderColor:CustStyle.colorSecondaryBorderBtn
            borderColorHovered: CustStyle.colorSecondaryBorderHoveredBtn
            borderColorChecked: CustStyle.colorSecondaryBorderPressedBtn
            borderColorPress: CustStyle.colorSecondaryBorderPressedBtn
            borderColorDisabled:CustStyle.colorSecondaryBorderDisabledBtn

            onClicked: {
                sig_nextBtnClick()
                curentPage++
            }
        }
        LkComboBox{
            id: maxRowCountComboBox
            Layout.preferredHeight: 30
            Layout.preferredWidth: 80
            Layout.alignment: Qt.AlignVCenter
            model:[qsTr("15"),qsTr("30"),qsTr("50")]
            displayText:  currentText+"/页"
            onCurrentTextChanged: {
                pageCount = currentText
                sig_pageCountChange(currentText)
                curentPage = 1
            }
        }
    }
}
