import QtQuick
import Quickshell
import qs.Commons
import qs.Services.System
import qs.Services.UI

Item {
  id: root

  property ShellScreen screen
  property string widgetId: ""
  property string section: ""
  property int sectionWidgetIndex: -1
  property int sectionWidgetsCount: 0

  readonly property real size: Style.getCapsuleHeightForScreen(screen?.name)

  implicitWidth: size
  implicitHeight: size

  Rectangle {
    anchors.centerIn: parent
    width: root.size
    height: root.size
    radius: Style.radiusL
    color: mouseArea.containsMouse ? Color.mHover : Style.capsuleColor

    Grid {
      anchors.centerIn: parent
      columns: 3
      spacing: 2

      Repeater {
        model: 9

        Rectangle {
          required property int index
          // the lit "T" of the Tailscale logo
          readonly property bool lit: TailscaleService.running && [3, 4, 5, 7].includes(index)

          width: 3
          height: 3
          radius: 1.5
          color: lit ? Color.mPrimary : Color.mOnSurface
          opacity: lit ? 1 : 0.38
        }
      }
    }
  }

  MouseArea {
    id: mouseArea
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: PanelService.getPanel("tailscalePanel", root.screen)?.toggle(root)
  }
}
