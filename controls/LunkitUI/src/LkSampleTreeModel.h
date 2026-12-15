#ifndef LKSAMPLETREEMODEL_H
#define LKSAMPLETREEMODEL_H

#include <QStandardItemModel>
#include <QtQml/qqmlregistration.h>
#include "LunkitUI/LunkitUI.h"

class LUNKITUI_EXPORT LkSampleTreeModel : public QStandardItemModel
{
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(int totalNodeCount READ totalNodeCount NOTIFY treeChanged)
public:
    enum Roles {
        PinYinRole = Qt::UserRole + 1,
        JianPinRole = Qt::UserRole + 2,
        ZhMainRole = Qt::UserRole + 3,
        FilterTextRole = Qt::UserRole + 4,
        ToolIconRole = Qt::UserRole + 5
    };

    explicit LkSampleTreeModel(QObject *parent = nullptr);

    int totalNodeCount() const;

    Q_INVOKABLE void resetDefaultVisionTree();
    Q_INVOKABLE void clearAll();
    Q_INVOKABLE int addCategory(const QString &name, const QString &iconUrl = QString());
    Q_INVOKABLE void addToolItem(int categoryRow, const QString &name, const QString &iconUrl = QString());
    Q_INVOKABLE bool removeAtIndex(const QModelIndex &idx);
    Q_INVOKABLE QString textAtIndex(const QModelIndex &idx) const;

signals:
    void treeChanged();

private:
    QStandardItem *makeItem(const QString &name, const QString &iconUrl) const;
    int countRecursive(const QStandardItem *item) const;
};

#endif // LKSAMPLETREEMODEL_H
