pragma Singleton
import QtQml

// 只记录相机画布的可见性与帧展示结果，图像来源仍由业务服务管理。
QtObject {
    property var canvas: null
    readonly property bool available: canvas !== null
    property string frameToken: ""
    // 0：无结果；1：就绪；2：加载失败；3：加载超时。
    property int frameStatus: 0

    signal frameReported(string token, int status)

    function attach(owner) {
        if (canvas === owner)
            return
        frameToken = ""
        frameStatus = 0
        canvas = owner
    }

    function detach(owner) {
        if (canvas !== owner)
            return
        frameToken = ""
        frameStatus = 0
        canvas = null
    }

    function report(owner, token, status) {
        if (canvas !== owner || token === "")
            return
        frameToken = token
        frameStatus = status
        frameReported(token, status)
    }
}
