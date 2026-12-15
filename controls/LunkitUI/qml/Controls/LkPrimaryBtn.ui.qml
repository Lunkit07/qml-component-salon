import QtQuick
 import QtLocation 6.6
import LunkitUI
//TODO 主按钮
LkBaseBtn {

    textColor:CustStyle.colorPrimaryFontBtn
    textColorHovered: CustStyle.colorPrimaryFontBtn
    textColorPress: CustStyle.colorPrimaryFontBtn
    textColorChecked: CustStyle.colorPrimaryFontBtn
    textColorDisabled:CustStyle.colorPrimaryFontDisabledBtn

    iconColor: textColor
    iconColorHovered:textColorHovered
    iconColorPress:textColorPress
    iconColorChecked: textColorChecked
    iconColorDisabled:textColorDisabled

    bgColorNormal:  CustStyle.colorPrimaryBackgroundBtn
    bgColorHovered:CustStyle.colorPrimaryBackgroundHoveredBtn
    bgColorChecked: CustStyle.colorPrimaryBackgroundBtn
    bgColorPress: CustStyle.colorPrimaryBackgroundPressedBtn
    bgColorDisabled:CustStyle.colorPrimaryBackgroundDisabledBtn

    borderColorDisabled:CustStyle.colorPrimaryBorderDisabledBtn

    iconUrl:""
}
