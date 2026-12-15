import QtQuick
import LunkitUI

//次按钮
LkBaseBtn {

    textColor: CustStyle.colorSecondaryFontBtn
    textColorHovered: CustStyle.colorSecondaryFontHoveredBtn
    textColorPress: CustStyle.colorSecondaryFontPressedBtn
    textColorChecked: CustStyle.colorSecondaryFontPressedBtn
    textColorDisabled: CustStyle.colorSecondaryFontDisabledBtn

    iconColor: textColor
    iconColorHovered: textColorHovered
    iconColorPress: textColorPress
    iconColorChecked: textColorChecked
    iconColorDisabled: textColorDisabled

    bgColorDisabled: CustStyle.colorSecondaryBackgroundDisabledBtn

    borderColor: CustStyle.colorSecondaryBorderBtn
    borderColorHovered: CustStyle.colorSecondaryBorderHoveredBtn
    borderColorChecked: CustStyle.colorSecondaryBorderPressedBtn
    borderColorPress: CustStyle.colorSecondaryBorderPressedBtn
    borderColorDisabled: CustStyle.colorSecondaryBorderDisabledBtn

    iconUrl: ""
}
