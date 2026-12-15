import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Qt5Compat.GraphicalEffects
import LunkitUI.Controls
import LunkitUI
Window {
    id: control
    width: 1477
    height: 730

    flags: Qt.Dialog  // 默认样式为对话框，仅显示关闭按钮
    title: "标题"
    property bool bottomItemShow: false

    property alias contentItem: contentBar.sourceComponent
    property alias bottomItem: bottomBar.sourceComponent

    Rectangle {
        color: "#F0F0F0"
        Rectangle {
            id: shadow
            width: parent.width
            height: parent.height
            color: "#F0F0F0"
        }

    }


    ColumnLayout {
        anchors.fill: parent
        spacing: 1

        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Loader {
                id: contentBar
                anchors.fill: parent
                anchors.margins: 24
                sourceComponent: Rectangle {
                    color: "#E6F7FF"
                    Text {
                        anchors.centerIn: parent
                        text: "内容区域"
                        color: "#91D5FF"
                    }
                }
            }
        }

        Loader {
            id: bottomBar
            active: control.bottomItemShow
            visible: control.bottomItemShow
            Layout.fillWidth: true
            Layout.preferredHeight: 64
            sourceComponent: Rectangle {
                Rectangle {
                    id: bottomContent
                    anchors.fill: parent
                    RowLayout {
                        anchors.fill: parent
                        anchors.rightMargin: 24
                        spacing: 10
                        Item {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                        }

                        LkSecondBtn {
                            text: qsTranslate("QObject", "确定")
                            width: 61
                            height: 32
                            radius: 4
                            onClicked: {
                                control.confirmed()
                            }
                        }

                        LkSecondBtn {
                            text: qsTranslate("QObject", "取消")
                            width: 61
                            height: 32
                            radius: 4
                            onClicked: {
                                control.canceled()
                            }
                        }

                        LkPrimaryBtn {
                            text: qsTranslate("QObject", "应用")
                            width: 61
                            height: 32
                            radius: 4
                            onClicked: {
                                control.applied()
                            }
                        }
                    }

                }
                DropShadow {
                    anchors.fill: parent
                    anchors.topMargin: -1
                    horizontalOffset: 0
                    verticalOffset: 0
                    radius: 14
                    samples: 15
                    spread: 0
                    color: "#20000000"
                    source: bottomContent
                }
            }

        }

    }
}
