import QtQuick 2.15
import QtQuick.Controls 2.15
import QtMultimedia
import QtQuick.Shapes
import QtCore
import QtQuick.Dialogs
import Qt.labs.platform 1.1 as Platform
import QtQuick.Window 2.15
import com.gamemonitor 1.0

ApplicationWindow {
    id: window
    visible: true
    title: "Game Playtime Monitor"

    width: appSettings.windowWidth
    height: appSettings.windowHeight

    onWidthChanged: {
        if (visibility === Window.Windowed) {
            appSettings.windowWidth = window.width
        }
    }

    onHeightChanged: {
        if (visibility === Window.Windowed) {
            appSettings.windowHeight = window.height
        }
    }

    onVisibilityChanged: {
        if (visibility === Window.Windowed || visibility === Window.Maximized || visibility === Window.FullScreen) {
            appSettings.savedVisibility = visibility
        }
    }

    property var absoluteProcessList: []

    Platform.SystemTrayIcon {
        id: trayIcon
        visible: true
        tooltip: "Game Tracker Aktif"

        menu: Platform.Menu {
            Platform.MenuItem {
                text: "Buka Aplikasi"
                onTriggered: {
                    window.visibility = appSettings.savedVisibility
                    window.raise()
                    window.requestActivate()
                }
            }
            Platform.MenuItem {
                text: "Tutup Sepenuhnya"
                onTriggered: {
                    Qt.quit()
                }
            }
        }

        onActivated: {
            window.visibility = appSettings.savedVisibility
            window.raise()
            window.requestActivate()
        }
    }

    onClosing: (close) => {
        if (tracker.isTracking) {
            close.accepted = false
            window.hide()
            trayIcon.showMessage("Disembunyikan", "Aplikasi tetap memantau waktu bermainmu di background.", Platform.SystemTrayIcon.Information, 3000)
        }
    }

    Settings {
        id: appSettings
        property string alarmAudioPath: "file:///E:/Code_Uni/BikinApp/GameTracker/GameTracker/FileAudio/ehetenandayo.mp3"
        property bool savedDarkMode: true
        property bool savedAutoDetect: false
        property int savedH: 0
        property int savedM: 0
        property int savedS: 0
        property int windowWidth: 480
        property int windowHeight: 850
        property int savedVisibility: Window.Windowed
    }

    property bool isDarkMode: appSettings.savedDarkMode
    property color bgColor: isDarkMode ? "#121212" : "#f5f5f5"
    property color panelColor: isDarkMode ? "#1e1e1e" : "#ffffff"
    property color textColor: isDarkMode ? "#ffffff" : "#121212"
    property color subTextColor: isDarkMode ? "#aaaaaa" : "gray"
    property color accentColor: "#e53935"
    property color borderColor: isDarkMode ? "#333333" : "#cccccc"
    property color buttonBgColor: isDarkMode ? "#2c2c2c" : "#e0e0e0"
    property color buttonTextColor: isDarkMode ? "#ffffff" : "#000000"

    color: bgColor

    MediaPlayer {
        id: alarmPlayer
        source: appSettings.alarmAudioPath
        loops: MediaPlayer.Infinite
        audioOutput: AudioOutput {
            volume: 1.0
        }
    }

    FileDialog {
        id: audioDialog
        title: "Pilih Suara Notifikasi"
        nameFilters: ["Audio Files (*.mp3 *.wav)", "All Files (*)"]
        onAccepted: {
            appSettings.alarmAudioPath = selectedFile
        }
    }

    Shape {
        id: blobLeft
        width: parent.width * 0.7
        height: width
        x: -width * 0.3
        y: -height * 0.3
        opacity: isDarkMode ? 0.3 : 0.2
        z: -1

        ShapePath {
            strokeWidth: 0
            startX: 0
            startY: 0
            fillGradient: RadialGradient {
                centerX: blobLeft.width / 2
                centerY: blobLeft.height / 2
                centerRadius: blobLeft.width / 2
                focalX: centerX
                focalY: centerY
                GradientStop {
                    position: 0.0
                    color: accentColor
                }
                GradientStop {
                    position: 1.0
                    color: "transparent"
                }
            }
            PathLine { x: blobLeft.width; y: 0 }
            PathLine { x: blobLeft.width; y: blobLeft.height }
            PathLine { x: 0; y: blobLeft.height }
            PathLine { x: 0; y: 0 }
        }
    }

    Shape {
        id: blobRight
        width: parent.width * 0.8
        height: width
        x: parent.width - (width * 0.5)
        y: parent.height - (height * 0.5)
        opacity: isDarkMode ? 0.2 : 0.1
        z: -1

        ShapePath {
            strokeWidth: 0
            startX: 0
            startY: 0
            fillGradient: RadialGradient {
                centerX: blobRight.width / 2
                centerY: blobRight.height / 2
                centerRadius: blobRight.width / 2
                focalX: centerX
                focalY: centerY
                GradientStop {
                    position: 0.0
                    color: accentColor
                }
                GradientStop {
                    position: 1.0
                    color: "transparent"
                }
            }
            PathLine { x: blobRight.width; y: 0 }
            PathLine { x: blobRight.width; y: blobRight.height }
            PathLine { x: 0; y: blobRight.height }
            PathLine { x: 0; y: 0 }
        }
    }

    function formatTime(totalSeconds) {
        let h = Math.floor(totalSeconds / 3600)
        let m = Math.floor((totalSeconds % 3600) / 60)
        let s = totalSeconds % 60

        let hStr = h < 10 ? "0" + h : h
        let mStr = m < 10 ? "0" + m : m
        let sStr = s < 10 ? "0" + s : s

        return hStr + ":" + mStr + ":" + sStr
    }

    GameTracker {
        id: tracker

        onOvertimeAlert: {
            window.visibility = appSettings.savedVisibility
            window.raise()
            window.requestActivate()
            popupAlert.open()
            alarmPlayer.play()
        }

        onAutoStartAlert: function(gameName) {
            trayIcon.showMessage("Auto-Detect Aktif!", "Mulai memantau game: " + gameName, Platform.SystemTrayIcon.Information, 3000)
        }

        Component.onCompleted: {
            tracker.maxDuration = (appSettings.savedH * 3600) + (appSettings.savedM * 60) + appSettings.savedS
            tracker.autoDetect = appSettings.savedAutoDetect
        }
    }

    Connections {
        target: tracker
        function onAutoDetectChanged() {
            appSettings.savedAutoDetect = tracker.autoDetect
        }
    }

    ScrollView {
        id: mainScroll
        anchors.fill: parent
        anchors.margins: 20
        clip: true

        Column {
            width: mainScroll.availableWidth
            spacing: 15

            Item {
                width: parent.width
                height: 40

                Text {
                    text: "Game Playtime Monitor"
                    font.pixelSize: 22
                    font.bold: true
                    color: textColor
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                }

                Switch {
                    id: themeSwitch
                    text: checked ? "🌙" : "☀️"
                    checked: appSettings.savedDarkMode
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.right: parent.right
                    onCheckedChanged: {
                        appSettings.savedDarkMode = checked
                    }
                }
            }

            Text {
                text: "Atur Batas Waktu Bermain:"
                font.bold: true
                color: textColor
            }

            Row {
                spacing: 10
                width: parent.width

                TextField {
                    id: inputHours
                    text: appSettings.savedH > 0 ? appSettings.savedH.toString() : ""
                    placeholderText: "Jam"
                    placeholderTextColor: subTextColor
                    color: textColor
                    width: 70
                    validator: IntValidator {
                        bottom: 0
                    }
                    background: Rectangle {
                        color: panelColor
                        border.color: borderColor
                        radius: 4
                    }
                }

                Text {
                    text: ":"
                    color: textColor
                    topPadding: 10
                    font.bold: true
                }

                TextField {
                    id: inputMinutes
                    text: appSettings.savedM > 0 ? appSettings.savedM.toString() : ""
                    placeholderText: "Mnt"
                    placeholderTextColor: subTextColor
                    color: textColor
                    width: 70
                    validator: IntValidator {
                        bottom: 0
                        top: 59
                    }
                    background: Rectangle {
                        color: panelColor
                        border.color: borderColor
                        radius: 4
                    }
                }

                Text {
                    text: ":"
                    color: textColor
                    topPadding: 10
                    font.bold: true
                }

                TextField {
                    id: inputSeconds
                    text: appSettings.savedS > 0 ? appSettings.savedS.toString() : ""
                    placeholderText: "Dtk"
                    placeholderTextColor: subTextColor
                    color: textColor
                    width: 70
                    validator: IntValidator {
                        bottom: 0
                        top: 59
                    }
                    background: Rectangle {
                        color: panelColor
                        border.color: borderColor
                        radius: 4
                    }
                }

                Button {
                    width: 90
                    background: Rectangle {
                        color: parent.pressed ? Qt.darker(buttonBgColor, 1.2) : (parent.hovered ? Qt.lighter(buttonBgColor, 1.2) : buttonBgColor)
                        border.color: borderColor
                        radius: 4
                    }
                    contentItem: Text {
                        text: "Set Batas"
                        color: buttonTextColor
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        font.bold: true
                    }
                    onClicked: {
                        let h = parseInt(inputHours.text) || 0
                        let m = parseInt(inputMinutes.text) || 0
                        let s = parseInt(inputSeconds.text) || 0

                        appSettings.savedH = h
                        appSettings.savedM = m
                        appSettings.savedS = s

                        tracker.maxDuration = (h * 3600) + (m * 60) + s
                    }
                }

                Button {
                    width: 40
                    background: Rectangle {
                        color: parent.pressed ? Qt.darker(buttonBgColor, 1.2) : (parent.hovered ? Qt.lighter(buttonBgColor, 1.2) : buttonBgColor)
                        border.color: borderColor
                        radius: 4
                    }
                    contentItem: Text {
                        text: "🎵"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                    onClicked: {
                        audioDialog.open()
                    }
                }
            }

            Text {
                text: "Batas waktu aktif: " + formatTime(tracker.maxDuration)
                color: subTextColor
            }

            Row {
                width: parent.width
                spacing: 10

                Switch {
                    id: autoDetectSwitch
                    checked: tracker.autoDetect
                    onToggled: {
                        tracker.autoDetect = checked
                    }
                }

                Text {
                    text: "Auto-Detect Game Berjalan"
                    color: textColor
                    anchors.verticalCenter: parent.verticalCenter
                }
            }

            // --- FITUR PENCARIAN PINTAR YANG SUDAH DI-FIX ---
            Row {
                spacing: 10
                width: parent.width

                ComboBox {
                    id: processDropdown
                    width: parent.width - 50
                    model: ["Klik ikon 🔍 di kanan untuk memuat aplikasi..."]

                    background: Rectangle {
                        color: buttonBgColor
                        border.color: borderColor
                        radius: 4
                    }

                    // TextField Custom Independent (Anti Reset)
                    contentItem: TextField {
                        id: searchField
                        placeholderText: "Ketik untuk mencari aplikasi..."
                        placeholderTextColor: subTextColor
                        color: buttonTextColor
                        verticalAlignment: Text.AlignVCenter
                        leftPadding: 10
                        background: Rectangle {
                            color: "transparent"
                        }

                        // Hanya jalan ketika ada ketikan keyboard asli
                        onTextEdited: {
                            if (absoluteProcessList.length > 0) {
                                let filtered = absoluteProcessList.filter(function(item) {
                                    return item.toLowerCase().indexOf(searchField.text.toLowerCase()) > -1
                                })
                                processDropdown.model = filtered
                            }
                            if (!processDropdown.popup.visible) {
                                processDropdown.popup.open()
                            }
                        }
                    }

                    delegate: ItemDelegate {
                        width: processDropdown.width

                        background: Rectangle {
                            color: highlighted ? (isDarkMode ? "#333333" : "#e0e0e0") : panelColor
                        }

                        contentItem: Row {
                            spacing: 10
                            leftPadding: 10

                            Rectangle {
                                width: 20
                                height: 20
                                color: accentColor
                                radius: 4
                                Text {
                                    text: "🎮"
                                    anchors.centerIn: parent
                                    font.pixelSize: 12
                                }
                            }

                            Text {
                                text: modelData
                                color: textColor
                                verticalAlignment: Text.AlignVCenter
                            }
                        }

                        // Pas di-klik, pindahin namanya ke text field
                        onClicked: {
                            searchField.text = modelData
                            processDropdown.popup.close()
                        }
                    }

                    popup: Popup {
                        y: processDropdown.height - 1
                        width: processDropdown.width
                        implicitHeight: contentItem.implicitHeight
                        padding: 1

                        contentItem: ListView {
                            clip: true
                            implicitHeight: contentHeight
                            model: processDropdown.popup.visible ? processDropdown.delegateModel : null
                            currentIndex: processDropdown.highlightedIndex
                            ScrollIndicator.vertical: ScrollIndicator { }
                        }

                        background: Rectangle {
                            color: panelColor
                            border.color: borderColor
                            radius: 2
                        }
                    }
                }

                Button {
                    width: 40
                    background: Rectangle {
                        color: parent.pressed ? Qt.darker(buttonBgColor, 1.2) : (parent.hovered ? Qt.lighter(buttonBgColor, 1.2) : buttonBgColor)
                        border.color: borderColor
                        radius: 4
                    }
                    contentItem: Text {
                        text: "🔍"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                    // Tombol scan sekarang otomatis buka dropdown
                    onClicked: {
                        absoluteProcessList = tracker.getRunningProcesses()
                        processDropdown.model = absoluteProcessList
                        searchField.text = ""
                        processDropdown.popup.open()
                    }
                }
            }

            Row {
                spacing: 10
                width: parent.width

                Button {
                    width: parent.width
                    visible: !tracker.isTracking

                    background: Rectangle {
                        color: parent.pressed ? Qt.darker(accentColor, 1.2) : (parent.hovered ? Qt.lighter(accentColor, 1.2) : accentColor)
                        radius: 4
                    }

                    contentItem: Text {
                        text: "Mulai Pantau"
                        color: "white"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        font.bold: true
                    }

                    onClicked: {
                        if (searchField.text !== "" && searchField.text !== "Ketik untuk mencari aplikasi...") {
                            tracker.startTracking(searchField.text)
                        }
                    }
                }

                Button {
                    width: (parent.width - 10) / 2
                    visible: tracker.isTracking

                    background: Rectangle {
                        property color btnColor: tracker.isPaused ? "#4caf50" : "#ff9800"
                        color: parent.pressed ? Qt.darker(btnColor, 1.2) : (parent.hovered ? Qt.lighter(btnColor, 1.2) : btnColor)
                        radius: 4
                    }

                    contentItem: Text {
                        text: tracker.isPaused ? "▶️ Lanjutkan" : "⏸️ Pause"
                        color: "white"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        font.bold: true
                    }

                    onClicked: {
                        tracker.togglePause()
                    }
                }

                Button {
                    width: (parent.width - 10) / 2
                    visible: tracker.isTracking

                    background: Rectangle {
                        color: parent.pressed ? Qt.darker(buttonBgColor, 1.2) : (parent.hovered ? Qt.lighter(buttonBgColor, 1.2) : buttonBgColor)
                        border.color: borderColor
                        radius: 4
                    }

                    contentItem: Text {
                        text: "⏹️ Berhenti"
                        color: buttonTextColor
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        font.bold: true
                    }

                    onClicked: {
                        tracker.stopTracking()
                        alarmPlayer.stop()
                    }
                }
            }

            Rectangle {
                width: parent.width
                height: 100
                color: tracker.isOvertime ? (isDarkMode ? "#4a0b0b" : "#ffebee") : panelColor
                border.color: tracker.isOvertime ? accentColor : borderColor
                border.width: tracker.isOvertime ? 2 : 1
                radius: 8

                Column {
                    anchors.centerIn: parent
                    spacing: 5

                    Text {
                        text: tracker.isPaused ? "MENGHENTIKAN SEMENTARA..." : "DURASI BERMAIN:"
                        font.pixelSize: 12
                        font.bold: true
                        color: tracker.isOvertime && isDarkMode ? "#ffcccc" : subTextColor
                        anchors.horizontalCenter: parent.horizontalCenter
                    }

                    Text {
                        text: formatTime(tracker.currentDuration)
                        font.pixelSize: 36
                        font.bold: true
                        color: tracker.isOvertime ? (isDarkMode ? "#ffffff" : accentColor) : textColor
                        anchors.horizontalCenter: parent.horizontalCenter
                    }

                    Text {
                        text: tracker.isOvertime ? "STATUS: OVERTIME!" : "STATUS: AMAN"
                        color: tracker.isOvertime ? accentColor : "#4caf50"
                        font.bold: true
                        font.pixelSize: 12
                        anchors.horizontalCenter: parent.horizontalCenter
                        visible: !tracker.isPaused
                    }
                }
            }

            Item {
                width: parent.width
                height: 30

                Text {
                    text: "Statistik Total Main Game:"
                    font.bold: true
                    font.pixelSize: 14
                    color: textColor
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                }

                Button {
                    width: 35
                    height: 30
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter

                    background: Rectangle {
                        color: buttonBgColor
                        radius: 4
                    }

                    contentItem: Text {
                        text: "📁"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }

                    onClicked: {
                        tracker.openDataFolder()
                    }
                }
            }

            Rectangle {
                width: parent.width
                height: 160
                color: panelColor
                border.color: borderColor
                radius: 5

                ListView {
                    anchors.fill: parent
                    anchors.margins: 10
                    clip: true
                    model: Object.keys(tracker.gameStats)
                    spacing: 8

                    delegate: Item {
                        width: parent.width
                        height: 25

                        Row {
                            anchors.left: parent.left
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 10

                            Text {
                                text: modelData
                                color: textColor
                                width: 110
                                elide: Text.ElideRight
                                verticalAlignment: Text.AlignVCenter
                            }

                            Rectangle {
                                height: 18
                                radius: 3
                                color: accentColor
                                width: Math.max(5, Math.min(120, (tracker.gameStats[modelData] / 3600) * 120))
                            }

                            Text {
                                text: formatTime(tracker.gameStats[modelData])
                                color: subTextColor
                                verticalAlignment: Text.AlignVCenter
                                font.pixelSize: 12
                                width: 55
                            }
                        }

                        Button {
                            width: 25
                            height: 25
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter

                            background: Rectangle {
                                color: "transparent"
                            }

                            contentItem: Text {
                                text: "🗑️"
                                color: "#ff4444"
                                font.pixelSize: 14
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }

                            onClicked: {
                                tracker.deleteHistoryItem(modelData)
                            }
                        }
                    }
                    ScrollIndicator.vertical: ScrollIndicator { }
                }
            }
        }
    }

    Popup {
        id: popupAlert
        anchors.centerIn: parent
        width: 320
        height: 160
        modal: true
        focus: true
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

        background: Rectangle {
            color: panelColor
            border.color: accentColor
            border.width: 3
            radius: 10
        }

        onClosed: {
            alarmPlayer.stop()
        }

        Column {
            anchors.centerIn: parent
            spacing: 15

            Text {
                text: "⚠️ WAKTU HABIS!"
                font.pixelSize: 22
                font.bold: true
                color: accentColor
                anchors.horizontalCenter: parent.horizontalCenter
            }

            Text {
                text: "Kamu sudah melewati batas waktu!"
                color: textColor
                anchors.horizontalCenter: parent.horizontalCenter
            }

            Button {
                background: Rectangle {
                    color: parent.pressed ? Qt.darker(accentColor, 1.2) : (parent.hovered ? Qt.lighter(accentColor, 1.2) : accentColor)
                    radius: 4
                }

                contentItem: Text {
                    text: "Oke, Saya Berhenti"
                    color: "white"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    font.bold: true
                }

                anchors.horizontalCenter: parent.horizontalCenter

                onClicked: {
                    tracker.stopTracking()
                    alarmPlayer.stop()
                    popupAlert.close()
                }
            }
        }
    }
}