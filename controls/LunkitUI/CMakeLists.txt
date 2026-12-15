# ============================================================
# LunkitUI —— 个人迭代沉淀的专业桌面工作台 QML 控件库模块族
#
# 对外导出 5 个标准 QML 模块（只需在 CMake 链接 LunkitUIplugin 即可一站式引入全部子模块）：
#   - import LunkitUI              （CustStyle 主题单例、图标资源、LkTreeFilterProxyModel / LkVagueFilterProxyModel / LkSampleTreeModel、拼音工具）
#   - import LunkitUI.Controls     （按钮、复选、单选、开关、下拉、步进器、标签栏、菜单、输入框、气泡提示等 25 个基础控件）
#   - import LunkitUI.Components   （日期时间、级联选择、多选/搜索下拉、分段按钮、翻页、IP 输入、取色器、文件选择、逻辑编辑器、带标签表单项等 27 个复合组件）
#   - import LunkitUI.Popup        （消息/警告/错误/二次确认弹窗、模态配置窗、非模态窗、悬浮轻提示、加载遮罩等 12 个弹窗组件）
#   - import LunkitUI.Views        （数据表、表格视图、多级树视图、列表视图、折叠抽屉、分栏与滚动容器等 10 个视图组件）
# ============================================================

find_package(Qt6 6.6 REQUIRED COMPONENTS
    Core Gui Qml Quick QuickControls2 Core5Compat
)

set_source_files_properties(qml/CustStyle.qml PROPERTIES
    QT_QML_SINGLETON_TYPE TRUE
    QT_RESOURCE_ALIAS CustStyle.qml
)

qt_add_library(LunkitUI STATIC)
qt_add_qml_module(LunkitUI
    URI LunkitUI
    VERSION 1.0
    PLUGIN_TARGET LunkitUIplugin
    OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/qml/LunkitUI"
    TYPEINFO "plugins.qmltypes"
    QML_FILES
        qml/CustStyle.qml
    SOURCES
        include/LunkitUI/LunkitUI.h
        src/LunkitUI.cpp
        src/ChineseToPinyin.h
        src/ChineseToPinyin.cpp
        src/LkTreeFilterProxyModel.h
        src/LkTreeFilterProxyModel.cpp
        src/LkVagueFilterProxyModel.h
        src/LkVagueFilterProxyModel.cpp
        src/LkSampleTreeModel.h
        src/LkSampleTreeModel.cpp
        src/LkUiInputparminfos.h
        src/LkUiInputparminfos.cpp
        src/LkUiOutputparminfos.h
        src/LkUiOutputparminfos.cpp
    NO_LINT
)

file(GLOB LUNKITUI_ICON_FILES CONFIGURE_DEPENDS
    RELATIVE "${CMAKE_CURRENT_SOURCE_DIR}"
    "${CMAKE_CURRENT_SOURCE_DIR}/assets/icons/*"
)

qt_add_resources(LunkitUI "lunkitui_assets"
    PREFIX "/LunkitUI"
    FILES
        assets/zhtopy.txt
        ${LUNKITUI_ICON_FILES}
)

target_include_directories(LunkitUI
    PUBLIC
        "${CMAKE_CURRENT_SOURCE_DIR}/include"
    PRIVATE
        "${CMAKE_CURRENT_SOURCE_DIR}/src"
)

target_link_libraries(LunkitUI
    PUBLIC
        Qt6::Core
        Qt6::Gui
        Qt6::Qml
        Qt6::Quick
        Qt6::QuickControls2
        Qt6::Core5Compat
)

add_subdirectory(qml/Controls)
add_subdirectory(qml/Components)
add_subdirectory(qml/Popup)
add_subdirectory(qml/Views)

# 一键聚合链接支持：外部工程只需 target_link_libraries(YourApp PRIVATE LunkitUIplugin)
# 即可自动链接 LunkitUI 本体、全部 5 个子模块静态插件、头文件目录及 Qt6::Core5Compat / QuickControls2
if(TARGET LunkitUIplugin)
    target_link_libraries(LunkitUIplugin INTERFACE
        Qt6::Core
        Qt6::Gui
        Qt6::Qml
        Qt6::Quick
        Qt6::QuickControls2
        Qt6::Core5Compat
        LunkitUI
        LunkitUIControlsplugin
        LunkitUIComponentsplugin
        LunkitUIPopupplugin
        LunkitUIViewsplugin
    )
endif()

install(DIRECTORY "${CMAKE_BINARY_DIR}/qml/LunkitUI/"
    DESTINATION qml/LunkitUI
)
install(FILES "${CMAKE_CURRENT_SOURCE_DIR}/qml/CustStyle.qml"
    DESTINATION qml/LunkitUI
)
