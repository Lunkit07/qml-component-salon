import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

TreeView {
    id:_treeView
    clip: true
    flickableDirection: Flickable.HorizontalAndVerticalFlick
    boundsBehavior: Flickable.StopAtBounds
    ScrollBar.vertical: ScrollBar{}
    selectionModel: ItemSelectionModel {}
    editTriggers: TableView.NoEditTriggers
    property string iconRole: "iconSource"
    property string textRole: "displayed"
    rowSpacing: 0
    delegate: LkTreeViewItemDelegate{
        implicitHeight: 32
        implicitWidth:_treeView.width
        iconRole:_treeView.iconRole
        textRole:_treeView.textRole
    }
}
