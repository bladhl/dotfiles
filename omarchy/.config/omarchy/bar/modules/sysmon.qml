import QtQuick
import Quickshell.Io
import qs.Commons
import qs.Ui

// CPU usage, CPU temperature and memory, read straight from /proc and sysfs
// every 2s. Ported from the Waybar cpu, custom/cputemp and memory modules,
// keeping their color tiers. Left click opens btop.
BarWidget {
  id: root

  property int cpuPercent: 0
  property int tempC: -1
  property int memPercent: 0
  property real memUsedGiB: 0
  property real memTotalGiB: 0
  // Zero start makes the first reading the average since boot, like top.
  property var prevCpu: ({ total: 0, idle: 0 })
  property string tempPath: ""
  property var themePalette: ({})

  readonly property real fontSize: Number(setting("fontSize", Style.font.body))
  readonly property real margin: Style.spaceReal(7.5)

  // Tier colors, coolest to hottest; the hottest tier is also bold.
  readonly property var tierColors: [
    themeColor("blue", 4, Color.accent),
    themeColor("green", 2, Color.foreground),
    themeColor("yellow", 3, Color.foreground),
    themeColor("red", 1, Color.urgent)
  ]
  readonly property var tempTierNames: ["cold", "optimal", "warning", "critical"]
  readonly property var tempTierGlyphs: ["", "", "", ""]

  readonly property int cpuTier: tier(cpuPercent, 7, 20, 30)
  readonly property int tempTier: tier(tempC, 38, 48, 60)
  readonly property int memTier: tier(memPercent, 20, 40, 60)

  implicitWidth: row.implicitWidth + margin * 2
  implicitHeight: barSize

  function tier(value, t1, t2, t3) {
    return value >= t3 ? 3 : (value >= t2 ? 2 : (value >= t1 ? 1 : 0))
  }

  // Quattro themes name their palette slots (red, green, ...); older themes
  // use the ANSI index (color1, color2, ...).
  function themeColor(name, index, fallback) {
    return themePalette[name] || themePalette["color" + index] || fallback
  }

  function parsePalette(raw) {
    var parsed = {}
    var re = /^\s*([A-Za-z0-9_-]+)\s*=\s*["']?(#[0-9A-Fa-f]{6})/gm
    var match
    while ((match = re.exec(raw)) !== null) parsed[match[1]] = match[2]
    return parsed
  }

  function updateCpu(raw) {
    // Aggregate line: cpu user nice system idle iowait irq softirq steal guest...
    // guest time is already counted in user, so only the first 8 fields add up.
    var fields = String(raw).split("\n")[0].trim().split(/\s+/).slice(1, 9).map(Number)
    var total = fields.reduce(function(sum, value) { return sum + value }, 0)
    var idle = fields[3] + fields[4]
    if (total > prevCpu.total)
      cpuPercent = Math.round((1 - (idle - prevCpu.idle) / (total - prevCpu.total)) * 100)
    prevCpu = { total: total, idle: idle }
  }

  function meminfoKb(raw, key) {
    var match = new RegExp("^" + key + ":\\s+(\\d+)", "m").exec(raw)
    return match ? Number(match[1]) : 0
  }

  function updateMem(raw) {
    var total = meminfoKb(raw, "MemTotal")
    if (total <= 0) return
    var used = total - meminfoKb(raw, "MemAvailable")
    memPercent = Math.round(used / total * 100)
    memUsedGiB = used / 1048576
    memTotalGiB = total / 1048576
  }

  // The bar's module slot routes left clicks here.
  function triggerPress(button) {
    if (!root.bar) return
    for (var i = 0; i < row.children.length; i++) root.bar.hideTooltip(row.children[i])
    root.bar.run("omarchy-launch-or-focus-tui btop")
  }

  FileView {
    id: statFile
    path: "/proc/stat"
    onLoaded: root.updateCpu(text())
  }

  FileView {
    id: memFile
    path: "/proc/meminfo"
    onLoaded: root.updateMem(text())
  }

  FileView {
    id: tempFile
    path: root.tempPath
    onLoaded: root.tempC = Math.round(Number(text()) / 1000)
  }

  // hwmonN is renumbered across boots and QML cannot glob, so resolve the
  // k10temp sensor once at load.
  Process {
    running: true
    command: ["sh", "-c", "set -- /sys/bus/pci/drivers/k10temp/*/hwmon/hwmon*/temp1_input; [ -r \"$1\" ] && printf %s \"$1\""]
    stdout: StdioCollector {
      onStreamFinished: root.tempPath = text.trim()
    }
  }

  // Commons.Color only exposes foreground/background/accent/urgent/muted, so
  // the palette slots come from the active theme's colors.toml. A theme switch
  // swaps that directory in, then reassigns Color.shellValues: re-read on that.
  FileView {
    id: paletteFile
    path: Color.currentThemePath + "/colors.toml"
    printErrors: false
    onLoaded: root.themePalette = root.parsePalette(text())
  }

  Connections {
    target: Color
    function onShellValuesChanged() { paletteFile.reload() }
  }

  Timer {
    interval: 2000
    running: true
    repeat: true
    onTriggered: {
      statFile.reload()
      memFile.reload()
      if (root.tempPath) tempFile.reload()
    }
  }

  component Segment: Text {
    id: segment

    property string tooltipText: ""
    readonly property bool tooltipHovered: hover.containsMouse

    height: root.barSize
    verticalAlignment: Text.AlignVCenter
    textFormat: Text.PlainText
    font.family: root.bar ? root.bar.fontFamily : Style.font.family
    font.pixelSize: root.fontSize
    renderType: Text.NativeRendering

    Behavior on color {
      ColorAnimation { duration: 160 }
    }

    MouseArea {
      id: hover
      anchors.fill: parent
      acceptedButtons: Qt.NoButton
      hoverEnabled: true
      onEntered: if (root.bar) root.bar.showTooltip(segment, segment.tooltipText)
      onExited: if (root.bar) root.bar.hideTooltip(segment)
    }
  }

  Row {
    id: row
    anchors.centerIn: parent
    spacing: root.margin

    Segment {
      text: " " + root.cpuPercent + "%"
      color: root.tierColors[root.cpuTier]
      font.bold: root.cpuTier === 3
      tooltipText: "CPU: " + root.cpuPercent + "%"
    }

    Segment {
      visible: root.tempC >= 0
      text: root.tempTierGlyphs[root.tempTier] + root.tempC + "°C"
      color: root.tierColors[root.tempTier]
      font.bold: root.tempTier === 3
      tooltipText: "CPU: " + root.tempC + "°C — " + root.tempTierNames[root.tempTier]
    }

    Segment {
      text: " " + root.memPercent + "%"
      color: root.tierColors[root.memTier]
      font.bold: root.memTier === 3
      tooltipText: root.memUsedGiB.toFixed(1) + "G / " + root.memTotalGiB.toFixed(1) + "G"
    }
  }
}
