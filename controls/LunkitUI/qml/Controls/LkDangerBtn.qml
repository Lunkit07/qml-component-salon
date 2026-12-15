import QtQuick 
import QtQuick.Controls 

RoundButton{
    id: _dangerButton
    height: 32
    implicitWidth: 96
    implicitHeight: 32
    text: "test"
    property string textColor: "#EB5E12"
    property string bgColor: "#FDEFE7"
    property string bgColorHovered: "#FBDFD0"
    property string bgColorPressed: "#F7BFA0"

    palette.buttonText: {
        if(!enabled) return "black"
        return textColor
    }
    radius: 4
    onPressed: {
        _clearButtonBackground.color = "#F7BFA0"
    }
    onReleased: {
        if(hovered)
            _clearButtonBackground.color = "#FBDFD0"
        else
            _clearButtonBackground.color = "#FDEFE7"
    }

    onHoveredChanged: {
        if(hovered)
            _clearButtonBackground.color = "#FBDFD0"
        else
            _clearButtonBackground.color = "#FDEFE7"
    }
    background: Rectangle {
        id: _clearButtonBackground
        color: {
            if(_dangerButton.pressed) return _dangerButton.bgColorPressed
            if(_dangerButton.hovered) return _dangerButton.bgColorHovered
            return _dangerButton.bgColor
        }
        border.color: _dangerButton.textColor
        border.width: 1
        height: parent.height
        width: parent.width
        radius: parent.radius
    }
}
