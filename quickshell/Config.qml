pragma Singleton
import Quickshell
import QtQuick

Singleton {
  id: root

  readonly property int bar_height: 26
  readonly property int pill_height: 22
  readonly property int rounding: 10
  readonly property int bar_corner_radius: 20
  readonly property QtObject colors: QtObject {
    property string base: "#{{colors.bg_main}}"
    property string primary: "#{{colors.primary}}"
    property string surface: "#{{colors.bg_surface}}"
    property string text: "#{{colors.fg_main}}"
    property string text_dark: "#{{colors.fg_inverse}}"
  }
  readonly property QtObject datetime: QtObject {
    property string datetime: Qt.formatDateTime(clock.date, " dddd, dd MMM yyyy |  hh:mm AP")
    property string date: Qt.formatDateTime(clock.date, "dddd, dd MMM yyyy")
    property string time: Qt.formatDateTime(clock.date, "hh:mm AP")
  }
  readonly property string font_family: "JetBrains Mono Nerd Font"
  readonly property int font_size: 12
  readonly property int icon_size: 0.75 * pill_height

  SystemClock {
    id: clock

    precision: SystemClock.Minutes
  }
}
