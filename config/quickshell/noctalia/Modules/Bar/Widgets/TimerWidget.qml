// Not Timer.qml: that name would shadow QtQuick's Timer for the other widgets
import QtQuick
import Quickshell
import qs.Commons
import qs.Modules.Bar.Extras
import qs.Services.System
import qs.Services.UI
import qs.Widgets

Item {
  id: root

  property ShellScreen screen
  property string widgetId: ""
  property string section: ""
  property int sectionWidgetIndex: -1
  property int sectionWidgetsCount: 0

  readonly property bool stopwatch: TimerService.timerStopwatchMode
  readonly property int seconds: stopwatch ? TimerService.timerElapsedSeconds : TimerService.timerRemainingSeconds
  readonly property bool active: TimerService.timerRunning || TimerService.timerSoundPlaying || seconds > 0

  implicitWidth: pill.width
  implicitHeight: pill.height

  function formatTime(total) {
    const pad = n => n.toString().padStart(2, "0");
    const hours = Math.floor(total / 3600);
    return (hours > 0 ? pad(hours) + ":" : "") + pad(Math.floor(total / 60) % 60) + ":" + pad(total % 60);
  }

  NPopupContextMenu {
    id: contextMenu

    model: root.active ? [
      {
        "label": I18n.tr(TimerService.timerRunning ? "timer.pause" : "timer.resume"),
        "action": "toggle",
        "icon": TimerService.timerRunning ? "media-pause" : "media-play"
      },
      {
        "label": I18n.tr("timer.reset"),
        "action": "reset",
        "icon": "refresh"
      }
    ] : []

    onTriggered: action => {
                   contextMenu.close();
                   PanelService.closeContextMenu(screen);

                   if (action === "reset")
                   TimerService.timerReset();
                   else if (TimerService.timerRunning)
                   TimerService.timerPause();
                   else
                   TimerService.timerStart();
                 }
  }

  BarPill {
    id: pill

    screen: root.screen
    oppositeDirection: BarService.getPillDirection(root)
    icon: TimerService.timerSoundPlaying ? "bell-ringing" : (root.stopwatch ? "stopwatch" : "hourglass")
    text: root.active ? root.formatTime(root.seconds) : ""
    tooltipText: I18n.tr("timer.title")
    forceOpen: root.active
    forceClose: !root.active
    onClicked: PanelService.getPanel("timerPanel", root.screen)?.toggle(pill)
    onRightClicked: {
      if (root.active)
        PanelService.showContextMenu(contextMenu, pill, root.screen);
    }
  }
}
