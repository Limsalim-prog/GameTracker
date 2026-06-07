#ifndef GAMETRACKER_H
#define GAMETRACKER_H

#include <QObject>
#include <QThread>
#include <QStringList>
#include <QTimer>
#include <QVariantMap>
#include "processworker.h"

class GameTracker : public QObject {
    Q_OBJECT
    Q_PROPERTY(int maxDuration READ maxDuration WRITE setMaxDuration NOTIFY maxDurationChanged)
    Q_PROPERTY(int currentDuration READ currentDuration NOTIFY currentDurationChanged)
    Q_PROPERTY(bool isOvertime READ isOvertime NOTIFY isOvertimeChanged)
    Q_PROPERTY(bool isPaused READ isPaused NOTIFY isPausedChanged)
    Q_PROPERTY(bool isTracking READ isTracking NOTIFY isTrackingChanged)
    Q_PROPERTY(QStringList openedGames READ openedGames NOTIFY openedGamesChanged)
    Q_PROPERTY(QVariantMap gameStats READ gameStats NOTIFY gameStatsChanged)
    Q_PROPERTY(bool autoDetect READ autoDetect WRITE setAutoDetect NOTIFY autoDetectChanged)

public:
    explicit GameTracker(QObject *parent = nullptr);
    ~GameTracker();

    int maxDuration() const { return m_maxDuration; }
    void setMaxDuration(int seconds);
    int currentDuration() const { return m_currentDuration; }
    bool isOvertime() const { return m_isOvertime; }
    bool isPaused() const { return m_isPaused; }
    bool isTracking() const { return m_isTracking; }
    QStringList openedGames() const { return m_openedGames; }
    QVariantMap gameStats() const { return m_gameStats; }
    bool autoDetect() const { return m_autoDetect; }
    void setAutoDetect(bool enabled);

    Q_INVOKABLE void startTracking(const QString &gameName);
    Q_INVOKABLE void stopTracking();
    Q_INVOKABLE void togglePause();
    Q_INVOKABLE QStringList getRunningProcesses();

    // FITUR BARU: Buka Folder & Hapus Histori
    Q_INVOKABLE void openDataFolder();
    Q_INVOKABLE void deleteHistoryItem(const QString &gameName);
    Q_INVOKABLE QString getAppIcon(const QString &exeName); // Fungsi baru

signals:
    void maxDurationChanged();
    void currentDurationChanged();
    void isOvertimeChanged();
    void isPausedChanged();
    void isTrackingChanged();
    void openedGamesChanged();
    void gameStatsChanged();
    void autoDetectChanged();
    void overtimeAlert();
    void autoStartAlert(QString gameName);

private slots:
    void handleDurationUpdate(int duration);
    void checkAutoDetect();

private:
    void loadHistoryFromFile();
    void saveHistoryToFile();

    int m_maxDuration;
    int m_currentDuration;
    bool m_isOvertime;
    bool m_isPaused;
    bool m_isTracking;
    bool m_autoDetect;
    QString m_currentGame;
    QStringList m_openedGames;
    QVariantMap m_gameStats;

    QThread *m_workerThread;
    ProcessWorker *m_worker;
    QTimer *m_autoTimer;
};

#endif // GAMETRACKER_H