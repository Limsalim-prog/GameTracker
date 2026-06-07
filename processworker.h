#ifndef PROCESSWORKER_H
#define PROCESSWORKER_H

#include <QObject>
#include <QMutex>

class ProcessWorker : public QObject {
    Q_OBJECT
public:
    explicit ProcessWorker(QObject *parent = nullptr);
    void stop();
    void pause();   // FITUR BARU
    void resume();  // FITUR BARU
    void setGameName(const QString &name);

public slots:
    void startScanning();

signals:
    void durationUpdated(int currentDuration);
    void finished();

private:
    bool m_running;
    bool m_isPaused; // FITUR BARU
    QString m_gameName;
    int m_duration;
    QMutex m_mutex;
};

#endif // PROCESSWORKER_H