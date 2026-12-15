import QtQuick
import QtQuick.Controls
import LunkitUI

//繁忙转向标志控件
BusyIndicator {
    id: _busyControl

    property int implicitdiameter: 50

    contentItem: Item {
        implicitWidth: implicitdiameter
        implicitHeight: implicitdiameter

        Item {
            id: item
            height: implicitdiameter
            width: implicitdiameter
            opacity: _busyControl.running ? 1 : 0

            Behavior on opacity {
                OpacityAnimator {
                    duration: 1000
                }
            }

            RotationAnimator {
                target: item
                running: _busyControl.visible && _busyControl.running
                from: 0
                to: 360
                loops: Animation.Infinite
                duration: 1250
            }

            Repeater {
                id: repeater
                model: 6

                Rectangle {
                    x: item.width / 2 - width / 2
                    y: item.height / 2 - height / 2
                    implicitWidth: 10
                    implicitHeight: 10
                    radius: 5
                    color: CustStyle.colorPrimary
                    transform: [
                        Translate {
                            y: -Math.min(item.width, item.height) * 0.5 + 5
                        },
                        Rotation {
                            angle: index / repeater.count * 360
                            origin.x: 5
                            origin.y: 5
                        }
                    ]
                }
            }
        }
    }
}
