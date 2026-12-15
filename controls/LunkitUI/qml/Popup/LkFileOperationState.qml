pragma Singleton
import QtQml

// 仅汇总界面文件操作的占用，实际保存生命周期仍由业务服务管理。
QtObject {
    readonly property bool busy: activeTokens.length > 0
    property int nextToken: 1
    property var activeTokens: []

    // 每个加载组件持有独立标识，避免一个页面结束时清除另一个页面的占用。
    function acquire() {
        const token = nextToken++
        activeTokens = activeTokens.concat([token])
        return token
    }

    function release(token) {
        activeTokens = activeTokens.filter(function(value) { return value !== token })
    }
}
