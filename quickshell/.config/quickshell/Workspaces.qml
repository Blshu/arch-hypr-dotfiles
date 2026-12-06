import Quickshell.Hyprland
import QtQuick
import QtQuick.Layouts

RowLayout {
    spacing: 8

    Repeater {
        model: 5 // 기본 표시할 워크스페이스 개수

        delegate: Rectangle {
            required property int index
            readonly property int wsId: index + 1
            readonly property bool isActive: Hyprland.focusedWorkspace?.id === wsId
            readonly property bool hasWindows: Hyprland.workspaces.values.some(w => w.id === wsId)

            implicitWidth: isActive ? 48 : (mouseArea.containsMouse ? 36 : 15)
            implicitHeight: 10
            radius: 5
            color: isActive ? Theme.wsActiveBg : (mouseArea.containsMouse ? Theme.wsHoverBg : (hasWindows ? "#5a5a5a" : Theme.wsBg))

            Behavior on implicitWidth { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
            Behavior on color { ColorAnimation { duration: 150 } }

        MouseArea {
                    id: mouseArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (Hyprland.usingLua) {
                            Hyprland.dispatch(`hl.dsp.focus({ workspace = ${parent.wsId} })`);
                        } else {
                            Hyprland.dispatch("workspace " + parent.wsId);
                        }
                    }
                }
        }
    }
}