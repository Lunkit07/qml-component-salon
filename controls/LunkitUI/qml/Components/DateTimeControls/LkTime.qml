import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import LunkitUI.Controls
import LunkitUI.Views
import LunkitUI
Rectangle {
    id: control
    implicitWidth: monthGridW + 12*2
    implicitHeight: monthGridH + 12*2 + 40 +40
    radius: 4
    border.color: "#14525A66"
    color: bgColor

    property int hour: 0
    property int minute: 0
    property int second: 0

    property int monthGridW: 3*40
    property int monthGridH: 7*40

    property string bgColor: "#F7F8FA"
    property string fontColor: "#3A4450"
    property string fontColorOut: "#BBBDBF"
    property int fontSize: 14
    property int fontWeight: 500

    signal sig_selectTime(var newTime)
    signal sig_setCurrentTime()

    component ContentText: Text{
        font.pixelSize: 14
        font.weight: 400
        color: control.fontColor
    }

    component TitleText: Text{
        font.pixelSize: 14
        font.weight: 600
        color: control.fontColor
    }

    component ContentRectangle :Rectangle{
        id: contentRectangle
        property bool isSelect: false
        property alias text: contentText.text

        signal sig_click();

        color: isSelect ? "#0176F6"
               : item_mouse.containsMouse ? "#E6F1FE"
               :"transparent"
        ContentText{
            id: contentText
            anchors.centerIn: parent
            color: contentRectangle.isSelect ? "#ffffff" : control.fontColor
        }
        MouseArea {
            id: item_mouse
            anchors.fill: parent
            hoverEnabled: true
            onClicked: {
                contentRectangle.sig_click();
            }
        }
    }

    component SplRect: Rectangle{
        color: "#D1D5DD"
    }

    onVisibleChanged: {
        if(visible){
            listH.positionViewAtIndex(control.hour, ListView.Center)
            listM.positionViewAtIndex(control.minute, ListView.Center)
            listS.positionViewAtIndex(control.second, ListView.Center)
        }
    }

    function currentTime(){
        //日期复位
        let cur_date=new Date();
        control.hour = Number(cur_date.getHours())
        control.minute = Number(cur_date.getMinutes())
        control.second = Number(cur_date.getSeconds())
        listH.positionViewAtIndex(control.hour, ListView.Center)
        listM.positionViewAtIndex(control.minute, ListView.Center)
        listS.positionViewAtIndex(control.second, ListView.Center)
        sig_selectTime({"hour": control.hour, "minute": control.minute, "second" : control.second})
    }

    GridLayout {
        anchors.fill: parent
        anchors.margins: 12
        columns: 1
        rows: 3
        columnSpacing: 0
        rowSpacing: 0

        //标题
        Item {
            Layout.row: 0
            Layout.column: 0
            Layout.fillWidth: true
            implicitHeight: 40

            TitleText{
                anchors.centerIn: parent
                property string hstr: control.hour < 10 ? ("0" + control.hour):control.hour
                property string mstr: control.minute < 10 ? ("0" + control.minute):control.minute
                property string sstr: control.second < 10 ? ("0" + control.second):control.second
                text: hstr + ":" + mstr + ":" + sstr
            }
            SplRect {
                height: 1
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
            }
        }

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true
            RowLayout{
                anchors.fill: parent
                spacing: 0
                LkListView{
                    id: listH
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    model: 24
                    currentIndex: control.hour
                    ScrollBar.horizontal: ScrollBar {
                        visible: false
                    }
                    ScrollBar.vertical: ScrollBar {
                        visible: false
                    }
                    delegate: ContentRectangle{
                        height: 40
                        width: listH.width
                        isSelect: index === listH.currentIndex
                        text: index<10 ? ("0"+index) : index
                        onSig_click: {
                            control.hour = index
                            sig_selectTime({"hour": control.hour, "minute": control.minute, "second" : control.second})
                        }
                    }
                }
                SplRect {
                    Layout.preferredWidth: 1
                    Layout.fillHeight: true
                }
                LkListView{
                    id: listM
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    model: 60
                    currentIndex: control.minute
                    ScrollBar.horizontal: ScrollBar {
                        visible: false
                    }
                    ScrollBar.vertical: ScrollBar {
                        visible: false
                    }
                    delegate: ContentRectangle{
                        height: 40
                        width: listH.width
                        isSelect: index === listM.currentIndex
                        text: index<10 ? ("0"+index) : index
                        onSig_click: {
                            control.minute = index
                            sig_selectTime({"hour": control.hour, "minute": control.minute, "second" : control.second})
                        }
                    }
                }
                SplRect {
                    Layout.preferredWidth: 1
                    Layout.fillHeight: true
                }
                LkListView{
                    id: listS
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    model: 60
                    currentIndex: control.second
                    ScrollBar.horizontal: ScrollBar {
                        visible: false
                    }
                    ScrollBar.vertical: ScrollBar {
                        visible: false
                    }
                    delegate: ContentRectangle{
                        height: 40
                        width: listH.width
                        isSelect: index === listS.currentIndex
                        text: index<10 ? ("0"+index) : index
                        onSig_click: {
                            control.second = index
                            sig_selectTime({"hour": control.hour, "minute": control.minute, "second" : control.second})
                        }
                    }
                }
            }
        }

        Item {
            Layout.row: 2
            Layout.column: 0
            Layout.fillWidth: true
            implicitHeight: 40
            SplRect {
                height: 1
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
            }
            LkPrimaryTextBtn{
                anchors.centerIn: parent
                text: "选择当前时间"
                onClicked: {
                    currentTime()
                    sig_setCurrentTime()
                }
            }

        }
    }
}
