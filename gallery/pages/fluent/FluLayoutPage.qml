import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import FluentUI
import SalonFluent
import "../.."

// FluOrderTimeline & FluMasonryGrid 交互演示与说明页
ControlShowcase {
    id: page
    controlName: "FluOrderTimeline / FluMasonryGrid"
    moduleUri: "SalonFluent"
    brief: "基于 FluentUI 封装的时间轴控件（支持左/中/右三种对齐与动态追加节点）与自适应不等高卡片瀑布流控件"
    demoHeight: 500
    darkMode: FluTheme.dark

    guidePoints: [
        "【左侧：网购快递物流时间轴】在上方输入框填写最新签收动态（如『本人已签收，感谢快递小哥』），点击『+ 追加物流动态』立即插入顶部并高亮为[最新进展]。",
        "【三种时间轴排版】一键切换『左对齐』『居中交替』『右对齐』三种布局模式，满足订单追踪、审批记录、版本日志等不同排版场景。",
        "【右侧：周末灵感卡片瀑布流】填写卡片标题和简介点『+ 发布新卡片』当场插入瀑布流；拖动『列宽滑块』改变卡片宽度，多列不等高卡片会自动计算最短列并重排；点击卡片可点赞，点击卡片右上角 × 可删除。"
    ]

    codeExample: `import QtQuick
import QtQuick.Layouts
import FluentUI
import SalonFluent   // 前置条件：CMake 链接 SalonFluentplugin，main.cpp 使用 QApplication + Basic 风格

RowLayout {
    width: 860; height: 420   // 若作为子组件铺满父容器，可改为 anchors.fill: parent
    spacing: 12

    // 1. 快递物流/进度时间轴组件
    FluOrderTimeline {
        id: expressTimeline
        Layout.preferredWidth: 340
        Layout.fillHeight: true
        timelineMode: FluTimelineType.Left
        events: [
            { time: "05-12 14:25", text: "派送员王师傅（138****6688）正在派件中" },
            { time: "05-12 08:10", text: "快件已到达【同城高新集散中心】" },
            { time: "05-11 19:40", text: "顺丰速运已揽收快件" }
        ]
        // 动态追加最新进展：expressTimeline.prependEvent("05-12 16:05", "本人已签收")
    }

    // 2. 自适应多列不等高卡片瀑布流组件
    FluMasonryGrid {
        id: inspirationWall
        Layout.fillWidth: true
        Layout.fillHeight: true
        columnWidth: 185
        cards: [
            { title: "城市骑行路线", summary: "沿滨江绿道骑行18公里，吹晚风看落日。", tag: "户外运动", colorHex: "#0ea5e9" },
            { title: "手冲咖啡入门", summary: "水粉比1:15，92℃水温闷蒸30秒。", tag: "居家生活", colorHex: "#d97706" }
        ]
        // 发布新卡片：inspirationWall.addCard("周末露营", "带上天幕与折叠椅去草坪晒太阳", "自然露营", "#16a34a")
    }
}`

    apiList: [
        { name: "FluOrderTimeline.events", kind: "属性 (array)", desc: "时间轴节点数组：[{ time: '时间字符串', text: '进展描述' }]" },
        { name: "FluOrderTimeline.timelineMode", kind: "属性 (enum)", desc: "时间轴对齐方式：FluTimelineType.Left / Alternate / Right" },
        { name: "prependEvent(timeStr, text)", kind: "方法", desc: "向时间轴顶部追加一条最新动态（timeStr 留空时自动取当前时间）" },
        { name: "resetEvents()", kind: "方法", desc: "一键恢复时间轴到初始事件列表" },
        { name: "FluMasonryGrid.columnWidth", kind: "属性 (int)", desc: "瀑布流单列宽度（像素），容器宽度或列宽变化时自动计算列数并重排" },
        { name: "FluMasonryGrid.cards", kind: "属性 (array)", desc: "不等高卡片数组：[{ title, summary, tag, colorHex }]" },
        { name: "addCard(title, summary, tag, colorHex)", kind: "方法", desc: "向瀑布流顶部发布一张新卡片并触发 cardAdded 信号" },
        { name: "removeCard(idx)", kind: "方法", desc: "按索引删除指定卡片并自动重新紧凑排列" }
    ]

    readonly property var defaultExpressEvents: [
        { time: "05-12 14:25", text: "派送员王师傅（电话 138****6688）正在为您派件，请留意来电" },
        { time: "05-12 08:15", text: "快件到达【同城南山集散中心】，正准备发往社区营业点" },
        { time: "05-11 21:30", text: "顺丰速运已揽收快件，正在发往干线转运枢纽" },
        { time: "05-11 18:05", text: "商家已打包出库，包裹已交由快递员核验" },
        { time: "05-11 16:42", text: "您已下单成功（订单号：SF202605110982），等待商家备货" }
    ]

    readonly property var defaultInspirationCards: [
        {
            title: "城市滨江日落骑行路线",
            summary: "全程 18 公里平坦绿道，傍晚五点出发刚好能追上橘子海晚霞，沿途有三个补给驿站和观景木栈道，非常适合周末放松。",
            tag: "户外运动",
            colorHex: "#0ea5e9"
        },
        {
            title: "手冲咖啡新手三步入门",
            summary: "记住水粉比 1:15、水温 92℃、先注水闷蒸 30 秒，在家也能冲出干净果香。",
            tag: "居家生活",
            colorHex: "#d97706"
        },
        {
            title: "周末轻量化露营装备清单",
            summary: "不需要搬家式露营！一顶防晒黑胶天幕 + 两把月亮折叠椅 + 保温冰桶装满气泡水与水果，十分钟就能在郊野公园搭好营地。",
            tag: "自然露营",
            colorHex: "#16a34a"
        },
        {
            title: "治愈系周末阅读书单",
            summary: "推荐《长安的荔枝》与《人间草木》，篇幅轻快不枯燥，配一杯热茶刚好读完。",
            tag: "阅读充电",
            colorHex: "#8b5cf6"
        },
        {
            title: "15 分钟快手番茄滑蛋牛肉饭",
            summary: "牛肉逆纹切片腌制五分钟，番茄炒出浓郁红汁后倒入蛋液轻轻推散，汤汁拌米饭连吃两大碗！",
            tag: "家常菜谱",
            colorHex: "#ef4444"
        },
        {
            title: "阳台小绿植养护备忘",
            summary: "遵循『见干见湿』浇水原则，放在通风明亮的窗台最容易爆盆。",
            tag: "绿植园艺",
            colorHex: "#14b8a6"
        }
    ]

    readonly property var tagPalette: [
        { tag: "生活随笔", color: "#3b82f6" },
        { tag: "美食探店", color: "#f97316" },
        { tag: "周末出游", color: "#10b981" },
        { tag: "好物分享", color: "#ec4899" }
    ]
    property int publishCounter: 0

    RowLayout {
        anchors.fill: parent
        spacing: 14

        // ====================== 左栏：网购快递物流跟踪时间轴 ======================
        ColumnLayout {
            Layout.preferredWidth: Math.max(330, parent.width * 0.43)
            Layout.fillHeight: true
            spacing: 8

            RowLayout {
                Layout.fillWidth: true
                spacing: 6
                FluText {
                    text: "📦 网购快递物流跟踪"
                    font.pixelSize: 14
                    font.bold: true
                }
                Item { Layout.fillWidth: true }
                FluButton {
                    text: "左对齐"
                    implicitHeight: 26
                    onClicked: {
                        orderTimeline.timelineMode = FluTimelineType.Left
                        page.lastEvent = "物流时间轴已切换为：左对齐模式 (FluTimelineType.Left)"
                    }
                }
                FluButton {
                    text: "居中交替"
                    implicitHeight: 26
                    onClicked: {
                        orderTimeline.timelineMode = FluTimelineType.Alternate
                        page.lastEvent = "物流时间轴已切换为：居中交替模式 (FluTimelineType.Alternate)"
                    }
                }
                FluButton {
                    text: "右对齐"
                    implicitHeight: 26
                    onClicked: {
                        orderTimeline.timelineMode = FluTimelineType.Right
                        page.lastEvent = "物流时间轴已切换为：右对齐模式 (FluTimelineType.Right)"
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 6
                FluTextBox {
                    id: expressInput
                    Layout.fillWidth: true
                    placeholderText: "输入新物流动态…"
                    text: "本人已签收，感谢快递小哥！"
                    cleanEnabled: true
                }
                FluFilledButton {
                    text: "+ 追加物流动态"
                    onClicked: {
                        orderTimeline.prependEvent("", expressInput.text || "快件状态已更新")
                    }
                }
                FluButton {
                    text: "重置"
                    onClicked: orderTimeline.resetEvents()
                }
            }

            FluOrderTimeline {
                id: orderTimeline
                Layout.fillWidth: true
                Layout.fillHeight: true
                events: page.defaultExpressEvents

                onEventPrepended: (timeStr, txt) => {
                    page.lastEvent = "信号 eventPrepended -> [" + timeStr + "] " + txt + "（共 " + orderTimeline.eventCount + " 条）"
                }
                onEventsReset: {
                    page.lastEvent = "物流时间轴已恢复为默认 5 条配送记录"
                }
            }
        }

        // ====================== 右栏：周末生活灵感卡片瀑布流 ======================
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 8

            RowLayout {
                Layout.fillWidth: true
                spacing: 8
                FluText {
                    text: "🌿 周末生活灵感卡片瀑布流（共 " + masonryWall.cardCount + " 张）"
                    font.pixelSize: 14
                    font.bold: true
                }
                Item { Layout.fillWidth: true }
                FluText {
                    text: "列宽 " + Math.round(colWidthSlider.value) + "px"
                    font.pixelSize: 12
                }
                FluSlider {
                    id: colWidthSlider
                    Layout.preferredWidth: 115
                    from: 135
                    to: 245
                    stepSize: 5
                    value: 175
                    onValueChanged: {
                        masonryWall.columnWidth = Math.round(value)
                        page.lastEvent = "瀑布流列宽调整为 " + Math.round(value) + " px，卡片已自动重排"
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 6
                FluTextBox {
                    id: cardTitleInput
                    Layout.preferredWidth: 135
                    placeholderText: "卡片标题"
                    text: "周末逛花市拍照"
                }
                FluTextBox {
                    id: cardSummaryInput
                    Layout.fillWidth: true
                    placeholderText: "填写几句灵感简介（字数不同高度自动错落）…"
                    text: "早起去花卉市场挑一束向日葵和洋甘菊，回家插进玻璃瓶心情超好！"
                    cleanEnabled: true
                }
                FluFilledButton {
                    text: "+ 发布新卡片"
                    onClicked: {
                        const preset = page.tagPalette[page.publishCounter % page.tagPalette.length]
                        page.publishCounter += 1
                        masonryWall.addCard(
                            cardTitleInput.text,
                            cardSummaryInput.text,
                            preset.tag,
                            preset.color
                        )
                    }
                }
                FluButton {
                    text: "重置"
                    onClicked: {
                        masonryWall.resetCards(page.defaultInspirationCards)
                        page.lastEvent = "瀑布流已恢复默认 6 张周末灵感卡片"
                    }
                }
            }

            FluMasonryGrid {
                id: masonryWall
                Layout.fillWidth: true
                Layout.fillHeight: true
                columnWidth: Math.round(colWidthSlider.value)
                cards: page.defaultInspirationCards

                onCardAdded: (card) => {
                    page.lastEvent = "信号 cardAdded -> 已发布新卡片《" + card.title + "》（标签：" + card.tag + "）"
                }
                onCardRemoved: (idx, card) => {
                    page.lastEvent = "信号 cardRemoved -> 已删除卡片《" + card.title + "》，其余卡片已自动补位"
                }
                onCardClicked: (idx, card) => {
                    page.lastEvent = "信号 cardClicked -> 为《" + card.title + "》点赞 +1（当前 " + card.likes + " 人喜欢）"
                }
            }
        }
    }
}
