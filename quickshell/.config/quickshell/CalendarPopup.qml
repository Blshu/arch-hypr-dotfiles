import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

PanelWindow {
    id: popup
    required property bool open
    signal closeRequested()

    visible: open
    anchors { top: true }
    margins { top: 38 }
    implicitWidth: 330
    implicitHeight: 300
    color: "transparent"

    // 바깥 클릭 시 자동으로 닫히게 처리
    HyprlandFocusGrab {
        active: popup.open
        windows: [ popup ]
        onCleared: popup.closeRequested()
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.bg
        radius: 14
        border.color: Theme.border
        border.width: 1

        Keys.onEscapePressed: popup.closeRequested()
        focus: popup.open

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 16
            spacing: 10

            // 상단 연/월 및 이전/다음 달 버튼
            RowLayout {
                Layout.fillWidth: true

                Text {
                    text: "◀"
                    color: Theme.textMuted
                    font.pixelSize: 12
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (grid.month === 0) { grid.month = 11; grid.year -= 1; }
                            else { grid.month -= 1; }
                        }
                    }
                }

                Text {
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    text: grid.year + "년 " + (grid.month + 1) + "월"
                    color: Theme.clockFg
                    font.family: Theme.fontFamily
                    font.pixelSize: 15
                    font.bold: true
                }

                Text {
                    text: "▶"
                    color: Theme.textMuted
                    font.pixelSize: 12
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (grid.month === 11) { grid.month = 0; grid.year += 1; }
                            else { grid.month += 1; }
                        }
                    }
                }
            }

            DayOfWeekRow {
                locale: grid.locale
                Layout.fillWidth: true
                delegate: Text {
                    text: model.shortName
                    color: "#83b2ff"
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                    font.bold: true
                    horizontalAlignment: Text.AlignHCenter
                }
            }

            MonthGrid {
                id: grid
                month: new Date().getMonth()
                year: new Date().getFullYear()
                Layout.fillWidth: true
                Layout.fillHeight: true

                delegate: Rectangle {
                    radius: 8
                    color: model.today ? Theme.clockFg : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: model.day
                        color: model.today ? "#1a1a1a" : (model.month === grid.month ? "#cacfd0" : "#555555")
                        font.family: Theme.fontFamily
                        font.pixelSize: 12
                        font.bold: model.today
                    }
                }
            }
        }
    }
}