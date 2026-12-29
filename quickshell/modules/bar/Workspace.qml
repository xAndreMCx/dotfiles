import QtQuick
import QtQuick.Layouts
import Quickshell.Hyprland

import qs

Rectangle {
  id: root

  property int index
  property string monitor_name
  property string display_label: index
  property color workspace_color: "#{{colors.primary}}"
  property bool active: false
  property bool contains_windows: false

  Layout.preferredHeight: height
  Layout.preferredWidth: width

  color: (mouseArea.containsMouse || active) ? workspace_color : "transparent"
  height: Config.pill_height
  radius: Config.pill_height
  width: Config.pill_height

  Text {
    anchors.centerIn: parent

    color: {
      if (mouseArea.containsMouse || active)
        return "#{{colors.fg_inverse}}";
      if (root.contains_windows)
        return "#{{colors.secondary}}";
      return "#{{colors.fg_main}}";
    }

    font.family: Config.font_family
    font.pixelSize: Config.font_size
    font.weight: {
      if (mouseArea.containsMouse || active || root, contains_windows)
        return Font.Bold;
      return Font.Normal;
    }
    text: display_label
  }

  MouseArea {
    id: mouseArea

    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor

    onClicked: Hyprland?.dispatch(`hl.dsp.focus({workspace = ${root.index}})`)
  }
}
