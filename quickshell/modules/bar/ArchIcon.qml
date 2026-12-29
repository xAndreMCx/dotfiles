import Quickshell.Widgets
import QtQuick
import "../../"

// TODO: make this a button that launches rofi
Rectangle {
  id: root
  implicitHeight: Config.pill_height
  implicitWidth: Config.pill_height
  color: "transparent"

  IconImage {
    anchors.centerIn: parent
    implicitSize: Config.icon_size
    source: "root:/icons/arch.svg"
  }
}
