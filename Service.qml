import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.Commons
import qs.Commons as Commons

FolioButton {
  id: root

  property var shell: null
  property bool open: false
  readonly property bool dialog: files !== null && files.class === "folio-chooser"
  readonly property var choices: [
    { title: "Sort" },
    { id: "name", label: "A to Z" },
    // Z to A and Folders are views, which a dialog can't pick files from.
    { id: "reverse", label: "Z to A", hidden: dialog },
    { id: "modified", label: "Newest first" },
    { id: "oldest", label: "Oldest first" },
    { id: "kind", label: "By type" },
    { title: "Show only" },
    { id: "folders", label: "Folders", hidden: dialog },
    { id: "images", label: "Images" },
    { id: "videos", label: "Videos" },
    { id: "music", label: "Music" },
    { id: "documents", label: "Documents" },
    { id: "code", label: "Code" },
    { id: "archives", label: "Archives" },
    { id: "all", label: "Everything" }
  ].filter(c => !c.hidden)

  function tool(name) { return decodeURIComponent(Qt.resolvedUrl(name).toString().replace(/^file:\/\//, "")) }

  glyph: "\u{F0232}"
  label: "Filter"
  // Below easy-search's button.
  slot: 1
  onClicked: open = !open

  // The menu closes when the window it belongs to loses the keyboard.
  readonly property string address: files ? files.address : ""
  onAddressChanged: open = false

  // Folio reads plugins from its own folder; folio-plugin puts the Z to A
  // view there, and takes it out again once easy-filters is disabled.
  Process {
    id: installer
    command: [root.tool("folio-plugin"), "install"]
    stderr: StdioCollector {
      onStreamFinished: if (text.trim() !== "") console.warn("easy-filters:", text.trim())
    }
  }
  Component.onCompleted: installer.running = true
  Component.onDestruction: Quickshell.execDetached([tool("folio-plugin"), "remove"])

  Process {
    id: chooser
    stderr: StdioCollector {
      onStreamFinished: if (text.trim() !== "") console.warn(text.trim())
    }
  }

  PanelWindow {
    readonly property real scale: root.panel.scale

    visible: root.open && root.files !== null
    screen: root.panel.screen
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "folio-button-menu"
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    anchors { top: true; left: true }
    margins.left: root.panel.margins.left
    margins.top: root.panel.margins.top + root.panel.implicitHeight + Math.round(4 * scale)
    implicitWidth: Math.round(170 * scale)
    implicitHeight: list.implicitHeight + Math.round(12 * scale)

    Rectangle {
      anchors.fill: parent
      radius: Style.cornerRadius
      color: Commons.Color.background
      border.width: 1
      border.color: Qt.alpha(Commons.Color.foreground, 0.3)

      // Moving off the menu closes it: clicks outside go to other windows.
      HoverHandler { id: over }
      Timer { interval: 1500; running: root.open && !over.hovered; onTriggered: root.open = false }

      Column {
        id: list
        y: Math.round(6 * root.panel.scale)
        width: parent.width

        Repeater {
          model: root.choices
          Rectangle {
            id: choice
            required property var modelData
            readonly property bool heading: !!modelData.title

            width: list.width
            height: Math.round(26 * root.panel.scale)
            color: area.containsMouse ? Qt.alpha(Commons.Color.accent, 0.22) : "transparent"

            Text {
              anchors.verticalCenter: parent.verticalCenter
              x: Math.round(12 * root.panel.scale)
              text: choice.modelData.title || choice.modelData.label
              color: choice.heading ? Qt.alpha(Commons.Color.foreground, 0.55) : Commons.Color.foreground
              font.family: Style.font.family
              font.pixelSize: choice.heading ? Style.font.caption : Style.font.baseSize
            }
            MouseArea {
              id: area
              anchors.fill: parent
              enabled: !choice.heading
              hoverEnabled: enabled
              cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
              Accessible.role: Accessible.MenuItem
              Accessible.name: choice.modelData.label || ""
              onClicked: {
                root.open = false
                if (!chooser.running) chooser.exec([root.tool("filter"), choice.modelData.id])
              }
            }
          }
        }
      }
    }
  }
}
