import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import Quickshell.Services.Notifications
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: ccRoot
    required property NotificationServer server
    required property bool dndEnabled
    signal toggleDnd()

    radius: 12
    color: "#202020"
    border.color: Theme.border
    border.width: 1

    implicitHeight: contentCol.implicitHeight + 20

    property real brightness: 0.7

    PwObjectTracker { objects: [ Pipewire.defaultAudioSink ] }

    Process {
        id: initProc
        command: ["sh", "-c", "brightnessctl -m | cut -d, -f4 | tr -d '%'"]
        running: true
        stdout: SplitParser {
            onRead: (data) => {
                const line = data.trim();
                if (line !== "") {
                    ccRoot.brightness = Math.max(0.05, Math.min(1.0, parseInt(line) / 100.0));
                }
            }
        }
    }

    ColumnLayout {
        id: contentCol
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: 10
        spacing: 8

        // 1. 상단 헤더 + DND / 전원 버튼
        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 24
            spacing: 6

            Text {
                text: "Control Center"
                color: "#ffffff"
                font.family: Theme.fontFamily
                font.pixelSize: 12
                font.bold: true
            }

            Item { Layout.fillWidth: true }

            // 방해 금지 (DND) 토글 버튼
            Rectangle {
                implicitWidth: 24; implicitHeight: 24; radius: 6
                color: ccRoot.dndEnabled ? Theme.cpuFg : (dndArea.containsMouse ? "#3d3d3d" : "#2d2d2d")
                Text {
                    anchors.centerIn: parent
                    text: ccRoot.dndEnabled ? "󰂛" : "󰂚"
                    color: ccRoot.dndEnabled ? "#1a1a1a" : Theme.cpuFg
                    font.family: Theme.fontFamily
                    font.pixelSize: 12
                }
                MouseArea {
                    id: dndArea
                    anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                    onClicked: ccRoot.toggleDnd()
                }
            }

            // 전원 메뉴 (wlogout)
            Rectangle {
                implicitWidth: 24; implicitHeight: 24; radius: 6
                color: pwrArea.containsMouse ? "#4a2a2a" : "#2d2d2d"
                Text {
                    anchors.centerIn: parent
                    text: ""
                    color: "#e74844"
                    font.family: Theme.fontFamily
                    font.pixelSize: 12
                }
                MouseArea {
                    id: pwrArea
                    anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                    onClicked: Quickshell.execDetached(["wlogout"])
                }
            }
        }

        // 2. 빠른 토글 타일 (유선 LAN + Sound)
        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 34
            spacing: 8

            Rectangle {
                id: ethTile
                property bool ethConnected: true
                property string ethDevice: ""

                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 8
                color: ethTile.ethConnected ? Theme.networkFg : "#2d2d2d"
                Behavior on color { ColorAnimation { duration: 150 } }

                Process {
                    command: ["sh", "-c", "nmcli -t -f DEVICE,TYPE,STATE device | grep ':ethernet:' | head -n1"]
                    running: true
                    stdout: SplitParser {
                        onRead: (data) => {
                            const parts = data.trim().split(":");
                            if (parts.length >= 3) {
                                ethTile.ethDevice = parts[0];
                                ethTile.ethConnected = (parts[2] === "connected");
                            }
                        }
                    }
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    spacing: 6
                    Text {
                        text: ethTile.ethConnected ? "󰈀" : "󰲛"
                        color: ethTile.ethConnected ? "#1a1a1a" : "#cacfd0"
                        font.family: Theme.fontFamily
                        font.pixelSize: 14
                    }
                    Text {
                        text: ethTile.ethConnected ? "Ethernet" : "Disconnected"
                        color: ethTile.ethConnected ? "#1a1a1a" : "#cacfd0"
                        font.family: Theme.fontFamily
                        font.pixelSize: 11
                        font.bold: true
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (!ethTile.ethDevice) return;
                        ethTile.ethConnected = !ethTile.ethConnected;
                        Quickshell.execDetached([
                            "nmcli", "device",
                            ethTile.ethConnected ? "connect" : "disconnect",
                            ethTile.ethDevice
                        ]);
                    }
                }
            }

            Rectangle {
                id: soundTile
                readonly property var sink: Pipewire.defaultAudioSink
                readonly property bool muted: sink?.audio?.muted ?? false

                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 8
                color: !soundTile.muted ? Theme.audioFg : "#2d2d2d"
                Behavior on color { ColorAnimation { duration: 150 } }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    spacing: 6
                    Text {
                        text: soundTile.muted ? "" : ""
                        color: !soundTile.muted ? "#1a1a1a" : "#cacfd0"
                        font.family: Theme.fontFamily
                        font.pixelSize: 14
                    }
                    Text {
                        text: soundTile.muted ? "Muted" : "Sound"
                        color: !soundTile.muted ? "#1a1a1a" : "#cacfd0"
                        font.family: Theme.fontFamily
                        font.pixelSize: 11
                        font.bold: true
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: if (soundTile.sink) soundTile.sink.audio.muted = !soundTile.muted
                }
            }
        }

        // 3. 볼륨 슬라이더
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2
            readonly property var sink: Pipewire.defaultAudioSink
            readonly property real currentVol: sink?.audio?.volume ?? 0

            RowLayout {
                Layout.fillWidth: true
                Text {
                    text: "  Volume"
                    color: Theme.audioFg
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                    font.bold: true
                }
                Item { Layout.fillWidth: true }
                Text {
                    text: Math.round(parent.parent.currentVol * 100) + "%"
                    color: Theme.textMuted
                    font.family: Theme.fontFamily
                    font.pixelSize: 10
                }
            }

            Slider {
                id: volSlider
                Layout.fillWidth: true
                implicitHeight: 16
                padding: 0
                from: 0.0; to: 1.0
                value: parent.currentVol
                onMoved: if (parent.sink) parent.sink.audio.volume = value

                background: Rectangle {
                    y: parent.height / 2 - height / 2
                    width: parent.width
                    height: 5
                    radius: 2.5
                    color: "#333333"
                    Rectangle {
                        width: volSlider.visualPosition * parent.width
                        height: parent.height
                        radius: 2.5
                        color: Theme.audioFg
                    }
                }
                handle: Rectangle {
                    x: volSlider.visualPosition * (volSlider.width - width)
                    y: volSlider.height / 2 - height / 2
                    width: 12; height: 12; radius: 6
                    color: "#ffffff"
                }
            }
        }

        // 4. 밝기 슬라이더
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            RowLayout {
                Layout.fillWidth: true
                Text {
                    text: "  Brightness"
                    color: "#f1c765"
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                    font.bold: true
                }
                Item { Layout.fillWidth: true }
                Text {
                    text: Math.round(ccRoot.brightness * 100) + "%"
                    color: Theme.textMuted
                    font.family: Theme.fontFamily
                    font.pixelSize: 10
                }
            }

            Slider {
                id: brightSlider
                Layout.fillWidth: true
                implicitHeight: 16
                padding: 0
                from: 0.05; to: 1.0
                value: ccRoot.brightness
                onMoved: {
                    ccRoot.brightness = value;
                    Quickshell.execDetached(["brightnessctl", "set", Math.round(value * 100) + "%"]);
                }

                background: Rectangle {
                    y: parent.height / 2 - height / 2
                    width: parent.width
                    height: 5
                    radius: 2.5
                    color: "#333333"
                    Rectangle {
                        width: brightSlider.visualPosition * parent.width
                        height: parent.height
                        radius: 2.5
                        color: "#f1c765"
                    }
                }
                handle: Rectangle {
                    x: brightSlider.visualPosition * (brightSlider.width - width)
                    y: brightSlider.height / 2 - height / 2
                    width: 12; height: 12; radius: 6
                    color: "#ffffff"
                }
            }
        }

        // 구분선
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 1
            color: Theme.border
        }

        // 5. 알림 히스토리 헤더 + Clear All 버튼
        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 20

            Text {
                text: "Notifications (" + ccRoot.server.trackedNotifications.values.length + ")"
                color: Theme.textMuted
                font.family: Theme.fontFamily
                font.pixelSize: 10
                font.bold: true
            }

            Item { Layout.fillWidth: true }

            Text {
                visible: ccRoot.server.trackedNotifications.values.length > 0
                text: "Clear"
                color: clearHover.containsMouse ? "#e74844" : Theme.clockFg
                font.family: Theme.fontFamily
                font.pixelSize: 10
                font.bold: true

                MouseArea {
                    id: clearHover
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        const items = ccRoot.server.trackedNotifications.values.slice();
                        for (let i = 0; i < items.length; i++) {
                            items[i].dismiss();
                        }
                    }
                }
            }
        }

        // 6. 알림 히스토리 목록 (없을 때는 안내 문구, 있으면 스크롤 리스트)
        Item {
            Layout.fillWidth: true
            implicitHeight: ccRoot.server.trackedNotifications.values.length === 0 ? 32 : Math.min(200, notifHistoryList.contentHeight)

            Text {
                anchors.centerIn: parent
                visible: ccRoot.server.trackedNotifications.values.length === 0
                text: "쌓인 알림이 없어"
                color: "#555555"
                font.family: Theme.fontFamily
                font.pixelSize: 10
            }

            ListView {
                id: notifHistoryList
                anchors.fill: parent
                visible: ccRoot.server.trackedNotifications.values.length > 0
                clip: true
                spacing: 6
                model: ccRoot.server.trackedNotifications

                delegate: Rectangle {
                    required property Notification modelData
                    width: notifHistoryList.width
                    implicitHeight: histCol.implicitHeight + 12
                    radius: 8
                    color: "#292929"
                    border.color: "#333333"
                    border.width: 1

                    ColumnLayout {
                        id: histCol
                        anchors.top: parent.top
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.margins: 6
                        spacing: 2

                        RowLayout {
                            Layout.fillWidth: true
                            Text {
                                Layout.fillWidth: true
                                text: modelData.appName || "App"
                                color: Theme.clockFg
                                font.family: Theme.fontFamily
                                font.pixelSize: 9
                                font.bold: true
                                elide: Text.ElideRight
                            }
                            Text {
                                text: ""
                                color: delHover.containsMouse ? "#ffffff" : "#666666"
                                font.family: Theme.fontFamily
                                font.pixelSize: 9
                                MouseArea {
                                    id: delHover
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: modelData.dismiss()
                                }
                            }
                        }

                        Text {
                            Layout.fillWidth: true
                            text: modelData.summary || ""
                            color: "#ffffff"
                            font.family: Theme.fontFamily
                            font.pixelSize: 10
                            font.bold: true
                            elide: Text.ElideRight
                        }

                        Text {
                            visible: text !== ""
                            Layout.fillWidth: true
                            text: modelData.body || ""
                            color: "#aeb4cd"
                            font.family: Theme.fontFamily
                            font.pixelSize: 10
                            wrapMode: Text.WordWrap
                            maximumLineCount: 2
                            elide: Text.ElideRight
                        }
                    }
                }
            }
        }
    }
}