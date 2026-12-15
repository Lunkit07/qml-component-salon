cmake_minimum_required(VERSION 3.21)

# 从 src/version.h 自动同步工程版本号（单一数据源），确保 CMake / C++ / RC / 安装包版本号严格一致
set(_SALON_VERSION "1.0.0")
if(EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/src/version.h")
    file(READ "${CMAKE_CURRENT_SOURCE_DIR}/src/version.h" _salon_ver_header)
    string(REGEX MATCH "#define[ \t]+APP_VER_MAJOR[ \t]+([0-9]+)" _ "${_salon_ver_header}")
    set(_v_major "${CMAKE_MATCH_1}")
    string(REGEX MATCH "#define[ \t]+APP_VER_MINOR[ \t]+([0-9]+)" _ "${_salon_ver_header}")
    set(_v_minor "${CMAKE_MATCH_1}")
    string(REGEX MATCH "#define[ \t]+APP_VER_PATCH[ \t]+([0-9]+)" _ "${_salon_ver_header}")
    set(_v_patch "${CMAKE_MATCH_1}")
    if(NOT "${_v_major}" STREQUAL "" AND NOT "${_v_minor}" STREQUAL "" AND NOT "${_v_patch}" STREQUAL "")
        set(_SALON_VERSION "${_v_major}.${_v_minor}.${_v_patch}")
    endif()
endif()

project(qml-component-salon VERSION ${_SALON_VERSION} LANGUAGES C CXX)

if(EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/src/version.h")
    set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS "${CMAKE_CURRENT_SOURCE_DIR}/src/version.h")
endif()

# ============================================================
# qml-component-salon —— 可直接 import 复用的 QML 控件库 + 交互演示沙龙
#
# 对外提供三个标准 QML 模块族（其他项目可通过 add_subdirectory 或 QML_IMPORT_PATH 直接引入）：
#   1. import SalonQt       —— 基于 Qt 自带能力封装的通用业务控件库
#   2. import SalonFluent   —— 基于开源 FluentUI 封装的现代风格控件库（同时提供 import FluentUI）
#   3. import LunkitUI.*    —— LunkitUI 桌面工作台控件库（含 Controls / Components / Popup / Views 子模块）
#
# 构建环境基线：Qt 6.6.2 msvc2019_64 / VS2019 / Ninja
# ============================================================

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

if(MSVC)
    add_compile_options(/FS /utf-8)
endif()

option(COMPONENT_SALON_BUILD_GALLERY "Build qml-component-salon interactive showcase app" ${PROJECT_IS_TOP_LEVEL})

if(PROJECT_IS_TOP_LEVEL)
    set(CMAKE_RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin")
    set(CMAKE_LIBRARY_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin")
    set(CMAKE_ARCHIVE_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/lib")
endif()

find_package(Qt6 6.6 REQUIRED COMPONENTS
    Core Gui Widgets Qml Quick QuickControls2 Svg PrintSupport Core5Compat
)
qt_standard_project_setup(REQUIRES 6.6)
qt_policy(SET QTP0001 NEW)

# ============================================================
# 1. 开源基础库 FluentUI（MIT, URI: FluentUI）
# ============================================================
set(FLUENTUI_BUILD_STATIC_LIB ON CACHE BOOL "Build FluentUI as static library" FORCE)
set(FLUENTUI_BUILD_EXAMPLES OFF CACHE BOOL "" FORCE)
find_package(QT NAMES Qt6 REQUIRED COMPONENTS Core)
add_subdirectory(3rdparty/FluentUI/src EXCLUDE_FROM_ALL)
if(TARGET fluentui)
    if(MSVC)
        target_compile_options(fluentui PRIVATE /W0)
    endif()
    # 向链接 fluentui / SalonFluentplugin 的下游工程自动传递头文件目录与静态库宏
    target_include_directories(fluentui PUBLIC
        "${CMAKE_CURRENT_SOURCE_DIR}/3rdparty/FluentUI/src"
    )
    target_compile_definitions(fluentui PUBLIC FLUENTUI_BUILD_STATIC_LIB)
endif()

# ============================================================
# 2. 可复用控件库模块：SalonQt、SalonFluent 与 LunkitUI
# ============================================================
add_subdirectory(controls/SalonQt)
add_subdirectory(controls/SalonFluent)
add_subdirectory(controls/LunkitUI)

# 作为子目录被外部工程 add_subdirectory 引入时，自动将 QML 模块构建目录导出到父作用域 QML_IMPORT_PATH，
# 使外部工程的 qt_add_qml_module / qmlimportscanner 与 IDE 代码补全无需额外手动配置 IMPORT_PATH。
set(COMPONENT_SALON_QML_IMPORT_PATHS
    "${CMAKE_BINARY_DIR}/qml"
    "${PROJECT_BINARY_DIR}/3rdparty/FluentUI/src"
)
if(NOT PROJECT_IS_TOP_LEVEL)
    set(_parent_qml_import_path ${QML_IMPORT_PATH})
    list(APPEND _parent_qml_import_path ${COMPONENT_SALON_QML_IMPORT_PATHS})
    list(REMOVE_DUPLICATES _parent_qml_import_path)
    set(QML_IMPORT_PATH "${_parent_qml_import_path}" PARENT_SCOPE)
    set(COMPONENT_SALON_QML_IMPORT_PATHS "${COMPONENT_SALON_QML_IMPORT_PATHS}" PARENT_SCOPE)
endif()

# ============================================================
# 3. 控件沙龙演示程序（作为真实调用方通过 import SalonQt / SalonFluent 使用所有控件）
# ============================================================
if(COMPONENT_SALON_BUILD_GALLERY)
    find_package(Qt6 6.6 REQUIRED COMPONENTS Charts DataVisualization Quick3D)

    set(GALLERY_WIN_RC "")
    if(WIN32)
        set(GALLERY_WIN_RC src/version.rc)
    endif()

    qt_add_executable(ComponentSalon WIN32
        src/main.cpp
        src/version.h
        ${GALLERY_WIN_RC}
    )
    set_target_properties(ComponentSalon PROPERTIES
        OUTPUT_NAME "qml-component-salon"
    )

    qt_add_resources(ComponentSalon "salon_app_assets"
        PREFIX "/salon_app"
        BASE "src"
        FILES
            src/app.ico
    )

    file(GLOB_RECURSE GALLERY_QML_FILES CONFIGURE_DEPENDS
        RELATIVE "${CMAKE_CURRENT_SOURCE_DIR}"
        "${CMAKE_CURRENT_SOURCE_DIR}/gallery/*.qml"
        "${CMAKE_CURRENT_SOURCE_DIR}/gallery/*.js"
    )

    qt_add_qml_module(ComponentSalon
        URI ComponentSalon
        VERSION 1.0
        QML_FILES ${GALLERY_QML_FILES}
        IMPORT_PATH
            "${CMAKE_BINARY_DIR}/qml"
            "${CMAKE_BINARY_DIR}/3rdparty/FluentUI/src"
        NO_LINT
    )

    target_include_directories(ComponentSalon PRIVATE
        "${CMAKE_CURRENT_SOURCE_DIR}/3rdparty/FluentUI/src"
    )

    target_link_libraries(ComponentSalon PRIVATE
        Qt6::Core
        Qt6::Gui
        Qt6::Widgets
        Qt6::Qml
        Qt6::Quick
        Qt6::QuickControls2
        Qt6::Svg
        Qt6::Charts
        Qt6::DataVisualization
        Qt6::Quick3D
        Qt6::Core5Compat
        SalonQtplugin
        SalonFluentplugin
        fluentuiplugin
        LunkitUIplugin
    )

    target_compile_definitions(ComponentSalon PRIVATE
        QT_MESSAGELOGCONTEXT
        FLUENTUI_BUILD_STATIC_LIB
    )

    install(TARGETS ComponentSalon
        RUNTIME DESTINATION bin
    )
endif()
