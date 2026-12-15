#include "LkSampleTreeModel.h"
#include "ChineseToPinyin.h"

LkSampleTreeModel::LkSampleTreeModel(QObject *parent)
    : QStandardItemModel(parent)
{
    auto roles = QStandardItemModel::roleNames();
    roles.insert(PinYinRole, "TextPinYinRole");
    roles.insert(JianPinRole, "TextJianPinRole");
    roles.insert(ZhMainRole, "TextZhMainRole");
    roles.insert(FilterTextRole, "filterText");
    roles.insert(ToolIconRole, "toolIconPath");
    setItemRoleNames(roles);

    resetDefaultVisionTree();
}

QStandardItem *LkSampleTreeModel::makeItem(const QString &name, const QString &iconUrl) const
{
    auto *item = new QStandardItem(name);
    item->setEditable(false);
    auto *py = ChineseToPinyin::getInstance();
    item->setData(py->zhToPY(name), PinYinRole);
    item->setData(py->zhToJP(name), JianPinRole);
    item->setData(py->zhToZM(name), ZhMainRole);
    item->setData(name, FilterTextRole);
    if (!iconUrl.isEmpty())
        item->setData(iconUrl, ToolIconRole);
    return item;
}

int LkSampleTreeModel::countRecursive(const QStandardItem *item) const
{
    if (!item)
        return 0;
    int total = 0;
    for (int r = 0; r < item->rowCount(); ++r) {
        total += 1 + countRecursive(item->child(r));
    }
    return total;
}

int LkSampleTreeModel::totalNodeCount() const
{
    return countRecursive(invisibleRootItem());
}

void LkSampleTreeModel::clearAll()
{
    removeRows(0, rowCount());
    emit treeChanged();
}

int LkSampleTreeModel::addCategory(const QString &name, const QString &iconUrl)
{
    const QString icon = iconUrl.isEmpty()
                             ? QStringLiteral("qrc:/LunkitUI/assets/icons/folder.svg")
                             : iconUrl;
    auto *cat = makeItem(name, icon);
    invisibleRootItem()->appendRow(cat);
    emit treeChanged();
    return rowCount() - 1;
}

void LkSampleTreeModel::addToolItem(int categoryRow, const QString &name, const QString &iconUrl)
{
    if (categoryRow < 0 || categoryRow >= rowCount())
        return;
    const QString icon = iconUrl.isEmpty()
                             ? QStringLiteral("qrc:/LunkitUI/assets/icons/defaultIcon.png")
                             : iconUrl;
    auto *cat = item(categoryRow);
    if (!cat)
        return;
    cat->appendRow(makeItem(name, icon));
    emit treeChanged();
}

bool LkSampleTreeModel::removeAtIndex(const QModelIndex &idx)
{
    if (!idx.isValid())
        return false;
    const bool ok = removeRow(idx.row(), idx.parent());
    if (ok)
        emit treeChanged();
    return ok;
}

QString LkSampleTreeModel::textAtIndex(const QModelIndex &idx) const
{
    if (!idx.isValid())
        return QString();
    return data(idx, Qt::DisplayRole).toString();
}

void LkSampleTreeModel::resetDefaultVisionTree()
{
    removeRows(0, rowCount());

    struct GroupDef {
        const char *title;
        QStringList children;
    };
    const QList<GroupDef> defs = {
        {"图像采集与预处理", {"海康相机采图", "图像灰度化", "高斯滤波降噪", "自适应二值化"}},
        {"几何测量与定位", {"边缘直线卡尺", "圆弧卡尺拟合", "极耳宽度测量", "九点标定映射"}},
        {"AI 深度学习检测", {"深度学习分割", "涂布缺陷分类", "OCR 字符识别", "极片表面异常检测"}},
        {"通信与结果汇总", {"Modbus 寄存器写入", "TCP 结果推送", "NG 图像落盘归档"}}
    };

    for (const auto &g : defs) {
        auto *cat = makeItem(QString::fromUtf8(g.title),
                             QStringLiteral("qrc:/LunkitUI/assets/icons/folder.svg"));
        for (const QString &tool : g.children) {
            cat->appendRow(makeItem(tool, QStringLiteral("qrc:/LunkitUI/assets/icons/logicEditorIcon.svg")));
        }
        invisibleRootItem()->appendRow(cat);
    }
    emit treeChanged();
}
