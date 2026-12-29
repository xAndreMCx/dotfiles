import Quickshell
import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell.Wayland

import qs
import qs.modules.common

Scope {
  id: root
  required property var modelData

  PanelWindow {
    id: bar
    screen: root.modelData

    color: "transparent"
    implicitHeight: Config.bar_height + Config.bar_corner_radius + 16
    exclusiveZone: Config.bar_height
    WlrLayershell.namespace: "bar-" + root.modelData.name

    anchors {
      left: true
      right: true
      top: true
    }

    mask: Region {
      Region { item: leftPill }
      Region { item: middlePill }
      Region { item: rightPill }
      Region { item: leftCorner }
      Region { item: rightCorner }
    }

    // Bar background silhouette (pills, fillets, and corner fillets)
    Item {
      id: barBackground
      anchors.fill: parent

      // Left Pill Background
      Rectangle {
        id: leftPillBg
        anchors {
          left: parent.left
          top: parent.top
        }
        width: leftPill.width
        height: Config.bar_height
        color: "#{{colors.bg_main}}"
        bottomRightRadius: Config.bar_height / 2
      }

      RoundCorner {
        corner: RoundCorner.CornerEnum.TopLeft
        size: Config.bar_height / 2
        color: "#{{colors.bg_main}}"
        anchors {
          left: leftPillBg.right
          top: parent.top
        }
      }

      // Center Pill Background
      RoundCorner {
        corner: RoundCorner.CornerEnum.TopRight
        size: Config.bar_height / 2
        color: "#{{colors.bg_main}}"
        anchors {
          right: middlePillBg.left
          top: parent.top
        }
      }

      Rectangle {
        id: middlePillBg
        anchors {
          horizontalCenter: parent.horizontalCenter
          top: parent.top
        }
        width: middlePill.width
        height: Config.bar_height
        color: "#{{colors.bg_main}}"
        bottomLeftRadius: Config.bar_height / 2
        bottomRightRadius: Config.bar_height / 2
      }

      RoundCorner {
        corner: RoundCorner.CornerEnum.TopLeft
        size: Config.bar_height / 2
        color: "#{{colors.bg_main}}"
        anchors {
          left: middlePillBg.right
          top: parent.top
        }
      }

      // Right Pill Background
      RoundCorner {
        corner: RoundCorner.CornerEnum.TopRight
        size: Config.bar_height / 2
        color: "#{{colors.bg_main}}"
        anchors {
          right: rightPillBg.left
          top: parent.top
        }
      }

      Rectangle {
        id: rightPillBg
        anchors {
          right: parent.right
          top: parent.top
        }
        width: rightPill.width
        height: Config.bar_height
        color: "#{{colors.bg_main}}"
        bottomLeftRadius: Config.bar_height / 2
      }

      // Top-Left Screen Fillet
      RoundCorner {
        id: leftCorner
        corner: RoundCorner.CornerEnum.TopLeft
        size: Config.bar_corner_radius
        color: "#{{colors.bg_main}}"
        anchors {
          left: parent.left
          top: parent.top
          topMargin: Config.bar_height
        }
      }

      // Top-Right Screen Fillet
      RoundCorner {
        id: rightCorner
        corner: RoundCorner.CornerEnum.TopRight
        size: Config.bar_corner_radius
        color: "#{{colors.bg_main}}"
        anchors {
          right: parent.right
          top: parent.top
          topMargin: Config.bar_height
        }
      }
    }

    // Soft ambient drop shadow matching VolumeMenu
    MultiEffect {
      source: barBackground
      anchors.fill: barBackground
      shadowEnabled: true
      shadowColor: "#000000"
      shadowOpacity: 0.5
      shadowBlur: 0.6
      shadowVerticalOffset: 4
      shadowHorizontalOffset: 0
      z: -1
    }

    // Left Pill Foreground
    Item {
      id: leftPill
      anchors {
        left: parent.left
        top: parent.top
      }
      width: leftBar.implicitWidth + Config.bar_height
      height: Config.bar_height
      z: 1

      RowLayout {
        id: leftBar
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: parent.left
        anchors.leftMargin: 10
        spacing: 10
        ArchIcon {}
        Workspaces {
          target_screen: root.modelData
        }
      }
    }

    // Center Pill Foreground
    Item {
      id: middlePill
      anchors {
        horizontalCenter: parent.horizontalCenter
        top: parent.top
      }
      width: middleBar.implicitWidth + (Config.bar_height * 2)
      height: Config.bar_height
      z: 1

      RowLayout {
        id: middleBar
        anchors.centerIn: parent
        spacing: 10

        WindowTitle {
          color: "#{{colors.fg_main}}"
        }
      }
    }

    // Right Pill Foreground
    Item {
      id: rightPill
      anchors {
        right: parent.right
        top: parent.top
      }
      width: rightBar.implicitWidth + (Config.bar_corner_radius * 2)
      height: Config.bar_height
      z: 1

      RowLayout {
        id: rightBar
        anchors.verticalCenter: parent.verticalCenter
        anchors.right: parent.right
        anchors.rightMargin: 10
        spacing: 10

        SysTray {}
        SysInfo {}
        DateTime {}
        PowerButton {}
      }
    }
  }
}
