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

  // The bar sets this on the widget it forwards a press to, and clears it on
  // release, so the press reads without owning the pointer.
  property int heldButtons: Qt.NoButton
  readonly property bool pressed: heldButtons !== Qt.NoButton || mouseArea.pressed

  // A click is usually shorter than the dip, so the mark would spring back
  // mid-shrink and read as a flick. dip stays on until the press is gone and
  // the dip has had its full 180ms; a longer hold springs back at once.
  readonly property int dipDuration: 180
  property bool dip: false
  property double dipStarted: 0

  onPressedChanged: {
    if (pressed) {
      dip = true
      dipStarted = Date.now()
      dipRelease.stop()
    } else {
      var left = root.dipDuration - (Date.now() - root.dipStarted)
      if (left <= 0) { dip = false; return }
      dipRelease.interval = left
      dipRelease.start()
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

  function openMenu() {
    if (root.bar) root.bar.run("omarchy-shell shell toggle omarchy.menu '{\"menu\":\"root\"}'")
  }

  Shape {
    anchors.centerIn: parent
    width: root.markWidth
    height: root.markHeight
    // A press gives 4% of its size; the release springs a little past full and
    // settles, so the mark answers the click instead of just snapping back.
    scale: root.dip ? 0.96 : 1
    opacity: root.dip ? 0.6 : (root.hovered ? 1 : 0.85)

    Behavior on opacity {
      NumberAnimation {
        duration: Style.duration(root.dip ? root.dipDuration : 260)
        easing.type: root.dip ? Easing.InOutSine : Easing.OutCubic
      }
    }
    Behavior on scale {
      // OutBack only on the way back: the dip itself stays a plain give.
      NumberAnimation {
        duration: Style.duration(root.dip ? root.dipDuration : 320)
        easing.type: root.dip ? Easing.InOutSine : Easing.OutBack
        easing.overshoot: 1.6
      }
    }

    ShapePath {
      fillColor: root.bar ? root.bar.barForeground : Commons.Color.foreground
      strokeColor: "transparent"
      fillRule: ShapePath.OddEvenFill
      scale: Qt.size(root.markWidth / 1215, root.markHeight / 285)
      PathSvg { path: root.wordmarkPath }
    }
  }

  Timer {
    id: dipRelease
    onTriggered: if (!root.pressed) root.dip = false
  }

  // The slot area takes the left button; a right press falls through to this
  // area, which opens a terminal.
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
