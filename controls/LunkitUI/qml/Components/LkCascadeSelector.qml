import QtQuick 2.15
import QtQuick.Controls 2.15

import LunkitUI.Controls
import LunkitUI
//级联选择器
Popup {
    id:_rootPopup
    property var toolInfoObj: null
    property int itemWidth: 200
    property int itemHeight: 40
    property int tierCount: -1
    property int targetSearchLevel: 2
    signal sigActionChanged(var actionJson)

    property var rootWindowContent: ApplicationWindow.contentItem
    padding:0
    width: itemWidth
    font.pixelSize: 14
    height:0
    background: Rectangle {
        color: "#ffffff"
        border.color: "transparent"
        radius: 4
    }


    //TODO 最终版本,传入的数据格式有要求，子集都要放在items
    //  根据isAction的属性来判断是否要发送信号
    property var popupHierarchy: []
    property var jsonDataModel:{"items":[]}

    onAboutToHide: {
        popupHierarchy.forEach(function(itemPopup){
            itemPopup.destroy();
        })
        popupHierarchy=[]
    }
    onClosed: {
        popupHierarchy.forEach(function(itemPopup){
            itemPopup.destroy();
        })
        popupHierarchy=[]
    }
    onOpened:{
        if(popupHierarchy.length === _rootPopup.tierCount+1)
        {
            var newPopup =  createPopupForItem(jsonDataModel, _rootPopup);
            popupHierarchy.push(newPopup);
        }

        //TODO 刷新model数据和显示位置
        var itemPopup =  popupHierarchy[_rootPopup.tierCount+1]
        itemPopup.x = 0
        itemPopup.y = 0
        itemPopup.level = jsonDataModel;
        updataPopupCoordinate(itemPopup,itemPopup.x,itemPopup.y)
        itemPopup.open();
    }

    // 递归搜索函数（新增targetLevel参数）
    function strictSearch(source, searchText, targetLevel, currentLevel = 1) {
        return source.reduce((acc, item) => {
            // 深拷贝当前节点并处理子级
            const newItem = JSON.parse(JSON.stringify(item));
            let hasChildMatch = false;

            // 递归处理子级（先处理子节点）
            if (newItem.items && currentLevel+1 <= targetLevel) {
                newItem.items = strictSearch(
                    newItem.items,
                    searchText,
                    targetLevel,
                    currentLevel + 1
                );
                hasChildMatch = newItem.items.length > 0;
            }

            // 判断当前层级是否匹配
            const isSelfMatch = currentLevel === targetLevel &&
                              matchItem(newItem, searchText);

            // 保留条件：自身匹配 或 子级有匹配
            if (isSelfMatch || hasChildMatch) {
                acc.push(newItem);
            }

            return acc;
        }, []);
    }

    // 精确匹配逻辑
    function matchItem(item, text) {
        if (!text) return false;
        const keyword = text.toLowerCase();
        return [LkBaseChineseToPinyin.zhToZM, LkBaseChineseToPinyin.zhToJP, LkBaseChineseToPinyin.zhToPY].some(fn => (fn(item.name) || '').toLowerCase().includes(keyword))
                || item.name.toLowerCase().includes(keyword)
    }

    Component {
        id: itemComponent
        Popup {
            id: _popup
            LkPopupAccessGuard { targetPopup: _popup; accessAllowed: _rootPopup.enabled }
            property var level: []
            property int tierCount: -1
            property var parentPopup: Popup
            readonly property int _contentItemHeight:  _splitterRect.height + view.contentHeight + _searchItem.height + 6
            // 添加一个属性来检查是否达到了最大高度
            readonly property bool isMaxHeight: level.hasOwnProperty("items") ? _contentItemHeight >
                                                (_rootPopup.rootWindowContent ? _rootPopup.rootWindowContent.height : 0) : false

            // 使用isMaxHeight属性来确定高度
            height:  _popup.isMaxHeight ? (_rootPopup.rootWindowContent ? _rootPopup.rootWindowContent.height - 200 : 0)
                                        : level.hasOwnProperty("items") ?_contentItemHeight: itemHeight

            property alias popupView: view
            width: itemWidth
            font.pixelSize: 14
            padding: 0
            background: Rectangle {
                // color: "#ffffff"
                // border.color: "#32525A66"
                color: "#F7F8FA"
                border.color: "#38525A66"
                radius: 4
            }
            Component.onCompleted: {
                view.forceLayout()
            }

            onClosed: {
                _rootSearchEdit.text = "";
            }
            Item{
                id:_contentRect
                clip: true
                width: parent.width
                anchors.fill: parent
                anchors.rightMargin: 1
                anchors.leftMargin: 1
                anchors.topMargin: 3
                anchors.bottomMargin: 3
                Item{
                    id:_searchItem
                    visible: tierCount === 0
                    enabled: _searchItem.visible
                    width: parent.width
                    anchors.top: parent.top
                    height: tierCount === 0 ? 41:0

                    LkSearchTextField{
                        id:_rootSearchEdit
                        //anchors.centerIn: parent
                        anchors.left: parent.left
                        anchors.leftMargin: 8
                        anchors.top: parent.top
                        anchors.topMargin: 5
                        width: parent.width-16
                        height: 28
                        onSig_doSearchHandle: {
                            for(var i=_popup.tierCount+1;i<popupHierarchy.length;++i)
                                popupHierarchy[i].close();

                            if (_rootSearchEdit.text === "") {
                                view.model = level.items
                                view.currentIndex = -1
                                return
                            }

                            view.model = strictSearch(level.items,_rootSearchEdit.text,_rootPopup.targetSearchLevel,1)
                            view.currentIndex = -1
                        }

                        onFocusChanged: {
                            if (focus) {
                                view.currentIndex = -1
                            }
                        }
                    }
                }
                Rectangle{
                    id:_splitterRect
                    width: parent.width
                    height:tierCount === 0? 1:0
                    visible: tierCount === 0
                    color: "#D1D5DD"
                    anchors.top:_searchItem.bottom
                }
                ListView {
                    id: view
                    clip: true
                    width: parent.width-2
                    //height:view.contentHeight
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.leftMargin: 1
                    anchors.rightMargin: 1
                    anchors.top:_splitterRect.bottom
                    anchors.bottom: parent.bottom
                    //implicitHeight: parent.height
                    model: level.items
                    boundsBehavior: Flickable.StopAtBounds
                    // interactive:_popup.isMaxHeight
                    ScrollIndicator.vertical: ScrollIndicator {}
                    delegate: Rectangle {
                        id: itemDelegate
                        property bool isItems:(modelData.hasOwnProperty("items") && modelData.items.length > 0)
                        property bool isAction:(modelData.hasOwnProperty("isAction") && modelData.isAction)
                        property bool isSeparator: (modelData.hasOwnProperty("isSeparator") && modelData.isSeparator)
                        width: view.width
                        height: isSeparator? 1 : itemHeight
                        color: view.currentIndex === index? "#E6F1FE":"#F7F8FA"

                        Text {
                            id:_textItemDelegate
                            leftPadding: 6
                            rightPadding: _arrow.width+6
                            text: modelData.name === undefined ? "" : modelData.name
                            anchors.fill: parent
                            //  font: menuItem.font
                            opacity: enabled ? 1.0 : 0.3
                            color: "#6A7A8B"
                            horizontalAlignment: Text.AlignLeft
                            verticalAlignment: Text.AlignVCenter
                            elide: Text.ElideRight
                        }
                        Image {
                            id:_arrow
                            x:parent.width - width - 6
                            y:(parent.height - height) / 2
                            visible:!isAction && !isSeparator
                            source: !isAction? "qrc:/LunkitUI/assets/icons/arrow-indicator.svg" : ""
                        }

                        Rectangle{
                            visible: isSeparator
                            anchors.fill: parent
                            color: CustStyle.titleSeparatorColor

                        }
                        MouseArea {
                            hoverEnabled: true
                            anchors.fill: parent
                            enabled: itemDelegate.visible && !isSeparator

                            onClicked: function(mouse) {
                                mouse.accepted = false
                                view.currentIndex = index
                                if(isAction)
                                {
                                    closeAllPopups();
                                    if(_rootPopup.enabled)
                                    {
                                        _rootPopup.sigActionChanged(modelData)
                                    }
                                    return;
                                }

                                if (isItems) {
                                    if(popupHierarchy.length === _popup.tierCount+1)//TODO popup的数量不对，则创建
                                    {
                                        var newPopup =  createPopupForItem(modelData, _popup);
                                        popupHierarchy.push(newPopup);
                                    }
                                    //TODO 刷新model数据和显示位置
                                    var itemPopup = popupHierarchy[_popup.tierCount+1]
                                    itemPopup.level = modelData;
                                    resetPopup(itemPopup.popupView,_popup.tierCount+2)
                                    updataPopupCoordinate(itemPopup,_popup.x +_popup.width,itemDelegate.mapToItem(_rootPopup.contentItem,0,0).y- 3)
                                    itemPopup.open();
                                }
                            }

                            onEntered: function() {
                                view.currentIndex = index
                                if (!isItems)
                                {
                                    for(var i=_popup.tierCount+1;i<popupHierarchy.length;++i)
                                        popupHierarchy[i].close();
                                    //TODO 提示空的popup
                                    return;
                                }

                                if(popupHierarchy.length === _popup.tierCount+1)//TODO popup的数量不对，则创建
                                {
                                    var newPopup =  createPopupForItem(modelData, _popup);
                                    popupHierarchy.push(newPopup);
                                }

                                var itemPopup = popupHierarchy[_popup.tierCount+1]
                                itemPopup.level = modelData;
                                resetPopup(itemPopup.popupView,_popup.tierCount+2)
                                //TODO 刷新model数据和显示位置
                                updataPopupCoordinate(itemPopup,_popup.x +_popup.width,itemDelegate.mapToItem(_rootPopup.contentItem,0,0).y- 3)
                                itemPopup.open();

                            }
                        }
                        LkToolTip{
                            id:_textToolTip
                            visible: _ItemDelegateHover.hovered && text !== "" &&
                                     _textItemDelegate.implicitWidth > _textItemDelegate.width
                            text: modelData.name === undefined ? "" : modelData.name
                        }
                        HoverHandler{
                            id:_ItemDelegateHover
                        }
                    }
                }
            }
        }
    }

    //TODO 刷新Popup显示坐标
    function updataPopupCoordinate(currentPopup,newX,newY){
        // 强制刷新布局，确保高度计算准确
        if (currentPopup.popupView) {
            currentPopup.popupView.forceLayout()
        }

        // 使用 Qt.callLater 延迟执行，确保布局完成后再计算坐标
//        Qt.callLater(function() {
            updatePopupPosition(currentPopup, newX, newY)
//        })
    }

    // 新增：实际更新坐标的函数
    function updatePopupPosition(currentPopup, newX, newY) {

        // 获取主窗口的宽度和高度
        var windowWidth = _rootPopup.rootWindowContent.width
        var windowHeight = _rootPopup.rootWindowContent.height

        // 重要：先重置弹窗高度为内容实际高度，避免沿用之前的高度
        var contentItemHeight = currentPopup._contentItemHeight
        if (contentItemHeight > 0) {
            currentPopup.height = contentItemHeight
        }

        var popupHeight = currentPopup.height

        // 区分一级菜单和二级及以上菜单的处理逻辑
        if (currentPopup.tierCount === 0) {
            // 一级菜单：根据空间大小智能选择向上或向下展开

            // 将 newY 转换为全局坐标（这是触发元素的位置）
            var triggerGlobalPos = _rootPopup.contentItem.mapToItem(_rootPopup.rootWindowContent, 0, newY)
            var triggerGlobalY = triggerGlobalPos.y

            // 计算向下展开的最大可用高度（触发元素底部到应用底部）
            var maxHeightDown = windowHeight - triggerGlobalY

            // 计算向上展开的最大可用高度（触发元素顶部到应用顶部）
            // 触发元素顶部 = triggerGlobalY - itemHeight
            var triggerTopY = triggerGlobalY - itemHeight
            var maxHeightUp = triggerTopY

            var finalY = newY
            var showDown = true // 默认向下

            // 判断展开方向
            if (popupHeight <= maxHeightDown) {
                // 向下空间足够完全展示
                showDown = true
                finalY = newY // 弹窗顶部贴着触发元素底部
            } else if (popupHeight <= maxHeightUp) {
                // 向下不够但向上足够
                showDown = false
                finalY = newY - itemHeight - popupHeight // 弹窗底部贴着触发元素顶部
            } else {
                // 两个方向都不够完全展示，选择能展示更多内容的方向
                if (maxHeightDown >= maxHeightUp) {
                    // 向下展开能显示更多内容
                    showDown = true
                    currentPopup.height = maxHeightDown
                    popupHeight = maxHeightDown
                    finalY = newY // 弹窗顶部贴着触发元素底部
                } else {
                    // 向上展开能显示更多内容
                    showDown = false
                    currentPopup.height = maxHeightUp
                    popupHeight = maxHeightUp
                    finalY = newY - itemHeight - popupHeight // 弹窗底部贴着触发元素顶部
                }
            }

            newY = finalY

        } else {
            // 二级及以上菜单：与触发项对齐

            // 将当前Y坐标转换为全局坐标（这是触发项的顶部位置）
            var itemGlobalPos = _rootPopup.contentItem.mapToItem(_rootPopup.rootWindowContent, 0, newY)
            var itemGlobalY = itemGlobalPos.y

            // 计算向下展开的最大可用高度（触发项顶部到应用底部）
            var maxHeightDown = windowHeight - itemGlobalY

            // 计算向上展开的最大可用高度（触发项底部到应用顶部）
            // 触发项底部 = itemGlobalY + itemHeight
            var itemBottomY = itemGlobalY + itemHeight
            var maxHeightUp = itemBottomY

            var finalY = newY
            var showDown = true

            // 判断展开方向
            if (popupHeight <= maxHeightDown) {
                // 向下空间足够完全展示
                showDown = true
                finalY = newY // 弹窗顶部对齐触发项顶部
            } else if (popupHeight <= maxHeightUp) {
                // 向下不够但向上足够
                showDown = false
                finalY = newY + itemHeight - popupHeight // 弹窗底部对齐触发项底部
            } else {
                // 两个方向都不够完全展示，选择能展示更多内容的方向
                if (maxHeightDown >= maxHeightUp) {
                    // 向下展开能显示更多内容
                    showDown = true
                    currentPopup.height = maxHeightDown
                    popupHeight = maxHeightDown
                    finalY = newY // 弹窗顶部对齐触发项顶部
                } else {
                    // 向上展开能显示更多内容
                    showDown = false
                    currentPopup.height = maxHeightUp
                    popupHeight = maxHeightUp
                    finalY = newY + itemHeight - popupHeight // 弹窗底部对齐触发项底部
                }
            }

            newY = finalY
        }

        // 将 Popup 的局部坐标转换为相对于主窗口的全局坐标
        var globalPosition = _rootPopup.contentItem.mapToItem(_rootPopup.rootWindowContent, newX, newY)

        //判断宽度是否够显示popup
        var showWidth = windowWidth - globalPosition.x
        if (showWidth < currentPopup.width) {
            if (currentPopup.tierCount === 0) {
                newX -= currentPopup.width * 1
            } else {
                newX -= currentPopup.width * 2
            }
        }
        //TODO 判断是否越界显示
        globalPosition = _rootPopup.contentItem.mapToItem(_rootPopup.rootWindowContent, newX, newY)
        var minPosition = _rootPopup.rootWindowContent.mapToItem(_rootPopup.contentItem, 0, 0)
        var maxPosition = _rootPopup.rootWindowContent.mapToItem(_rootPopup.contentItem, windowWidth, windowHeight)

        if (globalPosition.x < 0) {
            currentPopup.x = minPosition.x
        } else if(globalPosition.x > windowWidth) {
            currentPopup.x = maxPosition.x
        } else {
            currentPopup.x = newX
        }

        // 最终的Y坐标设置（不需要额外边界检查，因为已经按最大高度计算了）
        currentPopup.y = newY
    }

    function resetPopup(view,startTier){
        view.contentY = 0
        view.currentIndex = -1
        for(var i=startTier;i<popupHierarchy.length;++i)
        {
            popupHierarchy[i].close();
        }
    }

    function createPopupForItem(itemData, parentPopup) {
        var newPopup = itemComponent.createObject(_rootPopup.contentItem, {
                                                      "level": itemData,
                                                      "parentPopup": parentPopup,
                                                      "tierCount":parentPopup.tierCount+1
                                                  });
        newPopup.popupView.currentIndex = -1
        newPopup.z = parentPopup.z
        return newPopup;
    }


    function closeAllPopups() {
        for (var i = 0; i < popupHierarchy.length; i++) {
            popupHierarchy[i].close();
        }
        // popupHierarchy = [];
        _rootPopup.close();
    }


    function transformData(original) {
        var transformed = {"items":[]}

        var allTools = original;

        for (var tab = 0; tab < allTools.length; tab++)
        {
            var tabName = allTools[tab]["tab"];

            var transformedTab = { "name": tabName, "items": [] }

            var toolList = allTools[tab]["tools"];
            for (var tool = 0; tool < toolList.length; tool++)
            {
                var toolObj = toolList[tool]
                var itemName =toolObj["itemName"];
                var nameEN = toolObj["nameEN"];
                var nameCN = toolObj["nameCN"];
                var resetNameCN = toolObj["resetNameCN"];
                var itemNum = toolObj["itemNum"];
                var toolText = nameCN+"-"+itemNum
                var transformedTool = { "name": toolText,"items": [] }

                var transformedToolIn= { "name": "输入", "items": [] }
                var transformedToolOut= { "name": "输出", "items": [] }

                var inList =  toolObj["ins"]
                for (var ins = 0; ins < inList.length; ins++)
                {
                    var inObj = inList[ins]
                    var textIn=inObj["paramName"];
                    var nameEnIn=  inObj["paramNameEn"];
                    var paramIndexIn= inObj["paramIndex"]
                    var dataTypeIn=inObj["dataType"]
                    transformedToolIn.items.push({ "name": textIn,"nameEn":nameEnIn,"paramIndex":paramIndexIn,"dataType":dataTypeIn,
                                                     "toolName":toolText,
                                                     "toolNameEn":itemName,
                                                     "tabName":tabName,
                                                     "subType":"Input",
                                                     "isAction":true,
                                                     "items": [] })
                }

                var outList  = toolObj["outs"]
                for (var out = 0; out < outList.length; out++)
                {
                    var outObj = outList[out]
                    var textOut=outObj["paramName"];
                    var nameEnOut=  outObj["paramNameEn"];
                    var paramIndexOut= outObj["paramIndex"]
                    var dataTypeOut=outObj["dataType"]
                    transformedToolOut.items.push({ "name": textOut,"nameEn":nameEnOut,"paramIndex":paramIndexOut,"dataType":dataTypeOut,
                                                      "toolName":toolText,
                                                      "toolNameEn":itemName,
                                                      "tabName":tabName,
                                                      "subType":"Output",
                                                      "isAction":true,
                                                      "items": [] })
                }

                transformedTool.items.push(transformedToolIn)
                transformedTool.items.push(transformedToolOut)

                transformedTab.items.push(transformedTool)
            }
            transformed.items.push(transformedTab)
        }
        return transformed
    }

    function updataModel(){
        var objectJson = toolInfoObj.allTools
        jsonDataModel = transformData(objectJson)
    }

    function  moduleUpdateMenu(moduleName)
    {
        var objectJson = toolInfoObj.allModule
        jsonDataModel= {"items":[]}
        if(objectJson.hasOwnProperty("工作流") )
        {
            var workKey = objectJson["工作流"];
            var workItemJson = {"name":"工作流","items":[]}
            workFlowProcessJson(workKey,workItemJson)
            jsonDataModel.items.push(workItemJson)
        }
        if(objectJson.hasOwnProperty("数据统计") )
        {
            var key = objectJson["数据统计"];
            var moduleItemJson = {"name":"数据统计","items":[]}
            for(var itemKey in key)
            {
                if(itemKey === moduleName)
                    moduleProcessJson(key[itemKey],moduleItemJson);
            }
            jsonDataModel.items.push(moduleItemJson)

        }
    }

    function moduleProcessJson(jsonObject,Object)
    {
        if(Array.isArray(jsonObject))
        {
            // 处理数组
            jsonObject.forEach(function (item) {
                moduleProcessJson(item,Object); // 递归调用
            });
        } else if (typeof  jsonObject === "object") {
            if(jsonObject.hasOwnProperty("name") &&jsonObject.hasOwnProperty("subsKey" ))
            {
                Object.items.push({"name":jsonObject["name"],
                                      "itemKey":jsonObject["subsKey"],
                                      "itemText":"",
                                      "isAction":true,
                                      "items":[]
                                  })
            }else{
                // 处理对象
                for (var key in jsonObject) {
                    moduleProcessJson(jsonObject[key],Object); // 递归调用
                }
            }

        }
    }

    function workFlowProcessJson(jsonObject,Object)
    {
        if(Array.isArray(jsonObject))
        {
            // 处理数组
            jsonObject.forEach(function (item) {
                workFlowProcessJson(item,Object); // 递归调用
            });

        } else if (typeof  jsonObject === "object") {

            if(jsonObject.hasOwnProperty("name") &&jsonObject.hasOwnProperty("subsKey" ))
            {
                Object.items.push({"name":jsonObject["name"],
                                      "itemKey":jsonObject["subsKey"],
                                      "itemText":jsonObject["subsText"],
                                      "isAction":true,
                                      "items":[]
                                  })
            }else{
                // 处理对象
                for (var key in jsonObject) {
                    var itemJson = {"name":key,"items":[]}
                    workFlowProcessJson(jsonObject[key],itemJson); // 递归调用
                    Object.items.push(itemJson)
                }
            }
        }
    }

    // 按输入或输出类型重建工具级联数据；parmtype 为参数类型，无返回值。
    function updateMenuByType(parmtype){
        var t0 = new Date();
        jsonDataModel = {"items":[]}

        var allTools = toolInfoObj.allTools;

        for (var tab = 0; tab < allTools.length; tab++)
        {
            var tabName = allTools[tab]["tab"];

            var transformedTab = { "name": tabName, "items": [] }

            var toolList = allTools[tab]["tools"];
            for (var tool = 0; tool < toolList.length; tool++)
            {
                var toolObj = toolList[tool]
                var itemName =toolObj["itemName"];
                var nameEN = toolObj["nameEN"];
                var nameCN = toolObj["nameCN"];
                var resetNameCN = toolObj["resetNameCN"];
                var itemNum = toolObj["itemNum"];
                var toolText = nameCN+"-"+itemNum
                var transformedTool = { "name": toolText,"items": [] }

                if(parmtype === "输入")
                {
                    var inList =  toolObj["ins"]
                    for (var ins = 0; ins < inList.length; ins++)
                    {
                        var inObj = inList[ins]
                        var textIn=inObj["paramName"];
                        var nameEnIn=  inObj["paramNameEn"];
                        var paramIndexIn= inObj["paramIndex"]
                        var dataTypeIn=inObj["dataType"]

                        var rangeIn = inObj["range"]
                        var showIn = inObj["show"]
                        var inputControlIn = inObj["inputControl"]
                        var userInputIn = inObj["user_input"]
                        var valueIn = inObj["value"]
                        transformedTool.items.push({ "name": textIn,"nameEn":nameEnIn,"paramIndex":paramIndexIn,"dataType":dataTypeIn,
                                                       "toolName":toolText,
                                                       "toolNameEn":itemName,
                                                       "tabName":tabName,
                                                       "subType":"Input",
                                                       "range":rangeIn,
                                                       "show":showIn,
                                                       "inputControl": inputControlIn,
                                                       "user_input":userInputIn,
                                                       "value": valueIn,
                                                       "isAction":true,
                                                       "items": [] })
                    }
                }
                else
                {
                    var outList  = toolObj["outs"]
                    for (var out = 0; out < outList.length; out++)
                    {
                        var outObj = outList[out]
                        var textOut=outObj["paramName"];
                        var nameEnOut=  outObj["paramNameEn"];
                        var paramIndexOut= outObj["paramIndex"]
                        var dataTypeOut=outObj["dataType"]
                        var showOut =outObj["show"]
                        transformedTool.items.push({ "name": textOut,"nameEn":nameEnOut,"paramIndex":paramIndexOut,"dataType":dataTypeOut,
                                                       "toolName":toolText,
                                                       "toolNameEn":itemName,
                                                       "tabName":tabName,
                                                       "subType":"Output",
                                                       "range":"",
                                                       "show":showOut,
                                                       "inputControl": "",
                                                       "user_input":0,
                                                       "value": "",
                                                       "isAction":true,
                                                       "items": [] })
                    }
                }
                transformedTab.items.push(transformedTool)
            }
            jsonDataModel.items.push(transformedTab)
        }


        var t1 = new Date();
        void (function(lkLogParts) {
            if (typeof AppLog !== "undefined" && AppLog) {
                AppLog.log(AppLog.DebugLevel,
                           lkLogParts.map(String).join(" "),
                           "诊断", "Both", "系统与工程", "系统");
            }
        })(["updateMenuByType  elapsed: ===  ",(t1.valueOf() - t0.valueOf()) ,"milliseconds"])
    }


    //parmtype  //0:输入 1：输出 2：函数，3:工作流Tab页
    //dataType["int","string"]
    //inputControl: [] //控件类型 ["QSpinbox","QLineEdit",...]
    //fillterTools: "" // 工作流还是历史数据 , ""不过滤，"flow","DataStatistics", "ViewData", "MaterialRecheck", "control"：控件
    // 按参数种类、数据类型和控件类型筛选来源并更新菜单；无返回值。
    // parmtype 为输入、输出、函数或流程页签类别，dataType 为数据类型列表，inputControl 为控件类型列表，fillterTools 为来源筛选键。
    function updateMenuByDataType(parmtype,dataType,inputControl,fillterTools){
        void (function(lkLogParts) {
            if (typeof AppLog !== "undefined" && AppLog) {
                AppLog.log(AppLog.DebugLevel,
                           lkLogParts.map(String).join(" "),
                           "诊断", "Both", "系统与工程", "系统");
            }
        })(["updateMenuByDataType parmtype:" , parmtype,
                    " dataType:",dataType,
                    "inputControl:",inputControl,
                    "fillterTools:",fillterTools])
        var transformed = {"items":[]}

        var noneItem = { "name": "无", "nameEn": "clearSub","isAction":true, "items": [] }
        transformed.items.push(noneItem);

        var allTools = toolInfoObj.allTools;

        if(fillterTools === "" || fillterTools === "flow"){
            for (var tab = 0; tab < allTools.length; tab++)
            {
                var tabName = allTools[tab]["tab"];
                var tabKey = allTools[tab]["tabKey"];

                var transformedTab = { "name": tabName, "items": [] }

                //选择tab页
                if(parmtype === 3){
                    transformedTab = { "name": tabName,
                        "subKey": tabKey,
                        "subText": tabName,
                        "isAction":true,
                        "items": [] }

                    transformed.items.push(transformedTab)
                }
                else{
                    var toolList = allTools[tab]["tools"];
                    for (var tool = 0; tool < toolList.length; tool++)
                    {
                        var toolObj = toolList[tool]
                        var itemName =toolObj["itemName"];
                        var nameEN = toolObj["nameEN"];
                        var nameCN = toolObj["nameCN"];
                        var resetNameCN = toolObj["resetNameCN"];
                        var itemNum = toolObj["itemNum"];
                        var toolText = nameCN+"-"+itemNum
                        var transformedTool = { "name": toolText,"items": [] }

                        if(parmtype === 0){
                            //选择输入参数
                            var inList =  toolObj["ins"]
                            for (var ins = 0; ins < inList.length; ins++)
                            {
                                var inObj = inList[ins]
                                var textIn = inObj["paramName"];
                                var nameEnIn =  inObj["paramNameEn"];
                                var paramIndexIn = inObj["paramIndex"]
                                var dataTypeIn = inObj["dataType"]
                                var inputControlIn = inObj["inputControl"]
                                var userInputIn = inObj["user_input"] //0:上层工具输入 1:用户输入
                                var firstClassNameEnIn = inObj["firstClassNameEn"]
                                var secondClassNameEnIn = inObj["secondClassNameEn"]
                                var algorithIndexIn = inObj["algorithIndex"]
                                var subTypeIn = inObj["subType"]
                                var i_value = inObj["value"]

                                // console.log(tabName,"-",itemName,"-",nameEnIn,
                                //             ": inputControlIn",inputControlIn,"userInputIn:",userInputIn,"i_value:",i_value)



                                //过滤上层工具输入
                                if(userInputIn === 0){
                                    continue
                                }

                                if(inputControlIn === "") inputControlIn = "QLineEdit"
                                //如果是用户输入，进行inputControl过滤
                                if(userInputIn >0 && (inputControl.length>0 && inputControl.indexOf(inputControlIn) === -1)){
                                    continue
                                }
                                //进行dataType过滤
                                if((dataType.length>0 && dataType.indexOf(dataTypeIn) === -1)){
                                    continue
                                }

                                transformedTool.items.push({ "name": textIn,"nameEn":nameEnIn,"paramIndex":paramIndexIn,"dataType":dataTypeIn,
                                                               "toolName":toolText,
                                                               "toolNameEn":itemName,
                                                               "tabName":tabName,
                                                               "tabKey":tabKey,
                                                               "linkForm": 0,
                                                               "subType":subTypeIn,
                                                               "inputControl": inputControlIn,
                                                               "userInputIn":userInputIn,
                                                               "firstClassNameEn":firstClassNameEnIn,
                                                               "secondClassNameEn":secondClassNameEnIn,
                                                               "algorithIndex":algorithIndexIn,
                                                               "defaultValue": i_value,
                                                               "isAction":true,
                                                               "items": [] })
                            }
                        }
                        else if(parmtype === 1){
                            //选择输出参数
                            var outList  = toolObj["outs"]
                            for (var out = 0; out < outList.length; out++)
                            {
                                var outObj = outList[out]
                                var textOut=outObj["paramName"];
                                var nameEnOut=  outObj["paramNameEn"];
                                var paramIndexOut= outObj["paramIndex"]
                                var dataTypeOut=outObj["dataType"]
                                var firstClassNameEnOut = outObj["firstClassNameEn"]
                                var secondClassNameEnOut = outObj["secondClassNameEn"]
                                var algorithIndexOut = outObj["algorithIndex"]
                                var subTypeOut = outObj["subType"]

                                //进行dataType过滤
                                if((dataType.length>0 && dataType.indexOf(dataTypeOut) === -1)){
                                    continue
                                }

                                // console.log("updateMenuByDataType 输出，输出，输出，:" ," length:",dataType.length,"dataTypeOut:",dataTypeOut)
                                transformedTool.items.push({ "name": textOut,"nameEn":nameEnOut,"paramIndex":paramIndexOut,"dataType":dataTypeOut,
                                                               "toolName":toolText,
                                                               "toolNameEn":itemName,
                                                               "tabName":tabName,
                                                               "tabKey":tabKey,
                                                               "linkForm": 0,
                                                               "firstClassNameEn":firstClassNameEnOut,
                                                               "secondClassNameEn":secondClassNameEnOut,
                                                               "algorithIndex":algorithIndexOut,
                                                               "subType":subTypeOut,
                                                               "defaultValue": "",
                                                               "isAction":true,
                                                               "items": [] })
                            }
                        }
                        else if(parmtype === 2){
                            //选择工具
                            transformedTool = {
                                "name": toolText,
                                "toolName":toolText,
                                "toolNameEn":itemName,
                                "tabName":tabName,
                                "subKey": tabKey + "##" + itemName,
                                "subText": tabName + "-" + toolText,
                                "isAction":true,
                                "linkForm": 4,
                                "items": []
                            }
                        }

                        if(parmtype === 0 || parmtype === 1){
                            if (transformedTool.items.length !== 0) {
                                transformedTab.items.push(transformedTool)
                            }
                        }
                        else{
                            transformedTab.items.push(transformedTool)
                        }

                    }
                    if (transformedTab.items.length !== 0) {
                        transformed.items.push(transformedTab)
                    }
                }
            }
        }

        //追加控件
        let controlsParamterItem = updateControlsParamterMenu(parmtype,dataType,inputControl,fillterTools)
        if(controlsParamterItem.items.length !== 0){
            transformed.items.push({"isSeparator":true});
            for(let cc =0; cc < controlsParamterItem.items.length; cc++){
                transformed.items.push(controlsParamterItem.items[cc])
            }
        }

        transformed.items.push({"isSeparator":true});

        //追加历史工具
        var histotyItem = updatehistoryToolsObjMenu(parmtype,dataType,fillterTools);
        for(var hh =0; hh < histotyItem.items.length; hh++){
            transformed.items.push(histotyItem.items[hh])
        }

        // console.log("updateMenuByDataType :",transformed.items.length);
        jsonDataModel = transformed
    }

    // 按参数种类、数据维度及控件类型筛选来源并更新菜单；无返回值。
    // parmtype 为参数类别，dataType 为数据类型列表，inputControl 为控件类型列表，fillterTools 为来源筛选键。
    function updateMenuByDataTypeDimensionality(parmtype,dataType,inputControl,fillterTools){
        void (function(lkLogParts) {
            if (typeof AppLog !== "undefined" && AppLog) {
                AppLog.log(AppLog.DebugLevel,
                           lkLogParts.map(String).join(" "),
                           "诊断", "Both", "系统与工程", "系统");
            }
        })(["updateMenuByDataType parmtype:" , parmtype,
                    " dataType:",dataType,
                    "inputControl:",inputControl,
                    "fillterTools:",fillterTools])
        var transformed = {"items":[]}

        var noneItem = { "name": "无", "nameEn": "clearSub","isAction":true, "items": [] }
        transformed.items.push(noneItem);

        var allTools = toolInfoObj.allTools;

        if(fillterTools === "" || fillterTools === "flow"){
            for (var tab = 0; tab < allTools.length; tab++)
            {
                var tabName = allTools[tab]["tab"];
                var tabKey = allTools[tab]["tabKey"];

                var transformedTab = { "name": tabName, "items": [] }

                //选择tab页
                if(parmtype === 3){
                    transformedTab = { "name": tabName,
                        "subKey": tabKey,
                        "subText": tabName,
                        "isAction":true,
                        "items": [] }

                    transformed.items.push(transformedTab)
                }
                else{
                    var toolList = allTools[tab]["tools"];
                    for (var tool = 0; tool < toolList.length; tool++)
                    {
                        var toolObj = toolList[tool]
                        var itemName =toolObj["itemName"];
                        var nameEN = toolObj["nameEN"];
                        var nameCN = toolObj["nameCN"];
                        var resetNameCN = toolObj["resetNameCN"];
                        var itemNum = toolObj["itemNum"];
                        var toolText = nameCN+"-"+itemNum
                        var transformedTool = { "name": toolText,"items": [] }

                        if(parmtype === 0){
                            //选择输入参数
                            var inList =  toolObj["ins"]
                            for (var ins = 0; ins < inList.length; ins++)
                            {
                                var inObj = inList[ins]
                                var textIn = inObj["paramName"];
                                var nameEnIn =  inObj["paramNameEn"];
                                var paramIndexIn = inObj["paramIndex"]
                                var dataTypeIn = inObj["dataType"]
                                var inputControlIn = inObj["inputControl"]
                                var userInputIn = inObj["user_input"] //0:上层工具输入 1:用户输入
                                var firstClassNameEnIn = inObj["firstClassNameEn"]
                                var secondClassNameEnIn = inObj["secondClassNameEn"]
                                var algorithIndexIn = inObj["algorithIndex"]
                                var subTypeIn = inObj["subType"]
                                var i_value = inObj["value"]

                                // console.log(tabName,"-",itemName,"-",nameEnIn,
                                //             ": inputControlIn",inputControlIn,"userInputIn:",userInputIn,"i_value:",i_value)



                                //过滤上层工具输入
                                if(userInputIn === 0){
                                    continue
                                }

                                if(inputControlIn === "") inputControlIn = "QLineEdit"
                                //如果是用户输入，进行inputControl过滤
                                if(userInputIn >0 && (inputControl.length>0 && inputControl.indexOf(inputControlIn) === -1)){
                                    continue
                                }
                                //进行dataType过滤
                                if((dataType.length>0 && dataType !== dataTypeIn)){
                                    continue
                                }

                                transformedTool.items.push({ "name": textIn,"nameEn":nameEnIn,"paramIndex":paramIndexIn,"dataType":dataTypeIn,
                                                               "toolName":toolText,
                                                               "toolNameEn":itemName,
                                                               "tabName":tabName,
                                                               "tabKey":tabKey,
                                                               "linkForm": 0,
                                                               "subType":subTypeIn,
                                                               "inputControl": inputControlIn,
                                                               "userInputIn":userInputIn,
                                                               "firstClassNameEn":firstClassNameEnIn,
                                                               "secondClassNameEn":secondClassNameEnIn,
                                                               "algorithIndex":algorithIndexIn,
                                                               "defaultValue": i_value,
                                                               "isAction":true,
                                                               "items": [] })
                            }
                        }
                        else if(parmtype === 1){
                            //选择输出参数
                            var outList  = toolObj["outs"]
                            for (var out = 0; out < outList.length; out++)
                            {
                                var outObj = outList[out]
                                var textOut=outObj["paramName"];
                                var nameEnOut=  outObj["paramNameEn"];
                                var paramIndexOut= outObj["paramIndex"]
                                var dataTypeOut=outObj["dataType"]
                                var firstClassNameEnOut = outObj["firstClassNameEn"]
                                var secondClassNameEnOut = outObj["secondClassNameEn"]
                                var algorithIndexOut = outObj["algorithIndex"]
                                var subTypeOut = outObj["subType"]

                                //进行dataType过滤
                                if((dataType.length>0 && dataType !== dataTypeOut)){
                                    continue
                                }

                                // console.log("updateMenuByDataType 输出，输出，输出，:" ," length:",dataType.length,"dataTypeOut:",dataTypeOut)
                                transformedTool.items.push({ "name": textOut,"nameEn":nameEnOut,"paramIndex":paramIndexOut,"dataType":dataTypeOut,
                                                               "toolName":toolText,
                                                               "toolNameEn":itemName,
                                                               "tabName":tabName,
                                                               "tabKey":tabKey,
                                                               "linkForm": 0,
                                                               "firstClassNameEn":firstClassNameEnOut,
                                                               "secondClassNameEn":secondClassNameEnOut,
                                                               "algorithIndex":algorithIndexOut,
                                                               "subType":subTypeOut,
                                                               "defaultValue": "",
                                                               "isAction":true,
                                                               "items": [] })
                            }
                        }
                        else if(parmtype === 2){
                            //选择工具
                            transformedTool = {
                                "name": toolText,
                                "toolName":toolText,
                                "toolNameEn":itemName,
                                "tabName":tabName,
                                "subKey": tabKey + "##" + itemName,
                                "subText": tabName + "-" + toolText,
                                "isAction":true,
                                "linkForm": 4,
                                "items": []
                            }
                        }

                        if(parmtype === 0 || parmtype === 1){
                            if (transformedTool.items.length !== 0) {
                                transformedTab.items.push(transformedTool)
                            }
                        }
                        else{
                            transformedTab.items.push(transformedTool)
                        }

                    }
                    if (transformedTab.items.length !== 0) {
                        transformed.items.push(transformedTab)
                    }
                }
            }
        }

        transformed.items.push({"isSeparator":true});

        //追加历史工具
        var histotyItem = updatehistoryToolsObjMenu(parmtype,dataType,fillterTools);
        for(var hh =0; hh < histotyItem.items.length; hh++){
            transformed.items.push(histotyItem.items[hh])
        }

        // console.log("updateMenuByDataType :",transformed.items.length);
        jsonDataModel = transformed
    }


    function updatehistoryToolsObjMenu(parmtype,dataTypeList,fillterTools){
        var historyToolsObj = toolInfoObj.historyToolsAndPanelObj;
        var historyToolsItem = {"items":[]}

        //数据统计 查看数据 料复检
        for (var key in historyToolsObj) {
            var linkFormEn = key
            var toolObj = historyToolsObj[key]
            var linkFormIndex = toolObj["Index"]
            var linkFormCn = toolObj["nameCN"]

            if(fillterTools !== "" && fillterTools !== key){
                continue
            }

            var toolItem =  { "name": linkFormCn,
                "nameEn": linkFormEn,
                "index": linkFormIndex,
                "items": [] }

            if(  parmtype === 0
              || parmtype === 1
              || parmtype === 2){
                if(key === "ChangeOfModel" || key === "Coating" || key === "ProjectManager"){
                    var panelList = toolObj["panels"]
                    for(var p = 0; p < panelList.length; p++){
                        var panelObj = panelList[p];
                        let p_name = panelObj["objName"];
                        let p_nameEn = panelObj["objUuid"];
                        var changeOfModelObj = panelObj["items"];

                        var panelItem = {
                            "name":p_name,
                            "nameEn":p_nameEn,
                            "items": []
                        }

                        var parentNameCN = linkFormCn+"_"+p_name;
                        var parentNameEN = linkFormEn+"##"+p_nameEn;
                        historyToolsFuncAndParam(parmtype,dataTypeList,
                                                 parentNameCN,parentNameEN,
                                                 changeOfModelObj,panelItem)

                        toolItem.items.push(panelItem)
                    }
                }
                else{
                    historyToolsFuncAndParam(parmtype,dataTypeList,
                                             linkFormCn,linkFormEn,
                                             toolObj,toolItem)
                }
            }
            else if(parmtype === 3){
                toolItem =  {
                    "name": linkFormCn,
                    "nameEn": linkFormEn,
                    "subKey": linkFormEn,
                    "subText": linkFormCn,
                    "isAction":true,
                    "items": [] }
            }

            if(parmtype === 0 || parmtype === 1){
                if (toolItem.items.length !== 0) {
                    historyToolsItem.items.push(toolItem)
                }
            }
            else{
                historyToolsItem.items.push(toolItem)
            }

            historyToolsItem.items.sort((a, b) => a["index"] - b["index"])
        }
        return historyToolsItem;
    }

    function historyToolsFuncAndParam(parmtype,dataTypeList,
                                      parentNameCN,
                                      parentNameEN,
                                      jsonObj,
                                      parentItem){

        if(parmtype === 0){
            let i_subType = "Input";
            var inList = jsonObj[i_subType]
            for (var ins = 0; ins < inList.length; ins++)
            {
                var inObj = inList[ins]
                if(inObj.hasOwnProperty("visible") && inObj["visible"] === false){
                    continue;
                }

                let i_name = inObj["nameCN"]
                let i_nameEn = inObj["nameEn"]
                let i_linkForm = inObj["linkForm"]
                let i_dataType = inObj["dataType"]

                //进行dataType过滤
                if((dataTypeList.length>0 && dataTypeList.indexOf(i_dataType) === -1)){
                    continue
                }

                var paramInObj = {
                    "name": i_name,
                    "nameEn": i_nameEn,
                    "linkFormEn": parentNameEN,
                    "linkForm": i_linkForm,
                    "subType":i_subType,
                    "subKey": parentNameEN + "##" + i_subType + "##" + i_nameEn,
                    "subText": parentNameCN + "-" + i_name,
                    "isAction":true,
                    "items": []
                }

                parentItem.items.push(paramInObj)
            }
        }
        else if(parmtype === 1){
            let o_subType = "Output";
            var outList = jsonObj[o_subType]
            for (var out = 0; out < outList.length; out++)
            {
                var outObj = outList[out]
                if(outObj.hasOwnProperty("visible") && outObj["visible"] === false){
                    continue;
                }

                let o_name = outObj["nameCN"]
                let o_nameEn = outObj["nameEn"]
                let o_linkForm = outObj["linkForm"]
                let o_dataType = outObj["dataType"]

                //进行dataType过滤
                if((dataTypeList.length>0 && dataTypeList.indexOf(o_dataType) === -1)){
                    continue
                }

                var paramOutObj ={
                    "name": o_name,
                    "nameEn": o_nameEn,
                    "linkFormEn": parentNameEN,
                    "linkForm": o_linkForm,
                    "subType":o_subType,
                    "subKey": parentNameEN + "##" + o_subType + "##" + o_nameEn,
                    "subText": parentNameCN + "-" + o_name,
                    "isAction":true,
                    "items": []
                }

                parentItem.items.push(paramOutObj)
            }
        }
        else if(parmtype === 2){
            let f_subType = "Function";
            var funList = jsonObj[f_subType]
            for (var f = 0; f < funList.length; f++)
            {
                var funObj = funList[f]
                if(funObj.hasOwnProperty("visible") && funObj["visible"] === false){
                    continue;
                }
                let f_name = funObj["nameCN"]
                let f_nameEn = funObj["nameEn"]
                let f_linkForm = funObj["linkForm"]

                var funItem = {
                    "name": f_name,
                    "nameEn": f_nameEn,
                    "linkFormEn": parentNameEN,
                    "linkForm": f_linkForm,
                    "subKey": parentNameEN + "##" +f_nameEn,
                    "subText": parentNameCN + "-" + f_name,
                    "isAction":true,
                    "items": []
                }

                parentItem.items.push(funItem)
            }
        }
    }


    function updateControlsParamterMenu(parmtype,dataType,inputControl,fillterTools){
        var controlsParamterObj = toolInfoObj.imageProcessCoatingJson;
        var controlsParamterItem = {"items":[]}
        if(Object.keys(controlsParamterObj).length === 0){
            return controlsParamterItem;
        }
        if(fillterTools === "" || fillterTools === "control"){
            var objKey = controlsParamterObj["objKey"]
            var objName = controlsParamterObj["objName"]
            var imageProcessList = controlsParamterObj["controls"]
            var transformedControl = { "name": objName, "items": [] }

            for(var imageProcessIndex = 0;imageProcessIndex < imageProcessList.length;imageProcessIndex++){
                var imageProcessObj = imageProcessList[imageProcessIndex]
                var controlName = imageProcessObj["objName"]
                var controlUuid = imageProcessObj["objUuid"]
                var linkFrom = imageProcessObj["linkFrom"]
                var transformedimageProcess = { "name": controlName,"items": [] }
                if(parmtype === 0){
                    //选择输入参数
                    var inList =  imageProcessObj["ins"]
                    for (var ins = 0; ins < inList.length; ins++)
                    {
                        var inObj = inList[ins]
                        var textIn = inObj["paramName"];
                        var nameEnIn =  inObj["paramNameEn"];
                        var paramIndexIn = inObj["paramIndex"]
                        var dataTypeIn = inObj["dataType"]
                        var inputControlIn = inObj["inputControl"]
                        var userInputIn = inObj["user_input"] //0:上层工具输入 1:用户输入
                        var firstClassNameEnIn = inObj["firstClassNameEn"]
                        var secondClassNameEnIn = inObj["secondClassNameEn"]
                        var algorithIndexIn = inObj["algorithIndex"]
                        var subTypeIn = inObj["subType"]
                        var i_value = inObj["value"]

                        //过滤上层工具输入
                        if(userInputIn === 0){
                            continue
                        }

                        if(inputControlIn === "") inputControlIn = "QLineEdit"
                        //如果是用户输入，进行inputControl过滤
                        if(userInputIn >0 && (inputControl.length>0 && inputControl.indexOf(inputControlIn) === -1)){
                            continue
                        }
                        //进行dataType过滤
                        if((dataType.length>0 && dataType.indexOf(dataTypeIn) === -1)){
                            continue
                        }

                        transformedimageProcess.items.push({ "name": textIn,"nameEn":nameEnIn,"paramIndex":paramIndexIn,"dataType":dataTypeIn,
                                                       "toolName":controlName,
                                                       "toolNameEn":controlUuid,
                                                       "tabName":objName,
                                                       "tabKey":objKey,
                                                       "linkForm": linkFrom,
                                                       "subType":subTypeIn,
                                                       "inputControl": inputControlIn,
                                                       "userInputIn":userInputIn,
                                                       "firstClassNameEn":firstClassNameEnIn,
                                                       "secondClassNameEn":secondClassNameEnIn,
                                                       "algorithIndex":algorithIndexIn,
                                                       "defaultValue": i_value,
                                                       "isAction":true,
                                                       "items": [] })
                    }
                }
                else if(parmtype === 1){
                    //选择输出参数
                    var outList  = imageProcessObj["outs"]
                    for (var out = 0; out < outList.length; out++)
                    {
                        var outObj = outList[out]
                        var textOut=outObj["paramName"];
                        var nameEnOut=  outObj["paramNameEn"];
                        var paramIndexOut= outObj["paramIndex"]
                        var dataTypeOut=outObj["dataType"]
                        var firstClassNameEnOut = outObj["firstClassNameEn"]
                        var secondClassNameEnOut = outObj["secondClassNameEn"]
                        var algorithIndexOut = outObj["algorithIndex"]
                        var subTypeOut = outObj["subType"]

                        //进行dataType过滤
                        if((dataType.length>0 && dataType.indexOf(dataTypeOut) === -1)){
                            continue
                        }

                        transformedimageProcess.items.push({ "name": textOut,"nameEn":nameEnOut,"paramIndex":paramIndexOut,"dataType":dataTypeOut,
                                                       "toolName":controlName,
                                                       "toolNameEn":controlUuid,
                                                       "tabName":objName,
                                                       "tabKey":objKey,
                                                       "linkForm": linkFrom,
                                                       "firstClassNameEn":firstClassNameEnOut,
                                                       "secondClassNameEn":secondClassNameEnOut,
                                                       "algorithIndex":algorithIndexOut,
                                                       "subType":subTypeOut,
                                                       "defaultValue": "",
                                                       "isAction":true,
                                                       "items": [] })
                    }
                }


                if(parmtype === 0 || parmtype === 1){
                    if (transformedimageProcess.items.length !== 0) {
                        transformedControl.items.push(transformedimageProcess)
                    }
                }
            }
            if (transformedControl.items.length !== 0) {
                controlsParamterItem.items.push(transformedControl)
            }
        }

        return controlsParamterItem;
    }

    function updateLinkableObjMenu(linkableObj){

        jsonDataModel= {"items":[]}

        var noneItem = { "name": "无", "nameEn": "clearSub","isAction":true, "items": [] }
        jsonDataModel.items.push(noneItem)


        for (var l = 0; l < linkableObj.length; l++)
        {
            var controlObj = linkableObj[l]

            var controlArr = controlObj["items"];

            var flag = controlArr.length === 0 ? true:false
            var controlItem =  { "name": controlObj["objName"],
                "nameEn": controlObj["objUuid"],
                "objKey": controlObj["objKey"],
                "objUuid": controlObj["objUuid"],
                "objName": controlObj["objName"],
                "isAction": flag,
                "items": [] }




            for (var p = 0; p < controlArr.length; p++)
            {
                var propertyObj = controlArr[p];

                var propertyItem = {
                    "name": propertyObj["propertyName"],

                    "objKey": propertyObj["objKey"],
                    "objUuid": propertyObj["objUuid"],
                    "objName": propertyObj["objName"],
                    "propertyKey": propertyObj["propertyKey"],
                    "propertyName": propertyObj["propertyName"],
                    "dataType": propertyObj["dataType"],
                    "inputControl": propertyObj["inputControl"],
                    "paramType": propertyObj["paramType"],


                    "isAction":true,
                    "items": []
                }

                controlItem.items.push(propertyItem)
            }
            jsonDataModel.items.push(controlItem)
        }
    }

    function clearModel(){
        // console.log("clearModel");
        jsonDataModel= {"items":[]}
    }

    function  updataCameraData(totalArray){

        var transformed = {"items":[]}

        totalArray.forEach(function(tabItem){
            for(var tabName in tabItem){
                var transformedTab = { "name": tabName, "items": [] }
                var toolData = tabItem[tabName]
                for(var toolName in toolData){
                    var transformedTool = { "name": toolName, "items": [] }
                    var paramList = toolData[toolName]
                    for(var paramIndex in paramList){
                         var paramObject = paramList[paramIndex]
                        transformedTool.items.push({"isAction":true, "name": paramObject.paramName,
                                                       "toolNameEn":paramObject.toolNameEn,
                                                       "subType":paramObject.subType,
                                                       "firstClassNameEn":paramObject.firstClassNameEn,
                                                       "secondClassNameEn":paramObject.secondClassNameEn,
                                                       "paramIndex":paramObject.paramIndex,
                                                       "algorithIndex":paramObject.algorithIndex})
                    }
                    transformedTab.items.push(transformedTool)
                }
                transformed.items.push(transformedTab)
            }
        });

        jsonDataModel = transformed
    }

}
