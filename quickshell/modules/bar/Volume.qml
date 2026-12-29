import QtQuick

import Quickshell.Io

import qs
import qs.modules.common

Rectangle {
  id: root
  implicitHeight: Config.pill_height
  implicitWidth: Config.pill_height
  radius: Config.pill_height
  color: mouseArea.containsMouse ? "#{{colors.primary}}" : "#{{colors.bg_surface}}"

  MaterialIcon {
    id: icon
    anchors.centerIn: parent
    icon: Audio.sinkIcon
    iconSize: 18
    fill: 1
    color: mouseArea.containsMouse ? "#{{colors.fg_inverse}}" : "#{{colors.fg_main}}"
  }

  MouseArea {
    id: mouseArea
    anchors.fill: parent
    hoverEnabled: true
    acceptedButtons: Qt.LeftButton | Qt.RightButton

    // Touchpads send many small steps, so add them up to one mouse wheel notch (120)
    property real scrolled: 0

    Process {
      id: process
      command: ["qs", "ipc", "call", "volume_menu", "toggle"]
    }

    onClicked: mouse => {
      if (mouse.button === Qt.RightButton) {
        Audio.toggleSinkMute();
      } else {
        process.startDetached();
      }
    }

    onWheel: wheel => {
      // Moving up should always raise the volume, also with natural scrolling. The touchpad's
      // direction still needs flipping by hand; only touchpads send a pixelDelta.
      let delta = wheel.inverted ? -wheel.angleDelta.y : wheel.angleDelta.y;
      if (wheel.pixelDelta.y !== 0) delta = -delta;
      if (delta * scrolled < 0) scrolled = 0;
      scrolled += delta;
      const steps = Math.trunc(scrolled / 120);
      if (steps !== 0) {
        scrolled -= steps * 120;
        Audio.changeSinkVolume(steps * 0.05);
      }
    }
  }
}
