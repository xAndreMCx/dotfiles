import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Effects

import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Services.Pipewire

import qs
import qs.modules.common

Scope {
  id: root
  property var focusedScreen: (Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name)) || Quickshell.screens[0]

  // Only real devices and apps. Virtual nodes are helpers that effects add in between.
  readonly property var audioNodes: (Pipewire.nodes?.values ?? []).filter(node =>
    node?.audio && String(node.properties?.["node.virtual"]) !== "true")

  PwObjectTracker {
    objects: Pipewire.nodes ? Pipewire.nodes.values : []
  }

  // Clicking the bar icon also counts as clicking outside the menu, so the click would
  // close the menu and its toggle would open it straight away again. Skip that toggle.
  Timer {
    id: justClosed
    interval: 400
  }

  Loader {
    id: menuLoader
    active: false
    sourceComponent: PanelWindow {
      id: menu
      visible: menuLoader.active
      screen: root.focusedScreen
      color: "transparent"
      WlrLayershell.namespace: "volume_menu"
      WlrLayershell.layer: WlrLayer.Overlay
      WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

      exclusionMode: ExclusionMode.Ignore
      anchors {
        top: true
        right: true
      }
      margins {
        top: Config.bar_height
        right: 0
      }

      readonly property int menuWidth: 360
      readonly property int padding: 16
      readonly property int cornerRadius: Config.bar_corner_radius

      implicitWidth: menuWidth + cornerRadius
      implicitHeight: Math.min(contentColumn.implicitHeight + 2 * padding, root.focusedScreen.height * 0.6) + cornerRadius

      // Close when clicking anywhere outside the menu
      HyprlandFocusGrab {
        id: grab
        windows: [menu]
        active: true
        onCleared: {
          justClosed.restart();
          menuLoader.active = false;
        }
      }

      Shortcut {
        sequence: "Escape"
        onActivated: menuLoader.active = false
      }

      Item {
        id: container
        anchors.fill: parent

        // Smooth drop-down entrance animation
        transform: Translate {
          id: dropAnim
          y: -15
        }
        opacity: 0

        NumberAnimation {
          target: dropAnim
          property: "y"
          to: 0
          duration: 180
          easing.type: Easing.OutCubic
          running: true
        }

        NumberAnimation {
          target: container
          property: "opacity"
          to: 1
          duration: 180
          easing.type: Easing.OutCubic
          running: true
        }

        // Menu background silhouette (fillets + box) in #{{colors.bg_main}}
        Item {
          id: menuBackground
          anchors.fill: parent

          // Top-left fillet: smoothly merges the menu into the bottom of the bar
          RoundCorner {
            corner: RoundCorner.CornerEnum.TopRight
            size: menu.cornerRadius
            color: "#{{colors.bg_main}}"
            anchors {
              right: menuBoxBg.left
              top: menuBoxBg.top
            }
          }

          // Main menu body
          Rectangle {
            id: menuBoxBg
            anchors {
              top: parent.top
              right: parent.right
            }
            width: menu.menuWidth
            height: parent.height - menu.cornerRadius
            color: "#{{colors.bg_main}}"
            bottomLeftRadius: menu.cornerRadius
            bottomRightRadius: 0
            topLeftRadius: 0
            topRightRadius: 0
          }

          // Bottom-right fillet: smoothly curves from the bottom of the menu into the right screen bezel
          RoundCorner {
            corner: RoundCorner.CornerEnum.TopRight
            size: menu.cornerRadius
            color: "#{{colors.bg_main}}"
            anchors {
              right: parent.right
              top: menuBoxBg.bottom
            }
          }
        }

        // Soft ambient drop shadow
        MultiEffect {
          source: menuBackground
          anchors.fill: menuBackground
          shadowEnabled: true
          shadowColor: "#000000"
          shadowOpacity: 0.5
          shadowBlur: 0.6
          shadowVerticalOffset: 4
          shadowHorizontalOffset: -2
          z: -1
        }

        // Interactive content area placed over menuBox
        Item {
          id: contentArea
          anchors {
            top: parent.top
            right: parent.right
          }
          width: menu.menuWidth
          height: parent.height - menu.cornerRadius
          z: 1

          Flickable {
            id: flickable
            anchors.fill: parent
            anchors.margins: menu.padding
            contentHeight: contentColumn.implicitHeight
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            ColumnLayout {
              id: contentColumn
              width: flickable.width
              spacing: 14

              VolumeSection {
                title: "Outputs"
                nodes: root.audioNodes.filter(node => node.isSink && !node.isStream)
                selectable: true
                Layout.fillWidth: true
              }

              VolumeSection {
                title: "Inputs"
                nodes: root.audioNodes.filter(node => !node.isSink && !node.isStream)
                selectable: true
                Layout.fillWidth: true
              }

              VolumeSection {
                title: "Apps"
                nodes: root.audioNodes.filter(node => node.isStream)
                Layout.fillWidth: true
              }
            }
          }

          // Subtle Scrollbar Indicator
          Rectangle {
            visible: flickable.contentHeight > flickable.height
            anchors.right: parent.right
            anchors.rightMargin: (menu.padding - width) / 2
            y: flickable.y + flickable.visibleArea.yPosition * flickable.height
            width: 3
            height: Math.max(16, flickable.visibleArea.heightRatio * flickable.height)
            radius: 1.5
            color: "#{{colors.bg_selection}}"
          }
        }
      }
    }
  }

  IpcHandler {
    target: "volume_menu"

    function toggle(): void {
      if (justClosed.running) return;
      menuLoader.active = !menuLoader.active;
    }

    function open(): void {
      menuLoader.active = true;
    }

    function close(): void {
      menuLoader.active = false;
    }
  }
}
