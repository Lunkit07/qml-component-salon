import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Qt5Compat.GraphicalEffects
import LunkitUI
import LunkitUI.Controls
import LunkitUI.Components
import LunkitUI.Views

Rectangle{
    id:_searchEdit
    width: 200
    height: 32
    implicitWidth: 200
    implicitHeight: 32
    property var filterFun: null
    property LkTreeFilterProxyModel filterModel

    // property alias model: _treeView.model
    property alias popupTreeView: _treeView
    property alias popup: _popupView
    property int popupMaxHeight: 400

    property string placeholderText:"请输入你要搜索的关键字"
    property string iconRole: "iconSource"
    property string textRole: "display"
    property alias text: _textEdit.text
    property var rootWindowContent:ApplicationWindow.contentItem
    signal activated(int index)

    property string keyword: ""
    function clear(){
        _textEdit.clear()
    }
    function searchFun(){
        _treeView.selectionModel.clearCurrentIndex()
        _searchEdit.keyword = _textEdit.text;

        if(typeof _treeView.model.updateInvalidateFilter === "function"){
            _treeView.model.updateInvalidateFilter(_textEdit.text)
        }
        _treeView.expandRecursively()

    }

    function showPopup(){
        searchFun()
        if (!_popupView.visible) {
            _treeView.expandRecursively()
            _treeView.forceLayout()
             updateHeight()
            _popupView.open()
        }
    }

    function updateHeight(){
        // 获取主窗口的宽度和高度
        let windowWidth = rootWindowContent.width
        let windowHeight = rootWindowContent.height

        // 将 Popup 的局部坐标转换为相对于主窗口的全局坐标
        let globalPosition =_searchEdit.mapToItem(rootWindowContent,_popupView.x,_popupView.y)
        let initGlobalPosition =_searchEdit.mapToItem(rootWindowContent,_popupView.x,_textEdit.height+1)
        let showHeight = windowHeight - globalPosition.y //得到popup到底部的空间
        if (showHeight <= _popupView.height) {
            _popupView.y = rootWindowContent.mapToItem(_searchEdit, _popupView.x, windowHeight - _popupView.height).y
        } else if((windowHeight - initGlobalPosition.y) >= _popupView.height){
            _popupView.y=_textEdit.height+1
        }
    }

    LkSearchTextField{
        id:_textEdit
        anchors.fill: parent
        placeholderText:_searchEdit.placeholderText
        onPressed: _searchEdit.showPopup()
        onSig_doSearchHandle: searchFun()
        color: CustStyle.textColorTitle
    }

    Popup{
        id:_popupView
        width: parent.width
        height:Math.min(popupMaxHeight ,_treeView.contentHeight)
        clip: true
        y:_textEdit.height+1
        padding:0


        background: Rectangle {
            width: parent.width
            height: parent.height
            color: "transparent" // 透明背景，只显示阴影
            border.width: 0

        }

        contentItem:Rectangle{
            id:_content
            radius: 4
            border.width: 1
            border.color: "#D1D5DD"

            LkTreeView{
                id:_treeView
                anchors.topMargin: 4
                anchors.bottomMargin: 4
                anchors.leftMargin: 1
                anchors.rightMargin: 1
                anchors.fill: parent
                selectionMode: TreeView.SingleSelection
                model:_searchEdit.filterModel
                delegate: LkTreeViewItemDelegate{
                    id:_delegateItem
                    implicitHeight: 32
                    implicitWidth:_treeView.width
                    iconRole:_searchEdit.iconRole
                    textRole:_searchEdit.textRole
                    property string originalText: model[_delegateItem.textRole]

                    contentItem:Item{
                        RowLayout{
                            anchors.fill: parent
                            spacing: 5
                            Image{
                                Layout.preferredWidth:24
                                Layout.preferredHeight: 24
                                fillMode:Image.Pad
                                visible: model[_delegateItem.iconRole] !== undefined
                                source: model[_delegateItem.iconRole] === undefined ? "" : model[_delegateItem.iconRole]
                            }

                            Text {
                                Layout.fillHeight: true
                                Layout.fillWidth: true
                                verticalAlignment:Text.AlignVCenter
                                clip: true
                                textFormat: Text.RichText
                                text: originalText.replace(new RegExp(_searchEdit.keyword, "g"),
                                                           "<span style='color: #0176F6'>" + _searchEdit.keyword + "</span>")
                                elide: Text.ElideRight
                                color: current? "#0176F6" : "#3A4450"
                                font.pixelSize: CustStyle.fontSize
                                opacity: enabled ? 1:0.3
                            }
                        }
                    }
                    onClicked: {
                        if (hasChildren) {
                           return
                        }

                        _textEdit.text  = originalText;
                        _textEdit.focus = false
                        activated(index)
                        _popupView.close()
                    }

                }
            }

        }

    }
}
