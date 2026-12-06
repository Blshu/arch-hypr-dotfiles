import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pipewire
import QtQuick
import QtQuick.Layouts

PanelWindow {
    id: osd
    property bool showing: false
    property bool ready: false

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property real volume: sink?.audio?.volume ?? 0
    readonly property bool muted: sink?.audio?.muted ?? false

    PwObjectTracker { objects: [ Pipewire.defaultAudioSink ] }

    visible: showing
    anchors { bottom: true }
    margins { bottom: 48 }
    implicitWidth: 230
    implicitHeight: 42
    color: "transparent"

    // Hyprland가 공간을 비워주지 않도록 예약 영역 0으로 고정 + 최상단 오버레이 레이어 배치
    exclusiveZone: 0
    WlrLayershell.layer: WlrLayer.Overlay

    mask: Region {}

    // 1.5초 후 자동 숨김 타이머
    Timer {
        id: hideTimer
        interval: 1500
        onTriggered: osd.showing = false
    }

    // Quickshell 시작 직후 0.5초 동안은 초기 바인딩 팝업 방지
    Timer {
        running: true
        interval: 500
        onTriggered: osd.ready = true
    }

    function trigger(): void {
        if (!osd.ready) return;
        osd.showing = true;
        hideTimer.restart();
    }

    // 볼륨 및 음소거 상태 변화 실시간 감지
    Connections {
        target: osd.sink?.audio ?? null
        function onVolumeChanged() { osd.trigger(); }
        function onMutedChanged() { osd.trigger(); }
    }

    // 하단 알약 모양 OSD 카드
    Rectangle {
        anchors.fill: parent
        radius: 21
        color: Theme.bg
        border.color: osd.muted ? "#e74844" : Theme.border
        border.width: 1

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 16
            anchors.rightMargin: 16
            spacing: 10

            // 볼륨/음소거 아이콘
            Text {
                text: osd.muted ? "" : (osd.volume > 0.5 ? "" : (osd.volume > 0 ? "" : ""))
                color: osd.muted ? "#e74844" : Theme.audioFg
                font.family: Theme.fontFamily
                font.pixelSize: 15
            }

            // 게이지 바
            Rectangle {
                Layout.fillWidth: true
                height: 6
                radius: 3
                color: "#333333"

                Rectangle {
                    width: parent.width * (osd.muted ? 0 : Math.min(1.0, osd.volume))
                    height: parent.height
                    radius: 3
                    color: osd.muted ? "#e74844" : Theme.audioFg

                    Behavior on width { NumberAnimation { duration: 80; easing.type: Easing.OutCubic } }
                }
            }

            // 퍼센트 수치
            Text {
                Layout.preferredWidth: 34
                horizontalAlignment: Text.AlignRight
                text: osd.muted ? "MUTE" : Math.round(osd.volume * 100) + "%"
                color: osd.muted ? "#e74844" : "#cacfd0"
                font.family: Theme.fontFamily
                font.pixelSize: 11
                font.bold: true
            }
        }
    }
}