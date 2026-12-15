import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import LunkitUI.Controls
import LunkitUI.Views
import LunkitUI
Rectangle {
    id: control
    implicitWidth: monthGridW + 12*2
    implicitHeight: monthGridH + 12*2 + 40 +40 +40
    radius: 4
    border.color: "#14525A66"
    color: bgColor

    property alias locale: month_grid.locale
    property date selectDate: new Date()

    property string bgColor: "#F7F8FA"
    property string fontColor: "#3A4450"
    property string fontColorOut: "#BBBDBF"
    property int fontSize: 14
    property int fontWeight: 500

    property int monthGridW: 7*40
    property int monthGridH: 6*40
    property bool showCurrentSetBtn: true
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

    signal sig_selectDate(var newDate)

    //自定义按钮样式
    component CalendarButton : AbstractButton {
        id: c_btn
        implicitWidth: 30
        implicitHeight: 30
        contentItem: ContentText {
            text: c_btn.text
            color: c_btn.pressed ? CustStyle.colorPrimaryPressed :
                                   c_btn.checked ? CustStyle.colorPrimary :
                                                   c_btn.hovered ? CustStyle.colorPrimaryHovered : "#6A7A8B"
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
        background: Item{}
    }

    component SplRect: Rectangle{
        color: "#D1D5DD"
    }

    onVisibleChanged: {
        if(visible){
            month_grid.year =  parseInt(Qt.formatDateTime(selectDate,"yyyy"));
            month_grid.month = parseInt(Qt.formatDateTime(selectDate,"MM"))-1;
            // console.log("onVisibleChanged 000:",month_grid.year,month_grid.month)
            // console.log("onVisibleChanged 111:",Qt.formatDateTime(selectDate,"yyyy-MM-dd hh:mm:ss"))
            // console.log("onVisibleChanged 222:",
            //             parseInt(Qt.formatDateTime(selectDate,"yyyy")),
            //             parseInt(Qt.formatDateTime(selectDate,"MM")),
            //             parseInt(Qt.formatDateTime(selectDate,"dd")),
            //             parseInt(Qt.formatDateTime(selectDate,"hh")),
            //             parseInt(Qt.formatDateTime(selectDate,"mm")),
            //             parseInt(Qt.formatDateTime(selectDate,"ss")),
            //             "====",control.selectDate.getUTCFullYear(),control.selectDate.getUTCMonth(),control.selectDate.getUTCDay())
        }
    }

    function currentDate(){
        //日期复位
        var cur_date=new Date();
        month_grid.year= parseInt(Qt.formatDateTime(cur_date,"yyyy"));
        month_grid.month= parseInt(Qt.formatDateTime(cur_date,"MM"))-1;
        control.selectDate=cur_date;
        sig_selectDate(control.selectDate)
    }

    GridLayout {
        anchors.fill: parent
        anchors.margins: 12
        columns: 1
        rows: 4
        columnSpacing: 0
        rowSpacing: 0

        //标题
        Item {
            Layout.row: 0
            Layout.column: 0
            Layout.fillWidth: true
            implicitHeight: 40
            // color: "gray"
            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 20
                anchors.rightMargin: 20
                CalendarButton {
                    text: "<<"
                    onClicked: {
                        month_grid.year-=1;
                    }
                }

                CalendarButton {
                    text: "<"
                    onClicked: {
                        if(month_grid.month===0){
                            month_grid.year-=1;
                            month_grid.month=11;
                        }else{
                            month_grid.month-=1;
                        }
                    }
                }

                TitleText {
                    property var year: month_grid.year
                    property var month: month_grid.month +1
                    text: year + "年" + month + "月"
                }
                CalendarButton {
                    text: ">"
                    onClicked: {
                        if(month_grid.month===11){
                            month_grid.year+=1;
                            month_grid.month=0;
                        }else{
                            month_grid.month+=1;
                        }
                    }
                }
                CalendarButton {
                    text: ">>"
                    onClicked: {
                        month_grid.year+=1;
                    }
                }
            }
        }


        //星期1-7
        DayOfWeekRow {
            id: week_row
            Layout.row: 1
            Layout.column: 0
            Layout.fillWidth: true
            implicitHeight: 40
            spacing: 0
            topPadding: 0
            bottomPadding: 0
            font: control.contentFont
            //locale设置会影响显示星期数中英文
            locale: control.locale
            delegate: Rectangle {
                color: "transparent"
                ContentText {
                    anchors.centerIn: parent
                    text: shortName
                }
                SplRect {
                    height: 1
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                }
            }
        }

        // //左侧周数
        // WeekNumberColumn {
        //     id: week_col
        //     Layout.row: 2
        //     Layout.fillHeight: true
        //     implicitWidth: 0
        //     spacing: 1
        //     leftPadding: 0
        //     rightPadding: 0
        //     font: control.contentFont
        //     month: month_grid.month
        //     year: month_grid.year
        //     locale: control.locale
        //     delegate: Rectangle {
        //         color: control.bgColor
        //         // border.color: "black"
        //         // border.width: 1
        //         ContentText {
        //             anchors.centerIn: parent
        //             text: weekNumber
        //         }
        //     }
        // }

        //日期单元格
        MonthGrid {
            id: month_grid
            Layout.fillWidth: true
            Layout.fillHeight: true
            locale: Qt.locale("zh_CN")
            spacing: 0
            font: control.contentFont
            delegate: Rectangle {
                id: delegateRect
                property bool isSelect: {
                    if(Qt.formatDateTime(control.selectDate,"yyyy-MM-dd") === Qt.formatDateTime(model.date,"yyyy-MM-dd")){
                        return true
                    }
                    else{
                        return false
                    }
                }
                color:  delegateRect.isSelect ? "#0176F6"
                       :item_mouse.containsMouse ? "#E6F1FE"
                       :"transparent"
                border.color: "#0176F6"
                border.width: model.today ?1:0
                ContentText {
                    anchors.centerIn: parent
                    text: model.day
                    color: delegateRect.isSelect ? "#ffffff" :
                            model.month===month_grid.month ? control.fontColor:control.fontColorOut
                }
                MouseArea {
                    id: item_mouse
                    anchors.fill: parent
                    hoverEnabled: true
                    acceptedButtons: Qt.NoButton
                }
            }
            onClicked: (date)=> {
                           control.selectDate=date;
                           sig_selectDate(control.selectDate)
                       }
        }


        Item {
            Layout.row: 3
            Layout.column: 0
            Layout.fillWidth: true
            implicitHeight: 40
            visible: showCurrentSetBtn
            SplRect {
                height: 1
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
            }
            LkPrimaryTextBtn{
                anchors.centerIn: parent
                text: "选择当前日期"
                onClicked: {
                    currentDate()
                }
            }

        }
    }
}
