import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.Commons
import qs.Modules.MainScreen
import qs.Services.System
import qs.Services.UI
import qs.Widgets

SmartPanel {
  id: root

  preferredWidth: Math.round(400 * Style.uiScaleRatio)

  function copy(text, titleKey) {
    if (!text)
      return;
    Quickshell.execDetached(["wl-copy", text]);
    ToastService.showNotice(I18n.tr(titleKey), text, "clipboard");
  }

  panelContent: Item {
    id: content
    property real contentPreferredHeight: layout.implicitHeight + Style.marginL * 2
    property var selectedPeer: null

    NContextMenu {
      id: menu
      model: [
        {
          "label": I18n.tr("tailscale.copy-ip"),
          "action": "ip",
          "icon": "clipboard"
        },
        {
          "label": I18n.tr("tailscale.copy-fqdn"),
          "action": "fqdn",
          "icon": "world"
        }
      ]
      onTriggered: action => {
                     if (action === "ip")
                     root.copy(content.selectedPeer.ip, "tailscale.ip-copied");
                     else
                     root.copy(content.selectedPeer.fqdn, "tailscale.fqdn-copied");
                   }
    }

    ColumnLayout {
      id: layout
      anchors.fill: parent
      anchors.margins: Style.marginL
      spacing: Style.marginM

      RowLayout {
        spacing: Style.marginS

        NIcon {
          icon: "network"
          pointSize: Style.fontSizeL
          color: Color.mPrimary
        }

        NText {
          text: I18n.tr("tailscale.title")
          pointSize: Style.fontSizeL
          font.weight: Style.fontWeightBold
          Layout.fillWidth: true
        }

        NText {
          text: TailscaleService.running ? TailscaleService.ip : I18n.tr("tailscale.not-connected")
          font.family: Settings.data.ui.fontFixed
          color: ownIpArea.containsMouse ? Color.mPrimary : Color.mOnSurfaceVariant

          MouseArea {
            id: ownIpArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.copy(TailscaleService.ip, "tailscale.ip-copied")
          }
        }
      }

      ListView {
        Layout.fillWidth: true
        Layout.preferredHeight: Math.min(contentHeight, 400 * Style.uiScaleRatio)
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: TailscaleService.peers

        delegate: Rectangle {
          id: row
          required property var modelData

          width: ListView.view.width
          height: rowLayout.implicitHeight + Style.marginM * 2
          radius: Style.radiusM
          color: rowArea.containsMouse ? Qt.alpha(Color.mPrimary, 0.1) : "transparent"
          opacity: modelData.online ? 1 : 0.5

          RowLayout {
            id: rowLayout
            anchors.fill: parent
            anchors.margins: Style.marginM
            spacing: Style.marginM

            NIcon {
              icon: ({
                       "linux": "brand-debian",
                       "windows": "brand-windows",
                       "macos": "brand-apple",
                       "ios": "device-mobile",
                       "android": "device-mobile"
                     })[row.modelData.os] || "circle-check"
              color: row.modelData.online ? Color.mPrimary : Color.mOnSurfaceVariant
            }

            NText {
              text: row.modelData.name
              elide: Text.ElideRight
              Layout.fillWidth: true
            }

            NText {
              text: row.modelData.ip
              font.family: Settings.data.ui.fontFixed
              color: Color.mOnSurfaceVariant
            }
          }

          MouseArea {
            id: rowArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onClicked: mouse => {
                         if (mouse.button === Qt.RightButton) {
                           content.selectedPeer = row.modelData;
                           menu.openAtItem(row, mouse.x, mouse.y);
                         } else {
                           root.copy(row.modelData.ip, "tailscale.ip-copied");
                         }
                       }
          }
        }
      }

      NButton {
        Layout.fillWidth: true
        text: I18n.tr("tailscale.admin-console")
        icon: "external-link"
        onClicked: Qt.openUrlExternally("https://login.tailscale.com/admin")
      }
    }
  }
}
