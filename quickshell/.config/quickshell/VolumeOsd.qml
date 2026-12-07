import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pipewire
import QtQuick
import QtQuick.Layouts

PanelWindow {
    id: osd
    property bool showing: false
    property bool ready: false
    property real lastVolume: -1
    property bool lastMuted: false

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
    exclusiveZone: 0
    WlrLayershell.layer: WlrLayer.Overlay
    mask: Region {}

    // 1.5초 후 1회만 실행되어 확실히 닫히는 타이머
    Timer {
        id: hideTimer
        interval: 1500
        repeat: false
        onTriggered: {
            osd.showing = false;
        }
    }

    // Quickshell 시작 후 0.8초 뒤에 초기값 기록 후 감시 시작
    Timer {
        running: true
        interval: 800
        repeat: false
        onTriggered: {
            osd.lastVolume = osd.volume;
            osd.lastMuted = osd.muted;
            osd.ready = true;
        }
    }

    function trigger(): void {
        if (!osd.ready) return;
        // 실제 수치가 변했을 때만 팝업 및 타이머 재시작
        if (Math.abs(osd.volume - osd.lastVolume) < 0.001 && osd.muted === osd.lastMuted) return;

        osd.lastVolume = osd.volume;
        osd.lastMuted = osd.muted;
        osd.showing = true;
        hideTimer.restart();
    }

    Connections {
        target: osd.sink?.audio ?? null
        function onVolumeChanged() { osd.trigger(); }
        function onMutedChanged() { osd.trigger(); }
    }

    Rectangle {
        anchors.fill: parent
        radius: 21
        color: "#292929"
        border.color: osd.muted ? "#e74844" : "#3d3d3d"
        border.width: 1

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 16
            anchors.rightMargin: 16
            spacing: 10

            Text {
                text: osd.muted ? "" : (osd.volume > 0.5 ? "" : (osd.volume > 0 ? "" : ""))
                color: osd.muted ? "#e74844" : "#89dceb"
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 15
            }

            Rectangle {
                Layout.fillWidth: true
                height: 6
                radius: 3
                color: "#333333"

                Rectangle {
                    width: parent.width * (osd.muted ? 0 : Math.min(1.0, osd.volume))
                    height: parent.height
                    radius: 3
                    color: osd.muted ? "#e74844" : "#89dceb"

                    Behavior on width { NumberAnimation { duration: 80; easing.type: Easing.OutCubic } }
                }
            }

            Text {
                Layout.preferredWidth: 34
                horizontalAlignment: Text.AlignRight
                text: osd.muted ? "MUTE" : Math.round(osd.volume * 100) + "%"
                color: osd.muted ? "#e74844" : "#cacfd0"
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 11
                font.bold: true
            }
        }
    }
}