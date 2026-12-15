pragma Singleton
import QtQml

// 只转发提示请求，显示实例由主窗口持有，不绑定业务页面的生命周期。
QtObject {
    signal notificationRequested(string status, string message)

    function success(message) {
        notificationRequested("SUCCESS", message)
    }

    function warning(message) {
        notificationRequested("WARNING", message)
    }

    function error(message) {
        notificationRequested("ERROR", message)
    }

    function info(message) {
        notificationRequested("MESSAGE", message)
    }
}
