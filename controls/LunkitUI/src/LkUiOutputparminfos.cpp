#include "LkUiOutputparminfos.h"

LkUiOutputparminfos::LkUiOutputparminfos(QObject *parent)
    : QObject{parent}
{

}

QString LkUiOutputparminfos::name() const
{
    return m_name;
}

void LkUiOutputparminfos::setName(const QString &newName)
{
    if(m_name != newName)
    {
        m_name = newName;
        emit nameChanged();
    }
}
