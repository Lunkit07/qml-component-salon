# ============================================================
# SalonQt —— 基于 Qt 自带能力封装的可复用 QML 控件模块
# 其他项目用法：
#   CMake 链接 SalonQtplugin（或将 install/.../qml 加入 QML_IMPORT_PATH）
#   QML 文件中直接写：import SalonQt
# ============================================================

file(GLOB SALON_QT_QML_FILES CONFIGURE_DEPENDS
    RELATIVE "${CMAKE_CURRENT_SOURCE_DIR}"
    "${CMAKE_CURRENT_SOURCE_DIR}/*.qml"
    "${CMAKE_CURRENT_SOURCE_DIR}/*.js"
)

qt_add_library(SalonQt STATIC)
qt_add_qml_module(SalonQt
    URI SalonQt
    VERSION 1.0
    PLUGIN_TARGET SalonQtplugin
    OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/qml/SalonQt"
    TYPEINFO "plugins.qmltypes"
    QML_FILES ${SALON_QT_QML_FILES}
    NO_LINT
)

target_link_libraries(SalonQt PUBLIC
    Qt6::Core
    Qt6::Gui
    Qt6::Qml
    Qt6::Quick
    Qt6::QuickControls2
)

if(TARGET SalonQtplugin)
    target_link_libraries(SalonQtplugin INTERFACE
        Qt6::Core
        Qt6::Gui
        Qt6::Qml
        Qt6::Quick
        Qt6::QuickControls2
    )
endif()

# 同时安装 qmldir / qmltypes 与原始 .qml 文件，支持其他项目直接通过 QML_IMPORT_PATH 引入
install(DIRECTORY "${CMAKE_BINARY_DIR}/qml/SalonQt/"
    DESTINATION qml/SalonQt
)
foreach(_qml IN LISTS SALON_QT_QML_FILES)
    install(FILES "${CMAKE_CURRENT_SOURCE_DIR}/${_qml}"
        DESTINATION qml/SalonQt
    )
endforeach()

# 安装目录中的 qmldir 转为纯 QML 目录模块，使外部任何 QML 项目通过 QML_IMPORT_PATH / qml.exe -I 无需编译 C++ 即可直接 import SalonQt
install(CODE "
    set(_qmldir \"\${CMAKE_INSTALL_PREFIX}/qml/SalonQt/qmldir\")
    if(EXISTS \"\${_qmldir}\")
        file(READ \"\${_qmldir}\" _content)
        string(REGEX REPLACE \"(prefer|linktarget|optional plugin|plugin|classname) [^\r\n]+[\r\n]*\" \"\" _content \"\${_content}\")
        file(WRITE \"\${_qmldir}\" \"\${_content}\")
    endif()
")
