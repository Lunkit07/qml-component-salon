import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import SalonQt
import "../.."

// CsModel3DViewer 3D 商品模型与材质预览台交互演示与说明页
ControlShowcase {
    id: page
    controlName: "CsModel3DViewer"
    moduleUri: "SalonQt"
    brief: "3D 材质与光影互动展台：支持鼠标 360° 轨道旋转与滚轮缩放，实时调节金属度、粗糙度、灯光与预设材质球"
    demoHeight: 490

    guidePoints: [
        "【360° 自由环绕观察】在左侧 3D 展台中按住鼠标左键任意拖动即可 360° 旋转视角观察顶部与底部细节，滚动鼠标滚轮可推近放大或拉远。",
        "【五款经典材质一键切换】点击右侧预设材质球『镜面不锈钢 / 24K 黄金 / 磨砂陶瓷 / 翡翠玉石 / 珊瑚红漆』，即可直观感受 PBR 物理渲染高光与漫反射差异。",
        "【实时光影滑块精调】切换圆球/立方体/圆柱/圆锥几何造型，拖动『金属度 / 粗糙度 / 灯光亮度』滑块或更换摄影棚背景色，模型表面反光效果即刻响应。"
    ]

    hasSpecialPrerequisite: true
    integrationBadge: "⚠ 必看前置条件：需在 Qt 中安装并部署 Qt Quick 3D 模块"
    prerequisites: [
        "【硬性要求 · 安装并链接 Qt6::Quick3D】本控件内部使用 import QtQuick3D 与 import QtQuick3D.Helpers（OrbitCameraController / ProceduralSkyTextureData），需在 Qt 安装器中勾选 Qt Quick 3D 模块，并在 CMake 中链接 Qt6::Quick3D（windeployqt 打包时需确保扫描包含该控件的 QML 目录）。",
        "【无特殊 main.cpp 限制】默认 QGuiApplication / QApplication 及 Windows 默认 D3D11 或 OpenGL 渲染后端均可直接运行，无需额外 C++ 初始化代码。",
        "【支持单文件复制 / QML_IMPORT_PATH / CMake】既可整模块 import SalonQt，也可单独复制 controls/SalonQt/CsModel3DViewer.qml 到你工程的 QML 同级目录（去掉 import SalonQt）直接使用。"
    ]
    hostSetupCode: `# --- 1. CMakeLists.txt ---
find_package(Qt6 6.6 REQUIRED COMPONENTS Core Gui Qml Quick QuickControls2 Quick3D)
add_subdirectory(3rdparty/qml-component-salon)
target_link_libraries(YourApp PRIVATE SalonQtplugin Qt6::Quick3D)

# --- 2. 若用 qml.exe 免编译直接预览（前提：本机 Qt 已安装 Qt Quick 3D） ---
# qml.exe -I "<qml-component-salon>/install/ninja-release/qml" YourModel3DPage.qml`

    codeExample: `import QtQuick
import SalonQt   // 若仅单文件复制 CsModel3DViewer.qml 到同目录，删掉本行即可

// ⚠ 前置提醒：本机 Qt 需安装 Qt Quick 3D 模块，CMake 工程需链接 Qt6::Quick3D
CsModel3DViewer {
    id: viewer3D
    width: 520; height: 420   // 若作为子组件铺满父容器，可改为 anchors.fill: parent
    shape: "sphere"           // "sphere" | "cube" | "cylinder" | "cone"
    modelColor: "#fbbf24"     // 24K 黄金基色
    metalness: 0.95           // 金属度 0~1
    roughness: 0.14           // 粗糙度 0~1（越小越像镜面）
    lightIntensity: 1.25      // 展台灯光强度
    autoRotate: true          // 自动匀速旋转展示
    backgroundColor: "#0f172a"
}`

    apiList: [
        { name: "shape", kind: "属性 (string)", desc: "展示几何形状：\"sphere\"（球体）| \"cube\"（立方体）| \"cylinder\"（圆柱）| \"cone\"（圆锥）" },
        { name: "modelColor", kind: "属性 (color)", desc: "PBR 材质基础颜色（PrincipledMaterial.baseColor），同时联动展台底座装饰环" },
        { name: "metalness", kind: "属性 (real)", desc: "材质金属度（0.0 为非金属陶瓷/塑料，1.0 为纯金属镜面反射）" },
        { name: "roughness", kind: "属性 (real)", desc: "材质表面粗糙度（0.0 为光滑镜面高光，1.0 为哑光磨砂漫反射）" },
        { name: "lightIntensity", kind: "属性 (real)", desc: "展台多光源与环境光探针总亮度系数（建议范围 0.2 ~ 3.0）" },
        { name: "autoRotate", kind: "属性 (bool)", desc: "是否开启展品自动 360° 匀速水平旋转展示" },
        { name: "backgroundColor", kind: "属性 (color)", desc: "3D 展台摄影棚背景底色" },
        { name: "resetCamera()", kind: "方法", desc: "将轨道相机旋转角与缩放距离恢复至初始正面俯视机位" }
    ]

    property string currentPresetName: "24K 黄金"

    readonly property var materialPresets: [
        { name: "镜面不锈钢", color: "#d8dee9", metal: 0.96, rough: 0.07 },
        { name: "24K 黄金",   color: "#fbbf24", metal: 0.95, rough: 0.14 },
        { name: "磨砂陶瓷",   color: "#f1f5f9", metal: 0.04, rough: 0.62 },
        { name: "翡翠玉石",   color: "#10b981", metal: 0.12, rough: 0.20 },
        { name: "珊瑚红漆",   color: "#ef4444", metal: 0.28, rough: 0.12 }
    ]

    function applyPreset(p) {
        currentPresetName = p.name
        viewer.modelColor = p.color
        viewer.metalness = p.metal
        viewer.roughness = p.rough
        metalSlider.value = p.metal
        roughSlider.value = p.rough
        page.lastEvent = "已切换预设材质【" + p.name + "】-> color=" + p.color + ", metalness=" + p.metal + ", roughness=" + p.rough
    }

    RowLayout {
        anchors.fill: parent
        spacing: 14

        // ---------------- 左侧：3D 商品模型互动展台 ----------------
        CsModel3DViewer {
            id: viewer
            Layout.fillWidth: true
            Layout.fillHeight: true
            shape: "sphere"
            modelColor: "#fbbf24"
            metalness: 0.95
            roughness: 0.14
            lightIntensity: 1.25
            autoRotate: true
            backgroundColor: "#0f172a"
        }

        // ---------------- 右侧：材质、造型与灯光实时控制面板 ----------------
        Rectangle {
            Layout.preferredWidth: 356
            Layout.fillHeight: true
            radius: 12
            color: "#f8fafc"
            border.color: "#e2e8f0"

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 10

                Text {
                    text: "🎛 3D 材质与光影控制面板"
                    font.pixelSize: 15
                    font.bold: true
                    color: "#0f172a"
                }

                // 1. 几何造型切换
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 5
                    Text { text: "① 选择几何形状："; font.pixelSize: 12; font.bold: true; color: "#334155" }
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6
                        Repeater {
                            model: [
                                { key: "sphere",   label: "🌐 圆球" },
                                { key: "cube",     label: "🧊 立方体" },
                                { key: "cylinder", label: "🛢 圆柱" },
                                { key: "cone",     label: "🔺 圆锥" }
                            ]
                            delegate: Button {
                                required property var modelData
                                Layout.fillWidth: true
                                implicitHeight: 30
                                text: modelData.label
                                highlighted: viewer.shape === modelData.key
                                onClicked: {
                                    viewer.shape = modelData.key
                                    page.lastEvent = "已切换 3D 几何形状为：" + modelData.label + " (shape = \"" + modelData.key + "\")"
                                }
                            }
                        }
                    }
                }

                // 2. 五款预设材质球
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 5
                    Text { text: "② 一键体验预设材质球："; font.pixelSize: 12; font.bold: true; color: "#334155" }

                    Flow {
                        Layout.fillWidth: true
                        spacing: 6

                        Repeater {
                            model: page.materialPresets
                            delegate: Rectangle {
                                required property var modelData
                                readonly property bool active: page.currentPresetName === modelData.name
                                height: 30
                                width: presetRow.implicitWidth + 16
                                radius: 15
                                color: active ? "#dbeafe" : "#ffffff"
                                border.color: active ? "#2563eb" : "#cbd5e1"
                                border.width: active ? 1.5 : 1

                                Row {
                                    id: presetRow
                                    anchors.centerIn: parent
                                    spacing: 6
                                    Rectangle {
                                        width: 14
                                        height: 14
                                        radius: 7
                                        anchors.verticalCenter: parent.verticalCenter
                                        color: modelData.color
                                        border.color: "#64748b"
                                        border.width: 0.8
                                    }
                                    Text {
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: modelData.name
                                        font.pixelSize: 12
                                        font.bold: active
                                        color: active ? "#1d4ed8" : "#334155"
                                    }
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: page.applyPreset(parent.modelData)
                                }
                            }
                        }
                    }
                }

                Rectangle { Layout.fillWidth: true; height: 1; color: "#e2e8f0" }

                // 3. 金属度 / 粗糙度 / 灯光亮度滑块
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2
                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: "金属度 (metalness)"; font.pixelSize: 12; font.bold: true; color: "#334155" }
                        Item { Layout.fillWidth: true }
                        Text { text: viewer.metalness.toFixed(2); font.family: "Consolas"; font.pixelSize: 12; color: "#2563eb" }
                    }
                    Slider {
                        id: metalSlider
                        Layout.fillWidth: true
                        from: 0.0
                        to: 1.0
                        value: 0.95
                        onMoved: {
                            viewer.metalness = value
                            page.currentPresetName = ""
                            page.lastEvent = "调节材质金属度 metalness = " + value.toFixed(2)
                        }
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2
                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: "粗糙度 (roughness)"; font.pixelSize: 12; font.bold: true; color: "#334155" }
                        Item { Layout.fillWidth: true }
                        Text { text: viewer.roughness.toFixed(2); font.family: "Consolas"; font.pixelSize: 12; color: "#2563eb" }
                    }
                    Slider {
                        id: roughSlider
                        Layout.fillWidth: true
                        from: 0.0
                        to: 1.0
                        value: 0.14
                        onMoved: {
                            viewer.roughness = value
                            page.currentPresetName = ""
                            page.lastEvent = "调节材质粗糙度 roughness = " + value.toFixed(2)
                        }
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2
                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: "灯光亮度 (lightIntensity)"; font.pixelSize: 12; font.bold: true; color: "#334155" }
                        Item { Layout.fillWidth: true }
                        Text { text: viewer.lightIntensity.toFixed(2); font.family: "Consolas"; font.pixelSize: 12; color: "#2563eb" }
                    }
                    Slider {
                        id: lightSlider
                        Layout.fillWidth: true
                        from: 0.2
                        to: 2.8
                        value: 1.25
                        onMoved: {
                            viewer.lightIntensity = value
                            page.lastEvent = "调节展台灯光亮度 lightIntensity = " + value.toFixed(2)
                        }
                    }
                }

                // 4. 摄影棚底色 & 自动旋转开关
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    Text { text: "展厅底色："; font.pixelSize: 12; color: "#475569" }
                    Repeater {
                        model: ["#0f172a", "#1e293b", "#312e81", "#e2e8f0"]
                        delegate: Rectangle {
                            required property string modelData
                            width: 22
                            height: 22
                            radius: 11
                            color: modelData
                            border.color: String(viewer.backgroundColor) === modelData ? "#2563eb" : "#94a3b8"
                            border.width: String(viewer.backgroundColor) === modelData ? 2.5 : 1
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    viewer.backgroundColor = parent.modelData
                                    page.lastEvent = "切换展台背景底色为 " + parent.modelData
                                }
                            }
                        }
                    }
                    Item { Layout.fillWidth: true }
                    Switch {
                        text: "自动旋转"
                        checked: viewer.autoRotate
                        onToggled: {
                            viewer.autoRotate = checked
                            page.lastEvent = "设置展台自动旋转 autoRotate = " + checked
                        }
                    }
                }

                Item { Layout.fillHeight: true }

                Button {
                    Layout.fillWidth: true
                    implicitHeight: 32
                    text: "↺ 重置相机视角"
                    onClicked: {
                        viewer.resetCamera()
                        page.lastEvent = "调用 CsModel3DViewer.resetCamera() 恢复初始正面视角"
                    }
                }
            }
        }
    }
}
