import QtQuick
import QtQml
import QtQuick.Controls
import Qt.labs.qmlmodels
import LunkitUI
TableView {
    id: tableView

    property var hoverIndex

    clip: true
    boundsBehavior: TableView.StopAtBounds
    boundsMovement: TableView.StopAtBounds
    selectionBehavior: TableView.SelectRows
    selectionMode: TableView.SingleSelection
    // 这个属性设为false 才能让多选操作生效
    // interactive: false
    // 列间距和行间距设置为-1时,视觉上单元格的边框不会更粗
    columnSpacing: -1
    rowSpacing: -1
    ScrollBar.horizontal: ScrollBar {
        height: visible ? 12:0
    }
    ScrollBar.vertical: ScrollBar {
        width: visible ? 12:0
    }

    selectionModel: ItemSelectionModel {
    }

    // rowHeightProvider: function(row){
    //     return 32
    // }
    // columnWidthProvider: function(column){
    //     return 100
    // }

    delegate: LkTableItemDelegate {
    }

}

