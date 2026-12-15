import QtQuick.Controls 
import QtQuick 

SplitView {

    handle: Rectangle {

        implicitWidth: 2
        implicitHeight: 2
        color: {
            if(SplitHandle.pressed) return "#BDBDBD"
            if(SplitHandle.hovered) return "#E4E4E4"

            return "#E0E0E0"
        }


    }
}
