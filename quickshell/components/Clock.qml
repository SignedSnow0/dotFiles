import QtQuick
import Quickshell

BarModule {
  id: root

  property bool use24Hour: false

  onClicked: root.use24Hour = !root.use24Hour

  function pad2(value) {
    return value < 10 ? "0" + value : "" + value;
  }

  function clockText() {
    if (root.use24Hour)
      return pad2(clock.hours) + ":" + pad2(clock.minutes);

    let hour = clock.hours % 12;
    if (hour === 0)
      hour = 12;
    return pad2(hour) + ":" + pad2(clock.minutes) + " " + (clock.hours < 12 ? "AM" : "PM");
  }

  SystemClock {
    id: clock
    precision: SystemClock.Seconds
  }

  BarText {
    theme: root.theme
    text: root.clockText()
    font.family: root.theme ? root.theme.clockFontFamily : "BigBlueTerm437 Nerd Font Mono"
  }
}
