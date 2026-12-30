import QtQuick
import Quickshell
import "plugin" as Plugin
import "plugin/shared"
import "plugin/skin"

// The bar's mini player is MAIN of a .wsz skin, always: in a bar that hands out no services, and even with no service at all.
ShellRoot {
  id: root
  QtObject {
    id: host
    function serviceFor() { return service }
    property var barConfig: ({layout: {centerEnd: [{id: "itskaitou.omamp"}]}})
  }
  QtObject { id: facade; function serviceFor() { return null } }
  Plugin.Service { id: service; shell: host; manifest: ({id: "itskaitou.omamp"}) }
  PanelWindow {
    anchors { top: true; left: true; right: true }
    implicitHeight: 28
    QtObject {
      id: testBar
      property var shell: facade
      property bool vertical: false
      property bool foregroundAnimationEnabled: false
      property int barSize: 28
      property string fontFamily: "sans-serif"
      property string position: "top"
      property color foreground: "white"
      property color barForeground: "white"
      property color background: "black"
      property color urgent: "red"
      property var activePopout: null
      function requestPopout(k) { activePopout = k }
      function releasePopout(k) { activePopout = null }
    }
    Plugin.BarWidget { id: widget; bar: testBar; x: 300 }
  }
  function check(ok, why) { if (!ok) { console.error("MINI_DECK_FAIL", why); Qt.exit(1) } }
  function deck() {
    for (var i = 0; i < widget.data.length; i++) {
      var popup = widget.data[i]
      if (popup && popup.wszMini !== undefined)
        return popup.wszMini && popup.contentWidth >= popup.wszWide && popup.contentWidth < popup.wszWide + 1
          && popup.contentHeight >= popup.wszHigh && popup.contentHeight < popup.wszHigh + 1
    }
    return false
  }
  Timer {
    interval: 900
    running: true
    onTriggered: {
      root.check(Skin.wszDeck, "the skin is not on")
      root.check(ServiceLink.service === service, "the service did not leave itself in the link")
      ServiceLink.service = null
      widget.popupOpen = true
      root.check(!widget.spotify && root.deck(), "not MAIN without a service")
      ServiceLink.service = service
      root.check(widget.spotifyService === service, "the link is not used")
      root.check(root.deck(), "not MAIN with the linked service")
      later.start()
    }
  }
  Timer { id: later; interval: 500; onTriggered: { console.log("MINI_DECK_PASS"); Qt.quit() } }
}
