import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell.Services.Notifications // 상단 import에 추가!
import Quickshell.Io

PanelWindow {
    id: bar
    required property string activePanel
    required property NotificationServer notifServer
    required property bool dndEnabled
    signal togglePanel(string panelName)
    signal closePanel()
    signal toggleDnd()

    readonly property bool isExpanded: activePanel !== "none"
    readonly property string avatarPath: "/home/blshu/.face"
    readonly property string displayName: "Blshu"

    property int dashTab: 0
    property string phoneId: ""
    property string phoneName: "연결된 기기 없음"
    property int phoneBattery: -1
    property bool phoneCharging: false

    anchors { top: true; left: true; right: true }
    // 애니메이션 중 Wayland 버퍼 재할당 방지 (제어센터 최대 높이 기준 고정)
    implicitHeight: 540
    color: "transparent"
    exclusiveZone: 30

    mask: Region {
        regions: [
            Region { item: mainCard },
            Region { item: ccPill }
        ]
    }

    PwObjectTracker { objects: [ Pipewire.defaultAudioSink ] }
    SystemClock { id: sysClock; precision: SystemClock.Seconds }

    HyprlandFocusGrab {
        active: bar.isExpanded
        windows: [ bar ]
        onCleared: bar.closePanel()
    }

    Timer {
        running: bar.activePanel === "dashboard" && bar.dashTab === 1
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
                    bar.phoneId = "";
                    bar.phoneName = "연결된 기기 없음";
                    bar.phoneBattery = -1;
                    bar.phoneCharging = false;
                    return;
                }
                const parts = out.split("|");
                if (parts.length >= 4) {
                    bar.phoneId = parts[0];
                    bar.phoneName = parts[1];
                    bar.phoneBattery = parseInt(parts[2]);
                    bar.phoneCharging = (parts[3] === "true");
                }
            }
        }
    }

    // =========================================================
    // 1. 중앙 메인 탑바 (여백 축소)
    // =========================================================
    Rectangle {
        id: mainCard
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: 4

        focus: bar.isExpanded
        Keys.onEscapePressed: if (bar.isExpanded) bar.closePanel()

        width: bar.activePanel === "dashboard" ? 580 : (topRow.implicitWidth + 18)
        height: bar.activePanel === "dashboard" ? 322 : 26
        radius: bar.activePanel === "dashboard" ? 16 : 13
        color: Theme.bg
        border.color: Theme.border
        border.width: 1
        clip: true

        Behavior on width {
            NumberAnimation {
                duration: 320
                easing.type: Easing.OutBack
                easing.overshoot: 1.25
            }
        }
        Behavior on height {
            NumberAnimation {
                duration: 340
                easing.type: Easing.OutBack
                easing.overshoot: 1.35
            }
        }
        Behavior on radius {
            NumberAnimation {
                duration: 240
                easing.type: Easing.OutCubic
            }
        }
        ColumnLayout {
            anchors.fill: parent
            spacing: 0
            // 상단 바 콘텐츠
            Item {
                Layout.fillWidth: true
                implicitHeight: 26

                RowLayout {
                    id: topRow
                    anchors.centerIn: parent
                    spacing: 10

                    Text {
                        id: archLogo
                        text: ""
                        color: archHover.containsMouse ? Theme.clockFg : "#ffffff"
                        font.family: Theme.fontFamily
                        font.pixelSize: 12

                        Behavior on color { ColorAnimation { duration: 150 } }

                        MouseArea {
                            id: archHover
                            anchors.fill: parent
                            hoverEnabled: true
                        }
                    }

                    Text {
                        text: Qt.formatTime(sysClock.date, "hh:mm AP") + " 󰥔"
                        color: Theme.clockFg
                        font.family: Theme.fontFamily
                        font.pixelSize: 11
                        font.bold: true

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: bar.togglePanel("dashboard")
                        }
                    }

                    Workspaces {}

                    Text {
                        readonly property var player: Mpris.players.values[0] ?? null
                        visible: bar.activePanel !== "dashboard" && player !== null
                        text: player ? ((player.isPlaying ? " " : " ") + player.trackTitle) : ""
                        color: Theme.mprisFg
                        font.family: Theme.fontFamily
                        font.pixelSize: 11
                        elide: Text.ElideRight
                        Layout.maximumWidth: 145

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: parent.player?.togglePlaying()
                        }
                    }

                    Text {
                        readonly property var sink: Pipewire.defaultAudioSink
                        readonly property int vol: Math.round((sink?.audio?.volume ?? 0) * 100)
                        readonly property bool muted: sink?.audio?.muted ?? false

                        text: muted ? "muted " : (vol + "% ")
                        color: muted ? "#e74844" : Theme.audioFg
                        font.family: Theme.fontFamily
                        font.pixelSize: 11

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: if (parent.sink) parent.sink.audio.muted = !parent.muted
                            onWheel: (wheel) => {
                                if (!parent.sink) return;
                                const step = wheel.angleDelta.y > 0 ? 0.05 : -0.05;
                                parent.sink.audio.volume = Math.max(0, Math.min(1.5, parent.sink.audio.volume + step));
                            }
                        }
                    }

                    SystemTray {}
                }
            }

            // 구분선
            Rectangle {
                visible: bar.activePanel === "dashboard"
                Layout.fillWidth: true
                Layout.leftMargin: 10
                Layout.rightMargin: 10
                implicitHeight: 1
                color: Theme.border
            }

            // 확장 대시보드 (안쪽 여백 압축)
            // 탭 스위처 (기본 / KDE Connect)
            Rectangle {
                visible: bar.activePanel === "dashboard"
                opacity: bar.activePanel === "dashboard" ? 1.0 : 0.0
                Behavior on opacity { NumberAnimation { duration: bar.activePanel === "dashboard" ? 220 : 90 } }

                Layout.fillWidth: true
                Layout.leftMargin: 10
                Layout.rightMargin: 10
                Layout.topMargin: 8
                implicitHeight: 28
                radius: 14
                color: "#202020"
                border.color: Theme.border
                border.width: 1

                Item {
                    id: tabTrack
                    anchors.fill: parent
                    anchors.margins: 3

                    // 슬라이딩 파란 알약 배경
                    Rectangle {
                        width: (tabTrack.width - 4) / 2
                        height: tabTrack.height
                        x: bar.dashTab === 0 ? 0 : (width + 4)
                        radius: 11
                        color: Theme.clockFg

                        Behavior on x {
                            NumberAnimation {
                                duration: 260
                                easing.type: Easing.OutBack
                                easing.overshoot: 1.2
                            }
                        }
                    }

                    RowLayout {
                        anchors.fill: parent
                        spacing: 4

                        Repeater {
                            model: [
                                { idx: 0, icon: "󰃭", label: "기본" },
                                { idx: 1, icon: "", label: "KDE Connect" }
                            ]

                            delegate: Item {
                                required property var modelData
                                readonly property bool selected: bar.dashTab === modelData.idx

                                Layout.fillWidth: true
                                Layout.fillHeight: true

                                RowLayout {
                                    anchors.centerIn: parent
                                    spacing: 5
                                    Text {
                                        text: modelData.icon
                                        color: selected ? "#1e1e1e" : Theme.clockFg
                                        font.family: Theme.fontFamily
                                        font.pixelSize: 11
                                        Behavior on color { ColorAnimation { duration: 180 } }
                                    }
                                    Text {
                                        text: modelData.label
                                        color: selected ? "#1e1e1e" : "#cacfd0"
                                        font.family: Theme.fontFamily
                                        font.pixelSize: 10
                                        font.bold: true
                                        Behavior on color { ColorAnimation { duration: 180 } }
                                    }
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        bar.dashTab = modelData.idx;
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
            }

            // [TAB 0] 기존 확장 대시보드 (프로필 + 노래 / 캘린더)
            RowLayout {
                visible: bar.activePanel === "dashboard" && bar.dashTab === 0
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.margins: 10
                Layout.topMargin: 8
                spacing: 10
                opacity: bar.activePanel === "dashboard" ? 1.0 : 0.0
                Behavior on opacity {
                    NumberAnimation {
                        duration: bar.activePanel === "dashboard" ? 220 : 90
                        easing.type: Easing.OutCubic
                    }
                }

                // 왼쪽 카드: 프로필 + 노래
                Rectangle {
                    Layout.preferredWidth: 240
                    Layout.fillHeight: true
                    radius: 12
                    color: "#202020"
                    border.color: Theme.border
                    border.width: 1

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 10

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 10

                            Rectangle {
                                implicitWidth: 46; implicitHeight: 46; radius: 23
                                color: "#3d3d3d"
                                border.color: Theme.clockFg; border.width: 2
                                clip: true

                                Image {
                                    id: avatarImg
                                    anchors.fill: parent
                                    source: "file://" + bar.avatarPath
                                    fillMode: Image.PreserveAspectCrop
                                    visible: status === Image.Ready
                                }
                                Text {
                                    anchors.centerIn: parent
                                    visible: avatarImg.status !== Image.Ready
                                    text: ""
                                    color: "#cacfd0"
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 18
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 2
                                Text {
                                    text: bar.displayName
                                    color: "#ffffff"
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 15; font.bold: true
                                }
                                Text {
                                    text: "blshu@archbtw"
                                    color: Theme.textMuted
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 10
                                }
                            }
                        }

                        Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: Theme.border }

                        Item {
                            id: musicBox
                            readonly property var player: Mpris.players.values[0] ?? null
                            Layout.fillWidth: true
                            Layout.fillHeight: true

                            ColumnLayout {
                                anchors.fill: parent
                                spacing: 6

                                Text {
                                    text: musicBox.player ? "󰎈 NOW PLAYING" : "󰎊 NO MEDIA"
                                    color: Theme.clockFg
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 10; font.bold: true
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 8

                                    Rectangle {
                                        implicitWidth: 46; implicitHeight: 46; radius: 8
                                        color: "#333333"; clip: true

                                        Image {
                                            id: albumArt
                                            anchors.fill: parent
                                            source: musicBox.player?.trackArtUrl ?? ""
                                            fillMode: Image.PreserveAspectCrop
                                            visible: status === Image.Ready
                                        }
                                        Text {
                                            anchors.centerIn: parent
                                            visible: albumArt.status !== Image.Ready
                                            text: ""
                                            color: Theme.textMuted
                                            font.family: Theme.fontFamily
                                            font.pixelSize: 18
                                        }
                                    }

                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        spacing: 2
                                        Text {
                                            Layout.fillWidth: true
                                            text: musicBox.player?.trackTitle || "재생 중인 노래 없음"
                                            color: "#ffffff"
                                            font.family: Theme.fontFamily
                                            font.pixelSize: 12; font.bold: true
                                            elide: Text.ElideRight
                                        }
                                        Text {
                                            Layout.fillWidth: true
                                            text: musicBox.player?.trackArtist || "-"
                                            color: Theme.textMuted
                                            font.family: Theme.fontFamily
                                            font.pixelSize: 10
                                            elide: Text.ElideRight
                                        }
                                    }
                                }

                                Item { Layout.fillHeight: true }

                                RowLayout {
                                    visible: musicBox.player !== null
                                    Layout.alignment: Qt.AlignHCenter
                                    spacing: 20

                                    Text {
                                        text: ""; color: "#cacfd0"
                                        font.family: Theme.fontFamily; font.pixelSize: 14
                                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: musicBox.player?.previous() }
                                    }
                                    Text {
                                        text: musicBox.player?.isPlaying ? "" : ""; color: Theme.clockFg
                                        font.family: Theme.fontFamily; font.pixelSize: 16
                                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: musicBox.player?.togglePlaying() }
                                    }
                                    Text {
                                        text: ""; color: "#cacfd0"
                                        font.family: Theme.fontFamily; font.pixelSize: 14
                                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: musicBox.player?.next() }
                                    }
                                }
                            }
                        }
                    }
                }

                // 오른쪽 카드: 캘린더
                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: 12
                    color: "#202020"
                    border.color: Theme.border
                    border.width: 1

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 6

                        RowLayout {
                            Layout.fillWidth: true
                            Text {
                                text: "◀"; color: Theme.textMuted; font.pixelSize: 11
                                MouseArea {
                                    anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                    onClicked: { if (calGrid.month === 0) { calGrid.month = 11; calGrid.year -= 1; } else { calGrid.month -= 1; } }
                                }
                            }
                            Text {
                                Layout.fillWidth: true; horizontalAlignment: Text.AlignHCenter
                                text: calGrid.year + "년 " + (calGrid.month + 1) + "월"
                                color: Theme.clockFg; font.family: Theme.fontFamily; font.pixelSize: 13; font.bold: true
                            }
                            Text {
                                text: "▶"; color: Theme.textMuted; font.pixelSize: 11
                                MouseArea {
                                    anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                    onClicked: { if (calGrid.month === 11) { calGrid.month = 0; calGrid.year += 1; } else { calGrid.month += 1; } }
                                }
                            }
                        }

                        DayOfWeekRow {
                            locale: calGrid.locale
                            Layout.fillWidth: true
                            delegate: Text {
                                text: model.shortName; color: "#83b2ff"
                                font.family: Theme.fontFamily; font.pixelSize: 10; font.bold: true
                                horizontalAlignment: Text.AlignHCenter
                            }
                        }

                        MonthGrid {
                            id: calGrid
                            month: new Date().getMonth()
                            year: new Date().getFullYear()
                            Layout.fillWidth: true
                            Layout.fillHeight: true

                            delegate: Rectangle {
                                radius: 6
                                color: model.today ? Theme.clockFg : "transparent"
                                Text {
                                    anchors.centerIn: parent
                                    text: model.day
                                    color: model.today ? "#1a1a1a" : (model.month === calGrid.month ? "#cacfd0" : "#555555")
                                    font.family: Theme.fontFamily; font.pixelSize: 11; font.bold: model.today
                                }
                            }
                        }
                    }
                }
            }

            // [TAB 1] KDE Connect 기기 정보 & 빠른 액션
            RowLayout {
                visible: bar.activePanel === "dashboard" && bar.dashTab === 1
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.margins: 10
                Layout.topMargin: 8
                spacing: 10
                opacity: bar.activePanel === "dashboard" ? 1.0 : 0.0
                Behavior on opacity {
                    NumberAnimation {
                        duration: bar.activePanel === "dashboard" ? 220 : 90
                        easing.type: Easing.OutCubic
                    }
                }

                // 왼쪽 카드: 연결된 기기 정보 & 배터리
                Rectangle {
                    Layout.preferredWidth: 260
                    Layout.fillHeight: true
                    radius: 12
                    color: "#202020"
                    border.color: bar.phoneId !== "" ? Theme.clockFg : Theme.border
                    border.width: 1

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 14
                        spacing: 10

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 10

                            Text {
                                text: bar.phoneId !== "" ? "" : "󰄙"
                                color: bar.phoneId !== "" ? Theme.clockFg : "#777777"
                                font.family: Theme.fontFamily
                                font.pixelSize: 24
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 2
                                Text {
                                    text: bar.phoneName
                                    color: "#ffffff"
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 13
                                    font.bold: true
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }
                                Text {
                                    text: bar.phoneId !== ""
                                          ? (bar.phoneCharging ? "⚡ 충전 중 • " : "연결됨 • ") + (bar.phoneBattery >= 0 ? bar.phoneBattery + "%" : "배터리 대기")
                                          : "같은 Wi-Fi에서 앱 실행 필요"
                                    color: bar.phoneId !== "" ? "#89dceb" : "#888888"
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 10
                                }
                            }

                            Rectangle {
                                implicitWidth: 26; implicitHeight: 26; radius: 8
                                color: rfArea.containsMouse ? "#353942" : "#292929"
                                Text { anchors.centerIn: parent; text: ""; color: Theme.clockFg; font.family: Theme.fontFamily; font.pixelSize: 10 }
                                MouseArea {
                                    id: rfArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        Quickshell.execDetached(["kdeconnect-cli", "--refresh"]);
                                        kdeProc.running = false;
                                        kdeProc.running = true;
                                    }
                                }
                            }
                        }

                        Item { Layout.fillHeight: true }

                        ColumnLayout {
                            visible: bar.phoneBattery >= 0
                            Layout.fillWidth: true
                            spacing: 4
                            RowLayout {
                                Layout.fillWidth: true
                                Text { text: "배터리 잔량"; color: "#9aa0a6"; font.family: Theme.fontFamily; font.pixelSize: 10 }
                                Item { Layout.fillWidth: true }
                                Text { text: bar.phoneBattery + "%"; color: "#ffffff"; font.family: Theme.fontFamily; font.pixelSize: 10; font.bold: true }
                            }
                            Rectangle {
                                Layout.fillWidth: true; height: 6; radius: 3; color: "#333333"
                                Rectangle {
                                    width: parent.width * Math.min(1.0, Math.max(0.0, bar.phoneBattery / 100.0))
                                    height: parent.height; radius: 3
                                    color: bar.phoneCharging ? "#a6e3a1" : (bar.phoneBattery <= 20 ? "#e74844" : Theme.clockFg)
                                }
                            }
                        }
                    }
                }

                // 오른쪽 카드: 원격 제어 액션 버튼
                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: 12
                    color: "#202020"
                    border.color: Theme.border
                    border.width: 1

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 8
                        enabled: bar.phoneId !== ""
                        opacity: bar.phoneId !== "" ? 1.0 : 0.45

                        Repeater {
                            model: [
                                { label: "내 폰 벨 울리기", icon: "", act: "ring" },
                                { label: "클립보드 전송", icon: "󰅌", act: "clip" },
                                { label: "파일 보내기", icon: "󰁦", act: "file" },
                                { label: "KDE Connect 설정", icon: "", act: "settings" }
                            ]

                            delegate: Rectangle {
                                required property var modelData
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                radius: 8
                                color: kBtn.containsMouse ? "#353942" : "#292929"
                                border.color: kBtn.containsMouse ? Theme.clockFg : "#353535"
                                border.width: 1

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.leftMargin: 12
                                    anchors.rightMargin: 12
                                    spacing: 8
                                    Text { text: modelData.icon; color: Theme.clockFg; font.family: Theme.fontFamily; font.pixelSize: 13 }
                                    Text { text: modelData.label; color: "#ffffff"; font.family: Theme.fontFamily; font.pixelSize: 11; font.bold: true; Layout.fillWidth: true }
                                }

                                MouseArea {
                                    id: kBtn; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        const id = bar.phoneId;
                                        if (modelData.act === "ring") {
                                            Quickshell.execDetached(["kdeconnect-cli", "-d", id, "--ring"]);
                                            Quickshell.execDetached(["notify-send", "KDE Connect", bar.phoneName + " 벨을 울렸습니다 🔔"]);
                                        } else if (modelData.act === "clip") {
                                            Quickshell.execDetached(["sh", "-c", "wl-paste | xargs -0 -I{} kdeconnect-cli -d '" + id + "' --share-text '{}' && notify-send 'KDE Connect' '클립보드 전송 완료'"]);
                                        } else if (modelData.act === "file") {
                                            bar.closePanel();
                                            Quickshell.execDetached(["sh", "-c", "F=$(zenity --file-selection 2>/dev/null); [ -n \"$F\" ] && kdeconnect-cli -d '" + id + "' --share \"$F\""]);
                                        } else if (modelData.act === "settings") {
                                            bar.closePanel();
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

    // =========================================================
    // 2. 오른쪽 독립 제어 센터 알약 (메인 바 바로 옆에 8px 간격)
    // =========================================================
    Rectangle {
        id: ccPill
        readonly property bool ccOpen: bar.activePanel === "control"

        anchors.left: mainCard.right
        anchors.leftMargin: 8
        anchors.top: parent.top
        anchors.topMargin: 4

        width: ccOpen ? 290 : 32
        height: ccOpen ? (ccContent.implicitHeight + 12) : 26
        radius: ccOpen ? 16 : 13
        color: Theme.bg
        border.color: ccOpen ? Theme.clockFg : (ccHover.containsMouse ? "#5a5a5a" : Theme.border)
        border.width: 1
        clip: true

        Behavior on width { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
        Behavior on height { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
        Behavior on radius { NumberAnimation { duration: 180 } }
        Behavior on border.color { ColorAnimation { duration: 150 } }

        Item {
            anchors.fill: parent
            visible: !ccPill.ccOpen

            Text {
                anchors.centerIn: parent
                text: "󰕮"
                color: ccHover.containsMouse ? Theme.clockFg : "#cacfd0"
                font.family: Theme.fontFamily
                font.pixelSize: 12
            }

            MouseArea {
                id: ccHover
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: bar.togglePanel("control")
            }
        }

        ControlCenter {
            id: ccContent
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: 6
            visible: ccPill.ccOpen
            server: bar.notifServer
            dndEnabled: bar.dndEnabled
            onToggleDnd: bar.toggleDnd()
        }
    }

    PopupWindow {
        visible: archHover.containsMouse
        anchor.window: bar
        anchor.item: archLogo
        anchor.edges: Edges.Bottom
        anchor.gravity: Edges.Bottom
        anchor.margins.top: 8

        implicitWidth: archTipText.implicitWidth + 18
        implicitHeight: archTipText.implicitHeight + 10
        color: "transparent"

        Rectangle {
            anchors.fill: parent
            radius: 8
            color: "#1a1a1a"
            border.color: Theme.clockFg
            border.width: 1

            Text {
                id: archTipText
                anchors.centerIn: parent
                text: "I use Arch, btw"
                color: "#cacfd0"
                font.family: Theme.fontFamily
                font.pixelSize: 11
                font.bold: true
            }
        }
    }
}