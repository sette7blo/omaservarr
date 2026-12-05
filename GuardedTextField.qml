import QtQuick
import QtQuick.Controls
import Quickshell.Io
import qs.Ui

// Qt reads the clipboard's text on every clipboard change for each editable
// text input, visible or not (QQuickTextInput::q_canPasteChanged). A slow or
// oversized offer from another app then blocks the whole shell. A read-only
// input skips that read, so the field stays read-only until it has keyboard
// focus and only reads while the user is typing in it.
//
// Paste never goes through Qt's clipboard either. Ctrl+V and Shift+Insert run
// wl-paste as a process of its own, cut off after PASTE_SECONDS and
// pasteLimit bytes, so the shell only ever waits on that process.
// Middle-click (the primary selection) and the context menu would read the
// clipboard in the shell, so both are off.
TextField {
  id: field

  property int keptCursor: -1
  property int pasteLimit: 4096
  // Up and Down emit stepped(+1 / -1) instead of moving the cursor.
  property bool stepKeys: false

  readonly property int pasteSeconds: 2

  signal stepped(int direction)

  readOnly: !activeFocus
  ContextMenu.menu: null

  // Leaving read-only moves the cursor to the end; put it back where the
  // click placed it.
  onCursorPositionChanged: if (field.readOnly) field.keptCursor = field.cursorPosition
  onReadOnlyChanged: {
    if (!field.readOnly && field.keptCursor >= 0 && field.keptCursor <= field.length)
      field.cursorPosition = field.keptCursor
  }

  Keys.onPressed: function(event) {
    if (event.matches(StandardKey.Paste)) {
      event.accepted = true
      field.pasteCapped()
    } else if (field.stepKeys && (event.key === Qt.Key_Up || event.key === Qt.Key_Down)) {
      event.accepted = true
      field.stepped(event.key === Qt.Key_Up ? 1 : -1)
    }
  }

  MouseArea {
    anchors.fill: parent
    acceptedButtons: Qt.MiddleButton | Qt.RightButton
    cursorShape: Qt.IBeamCursor
  }

  function pasteCapped() {
    if (field.readOnly || pasteProc.running) return
    pasteProc.command = ["sh", "-c",
      "timeout \"$1\" wl-paste --no-newline --type text 2>/dev/null | head -c \"$2\"",
      "omaservarr-paste", String(field.pasteSeconds), String(field.pasteLimit)]
    pasteProc.running = true
  }

  // One line of text: control characters, newlines included, are dropped.
  function insertPasted(raw) {
    if (field.readOnly) return  // focus moved on while wl-paste ran
    var text = String(raw || "").replace(/[\u0000-\u001f\u007f]/g, "")
    if (text === "") return
    if (field.selectedText.length > 0) field.remove(field.selectionStart, field.selectionEnd)
    field.insert(field.cursorPosition, text)
    field.textEdited()
  }

  Process {
    id: pasteProc
    running: false
    stdout: StdioCollector { id: pasteOut; waitForEnd: true }
    onExited: function(code) { field.insertPasted(pasteOut.text) }
  }
}
