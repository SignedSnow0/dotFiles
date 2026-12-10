import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.Mpris

BarModule {
  id: root

  readonly property var player: {
    const players = Mpris.players.values;
    for (let i = 0; i < players.length; ++i) {
      const candidate = players[i];
      const identity = ((candidate.identity || "") + " " + (candidate.dbusName || "")).toLowerCase();
      if (identity.indexOf("spotify") !== -1)
        return candidate;
    }
    return null;
  }

  readonly property bool active: root.player !== null
    && (root.player.playbackState === MprisPlaybackState.Playing
      || root.player.playbackState === MprisPlaybackState.Paused)
  readonly property real trackLength: root.player ? root.player.length : 0
  readonly property string timeText: root.formatDuration(root.trackPosition) + "/" + root.formatDuration(root.trackLength)

  property real trackPosition: 0
  property int tick: 0

  // While the seek bar is being dragged we drive the displayed position
  // locally instead of letting the once-per-second MPRIS poll fight us.
  property bool seeking: false
  property real seekPosition: 0
  readonly property real displayPosition: root.seeking ? root.seekPosition : root.trackPosition
  readonly property real progress: root.trackLength > 0
    ? Math.max(0, Math.min(1, root.displayPosition / root.trackLength))
    : 0

  shown: root.active

  readonly property var barWindow: QsWindow.window
  readonly property real popupAnchorX: {
    if (!root.barWindow)
      return 0;

    // itemPosition/mapFromItem are not reactive, so depend on
    // windowTransform to recompute when the bar moves or changes scale.
    QsWindow.windowTransform;
    return QsWindow.itemPosition(root).x;
  }
  property alias popupVisible: popup.visible

  // The module itself acts as the dropdown button. Right-click keeps the
  // old quick play/pause action, and middle-click skips back one track.
  onClicked: root.popupVisible = !root.popupVisible
  onRightClicked: if (root.player && root.player.canTogglePlaying) root.player.togglePlaying()
  onMiddleClicked: if (root.player && root.player.canGoPrevious) root.player.previous()

  onPlayerChanged: {
    root.seeking = false;
    root.trackPosition = root.player ? root.player.position : 0;
  }
  onTickChanged: if (root.player && !root.seeking) root.trackPosition = root.player.position

  function seekTo(seconds) {
    if (!root.player || !root.player.canSeek)
      return;

    const target = Math.max(0, Math.min(root.trackLength, seconds));
    root.player.position = target;
    root.trackPosition = target;
    root.seekPosition = target;
  }

  function fullTitle() {
    if (!root.player)
      return "";
    const artist = root.player.trackArtist || "";
    const title = root.player.trackTitle || "";
    return (artist !== "" ? artist + " - " : "") + title;
  }

  function marqueeText(tick) {
    const title = root.fullTitle();
    if (title === "")
      return "";

    // Mirrors player.sh: 20 characters, rotating once per second.
    const doubled = title + " " + title;
    const offset = Math.floor(Date.now() / 1000) % 20;
    return doubled.substring(offset, offset + 20);
  }

  function pad2(value) {
    return value < 10 ? "0" + value : "" + value;
  }

  function formatDuration(seconds) {
    if (!isFinite(seconds) || seconds <= 0)
      return "0:00";

    const total = Math.floor(seconds);
    const hours = Math.floor(total / 3600);
    const minutes = Math.floor((total % 3600) / 60);
    const secs = total % 60;

    if (hours > 0)
      return hours + ":" + pad2(minutes) + ":" + pad2(secs);
    return minutes + ":" + pad2(secs);
  }

  Timer {
    interval: 1000
    repeat: true
    running: root.active
    triggeredOnStart: true
    onTriggered: root.tick++
  }

  Row {
    spacing: 4

    BarText {
      theme: root.theme
      text: root.player && root.player.isPlaying ? "\uf04c" : "\uf04b"
    }

    BarText {
      theme: root.theme
      color: root.theme ? root.theme.accent : "#8aff9e"
      text: root.marqueeText(root.tick)
    }

    BarText {
      theme: root.theme
      text: root.timeText
    }
  }

  // Dropdown player card, toggled by clicking the module.
  //
  // This is a top-layer panel rather than a PopupWindow: the bar itself
  // lives on the bottom layer (aboveWindows: false), and a popup parented
  // to it would render underneath normal windows.
  PanelWindow {
    id: popup

    anchors {
      top: true
      left: true
    }

    // Top is 0 because the bar's exclusive zone already pushes top-layer
    // surfaces below it; left follows the module's position in the bar.
    margins.left: root.popupAnchorX
    margins.top: 0

    visible: false
    color: "transparent"
    implicitWidth: 400
    implicitHeight: 176
    exclusiveZone: 0
    aboveWindows: true
    focusable: true

    // Close when clicking anywhere outside the card. HyprlandFocusGrab
    // also keeps keyboard focus on the popup while it is open.
    HyprlandFocusGrab {
      windows: [popup]
      active: popup.visible
      onCleared: popup.visible = false
    }

    // Stay in sync with the player: hide if it disappears or stops.
    Connections {
      target: root

      function onActiveChanged() {
        if (!root.active)
          popup.visible = false;
      }
    }

    onVisibleChanged: if (!visible) root.seeking = false

    Shortcut {
      sequence: "Escape"
      onActivated: popup.visible = false
    }

    Rectangle {
      anchors.fill: parent
      radius: (root.theme ? root.theme.moduleRadius : 8) + 4
      color: root.theme ? root.theme.surface : "#141414"
      border.width: 1
      border.color: root.theme ? root.theme.line : "#2a2a2a"

      Item {
        id: content

        anchors.fill: parent
        anchors.margins: 16

        // Song info, top left.
        Column {
          id: songInfo

          anchors {
            top: parent.top
            left: parent.left
            right: coverArt.left
            rightMargin: 16
          }

          spacing: 3

          BarText {
            id: titleText
            theme: root.theme
            width: parent.width
            elide: Text.ElideRight
            font.pixelSize: 15
            font.weight: Font.DemiBold
            text: root.player ? (root.player.trackTitle || "Unknown title") : ""
          }

          BarText {
            theme: root.theme
            width: parent.width
            elide: Text.ElideRight
            color: root.theme ? root.theme.subtle : "#8c8c8c"
            text: root.player ? (root.player.trackArtist || "Unknown artist") : ""
          }

          BarText {
            width: parent.width
            elide: Text.ElideRight
            font.weight: Font.Normal
            font.pixelSize: 11
            theme: root.theme
            color: root.theme ? root.theme.muted : "#555555"
            visible: text !== ""
            text: root.player ? (root.player.trackAlbum || "") : ""
          }
        }

        // Timeline and playback controls, bottom left.
        Column {
          id: playback

          anchors {
            left: parent.left
            right: coverArt.left
            rightMargin: 16
            bottom: parent.bottom
          }

          spacing: 6

          Item {
            width: parent.width
            height: Math.max(elapsedText.implicitHeight, durationText.implicitHeight)

            BarText {
              id: elapsedText
              anchors.left: parent.left
              theme: root.theme
              font.pixelSize: 10
              color: root.theme ? root.theme.muted : "#555555"
              text: root.formatDuration(root.displayPosition)
            }

            BarText {
              id: durationText
              anchors.right: parent.right
              theme: root.theme
              font.pixelSize: 10
              color: root.theme ? root.theme.muted : "#555555"
              text: root.formatDuration(root.trackLength)
            }
          }

          Item {
            id: seekBar

            readonly property bool seekable: root.player !== null
              && root.player.canSeek
              && root.trackLength > 0
            readonly property real fraction: Math.max(0, Math.min(1, root.progress))

            function fractionAt(x) {
              return Math.max(0, Math.min(1, x / width));
            }

            width: parent.width
            height: 14

            Rectangle {
              id: seekTrack

              anchors.verticalCenter: parent.verticalCenter
              width: parent.width
              height: 4
              radius: 2
              color: root.theme ? root.theme.line : "#2a2a2a"

              Rectangle {
                width: seekTrack.width * seekBar.fraction
                height: parent.height
                radius: parent.radius
                color: root.theme ? root.theme.accent : "#8aff9e"
              }

              Rectangle {
                id: seekKnob

                anchors.verticalCenter: parent.verticalCenter
                x: Math.max(0, Math.min(seekTrack.width - width,
                  seekTrack.width * seekBar.fraction - width / 2))
                width: 10
                height: 10
                radius: 5
                color: root.theme ? root.theme.accent : "#8aff9e"
                visible: seekArea.containsMouse || root.seeking
              }
            }

            MouseArea {
              id: seekArea

              anchors.fill: parent
              enabled: seekBar.seekable
              hoverEnabled: true
              cursorShape: seekBar.seekable ? Qt.PointingHandCursor : Qt.ArrowCursor

              onPressed: (mouse) => {
                root.seeking = true;
                root.seekPosition = seekBar.fractionAt(mouse.x) * root.trackLength;
              }

              onPositionChanged: (mouse) => {
                if (pressed)
                  root.seekPosition = seekBar.fractionAt(mouse.x) * root.trackLength;
              }

              onReleased: {
                if (!root.seeking)
                  return;
                root.seekTo(root.seekPosition);
                root.seeking = false;
              }

              onCanceled: root.seeking = false
            }
          }

          Row {
            id: controls

            spacing: 6

            SpotifyControl {
              theme: root.theme
              glyph: "\uf048"
              enabled: root.player !== null && root.player.canGoPrevious
              onClicked: if (root.player && root.player.canGoPrevious) root.player.previous()
            }

            SpotifyControl {
              theme: root.theme
              glyph: root.player && root.player.isPlaying ? "\uf04c" : "\uf04b"
              enabled: root.player !== null && root.player.canTogglePlaying
              onClicked: if (root.player && root.player.canTogglePlaying) root.player.togglePlaying()
            }

            SpotifyControl {
              theme: root.theme
              glyph: "\uf051"
              enabled: root.player !== null && root.player.canGoNext
              onClicked: if (root.player && root.player.canGoNext) root.player.next()
            }
          }
        }

        // Cover art, right side.
        Rectangle {
          id: coverArt

          anchors {
            top: parent.top
            right: parent.right
            bottom: parent.bottom
          }

          width: height
          radius: 8
          color: root.theme ? root.theme.overlay : "#1e1e1e"
          border.width: 1
          border.color: root.theme ? root.theme.line : "#2a2a2a"
          clip: true

          BarText {
            anchors.centerIn: parent
            theme: root.theme
            font.pixelSize: 36
            color: root.theme ? root.theme.muted : "#555555"
            text: "\uf001"
            visible: coverImage.status !== Image.Ready
          }

          Image {
            id: coverImage
            anchors.fill: parent
            asynchronous: true
            cache: true
            fillMode: Image.PreserveAspectCrop
            source: root.player ? (root.player.trackArtUrl || "") : ""
          }
        }
      }
    }
  }
}
