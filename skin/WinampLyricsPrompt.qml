import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Ui
import "."
import "." as Theme
import "../Api.js" as Api

// Installs Omasing's lyrics helper without enabling its bar widget.
Item {
  id: root
  property var model: null
  property real unit: 1
  // Tests can point at a mock omarchy CLI; empty uses /usr/bin/omarchy.
  property string installBinary: ""
  property bool busy: false
  property string errorText: ""
  property double startedAt: 0
  readonly property alias card: box
  readonly property string pluginId: "stappmus.lyrics"
  readonly property string pluginUrl: "https://github.com/stappmus/Omasing.git"
  readonly property string helper: model && model.words
    ? model.words.helper
    : (Quickshell.env("HOME") + "/.config/omarchy/plugins/stappmus.lyrics/omasing-lyrics")
  visible: !!model && model.lyricsPrompt

  onBusyChanged: if (model && "lyricsInstallBusy" in model) model.lyricsInstallBusy = busy
  onVisibleChanged: {
    if (visible) {
      if (!busy) {
        errorText = ""
        checkHelper()
      }
    } else if (!busy) {
      installPoll.stop()
      errorText = ""
    }
  }

  function setupCommand() {
    var cmd = Api.optionalPluginSetupCommand("missing", pluginId, pluginUrl)
    if (!cmd.length) return []
    if (installBinary !== "") {
      var copy = cmd.slice()
      copy[0] = installBinary
      return copy
    }
    return cmd
  }

  function checkHelper() {
    if (helperCheck.running) return
    helperCheck.command = ["sh", "-c", "[ -x \"$1\" ]", "check", helper]
    helperCheck.running = true
  }

  function confirm() {
    if (busy) return false
    var cmd = setupCommand()
    if (!cmd.length) {
      errorText = "Omasing could not be prepared for installation."
      return false
    }
    errorText = ""
    busy = true
    startedAt = Date.now()
    Quickshell.execDetached(cmd)
    installPoll.restart()
    return true
  }

  function cancel() {
    if (busy) return
    installPoll.stop()
    errorText = ""
    if (model) model.dropLyrics()
  }

  function finishInstall() {
    installPoll.stop()
    busy = false
    errorText = ""
    if (model) model.lyricsInstalled()
  }

  Timer {
    id: installPoll
    interval: 400
    repeat: true
    onTriggered: root.checkHelper()
  }

  Process {
    id: helperCheck
    running: false
    onExited: function(exitCode) {
      if (Number(exitCode) === 0) {
        root.finishInstall()
        return
      }
      if (root.busy && Date.now() - root.startedAt >= 90000) {
        installPoll.stop()
        root.busy = false
        root.errorText = "Omasing could not be installed. Check your network and try again."
      }
    }
  }

  MouseArea {
    anchors.fill: parent
    acceptedButtons: Qt.AllButtons
    onPressed: root.cancel()
    onWheel: function(wheel) { wheel.accepted = true }
  }

  Item {
    id: box
    readonly property string cursorRole: "normal"
    width: Math.min(root.width - Skin.wpx(16), Skin.wpx(380))
    height: content.implicitHeight + Skin.wpx(32)
    x: Math.round((root.width - width) / 2 * Skin.dpr) / Skin.dpr
    y: Math.round((root.height - height) / 2 * Skin.dpr) / Skin.dpr
    MouseArea { anchors.fill: parent }
    Rectangle { anchors.fill: parent; anchors.margins: 3 * root.unit; color: Skin.worn.list }
    NineSlice { anchors.fill: parent; settled: false; unit: root.unit; art: Skin.wornArt("menu"); slice: 6 }

    Column {
      id: content
      x: Skin.wpx(16)
      y: Skin.wpx(16)
      width: parent.width - 2 * x
      spacing: Style.space(9)

      Text {
        objectName: "winamp-lyrics-install-title"
        width: parent.width
        text: "Install Omasing Lyrics?"
        color: Theme.Color.foreground
        font.family: Style.font.family
        font.pixelSize: Style.font.subtitle
        font.bold: true
        wrapMode: Text.WordWrap
      }

      Text {
        objectName: "winamp-lyrics-install-description"
        width: parent.width
        text: "Downloads Omasing's lyrics helper for omAmp's Stage window. Its top-bar icon stays off."
        color: Theme.Color.muted
        font.family: Style.font.family
        font.pixelSize: Style.font.bodySmall
        wrapMode: Text.WordWrap
      }

      Text {
        width: parent.width
        text: "This downloads github.com/stappmus/Omasing without enabling its bar widget."
        color: Theme.Color.muted
        font.family: Style.font.family
        font.pixelSize: Style.font.caption
        wrapMode: Text.WordWrap
      }

      Text {
        objectName: "winamp-lyrics-install-error"
        width: parent.width
        visible: text !== ""
        text: root.errorText
        color: Theme.Color.urgent
        font.family: Style.font.family
        font.pixelSize: Style.font.bodySmall
        wrapMode: Text.WordWrap
      }

      Row {
        width: parent.width
        spacing: Style.space(6)

        Button {
          objectName: "winamp-lyrics-install-cancel"
          width: (parent.width - parent.spacing) / 2
          text: "Cancel"
          foreground: Theme.Color.foreground
          focusable: true
          enabled: !root.busy
          onClicked: root.cancel()
        }

        Button {
          objectName: "winamp-lyrics-install-confirm"
          width: (parent.width - parent.spacing) / 2
          text: root.busy ? "Installing…" : "Install"
          iconText: "󰐕"
          foreground: Theme.Color.foreground
          selected: true
          focusable: true
          enabled: !root.busy
          onClicked: root.confirm()
        }
      }
    }
  }
}
