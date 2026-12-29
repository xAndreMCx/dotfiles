import QtQuick
import QtQuick.Layouts

import Quickshell

import qs

// A titled group of entries in the volume menu; hidden when empty
ColumnLayout {
  id: root

  required property string title
  required property var nodes
  property bool selectable: false

  visible: nodes.length > 0
  spacing: 6

  Text {
    text: root.title
    color: "#{{colors.fg_dim}}"
    font.family: Config.font_family
    font.pixelSize: Config.font_size - 1
    font.bold: true
    Layout.leftMargin: 4
  }

  Rectangle {
    Layout.fillWidth: true
    implicitHeight: entries.implicitHeight + 2 * 10
    radius: Config.rounding + 2
    color: Qt.alpha("#{{colors.bg_surface}}", 0.3)

    ColumnLayout {
      id: entries
      anchors {
        left: parent.left
        right: parent.right
        top: parent.top
        margins: 10
      }
      spacing: 10

      Repeater {
        // Keeps existing entries in place when apps come and go
        model: ScriptModel {
          values: root.nodes
        }

        delegate: VolumeEntry {
          required property var modelData
          targetNode: modelData
          selectable: root.selectable && root.nodes.length > 1
          Layout.fillWidth: true
        }
      }
    }
  }
}
