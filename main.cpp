#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include "gametracker.h"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

    // Mendaftarkan class GameTracker ke QML
    qmlRegisterType<GameTracker>("com.gamemonitor", 1, 0, "GameTracker");

    QQmlApplicationEngine engine;

    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        []() { QCoreApplication::exit(-1); },
        Qt::QueuedConnection);

    // Nah, bagian ini udah gw ganti jadi "gametracker" sesuai nama project lu
    engine.loadFromModule("gametracker", "Main");

    return app.exec();
}