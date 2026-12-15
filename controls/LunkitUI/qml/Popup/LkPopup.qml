import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Qt5Compat.GraphicalEffects
import LunkitUI.Controls
import LunkitUI
Popup {
    id: control
    property string titleIconUrl: "qrc:/LunkitUI/assets/icons/popupIcon.png"
    property string title: ""
    // 可选的两级附加标题只用于展示，留空时不占用主标题右侧空间。
    property string subtitle: ""
    property string tertiaryTitle: ""
    property int titleFontPixelSize: CustStyle.fontSizeBig
    property string titleTextColor: CustStyle.textColorTitle
    property int titleFontWeight: 400
    property string toolTipString: ""
    property bool closeBtnShow: true
    property int bottomAreaPreferredHeight: 56
    property alias contentAreaItem: contentArea
    property Item contentBar: Rectangle {

    }
    property Item bottomBar: Rectangle {
        id: bottomContent
        RowLayout {
            anchors.fill: parent
            anchors.rightMargin: 24
            spacing: 10
            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true
            }

            LkSecondBtn {
                objectName: "LkPopup_confirmedBtn"
                text: qsTranslate("QObject", "确定")
                // display: Button.TextOnly
                leftPadding: 0
                rightPadding: 0
                Layout.preferredWidth: 61
                Layout.preferredHeight: 32
                radius: 4
                spacing: 0
                onClicked: {
                    control.confirmed()
                }
            }

            LkSecondBtn {
                objectName: "LkPopup_canceledBtn"
                text: qsTranslate("QObject", "取消")
                leftPadding: 0
                rightPadding: 0
                Layout.preferredWidth: 61
                Layout.preferredHeight: 32
                radius: 4
                onClicked: {
                    control.canceled()
                }
            }

            LkPrimaryBtn {
                objectName: "LkPopup_appliedBtn"
                text: qsTranslate("QObject", "应用")
                leftPadding: 0
                rightPadding: 0
                Layout.preferredWidth: 61
                Layout.preferredHeight: 32
                radius: 4
                onClicked: {
                    control.applied()
                }
            }
        }

    }

    // 点击确定
    signal confirmed()
    // 点击取消
    signal canceled()
    // 点击应用
    signal applied()

    focus: true
    modal: true
    // 居中显示
    // anchors.centerIn: Overlay.overlay
    parent: Overlay.overlay
    x: Math.round((parent.width - width) / 2)
    y: Math.round((parent.height - height) / 2)
    width: 572
    height: 210
    // visible: true
    padding: 0
    closePolicy: Popup.NoAutoClose

    contentItem: ColumnLayout {
        spacing: 1

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 50

            Image {
                id: icon
                width: 24
                height: 24
                anchors.left: parent.left
                anchors.leftMargin: 16
                anchors.verticalCenter: parent.verticalCenter
                source: control.titleIconUrl
                visible: control.titleIconUrl !== ""
                fillMode: Image.PreserveAspectFit
            }

            Text {
                id: titleText
                anchors.left: icon.visible ? icon.right : parent.left
                anchors.leftMargin: icon.visible ? 8 : 24
                anchors.verticalCenter: parent.verticalCenter
                font.pixelSize: control.titleFontPixelSize
                color: control.titleTextColor
                font.weight: control.titleFontWeight
                text: control.title
            }

            LkToolBtn{
                id: helpTipsButton
                width: 24
                height: 24
                objectName: "LkPopup_helpTipsBtn"
                anchors.left: titleText.right
                anchors.leftMargin: 6
                anchors.verticalCenter: parent.verticalCenter
                iconUrl: "qrc:/LunkitUI/assets/icons/helpTips.svg"
                bgColorHovered: "transparent"
                bgColorChecked: "transparent"
                bgColorPress: "transparent"

                visible: control.toolTipString !== ""
                LkToolTip{
                    objectName: "LkPopup_helpTips"
                    text: control.toolTipString
                    visible: parent.hovered
                }
            }

            Row {
                id: titleDetails

                anchors.left: helpTipsButton.visible ? helpTipsButton.right : titleText.right
                anchors.leftMargin: 16
                anchors.right: closeButton.left
                anchors.rightMargin: 16
                anchors.verticalCenter: parent.verticalCenter
                spacing: 12
                visible: control.subtitle !== "" || control.tertiaryTitle !== ""

                Text {
                    id: subtitleText

                    width: Math.max(0, Math.min(implicitWidth,
                        tertiaryTitleText.visible ? titleDetails.width * 0.55 : titleDetails.width))
                    visible: control.subtitle !== ""
                    text: control.subtitle
                    textFormat: Text.PlainText
                    font.pixelSize: 14
                    color: "#607087"
                    elide: Text.ElideRight
                    anchors.verticalCenter: parent.verticalCenter

                    ToolTip.visible: subtitleHover.hovered && truncated
                    ToolTip.text: control.subtitle
                    HoverHandler { id: subtitleHover }
                }

                Text {
                    id: tertiaryTitleText

                    width: Math.max(0, Math.min(implicitWidth, titleDetails.width
                        - (subtitleText.visible ? subtitleText.width + titleDetails.spacing : 0)))
                    visible: control.tertiaryTitle !== ""
                    text: control.tertiaryTitle
                    textFormat: Text.PlainText
                    font.pixelSize: 12
                    color: "#8A949F"
                    elide: Text.ElideRight
                    anchors.verticalCenter: parent.verticalCenter

                    ToolTip.visible: tertiaryTitleHover.hovered && truncated
                    ToolTip.text: control.tertiaryTitle
                    HoverHandler { id: tertiaryTitleHover }
                }
            }

            LkToolBtn{
                id: closeButton
                height: 16
                width: 16
                objectName: "LkPopup_closeBtn"
                anchors.verticalCenter: parent.verticalCenter
                anchors.right: parent.right
                anchors.rightMargin: 17
                iconUrl: "qrc:/LunkitUI/assets/icons/searchClose.svg"
                visible: control.closeBtnShow
                onClicked: {
                    control.canceled()
                }
            }
        }



        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Rectangle {
                id: contentArea
                anchors.fill: parent
                anchors.margins: 24

            }
        }

        Rectangle {
            id: bottomArea
            Layout.fillWidth: true
            Layout.preferredHeight: control.bottomAreaPreferredHeight


            // ui调整 去掉阴影线
            // DropShadow {
            //     anchors.fill: parent
            //     anchors.topMargin: -1
            //     horizontalOffset: 0
            //     verticalOffset: 0
            //     radius: 14
            //     samples: 15
            //     spread: 0
            //     color: "#20000000"
            //     source: control.bottomBar

            // }
        }
    }


    background: Rectangle {
        color: "#F0F0F0"
        Rectangle {
            id: shadow
            width: parent.width
            height: parent.height
            color: "#F0F0F0"
        }

        DropShadow {
            anchors.fill: parent
            horizontalOffset: 0
            verticalOffset: 0
            radius: 14
            samples: 15
            spread: 0
            color: "#40000000"
            source: shadow

        }
    }

    Component.onCompleted: {
        control.contentBar.parent = contentArea
        control.contentBar.anchors.fill = contentArea
        control.bottomBar.parent = bottomArea
        control.bottomBar.anchors.fill = bottomArea
    }
}
