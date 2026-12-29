import QtQuick

import Quickshell.Io

import qs
// import qs.modules.network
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
    icon: "signal_wifi_4_bar"
    color: mouseArea.containsMouse ? "#{{colors.fg_inverse}}" : "#{{colors.fg_main}}"
  }

  MouseArea {
    id: mouseArea
    anchors.fill: parent
    hoverEnabled: true

    Process {
      id: process
      command: ["qs", "ipc", "call", "network_menu", "toggle"]
    }

    onClicked: process.startDetached()
  }
}
