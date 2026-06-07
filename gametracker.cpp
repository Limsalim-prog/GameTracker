#include "gametracker.h"
#include <QFile>
#include <QJsonDocument>
#include <QJsonObject>
#include <QJsonArray>
#include <QDebug>
#include <QDesktopServices>
#include <QUrl>
#include <QDir>
#ifdef Q_OS_WIN
#include <windows.h>
#include <tlhelp32.h>
#include <shellapi.h>
#endif

GameTracker::GameTracker(QObject *parent)
    : QObject(parent), m_maxDuration(0), m_currentDuration(0),
    m_isOvertime(false), m_isPaused(false), m_isTracking(false), m_autoDetect(false) {

    loadHistoryFromFile();

    m_workerThread = new QThread(this);
    m_worker = new ProcessWorker();
    m_worker->moveToThread(m_workerThread);

    connect(m_workerThread, &QThread::started, m_worker, &ProcessWorker::startScanning);
    connect(m_worker, &ProcessWorker::durationUpdated, this, &GameTracker::handleDurationUpdate);
    connect(m_worker, &ProcessWorker::finished, m_workerThread, &QThread::quit);

    m_autoTimer = new QTimer(this);
    connect(m_autoTimer, &QTimer::timeout, this, &GameTracker::checkAutoDetect);
    m_autoTimer->start(5000);
}

GameTracker::~GameTracker() {
    stopTracking();
    m_workerThread->wait();
    delete m_worker;
}

void GameTracker::setMaxDuration(int seconds) {
    if (m_maxDuration != seconds) {
        m_maxDuration = seconds;
        emit maxDurationChanged();
    }
}

void GameTracker::setAutoDetect(bool enabled) {
    if (m_autoDetect != enabled) {
        m_autoDetect = enabled;
        emit autoDetectChanged();
    }
}

// FITUR BARU: Buka Folder
void GameTracker::openDataFolder() {
    QDesktopServices::openUrl(QUrl::fromLocalFile(QDir::currentPath()));
}

// FITUR BARU: Hapus per barang
void GameTracker::deleteHistoryItem(const QString &gameName) {
    if (m_openedGames.contains(gameName)) {
        m_openedGames.removeAll(gameName);
        emit openedGamesChanged();
    }
    if (m_gameStats.contains(gameName)) {
        m_gameStats.remove(gameName);
        emit gameStatsChanged();
    }
    saveHistoryToFile();
}

void GameTracker::startTracking(const QString &gameName) {
    if (gameName.isEmpty() || m_workerThread->isRunning()) return;

    m_currentGame = gameName;
    m_currentDuration = 0;
    m_isOvertime = false;
    m_isPaused = false;
    m_isTracking = true;

    emit currentDurationChanged();
    emit isOvertimeChanged();
    emit isPausedChanged();
    emit isTrackingChanged();

    if (!m_openedGames.contains(gameName)) {
        m_openedGames.append(gameName);
        emit openedGamesChanged();
    }

    if (!m_gameStats.contains(gameName)) {
        m_gameStats[gameName] = 0;
        emit gameStatsChanged();
    }
    saveHistoryToFile();

    m_worker->setGameName(gameName);
    m_workerThread->start();
}

void GameTracker::stopTracking() {
    if (m_workerThread->isRunning()) {
        m_worker->stop();
    }
    m_isPaused = false;
    m_isTracking = false;

    // FIX AUTO-DETECT BRUTAL: Kalau distop manual, auto-detect ikutan mati
    if (m_autoDetect) {
        setAutoDetect(false);
    }

    emit isPausedChanged();
    emit isTrackingChanged();
    saveHistoryToFile();
}

void GameTracker::togglePause() {
    if (m_workerThread->isRunning()) {
        m_isPaused = !m_isPaused;
        if (m_isPaused) m_worker->pause();
        else m_worker->resume();
        emit isPausedChanged();
    }
}

void GameTracker::handleDurationUpdate(int duration) {
    m_currentDuration = duration;
    emit currentDurationChanged();

    int totalGameDur = m_gameStats.value(m_currentGame).toInt();
    m_gameStats[m_currentGame] = totalGameDur + 1;
    emit gameStatsChanged();

    if (m_maxDuration > 0 && m_currentDuration > m_maxDuration && !m_isOvertime) {
        m_isOvertime = true;
        emit isOvertimeChanged();
        emit overtimeAlert();
    }
}

void GameTracker::checkAutoDetect() {
    if (m_isTracking || !m_autoDetect) return;

    QStringList runningApps = getRunningProcesses();
    for (const QString &game : m_openedGames) {
        if (runningApps.contains(game)) {
            startTracking(game);
            emit autoStartAlert(game);
            break;
        }
    }
}

QString GameTracker::getAppIcon(const QString &exeName) {
#ifdef Q_OS_WIN
    // Kita cari path lengkap prosesnya dulu (simpelnya kita asumsikan di system path)
    // Untuk demo, kita pakai shell32 buat ambil icon standar dari exe tersebut
    QString tempPath = QDir::tempPath() + "/" + exeName + ".png";
    if (QFile::exists(tempPath)) return tempPath;

    SHFILEINFO sfi;
    if (SHGetFileInfo((wchar_t*)exeName.utf16(), FILE_ATTRIBUTE_NORMAL, &sfi, sizeof(sfi), SHGFI_ICON | SHGFI_USEFILEATTRIBUTES)) {
        // Logika konversi HICON ke QImage (disingkat)
        // Disarankan: Simpan sebagai .png di temp folder agar QML bisa load gampang
        return "qrc:/icons/default_game.png"; // Fallback ke icon default dulu
    }
#endif
    return "qrc:/icons/default_game.png";
}

QStringList GameTracker::getRunningProcesses() {
    QStringList list;
#ifdef Q_OS_WIN
    HANDLE hProcessSnap = CreateToolhelp32Snapshot(TH32CS_SNAPPROCESS, 0);
    if (hProcessSnap == INVALID_HANDLE_VALUE) return list;
    PROCESSENTRY32 pe32;
    pe32.dwSize = sizeof(PROCESSENTRY32);
    if (Process32First(hProcessSnap, &pe32)) {
        do {
            QString processName = QString::fromWCharArray(pe32.szExeFile);
            if (!list.contains(processName) && processName != "[System Process]") {
                list.append(processName);
            }
        } while (Process32Next(hProcessSnap, &pe32));
    }
    CloseHandle(hProcessSnap);
#endif
    list.sort();
    return list;
}

void GameTracker::loadHistoryFromFile() {
    QFile file("game_history.json");
    if (!file.open(QIODevice::ReadOnly)) return;

    QByteArray data = file.readAll();
    file.close();

    QJsonDocument doc = QJsonDocument::fromJson(data);
    QJsonObject obj = doc.object();

    QJsonArray array = obj["history"].toArray();
    m_openedGames.clear();
    for (int i = 0; i < array.size(); ++i) {
        m_openedGames.append(array[i].toString());
    }
    emit openedGamesChanged();

    QJsonObject statsObj = obj["stats"].toObject();
    m_gameStats = statsObj.toVariantMap();
    emit gameStatsChanged();
}

void GameTracker::saveHistoryToFile() {
    QFile file("game_history.json");
    if (!file.open(QIODevice::WriteOnly)) return;

    QJsonArray array;
    for (const QString &game : m_openedGames) {
        array.append(game);
    }

    QJsonObject obj;
    obj["history"] = array;
    obj["stats"] = QJsonObject::fromVariantMap(m_gameStats);

    QJsonDocument doc(obj);
    file.write(doc.toJson());
    file.close();
}