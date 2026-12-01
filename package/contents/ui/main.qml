/*
    Peek Strip: a thin Windows-style "show desktop" strip.
    Uses KWin's public D-Bus API (org.kde.KWin /KWin showDesktop / showingDesktop),
    the same calls the stock Peek at Desktop applet makes.
    SPDX-License-Identifier: GPL-2.0-or-later
*/
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami
import org.kde.plasma.workspace.dbus as DBus

PlasmoidItem {
    id: root

    preferredRepresentation: fullRepresentation
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    Plasmoid.icon: "user-desktop"
    Plasmoid.title: i18n("Show Desktop")
    toolTipSubText: Plasmoid.configuration.peekOnHover
        ? i18n("Hover to peek, click to show the desktop")
        : i18n("Click to show the desktop, click again to bring windows back")

    readonly property bool vertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical
    readonly property int thin: Math.max(2, Plasmoid.configuration.stripWidth)

    Layout.minimumWidth: vertical ? -1 : thin
    Layout.preferredWidth: vertical ? -1 : thin
    Layout.maximumWidth: vertical ? Infinity : thin
    Layout.fillHeight: !vertical
    Layout.minimumHeight: vertical ? thin : -1
    Layout.preferredHeight: vertical ? thin : -1
    Layout.maximumHeight: vertical ? thin : Infinity
    Layout.fillWidth: vertical

    property bool showing: false     // KWin's state, refreshed on demand
    property bool hoverPeeking: false // desktop shown by hover, undone on exit

    function kwin(member, args, signature) {
        return DBus.SessionBus.asyncCall({
            service: "org.kde.KWin", path: "/KWin", iface: "org.kde.KWin",
            member: member, arguments: args || [], signature: signature || null
        })
    }
    function refresh(then) {
        const reply = DBus.SessionBus.asyncCall({
            service: "org.kde.KWin", path: "/KWin",
            iface: "org.freedesktop.DBus.Properties", member: "Get",
            arguments: ["org.kde.KWin", "showingDesktop"]
        })
        reply.finished.connect(() => {
            let v = reply.value
            if (v !== null && typeof v === "object" && "value" in v) v = v.value
            root.showing = !!v
            reply.destroy()
            if (then) then(root.showing)
        })
    }
    function setShowing(on) {
        kwin("showDesktop", [on])
        showing = on
    }
    function toggle() {
        peekTimer.stop()
        if (hoverPeeking) {          // click while peeking keeps the desktop shown
            hoverPeeking = false
            return
        }
        refresh(cur => setShowing(!cur))
    }

    Plasmoid.onActivated: toggle()

    // refresh while shown so the highlight drops when windows come back by other means
    Timer {
        interval: 1000; repeat: true
        running: root.showing && !root.hoverPeeking
        onTriggered: root.refresh()
    }
    Timer {
        id: peekTimer
        interval: Plasmoid.configuration.peekDelay
        onTriggered: root.refresh(cur => {
            if (!cur && mouse.containsMouse) { root.hoverPeeking = true; root.setShowing(true) }
        })
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        activeFocusOnTab: true
        onClicked: root.toggle()
        onEntered: if (Plasmoid.configuration.peekOnHover) peekTimer.restart()
        onExited: {
            peekTimer.stop()
            if (root.hoverPeeking) { root.hoverPeeking = false; root.setShowing(false) }
        }
        Keys.onPressed: event => {
            if ([Qt.Key_Space, Qt.Key_Enter, Qt.Key_Return, Qt.Key_Select].includes(event.key)) root.toggle()
        }
        Accessible.name: Plasmoid.title
        Accessible.role: Accessible.Button
        Accessible.onPressAction: root.toggle()

        // fill the whole panel thickness, like Windows, not just the applet's inner box
        property var containerMargins: {
            let item = this
            while (item.parent) {
                item = item.parent
                if (item.isAppletContainer) return item.getMargins
            }
            return undefined
        }
        readonly property real m1: containerMargins ? containerMargins(root.vertical ? "left" : "top", true) : 0
        readonly property real m2: containerMargins ? containerMargins(root.vertical ? "right" : "bottom", true) : 0

        Rectangle {
            id: face
            anchors {
                fill: parent
                topMargin: root.vertical ? 0 : -mouse.m1
                bottomMargin: root.vertical ? 0 : -mouse.m2
                leftMargin: root.vertical ? -mouse.m1 : 0
                rightMargin: root.vertical ? -mouse.m2 : 0
            }
            color: Kirigami.Theme.textColor
            opacity: mouse.pressed ? 0.28 : (mouse.containsMouse || root.showing) ? 0.16 : 0
            Behavior on opacity { NumberAnimation { duration: Kirigami.Units.shortDuration } }
        }
        // the thin divider on the inner (window-list) side
        Rectangle {
            visible: Plasmoid.configuration.showDivider
            color: Kirigami.Theme.textColor
            opacity: 0.45
            x: 0; y: root.vertical ? 0 : face.y + face.height * 0.2
            width: root.vertical ? face.width : 1
            height: root.vertical ? 1 : face.height * 0.6
            anchors.horizontalCenter: root.vertical ? parent.horizontalCenter : undefined
        }

        DropArea {   // drag a file onto it to reach the desktop, like the stock applet
            anchors.fill: parent
            onEntered: dropTimer.start()
            onExited: dropTimer.stop()
        }
        Timer { id: dropTimer; interval: 250; onTriggered: root.refresh(cur => { if (!cur) root.setShowing(true) }) }

        PlasmaCore.ToolTipArea {
            anchors.fill: parent
            mainText: Plasmoid.title
            subText: root.toolTipSubText
            active: !root.hoverPeeking
        }
    }
}
