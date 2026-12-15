#ifndef LKVAGUEFILTERPROXYMODEL_H
#define LKVAGUEFILTERPROXYMODEL_H

#include <QObject>
#include <QtQml/qqmlregistration.h>
#include "LunkitUI/LunkitUI.h"
#include "LkTreeFilterProxyModel.h"

class LUNKITUI_EXPORT LkVagueFilterProxyModel : public LkTreeFilterProxyModel
{
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(int filterPinYinRole READ filterPinYinRole WRITE setFilterPinYinRole)
    Q_PROPERTY(int filterJianPinRole READ filterJianPinRole WRITE setFilterJianPinRole)
    Q_PROPERTY(int filterZhMainRole READ filterZhMainRole WRITE setFilterZhMainRole)
public:
    explicit LkVagueFilterProxyModel(QObject *parent = nullptr)
        : LkTreeFilterProxyModel(parent)
    {
        setFilterRole(Qt::UserRole + 4);
    }

    bool filterAcceptsRow(int source_row, const QModelIndex &source_parent) const override;
    bool hasMatchedLeafNode(int source_row, const QModelIndex &source_parent) const override;

    Q_INVOKABLE QString getHighlightText(const QString &originalText,
                                         const QString &filterText,
                                         const QString &textPinYin,
                                         const QString &textJianPin,
                                         const QString &textZhMain) const;

    int filterPinYinRole() const;
    void setFilterPinYinRole(int newFilterPinYinRole);

    int filterJianPinRole() const;
    void setFilterJianPinRole(int newFilterJianPinRole);

    int filterZhMainRole() const;
    void setFilterZhMainRole(int newFilterZhMainRole);

private:
    int m_filterPinYinRole = Qt::UserRole + 1;
    int m_filterJianPinRole = Qt::UserRole + 2;
    int m_filterZhMainRole = Qt::UserRole + 3;
};

#endif // LKVAGUEFILTERPROXYMODEL_H
