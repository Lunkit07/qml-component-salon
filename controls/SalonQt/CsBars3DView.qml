import QtQuick
import QtDataVisualization

// ============================================================================
// CsBars3DView —— 3D 立体柱状图与 3D 山峰波浪曲面切换组件（所属模块：SalonQt）
// 支持鼠标左键/右键拖拽旋转视角、滚轮缩放、点击选中柱体、实时修改单格高度
// ============================================================================
Rectangle {
    id: root

    implicitWidth: 640
    implicitHeight: 400

    property string viewMode: "bars"    // "bars" | "surface"
    property var rowLabels: ["北京", "上海", "广州", "深圳"]
    property var columnLabels: ["第1季度", "第2季度", "第3季度", "第4季度"]
    property var dataMatrix: [
        [135, 162, 178, 215],
        [158, 185, 210, 248],
        [118, 140, 165, 192],
        [142, 168, 195, 232]
    ]
    property string valueUnit: "万元"

    property real _camRotX: -35.0
    property real _camRotY: 28.0
    property real _camZoom: 118.0
    property real _axisMax: 280.0

    readonly property int _surfSubdiv: 4
    property var _surfRowCats: []
    property var _surfColCats: []

    signal barSelected(string rowLabel, string colLabel, real value)

    radius: 10
    color: "#ffffff"
    border.color: "#e2e8f0"
    border.width: 1
    clip: true

    ListModel { id: barModel }
    ListModel { id: surfaceModel }

    function _cellValue(r, c) {
        const m = root.dataMatrix || []
        if (r >= 0 && r < m.length && m[r] && c >= 0 && c < m[r].length)
            return Number(m[r][c]) || 0
        return 0
    }

    function _recalcAxisMax() {
        let maxV = 50
        const m = root.dataMatrix || []
        for (let r = 0; r < m.length; ++r) {
            const row = m[r] || []
            for (let c = 0; c < row.length; ++c) {
                const v = Number(row[c]) || 0
                if (v > maxV) maxV = v
            }
        }
        root._axisMax = Math.ceil(maxV * 1.16 / 20) * 20
    }

    function _smoothInterpolate(fz, fx) {
        const rows = Math.max(1, (root.rowLabels || []).length)
        const cols = Math.max(1, (root.columnLabels || []).length)
        const r0 = Math.max(0, Math.min(rows - 1, Math.floor(fz)))
        const r1 = Math.max(0, Math.min(rows - 1, r0 + 1))
        const c0 = Math.max(0, Math.min(cols - 1, Math.floor(fx)))
        const c1 = Math.max(0, Math.min(cols - 1, c0 + 1))

        const tz = (1.0 - Math.cos((fz - r0) * Math.PI)) * 0.5
        const tx = (1.0 - Math.cos((fx - c0) * Math.PI)) * 0.5

        const v00 = _cellValue(r0, c0)
        const v01 = _cellValue(r0, c1)
        const v10 = _cellValue(r1, c0)
        const v11 = _cellValue(r1, c1)

        const top = v00 * (1.0 - tx) + v01 * tx
        const bot = v10 * (1.0 - tx) + v11 * tx
        return top * (1.0 - tz) + bot * tz
    }

    function _rebuildModels() {
        _recalcAxisMax()
        const rList = root.rowLabels || []
        const cList = root.columnLabels || []
        const R = rList.length
        const C = cList.length

        barModel.clear()
        for (let r = 0; r < R; ++r) {
            for (let c = 0; c < C; ++c) {
                barModel.append({
                    rowName: String(rList[r]),
                    colName: String(cList[c]),
                    val: _cellValue(r, c)
                })
            }
        }

        surfaceModel.clear()
        if (R >= 2 && C >= 2) {
            const sub = root._surfSubdiv
            const gR = (R - 1) * sub + 1
            const gC = (C - 1) * sub + 1
            const rCats = []
            const cCats = []
            for (let i = 0; i < gR; ++i)
                rCats.push("R" + (100 + i))
            for (let j = 0; j < gC; ++j)
                cCats.push("C" + (100 + j))
            root._surfRowCats = rCats
            root._surfColCats = cCats

            for (let gi = 0; gi < gR; ++gi) {
                const fz = gi / sub
                for (let gj = 0; gj < gC; ++gj) {
                    const fx = gj / sub
                    surfaceModel.append({
                        rKey: rCats[gi],
                        cKey: cCats[gj],
                        xPos: fx,
                        yPos: _smoothInterpolate(fz, fx),
                        zPos: fz
                    })
                }
            }
        }
    }

    function _updateSurfaceHeightsOnly() {
        const R = (root.rowLabels || []).length
        const C = (root.columnLabels || []).length
        if (R < 2 || C < 2)
            return
        const sub = root._surfSubdiv
        const gR = (R - 1) * sub + 1
        const gC = (C - 1) * sub + 1
        if (surfaceModel.count !== gR * gC) {
            _rebuildModels()
            return
        }
        let idx = 0
        for (let gi = 0; gi < gR; ++gi) {
            const fz = gi / sub
            for (let gj = 0; gj < gC; ++gj) {
                const fx = gj / sub
                surfaceModel.setProperty(idx, "yPos", _smoothInterpolate(fz, fx))
                idx++
            }
        }
    }

    function setCellValue(rowIdx, colIdx, val) {
        const R = (root.rowLabels || []).length
        const C = (root.columnLabels || []).length
        if (rowIdx < 0 || rowIdx >= R || colIdx < 0 || colIdx >= C)
            return false
        const num = Number(val)
        if (isNaN(num))
            return false

        const nextMat = []
        for (let r = 0; r < R; ++r) {
            const srcRow = (root.dataMatrix && root.dataMatrix[r]) ? root.dataMatrix[r] : []
            const copyRow = []
            for (let c = 0; c < C; ++c) {
                copyRow.push((r === rowIdx && c === colIdx) ? num : (Number(srcRow[c]) || 0))
            }
            nextMat.push(copyRow)
        }
        root._updatingSingleCell = true
        root.dataMatrix = nextMat
        root._updatingSingleCell = false

        _recalcAxisMax()
        const flatIdx = rowIdx * C + colIdx
        if (flatIdx >= 0 && flatIdx < barModel.count)
            barModel.setProperty(flatIdx, "val", num)
        _updateSurfaceHeightsOnly()
        return true
    }

    property bool _updatingSingleCell: false

    function resetCamera() {
        root._camRotX = -35.0
        root._camRotY = 28.0
        root._camZoom = 118.0
        if (graphLoader.item && graphLoader.item.applyCamera)
            graphLoader.item.applyCamera()
    }

    onRowLabelsChanged: _rebuildModels()
    onColumnLabelsChanged: _rebuildModels()
    onDataMatrixChanged: {
        if (!root._updatingSingleCell)
            _rebuildModels()
    }
    Component.onCompleted: _rebuildModels()

    Loader {
        id: graphLoader
        anchors.fill: parent
        anchors.margins: 2
        sourceComponent: root.viewMode === "surface" ? surfaceGraphComp : barsGraphComp
        onLoaded: {
            if (item && item.applyCamera)
                item.applyCamera()
        }
    }

    // 支持鼠标左键按住直接拖拽 360° 旋转视角（单击不拖拽时仍保留原生点选柱体能力）
    DragHandler {
        id: leftOrbitDrag
        target: null
        acceptedButtons: Qt.LeftButton
        property real startRotX: -35.0
        property real startRotY: 28.0

        onActiveChanged: {
            if (active && graphLoader.item && graphLoader.item.scene && graphLoader.item.scene.activeCamera) {
                startRotX = graphLoader.item.scene.activeCamera.xRotation
                startRotY = graphLoader.item.scene.activeCamera.yRotation
            }
        }
        onTranslationChanged: {
            if (active && graphLoader.item && graphLoader.item.scene && graphLoader.item.scene.activeCamera) {
                const cam = graphLoader.item.scene.activeCamera
                cam.xRotation = startRotX - translation.x * 0.45
                cam.yRotation = Math.max(6.0, Math.min(84.0, startRotY + translation.y * 0.35))
                root._camRotX = cam.xRotation
                root._camRotY = cam.yRotation
            }
        }
    }

    // ---------------- 1. 3D 立体柱状图组件 ----------------
    Component {
        id: barsGraphComp
        Bars3D {
            id: barsGraph
            barThickness: 0.75
            barSpacing: Qt.size(0.35, 0.35)

            function applyCamera() {
                scene.activeCamera.xRotation = root._camRotX
                scene.activeCamera.yRotation = root._camRotY
                scene.activeCamera.zoomLevel = root._camZoom
            }

            theme: Theme3D {
                type: Theme3D.ThemeQt
                backgroundEnabled: true
                gridEnabled: true
                labelBorderEnabled: false
                windowColor: "#ffffff"
                backgroundColor: "#f8fafc"
                gridLineColor: "#cbd5e1"
            }

            rowAxis: CategoryAxis3D {
                labels: root.rowLabels
                title: "城市门店"
                titleVisible: true
            }

            columnAxis: CategoryAxis3D {
                labels: root.columnLabels
                title: "季度"
                titleVisible: true
            }

            valueAxis: ValueAxis3D {
                min: 0
                max: root._axisMax
                segmentCount: 5
                labelFormat: "%.0f " + root.valueUnit
                title: "销量 (" + root.valueUnit + ")"
                titleVisible: true
            }

            Bar3DSeries {
                id: mainBarSeries
                mesh: Bar3DSeries.MeshBevelBar
                itemLabelFormat: "@rowLabel · @colLabel: @valueLabel"
                colorStyle: Theme3D.ColorStyleRangeGradient
                baseGradient: ColorGradient {
                    ColorGradientStop { position: 0.0; color: "#2563eb" }
                    ColorGradientStop { position: 0.55; color: "#06b6d4" }
                    ColorGradientStop { position: 1.0; color: "#f59e0b" }
                }

                ItemModelBarDataProxy {
                    itemModel: barModel
                    rowRole: "rowName"
                    columnRole: "colName"
                    valueRole: "val"
                    rowCategories: root.rowLabels
                    columnCategories: root.columnLabels
                }

                onSelectedBarChanged: {
                    const r = Math.round(selectedBar.x)
                    const c = Math.round(selectedBar.y)
                    if (r >= 0 && r < root.rowLabels.length && c >= 0 && c < root.columnLabels.length) {
                        root.barSelected(root.rowLabels[r], root.columnLabels[c], root._cellValue(r, c))
                    }
                }
            }
        }
    }

    // ---------------- 2. 3D 山峰波浪曲面组件 ----------------
    Component {
        id: surfaceGraphComp
        Surface3D {
            id: surfGraph

            function applyCamera() {
                scene.activeCamera.xRotation = root._camRotX
                scene.activeCamera.yRotation = root._camRotY
                scene.activeCamera.zoomLevel = root._camZoom
            }

            theme: Theme3D {
                type: Theme3D.ThemeQt
                backgroundEnabled: true
                gridEnabled: true
                labelBorderEnabled: false
                windowColor: "#ffffff"
                backgroundColor: "#f8fafc"
                gridLineColor: "#cbd5e1"
            }

            axisX: ValueAxis3D {
                min: 0
                max: Math.max(1, (root.columnLabels ? root.columnLabels.length : 2) - 1)
                segmentCount: Math.max(1, (root.columnLabels ? root.columnLabels.length : 2) - 1)
                labelFormat: "Q%.0f"
                title: "季度轴 (Q1 ~ Q4)"
                titleVisible: true
            }

            axisY: ValueAxis3D {
                min: 0
                max: root._axisMax
                segmentCount: 5
                labelFormat: "%.0f " + root.valueUnit
                title: "销量峰值 (" + root.valueUnit + ")"
                titleVisible: true
            }

            axisZ: ValueAxis3D {
                min: 0
                max: Math.max(1, (root.rowLabels ? root.rowLabels.length : 2) - 1)
                segmentCount: Math.max(1, (root.rowLabels ? root.rowLabels.length : 2) - 1)
                labelFormat: "%.0f"
                title: "城市轴 (0=北京..3=深圳)"
                titleVisible: true
            }

            Surface3DSeries {
                drawMode: Surface3DSeries.DrawSurfaceAndWireframe
                flatShadingEnabled: false
                colorStyle: Theme3D.ColorStyleRangeGradient
                baseGradient: ColorGradient {
                    ColorGradientStop { position: 0.0; color: "#1d4ed8" }
                    ColorGradientStop { position: 0.45; color: "#10b981" }
                    ColorGradientStop { position: 0.80; color: "#f59e0b" }
                    ColorGradientStop { position: 1.0; color: "#ef4444" }
                }

                ItemModelSurfaceDataProxy {
                    itemModel: surfaceModel
                    rowRole: "rKey"
                    columnRole: "cKey"
                    xPosRole: "xPos"
                    yPosRole: "yPos"
                    zPosRole: "zPos"
                    rowCategories: root._surfRowCats
                    columnCategories: root._surfColCats
                }

                onSelectedPointChanged: {
                    if (selectedPoint.x >= 0 && selectedPoint.y >= 0) {
                        const r = Math.min(root.rowLabels.length - 1, Math.round(selectedPoint.x / root._surfSubdiv))
                        const c = Math.min(root.columnLabels.length - 1, Math.round(selectedPoint.y / root._surfSubdiv))
                        if (r >= 0 && c >= 0)
                            root.barSelected(root.rowLabels[r], root.columnLabels[c], root._cellValue(r, c))
                    }
                }
            }
        }
    }

    // 右上角轻量操作提示浮标
    Rectangle {
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 10
        height: 24
        width: tipTxt.implicitWidth + 16
        radius: 12
        color: "#dd0f172a"

        Text {
            id: tipTxt
            anchors.centerIn: parent
            text: "🖱 左键拖拽旋转 · 滚轮缩放 · 单击柱体查看详情"
            font.pixelSize: 11
            color: "#f8fafc"
        }
    }
}
