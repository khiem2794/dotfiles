import QtQuick 6.7
import qs.Commons

// Rounded group container using the variant surface color.
// To be used in side panels and settings panes to group fields or buttons.
Rectangle {
  id: root

  color: Color.mSurfaceVariant
  radius: Style.radiusM
  border.color: Style.boxBorderColor
  border.width: Style.borderS
}
