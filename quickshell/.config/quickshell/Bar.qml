import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell.Services.Notifications // 상단 import에 추가!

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

    anchors { top: true; left: true; right: true }
    implicitHeight: isExpanded ? Math.max(305, ccContent.implicitHeight + 24) : 32
    exclusiveZone: 32
    color: "transparent"

    PwObjectTracker { objects: [ Pipewire.defaultAudioSink ] }
    SystemClock { id: sysClock; precision: SystemClock.Seconds }

    HyprlandFocusGrab {
        active: bar.isExpanded
        windows: [ bar ]
        onCleared: bar.closePanel()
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
        height: bar.activePanel === "dashboard" ? 285 : 26
        radius: bar.activePanel === "dashboard" ? 16 : 13
        color: Theme.bg
        border.color: Theme.border
        border.width: 1
        clip: true

        Behavior on width { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
        Behavior on height { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
        Behavior on radius { NumberAnimation { duration: 180 } }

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
            RowLayout {
                visible: bar.activePanel === "dashboard"
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.margins: 10
                spacing: 10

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