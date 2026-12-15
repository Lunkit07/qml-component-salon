set(LUNKITUI_CONTROLS_QML
    LkBaseBtn.ui.qml
    LkBranchSelector.qml
    LkBusyIndicator.qml
    LkCheckBox.ui.qml
    LkComboBox.qml
    LkDangerBtn.qml
    LkDeleteTextBtn.ui.qml
    LkDoubleSpinbox.qml
    LkImageBtn.qml
    LkIntSpinbox.qml
    LkLinkButton.qml
    LkMenu.qml
    LkMenuCheckedItem.ui.qml
    LkMenuItem.qml
    LkMenuSeparator.ui.qml
    LkPopupAccessGuard.qml
    LkPrimaryBtn.ui.qml
    LkPrimaryTextBtn.ui.qml
    LkRadioButton.ui.qml
    LkSecondBtn.ui.qml
    LkShadow.ui.qml
    LkSwitch.ui.qml
    LkTabBar.qml
    LkTextEdit.ui.qml
    LkToolBtn.ui.qml
    LkToolTip.ui.qml
    LkUpperInputSwitchBtn.qml
)

qt_add_library(LunkitUIControls STATIC)
qt_add_qml_module(LunkitUIControls
    URI LunkitUI.Controls
    VERSION 1.0
    PLUGIN_TARGET LunkitUIControlsplugin
    OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/qml/LunkitUI/Controls"
    IMPORT_PATH "${CMAKE_BINARY_DIR}/qml"
    TYPEINFO "plugins.qmltypes"
    QML_FILES ${LUNKITUI_CONTROLS_QML}
    NO_LINT
)

target_link_libraries(LunkitUIControls PRIVATE
    Qt6::Core
    Qt6::Gui
    Qt6::Qml
    Qt6::Quick
    Qt6::QuickControls2
    Qt6::Core5Compat
    LunkitUI
)

foreach(_qml IN LISTS LUNKITUI_CONTROLS_QML)
    install(FILES "${CMAKE_CURRENT_SOURCE_DIR}/${_qml}"
        DESTINATION qml/LunkitUI/Controls
    )
endforeach()

install(DIRECTORY "${CMAKE_BINARY_DIR}/qml/LunkitUI/Controls/" DESTINATION qml/LunkitUI/Controls)
