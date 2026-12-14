import QtQuick
import QtQuick3D
import QtQuick3D.Helpers

// ============================================================================
// CsModel3DViewer —— 3D 商品几何与 PBR 材质光影预览展台（所属模块：SalonQt）
// 封装 View3D + PerspectiveCamera + OrbitCameraController + 多光源 + PrincipledMaterial
// ============================================================================
Rectangle {
    id: root

    implicitWidth: 520
    implicitHeight: 400

    property string shape: "sphere"         // "sphere" | "cube" | "cylinder" | "cone"
    property color modelColor: "#fbbf24"
    property real metalness: 0.92           // 0.0 ~ 1.0
    property real roughness: 0.14           // 0.0 ~ 1.0
    property bool autoRotate: true
    property real lightIntensity: 1.25
    property color backgroundColor: "#0f172a"

    property real _spinY: 25.0

    radius: 12
    color: root.backgroundColor
    border.color: "#334155"
    border.width: 1
    clip: true

    function resetCamera() {
        cameraOrigin.position = Qt.vector3d(0, -10, 0)
        cameraOrigin.eulerRotation = Qt.vector3d(-15, 25, 0)
        mainCamera.position = Qt.vector3d(0, 0, 300)
    }

    Timer {
        interval: 20
        repeat: true
        running: root.autoRotate && root.visible
        onTriggered: {
            root._spinY = (root._spinY + 0.85) % 360.0
        }
    }

    View3D {
        id: view3d
        anchors.fill: parent
        anchors.margins: 1

        environment: SceneEnvironment {
            clearColor: root.backgroundColor
            backgroundMode: SceneEnvironment.Color
            antialiasingMode: SceneEnvironment.MSAA
            antialiasingQuality: SceneEnvironment.High
            lightProbe: Texture {
                textureData: ProceduralSkyTextureData {}
            }
            probeExposure: Math.max(0.15, root.lightIntensity * 0.78)
        }

        // 轨道相机中心节点 + 透视相机
        Node {
            id: cameraOrigin
            position: Qt.vector3d(0, -10, 0)
            eulerRotation: Qt.vector3d(-15, 25, 0)

            PerspectiveCamera {
                id: mainCamera
                position: Qt.vector3d(0, 0, 300)
                clipNear: 10
                clipFar: 2500
                fieldOfView: 45
            }
        }

        // 主平行光（右上方暖白主光）
        DirectionalLight {
            eulerRotation.x: -36
            eulerRotation.y: -38
            color: "#ffffff"
            brightness: Math.max(0.05, root.lightIntensity * 1.15)
        }

        // 轮廓补光（左后方冷蓝补光，凸显金属边缘高光）
        DirectionalLight {
            eulerRotation.x: -18
            eulerRotation.y: 145
            color: "#bfdbfe"
            brightness: Math.max(0.05, root.lightIntensity * 0.6)
        }

        // 近景高光点光源
        PointLight {
            position: Qt.vector3d(120, 120, 145)
            color: "#fef3c7"
            brightness: Math.max(0.05, root.lightIntensity * 2.2)
        }

        // 顶部展台主体几何模型
        Model {
            id: productModel
            source: {
                if (root.shape === "cube")     return "#Cube"
                if (root.shape === "cylinder") return "#Cylinder"
                if (root.shape === "cone")     return "#Cone"
                return "#Sphere"
            }
            position: Qt.vector3d(0, 2, 0)
            scale: root.shape === "cube"
                   ? Qt.vector3d(1.12, 1.12, 1.12)
                   : Qt.vector3d(1.34, 1.34, 1.34)
            eulerRotation: Qt.vector3d(
                root.shape === "cube" ? 16 : 0,
                root._spinY,
                root.shape === "cube" ? 12 : 0
            )

            materials: [
                PrincipledMaterial {
                    baseColor: root.modelColor
                    metalness: Math.max(0.0, Math.min(1.0, root.metalness))
                    roughness: Math.max(0.0, Math.min(1.0, root.roughness))
                }
            ]
        }

        // 底部圆形精品展台底座
        Model {
            source: "#Cylinder"
            position: Qt.vector3d(0, -78, 0)
            scale: Qt.vector3d(2.15, 0.08, 2.15)
            materials: [
                PrincipledMaterial {
                    baseColor: "#334155"
                    metalness: 0.45
                    roughness: 0.35
                }
            ]
        }

        // 底座同色装饰灯环
        Model {
            source: "#Cylinder"
            position: Qt.vector3d(0, -73.5, 0)
            scale: Qt.vector3d(1.75, 0.02, 1.75)
            materials: [
                PrincipledMaterial {
                    baseColor: root.modelColor
                    metalness: 0.75
                    roughness: 0.18
                }
            ]
        }
    }

    OrbitCameraController {
        anchors.fill: view3d
        origin: cameraOrigin
        camera: mainCamera
    }

    // 底部操作提示条
    Rectangle {
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.margins: 10
        height: 24
        width: hintLabel.implicitWidth + 16
        radius: 12
        color: "#aa0f172a"

        Text {
            id: hintLabel
            anchors.centerIn: parent
            text: "🖱 左键拖拽 360° 环绕观察 · 滚轮远近缩放"
            font.pixelSize: 11
            color: "#e2e8f0"
        }
    }
}
