import QtQuick
import QtQuick.Controls

import LunkitUI

ListView {
    id: listView
    clip: true
    // spacing为-1时,视觉上选项的边界不会显示更粗
    spacing: -1
    focus: true
    boundsBehavior: Flickable.StopAtBounds
    ScrollBar.horizontal: ScrollBar {
        height: visible ? 12:0
    }
    ScrollBar.vertical: ScrollBar {
        width: visible ? 12:0
    }
}
