import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ItemDelegate{
    id:_delegateItem
    implicitHeight: 32
    implicitWidth:treeView.width
    padding:0
    spacing: 5

    property string iconRole: "iconSource"
    property string textRole: "display"

    property var clickedFunc: function() {
        let index = treeView.index(row, column)
        treeView.selectionModel.setCurrentIndex(index, ItemSelectionModel.NoUpdate)
    }
    property var doubleClickedFunc: function() {
        let index = treeView.index(row, column)
        treeView.selectionModel.setCurrentIndex(index, ItemSelectionModel.NoUpdate)
        treeView.toggleExpanded(row)
    }

    property var indicatorSingleTappedFunc: function() {
        let index = treeView.index(row, column)
        treeView.selectionModel.setCurrentIndex(index, ItemSelectionModel.NoUpdate)
        treeView.toggleExpanded(row)
    }

    // Assigned to by TreeView:
    required property TreeView treeView
    required property bool isTreeNode
    required property bool expanded
    required property bool hasChildren
    required property int depth
    required property int row
    required property int column
    required property bool current

    readonly property real indentation: 21
    readonly property int leftMargin:16

    readonly property real __contentIndent: !isTreeNode ? 0 : (depth * indentation) + (hasChildren && indicator ? indicator.width + spacing : 12)
    leftPadding: leftMargin + __contentIndent
    rightPadding:16

    indicator: Item{
        x:  _delegateItem.leftMargin + (_delegateItem.depth * _delegateItem.indentation)
        y: (_delegateItem.height - height) / 2
        width: 16
        height: 16
        visible: hasChildren
        Image{
            id:_indicatorIcon
            x: (parent.width - width) / 2
            y: (parent.height - height) / 2
            rotation:  _delegateItem.expanded ? 0 :  -90
            source: "qrc:/LunkitUI/assets/icons/arrow-indicator-down.svg"
        }
        TapHandler {
            onSingleTapped: _delegateItem.indicatorSingleTappedFunc()
        }
    }

    contentItem:RowLayout{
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
            text: model[_delegateItem.textRole]
            elide: Text.ElideRight
            color: current? "#0176F6" : "#3A4450"
            font.pixelSize:14
            opacity: enabled ? 1:0.3
        }
    }
    onClicked: _delegateItem.clickedFunc()
    onDoubleClicked: _delegateItem.doubleClickedFunc()

    background: Rectangle {
        color:  current? "#CCE4FD" : hovered ? "#E6F1FE" : "#ffffff"
        border.width:  current? 1:0
        border.color: "#CCE4FD"
    }

}
