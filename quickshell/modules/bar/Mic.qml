import QtQuick

import qs
import qs.modules.common

// Only shown while an app is recording from a mic, or when the mic is muted. Click to mute.
Rectangle {
  id: root
  visible: Audio.micInUse || Audio.sourceMuted
  implicitHeight: Config.pill_height
  implicitWidth: Config.pill_height
  radius: Config.pill_height
  color: mouseArea.containsMouse ? "#{{colors.primary}}" : "#{{colors.bg_surface}}"

  MaterialIcon {
    anchors.centerIn: parent
    icon: Audio.sourceIcon
    iconSize: 18
    fill: 1
    color: {
      if (mouseArea.containsMouse) return "#{{colors.fg_inverse}}";
      return Audio.sourceMuted ? "#{{colors.red}}" : "#{{colors.fg_main}}";
    }
  }

  MouseArea {
    id: mouseArea
    anchors.fill: parent
    hoverEnabled: true
    onClicked: Audio.toggleSourceMute()
  }
}
