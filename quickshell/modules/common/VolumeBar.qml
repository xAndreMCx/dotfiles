import QtQuick

import qs.modules.common

// The filled part of a volume bar, shared by the pop-up and the menu's sliders.
// Blue up to 100%, then blending to orange; grey when muted. Draw the background behind it.
Item {
  id: root

  property real volume: 0 // 1 is 100%
  property bool muted: false
  property bool animated: false
  // Space kept free at both ends, so a slider's handle lines up with the fill
  property real endInset: 0

  property real markHeight: height
  property color markColor: "#{{colors.fg_main}}"
  property real markOpacity: 0.5

  // Children are drawn on top of the fill and cut off where it ends
  default property alias fillContent: content.data

  readonly property real fullPosition: positionOf(1)

  function positionOf(volume: real): real {
    const fraction = Math.max(0, Math.min(1, volume / Audio.maxVolume));
    return endInset + fraction * (width - 2 * endInset);
  }

  // 100% mark
  Rectangle {
    x: Math.round(root.fullPosition) - 1
    anchors.verticalCenter: parent.verticalCenter
    width: 2
    height: root.markHeight
    radius: 1
    color: root.markColor
    opacity: root.markOpacity
  }

  // A full-size bar, cut off at the current level
  Item {
    width: root.positionOf(root.volume)
    height: root.height
    clip: true

    Behavior on width {
      enabled: root.animated

      NumberAnimation {
        duration: 120
        easing.type: Easing.OutCubic
      }
    }

    Rectangle {
      id: fill
      width: root.width
      height: root.height
      radius: height / 2

      readonly property color normalColor: root.muted ? "#{{colors.bg_selection}}" : "#{{colors.primary}}"
      readonly property color blendColor: root.muted ? "#{{colors.bg_selection}}" : "#{{colors.secondary}}"
      readonly property color boostColor: root.muted ? "#{{colors.bg_selection}}" : "#{{colors.urgent}}"
      readonly property real fullPoint: root.width > 0 ? root.fullPosition / root.width : 0.5

      gradient: Gradient {
        orientation: Gradient.Horizontal
        GradientStop { position: 0; color: fill.normalColor }
        GradientStop { position: fill.fullPoint; color: fill.normalColor }
        // Blending through a middle colour, as blue straight to orange turns grey halfway
        GradientStop { position: (fill.fullPoint + 1) / 2; color: fill.blendColor }
        GradientStop { position: 1; color: fill.boostColor }
      }
    }

    Item {
      id: content
      width: root.width
      height: root.height
    }
  }
}
