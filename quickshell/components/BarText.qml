import QtQuick

// Text with the rice's default font settings.
Text {
  property var theme: null

  color: theme ? theme.text : "#e8e8e8"
  font.family: theme ? theme.fontFamily : "Cascadia Code NF"
  font.pixelSize: theme ? theme.fontSize : 11
  font.weight: Font.Medium
  textFormat: Text.PlainText
  verticalAlignment: Text.AlignVCenter
}
