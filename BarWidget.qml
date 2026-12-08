pragma ComponentBehavior: Bound
import QtQuick
import Quickshell.Io
import qs.Ui

// HPR radio buttons for the Omarchy bar. All playback logic lives in
// scripts/hpr-radio (bundled with this plugin); this file only draws buttons.
//   left click   play the channel (same channel again stops, another one switches)
//   right click  stop the radio
//
// Optional setting in the widget's shell.json entry, to show fewer channels:
//   { "id": "io.github.thaf-cgn.hpr-radio", "channels": ["hpr1", "hpr2"] }
BarWidget {
  id: root

  readonly property var names: ({
    hpr1: "Traditional Classic Country",
    hpr2: "Today's Classic Country",
    hpr3: "Heartland Christmas",
    hpr4: "Bluegrass Gospel"
  })
  readonly property var channels: {
    var wanted = setting("channels", ["hpr1", "hpr2", "hpr3", "hpr4"])
    return wanted.filter(function(c) { return names[c] !== undefined })
  }

  readonly property string script: decodeURIComponent(String(Qt.resolvedUrl("scripts/hpr-radio")).replace(/^file:\/\//, ""))
  property string activeChannel: ""   // "" while the radio is off
  property string songTitle: ""
  property string problem: ""         // e.g. "missing: mpv socat"

  function shellQuote(s) { return "'" + String(s).replace(/'/g, "'\\''") + "'" }

  function control(arg) {
    if (bar)
      bar.run("bash " + shellQuote(script) + " " + arg)
    refreshSoon.restart()   // re-read the state shortly after the click
  }

  implicitWidth: vertical ? barSize : buttons.implicitWidth
  implicitHeight: vertical ? buttons.implicitHeight : barSize

  Process {   // what is playing?
    id: statusProc
    command: ["bash", root.script, "status"]
    stdout: StdioCollector {
      id: statusOut
      waitForEnd: true
      onStreamFinished: {
        var parts = statusOut.text.trim().split("\t")
        root.activeChannel = parts[0]
        root.songTitle = parts.length > 1 ? parts[1] : ""
      }
    }
  }

  Process {   // are mpv, socat and jq installed? (once, at startup)
    command: ["bash", root.script, "check"]
    running: true
    stdout: StdioCollector {
      id: checkOut
      waitForEnd: true
      onStreamFinished: {
        var first = checkOut.text.trim().split("\n")[0]
        root.problem = first.indexOf("missing:") === 0 ? first : ""
      }
    }
  }

  Timer {
    interval: 3000
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: { if (!statusProc.running) statusProc.running = true }
  }

  Timer {
    id: refreshSoon
    interval: 700
    onTriggered: { if (!statusProc.running) statusProc.running = true }
  }

  Grid {
    id: buttons
    anchors.centerIn: parent
    flow: root.vertical ? Grid.TopToBottom : Grid.LeftToRight
    spacing: 2

    Repeater {
      model: root.channels
      delegate: WidgetButton {
        id: button
        required property string modelData
        bar: root.bar
        text: modelData.toUpperCase()
        horizontalMargin: 5
        active: root.activeChannel === modelData
        tooltipText: root.problem !== ""
          ? "HPR Radio cannot start (" + root.problem + "). See the plugin README."
          : active
            ? text + " " + root.names[modelData] + (root.songTitle ? "\n" + root.songTitle : "") + "\nClick to stop"
            : text + " " + root.names[modelData] + "\nClick to play, right-click to stop the radio"
        onPressed: function(mouseButton) {
          root.control(mouseButton === Qt.RightButton ? "stop" : modelData)
        }
      }
    }
  }
}
