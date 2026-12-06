import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Notifications
import QtQuick
import QtQuick.Layouts

PanelWindow {
    id: notifWindow
    required property NotificationServer server
    required property bool dndEnabled

    property var activePopups: []

    visible: activePopups.length > 0
    anchors { top: true; right: true }
    margins { top: 38; right: 12 }
    implicitWidth: 330
    implicitHeight: popupCol.implicitHeight + 10
    color: "transparent"

    // 새 알림이 들어올 때마다 팝업 리스트 맨 위에 추가
    Connections {
        target: notifWindow.server
        function onNotification(notif) {
            notif.tracked = true;
            if (notifWindow.dndEnabled) return; // DND 켜져 있으면 팝업 생략!
            const list = notifWindow.activePopups.slice();
            list.unshift(notif);
            // 최대 4개까지만 동시에 팝업 표시
            if (list.length > 4) list.pop();
            notifWindow.activePopups = list;
        }
    }

    function removePopup(notif): void {
        notifWindow.activePopups = notifWindow.activePopups.filter(n => n !== notif);
    }

    ColumnLayout {
        id: popupCol
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        spacing: 8

        Repeater {
            model: notifWindow.activePopups

            delegate: Rectangle {
                id: toastCard
                required property Notification modelData
                property bool hovered: false

                Layout.fillWidth: true
                implicitHeight: cardContent.implicitHeight + 20
                radius: 14
                color: Theme.bg
                border.color: toastCard.modelData.urgency === NotificationUrgency.Critical ? "#e74844" : Theme.border
                border.width: 1
                clip: true

                // 4초 자동 숨김 타이머 (마우스 올리면 일시정지)
                Timer {
                    running: !toastCard.hovered
                    interval: toastCard.modelData.expireTimeout > 0 ? toastCard.modelData.expireTimeout : 4000
                    onTriggered: notifWindow.removePopup(toastCard.modelData)
                }

                // 외부에서 알림이 닫혔을 때 리스트에서도 제거
                Connections {
                    target: toastCard.modelData
                    function onClosed() {
                        notifWindow.removePopup(toastCard.modelData);
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    onEntered: toastCard.hovered = true
                    onExited: toastCard.hovered = false
                    // 카드 클릭 시 기본 액션 실행 후 닫기
                    onClicked: {
                        const defAction = toastCard.modelData.actions.find(a => a.identifier === "default");
                        if (defAction) defAction.invoke();
                        notifWindow.removePopup(toastCard.modelData);
                    }
                }

                ColumnLayout {
                    id: cardContent
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.margins: 10
                    spacing: 6

                    // 상단 줄: 앱 이름 + 닫기 버튼
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6

                        Text {
                            text: "󰂚"
                            color: toastCard.modelData.urgency === NotificationUrgency.Critical ? "#e74844" : Theme.clockFg
                            font.family: Theme.fontFamily
                            font.pixelSize: 12
                        }

                        Text {
                            Layout.fillWidth: true
                            text: toastCard.modelData.appName || "Notification"
                            color: Theme.textMuted
                            font.family: Theme.fontFamily
                            font.pixelSize: 10
                            font.bold: true
                            elide: Text.ElideRight
                        }

                        // 닫기(X) 버튼
                        Text {
                            text: ""
                            color: closeHover.containsMouse ? "#ffffff" : Theme.textMuted
                            font.family: Theme.fontFamily
                            font.pixelSize: 11

                            MouseArea {
                                id: closeHover
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    toastCard.modelData.dismiss();
                                    notifWindow.removePopup(toastCard.modelData);
                                }
                            }
                        }
                    }

                    // 제목 + 본문
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10

                        // 앱 아이콘 또는 알림 이미지
                        Image {
                            id: notifImg
                            readonly property string imgSrc: toastCard.modelData.image || (toastCard.modelData.appIcon ? Quickshell.iconPath(toastCard.modelData.appIcon, true) : "")
                            visible: imgSrc !== "" && status === Image.Ready
                            source: imgSrc
                            Layout.preferredWidth: 36
                            Layout.preferredHeight: 36
                            fillMode: Image.PreserveAspectCrop
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2

                            Text {
                                Layout.fillWidth: true
                                text: toastCard.modelData.summary || ""
                                color: "#ffffff"
                                font.family: Theme.fontFamily
                                font.pixelSize: 12
                                font.bold: true
                                wrapMode: Text.WordWrap
                                maximumLineCount: 2
                                elide: Text.ElideRight
                            }

                            Text {
                                visible: text !== ""
                                Layout.fillWidth: true
                                text: toastCard.modelData.body || ""
                                color: "#cacfd0"
                                font.family: Theme.fontFamily
                                font.pixelSize: 11
                                wrapMode: Text.WordWrap
                                maximumLineCount: 3
                                elide: Text.ElideRight
                            }
                        }
                    }

                    // 알림 액션 버튼들 (답장, 열기 등 있을 때만 표시)
                    RowLayout {
                        visible: toastCard.modelData.actions.filter(a => a.identifier !== "default").length > 0
                        Layout.fillWidth: true
                        spacing: 6

                        Repeater {
                            model: toastCard.modelData.actions.filter(a => a.identifier !== "default")

                            delegate: Rectangle {
                                required property NotificationAction modelData
                                Layout.fillWidth: true
                                implicitHeight: 24
                                radius: 6
                                color: actHover.containsMouse ? "#3d3d3d" : "#2d2d2d"

                                Text {
                                    anchors.centerIn: parent
                                    text: modelData.text
                                    color: Theme.clockFg
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 10
                                    font.bold: true
                                }

                                MouseArea {
                                    id: actHover
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        modelData.invoke();
                                        notifWindow.removePopup(toastCard.modelData);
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