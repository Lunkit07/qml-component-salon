set(LUNKITUI_VIEWS_QML
    LkDataTable.qml
    LkDrawerRect.qml
    LkListItemDelegate.qml
    LkListView.qml
    LkScrollView.qml
    LkSplitViewBase.qml
    LkTableItemDelegate.qml
    LkTableView.qml
    LkTreeView.qml
    LkTreeViewItemDelegate.qml
)

qt_add_library(LunkitUIViews STATIC)
qt_add_qml_module(LunkitUIViews
    URI LunkitUI.Views
    VERSION 1.0
    PLUGIN_TARGET LunkitUIViewsplugin
    OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/qml/LunkitUI/Views"
    IMPORT_PATH "${CMAKE_BINARY_DIR}/qml"
    TYPEINFO "plugins.qmltypes"
    QML_FILES ${LUNKITUI_VIEWS_QML}
    NO_LINT
)

target_link_libraries(LunkitUIViews PRIVATE
    Qt6::Core
    Qt6::Gui
    Qt6::Qml
    Qt6::Quick
    Qt6::QuickControls2
    Qt6::Core5Compat
    LunkitUI
)

foreach(_qml IN LISTS LUNKITUI_VIEWS_QML)
    install(FILES "${CMAKE_CURRENT_SOURCE_DIR}/${_qml}"
        DESTINATION qml/LunkitUI/Views
    )
endforeach()

install(DIRECTORY "${CMAKE_BINARY_DIR}/qml/LunkitUI/Views/" DESTINATION qml/LunkitUI/Views)
