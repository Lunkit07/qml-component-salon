#include "LkUiInputparminfos.h"

LkUiInputparminfos::LkUiInputparminfos(QObject *parent)
    : QObject{parent}
{

}

QString LkUiInputparminfos::name() const
{
    return m_name;
}

void LkUiInputparminfos::setName(const QString &newName)
{
    if(m_name != newName)
    {
        m_name = newName;
        emit nameChanged();
    }
}
