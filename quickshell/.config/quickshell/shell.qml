import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications

ShellRoot {
    id: root
    property string activePanel: "none"
    property bool launcherOpen: false
    property bool dndEnabled: false

    function toggle(name: string): void {
        root.launcherOpen = false;
        root.activePanel = (root.activePanel === name) ? "none" : name;
    }

    NotificationServer {
        id: notifServer
        bodySupported: true
        actionsSupported: true
        imageSupported: true
        persistenceSupported: true
    }

    IpcHandler {
        target: "dashboard"
        function toggle(): void { root.toggle("dashboard"); }
    }

    IpcHandler {
        target: "control"
        function toggle(): void { root.toggle("control"); }
    }

    IpcHandler {
        target: "launcher"
        function toggle(): void {
            root.activePanel = "none";
            root.launcherOpen = !root.launcherOpen;
        }
    }

    Bar {
        activePanel: root.activePanel
        notifServer: notifServer
        dndEnabled: root.dndEnabled
        onTogglePanel: (name) => root.toggle(name)
        onClosePanel: root.activePanel = "none"
        onToggleDnd: root.dndEnabled = !root.dndEnabled
    }

    AppLauncher {
        open: root.launcherOpen
        onCloseRequested: root.launcherOpen = false
    }

    NotificationPopup {
        server: notifServer
        dndEnabled: root.dndEnabled
    }

    VolumeOsd {}
}