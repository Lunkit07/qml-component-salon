set(LUNKITUI_COMPONENTS_QML
    ProjectSettings/ProjectSettingsFrame.qml
    ProjectSettings/ProjectSettingsHelpTip.qml
    ProjectSettings/ProjectSettingsToolTip.qml
    DateTimeControls/LkCalendar.qml
    DateTimeControls/LkShowDateTime.qml
    DateTimeControls/LkTime.qml
    LabelComponents/LkLabelComBobox.qml
    LabelComponents/LkLabelDoubleSpinbox.qml
    LabelComponents/LkLabelIntSpinbox.qml
    LabelComponents/LkLabelSelectFile.qml
    LabelComponents/LkLabelTextField.qml
    LkCascadeComboBox.qml
    LkCascadeSelector.qml
    LkColorBlock.qml
    LkColorPicker.qml
    LkDateTimePicker.qml
    LkFileDirSelector.qml
    LkFileSelector.qml
    LkFolderSelector.qml
    LkIpAddrInput.qml
    LkLogicEditor.qml
    LkMultiComboBox.qml
    LkSearchComboBox.qml
    LkSearchTextField.qml
    LkSegmentedButton.qml
    LkTextArea.qml
    LkTurnPageItem.qml
    LkUpperInputRow.qml
)

qt_add_library(LunkitUIComponents STATIC)
qt_add_qml_module(LunkitUIComponents
    URI LunkitUI.Components
    VERSION 1.0
    PLUGIN_TARGET LunkitUIComponentsplugin
    OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/qml/LunkitUI/Components"
    IMPORT_PATH "${CMAKE_BINARY_DIR}/qml"
    TYPEINFO "plugins.qmltypes"
    QML_FILES ${LUNKITUI_COMPONENTS_QML}
    NO_LINT
)

target_link_libraries(LunkitUIComponents PRIVATE
    Qt6::Core
    Qt6::Gui
    Qt6::Qml
    Qt6::Quick
    Qt6::QuickControls2
    Qt6::Core5Compat
    LunkitUI
)

foreach(_qml IN LISTS LUNKITUI_COMPONENTS_QML)
    get_filename_component(_sub_dir "${_qml}" DIRECTORY)
    install(FILES "${CMAKE_CURRENT_SOURCE_DIR}/${_qml}"
        DESTINATION "qml/LunkitUI/Components/${_sub_dir}"
    )
endforeach()

install(DIRECTORY "${CMAKE_BINARY_DIR}/qml/LunkitUI/Components/" DESTINATION qml/LunkitUI/Components)
