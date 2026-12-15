#ifndef LKUIOUTPUTPARMINFOS_H
#define LKUIOUTPUTPARMINFOS_H

#include <QObject>
#include <QtQml/qqmlregistration.h> // qmake需要这个头文件

class LkUiOutputparminfos : public QObject
{
    Q_OBJECT
    QML_ELEMENT // 关键宏：让类成为QML元素
    Q_PROPERTY(QString name READ name WRITE setName NOTIFY nameChanged)

public:
    explicit LkUiOutputparminfos(QObject *parent = nullptr);
    QString name() const;
    void setName(const QString &newName);

signals:
    void nameChanged();

private:
    QString m_name;
};

#endif // LKUIOUTPUTPARMINFOS_H
