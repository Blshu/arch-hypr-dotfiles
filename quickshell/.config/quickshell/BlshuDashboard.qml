import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Io
import QtQuick
import QtQuick.Layouts

PanelWindow {
    id: hub
    required property bool open
    signal closeRequested()

    visible: open
    anchors { top: true }
    margins { top: 140 }
    implicitWidth: 500
    implicitHeight: mainCol.implicitHeight + 36
    color: "transparent"
    exclusiveZone: 0
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    // Hyprland 창 포커스 그랩 (검색창 입력 활성화 및 바깥 클릭 시 닫기)
    HyprlandFocusGrab {
        windows: [ hub ]
        active: hub.open
        onCleared: hub.closeRequested()
    }

    property real cpuUsage: 0.0
    property real ramUsage: 0.0
    property string ramText: "0 / 0 GB"
    property string uptimeText: ""
    property string kernelText: ""
    property real prevIdle: 0
    property real prevTotal: 0

    // Flatpak 검색 상태
    property var flatpakResults: []
    property bool isSearching: false
    property string installingAppId: ""

    onOpenChanged: {
        if (open) {
            searchInput.forceActiveFocus();
        } else {
            hub.flatpakResults = [];
            searchInput.text = "";
        }
    }

    Timer {
        running: hub.open
        interval: 1500
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            sysProc.running = false;
            sysProc.running = true;
            infoProc.running = false;
            infoProc.running = true;
        }
    }

    Process {
        id: sysProc
        command: ["sh", "-c", "awk '/^cpu / {print $2+$3+$4+$6+$7+$8, $5}' /proc/stat; awk '/MemTotal:/ {t=$2} /MemAvailable:/ {a=$2} END {u=t-a; printf \"%d %.1f/%.1fGB\\n\", u*100/t, u/1048576, t/1048576}' /proc/meminfo"]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = this.text.trim().split("\n");
                if (lines.length >= 2) {
                    const cpuParts = lines[0].trim().split(" ");
                    const active = parseFloat(cpuParts[0]);
                    const idle = parseFloat(cpuParts[1]);
                    const total = active + idle;

                    if (hub.prevTotal > 0 && total > hub.prevTotal) {
                        const diffTotal = total - hub.prevTotal;
                        const diffIdle = idle - hub.prevIdle;
                        hub.cpuUsage = Math.min(1.0, Math.max(0.0, (diffTotal - diffIdle) / diffTotal));
                    }
                    hub.prevIdle = idle;
                    hub.prevTotal = total;

                    const memParts = lines[1].trim().split(" ");
                    if (memParts.length >= 2) {
                        hub.ramUsage = Math.min(1.0, Math.max(0.0, parseInt(memParts[0]) / 100.0));
                        hub.ramText = memParts[1];
                    }
                }
            }
        }
    }

    Process {
        id: infoProc
        command: ["sh", "-c", "uptime -p | sed 's/up //'; uname -r"]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = this.text.trim().split("\n");
                if (lines.length >= 2) {
                    hub.uptimeText = lines[0];
                    hub.kernelText = lines[1];
                }
            }
        }
    }

    // Flatpak 검색 프로세스
    Process {
        id: flatpakSearchProc
        property string query: ""
        command: ["flatpak", "search", "--columns=name,application,version", query]
        stdout: StdioCollector {
            onStreamFinished: {
                hub.isSearching = false;
                const raw = this.text.trim();
                if (!raw || raw.startsWith("No matches")) {
                    hub.flatpakResults = [];
                    return;
                }
                const lines = raw.split("\n").slice(0, 5); // 상위 5개만 표시
                const parsed = [];
                for (let i = 0; i < lines.length; i++) {
                    const cols = lines[i].split("\t");
                    if (cols.length >= 2) {
                        parsed.push({
                            name: cols[0].trim(),
                            appId: cols[1].trim(),
                            version: cols.length >= 3 ? cols[2].trim() : ""
                        });
                    }
                }
                hub.flatpakResults = parsed;
            }
        }
    }

    function runFlatpakSearch(q: string): void {
        const trimmed = q.trim();
        if (!trimmed) {
            hub.flatpakResults = [];
            return;
        }
        hub.isSearching = true;
        flatpakSearchProc.query = trimmed;
        flatpakSearchProc.running = false;
        flatpakSearchProc.running = true;
    }

    Rectangle {
        anchors.fill: parent
        radius: 18
        color: "#292929"
        border.color: "#83b2ff"
        border.width: 1

        Keys.onEscapePressed: hub.closeRequested()

        ColumnLayout {
            id: mainCol
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: 18
            spacing: 14

            // 1. 헤더
            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Text {
                    text: "󰣇"
                    color: "#83b2ff"
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 22
                }

                ColumnLayout {
                    spacing: 2
                    Text {
                        text: "Blshu Shell Dashboard"
                        color: "#ffffff"
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 15
                        font.bold: true
                    }
                    Text {
                        text: (hub.kernelText || "Arch Linux") + (hub.uptimeText ? "  •  up " + hub.uptimeText : "")
                        color: "#9aa0a6"
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 10
                    }
                }

                Item { Layout.fillWidth: true }

                Rectangle {
                    Layout.alignment: Qt.AlignVCenter
                    implicitWidth: 26
                    implicitHeight: 26
                    radius: 8
                    color: closeArea.containsMouse ? "#3d3d3d" : "#222222"
                    Text {
                        anchors.centerIn: parent
                        text: ""
                        color: "#cacfd0"
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 11
                    }
                    MouseArea {
                        id: closeArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: hub.closeRequested()
                    }
                }
            }

            // 2. 시스템 모니터 박스
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 90
                radius: 12
                color: "#202020"
                border.color: "#3d3d3d"
                border.width: 1

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 10

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 4
                        RowLayout {
                            Layout.fillWidth: true
                            Text {
                                text: "  CPU"
                                color: "#83b2ff"
                                font.family: "JetBrainsMono Nerd Font"
                                font.pixelSize: 11
                                font.bold: true
                            }
                            Item { Layout.fillWidth: true }
                            Text {
                                text: Math.round(hub.cpuUsage * 100) + "%"
                                color: "#cacfd0"
                                font.family: "JetBrainsMono Nerd Font"
                                font.pixelSize: 10
                            }
                        }
                        Rectangle {
                            Layout.fillWidth: true; height: 6; radius: 3; color: "#333333"
                            Rectangle {
                                width: parent.width * hub.cpuUsage; height: parent.height; radius: 3; color: "#83b2ff"
                                Behavior on width { NumberAnimation { duration: 200 } }
                            }
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 4
                        RowLayout {
                            Layout.fillWidth: true
                            Text {
                                text: "  Memory"
                                color: "#89dceb"
                                font.family: "JetBrainsMono Nerd Font"
                                font.pixelSize: 11
                                font.bold: true
                            }
                            Item { Layout.fillWidth: true }
                            Text {
                                text: hub.ramText
                                color: "#cacfd0"
                                font.family: "JetBrainsMono Nerd Font"
                                font.pixelSize: 10
                            }
                        }
                        Rectangle {
                            Layout.fillWidth: true; height: 6; radius: 3; color: "#333333"
                            Rectangle {
                                width: parent.width * hub.ramUsage; height: parent.height; radius: 3; color: "#89dceb"
                                Behavior on width { NumberAnimation { duration: 200 } }
                            }
                        }
                    }
                }
            }

            // 3. Flatpak 패키지 검색 & 설치 섹션
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: fpCol.implicitHeight + 20
                radius: 12
                color: "#202020"
                border.color: searchInput.activeFocus ? "#83b2ff" : "#3d3d3d"
                border.width: 1

                ColumnLayout {
                    id: fpCol
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.margins: 10
                    spacing: 8

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Text {
                            text: ""
                            color: "#83b2ff"
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 14
                        }

                        TextInput {
                            id: searchInput
                            Layout.fillWidth: true
                            color: "#ffffff"
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 12
                            clip: true
                            selectByMouse: true

                            Text {
                                anchors.fill: parent
                                text: "Flathub 패키지 검색 후 Enter..."
                                color: "#666666"
                                font: parent.font
                                visible: !parent.text && !parent.activeFocus
                            }

                            Keys.onReturnPressed: hub.runFlatpakSearch(text)
                            Keys.onEnterPressed: hub.runFlatpakSearch(text)
                            Keys.onEscapePressed: hub.closeRequested()
                        }

                        Text {
                            visible: hub.isSearching
                            text: "검색 중..."
                            color: "#83b2ff"
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 10
                        }
                    }

                    // 검색 결과 목록 (최대 5개)
                    Repeater {
                        model: hub.flatpakResults

                        delegate: Rectangle {
                            required property var modelData
                            Layout.fillWidth: true
                            implicitHeight: 38
                            radius: 8
                            color: "#292929"
                            border.color: "#353535"
                            border.width: 1

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 10
                                anchors.rightMargin: 8
                                spacing: 8

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 1
                                    Text {
                                        text: modelData.name + (modelData.version ? " (" + modelData.version + ")" : "")
                                        color: "#ffffff"
                                        font.family: "JetBrainsMono Nerd Font"
                                        font.pixelSize: 11
                                        font.bold: true
                                        elide: Text.ElideRight
                                        Layout.fillWidth: true
                                    }
                                    Text {
                                        text: modelData.appId
                                        color: "#888888"
                                        font.family: "JetBrainsMono Nerd Font"
                                        font.pixelSize: 9
                                        elide: Text.ElideRight
                                        Layout.fillWidth: true
                                    }
                                }

                                // 원클릭 설치 버튼
                                Rectangle {
                                    implicitWidth: 56
                                    implicitHeight: 24
                                    radius: 6
                                    color: instMouse.containsMouse ? "#83b2ff" : "#353942"

                                    Text {
                                        anchors.centerIn: parent
                                        text: "설치"
                                        color: instMouse.containsMouse ? "#1e1e1e" : "#83b2ff"
                                        font.family: "JetBrainsMono Nerd Font"
                                        font.pixelSize: 10
                                        font.bold: true
                                    }

                                    MouseArea {
                                        id: instMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            const appName = modelData.name;
                                            const appId = modelData.appId;
                                            Quickshell.execDetached([
                                                "sh", "-c",
                                                "notify-send 'Blshu Shell' '" + appName + " 설치 시작...'; " +
                                                "if flatpak install -y --noninteractive flathub '" + appId + "'; then " +
                                                "notify-send 'Blshu Shell' '" + appName + " 설치 완료!'; " +
                                                "else notify-send -u critical 'Blshu Shell' '" + appName + " 설치 실패'; fi"
                                            ]);
                                            hub.closeRequested();
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // 4. 빠른 액션 4개
            GridLayout {
                Layout.fillWidth: true
                columns: 2
                rowSpacing: 8
                columnSpacing: 8

                Repeater {
                    model: [
                        { label: "Config 수정", icon: "", cmd: ["sh", "-c", "codium ~/.config/quickshell ~/.config/hypr"] },
                        { label: "전체 스크린샷", icon: "󰹑", cmd: ["sh", "-c", "sleep 1 && grim ~/Pictures/$(date +%Y%m%d_%H%M%S).png && notify-send 'Blshu Shell' '스크린샷 저장 완료!'"] },
                        { label: "화면 잠금", icon: "", cmd: ["hyprlock"] },
                        { label: "전원 메뉴", icon: "", cmd: ["wlogout"] }
                    ]

                    delegate: Rectangle {
                        required property var modelData
                        Layout.fillWidth: true
                        implicitHeight: 38
                        radius: 10
                        color: btnMouse.containsMouse ? "#353942" : "#222222"
                        border.color: btnMouse.containsMouse ? Theme.clockFg : "#3d3d3d"
                        border.width: 1

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: 12
                            spacing: 8
                            Text {
                                text: modelData.icon
                                color: "#83b2ff"
                                font.family: "JetBrainsMono Nerd Font"
                                font.pixelSize: 14
                            }
                            Text {
                                text: modelData.label
                                color: "#ffffff"
                                font.family: "JetBrainsMono Nerd Font"
                                font.pixelSize: 11
                                font.bold: true
                                Layout.fillWidth: true
                            }
                        }

                        MouseArea {
                            id: btnMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                hub.closeRequested();
                                Quickshell.execDetached(modelData.cmd);
                            }
                        }
                    }
                }
            }
        }
    }
}