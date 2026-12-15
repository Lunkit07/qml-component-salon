import QtQuick
import QtQuick.Controls
import LunkitUI

MenuSeparator {
    id: control
    topPadding: 0
    bottomPadding: 0
    leftPadding: 8
    rightPadding: 8
    contentItem: Rectangle {
        implicitWidth: 188
        implicitHeight: 1
        color: CustStyle.titleSeparatorColor
        radius: height / 2
    }
}
