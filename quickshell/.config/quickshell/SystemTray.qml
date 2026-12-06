import Quickshell
import Quickshell.Services.SystemTray
import QtQuick
import QtQuick.Layouts

RowLayout {
    id: trayRow
    spacing: 6
    visible: SystemTray.items.values.length > 0

    Repeater {
        model: SystemTray.items

        delegate: Item {
            required property SystemTrayItem modelData
            implicitWidth: 16
            implicitHeight: 16

            Image {
                anchors.fill: parent
                source: modelData.icon
                sourceSize: Qt.size(16, 16)
                smooth: true
            }

            QsMenuAnchor {
                id: menuAnchor
                menu: modelData.menu
                anchor.window: trayRow.QsWindow.window
                anchor.item: parent
            }

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                cursorShape: Qt.PointingHandCursor
                onClicked: (mouse) => {
                    if (mouse.button === Qt.RightButton && modelData.hasMenu) {
                        menuAnchor.open();
                    } else {
                        modelData.activate();
                    }
                }
            }
        }
    }
}