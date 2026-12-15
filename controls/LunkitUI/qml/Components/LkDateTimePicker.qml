import QtQuick
import QtQuick.Controls
import "./DateTimeControls"

import LunkitUI
Rectangle {
    id: control
    clip: true
    width: 200
    height: 32
    implicitWidth: 200
    implicitHeight: 32
    radius: 4
    border.color: !control.enabled ? CustStyle.colorBorderDisabledBtn :
                                     control.checked ? CustStyle.colorPrimary :
                                                       control.hovered ? CustStyle.borderColorHovered : CustStyle.borderColorDisable
    border.width: 1

    color: control.enabled ? "transparent" : CustStyle.bgColorDisable
    property alias dateTimeFormat: showDateTime.dateTimeFormat

    property date selectDate: new Date()
    property alias m_label: showDateTime.m_label
    property var rootWindowContent: ApplicationWindow.contentItem
    signal sig_selectDateTime(var newDateTime)
    signal sig_dateTimePickerClosed()

    property alias m_rectDateTimePicker: rectDataTimePicker

    onSig_selectDateTime: function(newDateTime){
        control.selectDate = newDateTime
    }

    Rectangle{
        id: rectDataTimePicker
        // 不能充满整个父类，如果充满了。这里设置颜色之后，会把父层的颜色覆盖掉。
        anchors.fill: parent
        LkShowDateTime{
            id: showDateTime
            anchors.fill: parent
            m_label.text: {
                if(dateTimeFormat === 0){
                    return Qt.formatDateTime(selectDate,"yyyy-MM-dd")
                }
                else if(dateTimeFormat === 1){
                    return Qt.formatDateTime(selectDate,"yyyy-MM-dd hh:mm:ss")
                }
                else if(dateTimeFormat === 2){
                    return Qt.formatDateTime(selectDate,"hh:mm:ss")
                }
            }
        }

        // CustStyle.bgColorDisable 是一个固定的值，会被外层覆盖。覆盖的数据来与RBControlComponent.qml中的m_rectDateTimePicker.color
        // color: enabled ? "white" : CustStyle.bgColorDisable
        color: "transparent"
        MouseArea{
            anchors.fill: parent
            onClicked: function(){
                var windowWidth = control.rootWindowContent.width
                var windowHeight = control.rootWindowContent.height
                var globalPosition = control.mapToItem(control.rootWindowContent, control.x,control.height)
                if(control.dateTimeFormat === 0){
                    datePicker.x = 0
                    datePicker.y = control.height
                    if(globalPosition.x + datePicker.width >windowWidth){
                        datePicker.x = -datePicker.width
                    }
                    if(globalPosition.y + datePicker.height > windowHeight){
                        datePicker.y = -datePicker.height
                    }
                    datePicker.open()
                }
                else if(control.dateTimeFormat === 1){
                    dateTimePicker.x = 0
                    dateTimePicker.y = control.height
                    if(globalPosition.x + dateTimePicker.width >windowWidth){
                        dateTimePicker.x = -dateTimePicker.width
                    }
                    if(globalPosition.y + dateTimePicker.height > windowHeight){
                        dateTimePicker.y = -dateTimePicker.height
                    }
                    dateTimePicker.open()
                }
                else if(control.dateTimeFormat === 2){
                    timePicker.x = 0
                    timePicker.y = control.height
                    if(globalPosition.x + timePicker.width >windowWidth){
                        timePicker.x = -timePicker.width
                    }
                    if(globalPosition.y + timePicker.height > windowHeight){
                        timePicker.y = -timePicker.height
                    }
                    timePicker.open()
                }
            }
        }
    }

    //日期时间
    Popup{
        id: dateTimePicker
        width: lkCalendar1.width + lkTime1.width
        height: lkCalendar1.height
        y: control.height
        //将隐式边距去除
        topPadding: 0
        bottomPadding: 0
        leftPadding: 0
        rightPadding: 0
        padding: 0

        background: Rectangle{
            color: "transparent"
        }

        LkCalendar{
            id: lkCalendar1
            selectDate: control.selectDate

            showCurrentSetBtn:false
            onSig_selectDate: function(newDate){
                newDate.setHours(lkTime1.hour)
                newDate.setMinutes(lkTime1.minute)
                newDate.setSeconds(lkTime1.second)
                sig_selectDateTime(newDate)
            }
        }
        LkTime{
            id: lkTime1
            anchors.top: lkCalendar1.top
            anchors.left: lkCalendar1.right
            hour: Number(control.selectDate.getHours())
            minute: Number(control.selectDate.getMinutes())
            second: Number(control.selectDate.getSeconds())
            onSig_selectTime: function(newTime){
                var newDateTime = lkCalendar1.selectDate
                newDateTime.setHours(newTime.hour)
                newDateTime.setMinutes(newTime.minute)
                newDateTime.setSeconds(newTime.second)
                sig_selectDateTime(newDateTime)
            }
            onSig_setCurrentTime:{
                lkCalendar1.currentDate()
            }
        }
        onClosed: {
            control.sig_dateTimePickerClosed()
        }
    }

    //日期
    Popup{
        id: datePicker
        objectName: "LkDateTimePicker_datePicker"
        width: lkCalendar2.width
        height: lkCalendar2.height
        y: control.height
        //将隐式边距去除
        topPadding: 0
        bottomPadding: 0
        leftPadding: 0
        rightPadding: 0
        padding: 0

        background: Rectangle{
            color: "transparent"
        }

        LkCalendar{
            id: lkCalendar2
            selectDate: control.selectDate
            onSig_selectDate: function(newDate){
                sig_selectDateTime(newDate)
            }
        }
        onClosed: {

            control.sig_dateTimePickerClosed()
        }
    }

    //时间
    Popup{
        id: timePicker
        width: lkTime2.width
        height: lkTime2.height
        y: control.height
        //将隐式边距去除
        topPadding: 0
        bottomPadding: 0
        leftPadding: 0
        rightPadding: 0
        padding: 0

        background: Rectangle{
            color: "transparent"
        }

        LkTime{
            id: lkTime2
            hour: Number(control.selectDate.getHours())
            minute: Number(control.selectDate.getMinutes())
            second: Number(control.selectDate.getSeconds())
            onSig_selectTime: function(newTime){
                var newDateTime = new Date()
                newDateTime.setHours(newTime.hour)
                newDateTime.setMinutes(newTime.minute)
                newDateTime.setSeconds(newTime.second)
                sig_selectDateTime(newDateTime)
            }
        }
        onClosed: {
            control.sig_dateTimePickerClosed()
        }
    }
}
