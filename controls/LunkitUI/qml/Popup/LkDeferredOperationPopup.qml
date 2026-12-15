import QtQuick
import QtQuick.Controls
import QtQuick.Window

// 命令只暂存在界面层，遮罩绘制完成后执行一次，不参与业务保存和 SDK 操作。
LkLoadingPopup {
    id: control
    property bool active: false
    // 工程设置使用自身的模态锁，避免全局文件占用让缺陷表提前退出编辑。
    property bool trackFileOperation: true
    property var operationWindow: parent ? parent.Window.window : null
    property int operationToken: 0
    property int framesRemaining: 0
    property int generation: 0
    property var pendingExecution: null
    property bool executionStarted: false
    signal executionCancelled()

    parent: Overlay.overlay
    width: parent ? parent.width : 0
    height: parent ? parent.height : 0
    x: 0
    y: 0
    padding: 0
    z: 10003
    focus: true
    dim: false
    enter: Transition {}
    exit: Transition {}

    function resetOperation() {
        generation += 1
        pendingExecution = null
        framesRemaining = 0
        executionStarted = false
        close()
        if (operationToken !== 0) {
            LkFileOperationState.release(operationToken)
            operationToken = 0
        }
    }

    // 同步遮罩的占用状态，关闭时释放已有令牌并清空待执行操作。无入参、无返回值。
    function syncActive() {
        if (active) {
            if (trackFileOperation && operationToken === 0)
                operationToken = LkFileOperationState.acquire()
        } else {
            resetOperation()
        }
    }

    function begin(execution) {
        if (!active || pendingExecution !== null || executionStarted)
            return
        if (!operationWindow) {
            executionCancelled()
            return
        }
        pendingExecution = execution
        generation += 1
        open()
    }

    function executePending(expectedGeneration) {
        if (!active || generation !== expectedGeneration || pendingExecution === null)
            return
        const execution = pendingExecution
        // 执行前消费命令，绘制重入和延迟通知都不能重复提交。
        pendingExecution = null
        executionStarted = true
        execution()
    }

    onActiveChanged: syncActive()
    Component.onCompleted: syncActive()
    Component.onDestruction: {
        const cancelPending = active && !executionStarted
        resetOperation()
        if (cancelPending)
            executionCancelled()
    }
    onOpened: {
        // 跳过可能已经排队的上一帧通知，沿用顶部保存的两帧绘制等待。
        framesRemaining = 2
        if (operationWindow)
            operationWindow.update()
    }

    Connections {
        target: control.operationWindow
        enabled: control.opened && control.framesRemaining > 0
        function onFrameSwapped() {
            control.framesRemaining -= 1
            if (control.framesRemaining === 0)
                Qt.callLater(control.executePending, control.generation)
            else if (control.operationWindow)
                control.operationWindow.update()
        }
    }
}
