import QtQuick
import QtQuick.Shapes
import qs.Commons
import qs.Commons as Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "dealenx.logo"

  // The Omarchy wordmark, the same vector the boot splash draws
  // ($OMARCHY_PATH/default/splash/ui/Logo.qml), in 1215x285 units.
  readonly property string wordmarkPath: "M720 120h-15v15h-14.998v14.999l-60.002.001v15.002l90-.002v.002h.002l-.002 89.998h-15v15h-13v15h-17v-89.998h-45v90l-45-.002v-89.998h-14.998v-30h14.998v-15.002h-14.998v-30.001h14.998v-75h15v-14.997h15v-15.002h105.002zm-90-.001h45v-74.997h-45z M105 30.002h15v14.997h15v180.001h-15v15h-15v15.002h-75v-15.002h-15v-15h-15v-180.001h15v-14.997h15v-15.002h75zm-60 194.998h45v-179.998h-45z M300 15h60v15h15v14.999h15v180.001h-15v15h-15v15h-15l-.004-209.998h-44.994v-.002h-.002v210.002h-45v-210h-44.998v179.997h-.002v30.003h-15v-15.002h-15v-15h-14.998v-180.001h14.998v-14.999h15v-15h60v-15h45z M555 225h-15v15h-15v15h-15v-105.001l-44.998.001v105.002h-45.002v-105.002h-15v-30.001h15v-75h15.002v-14.997h15v-15.002h105zm-89.998-105.001h44.998v-74.997h-44.998z M885 75h-15v15h-15v15h-15v-59.998h-45v179.998h45v-59.998h15v14.997h15v15.001h15v30h-15v15h-15v15.002l-105-.002v-210.001h14.998v-14.997h15.002v-15.002h105z M960 119.999h45v-104.999h15v15h15v14.999h15v75.001h15v15h-15v90h-15v15h-15v15h-15v-105h-45v105.002l-45-.002v-105h-30v-15h15v-15.001h15v-75h15v-14.997h15v-15.002h15z M1125 119.999h45v-104.999h15v15h15v15h15v180h-15v15h-15v15.002l-75-.002v-15h-15v-15h-15v-45.001h15v-14.997-.002h30v60h45v-75h-90v-105.001h15v-14.997h15v-15.002h15z"

  // The wordmark is a 15-unit pixel grid (1215 = 81 px, 285 = 19 px), so half
  // the 38px bar draws it at exactly one screen pixel per grid pixel.
  readonly property real markHeight: Math.round(root.barSize / 2)
  readonly property real markWidth: Math.round(root.markHeight * 1215 / 285)
  readonly property bool hovered: mouseArea.containsMouse

  // What the bar's own widget button does on a press: the mark gives 10% and
  // comes back over 160ms, so this widget answers a click exactly like the
  // stock bar icons do. The bar hands a forwarded press in as heldButtons, and
  // clears it on release, so a press the widget never saw still reads.
  property int heldButtons: Qt.NoButton
  property int pressFeedbackButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
  readonly property bool held:
    ((heldButtons | mouseArea.pressedButtons) & pressFeedbackButtons) !== 0

  // A click is shorter than any easing worth watching, so releasing on the
  // pointer's schedule would cut the give in half and read as a jerk. `give`
  // stays on until the pointer is up and the way in has had its 200ms; after
  // that, a long hold leaves at once.
  readonly property int giveDuration: 200
  property bool give: false
  property double giveStarted: 0
  onHeldChanged: {
    if (held) {
      give = true
      giveStarted = Date.now()
      giveRelease.stop()
    } else if (give) {
      var left = root.giveDuration - (Date.now() - root.giveStarted)
      if (left <= 0) { give = false; return }
      giveRelease.interval = left
      giveRelease.start()
    }
  }

  Commons.Translations { id: strings; directory: Qt.resolvedUrl("i18n") }

  visible: !root.vertical
  implicitWidth: visible ? markWidth + Style.space(14) : 0
  implicitHeight: root.barSize

  // The bar's own slot area takes the left button and forwards it here; it
  // only does so for a widget that has this function.
  function triggerPress(button) {
    if (!root.bar) return
    if (button === Qt.RightButton) root.bar.run("xdg-terminal-exec")
    else openMenu()
  }

  // summon, not toggle: the menu tracks its own open state, and a toggle after
  // the menu closed itself (escape, a picked entry) only hides it again, so a
  // click would silently do nothing. Summon always shows it.
  function openMenu() {
    if (root.bar) root.bar.run("omarchy-shell shell summon omarchy.menu '{\"menu\":\"root\"}'")
  }

  Item {
    anchors.centerIn: parent
    width: root.markWidth
    height: root.markHeight
    // The bar's own icons give 10% on a press; the wordmark is wide, so that
    // much reads as a wobble. 6% is the same gesture, slight. The scale sits on
    // the mark alone, never on the slot, so the hit area and the bar's layout
    // hold still under the pointer.
    property real pressScale: root.give ? 0.94 : 1
    scale: pressScale
    // Hover brightens the mark; the stock icons take the bar's own foreground
    // and have no such state to match.
    opacity: root.hovered || root.held ? 1 : 0.85

    // InOutSine has no corner at either end, so the give starts and settles
    // without the snap a plain ease-out has. The way back is longer than the
    // way in, as motion in the shell is.
    Behavior on pressScale {
      NumberAnimation {
        duration: Style.duration(root.give ? root.giveDuration : 300)
        easing.type: Easing.InOutSine
      }
    }
    Behavior on opacity {
      NumberAnimation {
        duration: Style.duration(root.give ? root.giveDuration : 300)
        easing.type: Easing.InOutSine
      }
    }

    Shape {
      anchors.fill: parent

      ShapePath {
        fillColor: root.bar ? root.bar.barForeground : Commons.Color.foreground
        strokeColor: "transparent"
        fillRule: ShapePath.OddEvenFill
        scale: Qt.size(root.markWidth / 1215, root.markHeight / 285)
        PathSvg { path: root.wordmarkPath }
      }
    }
  }

  Timer {
    id: giveRelease
    onTriggered: if (!root.held) root.give = false
  }

  // The slot area takes the left button; other buttons fall through to this
  // area. A right press opens a terminal.
  MouseArea {
    id: mouseArea
    anchors.fill: parent
    hoverEnabled: true
    acceptedButtons: Qt.RightButton
    cursorShape: Qt.PointingHandCursor

    onEntered: if (root.bar) root.bar.showTooltip(root, strings.t("tooltip"))
    onExited: if (root.bar) root.bar.hideTooltip(root)
    onPressed: if (root.bar) root.bar.run("xdg-terminal-exec")
  }
}
