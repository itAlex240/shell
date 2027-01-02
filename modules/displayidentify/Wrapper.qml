pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Caelestia.Config
import qs.components

Item {
    id: root

    required property ShellScreen screen
    required property ScreenState screenState
    required property list<Item> obstacles

    readonly property rect footprint: {
        const gap = Tokens.spacing.large;
        const w = content.implicitWidth + gap * 2;
        const h = content.implicitHeight + gap;
        return Qt.rect(((parent?.width ?? 0) - w) / 2, 0, w, h);
    }
    readonly property bool blocked: obstacles.some(p => {
        if (!p.visible || p.width <= 0 || p.height <= 0)
            return false;
        const f = footprint;
        return p.x < f.x + f.width && p.x + p.width > f.x && p.y < f.y + f.height && p.y + p.height > f.y;
    })

    readonly property bool shouldBeActive: screenState.identify && !blocked
    property real offsetScale: shouldBeActive ? 0 : 1

    function show(): void {
        screenState.identify = true;
        timer.restart();
    }

    visible: offsetScale < 1
    anchors.topMargin: (-implicitHeight - 5) * offsetScale
    implicitWidth: content.implicitWidth
    implicitHeight: content.implicitHeight
    opacity: 1 - offsetScale

    Behavior on offsetScale {
        Anim {}
    }

    Timer {
        id: timer

        interval: 3000
        onTriggered: root.screenState.identify = false
    }

    Loader {
        id: content

        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter

        // Not asynchronous: incubation only advances while the window owning the incubation controller renders,
        // so every screen but one would stall until the timer closes the panel
        active: root.screenState.identify || root.visible

        sourceComponent: Content {
            screen: root.screen
            progress: 1 - root.offsetScale
        }
    }
}
