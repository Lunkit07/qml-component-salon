// qml-component-salon —— Qt 自带控件 / 开源控件（FluentUI） / LunkitUI 自研控件效果演示程序
//
// 命令行参数（用于自动化检查，正常使用无需关心）：
//   --page <相对路径>      启动后直接打开指定演示页，例如 QtControls/ButtonsDemo.qml
//   --quit-after <毫秒>    指定时间后自动退出
//   --screenshot <文件>    退出前把主窗口截图保存为 PNG
//   --log <文件>           日志输出文件（默认 <exe目录>/logs/qml-component-salon.log）

#include <QApplication>
#include <QCommandLineParser>
#include <QDateTime>
#include <QDir>
#include <QFile>
#include <QMutex>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickStyle>
#include <QQuickWindow>
#include <QTextStream>
#include <QTimer>
#include <QtQml/qqmlextensionplugin.h>

#include <FluentUI.h>
#include <LunkitUI/LunkitUI.h>

#include <cstdio>

// FluentUI 以静态库方式链接，需要手动导入 QML 插件
Q_IMPORT_QML_PLUGIN(FluentUIPlugin)

namespace {

QFile g_logFile;
QMutex g_logMutex;

void messageHandler(QtMsgType type, const QMessageLogContext &ctx, const QString &msg)
{
    const char *level = "D";
    switch (type) {
    case QtDebugMsg: level = "D"; break;
    case QtInfoMsg: level = "I"; break;
    case QtWarningMsg: level = "W"; break;
    case QtCriticalMsg: level = "C"; break;
    case QtFatalMsg: level = "F"; break;
    }
    QString line = QStringLiteral("%1 [%2] %3")
                       .arg(QDateTime::currentDateTime().toString("hh:mm:ss.zzz"),
                            QString::fromLatin1(level), msg);
    if (ctx.file && type >= QtWarningMsg)
        line += QStringLiteral("  (%1:%2)").arg(QString::fromUtf8(ctx.file)).arg(ctx.line);

    QMutexLocker locker(&g_logMutex);
    const QByteArray bytes = line.toUtf8() + '\n';
    fwrite(bytes.constData(), 1, size_t(bytes.size()), stderr);
    fflush(stderr);
    if (g_logFile.isOpen()) {
        g_logFile.write(bytes);
        g_logFile.flush();
    }
}

} // namespace

int main(int argc, char *argv[])
{
    // 统一使用 Basic 风格，保证自定义控件背景与边框跨平台外观一致
    QQuickStyle::setStyle(QStringLiteral("Basic"));
    // Qt DataVisualization（3D 柱状图/曲面）在 Qt6 中依赖 OpenGL 渲染后端
    QQuickWindow::setGraphicsApi(QSGRendererInterface::OpenGL);

    QApplication app(argc, argv);
    QApplication::setApplicationName(QStringLiteral("qml-component-salon"));
    QApplication::setOrganizationName(QStringLiteral("Lunkit"));
    QApplication::setApplicationDisplayName(QStringLiteral("qml-component-salon · 控件效果演示"));

    QCommandLineParser parser;
    parser.addHelpOption();
    QCommandLineOption pageOpt(QStringLiteral("page"), QStringLiteral("startup page"), QStringLiteral("qml"));
    QCommandLineOption quitOpt(QStringLiteral("quit-after"), QStringLiteral("auto quit ms"), QStringLiteral("ms"));
    QCommandLineOption shotOpt(QStringLiteral("screenshot"), QStringLiteral("screenshot png"), QStringLiteral("file"));
    QCommandLineOption logOpt(QStringLiteral("log"), QStringLiteral("log file"), QStringLiteral("file"));
    parser.addOptions({pageOpt, quitOpt, shotOpt, logOpt});
    parser.process(app);

    QString logPath = parser.value(logOpt);
    if (logPath.isEmpty()) {
        QDir().mkpath(QCoreApplication::applicationDirPath() + QStringLiteral("/logs"));
        logPath = QCoreApplication::applicationDirPath() + QStringLiteral("/logs/qml-component-salon.log");
    }
    g_logFile.setFileName(logPath);
    g_logFile.open(QIODevice::WriteOnly | QIODevice::Truncate | QIODevice::Text);
    qInstallMessageHandler(messageHandler);

    QQmlApplicationEngine engine;
    FluentUI::registerTypes(&engine);
    LunkitUI::registerTypes(&engine);
    engine.rootContext()->setContextProperty(QStringLiteral("startupPage"), parser.value(pageOpt));

    QObject::connect(
        &engine, &QQmlApplicationEngine::objectCreationFailed, &app,
        []() { QCoreApplication::exit(-1); }, Qt::QueuedConnection);
    engine.loadFromModule("ComponentSalon", "Main");
    if (engine.rootObjects().isEmpty())
        return -1;

    const int quitAfter = parser.value(quitOpt).toInt();
    if (quitAfter > 0) {
        const QString shotPath = parser.value(shotOpt);
        QTimer::singleShot(quitAfter, &app, [&engine, shotPath]() {
            if (!shotPath.isEmpty()) {
                auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().constFirst());
                if (window) {
                    const bool ok = window->grabWindow().save(shotPath);
                    qInfo() << "screenshot" << shotPath << (ok ? "saved" : "FAILED");
                }
            }
            qInfo() << "auto quit";
            QCoreApplication::quit();
        });
    }

    return QApplication::exec();
}
