import QtQuick
import QtQuick.Controls
import LunkitUI

Popup{
    id: control
    property string text : "授权中，请稍等..."
    /* string type e.g.
    * 成功: titleImgeStatus : "SUCCESS"
    * 警告: titleImgeStatus : "WARNING"
    * 错误: titleImgeStatus : "ERROR"
    * 消息: titleImgeStatus : "MESSAGE"
    */
    property string titleImgeStatus : "SUCCESS"
    property int interval: 3000

    // flags: Qt.ToolTip|Qt.NoDropShadowWindowHint
    visible: false
    implicitWidth: Math.max(380, _titleText.implicitWidth + 58)
    width: Math.max(0, Math.min(720, implicitWidth, parent ? parent.width - 32 : 720))
    height: Math.max(38, Math.ceil(_titleText.implicitHeight) + 14)
    modal: false
    focus: false
    anchors.centerIn: Overlay.overlay
    closePolicy: Popup.NoAutoClose
    onClosed: {
        _timer.stop()
    }

    function showSuccessTip(text){
        control.titleImgeStatus = "SUCCESS"
        control.text = text
        control.open()
        control.restartTimer()
    }
    function showWarningTip(text){
        control.titleImgeStatus = "WARNING"
        control.text = text
        control.open()
        control.restartTimer()
    }
    function showErrorTip(text){
        control.titleImgeStatus = "ERROR"
        control.text = text
        control.open()
        control.restartTimer()
    }

    function showInfoTip(text) {
        control.titleImgeStatus = "MESSAGE"
        control.text = text
        control.open()
        control.restartTimer()
    }

    function show() {
        control.visible = true
        control.restartTimer()
    }

    function restartTimer(){
        _timer.restart()
    }
    background: null
    padding: 0
    contentItem: Rectangle{
        anchors.fill: parent
        width: parent.width
        height: parent.height
        color: {
            switch(control.titleImgeStatus){
            case "SUCCESS": return "#F0F9EB"
            case "WARNING": return "#FDF6EC"
            case "ERROR": return "#FEF0F0"
            case "MESSAGE": return "#EDF2FC"
            default: break;
            }
            return "#FFFFFF"
        }
        border.width: 1
        border.color: {
            switch(control.titleImgeStatus){
            case "SUCCESS": return "#EEEEEE"
            case "WARNING": return "#FAECD8"
            case "ERROR": return "#FDE2E2"
            case "MESSAGE": return "#EBEEF5"
            default: break;
            }
            return "#FFFFFF"
        }
        radius: 4

        //标题图片
        Image {
            id: _titleImage
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.leftMargin: 16
            width: 16
            height: 16
            source: {
                switch(control.titleImgeStatus){
                case "SUCCESS": return CustStyle.hoverTipSuccessIcon
                case "WARNING": return CustStyle.hoverTipWarningIcon
                case "ERROR": return CustStyle.hoverTipErrorIcon
                case "MESSAGE": return CustStyle.hoverTipMessageIcon
                default: break;
                }
                return ""
            }
        }
        //标题文本
        Text {
            id: _titleText
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: _titleImage.right
            anchors.leftMargin: 10
            anchors.right: parent.right
            anchors.rightMargin: 16
            height: implicitHeight
            verticalAlignment: Text.AlignVCenter
            font.pixelSize: CustStyle.fontSizeMid
            // font.family: "PingFangSC, PingFang SC"
            font.weight: 400
            textFormat: Text.PlainText
            wrapMode: Text.Wrap
            color: {
                switch(control.titleImgeStatus){
                case "SUCCESS": return "#67C23A"
                case "WARNING": return "#E6A23C"
                case "ERROR": return "#F56C6C"
                case "MESSAGE": return "#909399"
                default: break;
                }
                return "#FFFFFF"
            }
            text: control.text
        }
    }

    //显示的定时器
    Timer{
        id: _timer
        interval: control.interval //定时周期
        running: false
        repeat: false   //是否重复开启
        triggeredOnStart: false //启动时候是否先开启
        //到达时间开始操作
        onTriggered: {
            control.visible = false
        }
    }

}
