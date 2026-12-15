import QtQuick
import QtQuick.Controls
import LunkitUI
Button {
    id: control
    width: 110; height: 30; padding: 0
    implicitWidth: 110
    implicitHeight: 30
    checkable: true
    property string firstText: "数据"
    property string secondText: "关系"
    property int radius: 4
    Connections {
        function onCheckedChanged() {
            canvas.requestPaint()
        }
    }

    background: Canvas {
        id: canvas
        onPaint: {
            var ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height) // 清空画布
            const borderRadius = control.radius
            const strokeStyle = "#D1D5DD"
            const leftFillStyle = !control.checked ? CustStyle.colorPrimary : "#FFFFFF"
            const rightFillStyle = control.checked ? CustStyle.colorPrimary : "#FFFFFF"
            // 填充左侧
            ctx.beginPath()
            ctx.moveTo(borderRadius, 0)
            ctx.lineTo(width * 0.5, 0)
            ctx.lineTo(width * 0.5, height)
            ctx.lineTo(borderRadius, height)
            ctx.quadraticCurveTo(0, height, 0, height - borderRadius)
            ctx.lineTo(0, borderRadius)
            ctx.quadraticCurveTo(0, 0, borderRadius, 0)
            ctx.closePath()
            // 设置背景填充色并填充
            ctx.fillStyle = leftFillStyle
            ctx.fill()
            // 填充右侧
            ctx.beginPath()
            ctx.moveTo(width * 0.5, 0)
            ctx.lineTo(width - borderRadius, 0)
            ctx.quadraticCurveTo(width, 0, width, borderRadius)
            ctx.lineTo(width, height - borderRadius)
            ctx.quadraticCurveTo(width, height, width - borderRadius, height)
            ctx.lineTo(width * 0.5, height)
            ctx.lineTo(width * 0.5, 0)
            ctx.closePath()
            // 设置背景填充色并填充
            ctx.fillStyle = rightFillStyle
            ctx.fill()
            // 绘制线
            ctx.beginPath()
            ctx.moveTo(borderRadius, 0)
            ctx.lineTo(width - borderRadius, 0)
            ctx.quadraticCurveTo(width, 0, width, borderRadius)
            ctx.lineTo(width, height - borderRadius)
            ctx.quadraticCurveTo(width, height, width - borderRadius, height)
            ctx.lineTo(borderRadius, height)
            ctx.quadraticCurveTo(0, height, 0, height - borderRadius)
            ctx.lineTo(0, borderRadius)
            ctx.quadraticCurveTo(0, 0, borderRadius, 0)
            ctx.closePath()
            ctx.strokeStyle = strokeStyle
            ctx.lineWidth = 1
            ctx.stroke()
        }
    }

    contentItem: Row {
        Text {
            width: parent.width * 0.5
            height: parent.height
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            text: control.firstText
            color: !control.checked ? "#FFFFFF" : CustStyle.textColorEmphasis
            elide: Text.ElideRight
        }
        Text {
            width: parent.width * 0.5
            height: parent.height
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            text: control.secondText
            color: control.checked ? "#FFFFFF" : CustStyle.textColorEmphasis
            elide: Text.ElideRight
        }
    }
}
