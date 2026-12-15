#ifndef CHINESETOPINYIN_H
#define CHINESETOPINYIN_H

#include <QObject>
// #include <QtQml/qqmlregistration.h> // qmake需要这个头文件

#include <QStringList>
#include "LunkitUI/LunkitUI.h"

#ifdef quc
#if (QT_VERSION < QT_VERSION_CHECK(5,7,0))
#include <QtDesigner/QDesignerExportWidget>
#else
#include <QtUiPlugin/QDesignerExportWidget>
#endif

class QDESIGNER_WIDGET_EXPORT ChineseToPinyin : public QObject
#else
class LUNKITUI_EXPORT ChineseToPinyin : public QObject
#endif
{
    Q_OBJECT
    // QML_ELEMENT // 关键宏：让类成为QML元素

    QStringList listPY;
    QStringList listJP;
    explicit ChineseToPinyin(QObject *parent = nullptr);

public:
    static ChineseToPinyin *getInstance();

    //载入拼音文件
    void loadPY(const QString &fileName = "zhtopy.txt");
    //汉字转拼音
    Q_INVOKABLE QString zhToPY(const QString &chinese);
    //汉字转字母简拼
    Q_INVOKABLE QString zhToJP(const QString &chinese);
    //汉字转首字母
    Q_INVOKABLE QString zhToZM(const QString &chinese);
};

#endif // CHINESETOPINYIN_H
