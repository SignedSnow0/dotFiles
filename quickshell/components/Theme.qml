import QtQuick

// Marathon Mono palette and bar metrics, mirroring waybar/colors.css,
// kitty/current-theme.conf and the Hyprland border colors.
QtObject {
  readonly property color base: "#0b0b0b"
  readonly property color surface: "#141414"
  readonly property color overlay: "#1e1e1e"
  readonly property color line: "#2a2a2a"
  readonly property color muted: "#555555"
  readonly property color subtle: "#8c8c8c"
  readonly property color text: "#e8e8e8"
  readonly property color accent: "#8aff9e"
  readonly property color critical: "#ff5f5f"

  // Cascadia Code NF is the Nerd Font build, so the glyphs from the
  // Waybar config render without relying on fallback fonts.
  readonly property string fontFamily: "Cascadia Code NF"
  // BigBlueTerm437 gives the clock a chunky dot-matrix readout.
  readonly property string clockFontFamily: "BigBlueTerm437 Nerd Font Mono"
  // One size for every label and glyph in the bar, and the same size for
  // bitmap tray icons so nothing stands out.
  readonly property int fontSize: 12
  readonly property int iconSize: fontSize

  readonly property int barHeight: 35
  readonly property int barMargin: 11
  readonly property int moduleHeight: 29
  readonly property int moduleRadius: 14
  readonly property int moduleSpacing: 4
  readonly property int leftGroupSpacing: 7
}
