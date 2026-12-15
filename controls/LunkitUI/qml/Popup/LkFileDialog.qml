import QtQuick.Dialogs

FileDialog {
    id: fileDialog
    function getLocalPath() {
        var str = fileDialog.currentFile.toString()
        if(str !== '') {
            var regStr = "file:///"
            if(Qt.platform.os !== "windows") {
                regStr = "file://"
            }
            var temp = str.replace(regStr ,"")
            return temp
        }
        return ""
    }
}
