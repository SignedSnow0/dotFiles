import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire

BarModule {
  id: root

  readonly property var sink: Pipewire.defaultAudioSink
  readonly property var audio: root.sink ? root.sink.audio : null
  readonly property int volumePercent: root.audio ? Math.round(root.audio.volume * 100) : 0
  readonly property bool muted: root.audio ? root.audio.muted : false

  readonly property bool headphoneByIcon: {
    if (!root.sink)
      return false;
    const properties = root.sink.properties || {};
    const hint = (properties["device.icon-name"] || "") + " "
      + (properties["device.profile.name"] || "") + " "
      + (properties["port.name"] || "");
    return /head(phone|set)/i.test(hint);
  }

  property bool headphoneByPort: false
  readonly property bool headphone: root.headphoneByIcon || root.headphoneByPort

  onClicked: {
    if (root.audio)
      root.audio.muted = !root.audio.muted;
  }

  onRightClicked: Quickshell.execDetached(["pwvucontrol"])

  // Waybar had reverse-scrolling enabled, so wheel up lowers the volume.
  onScrolled: (direction) => {
    if (!root.audio)
      return;
    const next = Math.max(0, Math.min(1, root.audio.volume - direction * 0.01));
    root.audio.volume = next;
  }

  function outputIcon() {
    if (root.headphone)
      return "";
    if (root.volumePercent < 34)
      return "";
    if (root.volumePercent < 67)
      return "";
    return "";
  }

  BarText {
    theme: root.theme
    // One space instead of Waybar's two: the fallback Nerd Font glyph used
    // for the muted icon is wider here, so this keeps the module width equal.
    text: root.muted ? " Muted" : root.outputIcon() + " " + root.volumePercent + "%"
  }

  PwObjectTracker {
    objects: [Pipewire.defaultAudioSink]
  }

  // PwNode has no active port information, so ask pactl which output the
  // sink is currently using to pick the headphone icon.
  Process {
    id: portProcess
    command: ["sh", "-c", "sink=$(pactl get-default-sink 2>/dev/null); pactl list sinks 2>/dev/null | awk -v d=\"$sink\" '/^Sink #/ { ok=0 } /^[[:space:]]*Name:/ { ok=($2==d) } /^[[:space:]]*Active Port:/ && ok { print $3; exit }'"]
    stdout: StdioCollector {
      onStreamFinished: root.headphoneByPort = /head(phone|set)/i.test(this.text)
    }
  }

  Timer {
    interval: 5000
    repeat: true
    running: true
    triggeredOnStart: true
    onTriggered: if (!portProcess.running) portProcess.running = true
  }
}
