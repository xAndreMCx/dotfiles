import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

import Quickshell.Services.Pipewire

import qs
import qs.modules.common

// One device or app: mute button, name, percentage and slider
Item {
  id: root

  required property var targetNode
  // Show the "use this device" button; only useful when there is more than one to pick from
  property bool selectable: false

  readonly property bool isStream: targetNode?.isStream ?? false
  readonly property bool isMic: targetNode ? (!targetNode.isSink && !isStream) : false
  readonly property bool isMuted: targetNode?.audio?.muted ?? false
  readonly property real volumeLevel: targetNode?.audio?.volume ?? 0

  readonly property bool isDefault: {
    if (!targetNode || isStream) return false;
    const current = isMic ? Pipewire.defaultAudioSource : Pipewire.defaultAudioSink;
    return current?.id === targetNode.id;
  }

  readonly property string appName: targetNode?.properties?.["application.name"] || targetNode?.name || "Application"
  readonly property string mediaName: targetNode?.properties?.["media.name"] ?? ""
  // Firefox has one stream per tab, named after the tab's title
  readonly property var tab: isStream && appName === "Firefox" ? parseTab(mediaName) : null

  readonly property string title: {
    if (!targetNode) return "";
    if (isStream) return appName;
    return targetNode.description || targetNode.name || "Audio Device";
  }

  // What an app is playing, e.g. the tab's title
  readonly property string subtitle: {
    if (!isStream) return "";
    const text = tab ? tab.text : mediaName;
    return text !== title ? text : "";
  }

  // Splits "(3) Some video - YouTube" into the site and the rest. The site is empty when the
  // title doesn't end in a short name.
  function parseTab(tabTitle: string): var {
    const text = tabTitle.replace(/^\(\d+\+?\)\s+/, ""); // unread count
    // Spotify's titles are "Song • Artist", or start with its name when nothing plays
    if (/^Spotify\b/.test(text)) return { site: "Spotify", text: "" };
    const match = text.match(/^(.*\S)\s+[-–—|]\s+([^-–—|]{2,20})$/);
    if (match) return { site: match[2], text: match[1] };
    if (text.includes(" • ")) return { site: "Spotify", text: text };
    return { site: "", text: text };
  }

  function makeDefault(): void {
    if (isMic) {
      Pipewire.preferredDefaultAudioSource = targetNode;
    } else {
      Pipewire.preferredDefaultAudioSink = targetNode;
    }
  }

  implicitHeight: 34

  PwObjectTracker {
    objects: root.targetNode ? [root.targetNode] : []
  }

  RowLayout {
    anchors.fill: parent
    spacing: 10

    // Mute button
    Rectangle {
      implicitWidth: 30
      implicitHeight: 30
      radius: height / 2
      color: muteArea.containsMouse ? "#{{colors.primary}}" : "#{{colors.bg_surface}}"

      MaterialIcon {
        anchors.centerIn: parent
        icon: root.isMic ? Audio.micIcon(root.isMuted) : Audio.volumeIcon(root.volumeLevel, root.isMuted)
        iconSize: 16
        fill: 1
        color: {
          if (muteArea.containsMouse) return "#{{colors.fg_inverse}}";
          return root.isMuted ? "#{{colors.red}}" : "#{{colors.fg_main}}";
        }
      }

      MouseArea {
        id: muteArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: {
          if (root.targetNode?.audio) root.targetNode.audio.muted = !root.isMuted;
        }
      }
    }

    ColumnLayout {
      Layout.fillWidth: true
      spacing: 2

      // Name and percentage
      RowLayout {
        Layout.fillWidth: true
        spacing: 6

        Item {
          Layout.fillWidth: true
          implicitHeight: 16 // fixed, as emoji in a title would make the row taller

          RowLayout {
            anchors.fill: parent
            spacing: 6

            MaterialIcon {
              visible: root.selectable
              icon: root.isDefault ? "radio_button_checked" : "radio_button_unchecked"
              iconSize: 14
              color: root.isDefault || selectArea.containsMouse ? "#{{colors.primary}}" : "#{{colors.fg_dim}}"
            }

            Text {
              text: root.title
              color: root.isStream || root.isDefault || selectArea.containsMouse ? "#{{colors.fg_main}}" : "#{{colors.fg_dim}}"
              font.family: Config.font_family
              font.pixelSize: Config.font_size
              elide: Text.ElideRight
              Layout.fillWidth: root.subtitle === "" && !root.tab?.site
              Layout.maximumWidth: root.subtitle === "" ? -1 : 130
              Layout.preferredHeight: 16
              verticalAlignment: Text.AlignVCenter
            }

            // The website, for a browser tab
            Text {
              visible: text !== ""
              text: root.tab?.site ?? ""
              Layout.fillWidth: root.subtitle === ""
              color: "#{{colors.primary}}"
              font.family: Config.font_family
              font.pixelSize: Config.font_size - 1
              Layout.preferredHeight: 16
              verticalAlignment: Text.AlignVCenter
            }

            Text {
              visible: root.subtitle !== ""
              text: root.subtitle
              color: "#{{colors.fg_dim}}"
              opacity: 0.7
              font.family: Config.font_family
              font.pixelSize: Config.font_size - 1
              elide: Text.ElideRight
              Layout.fillWidth: true
              Layout.preferredHeight: 16
              verticalAlignment: Text.AlignVCenter
            }
          }

          MouseArea {
            id: selectArea
            anchors.fill: parent
            enabled: root.selectable && !root.isDefault
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.makeDefault()
          }
        }

        Text {
          text: Math.round(root.volumeLevel * 100) + "%"
          color: root.isMuted ? "#{{colors.red}}" : "#{{colors.fg_dim}}"
          font.family: Config.font_family
          font.pixelSize: Config.font_size - 1
          horizontalAlignment: Text.AlignRight
          verticalAlignment: Text.AlignVCenter
          Layout.preferredHeight: 16
          Layout.preferredWidth: 32
        }
      }

      Slider {
        id: slider
        Layout.fillWidth: true
        implicitHeight: 14
        padding: 0
        from: 0
        to: Audio.maxVolume * 100
        stepSize: 1

        Binding {
          target: slider
          property: "value"
          value: Math.round(root.volumeLevel * 100)
          when: !slider.pressed
        }

        onMoved: {
          if (root.targetNode?.audio) root.targetNode.audio.volume = value / 100;
        }

        background: Rectangle {
          y: (slider.height - height) / 2
          width: slider.width
          height: 6
          radius: height / 2
          color: "#{{colors.bg_surface}}"

          VolumeBar {
            anchors.fill: parent
            volume: slider.visualPosition * Audio.maxVolume
            muted: root.isMuted
            endInset: slider.handle.width / 2
            markColor: "#{{colors.fg_dim}}"
            markOpacity: 0.6
          }
        }

        handle: Rectangle {
          x: slider.visualPosition * (slider.width - width)
          y: (slider.height - height) / 2
          width: 12
          height: 12
          radius: height / 2
          color: root.isMuted ? "#{{colors.fg_dim}}" : "#{{colors.fg_main}}"
        }
      }
    }
  }
}
