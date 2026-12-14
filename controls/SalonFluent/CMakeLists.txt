# ============================================================
# SalonFluent —— 基于开源 FluentUI 封装的可复用 QML 控件模块
# 其他项目用法：
#   CMake 链接 SalonFluentplugin（已自动传递 fluentui / fluentuiplugin / 头文件与宏）
#   QML 文件中直接写：import SalonFluent（也可同时 import FluentUI）
# ============================================================

file(GLOB SALON_FLUENT_QML_FILES CONFIGURE_DEPENDS
    RELATIVE "${CMAKE_CURRENT_SOURCE_DIR}"
    "${CMAKE_CURRENT_SOURCE_DIR}/*.qml"
    "${CMAKE_CURRENT_SOURCE_DIR}/*.js"
)

qt_add_library(SalonFluent STATIC)
qt_add_qml_module(SalonFluent
    URI SalonFluent
    VERSION 1.0
    PLUGIN_TARGET SalonFluentplugin
    OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/qml/SalonFluent"
    IMPORT_PATH "${PROJECT_BINARY_DIR}/3rdparty/FluentUI/src"
    TYPEINFO "plugins.qmltypes"
    QML_FILES ${SALON_FLUENT_QML_FILES}
    NO_LINT
)

target_link_libraries(SalonFluent PUBLIC
    Qt6::Core
    Qt6::Gui
    Qt6::Widgets
    Qt6::PrintSupport
    Qt6::Qml
    Qt6::Quick
    Qt6::QuickControls2
    fluentui
    fluentuiplugin
)

if(TARGET SalonFluentplugin)
    target_link_libraries(SalonFluentplugin INTERFACE
        Qt6::Core
        Qt6::Gui
        Qt6::Widgets
        Qt6::PrintSupport
        Qt6::Qml
        Qt6::Quick
        Qt6::QuickControls2
        fluentui
        fluentuiplugin
    )
endif()

install(DIRECTORY "${CMAKE_BINARY_DIR}/qml/SalonFluent/"
    DESTINATION qml/SalonFluent
)
foreach(_qml IN LISTS SALON_FLUENT_QML_FILES)
    install(FILES "${CMAKE_CURRENT_SOURCE_DIR}/${_qml}"
        DESTINATION qml/SalonFluent
    )
endforeach()

install(CODE "
    set(_qmldir \"\${CMAKE_INSTALL_PREFIX}/qml/SalonFluent/qmldir\")
    if(EXISTS \"\${_qmldir}\")
        file(READ \"\${_qmldir}\" _content)
        string(REGEX REPLACE \"(prefer|linktarget|optional plugin|plugin|classname) [^\r\n]+[\r\n]*\" \"\" _content \"\${_content}\")
        file(WRITE \"\${_qmldir}\" \"\${_content}\")
    endif()
")
