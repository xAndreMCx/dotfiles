import QtQuick
import QtQuick.Effects

import Quickshell
import Quickshell.Io
import Quickshell.Wayland

import qs
import qs.modules.common

Scope {
  id: root
  property bool showOsd: false
  property bool showingMic: false

  readonly property real volume: showingMic ? Audio.sourceVolume : Audio.sinkVolume
  readonly property bool muted: showingMic ? Audio.sourceMuted : Audio.sinkMuted
  readonly property string icon: showingMic ? Audio.sourceIcon : Audio.sinkIcon

  function open(mic: bool): void {
    showingMic = mic;
    showOsd = true;
    hideTimer.restart();
  }

  Connections {
    target: Audio.sink?.audio ?? null

    function onVolumesChanged() {
      root.open(false);
    }

    function onMutedChanged() {
      root.open(false);
    }
  }

  // Only mute changes for the mic: some apps adjust its level by themselves
  Connections {
    target: Audio.source?.audio ?? null

    function onMutedChanged() {
      root.open(true);
    }
  }

  Connections {
    target: Audio

    function onOsdRequested(mic) {
      root.open(mic);
    }
  }

  // Lets the volume keys show the OSD even when nothing changed, e.g. lowering from 0%
  IpcHandler {
    target: "volume_osd"

    function show_speaker(): void {
      root.open(false);
    }

    function show_mic(): void {
      root.open(true);
    }
  }

  Timer {
    id: hideTimer
    interval: 1000
    onTriggered: root.showOsd = false
  }

  // Icon and percentage, drawn once in light colours and again in dark over the filled part
  // (loaded by a Loader that sets iconColor and textColor)
  Component {
    id: labelsComponent

    Item {
      id: labels
      readonly property color iconColor: parent?.iconColor ?? "transparent"
      readonly property color textColor: parent?.textColor ?? "transparent"

      MaterialIcon {
        anchors {
          left: parent.left
          leftMargin: 14
          verticalCenter: parent.verticalCenter
        }
        icon: root.icon
        iconSize: 18
        fill: 1
        color: labels.iconColor
      }

      Text {
        anchors {
          right: parent.right
          rightMargin: 14
          verticalCenter: parent.verticalCenter
        }
        text: Math.round(root.volume * 100) + "%"
        color: labels.textColor
        font.family: Config.font_family
        font.pixelSize: Config.font_size + 1
        font.bold: true
      }
    }
  }

  LazyLoader {
    active: root.showOsd

    PanelWindow {
      id: osd

      readonly property int pillWidth: 340
      readonly property int pillHeight: 46
      readonly property int shadowSpace: 24 // room around the pill for its shadow
      readonly property int inset: 4 // gap between the pill's edge and the fill

      visible: root.showOsd
      anchors.bottom: true
      margins.bottom: screen.height / 20 - shadowSpace

      implicitWidth: pillWidth + 2 * shadowSpace
      implicitHeight: pillHeight + 2 * shadowSpace
      color: "transparent"
      WlrLayershell.layer: WlrLayer.Overlay
      exclusionMode: ExclusionMode.Normal
      WlrLayershell.namespace: "VolumeOSD"

      mask: Region {}

      Rectangle {
        id: pill
        anchors.centerIn: parent
        width: osd.pillWidth
        height: osd.pillHeight
        radius: height / 2
        color: "#{{colors.bg_surface}}"

        layer.enabled: true
        layer.effect: MultiEffect {
          shadowEnabled: true
          shadowColor: "#000000"
          shadowOpacity: 0.6
          shadowBlur: 0.7
          shadowVerticalOffset: 3
        }

        Item {
          id: track
          anchors.fill: parent
          anchors.margins: osd.inset

          Loader {
            anchors.fill: parent
            sourceComponent: labelsComponent
            property color iconColor: root.muted ? "#{{colors.red}}" : "#{{colors.fg_main}}"
            property color textColor: root.muted ? "#{{colors.red}}" : "#{{colors.fg_main}}"
          }

          VolumeBar {
            anchors.fill: parent
            volume: root.volume
            muted: root.muted
            animated: true
            markHeight: height * 0.4

            Loader {
              width: track.width
              height: track.height
              sourceComponent: labelsComponent
              property color iconColor: root.muted ? "#{{colors.red}}" : "#{{colors.fg_inverse}}"
              property color textColor: root.muted ? "#{{colors.red}}" : "#{{colors.fg_inverse}}"
            }
          }
        }
      }
    }
  }
}
