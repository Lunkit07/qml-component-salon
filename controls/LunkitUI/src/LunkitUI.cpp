#include "LunkitUI/LunkitUI.h"
#include "ChineseToPinyin.h"
#include "LkTreeFilterProxyModel.h"
#include "LkVagueFilterProxyModel.h"
#include "LkSampleTreeModel.h"
#include "LkUiInputparminfos.h"
#include "LkUiOutputparminfos.h"

#include <QQmlContext>
#include <QQmlEngine>
#include <QtCore/qresource.h>

static void initLunkitUIResources()
{
    Q_INIT_RESOURCE(lunkitui_assets);
}

namespace LunkitUI {

void registerTypes(QQmlEngine *engine)
{
    initLunkitUIResources();

    if (!engine)
        return;

    if (engine->rootContext()->contextProperty(QStringLiteral("LkBaseChineseToPinyin")).isNull()) {
        engine->rootContext()->setContextProperty(QStringLiteral("LkBaseChineseToPinyin"),
                                                  ChineseToPinyin::getInstance());
    }
}

} // namespace LunkitUI

namespace lunkit::ui_kit {

void initializeQmlEngine(QQmlEngine *engine)
{
    LunkitUI::registerTypes(engine);
}

} // namespace lunkit::ui_kit
