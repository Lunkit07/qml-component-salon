pragma Singleton // 声明为单例
import QtQuick
import QtQuick.Controls

QtObject {
    property var popups: []

    // 注册Popup
    function registerPopup(popup) {
        if (!popups.includes(popup)) {
            //console.log("LkPopupManager registerPopup")
            popups.push(popup);
        }
    }

    // 注销Popup
    function unregisterPopup(popup) {
        const index = popups.indexOf(popup);
        if (index !== -1) {
            //console.log("LkPopupManager unregisterPopup")
            popups.splice(index, 1);
        }
    }

    // 关闭除指定外的所有Popup
    function closeAll(exceptPopup) {
        const copy = popups.slice(); // 避免遍历时修改原数组
        //console.log("closeAll(exceptPopup):",copy.length)
        for (let popup of copy) {
            if (popup && popup !== exceptPopup && popup.opened) {
                popup.close();
            }
        }
    }
}
