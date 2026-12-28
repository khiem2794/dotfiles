pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons

Singleton {
  id: root

  property bool running: false
  property string ip: ""
  property var peers: []

  function refresh(text) {
    let data = {};
    try {
      data = JSON.parse(text);
    } catch (e) {
      Logger.w("Tailscale", "Cannot read status:", e);
    }
    const ipv4 = ips => (ips || []).find(a => a.startsWith("100.")) || "";

    running = data.BackendState === "Running";
    ip = running ? ipv4(data.Self?.TailscaleIPs) : "";
    peers = !running ? [] : Object.values(data.Peer || {}).map(p => {
      const fqdn = (p.DNSName || "").replace(/\.$/, "");
      return {
        // some devices (Android) report "localhost"
        "name": p.HostName && p.HostName !== "localhost" ? p.HostName : fqdn.split(".")[0],
        "fqdn": fqdn,
        "ip": ipv4(p.TailscaleIPs),
        "os": (p.OS || "").toLowerCase(),
        "online": p.Online === true
      };
    }).sort((a, b) => b.online - a.online || a.name.localeCompare(b.name));
  }

  Process {
    id: statusProcess
    command: ["tailscale", "status", "--json"]
    stdout: StdioCollector {
      onStreamFinished: root.refresh(text)
    }
  }

  Timer {
    interval: 5000
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: statusProcess.running = true
  }
}
