#ifndef LUNKITUI_H
#define LUNKITUI_H

#include <QtCore/qglobal.h>

#if defined(LUNKITUI_SHARED_LIB)
#  if defined(LUNKITUI_LIBRARY)
#    define LUNKITUI_EXPORT Q_DECL_EXPORT
#  else
#    define LUNKITUI_EXPORT Q_DECL_IMPORT
#  endif
#else
#  define LUNKITUI_EXPORT
#endif

class QQmlEngine;

namespace LunkitUI {
LUNKITUI_EXPORT void registerTypes(QQmlEngine *engine);
}

namespace lunkit::ui_kit {
LUNKITUI_EXPORT void initializeQmlEngine(QQmlEngine *engine);
}

#endif // LUNKITUI_H
