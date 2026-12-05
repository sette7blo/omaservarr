import QtQuick
import qs.Commons
import qs.Commons as Commons

// A whole-number field with a label, in place of the kit's NumberField: its
// spin box text input would paste through Qt's clipboard. Typing, Up/Down
// and paste go through GuardedTextField. A typed value in range counts at
// once; anything else snaps back into range when the field loses focus or
// Enter is pressed. (editingFinished alone would miss out-of-range text: Qt
// sends it only for text its validator accepts.)
Column {
  id: root

  property string label: ""
  property int value: 0
  property int from: 0
  property int to: 100
  property int stepSize: 1
  property color foreground: Commons.Color.foreground
  property color accent: Commons.Color.accent
  property string fontFamily: Style.font.family
  property real fieldWidth: Style.spacing.numberFieldWidth
  property alias field: input

  signal modified(int value)

  spacing: Style.spacing.md

  function commit(v) {
    var n = isNaN(v) ? root.value : Math.max(root.from, Math.min(root.to, v))
    input.text = String(n)
    if (n !== root.value) root.modified(n)
  }

  onValueChanged: if (!input.activeFocus) input.text = String(root.value)

  Text {
    textFormat: Text.PlainText
    visible: root.label !== ""
    text: root.label
    color: Qt.darker(root.foreground, 1.4)
    font.family: root.fontFamily
    font.pixelSize: Style.font.bodySmall
  }

  GuardedTextField {
    id: input
    width: root.fieldWidth
    text: String(root.value)
    horizontalAlignment: TextInput.AlignHCenter
    foreground: root.foreground
    accent: root.accent
    font.family: root.fontFamily
    pasteLimit: 12
    stepKeys: true
    validator: RegularExpressionValidator { regularExpression: /^[0-9]{0,6}$/ }
    inputMethodHints: Qt.ImhDigitsOnly
    onStepped: function(direction) { root.commit(root.value + direction * root.stepSize) }
    onTextEdited: {
      var n = parseInt(input.text, 10)
      if (!isNaN(n) && n >= root.from && n <= root.to && n !== root.value) root.modified(n)
    }
    onAccepted: root.commit(parseInt(input.text, 10))
    onActiveFocusChanged: if (!input.activeFocus) root.commit(parseInt(input.text, 10))
  }
}
