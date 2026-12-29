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

  readonly property var process: Process{}

  MaterialIcon {
    id: icon
    anchors.centerIn: parent
    icon: "sunny"
    color: mouseArea.containsMouse ? "#{{colors.fg_inverse}}" : "#{{colors.fg_main}}"

    fill: 1
  }

  MouseArea {
    id: mouseArea
    anchors.fill: parent
    hoverEnabled: true

    onClicked: {
      const pos = root.mapToItem(null, root.width / 2, root.height);
      const x = Math.round(pos.x);
      const y = Math.round(pos.y);

      // Build a shell command that sets both properties and then calls toggle
      // This bypasses function argument issues entirely
      process.command = [
        "sh", "-c", 
        `qs ipc prop set brightness_menu posX ${x} && ` +
        `qs ipc prop set brightness_menu posY ${y} && ` +
        `qs ipc call brightness_menu toggle`
      ];
        
      process.startDetached();
    }
  }
}
