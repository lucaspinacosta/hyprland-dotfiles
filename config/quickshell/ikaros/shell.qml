import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

ShellRoot {
    id: root
    property var data: ({})
    property string weather: "Loading weather…"
    property string phone: "Phone unavailable"
    property var nowPlaying: ({})
    property bool notesReady: false
    property bool notesDirty: false
    property bool notesError: false
    property bool notesConflict: false
    property bool notesLegacyNewlines: false
    property string notesVersion: ""
    property bool desktopVisible: true
    property bool dashboardVisible: true
    property string backend: root.home + "/.config/quickshell/ikaros/backend.py"
    property string home: Quickshell.env("HOME")
    function action(args) { Quickshell.execDetached(args) }
    function value(k) { return data[k] === undefined ? "—" : data[k] }
    function timestamp(seconds) {
        var s = Math.max(0, Math.floor(seconds || 0))
        return Math.floor(s / 60) + ":" + (s % 60 < 10 ? "0" : "") + s % 60
    }
    function screenByName(name) {
        for (var i = 0; i < Quickshell.screens.length; ++i)
            if (Quickshell.screens[i].name === name) return Quickshell.screens[i]
        return Quickshell.screens[0]
    }
    property var widgetScreen: screenByName("eDP-2")
    property real sideTop: root.desktopVisible && widgetScreen && widgetScreen.width < 2 * (424 + desktopWindow.implicitWidth / 2 + 12) ? desktopWindow.margins.top + desktopWindow.implicitHeight + 12 : 60
    SystemClock { id: clock; precision: SystemClock.Seconds }
    Process {
        id: poll
        command: ["python3", root.backend]
        running: true
        stdout: StdioCollector { onStreamFinished: { try { root.data = JSON.parse(text) } catch(e) { console.warn(e) } } }
    }
    Timer { interval: 5000; running: true; repeat: true; onTriggered: if (!poll.running) poll.running = true }
    Process {
        id: weatherPoll
        command: ["python3", root.backend, "weather"]
        running: true
        stdout: StdioCollector { onStreamFinished: root.weather = text.trim() }
    }
    Timer { interval: 900000; running: true; repeat: true; onTriggered: if (!weatherPoll.running) weatherPoll.running = true }
    Process {
        id: phonePoll
        command: ["python3", root.backend, "phone"]
        running: true
        stdout: StdioCollector { onStreamFinished: root.phone = text.trim() || "Phone unavailable" }
    }
    Timer { interval: 30000; running: true; repeat: true; onTriggered: if (!phonePoll.running) phonePoll.running = true }
    Process {
        id: mediaPoll
        command: ["sh", root.home+"/.config/waybar/media.sh", "--details"]
        running: true
        stdout: StdioCollector { onStreamFinished: { try { root.nowPlaying = JSON.parse(text) } catch(e) { root.nowPlaying = {} } } }
    }
    Timer { interval: 2000; running: true; repeat: true; onTriggered: if (!mediaPoll.running) mediaPoll.running = true }
    Process {
        id: notesRead
        property string result: ""
        command: ["python3", root.backend, "notes-read"]
        running: true
        stdout: StdioCollector { onStreamFinished: notesRead.result = text }
        onExited: function(exitCode, exitStatus) {
            if (exitCode === 0 && exitStatus === 0) {
                try {
                    var value = JSON.parse(result)
                    if (typeof value.text !== "string" || typeof value.version !== "string") throw new Error("Invalid notes")
                    root.notesLegacyNewlines = value.text.indexOf("\r") !== -1
                    notesEdit.text = value.text
                    root.notesVersion = value.version
                    root.notesReady = true
                    root.notesError = false
                    return
                } catch(e) {}
            }
            root.notesError = true
        }
    }
    Process {
        id: notesWrite
        property string snapshot: ""
        property string result: ""
        command: ["python3", root.backend, "notes-write"]
        stdinEnabled: true
        stdout: StdioCollector { onStreamFinished: notesWrite.result = text }
        onStarted: write(JSON.stringify({text: snapshot, version: root.notesVersion}) + "\n")
        onExited: function(exitCode, exitStatus) {
            if (exitCode === 0 && exitStatus === 0) {
                try {
                    var version = JSON.parse(result)
                    if (typeof version !== "string") throw new Error("Invalid version")
                    root.notesVersion = version
                    root.notesDirty = notesEdit.text !== snapshot
                    root.notesError = false
                    return
                } catch(e) { root.notesConflict = true }
            } else if (exitCode === 3 && exitStatus === 0) {
                root.notesConflict = true
            } else {
                root.notesError = true
            }
        }
    }
    Timer {
        interval: 300; running: true; repeat: true
        onTriggered: {
            if (!root.notesReady && !notesRead.running) notesRead.running = true
            else if (root.notesReady && root.notesDirty && !root.notesConflict && !notesWrite.running) {
                notesWrite.snapshot = notesEdit.text
                notesWrite.result = ""
                notesWrite.running = true
            }
        }
    }
    IpcHandler {
        target: "dashboard"
        function toggle(): void { root.dashboardVisible = !root.dashboardVisible }
        function desktop(): void { root.desktopVisible = !root.desktopVisible }
    }
    component Card: Rectangle {
        id: cardRoot
        default property alias content: body.data
        property string heading: ""
        implicitHeight: body.implicitHeight + 28
        radius: 14; color: "#99090c1c"; border.color: "#668375bb"
        Layout.fillWidth: true
        ColumnLayout {
            id: body; anchors.fill: parent; anchors.margins: 14; spacing: 8
            Text { text: cardRoot.heading; color: "#a99af5"; font.pixelSize: 14; font.bold: true; visible: text.length > 0 }
        }
    }
    component LabelText: Text {
        color: "#e9e5f6"; font.pixelSize: 15; font.family: "Terminess Nerd Font"; Layout.fillWidth: true; wrapMode: Text.Wrap; textFormat: Text.PlainText
    }
    component Meter: ColumnLayout {
        id: meterRoot
        property string label; property real amount: 0; property color accent: "#67c8f3"
        Layout.fillWidth: true; spacing: 3
        LabelText { text: meterRoot.label + "   " + (meterRoot.amount < 0 ? "N/A" : Math.round(meterRoot.amount) + "%") }
        Rectangle { Layout.fillWidth: true; implicitHeight: 6; radius: 3; color: "#202641"
            Rectangle { width: parent.width * Math.max(0, Math.min(1, meterRoot.amount/100)); height: parent.height; radius: 3; color: meterRoot.accent }
        }
    }
    component ActionButton: Button {
        Layout.fillWidth: true
        palette.button: "#202641"; palette.buttonText: "#e9e5f6"
        background: Rectangle { radius: 7; color: parent.down ? "#37345a" : "#202641"; border.color: "#59567e" }
    }
    PanelWindow {
        id: desktopWindow
        screen: root.widgetScreen
        visible: root.desktopVisible
        WlrLayershell.namespace: "ikaros-desktop"
        WlrLayershell.layer: WlrLayer.Bottom
        exclusionMode: ExclusionMode.Ignore
        anchors { top: true }
        margins { top: 60 }
        implicitWidth: screen ? Math.max(1, Math.min(400, screen.width - 48)) : 400
        implicitHeight: desktopCard.implicitHeight
        color: "transparent"
        Card {
            id: desktopCard
            anchors.fill: parent
            heading: "DESKTOP"
            LabelText { text: Qt.formatDateTime(clock.date,"HH:mm:ss"); font.pixelSize: 48; font.bold: true; horizontalAlignment: Text.AlignHCenter; fontSizeMode: Text.HorizontalFit; minimumPixelSize: 12 }
            LabelText { text: Qt.formatDateTime(clock.date,"dddd, dd MMMM yyyy"); color: "#a99af5"; horizontalAlignment: Text.AlignHCenter }
            LabelText { text: root.weather; horizontalAlignment: Text.AlignHCenter }
        }
    }
    PanelWindow {
        id: companionWindow
        screen: root.widgetScreen
        visible: root.dashboardVisible && screen && screen.width >= 672 && screen.height > root.sideTop + 24
        WlrLayershell.namespace: "ikaros-companion"
        WlrLayershell.layer: WlrLayer.Bottom
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
        exclusionMode: ExclusionMode.Ignore
        anchors { top: true; right: true }
        margins { top: root.sideTop; right: 24 }
        implicitWidth: screen ? Math.max(1, Math.min(360, screen.width - 472)) : 360
        implicitHeight: screen ? Math.max(1, Math.min(screen.height - root.sideTop - 15, companionColumn.implicitHeight + 24)) : 1
        color: "transparent"
        Rectangle {
            anchors.fill: parent; color: "#73090c1c"; radius: 16; border.color: "#668375bb"
            ScrollView {
                id: companionScroll
                anchors.fill: parent; anchors.margins: 12; contentWidth: availableWidth; clip: true
                ColumnLayout {
                    id: companionColumn; width: companionScroll.availableWidth; spacing: 10
                    LabelText { text: "MEDIA & DEVICES"; color: "#a99af5"; font.bold: true }
                    Card {
                        heading: "NOW PLAYING"
                        Item {
                            Layout.fillWidth: true; implicitHeight: Math.max(100, Math.min(175, width * 0.55))
                            Rectangle {
                                anchors.fill: parent; radius: 8; color: "#202641"; clip: true
                                Image {
                                    id: albumArt
                                    anchors.fill: parent; source: root.nowPlaying.art || ""
                                    fillMode: Image.PreserveAspectCrop; asynchronous: true
                                }
                                Text {
                                    anchors.centerIn: parent; text: "♫"; color: "#668375bb"; font.pixelSize: 48
                                    visible: albumArt.status !== Image.Ready
                                }
                            }
                            Button {
                                anchors.right: parent.right; anchors.bottom: parent.bottom; anchors.margins: 10
                                width: 44; height: 44
                                text: root.nowPlaying.playing ? "❚❚" : "▶"
                                enabled: !!root.nowPlaying.available
                                Accessible.name: root.nowPlaying.playing ? "Pause" : "Play"
                                palette.buttonText: "#090c1c"
                                background: Rectangle { radius: 22; color: parent.enabled ? (parent.down ? "#8375bb" : "#a99af5") : "#59567e" }
                                onClicked: root.action(["sh", root.home+"/.config/waybar/media.sh", "play-pause"])
                            }
                        }
                        LabelText {
                            text: root.nowPlaying.available ? (root.nowPlaying.title || "Unknown title") : "No player available"
                            horizontalAlignment: Text.AlignHCenter; font.bold: true; maximumLineCount: 2; elide: Text.ElideRight
                        }
                        LabelText {
                            text: root.nowPlaying.available ? (root.nowPlaying.artist || "Unknown artist") : "—"
                            horizontalAlignment: Text.AlignHCenter; color: "#a99af5"; maximumLineCount: 1; elide: Text.ElideRight
                        }
                        Rectangle {
                            Layout.fillWidth: true; implicitHeight: 5; radius: 3; color: "#202641"
                            Rectangle {
                                height: parent.height; radius: 3; color: "#a99af5"
                                width: parent.width * (root.nowPlaying.duration > 0 ? Math.max(0, Math.min(1, root.nowPlaying.position / root.nowPlaying.duration)) : 0)
                            }
                        }
                        RowLayout {
                            LabelText { text: root.timestamp(root.nowPlaying.position); font.pixelSize: 12 }
                            LabelText { text: root.timestamp(root.nowPlaying.duration); font.pixelSize: 12; horizontalAlignment: Text.AlignRight }
                        }
                        RowLayout {
                            Repeater {
                                model: ["previous", "next"]
                                ActionButton {
                                    required property string modelData
                                    text: modelData
                                    enabled: !!root.nowPlaying.available
                                    onClicked: root.action(["sh", root.home+"/.config/waybar/media.sh", modelData])
                                }
                            }
                        }
                    }
                    Card {
                        heading: "POWER"
                        LabelText { text: "Power profile: " + root.value("tlp") }
                        GridLayout {
                            Layout.fillWidth: true; columns: companionScroll.availableWidth < 300 ? 1 : 3
                            ActionButton { text: "Lock"; onClicked: root.action(["hyprlock"]) }
                            ActionButton { text: "Files"; onClicked: root.action(["dolphin"]) }
                            ActionButton { text: "Suspend"; onClicked: root.action(["systemctl","suspend"]) }
                        }
                    }
                    Card {
                        heading: "NOTES"
                        ScrollView {
                            Layout.fillWidth: true; Layout.preferredHeight: 120
                            clip: true
                            TextArea {
                                id: notesEdit
                                enabled: root.notesReady
                                readOnly: root.notesLegacyNewlines
                                placeholderText: root.notesReady ? "Write a note…" : "Loading notes…"
                                color: "#e9e5f6"; placeholderTextColor: "#8885a2"
                                font.family: "Terminess Nerd Font"; font.pixelSize: 15
                                wrapMode: TextEdit.Wrap; textFormat: TextEdit.PlainText
                                background: Rectangle { radius: 7; color: "#202641"; border.color: "#59567e" }
                                onTextChanged: if (root.notesReady) root.notesDirty = true
                            }
                        }
                        LabelText {
                            visible: root.notesError || root.notesDirty || root.notesLegacyNewlines
                            text: root.notesLegacyNewlines ? "Read-only: notes contain CR line endings" : root.notesConflict ? "Conflict: unsaved edits; copy them before closing" : root.notesError ? (root.notesReady ? "Notes not saved; retrying…" : "Notes unavailable; retrying…") : "Unsaved changes…"
                            color: "#ffad85"; font.pixelSize: 12
                        }
                    }
                    Card {
                        heading: "KDE CONNECT"
                        LabelText { text: root.phone }
                    }
                }
            }
        }
    }
    PanelWindow {
        id: dashboardWindow
        property real topOffset: root.sideTop
        property real spaceBelow: screen ? screen.height - topOffset - 15 : 900
        screen: root.widgetScreen
        visible: root.dashboardVisible && spaceBelow > 24
        WlrLayershell.namespace: "ikaros-dashboard"
        WlrLayershell.layer: WlrLayer.Bottom
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
        exclusionMode: ExclusionMode.Ignore
        anchors { top: true; left: true }
        margins { top: topOffset; left: 24 }
        implicitWidth: screen ? Math.max(1, Math.min(400, screen.width - 48)) : 400; implicitHeight: Math.max(1, Math.min(1150, spaceBelow, dashboardColumn.implicitHeight + 24))
        color: "transparent"
        Rectangle {
            anchors.fill: parent; color: "#73090c1c"; radius: 16; border.color: "#668375bb"
            ScrollView {
                id: dashboardScroll
                anchors.fill: parent; anchors.margins: 12; contentWidth: availableWidth; clip: true
                ColumnLayout {
                    id: dashboardColumn; width: dashboardScroll.availableWidth; spacing: 10
                    RowLayout {
                        LabelText { text: "CONTROL CENTER"; color: "#a99af5"; font.bold: true }
                        // Button { text: "×"; onClicked: root.dashboardVisible = false }
                    }
                    Card {
                        heading: "SYSTEM TELEMETRY"
                        Meter { label: "CPU"; amount: Number(root.data.cpu ?? 0) }
                        Meter { label: "RAM"; amount: Number(root.data.ram ?? 0); accent: "#a99af5" }
                        Meter { label: "Disk"; amount: Number(root.data.disk ?? 0); accent: "#ffad85" }
                        Meter { label: "Battery"; amount: Number(root.data.battery ?? -1); accent: "#a99af5" }
                        LabelText { text: root.value("cpuTemp") + "   " + root.value("gpuTemp") }
                        LabelText { text: root.value("fan") + "   " + root.value("tlp") }
                    }
                    Card {
                        id: calendarCard
                        heading: "CALENDAR"
                        property date month: new Date(clock.date.getFullYear(),clock.date.getMonth(),1)
                        RowLayout {
                            Button { text: "‹"; onClicked: calendarCard.month = new Date(calendarCard.month.getFullYear(),calendarCard.month.getMonth()-1,1) }
                            LabelText { text: Qt.formatDateTime(calendarCard.month,"MMMM yyyy"); horizontalAlignment: Text.AlignHCenter }
                            Button { text: "›"; onClicked: calendarCard.month = new Date(calendarCard.month.getFullYear(),calendarCard.month.getMonth()+1,1) }
                        }
                        GridLayout {
                            id: cal; columns: 7; Layout.fillWidth: true
                            property date month: calendarCard.month
                            Repeater { model: ["Mo","Tu","We","Th","Fr","Sa","Su"]; LabelText { required property string modelData; text: modelData; horizontalAlignment: Text.AlignHCenter; color: "#a99af5" } }
                            Repeater { model: 42; LabelText { required property int index; property int day: index - (cal.month.getDay()+6)%7 + 1; text: day > 0 && day <= new Date(cal.month.getFullYear(),cal.month.getMonth()+1,0).getDate() ? day.toString() : ""; horizontalAlignment: Text.AlignHCenter; color: day === clock.date.getDate() && cal.month.getMonth() === clock.date.getMonth() && cal.month.getFullYear() === clock.date.getFullYear() ? "#67c8f3" : "#e9e5f6" } }
                        }

                    }
                    Card {
                        heading: "QUICK SETTINGS"
                        RowLayout {
                            ActionButton { text: "Wi-Fi: " + root.value("wifi"); onClicked: root.action(["nmcli","radio","wifi",root.data.wifi === "enabled" ? "off" : "on"]) }
                            ActionButton { text: "Bluetooth: " + root.value("bluetooth"); onClicked: root.action(["bluetoothctl","power",root.data.bluetooth === "yes" ? "off" : "on"]) }
                        }
                        RowLayout {
                            ActionButton { text: "Coffee " + root.value("coffee"); onClicked: root.action(["sh",root.home+"/.config/waybar/coffee-mode.sh","--toggle"]) }
                            ActionButton { text: "DND: " + root.value("dnd"); onClicked: root.action(["dunstctl","set-paused","toggle"]) }
                        }
                    }
                    Card {
                        heading: "NOTIFICATIONS"
                        Repeater { model: root.data.notices ?? []; LabelText { required property string modelData; text: modelData; maximumLineCount: 2; elide: Text.ElideRight } }
                        ActionButton { text: "Clear notifications"; onClicked: root.action(["dunstctl","history-clear"]) }
                    }
                }
            }
        }
    }
}
