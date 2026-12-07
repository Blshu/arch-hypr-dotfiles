import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

Scope {
    id: root
    property bool open: false
    property var wallpapers: []
    property int currentIndex: 0

    function toggle() {
        if (!open) {
            scanProc.running = false;
            scanProc.running = true;
            open = true;
        } else {
            open = false;
        }
    }

    function applyWallpaper(path) {
        if (!path) return;
        Quickshell.execDetached(["sh", "-c", "\"$HOME/.local/bin/setwall\" \"$1\"", "--", path]);
        open = false;
    }

    // ~/wallpapers 스캔
    Process {
        id: scanProc
        command: ["sh", "-c", "find \"$HOME/wallpapers\" -maxdepth 2 -type f \\( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' \\) | sort"]
        stdout: SplitParser {
            splitMarker: ""
            onRead: data => {
                const lines = data.trim().split("\n").filter(s => s.length > 0);
                root.wallpapers = lines;
                if (root.currentIndex >= lines.length) root.currentIndex = 0;
            }
        }
    }

    // IPC로 Hyprland 단축키 연결 (qs ipc call wallpaper toggle)
    IpcHandler {
        target: "wallpaper"
        function toggle() { root.toggle(); }
    }

    PanelWindow {
        id: win
        visible: root.open || card.opacity > 0.01
        anchors { top: true; bottom: true; left: true; right: true }
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: root.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        // 바깥 배경 클릭 시 닫기
        MouseArea {
            anchors.fill: parent
            onClicked: root.open = false
        }

        Rectangle {
            id: card
            anchors.centerIn: parent
            width: 820
            height: 270
            radius: 20
            color: Theme.bg
            border.color: Theme.border
            border.width: 1
            clip: true

            // 모짜렐라 탄성 팝업
            scale: root.open ? 1.0 : 0.85
            opacity: root.open ? 1.0 : 0.0
            Behavior on scale {
                NumberAnimation {
                    duration: root.open ? 320 : 140
                    easing.type: root.open ? Easing.OutBack : Easing.OutCubic
                    easing.overshoot: 1.25
                }
            }
            Behavior on opacity {
                NumberAnimation { duration: root.open ? 200 : 120 }
            }

            // 내부 클릭 이벤트가 바깥으로 새지 않게 차단
            MouseArea { anchors.fill: parent }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 12

                // 상단 헤더
                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        text: "󰸉  배경화면 피커 (" + root.wallpapers.length + ")"
                        color: Theme.clockFg
                        font.family: Theme.fontFamily
                        font.pixelSize: 13
                        font.bold: true
                    }
                    Item { Layout.fillWidth: true }
                    Text {
                        text: "←/→ 이동 · Enter 적용 · Esc 닫기"
                        color: Theme.textMuted
                        font.family: Theme.fontFamily
                        font.pixelSize: 11
                    }
                }

                // 가로 썸네일 리스트
                ListView {
                    id: listView
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    orientation: ListView.Horizontal
                    spacing: 14
                    clip: true
                    model: root.wallpapers
                    currentIndex: root.currentIndex
                    highlightMoveDuration: 220
                    preferredHighlightBegin: width / 2 - 130
                    preferredHighlightEnd: width / 2 + 130
                    highlightRangeMode: ListView.StrictlyEnforceRange

                    focus: root.open
                    Keys.onLeftPressed: if (root.currentIndex > 0) root.currentIndex--
                    Keys.onRightPressed: if (root.currentIndex < root.wallpapers.length - 1) root.currentIndex++
                    Keys.onReturnPressed: root.applyWallpaper(root.wallpapers[root.currentIndex])
                    Keys.onEscapePressed: root.open = false

                    delegate: Rectangle {
                        id: itemCard
                        required property string modelData
                        required property int index
                        readonly property bool isCurrent: index === root.currentIndex

                        width: 260
                        height: listView.height
                        radius: 14
                        color: Theme.wsBg
                        border.color: isCurrent ? Theme.clockFg : Theme.border
                        border.width: isCurrent ? 2 : 1
                        scale: isCurrent ? 1.0 : 0.94

                        Behavior on scale {
                            NumberAnimation { duration: 240; easing.type: Easing.OutBack; easing.overshoot: 1.2 }
                        }
                        Behavior on border.color { ColorAnimation { duration: 150 } }

                        Image {
                            anchors.fill: parent
                            anchors.margins: 3
                            source: "file://" + itemCard.modelData
                            fillMode: Image.PreserveAspectCrop
                            sourceSize: Qt.size(320, 180)
                            asynchronous: true
                            layer.enabled: true
                        }

                        // 하단 파일명 뱃지
                        Rectangle {
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.bottom: parent.bottom
                            anchors.margins: 6
                            height: 24
                            radius: 8
                            color: "#cc181818"

                            Text {
                                anchors.centerIn: parent
                                width: parent.width - 12
                                elide: Text.ElideMiddle
                                horizontalAlignment: Text.AlignHCenter
                                text: itemCard.modelData.split("/").pop()
                                color: isCurrent ? Theme.clockFg : "#e0e0e0"
                                font.family: Theme.fontFamily
                                font.pixelSize: 10
                                font.bold: isCurrent
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onEntered: root.currentIndex = itemCard.index
                            onClicked: root.applyWallpaper(itemCard.modelData)
                        }
                    }
                }
            }
        }
    }
}