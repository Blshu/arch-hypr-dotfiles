import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import QtQuick
import QtQuick.Layouts

PanelWindow {
    id: calWin
    required property bool open
    signal closeRequested()

    visible: open
    anchors { top: true }
    margins { top: 44 } // 기존 캘린더 팝업과 동일한 위치
    implicitWidth: 340
    implicitHeight: mainCol.implicitHeight + 28
    color: "transparent"
    exclusiveZone: 0
    WlrLayershell.layer: WlrLayer.Overlay

    // 0: 기존 캘린더, 1: KDE Connect
    property int activeTab: 0

    // KDE Connect 상태
    property string phoneId: ""
    property string phoneName: "연결된 기기 없음"
    property int phoneBattery: -1
    property bool phoneCharging: false

    onOpenChanged: {
        if (open) {
            kdeProc.running = false;
            kdeProc.running = true;
        }
    }

    Timer {
        running: calWin.open && calWin.activeTab === 1
        interval: 2500
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            kdeProc.running = false;
            kdeProc.running = true;
        }
    }

    Process {
        id: kdeProc
        command: ["sh", "-c", "
            LINE=$(kdeconnect-cli -a --id-name-only 2>/dev/null | head -n 1)
            if [ -z \"$LINE\" ]; then echo 'NONE'; exit 0; fi
            ID=$(echo \"$LINE\" | awk '{print $1}')
            NAME=$(echo \"$LINE\" | cut -d' ' -f2-)
            BAT=$(gdbus call --session --dest org.kde.kdeconnect --object-path \"/modules/kdeconnect/devices/$ID/battery\" --method org.freedesktop.DBus.Properties.Get org.kde.kdeconnect.device.battery charge 2>/dev/null | grep -oE '[0-9]+' | head -n 1)
            CHG=$(gdbus call --session --dest org.kde.kdeconnect --object-path \"/modules/kdeconnect/devices/$ID/battery\" --method org.freedesktop.DBus.Properties.Get org.kde.kdeconnect.device.battery isCharging 2>/dev/null | grep -oE 'true|false')
            echo \"$ID|$NAME|${BAT:--1}|${CHG:-false}\"
        "]
        stdout: StdioCollector {
            onStreamFinished: {
                const out = this.text.trim();
                if (!out || out === "NONE") {
                    calWin.phoneId = "";
                    calWin.phoneName = "연결된 기기 없음";
                    calWin.phoneBattery = -1;
                    calWin.phoneCharging = false;
                    return;
                }
                const parts = out.split("|");
                if (parts.length >= 4) {
                    calWin.phoneId = parts[0];
                    calWin.phoneName = parts[1];
                    calWin.phoneBattery = parseInt(parts[2]);
                    calWin.phoneCharging = (parts[3] === "true");
                }
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: 18
        color: "#ee292929"
        border.color: "#3d3d3d"
        border.width: 1

        ColumnLayout {
            id: mainCol
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: 14
            spacing: 12

            // 상단 알약 탭 바 (캘린더 / KDE Connect)
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 32
                radius: 16
                color: "#202020"
                border.color: "#3d3d3d"
                border.width: 1

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 3
                    spacing: 4

                    Repeater {
                        model: [
                            { idx: 0, icon: "󰃭", label: "캘린더" },
                            { idx: 1, icon: "", label: "KDE Connect" }
                        ]

                        delegate: Rectangle {
                            required property var modelData
                            readonly property bool selected: calWin.activeTab === modelData.idx

                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            radius: 13
                            color: selected ? "#83b2ff" : (tabArea.containsMouse ? "#2c2c2c" : "transparent")

                            RowLayout {
                                anchors.centerIn: parent
                                spacing: 6
                                Text {
                                    text: modelData.icon
                                    color: selected ? "#1e1e1e" : "#83b2ff"
                                    font.family: "JetBrainsMono Nerd Font"
                                    font.pixelSize: 11
                                }
                                Text {
                                    text: modelData.label
                                    color: selected ? "#1e1e1e" : "#cacfd0"
                                    font.family: "JetBrainsMono Nerd Font"
                                    font.pixelSize: 11
                                    font.bold: true
                                }
                            }

                            MouseArea {
                                id: tabArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    calWin.activeTab = modelData.idx;
                                    if (modelData.idx === 1) {
                                        kdeProc.running = false;
                                        kdeProc.running = true;
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // [TAB 0] 원래 있던 캘린더 UI 영역
            ColumnLayout {
                visible: calWin.activeTab === 0
                Layout.fillWidth: true
                spacing: 8

                // 👉 여기에 기존 캘린더 팝업의 월/일 헤더 & 달력 그리드 코드를 그대로 넣으면 돼!
            }

            // [TAB 1] KDE Connect 폰 상태 & 액션
            ColumnLayout {
                visible: calWin.activeTab === 1
                Layout.fillWidth: true
                spacing: 10

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 78
                    radius: 12
                    color: "#202020"
                    border.color: calWin.phoneId !== "" ? "#83b2ff" : "#3d3d3d"
                    border.width: 1

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 6

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8
                            Text {
                                text: calWin.phoneId !== "" ? "" : "󰄙"
                                color: calWin.phoneId !== "" ? "#83b2ff" : "#777777"
                                font.family: "JetBrainsMono Nerd Font"
                                font.pixelSize: 18
                            }
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 1
                                Text {
                                    text: calWin.phoneName
                                    color: "#ffffff"
                                    font.family: "JetBrainsMono Nerd Font"
                                    font.pixelSize: 12
                                    font.bold: true
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }
                                Text {
                                    text: calWin.phoneId !== ""
                                          ? (calWin.phoneCharging ? "⚡ 충전 중 • " : "연결됨 • ") + (calWin.phoneBattery >= 0 ? calWin.phoneBattery + "%" : "배터리 대기")
                                          : "같은 Wi-Fi에서 앱 실행 필요"
                                    color: "#89dceb"
                                    font.family: "JetBrainsMono Nerd Font"
                                    font.pixelSize: 10
                                }
                            }
                            Rectangle {
                                implicitWidth: 24; implicitHeight: 24; radius: 7
                                color: rfMouse.containsMouse ? "#353942" : "#292929"
                                Text { anchors.centerIn: parent; text: ""; color: "#83b2ff"; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 10 }
                                MouseArea {
                                    id: rfMouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        Quickshell.execDetached(["kdeconnect-cli", "--refresh"]);
                                        kdeProc.running = false;
                                        kdeProc.running = true;
                                    }
                                }
                            }
                        }

                        Rectangle {
                            visible: calWin.phoneBattery >= 0
                            Layout.fillWidth: true; height: 5; radius: 3; color: "#333333"
                            Rectangle {
                                width: parent.width * Math.min(1.0, Math.max(0.0, calWin.phoneBattery / 100.0))
                                height: parent.height; radius: 3
                                color: calWin.phoneCharging ? "#a6e3a1" : "#83b2ff"
                            }
                        }
                    }
                }

                // 세로/2열 콤팩트 액션 버튼
                GridLayout {
                    Layout.fillWidth: true
                    columns: 2
                    rowSpacing: 6
                    columnSpacing: 6
                    enabled: calWin.phoneId !== ""
                    opacity: calWin.phoneId !== "" ? 1.0 : 0.45

                    Repeater {
                        model: [
                            { label: "벨 울리기", icon: "", action: "ring" },
                            { label: "클립보드 전송", icon: "󰅌", action: "clip" },
                            { label: "파일 보내기", icon: "󰁦", action: "file" },
                            { label: "기기 설정", icon: "", action: "settings" }
                        ]

                        delegate: Rectangle {
                            required property var modelData
                            Layout.fillWidth: true
                            implicitHeight: 34
                            radius: 10
                            color: pMouse.containsMouse ? "#353942" : "#222222"
                            border.color: pMouse.containsMouse ? "#83b2ff" : "#3d3d3d"
                            border.width: 1

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 10
                                anchors.rightMargin: 10
                                spacing: 6
                                Text { text: modelData.icon; color: "#83b2ff"; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 12 }
                                Text { text: modelData.label; color: "#ffffff"; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 10; font.bold: true; Layout.fillWidth: true }
                            }

                            MouseArea {
                                id: pMouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    const id = calWin.phoneId;
                                    const act = modelData.action;
                                    if (act === "ring") {
                                        Quickshell.execDetached(["kdeconnect-cli", "-d", id, "--ring"]);
                                        Quickshell.execDetached(["notify-send", "KDE Connect", calWin.phoneName + " 벨 울림 🔔"]);
                                    } else if (act === "clip") {
                                        Quickshell.execDetached(["sh", "-c", "wl-paste | xargs -0 -I{} kdeconnect-cli -d '" + id + "' --share-text '{}' && notify-send 'KDE Connect' '클립보드 전송 완료'"]);
                                    } else if (act === "file") {
                                        calWin.closeRequested();
                                        Quickshell.execDetached(["sh", "-c", "F=$(zenity --file-selection 2>/dev/null); [ -n \"$F\" ] && kdeconnect-cli -d '" + id + "' --share \"$F\""]);
                                    } else if (act === "settings") {
                                        calWin.closeRequested();
                                        Quickshell.execDetached(["kdeconnect-settings"]);
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}