set_source_files_properties(LkFileOperationState.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)
set_source_files_properties(LkNotification.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)
set_source_files_properties(LkImageCanvasPresentationState.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)

set(LUNKITUI_POPUP_QML
    LkConfirmPopup.qml
    LkDeferredOperationPopup.qml
    LkFileDialog.qml
    LkFileOperationState.qml
    LkHoverPopup.qml
    LkImageCanvasPresentationState.qml
    LkLoadingPopup.qml
    LkMessagePopup.qml
    LkNotification.qml
    LkPopup.qml
    LkPopupManager.qml
    LkWindowPopup.qml
)

qt_add_library(LunkitUIPopup STATIC)
qt_add_qml_module(LunkitUIPopup
    URI LunkitUI.Popup
    VERSION 1.0
    PLUGIN_TARGET LunkitUIPopupplugin
    OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/qml/LunkitUI/Popup"
    IMPORT_PATH "${CMAKE_BINARY_DIR}/qml"
    TYPEINFO "plugins.qmltypes"
    QML_FILES ${LUNKITUI_POPUP_QML}
    NO_LINT
)

target_link_libraries(LunkitUIPopup PRIVATE
    Qt6::Core
    Qt6::Gui
    Qt6::Qml
    Qt6::Quick
    Qt6::QuickControls2
    Qt6::Core5Compat
    LunkitUI
)

foreach(_qml IN LISTS LUNKITUI_POPUP_QML)
    install(FILES "${CMAKE_CURRENT_SOURCE_DIR}/${_qml}"
        DESTINATION qml/LunkitUI/Popup
    )
endforeach()

install(DIRECTORY "${CMAKE_BINARY_DIR}/qml/LunkitUI/Popup/" DESTINATION qml/LunkitUI/Popup)
