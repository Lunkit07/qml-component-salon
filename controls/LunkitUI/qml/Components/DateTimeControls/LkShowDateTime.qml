import QtQuick
import QtQuick.Controls
import Qt5Compat.GraphicalEffects

Item {
    id: root
    clip: true
    property int dateTimeFormat: 0
    property alias m_label: dateTime
    Label{
        id: dateTime
        text: "00:00"
        anchors.fill: parent
        anchors.rightMargin: 32
        verticalAlignment: Text.AlignVCenter
        renderType: Text.QtRendering
        anchors.leftMargin: 12
    }

    Image {
        id: _iconImage
        source: dateTimeFormat === 2 ? "qrc:/LunkitUI/assets/icons/timeIcon.svg" : "qrc:/LunkitUI/assets/icons/dateIcon.svg"
        width: 16
        height: 16
        anchors.right: parent.right
        anchors.rightMargin: 8
        anchors.verticalCenter: parent.verticalCenter
    }

    ColorOverlay{
        id:_iconOverlay
        anchors.fill: _iconImage
        source: _iconImage
        color: dateTime.color
    }
}
