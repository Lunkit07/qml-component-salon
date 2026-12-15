pragma Singleton
import QtQuick
// import QtQuick.Studio.Application

QtObject {
    //默认icon
    readonly property string defaultIcon: "qrc:/LunkitUI/assets/icons/defaultIcon.png"
    //危险/验证/错误
    readonly property string errorIcon: "qrc:/LunkitUI/assets/icons/error.svg"
    //警告
    readonly property string warningIcon: "qrc:/LunkitUI/assets/icons/warning.svg"
    //询问/疑问/二次确认
    readonly property string questionIcon: "qrc:/LunkitUI/assets/icons/question.svg"
    // 悬浮提示 - 成功
    readonly property string hoverTipSuccessIcon: "qrc:/LunkitUI/assets/icons/successTip.svg"
    // 悬浮提示 - 警告
    readonly property string hoverTipWarningIcon: "qrc:/LunkitUI/assets/icons/warningTip.svg"
    // 悬浮提示 - 错误
    readonly property string hoverTipErrorIcon: "qrc:/LunkitUI/assets/icons/errorTip.svg"
    // 悬浮提示 - 消息
    readonly property string hoverTipMessageIcon: "qrc:/LunkitUI/assets/icons/messageTip.svg"

    //字体类型
    readonly property int fontType: 0
    //默认字体大小
    readonly property int fontSize: 12
    //中号字体大小
    readonly property int fontSizeMid: 14
    //大号字体大小
    readonly property int fontSizeBig: 16

    //颜色类型
    readonly property int colorType: 0
    //主色
    readonly property string colorPrimary: "#0176F6"
    readonly property string colorPrimaryHovered: "#479FFF"
    readonly property string colorPrimaryPressed: "#005CC1"
    readonly property string colorPrimaryDisabled: "#BBD5F2"
    //主色按钮
    readonly property string colorPrimaryFont: "#FFFFFF"

    //成功色
    readonly property string colorSuccess: "#52C41A"
    readonly property string colorSuccessHovered: "#97DB75"
    readonly property string colorSuccessPressed: "#419C14"
    readonly property string colorSuccessDisabled: "#CAF5B5"

    //失败色
    readonly property string colorFail: "#FF3B30"
    readonly property string colorFailHovered: "#FF8982"
    readonly property string colorFailPressed: "#CC2F26"
    readonly property string colorFailDisabled: "#FFC0C0"

    //警告色
    readonly property string colorWarn: "#EB5E12"
    readonly property string colorWarnHovered: "#F39E71"
    readonly property string colorWarnPressed: "#C24400"
    readonly property string colorWarnDisabled: "#E6E8EB"

    //次色背景
    readonly property string colorSecondaryBackground: "#FAFAFA"
    //次色边框
    readonly property string colorSecondary: "#D9D9D9"
    readonly property string colorSecondaryHovered: "#D9D9D9"
    readonly property string colorSecondaryPressed: "#0176F6"
    readonly property string colorSecondaryDisabled: "#D9D9D9"
    //次色按钮
    readonly property string colorSecondaryFont: "#666666"
    readonly property string colorSecondaryFontHovered: "#479FFF"
    readonly property string colorSecondaryFontPressed: "#0176F6"
    readonly property string colorSecondaryFontDisabled: "#BFBFBF"

    //背景区域
    readonly property string bgColor: "#F7F8FA"               //底色
    readonly property string bgColorTitle: "#DBDBDB"          //标题栏
    readonly property string bgColorTabHead: "#F0F2F5"        //表头
    readonly property string bgColorMsg: "#FAFAFA"            //卡片/信息背景
    readonly property string bgColorHeaderBar: "#07213E"      //菜单栏
    readonly property string bgColorImg: "#D8D8D8"            //图片背景
    readonly property string bgColorDisable: "#E6E8EB"        //禁用

    readonly property string bgColorTableHeader: "#F6F7F9"    //表头背景色
    readonly property string bgColorTableAlter: "#F7F8FA"   //表格隔行色
    readonly property string bgColorTableContent: "#FFFFFF"   //表格隔行色
    readonly property string bgColorTableHover: "#E6F1FE"   //表格悬浮色
    readonly property string bgColorTableSelect: "#CCE4FD"   //表格选中色
    readonly property string bgColorTableBorder: "#D1D5DD"   //表格边框颜色


    readonly property string bgBorderColor: "#14000000" //背景边框颜色
    readonly property string borderColorDisable: "#D1D5DD" //边框禁用颜色
    readonly property string titleSeparatorColor: "#D1D5DD" //标题分割线颜色

    //文字颜色
    readonly property string textColorTitle: "#000000"       //标题
    readonly property string textColor: "#000000"            //文本
    readonly property string textSecondaryColor: "#6A7A8B"   //次文本
    readonly property string textColorHelp: "#999999"        //文本辅助
    readonly property string textColorWeak: "#CCCCCC"        //弱文本
    readonly property string textColorWhite: "#FFFFFF"       //纯白文字
    readonly property string textColorHover: "#67ADFA"       //悬浮项文本
    readonly property string textColorSelected: "#0176F6"    //选中项文本
    readonly property string textColorDisabled: "#BBBDBF"    //禁用项文本

    readonly property string placeholderTextColor: "#BBBDBF"       //占位符文本/禁用文本
    readonly property string textColorEmphasis: "#3A4450" //强调正文

    readonly property string bgThemeColor: "#FFFFFF"//主题色
    readonly property string bgThemeBaseColor: "#F2F3F7"//主题底色

    readonly property string bgColorHovered: "#E6F1FE"//悬浮效果
    readonly property string borderColorHovered: "#67ADFA"//边框悬浮效果

    readonly property string bgHeaderColor: "#F6F7F9"//表头/背景色
    readonly property string bgDisabledBtnColor: "#F2F4F8"//禁用按钮背景色
    readonly property string colorBorderDisabledBtn: "#D4D6D9"//禁用按钮边框色


    //滚动条颜色
    readonly property string colorScrollBar: "#c1c1c1"
    readonly property string colorScrollBarHovered: "#8c8c8c"

    //主按钮
    readonly property string colorPrimaryBackgroundBtn: "#0176F6"
    readonly property string colorPrimaryBackgroundHoveredBtn: "#67ADFA"
    readonly property string colorPrimaryBackgroundPressedBtn: "#005CC1"
    readonly property string colorPrimaryBackgroundDisabledBtn: "#F2F4F8"

    readonly property string colorPrimaryFontBtn: "#FFFFFF"
    readonly property string colorPrimaryFontDisabledBtn: "#BBBDBF"

    readonly property string colorPrimaryBorderDisabledBtn: "#FFFFFF"


    //次按钮
    readonly property string colorSecondaryBorderBtn: "#D4D6D9"
    readonly property string colorSecondaryBorderHoveredBtn: "#67ADFA"
    readonly property string colorSecondaryBorderPressedBtn: "#005CC1"
    readonly property string colorSecondaryBorderDisabledBtn: "#D4D6D9"

    readonly property string colorSecondaryFontBtn: "#3A4450"
    readonly property string colorSecondaryFontHoveredBtn: "#67ADFA"
    readonly property string colorSecondaryFontPressedBtn: "#005CC1"
    readonly property string colorSecondaryFontDisabledBtn: "#BBBDBF"

    readonly property string colorSecondaryBackgroundBtn: "transparent"
    readonly property string colorSecondaryBackgroundDisabledBtn: "#F2F4F8"

    //工具按钮
    readonly property string colorToolFontBtn: "#3A4450"
    readonly property string colorToolFontPressedBtn: "#0176F6"

    readonly property string colorToolBackgroundHoverBtn: "#0176F6"

    //开关按钮
    readonly property string colorSwitchCloseBackgroundBtn: "#B7BFC7"
    readonly property string colorSwitchOpenBackgroundBtn: "#0176F6"

    readonly property string colorSwitchCloseCircleBtn: "#FFFFFF"
    readonly property string colorSwitchOpenCircleBtn: "#FFFFFF"

    readonly property string colorSwitchCloseBackgroundDisibledBtn: "#B7BFC7"
    readonly property string colorSwitchOpenBackgroundDisibledBtn: "#99C8FC"

    readonly property string colorSwitchCloseCircleDisibledBtn: "#DBDFE3"
    readonly property string colorSwitchOpenCircleDisibledBtn: "#FFFFFF"

    //提示弹窗文本颜色
    readonly property string colorPopupWarning: "#FF9C08"
    readonly property string colorPopupError: "#EB5E12"

    //标签栏 TabBar
    readonly property string tabBarBackgroundColor: "#FAFAFA"
    readonly property string tabBarBorderColor: "#D1D5DD"
    readonly property string tabBarItemBackgroundColor: "#FAFAFA"
    readonly property string tabBarItemSelectedBackgroundColor: "#FFFFFF"
    readonly property string tabBarItemSelectedUnderLineColor: "#0176F6"
}
