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
    property bool desktopVisible: true
    property bool dashboardVisible: true
    property string backend: root.home + "/.config/quickshell/ikaros/backend.py"
    property string home: Quickshell.env("HOME")
    function action(args) { Quickshell.execDetached(args) }
    function value(k) { return data[k] === undefined ? "—" : data[k] }
    function screenByName(name) {
        for (var i = 0; i < Quickshell.screens.length; ++i)
            if (Quickshell.screens[i].name === name) return Quickshell.screens[i]
        return Quickshell.screens[0]
    }
    property var widgetScreen: screenByName("eDP-2")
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
        radius: 14; color: "#d905030d"; border.color: "#6626d9f5"
        Layout.fillWidth: true
        ColumnLayout {
            id: body; anchors.fill: parent; anchors.margins: 14; spacing: 8
            Text { text: cardRoot.heading; color: "#26d9f5"; font.pixelSize: 14; font.bold: true; visible: text.length > 0 }
        }
    }
    component LabelText: Text {
        color: "#e8e6f2"; font.pixelSize: 15; font.family: "Terminess Nerd Font"; Layout.fillWidth: true; wrapMode: Text.Wrap; textFormat: Text.PlainText
    }
    component Meter: ColumnLayout {
        id: meterRoot
        property string label; property real amount: 0; property color accent: "#26d9f5"
        Layout.fillWidth: true; spacing: 3
        LabelText { text: meterRoot.label + "   " + (meterRoot.amount < 0 ? "N/A" : Math.round(meterRoot.amount) + "%") }
        Rectangle { Layout.fillWidth: true; implicitHeight: 6; radius: 3; color: "#211b38"
            Rectangle { width: parent.width * Math.max(0, Math.min(1, meterRoot.amount/100)); height: parent.height; radius: 3; color: meterRoot.accent }
        }
    }
    component ActionButton: Button {
        Layout.fillWidth: true
        palette.button: "#211b38"; palette.buttonText: "#e8e6f2"
        background: Rectangle { radius: 7; color: parent.down ? "#38204f" : "#211b38"; border.color: "#625b80" }
    }
    PanelWindow {
        screen: root.widgetScreen
        visible: root.desktopVisible
        WlrLayershell.namespace: "ikaros-desktop"
        WlrLayershell.layer: WlrLayer.Bottom
        exclusionMode: ExclusionMode.Ignore
        anchors { top: true; left: true }
        margins { top: 60; left: 24 }
        implicitWidth: 340; implicitHeight: desktopColumn.implicitHeight
        color: "transparent"
        ColumnLayout {
            id: desktopColumn; anchors.fill: parent; spacing: 12
            Card {
                heading: "__HOSTNAME__ // DESKTOP"
                LabelText { text: Qt.formatDateTime(clock.date,"HH:mm:ss"); font.pixelSize: 48; font.bold: true }
                LabelText { text: Qt.formatDateTime(clock.date,"dddd, dd MMMM yyyy"); color: "#d94df5" }
                LabelText { text: root.weather }
            }
            Card {
                heading: "SYSTEM TELEMETRY"
                Meter { label: "CPU"; amount: Number(root.data.cpu ?? 0) }
                Meter { label: "RAM"; amount: Number(root.data.ram ?? 0); accent: "#d94df5" }
                Meter { label: "Disk"; amount: Number(root.data.disk ?? 0); accent: "#ffb86b" }
                Meter { label: "Battery"; amount: Number(root.data.battery ?? -1); accent: "#42e8b4" }
                LabelText { text: root.value("cpuTemp") + "   " + root.value("gpuTemp") }
                LabelText { text: root.value("fan") + "   " + root.value("tlp") }
            }
        }
    }
    PanelWindow {
        screen: root.widgetScreen
        visible: root.dashboardVisible
        WlrLayershell.namespace: "ikaros-dashboard"
        WlrLayershell.layer: WlrLayer.Bottom
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
        exclusionMode: ExclusionMode.Ignore
        anchors { top: true; right: true }
        margins { top: 55; right: 18 }
        implicitWidth: 400; implicitHeight: Math.min(1150, screen ? screen.height - 75 : 900)
        color: "transparent"
        Rectangle {
            anchors.fill: parent; color: "#ed05030d"; radius: 16; border.color: "#6626d9f5"
            ScrollView {
                id: dashboardScroll
                anchors.fill: parent; anchors.margins: 12; contentWidth: availableWidth; clip: true
                ColumnLayout {
                    width: dashboardScroll.availableWidth; spacing: 10
                    RowLayout {
                        LabelText { text: "__HOSTNAME__ // CONTROL CENTER"; color: "#26d9f5"; font.bold: true }
                        // Button { text: "×"; onClicked: root.dashboardVisible = false }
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
                            Repeater { model: ["Mo","Tu","We","Th","Fr","Sa","Su"]; LabelText { required property string modelData; text: modelData; horizontalAlignment: Text.AlignHCenter; color: "#d94df5" } }
                            Repeater { model: 42; LabelText { required property int index; property int day: index - (cal.month.getDay()+6)%7 + 1; text: day > 0 && day <= new Date(cal.month.getFullYear(),cal.month.getMonth()+1,0).getDate() ? day.toString() : ""; horizontalAlignment: Text.AlignHCenter; color: day === clock.date.getDate() && cal.month.getMonth() === clock.date.getMonth() && cal.month.getFullYear() === clock.date.getFullYear() ? "#26d9f5" : "#e8e6f2" } }
                        }
                        LabelText { text: root.weather }
                    }
                    Card {
                        heading: "__HOSTNAME__ COMPANION / POWER"
                        Companion3D {
                            Layout.alignment: Qt.AlignHCenter
                            Layout.fillWidth: true
                            Layout.preferredHeight: 180
                            coding: root.data.coding === true
                        }
                        LabelText { text: "Power profile: " + root.value("tlp") }
                        RowLayout {
                            ActionButton { text: "Lock"; onClicked: root.action(["hyprlock"]) }
                            ActionButton { text: "Files"; onClicked: root.action(["dolphin"]) }
                            ActionButton { text: "Suspend"; onClicked: root.action(["systemctl","suspend"]) }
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
                        LabelText { text: "Volume " + root.value("volume") + "%" }
                        Slider { Layout.fillWidth: true; from: 0; to: 100; value: Number(root.data.volume ?? 0); onMoved: root.action(["wpctl","set-volume","-l","1","@DEFAULT_AUDIO_SINK@",Math.round(value)+"%"]) }
                        LabelText { text: "Brightness " + root.value("brightness") + "%" }
                        Slider { Layout.fillWidth: true; from: 2; to: 100; value: Number(root.data.brightness ?? 50); onMoved: root.action(["brightnessctl","set",Math.round(value)+"%"]) }
                    }
                    Card {
                        heading: "MEDIA"
                        LabelText { text: root.value("media") }
                        RowLayout {
                            Repeater { model: ["previous","play-pause","next"]; ActionButton { required property string modelData; text: modelData; onClicked: root.action(["sh",root.home+"/.config/waybar/media.sh",modelData]) } }
                        }
                    }
                    Card {
                        heading: "NOTIFICATIONS"
                        Repeater { model: root.data.notices ?? []; LabelText { required property string modelData; text: modelData; maximumLineCount: 2; elide: Text.ElideRight } }
                        ActionButton { text: "Recall last notification"; onClicked: root.action(["dunstctl","history-pop"]) }
                    }
                }
            }
        }
    }
}
