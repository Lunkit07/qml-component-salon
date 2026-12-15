import QtQuick
import QtQuick.Controls
import LunkitUI
import LunkitUI.Controls

Rectangle {
    id :root
    color: "transparent"

    property string m_titleColor: CustStyle.textColorTitle
    property string m_titleForeground:"transparent"
    property int titleRectHeight:48

    property bool m_isExpand :false
    property string  m_titleName: "text"

    property Rectangle contentItem : Rectangle {}

    property int  contentItemTopMarge: 0

    //标题栏
    Rectangle {
        id: titleBar
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        height: titleRectHeight
        color: root.m_titleForeground
        radius: 4

        Label {
            id: titleRText
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.leftMargin: 16
            text: root.m_titleName
            font.pixelSize: 14
            color: m_titleColor
        }

        LkImageBtn{
            id:_btnExpand
            anchors.verticalCenter: parent.verticalCenter
            anchors.right: parent.right
            anchors.rightMargin: 16
            width:24
            height: 24
            iconNormal:   "qrc:/LunkitUI/assets/icons/arrow-indicator-down.svg"
            iconHovered:  "qrc:/LunkitUI/assets/icons/arrow-indicator-down.svg"
            iconChecked:  "qrc:/LunkitUI/assets/icons/arrow-indicator-down.svg"
            iconPress:    "qrc:/LunkitUI/assets/icons/arrow-indicator-down.svg"
            iconDisabled: "qrc:/LunkitUI/assets/icons/arrow-indicator-down.svg"
            onClicked: {
                root.m_isExpand = !root.m_isExpand
            }
        }

        TapHandler {
            onTapped: {
                root.m_isExpand = !root.m_isExpand
            }
        }
    }

    //内容
    Rectangle{
        id: midRect
        color: "transparent"
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: titleBar.bottom
        anchors.bottom: parent.bottom
        radius: 4
    }

    //状态切换
    states: [
        State {
            name: "hide"
            when: !root.m_isExpand
            PropertyChanges {
                target: root;height: titleRectHeight
            }
            PropertyChanges {
                target: _btnExpand; imgRotation: 270
            }
            PropertyChanges {
                target: root.contentItem; visible:false
            }
        }
    ]

    Component.onCompleted: {
        root.contentItem.parent = midRect
        root.contentItem.anchors.fill = midRect
        root.contentItem.anchors.topMargin = root.contentItemTopMarge
        root.contentItem.radius = 4
    }
}
