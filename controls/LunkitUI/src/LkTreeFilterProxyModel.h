#ifndef LKTREEFILTERPROXYMODEL_H
#define LKTREEFILTERPROXYMODEL_H

#include <QObject>
#include <QSortFilterProxyModel>
#include <QtQml/qqmlregistration.h>
#include "LunkitUI/LunkitUI.h"

class LUNKITUI_EXPORT LkTreeFilterProxyModel : public QSortFilterProxyModel
{
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QString searchText READ searchText NOTIFY searchTextChanged)
public:
    explicit LkTreeFilterProxyModel(QObject *parent = nullptr);
    bool filterAcceptsRow(int source_row, const QModelIndex &source_parent) const override;

    Q_INVOKABLE virtual void updateInvalidateFilter(const QString &newSearchText);
    QString searchText() const;

signals:
    void searchTextChanged();

protected:
    virtual bool hasMatchedLeafNode(int source_row, const QModelIndex &source_parent) const;

private:
    QString m_searchText;
    void setSearchText(const QString &newSearchText);
};

#endif // LKTREEFILTERPROXYMODEL_H
