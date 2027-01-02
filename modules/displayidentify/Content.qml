pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Caelestia.Config
import Caelestia.Scheme
import qs.components
import qs.services

Item {
    id: root

    required property ShellScreen screen
    required property real progress

    readonly property var monitor: Displays.monitors.find(m => m.name === screen.name) ?? null

    readonly property string title: !monitor || monitor.shortLabel === monitor.name ? screen.name : `${monitor.shortLabel} (${monitor.name})`

    readonly property string details: monitor ? `${monitor.width}x${monitor.height} @ ${Math.round(monitor.refreshRate)} Hz` : ""

    implicitWidth: layout.implicitWidth + Tokens.padding.large * 2
    implicitHeight: layout.implicitHeight + Tokens.padding.large * 2

    RowLayout {
        id: layout

        anchors.centerIn: parent
        spacing: Tokens.spacing.large

        StyledRect {
            implicitWidth: number.implicitHeight + Tokens.padding.large * 2
            implicitHeight: implicitWidth
            radius: Tokens.rounding.full
            color: Colours.palette.primary

            scale: 0.5 + 0.5 * root.progress

            StyledText {
                id: number

                anchors.centerIn: parent
                text: root.monitor ? String(root.monitor.index) : "?"
                color: Colours.palette.onPrimary
                font: Tokens.font.clock.size(40).weight(Font.DemiBold).build()
            }
        }

        ColumnLayout {
            Layout.alignment: Qt.AlignVCenter
            Layout.rightMargin: Tokens.padding.small
            spacing: 0

            StyledText {
                text: root.title
                font: Tokens.font.title.medium
            }

            StyledText {
                visible: text.length > 0
                text: root.details
                color: Colours.palette.onSurfaceVariant
                font: Tokens.font.body.small
            }
        }
    }
}
