import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

PanelWindow {
    id: launcher
    required property bool open
    signal closeRequested()

    visible: open
    anchors { left: true; top: true; bottom: true }
    margins { left: 0; top: 0; bottom: 0 }
    implicitWidth: 148
    color: "transparent"

    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    HyprlandFocusGrab {
        active: launcher.open
        windows: [ launcher ]
        onCleared: launcher.closeRequested()
    }

    onOpenChanged: {
        if (open) {
            searchInput.text = "";
            appGrid.currentIndex = 0;
            searchInput.forceActiveFocus();
        }
    }

    readonly property var filteredApps: {
        const q = searchInput.text.trim().toLowerCase();
        const all = DesktopEntries.applications.values;
        if (!q) return all;
        return all.filter(app =>
            (app.name && app.name.toLowerCase().includes(q)) ||
            (app.genericName && app.genericName.toLowerCase().includes(q))
        );
    }

    function launchSelected(): void {
        const app = filteredApps[appGrid.currentIndex];
        if (app) {
            app.execute();
            launcher.closeRequested();
        }
    }

    Rectangle {
        id: panelCard
        anchors.fill: parent
        anchors.leftMargin: -1
        topLeftRadius: 0
        bottomLeftRadius: 0
        topRightRadius: 18
        bottomRightRadius: 18
        color: Theme.bg
        border.color: Theme.border
        border.width: 1
        clip: true

        transform: Translate {
            x: launcher.open ? 0 : -launcher.implicitWidth
            Behavior on x { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 10
            spacing: 8

            // 컴팩트 검색창 (돋보기 + 입력)
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 30
                radius: 9
                color: "#202020"
                border.color: searchInput.activeFocus ? Theme.clockFg : Theme.border
                border.width: 1

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 8
                    anchors.rightMargin: 8
                    spacing: 6

                    Text {
                        text: ""
                        color: Theme.textMuted
                        font.family: Theme.fontFamily
                        font.pixelSize: 11
                    }

                    TextInput {
                        id: searchInput
                        Layout.fillWidth: true
                        color: "#ffffff"
                        font.family: Theme.fontFamily
                        font.pixelSize: 11
                        clip: true
                        selectByMouse: true

                        onTextChanged: appGrid.currentIndex = 0
                        Keys.onEscapePressed: launcher.closeRequested()
                        Keys.onReturnPressed: launcher.launchSelected()
                        Keys.onEnterPressed: launcher.launchSelected()
                        Keys.onRightPressed: {
                            if (appGrid.currentIndex < launcher.filteredApps.length - 1)
                                appGrid.currentIndex++;
                        }
                        Keys.onLeftPressed: {
                            if (appGrid.currentIndex > 0)
                                appGrid.currentIndex--;
                        }
                        Keys.onDownPressed: {
                            if (appGrid.currentIndex + 2 < launcher.filteredApps.length)
                                appGrid.currentIndex += 2;
                        }
                        Keys.onUpPressed: {
                            if (appGrid.currentIndex - 2 >= 0)
                                appGrid.currentIndex -= 2;
                        }

                        Text {
                            visible: !searchInput.text
                            text: "검색..."
                            color: "#666666"
                            font.family: Theme.fontFamily
                            font.pixelSize: 11
                        }
                    }
                }
            }

            // 2열 아이콘 전용 그리드
            GridView {
                id: appGrid
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                cellWidth: 64
                cellHeight: 64
                model: launcher.filteredApps
                highlightMoveDuration: 100

                delegate: Item {
                    required property var modelData
                    required property int index
                    readonly property bool selected: appGrid.currentIndex === index

                    width: appGrid.cellWidth
                    height: appGrid.cellHeight

                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 4
                        radius: 14
                        color: selected ? "#353c4a" : (itemMouse.containsMouse ? "#2d2d2d" : "#222222")
                        border.color: selected ? Theme.clockFg : "transparent"
                        border.width: selected ? 1.5 : 0

                        Behavior on color { ColorAnimation { duration: 120 } }

                        Image {
                            id: appIcon
                            anchors.centerIn: parent
                            width: 34
                            height: 34
                            source: modelData.icon ? Quickshell.iconPath(modelData.icon, true) : ""
                            sourceSize: Qt.size(34, 34)
                            smooth: true
                            visible: status === Image.Ready
                        }

                        Text {
                            anchors.centerIn: parent
                            visible: appIcon.status !== Image.Ready
                            text: ""
                            color: Theme.clockFg
                            font.family: Theme.fontFamily
                            font.pixelSize: 22
                        }

                        MouseArea {
                            id: itemMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onEntered: appGrid.currentIndex = index
                            onClicked: {
                                modelData.execute();
                                launcher.closeRequested();
                            }
                        }
                    }
                }
            }

            // 하단 미니 라벨 (현재 선택/호버된 앱 이름만 한 줄로 표시)
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 24
                radius: 7
                color: "#202020"

                Text {
                    anchors.centerIn: parent
                    width: parent.width - 12
                    horizontalAlignment: Text.AlignHCenter
                    text: launcher.filteredApps[appGrid.currentIndex]?.name || ""
                    color: Theme.clockFg
                    font.family: Theme.fontFamily
                    font.pixelSize: 10
                    font.bold: true
                    elide: Text.ElideRight
                }
            }
        }
    }
}