#include "processworker.h"
#include <QThread>
#include <QDebug>

ProcessWorker::ProcessWorker(QObject *parent)
    : QObject(parent), m_running(false), m_isPaused(false), m_duration(0) {}

void ProcessWorker::setGameName(const QString &name) {
    QMutexLocker locker(&m_mutex);
    m_gameName = name;
    m_duration = 0;
    m_isPaused = false; // Reset pause pas mulai game baru
}

void ProcessWorker::stop() {
    QMutexLocker locker(&m_mutex);
    m_running = false;
}

void ProcessWorker::pause() {
    QMutexLocker locker(&m_mutex);
    m_isPaused = true;
}

void ProcessWorker::resume() {
    QMutexLocker locker(&m_mutex);
    m_isPaused = false;
}

void ProcessWorker::startScanning() {
    m_running = true;
    m_isPaused = false;

    while (true) {
        {
            QMutexLocker locker(&m_mutex);
            if (!m_running) break;
        }

        QThread::msleep(1000);

        {
            QMutexLocker locker(&m_mutex);
            if (!m_running) break; // Cek lagi jaga-jaga distop pas lagi sleep

            // Cek apakah lagi di-pause, kalau engga, baru jalanin detiknya
            if (!m_isPaused) {
                m_duration++;
                emit durationUpdated(m_duration);
            }
        }
    }
    emit finished();
}