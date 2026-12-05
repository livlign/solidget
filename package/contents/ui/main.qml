import QtQuick
import QtQuick.Window
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.plasma5support as P5Support
import org.kde.kirigami as Kirigami
import org.kde.ksvg as KSvg
import org.kde.ksysguard.sensors as Sensors
import "../code/layout.js" as Bento
import "../code/format.js" as Fmt
import "../code/palette.js" as Palette
import "../code/shell.js" as Shell
import "../code/petcare.js" as PetCare

PlasmoidItem {
    id: root

    // ---- Tile catalogue -------------------------------------------------

    readonly property var allTiles: ["clock", "specs", "cpu", "gpu", "memory", "temps", "network",
                                     "cores", "processes", "power", "disk", "battery",
                                     "pet", "photo", "media", "calendar", "quote", "note", "worldclock", "focus", "uptime",
                                     "bluetooth", "health"]
    readonly property var tileInfo: ({
        clock:     { name: i18n("Clock & date"),  icon: "clock" },
        specs:     { name: i18n("PC specs"),      icon: "computer" },
        cpu:       { name: i18n("CPU"),           icon: "cpu" },
        gpu:       { name: i18n("GPU"),           icon: "show-gpu-effects" },
        memory:    { name: i18n("Memory"),        icon: "memory" },
        temps:     { name: i18n("Temperatures"),  icon: "temperature-normal" },
        network:   { name: i18n("Network"),       icon: "network-wired" },
        cores:     { name: i18n("Core heatmap"),  icon: "view-grid" },
        processes: { name: i18n("Top apps"),      icon: "view-process-system" },
        power:     { name: i18n("Power & fans"),  icon: "flash" },
        disk:      { name: i18n("Storage"),       icon: "drive-harddisk" },
        battery:   { name: i18n("Battery"),       icon: "battery-080" },
        pet:       { name: i18n("Desk pet"),      icon: "face-smile" },
        photo:     { name: i18n("Photo of the day"), icon: "image-x-generic" },
        media:     { name: i18n("Now playing"),   icon: "media-playback-start" },
        calendar:  { name: i18n("Calendar & day"), icon: "view-calendar" },
        quote:     { name: i18n("Quote of the day"), icon: "format-text-blockquote" },
        note:      { name: i18n("Sticky note"),   icon: "knotes" },
        worldclock:{ name: i18n("World clocks"),  icon: "preferences-system-time" },
        focus:     { name: i18n("Focus timer"),   icon: "chronometer" },
        uptime:    { name: i18n("Uptime"),        icon: "clock" },
        bluetooth: { name: i18n("Bluetooth"),     icon: "preferences-system-bluetooth" },
        health:    { name: i18n("System health"), icon: "security-high" }
    })

    readonly property var presetIds: ["essentials", "daily", "everything", "showcase", "performance", "everyday", "minimal"]
    readonly property var presets: ({
        essentials:  { name: i18n("Essentials"),  hint: i18n("Clock, your build and the vitals"),
                       tiles: ["clock", "specs", "cpu", "gpu", "memory", "temps", "network"],
                       portrait: ["clock", "specs", "cpu", "gpu", "temps", "memory", "network"] },
        daily:       { name: i18n("Daily"),       hint: i18n("Photo, calendar, music, pet and your day"),
                       tiles: ["clock", "photo", "calendar", "media", "pet", "uptime", "worldclock", "quote", "focus", "note"],
                       portrait: ["clock", "photo", "media", "calendar", "pet", "uptime", "worldclock", "quote", "focus", "note"] },
        everything:  { name: i18n("Everything"),  hint: i18n("Every tile your PC supports — great full screen"),
                       tiles: ["clock", "photo", "specs", "cpu", "gpu", "pet", "cores", "processes", "memory", "temps", "network", "media", "calendar", "power", "disk", "battery", "health", "bluetooth", "uptime", "worldclock", "focus", "quote", "note"],
                       portrait: ["clock", "photo", "specs", "cpu", "gpu", "temps", "memory", "pet", "cores", "network", "media", "calendar", "processes", "power", "disk", "battery", "health", "bluetooth", "uptime", "worldclock", "focus", "quote", "note"] },
        showcase:    { name: i18n("Showcase"),    hint: i18n("Your build front and center"),
                       tiles: ["specs", "cpu", "gpu", "temps", "power"] },
        performance: { name: i18n("Performance"), hint: i18n("For gaming and heavy work"),
                       tiles: ["cpu", "gpu", "cores", "temps", "power", "processes"],
                       portrait: ["cpu", "gpu", "temps", "power", "cores", "processes"] },
        everyday:    { name: i18n("Everyday"),    hint: i18n("Calm essentials for daily use"),
                       tiles: ["clock", "cpu", "memory", "network", "disk", "battery"] },
        minimal:     { name: i18n("Minimal"),     hint: i18n("Just the vitals"),
                       tiles: ["cpu", "memory", "battery"] }
    })

    readonly property var densities: ["auto", "compact", "comfortable", "large", "huge"]

    // ---- Persisted layout ----------------------------------------------

    function splitList(s) {
        return (s || "").split(",").map(function (x) { return x.trim(); }).filter(function (x) { return x !== ""; });
    }

    readonly property var savedOrder: splitList(Plasmoid.configuration.tileOrder).filter(function (id) { return allTiles.indexOf(id) >= 0; })
    // Tiles added in newer versions go to the end and start hidden.
    readonly property var order: savedOrder.concat(allTiles.filter(function (id) { return savedOrder.indexOf(id) < 0; }))
    readonly property var hidden: splitList(Plasmoid.configuration.hiddenTiles)
        .concat(allTiles.filter(function (id) { return savedOrder.indexOf(id) < 0; }))
    // The preset last picked; `customized` means the user has changed it
    // since (Reset layout goes back to it).
    readonly property string currentPreset: presets[Plasmoid.configuration.preset] ? Plasmoid.configuration.preset : "essentials"
    readonly property bool customized: Plasmoid.configuration.customized
    readonly property string density: Plasmoid.configuration.density || "auto"
    // "id:WxH" = exact size from the resize handle; "id:N" = span index (older configs).
    readonly property var spans: {
        var m = {};
        splitList(Plasmoid.configuration.tileSpans).forEach(function (pair) {
            var kv = pair.split(":");
            if (kv.length !== 2) return;
            var wh = /^(\d+)x(\d+)$/.exec(kv[1]);
            m[kv[0]] = wh ? { w: parseInt(wh[1]), h: parseInt(wh[2]) } : parseInt(kv[1]);
        });
        return m;
    }

    // Hand-edited layout: exact cell positions, "id:x,y,w,h;..." in config.
    // Empty means the automatic (packed) layout.
    readonly property var manualRects: {
        var raw = Plasmoid.configuration.tileRects || "";
        if (!raw) return null;
        var m = {};
        raw.split(";").forEach(function (pair) {
            var kv = pair.split(":");
            if (kv.length !== 2) return;
            var n = kv[1].split(",").map(function (v) { return parseInt(v); });
            if (n.length === 4 && n.every(function (v) { return !isNaN(v); }))
                m[kv[0]] = { x: n[0], y: n[1], w: n[2], h: n[3] };
        });
        return Object.keys(m).length ? m : null;
    }
    // Live preview while dragging/resizing in edit mode; null otherwise.
    property var dragRects: null
    readonly property var layoutRects: dragRects || manualRects
    readonly property var layoutOrder: order
    readonly property var layoutSpans: spans
    // As a string first: QML only signals a string when it really changes, so
    // the layout isn't recomputed every time a sensor ticks.
    readonly property string visibleKey: layoutOrder.filter(function (id) { return hidden.indexOf(id) < 0 && isAvailable(id); }).join(",")
    readonly property var visibleTiles: visibleKey ? visibleKey.split(",") : []

    function isAvailable(id) {
        switch (id) {
        case "gpu":     return !!(specs.gpus && specs.gpus.length > 0) || gpuVramTotal.value > 0;
        case "battery": return !!batteryState.present;
        case "bluetooth": return !!specs.bluetooth;
        case "temps":   return cpuTempValue > 0 || gpuTemp.value > 0;
        case "power":   return gpuWatts > 0 || !!batteryState.present || !!(specs.sensors && (specs.sensors.fans.length > 0 || specs.sensors.gpuPowerFile));
        default:        return true;
        }
    }

    // ---- Orientation ---------------------------------------------------------
    // "auto" decides from the widget's shape; presets have a tile order per
    // orientation and some tiles get portrait-friendly shapes (layout.js).
    readonly property string orientationSetting: Plasmoid.configuration.orientation || "auto"
    property real boardAspect: 1    // width / height, reported by the board
    // The size unit of a one-cell tile, reported by the board: titles and
    // main numbers size from it, so they match from tile to tile.
    property real boardUnit: 0
    readonly property bool isPortrait: orientationSetting === "portrait"
        || (orientationSetting === "auto" && boardAspect < 1)
    onIsPortraitChanged: if (!customized) Qt.callLater(applyPreset, currentPreset)

    function spanChoices(id) {
        return Bento.spansFor(id, boardRef ? boardRef.plan.cols : 4, isPortrait);
    }

    function applyPreset(id) {
        var tiles = (isPortrait && presets[id].portrait) || presets[id].tiles;
        var rest = allTiles.filter(function (t) { return tiles.indexOf(t) < 0; });
        Plasmoid.configuration.tileOrder = tiles.concat(rest).join(",");
        Plasmoid.configuration.hiddenTiles = rest.join(",");
        Plasmoid.configuration.tileSpans = "";
        Plasmoid.configuration.tileRects = "";
        Plasmoid.configuration.preset = id;
        Plasmoid.configuration.customized = false;
    }

    function persistOrder(o) {
        Plasmoid.configuration.tileOrder = o.join(",");
        // Freeze the effective hidden set too, so "new tile" defaults don't linger.
        Plasmoid.configuration.hiddenTiles = hidden.filter(function (t, i, a) { return a.indexOf(t) === i; }).join(",");
        Plasmoid.configuration.customized = true;
    }

    function setTileShown(id, shown) {
        var h = hidden.filter(function (t) { return t !== id; });
        if (!shown) h.push(id);
        Plasmoid.configuration.tileOrder = order.join(",");
        Plasmoid.configuration.hiddenTiles = h.filter(function (t, i, a) { return a.indexOf(t) === i; }).join(",");
        Plasmoid.configuration.customized = true;
    }

    function moveTile(id, delta) {
        var o = order.slice();
        var i = o.indexOf(id);
        var j = i + delta;
        if (i < 0 || j < 0 || j >= o.length) return;
        o.splice(i, 1);
        o.splice(j, 0, id);
        persistOrder(o);
    }

    function setRects(m) {
        Plasmoid.configuration.tileRects = Object.keys(m).map(function (k) {
            var r = m[k];
            return k + ":" + [r.x, r.y, r.w, r.h].join(",");
        }).join(";");
        Plasmoid.configuration.customized = true;
    }

    // Size from the Settings list or a tile's "default size" button.
    // value: null for the tile's default size, a span index, or { w, h }.
    // Goes through the board so the layout switches to fixed positions and
    // only this tile changes.
    property var boardRef: null
    function setTileSpan(id, value) {
        if (boardRef) boardRef.setTileSize(id, value);
    }

    // Back to the last preset: its tiles, its order, automatic sizes.
    function resetLayout() {
        applyPreset(currentPreset);
    }

    function setDensity(d) {
        Plasmoid.configuration.density = d;
    }

    // ---- Placement -------------------------------------------------------
    // On the desktop, each widget sits in an ItemContainer managed by the
    // containment's AppletsLayout (the thing the resize handles talk to).
    // Resizing that container is how "fill the screen" works.

    readonly property var placements: [
        { id: "full",   name: i18n("Full screen"),  r: [0, 0, 1, 1] },
        { id: "left",   name: i18n("Left half"),    r: [0, 0, 0.5, 1] },
        { id: "right",  name: i18n("Right half"),   r: [0.5, 0, 0.5, 1] },
        { id: "top",    name: i18n("Top half"),     r: [0, 0, 1, 0.5] },
        { id: "bottom", name: i18n("Bottom half"),  r: [0, 0.5, 1, 0.5] },
        { id: "tl",     name: i18n("Top left"),     r: [0, 0, 0.5, 0.5] },
        { id: "tr",     name: i18n("Top right"),    r: [0.5, 0, 0.5, 0.5] },
        { id: "bl",     name: i18n("Bottom left"),  r: [0, 0.5, 0.5, 0.5] },
        { id: "br",     name: i18n("Bottom right"), r: [0.5, 0.5, 0.5, 0.5] },
        { id: "lthird", name: i18n("Left sidebar"), r: [0, 0, 1 / 3, 1] },
        { id: "rthird", name: i18n("Right sidebar"), r: [2 / 3, 0, 1 / 3, 1] },
        { id: "corner", name: i18n("Corner card"),  r: [0.72, 0, 0.28, 0.62] }
    ]

    function appletContainer() {
        for (var p = root.parent; p; p = p.parent) {
            if (p.layout && typeof p.layout.positionItem === "function")
                return p;
        }
        return null;
    }
    function canPlace() { return appletContainer() !== null; }

    function place(r) {
        var c = appletContainer();
        if (!c) {
            console.warn("Solidget: not on a desktop, can't place");
            return;
        }
        var L = c.layout;
        var m = Kirigami.Units.gridUnit;
        // The real screen, not just the desktop's layout area: that can be a
        // little bigger (after display scaling or rotation changes), which
        // put the bottom of the widget past the edge of the screen.
        var W = Math.min(L.width, Screen.width || L.width) - 2 * m;
        var H = Math.min(L.height, Screen.height || L.height) - 2 * m;
        var x = m + r[0] * W + (r[0] > 0 ? m / 2 : 0);
        var y = m + r[1] * H + (r[1] > 0 ? m / 2 : 0);
        var w = r[2] * W - (r[0] > 0 ? m / 2 : 0) - (r[0] + r[2] < 0.999 ? m / 2 : 0);
        var h = r[3] * H - (r[1] > 0 ? m / 2 : 0) - (r[1] + r[3] < 0.999 ? m / 2 : 0);
        c.x = Math.round(x);
        c.y = Math.round(y);
        c.width = Math.round(w);
        c.height = Math.round(h);
        L.positionItem(c);
        if (typeof L.save === "function")
            L.save();
    }

    function handlePlaceRequest() {
        var req = Plasmoid.configuration.placeRequest;
        if (!req) return;
        var match = placements.filter(function (p) { return p.id === req; })[0];
        Plasmoid.configuration.placeRequest = "";
        if (match) Qt.callLater(place, match.r);
        else console.warn("Solidget: unknown placement", req);
    }
    Connections {
        target: Plasmoid.configuration
        function onPlaceRequestChanged() { root.handlePlaceRequest(); }
    }

    // A widget that reaches past the edge of its screen (sized under another
    // scale, or the layout area is bigger than the screen) is trimmed back,
    // keeping the same margin as the other sides. Checked after loading and
    // whenever the screen changes size.
    function fitToScreen() {
        var c = appletContainer();
        if (!c || !(Screen.width > 0 && Screen.height > 0)) return;
        // The same margin as on the top and left (within reason), so it looks even.
        var m = Kirigami.Units.gridUnit;
        var mr = c.x > 0 ? Math.min(c.x, m * 3) : m, mb = c.y > 0 ? Math.min(c.y, m * 3) : m;
        var maxW = Screen.width - mr - c.x, maxH = Screen.height - mb - c.y;
        if (c.width <= maxW + 1 && c.height <= maxH + 1) return;
        c.width = Math.max(Kirigami.Units.gridUnit * 10, Math.min(c.width, maxW));
        c.height = Math.max(Kirigami.Units.gridUnit * 8, Math.min(c.height, maxH));
        c.layout.positionItem(c);
        if (typeof c.layout.save === "function") c.layout.save();
    }
    readonly property real screenSize: Screen.width * 10000 + Screen.height
    onScreenSizeChanged: fitTimer.restart()
    Timer { id: fitTimer; interval: 2500; running: true; onTriggered: root.fitToScreen() }
    Component.onCompleted: {
        // Plasma's own "Configure…" (right-click menu, edit-mode wrench) opens
        // our Settings panel, so the menu has one Configure entry, not two.
        Plasmoid.setInternalAction("configure", configureAction);
        Qt.callLater(handlePlaceRequest);
        wakePet();
    }

    // ---- Live sensors (ksystemstats) -------------------------------------

    Sensors.Sensor { id: cpuUsageS;     sensorId: "cpu/all/usage";               updateRateLimit: root.tickMs }
    Sensors.Sensor { id: cpuFreqS;      sensorId: "cpu/all/averageFrequency";    updateRateLimit: 2000 }
    Sensors.Sensor { id: cpuTempAvgS;   sensorId: "cpu/all/averageTemperature";  updateRateLimit: 2000 }
    Sensors.Sensor { id: cpuTempMaxS;   sensorId: "cpu/all/maximumTemperature";  updateRateLimit: 2000 }
    Sensors.Sensor { id: gpuUsageS;     sensorId: "gpu/all/usage";               updateRateLimit: root.tickMs }
    Sensors.Sensor { id: gpuVramUsedS;  sensorId: "gpu/all/usedVram";            updateRateLimit: 2000 }
    Sensors.Sensor { id: gpuVramTotalS; sensorId: "gpu/all/totalVram";           updateRateLimit: 10000 }
    // Laptops can have two GPUs; read both and show the hotter one and the
    // total power. gpuIds comes from specs.py (what ksystemstats offers).
    readonly property var gpuIds: specs.sensors && specs.sensors.gpuIds && specs.sensors.gpuIds.length ? specs.sensors.gpuIds : ["gpu0"]
    Sensors.Sensor { id: gpuTempS;      sensorId: "gpu/" + root.gpuIds[0] + "/temperature"; updateRateLimit: 2000 }
    Sensors.Sensor { id: gpuPowerS;     sensorId: "gpu/" + root.gpuIds[0] + "/power";       updateRateLimit: root.tickMs }
    Sensors.Sensor { id: gpuTemp2S;     sensorId: root.gpuIds.length > 1 ? "gpu/" + root.gpuIds[1] + "/temperature" : ""; updateRateLimit: 2000 }
    Sensors.Sensor { id: gpuPower2S;    sensorId: root.gpuIds.length > 1 ? "gpu/" + root.gpuIds[1] + "/power" : "";       updateRateLimit: root.tickMs }
    Sensors.Sensor { id: memUsedS;      sensorId: "memory/physical/used";        updateRateLimit: 2000 }
    Sensors.Sensor { id: memTotalS;     sensorId: "memory/physical/total";       updateRateLimit: 10000 }
    Sensors.Sensor { id: swapUsedS;     sensorId: "memory/swap/used";            updateRateLimit: 5000 }
    Sensors.Sensor { id: swapTotalS;    sensorId: "memory/swap/total";           updateRateLimit: 10000 }
    Sensors.Sensor { id: memCacheS;     sensorId: "memory/physical/cache";       updateRateLimit: 5000 }
    Sensors.Sensor { id: netDownS;      sensorId: "network/all/download";        updateRateLimit: root.tickMs }
    Sensors.Sensor { id: netUpS;        sensorId: "network/all/upload";          updateRateLimit: root.tickMs }
    Sensors.Sensor { id: netNameS;      sensorId: specs.sensors && specs.sensors.netIface ? "network/" + specs.sensors.netIface + "/network" : "";     updateRateLimit: 30000 }
    // Wi-Fi only: 0-100 %, from NetworkManager.
    Sensors.Sensor { id: netSignalS;    sensorId: root.onWifi ? "network/" + specs.sensors.netIface + "/signal" : ""; updateRateLimit: 5000 }
    Sensors.Sensor { id: netIpS;        sensorId: specs.sensors && specs.sensors.netIface ? "network/" + specs.sensors.netIface + "/ipv4address" : ""; updateRateLimit: 30000 }
    Sensors.Sensor { id: diskUsedS;     sensorId: "disk/all/used";               updateRateLimit: 10000 }
    Sensors.Sensor { id: diskTotalS;    sensorId: "disk/all/total";              updateRateLimit: 10000 }
    Sensors.Sensor { id: diskReadS;     sensorId: "disk/all/read";               updateRateLimit: root.tickMs }
    Sensors.Sensor { id: diskWriteS;    sensorId: "disk/all/write";              updateRateLimit: root.tickMs }
    Sensors.Sensor { id: nvmeTempS;     sensorId: specs.sensors ? specs.sensors.nvmeTemp : ""; updateRateLimit: 5000 }
    Sensors.Sensor { id: uptimeSensorS; sensorId: "os/system/uptime";            updateRateLimit: 30000 }

    // Exposed to tiles through `app: root`.
    readonly property real cpuTempValue: cpuTempAvg.value > 0 ? cpuTempAvg.value : (cpuTempMax.value || 0)

    History { id: cpuHistory }
    History { id: gpuHistory }
    History { id: downHistory }
    History { id: upHistory }
    History { id: readHistory }
    History { id: writeHistory }
    readonly property alias cpuHistory: cpuHistory
    readonly property alias gpuHistory: gpuHistory
    readonly property alias downHistory: downHistory
    readonly property alias upHistory: upHistory
    readonly property alias readHistory: readHistory
    readonly property alias writeHistory: writeHistory
    History { id: powerHistory }
    readonly property alias powerHistory: powerHistory

    // Today's peak power and network totals. Saved at most once a minute,
    // so they survive Plasma restarting; they start over at midnight.
    property real powerPeak: 0
    property real netTodayDown: 0
    property real netTodayUp: 0
    property string statsDay: ""
    // What the Power tile shows: the GPU's draw, or on a laptop without a
    // GPU reading, the battery's.
    readonly property real powerWatts: !batteryState.present || (specs.sensors && specs.sensors.gpuPowerFile)
        ? gpuWatts : (batteryState.watts || 0)
    function trackStats() {
        var day = Qt.formatDate(new Date(), "yyyy-MM-dd");
        var c = Plasmoid.configuration;
        if (statsDay === "" && c.statsDay === day) {
            powerPeak = c.powerPeak; netTodayDown = c.netTodayDown; netTodayUp = c.netTodayUp;
        } else if (day !== statsDay && statsDay !== "") {
            powerPeak = 0; netTodayDown = 0; netTodayUp = 0;
        }
        statsDay = day;
        powerHistory.push(powerWatts);
        if (powerWatts > powerPeak) powerPeak = powerWatts;
        // Rates are bytes a second, sampled once a tick.
        netTodayDown += (netDown.value || 0) * tickSec;
        netTodayUp += (netUp.value || 0) * tickSec;
        if (everySec(60)) {
            c.statsDay = statsDay; c.powerPeak = powerPeak;
            c.netTodayDown = netTodayDown; c.netTodayUp = netTodayUp;
        }
    }

    // One shared tick: sensors report whenever they like, but tiles only see
    // new values here, all at once. Plasma redraws the whole window for any
    // change, so staggered updates kept it drawing nonstop (~130 fps);
    // batched, it draws once a tick plus a short transition.
    property int tick: 0
    // A tick is 1 s, or 2 s to halve the redraws. Anything that means
    // "seconds" uses tickSec, elapsedSec or everySec() so it keeps real time
    // whichever is picked, even when it's changed while running.
    readonly property int tickSec: Plasmoid.configuration.updateSeconds === 2 ? 2 : 1
    readonly property int tickMs: tickSec * 1000
    property int elapsedSec: 0
    // True on the tick that passes `offset` seconds into each `period`.
    function everySec(period, offset) {
        var o = offset || 0;
        return Math.floor((elapsedSec - o) / period) !== Math.floor((elapsedSec - tickSec - o) / period);
    }
    property var cpuUsage: ({ value: 0 })
    property var cpuFreq: ({ value: 0 })
    property var cpuTempAvg: ({ value: 0 })
    property var cpuTempMax: ({ value: 0 })
    property var gpuUsage: ({ value: 0 })
    property var gpuVramUsed: ({ value: 0 })
    property var gpuVramTotal: ({ value: 0 })
    property var gpuTemp: ({ value: 0 })
    property var gpuPower: ({ value: 0 })
    property var memUsed: ({ value: 0 })
    property var swapUsed: ({ value: 0 })
    property var swapTotal: ({ value: 0 })
    property var memTotal: ({ value: 0 })
    property var memCache: ({ value: 0 })
    property var netDown: ({ value: 0 })
    property var netUp: ({ value: 0 })
    property var netName: ({ value: 0 })
    property var netIp: ({ value: 0 })
    property var netSignal: ({ value: 0 })
    property var diskUsed: ({ value: 0 })
    property var diskTotal: ({ value: 0 })
    property var diskRead: ({ value: 0 })
    property var diskWrite: ({ value: 0 })
    property var nvmeTemp: ({ value: 0 })
    property var uptime: ({ value: 0 })
    function sampleSensors() {
        cpuUsage = { value: cpuUsageS.value };
        cpuFreq = { value: cpuFreqS.value };
        cpuTempAvg = { value: cpuTempAvgS.value };
        cpuTempMax = { value: cpuTempMaxS.value };
        gpuUsage = { value: gpuUsageS.value };
        gpuVramUsed = { value: gpuVramUsedS.value };
        gpuVramTotal = { value: gpuVramTotalS.value };
        gpuTemp = { value: Math.max(gpuTempS.value || 0, gpuTemp2S.value || 0) };
        gpuPower = { value: (gpuPowerS.value || 0) + (gpuPower2S.value || 0) };
        memUsed = { value: memUsedS.value };
        swapUsed = { value: swapUsedS.value };
        swapTotal = { value: swapTotalS.value };
        memTotal = { value: memTotalS.value };
        memCache = { value: memCacheS.value };
        netDown = { value: netDownS.value };
        netUp = { value: netUpS.value };
        netName = { value: netNameS.value };
        netIp = { value: netIpS.value };
        netSignal = { value: netSignalS.value };
        diskUsed = { value: diskUsedS.value };
        diskTotal = { value: diskTotalS.value };
        diskRead = { value: diskReadS.value };
        diskWrite = { value: diskWriteS.value };
        nvmeTemp = { value: nvmeTempS.value };
        uptime = { value: uptimeSensorS.value };
    }
    Timer {
        interval: root.tickMs
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            root.sampleSensors();
            cpuHistory.push(cpuUsage.value);
            gpuHistory.push(gpuUsage.value);
            downHistory.push(netDown.value);
            upHistory.push(netUp.value);
            readHistory.push(diskRead.value);
            writeHistory.push(diskWrite.value);
            root.trackStats();
            root.focusTick();
            root.elapsedSec += root.tickSec;
            root.tick++;
            if (root.elapsedSec >= root.updateDelay && root.everySec(3600, root.updateDelay % 3600)) root.checkForUpdate();
        }
    }

    // ---- Static specs + battery (helper script) --------------------------

    property var specs: ({})
    property var batteryState: ({ present: false })

    // Every command goes through Shell.command(), which quotes each argument.
    // -I: isolated mode, so PYTHON* variables and user site-packages can't
    // change what the helper runs.
    readonly property string helperPath: decodeURIComponent(Qt.resolvedUrl("../code/specs.py").toString().replace(/^file:\/\//, ""))
    function helper(args) { return Shell.command(["python3", "-I", helperPath].concat(args || [])); }

    P5Support.DataSource {
        engine: "executable"
        connectedSources: [root.helper()]
        onNewData: (source, data) => {
            disconnectSource(source);
            try {
                root.specs = JSON.parse(data["stdout"]);
                root.batteryState = root.specs.battery || { present: false };
            } catch (e) {
                console.warn("Solidget: could not read specs:", e, data["stderr"]);
            }
        }
    }

    // Every 10 s while the Power or Battery tile is shown, so plugging in shows
    // up quickly; once a minute otherwise (each check starts python).
    P5Support.DataSource {
        engine: "executable"
        interval: root.visibleTiles.indexOf("power") >= 0 || root.visibleTiles.indexOf("battery") >= 0 ? 10000 : 60000
        connectedSources: root.batteryState.present ? [root.helper(["battery"])] : []
        onNewData: (source, data) => {
            try { root.batteryState = JSON.parse(data["stdout"]); } catch (e) {}
        }
    }

    // Health tile: drive self-checks, free space, updates, failed services.
    // Every 30 minutes while it's shown (the update check reads PackageKit's
    // local cache, so nothing goes online).
    property var healthState: null
    P5Support.DataSource {
        engine: "executable"
        interval: 30 * 60 * 1000
        connectedSources: root.visibleTiles.indexOf("health") >= 0 ? [root.helper(["health"])] : []
        onNewData: (source, data) => {
            try { root.healthState = JSON.parse(data["stdout"]); } catch (e) {}
        }
    }

    // GPU board power straight from sysfs (µW) when the driver exposes it.
    property real gpuPowerSysfs: 0
    P5Support.DataSource {
        engine: "executable"
        interval: root.tickMs
        // The path comes from specs.py output; only a real amdgpu power file is read.
        readonly property string file: root.specs.sensors && /^\/sys\/class\/drm\/card\d+\/device\/hwmon\/hwmon\d+\/power1_(average|input)$/.test(root.specs.sensors.gpuPowerFile || "")
            ? root.specs.sensors.gpuPowerFile : ""
        connectedSources: file ? [Shell.command(["cat", file])] : []
        onNewData: (source, data) => { root.gpuPowerSysfs = (parseInt(data["stdout"]) || 0) / 1e6; }
    }
    readonly property real gpuWatts: gpuPowerSysfs > 0 ? gpuPowerSysfs : (gpuPower.value || 0)

    // ---- Appearance: style (shape/material) x theme (colors) -------------

    readonly property string styleId: Palette.STYLES[Plasmoid.configuration.style] ? Plasmoid.configuration.style : "plasma"
    readonly property bool nativeStyle: Palette.STYLES[styleId].plasmaFrame === true
    // The theme picked in Settings; the Plasma style always follows the system.
    readonly property string themeSetting: Palette.THEMES[Plasmoid.configuration.theme] ? Plasmoid.configuration.theme : "plasma"
    readonly property string themeId: nativeStyle ? "plasma" : themeSetting
    // Everything a tile needs to draw itself, in one object.
    // Fine-tune: the card's corners, surface, shadow and number weight,
    // over the style's own ("" = as the style has it). Not for the Plasma
    // style, which draws Plasma's own cards.
    readonly property var lookTweaks: {
        var c = Plasmoid.configuration;
        return {
            corners: oneOf(c.lookCorners, ["", "square", "small", "round"], ""),
            surface: oneOf(c.lookSurface, ["", "solid", "frosted", "clear"], ""),
            shadow: oneOf(c.lookShadow, ["", "none", "soft"], ""),
            weight: oneOf(c.lookWeight, ["", "light", "regular", "semi", "bold"], "")
        };
    }
    readonly property bool lookTweaked: !nativeStyle && (lookTweaks.corners !== "" || lookTweaks.surface !== ""
        || lookTweaks.shadow !== "" || lookTweaks.weight !== "")
    readonly property var look: {
        var st = Palette.STYLES[styleId];
        var th = Palette.THEMES[themeId];
        var dark = th.dark === null ? plasmaDark : th.dark;
        var tw = nativeStyle ? ({ corners: "", surface: "", shadow: "", weight: "" }) : lookTweaks;
        var surface = tw.surface === "solid" ? 1.0 : tw.surface === "frosted" ? null
                    : tw.surface === "clear" ? Palette.STYLES.clear.bodyAlpha : st.bodyAlpha;
        return {
            style: styleId, theme: themeId, dark: dark, plasmaFrame: nativeStyle,
            body: th.body || plasmaBody,
            text: th.text || "",
            // Opaque themes (Snow, Midnight, RGB) are solid in every style but Plasma's.
            bodyAlpha: th.opaque && !nativeStyle ? 1
                     : surface === null ? (dark ? 0.66 : 0.72)
                     : typeof surface === "object" ? (dark ? surface.dark : surface.light)
                     : surface,
            radius: ({ square: 0, small: 0.4, round: 1.8 })[tw.corners] !== undefined ? ({ square: 0, small: 0.4, round: 1.8 })[tw.corners] : st.radius,
            // A solid card has no glow; frosted ones catch light on the top edge.
            glow: Palette.glowFor(styleId, themeId) && tw.surface !== "solid",
            shadow: tw.shadow === "none" ? false : tw.shadow === "soft" ? true : st.shadow,
            border: st.border,
            highlight: tw.surface === "solid" ? false : tw.surface === "frosted" || tw.surface === "clear" ? true : st.highlight,
            roundCaps: tw.corners === "square" ? false : tw.corners === "round" ? true : st.roundCaps,
            // Opaque themes keep their exact white or black: no tint toward the tile color.
            tint: th.opaque ? 0 : st.tint, bevel: st.bevel, hardShadow: st.hardShadow && tw.shadow !== "none" && tw.shadow !== "soft",
            fontFamily: st.font === "pixel" && pixelFont.status === FontLoader.Ready ? pixelFont.name : "",
            meter: st.meter, chart: st.chart,
            // Numbers in a bundled font (Instrument: mono, Bento: round), and
            // how heavy the big numbers are.
            figureFamily: st.figures === "mono" ? (monoFont.status === FontLoader.Ready ? monoFont.name : Kirigami.Theme.fixedWidthFont.family)
                        : st.figures === "round" && roundFont.status === FontLoader.Ready ? roundFont.name : "",
            figureWeight: ({ hairline: Font.Thin, thin: Font.ExtraLight, light: Font.Light, regular: Font.Normal,
                             semi: Font.DemiBold, bold: Font.Bold, heavy: Font.ExtraBold })[tw.weight || st.figureWeight] || Font.Light,
            // The style's recipe for laying tiles out (see palette.js).
            figures: st.figures || "",
            neonEdge: st.edge === "neon", raised: st.raised === true && tw.shadow !== "none", inkBorder: st.inkBorder === true,
            header: st.header || "caps", gauge: st.gauge || "ring", details: st.details || "rows",
            heatBar: st.heatBar || "thin", controls: st.controls || "round", today: st.today || "circle",
            spotlight: st.spotlight || ({}),
            // Bento: cards tinted by group, one color each; and the size unit
            // shared by every tile (0 until the board has a size).
            tintBy: st.tintBy || "",
            groupTints: st.tintBy === "group" ? ({ life: Palette.groupTint(themeId, "life", plasmaPalette),
                                                   personal: Palette.groupTint(themeId, "personal", plasmaPalette) }) : ({}),
            unit: boardUnit,
            // RGB: every tile reads the moving phase from here.
            rgb: th.rgb === true && !nativeStyle, rgbClock: rgbClock,
            edge: !nativeStyle && th.edge ? th.edge : ""
        };
    }
    // RGB theme: one color for every tile's rim, drifting once round the
    // rainbow every two minutes. It moves on the shared tick, in steps too
    // small to see, so it looks smooth without redrawing more than once a
    // second.
    QtObject { id: rgbClock; property real phase: (root.elapsedSec % 120) / 120 }
    // Bundled fonts (SIL OFL; see fonts/OFL-*.txt): Silkscreen for Pixel,
    // JetBrains Mono for Instrument's readouts, Manrope for Bento's numbers.
    FontLoader { id: pixelFont; source: "../fonts/Silkscreen-Regular.ttf" }
    FontLoader { id: monoFont; source: "../fonts/JetBrainsMono-Light.ttf" }
    FontLoader { source: "../fonts/JetBrainsMono-Regular.ttf" }
    FontLoader { source: "../fonts/JetBrainsMono-Medium.ttf" }
    FontLoader { id: roundFont; source: "../fonts/Manrope-ExtraBold.ttf" }
    FontLoader { source: "../fonts/Manrope-Bold.ttf" }
    FontLoader { source: "../fonts/Manrope-SemiBold.ttf" }
    readonly property string pixelFontName: pixelFont.status === FontLoader.Ready ? pixelFont.name : ""
    // Plasma's own colors, read here where nothing overrides them.
    readonly property color plasmaText: Kirigami.Theme.textColor
    readonly property color plasmaBody: Kirigami.Theme.backgroundColor
    readonly property bool plasmaDark: plasmaBody.hslLightness < 0.5
    readonly property var plasmaPalette: Palette.plasmaPalette(Kirigami.Theme.highlightColor.toString(), plasmaDark)
    readonly property string plasmaAccent: Kirigami.Theme.highlightColor.toString()
    readonly property string plasmaPositive: Kirigami.Theme.positiveTextColor.toString()
    readonly property string plasmaNeutral: Kirigami.Theme.neutralTextColor.toString()
    readonly property string plasmaNegative: Kirigami.Theme.negativeTextColor.toString()
    readonly property color boardText: look.text !== "" ? look.text : plasmaText
    // Colors for any theme (the Settings previews show themes not in use).
    // nativeColors = the Plasma style's accent-only colors.
    function accentPair(themeKey, id, nativeColors) {
        if (nativeColors) return Palette.nativePair(id, plasmaAccent, plasmaPositive);
        return Palette.accentPair(themeKey, id, plasmaPalette);
    }
    function accent(id) { return accentPair(themeId, id, nativeStyle)[0]; }
    function accent2(id) { return accentPair(themeId, id, nativeStyle)[1]; }
    function heat(t) {
        if (nativeStyle) return Palette.nativeHeat(t, plasmaPositive, plasmaNeutral, plasmaNegative);
        return Palette.heatFor(themeId, t, look.dark);
    }
    function tempColor(c) { return heat(Palette.tempLevel(c)); }
    function vendorColor(v) { return nativeStyle ? "" : Palette.vendorColor(themeId, v); }
    // A ready-made look comes as it's drawn: without fine-tuning.
    function applyLook(styleKey, themeKey) {
        Plasmoid.configuration.style = styleKey;
        Plasmoid.configuration.theme = themeKey;
        resetLookTweaks();
    }
    function resetLookTweaks() {
        Plasmoid.configuration.lookCorners = "";
        Plasmoid.configuration.lookSurface = "";
        Plasmoid.configuration.lookShadow = "";
        Plasmoid.configuration.lookWeight = "";
    }

    // ---- Units & privacy --------------------------------------------------
    // Every tile formats through these, so one setting changes the whole board.

    readonly property string petKind: Plasmoid.configuration.petKind === "cat" ? "cat" : "dog"
    // Weather and the PC's sensors can use different units; the sensors
    // follow the weather's unit until one is picked for them.
    readonly property bool weatherFahrenheit: Plasmoid.configuration.weatherUnit === "f"
        || (Plasmoid.configuration.weatherUnit === "auto" && Qt.locale().measurementSystem === Locale.ImperialUSSystem)
    // 12- or 24-hour clocks: the setting, or else the region's time format.
    readonly property string clockFormat: Plasmoid.configuration.clockFormat || "auto"
    readonly property bool twelveHour: clockFormat === "12" ? true : clockFormat === "24" ? false
        : Qt.locale().timeFormat(Locale.ShortFormat).toLowerCase().indexOf("ap") >= 0
    function timeText(d) { return Qt.formatTime(d, twelveHour ? "h:mm AP" : "HH:mm"); }
    // Hours and minutes alone (the AM/PM shown apart). Qt's "h" only counts
    // to 12 when "AP" is in the same format, so do the 12-hour math here.
    function hoursMinutes(d) {
        if (!twelveHour) return Qt.formatTime(d, "HH:mm");
        return (d.getHours() % 12 || 12) + Qt.formatTime(d, ":mm");
    }
    readonly property bool useFahrenheit: Plasmoid.configuration.sensorUnit === "f" ? true
        : Plasmoid.configuration.sensorUnit === "c" ? false : weatherFahrenheit
    readonly property bool decimalUnits: Plasmoid.configuration.dataUnits === "decimal"
    readonly property bool networkBits: Plasmoid.configuration.networkBits
    readonly property string tempUnit: useFahrenheit ? "°F" : "°C"
    function tempText(c) { return Fmt.temp(c, useFahrenheit); }
    function tempValue(c) { return useFahrenheit && c ? Fmt.toFahrenheit(c) : c; }
    function bytesText(b, decimals) { return Fmt.bytes(b, decimals, decimalUnits); }
    function rateText(b) { return Fmt.rate(b, decimalUnits, false); }
    function netRateText(b) { return Fmt.rate(b, decimalUnits, networkBits); }

    // Hide what identifies you or your network (on by default), so the
    // dashboard is safe to screenshot and share.
    readonly property bool masked: Plasmoid.configuration.maskSensitive
    readonly property string hostname: specs.system ? specs.system.hostname : ""
    readonly property string shownHostname: masked || !hostname ? i18n("This PC") : hostname
    readonly property bool onWifi: !!(specs.sensors && /^wl/.test(specs.sensors.netIface || ""))
    readonly property string shownNetwork: {
        var iface = specs.sensors ? specs.sensors.netIface || "" : "";
        var kind = onWifi ? i18n("Wi-Fi") : iface ? i18n("Ethernet") : "";
        if (masked) return kind;
        return [netName.value || kind, netIp.value || ""].filter(Boolean).join(" · ");
    }
    readonly property string shownPlace: masked ? "" : weatherModel.place

    // ---- Weather -----------------------------------------------------------

    Weather {
        id: weatherModel
        // Also for the skies in the Uptime tile and the pet's window (sunrise,
        // sunset, clouds, rain), and the pet's "Weather" walks.
        enabled: Plasmoid.configuration.weatherEnabled && (root.visibleTiles.indexOf("clock") >= 0
            || root.visibleTiles.indexOf("pet") >= 0
            || (root.visibleTiles.indexOf("uptime") >= 0 && root.uptimeOptions.scene === "sky"))
        city: Plasmoid.configuration.weatherCity
        fahrenheit: root.weatherFahrenheit
    }
    readonly property alias weather: weatherModel

    // ---- World clocks ---------------------------------------------------------
    readonly property var worldClocks: (Plasmoid.configuration.worldClocks || "").split(";").map(function (x) {
        var p = x.split("|");
        // Zones look like "Europe/London"; anything else in the config is dropped.
        return p.length === 2 && /^[A-Za-z0-9_+-]+(\/[A-Za-z0-9_+-]+){0,2}$/.test(p[1].trim()) && p[1].trim().length < 64
            ? { name: p[0].trim().slice(0, 40), zone: p[1].trim() } : null;
    }).filter(Boolean)
    property var tzOffsets: ({})      // zone -> minutes from UTC (DST-aware, refreshed hourly)
    P5Support.DataSource {
        engine: "executable"
        interval: 3600000
        connectedSources: root.worldClocks.length ? [root.helper(["tz"].concat(root.worldClocks.map(function (c) { return c.zone; })))] : []
        onNewData: (source, data) => { try { root.tzOffsets = JSON.parse(data["stdout"]); } catch (e) {} }
    }
    // "London, New York" -> looks each name up once (Open-Meteo geocoding)
    // and stores "Name|Zone" pairs.
    function setWorldCities(text) {
        var names = text.split(",").map(function (t) { return t.trim(); }).filter(Boolean).slice(0, 6);
        if (!names.length) { Plasmoid.configuration.worldClocks = ""; return; }
        var results = new Array(names.length), pending = names.length;
        names.forEach(function (n, i) {
            weatherModel.get("https://geocoding-api.open-meteo.com/v1/search?count=1&name=" + encodeURIComponent(n), function (d) {
                var r = d && d.results && d.results[0];
                results[i] = r && typeof r.timezone === "string" ? String(r.name).replace(/[;|]/g, " ").slice(0, 40) + "|" + r.timezone : null;
                if (--pending === 0) Plasmoid.configuration.worldClocks = results.filter(Boolean).join(";");
            });
        });
    }

    // ---- Uptime tile -----------------------------------------------------------
    // Everything the tile lets you pick, checked here: the config file may
    // hold anything.
    function oneOf(v, list, fallback) { return list.indexOf(v) >= 0 ? v : fallback; }
    readonly property var uptimeScenes: ["sky", "ticks", "binary", "terminal", "pulse", "mood", "orbit", "aurora", "image", "plain"]
    readonly property var uptimeOptions: {
        var c = Plasmoid.configuration;
        var font = String(c.uptimeFont || "");
        var image = String(c.uptimeImage || "");
        return {
            scene: oneOf(c.uptimeScene, uptimeScenes, "binary"),
            format: oneOf(c.uptimeFormat, ["short", "long", "clock", "days"], "short"),
            // A font family name, "pixel" (the bundled one) or "" (the look's own).
            font: font.length <= 64 && !/[\n;{}]/.test(font) ? font : "",
            weight: oneOf(c.uptimeWeight, ["auto", "light", "regular", "bold"], "auto"),
            color: oneOf(c.uptimeColor, ["auto", "light", "dark", "accent"], "auto"),
            size: oneOf(c.uptimeSize, ["s", "m", "l", "xl"], "m"),
            align: oneOf(c.uptimeAlign, ["bottom", "center", "top"], "bottom"),
            label: String(c.uptimeLabel || "").slice(0, 40),
            showBoot: c.uptimeShowBoot,
            showRecord: c.uptimeShowRecord,
            // Only a local picture file; never a web address.
            image: /^file:\/\/\/[^\n]{1,1000}\.(png|jpe?g|webp|gif|bmp)$/i.test(image) ? image : "",
            fit: oneOf(c.uptimeImageFit, ["fill", "fit"], "fill"),
            dim: Math.max(0, Math.min(80, c.uptimeImageDim || 0))
        };
    }
    function nextUptimeScene() {
        var i = uptimeScenes.indexOf(uptimeOptions.scene);
        var next = uptimeScenes[(i + 1) % uptimeScenes.length];
        // Skip the picture scene until there's a picture.
        if (next === "image" && !uptimeOptions.image) next = uptimeScenes[(i + 2) % uptimeScenes.length];
        Plasmoid.configuration.uptimeScene = next;
    }
    // ---- Bluetooth tile ----------------------------------------------------------
    readonly property var bluetoothOptions: {
        var c = Plasmoid.configuration;
        return {
            names: oneOf(c.bluetoothNames, ["name", "kind"], "name"),
            colors: oneOf(c.bluetoothColors, ["accent", "rainbow", "charge"], "accent"),
            low: oneOf(c.bluetoothLow, [0, 10, 20, 30], 20),
            label: String(c.bluetoothLabel || "").slice(0, 40)
        };
    }

    // Longest uptime seen, checked every 10 minutes (saved rarely on purpose).
    readonly property int uptimeRecord: Plasmoid.configuration.uptimeRecord
    function checkUptimeRecord() {
        if (uptime.value > uptimeRecord + 60) Plasmoid.configuration.uptimeRecord = Math.floor(uptime.value);
    }

    // ---- New versions ------------------------------------------------------------
    // Once a day, ask GitHub for the latest release's version number. Only a
    // notice in Settings; nothing is downloaded or installed. Published
    // releases only, so nobody hears of a version they can't get yet.
    readonly property string version: Plasmoid.metaData.version || ""
    readonly property string latestVersion: Plasmoid.configuration.updateLatest
    readonly property bool updateAvailable: Plasmoid.configuration.updateCheck
        && Fmt.versionNewer(latestVersion, version)
    // What changed in it, from the release's notes (see Fmt.releaseNotes).
    readonly property var updateNotes: {
        try {
            var n = JSON.parse(Plasmoid.configuration.updateNotes || "{}");
            return n.version === latestVersion && Array.isArray(n.items) ? n.items : [];
        } catch (e) { return []; }
    }
    // Shown, on the desktop and at the top of Settings, until "Later" is
    // picked for this version.
    readonly property bool updateNotice: updateAvailable && Plasmoid.configuration.updateDismissed !== latestVersion
    // Installed for everyone (a package, e.g. Copr): the package manager updates it.
    readonly property bool systemInstall: Qt.resolvedUrl(".").toString().indexOf("file:///usr/") === 0
    // Wait a random few minutes after start, so PCs don't all ask at once.
    readonly property int updateDelay: 120 + Math.floor(Math.random() * 480)
    function checkForUpdate() {
        var day = Qt.formatDate(new Date(), "yyyy-MM-dd");
        // Asked again within the day only while a known update has no notes yet.
        if (!Plasmoid.configuration.updateCheck
            || (Plasmoid.configuration.updateCheckedDay === day && !(updateAvailable && updateNotes.length === 0))) return;
        Plasmoid.configuration.updateCheckedDay = day;   // one try a day, even if it fails
        var xhr = new XMLHttpRequest();
        xhr.onreadystatechange = function () {
            if (xhr.readyState !== XMLHttpRequest.DONE || xhr.status !== 200) return;
            try {
                var m = /^v?(\d{1,4}\.\d{1,4}\.\d{1,4})$/.exec(String(JSON.parse(xhr.responseText).tag_name || ""));
                if (!m) return;
                var r = JSON.parse(xhr.responseText);
                Plasmoid.configuration.updateNotes = JSON.stringify({ version: m[1], items: Fmt.releaseNotes(r.body) });
                Plasmoid.configuration.updateLatest = m[1];
            } catch (e) {}
        };
        xhr.open("GET", "https://api.github.com/repos/livlign/solidget/releases/latest");
        xhr.setRequestHeader("Accept", "application/vnd.github+json");
        xhr.send();
    }
    readonly property string releasesLink: "https://github.com/livlign/solidget/releases/latest"
    function openReleases() { Qt.openUrlExternally(releasesLink); }

    // ---- Desk pet ----------------------------------------------------------------
    // Its needs live here (not in the tile) so they're kept while the tile
    // reloads. Saved when something happens, plus a "last seen" every
    // 10 minutes: time away from the pet doesn't count against it.
    readonly property var petOptions: {
        var c = Plasmoid.configuration;
        return {
            kind: petKind,
            name: String(c.petName || "").replace(/[\n\r]/g, " ").slice(0, 24),
            size: oneOf(c.petSize, ["s", "m", "l"], "s"),
            ground: oneOf(c.petGround, ["mix", "auto", "grass", "snow", "sand"], "mix"),
            buttons: oneOf(c.petButtons, ["always", "hover", "off"], "always"),
            needs: c.petNeeds,
            room: c.petRoom,
            roomStyle: oneOf(c.petRoomStyle, ["cozy", "nerd"], "nerd")
        };
    }
    readonly property bool petShown: visibleTiles.indexOf("pet") >= 0
    property var petState: PetCare.parse("", nowSec())
    property var petLevels: ({ food: 100, fun: 100, clean: 100, potty: 0 })
    property string petWish: ""
    function nowSec() { return Math.floor(Date.now() / 1000); }
    function savePet() { Plasmoid.configuration.petCare = PetCare.serialize(petState); }
    // Away a while (suspended, or the widget wasn't running): the gap doesn't
    // count against the pet, like a restart.
    function catchUpPet(now) {
        if (now - petState.seen > 15 * 60) { petState = PetCare.resume(petState, now); savePet(); }
    }
    function refreshPet() {
        var now = nowSec();
        catchUpPet(now);
        if (Plasmoid.configuration.petNeeds) {
            var r = PetCare.step(petState, now);
            if (r[1]) { petState = r[0]; savePet(); }
            petLevels = PetCare.levels(petState, now);
        } else {
            petLevels = { food: 100, fun: 100, clean: 100, potty: 0 };
        }
        petWish = Plasmoid.configuration.petNeeds ? PetCare.wish(petLevels, petState) : "";
    }
    function petAct(what) {
        catchUpPet(nowSec());
        petState = PetCare.act(petState, what, nowSec());
        savePet();
        refreshPet();
    }
    function wakePet() {
        petState = PetCare.resume(PetCare.parse(Plasmoid.configuration.petCare, nowSec()), nowSec());
        savePet();
        refreshPet();
    }
    onPetShownChanged: if (petShown) wakePet()
    Connections {
        target: Plasmoid.configuration
        // Needs switched on: start from a happy, fed, clean pet.
        function onPetNeedsChanged() {
            if (Plasmoid.configuration.petNeeds) { petState = PetCare.parse("", nowSec()); savePet(); }
            refreshPet();
        }
    }
    onTickChanged: {
        if (everySec(600, 5)) checkUptimeRecord();
        if (!petShown) return;
        if (everySec(60)) refreshPet();
        if (everySec(600, 300)) { catchUpPet(nowSec()); petState = PetCare.act(petState, "", nowSec()); savePet(); }
    }

    // ---- Focus timer -----------------------------------------------------------
    // Lives here (not in the tile) so it keeps running if the tile is hidden
    // or the layout changes. Counts on the shared tick.
    property string focusPhase: "focus"     // "focus" | "break"
    property bool focusRunning: false
    property int focusDone: 0
    readonly property int focusLength: (focusPhase === "focus" ? Plasmoid.configuration.focusMinutes : Plasmoid.configuration.breakMinutes) * 60
    property int focusRemaining: Plasmoid.configuration.focusMinutes * 60
    function focusToggle() { focusRunning = !focusRunning; }
    function focusReset() { focusRunning = false; focusPhase = "focus"; focusRemaining = Plasmoid.configuration.focusMinutes * 60; }
    function focusSkip() {
        if (focusPhase === "focus") { focusDone++; focusPhase = "break"; }
        else focusPhase = "focus";
        focusRemaining = focusLength;
    }
    function focusTick() {
        if (!focusRunning) return;
        focusRemaining = Math.max(0, focusRemaining - tickSec);
        if (focusRemaining > 0) return;
        notify(focusPhase === "focus" ? i18n("Focus session done") : i18n("Break over"),
               focusPhase === "focus" ? i18n("Time for a %1-minute break.", Plasmoid.configuration.breakMinutes)
                                      : i18n("Ready for another %1 minutes?", Plasmoid.configuration.focusMinutes));
        focusSkip();
    }
    P5Support.DataSource {
        id: notifier
        engine: "executable"
        onNewData: (source) => disconnectSource(source)
    }
    function notify(title, body) {
        // specs.py uses notify-send, or talks to the notification service
        // directly on systems without it.
        notifier.connectSource(root.helper(["notify", title, body]));
    }

    // ---- Clipboard -------------------------------------------------------

    TextEdit { textFormat: TextEdit.PlainText; id: clipboardHelper; visible: false }
    function copyToClipboard(text) {
        clipboardHelper.text = text;
        clipboardHelper.selectAll();
        clipboardHelper.copy();
    }
    function copySpecs() {
        var c = Qt.createComponent("SpecsTile.qml");
        var t = c.createObject(null, { app: root });
        if (t) { copyToClipboard(t.asText()); t.destroy(); }
    }

    // ---- UI --------------------------------------------------------------

    property bool editing: false
    property bool showSettings: false
    onEditingChanged: if (!editing) { showSettings = false; dragRects = null; }

    // The glass tiles are the design; no Plasma frame behind them.
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    PlasmaCore.Action {
        id: configureAction
        text: i18n("Configure Solidget…")
        icon.name: "configure"
        onTriggered: root.showSettings = true
    }
    Plasmoid.contextualActions: [
        PlasmaCore.Action {
            text: i18n("Edit Layout")
            icon.name: "transform-move"
            onTriggered: { root.showSettings = false; root.editing = true; }
        },
        PlasmaCore.Action {
            text: i18n("Copy PC Specs")
            icon.name: "edit-copy"
            onTriggered: root.copySpecs()
        }
    ]

    preferredRepresentation: fullRepresentation
    compactRepresentation: Kirigami.Icon { source: "computer" }

    fullRepresentation: Item {
        id: full

        Layout.minimumWidth: Kirigami.Units.gridUnit * 10
        Layout.minimumHeight: Kirigami.Units.gridUnit * 8
        Layout.preferredWidth: Kirigami.Units.gridUnit * 30
        Layout.preferredHeight: Kirigami.Units.gridUnit * 44

        HoverHandler { id: hover }

        // The part of the widget that's on the screen, in its own coordinates.
        // Checked every tick while editing or in Settings (the widget can
        // be moved or resized meanwhile).
        function onScreen() {
            var top = full.mapToGlobal(0, 0).y;
            var screenTop = Screen.virtualY, screenBottom = Screen.virtualY + Screen.height;
            return [Math.max(0, screenTop - top), Math.min(full.height, screenBottom - top)];
        }
        readonly property var visible_: { root.tick; root.editing; root.showSettings; full.height; return (root.editing || root.showSettings) && Screen.height > 0 ? onScreen() : [0, full.height]; }
        readonly property real visibleTop: visible_[0]
        readonly property real visibleBottom: Math.max(visibleTop + Kirigami.Units.gridUnit * 6, visible_[1])

        // Plain Flickable rather than ScrollView: ScrollView resizes its
        // content, which fights the layout engine and causes binding loops.
        Flickable {
            id: scroll
            anchors.fill: parent
            contentWidth: width
            contentHeight: board.height
            clip: contentHeight > height
            interactive: !root.editing
            boundsBehavior: Flickable.StopAtBounds
            QQC2.ScrollBar.vertical: PlasmaComponents.ScrollBar { visible: scroll.contentHeight > scroll.height }

            Item {
                id: board
                Kirigami.Theme.inherit: false
                Kirigami.Theme.textColor: root.boardText
                Kirigami.Theme.disabledTextColor: Qt.rgba(root.boardText.r, root.boardText.g, root.boardText.b, 0.55)
                Kirigami.Theme.backgroundColor: root.look.body
                width: scroll.width
                height: Math.max(scroll.height, plan.rows * (plan.cellH + gap) - gap)

                readonly property real gap: Math.max(Kirigami.Units.largeSpacing, Math.min(scroll.width, scroll.height) / 70)
                readonly property var plan: Bento.plan(root.visibleTiles, scroll.width, scroll.height,
                                                        Kirigami.Units.gridUnit, gap, root.density, true, root.layoutSpans,
                                                        root.layoutRects, root.isPortrait)
                readonly property var rectsById: {
                    var m = {};
                    plan.rects.forEach(function (r) { m[r.id] = r; });
                    return m;
                }

                // ---- Hand editing: fixed positions ----
                // The first move/resize snapshots every tile's current spot;
                // from then on tiles stay put. Only the tile being edited
                // changes, and tiles it overlaps are pushed straight down.
                function cellAt(p) {
                    return { x: Math.floor(p.x / (plan.cellW + gap)), y: Math.floor(p.y / (plan.cellH + gap)) };
                }
                Component.onCompleted: root.boardRef = board
                onWidthChanged: if (scroll.height > 0) root.boardAspect = scroll.width / scroll.height
                Binding {
                    target: root; property: "boardUnit"
                    value: Math.min(board.plan.cellW, board.plan.cellH * 1.4) / 14
                }
                Connections {
                    target: scroll
                    function onHeightChanged() { if (scroll.height > 0) root.boardAspect = scroll.width / scroll.height; }
                }

                // Every tile's spot as shown now (hidden tiles keep their saved spot).
                function currentRects() {
                    var m = {};
                    var saved = root.manualRects || {};
                    Object.keys(saved).forEach(function (k) { m[k] = Object.assign({}, saved[k]); });
                    plan.rects.forEach(function (r) { m[r.id] = { x: r.x, y: r.y, w: r.w, h: r.h }; });
                    return m;
                }
                function copyRects(m) {
                    var out = {};
                    Object.keys(m).forEach(function (k) { out[k] = Object.assign({}, m[k]); });
                    return out;
                }

                property var editBase: null     // layout when the gesture began
                property var grab: null         // pointer offset inside the tile, in cells
                property string draggingId: ""
                property string lastCell: ""

                function beginDrag(id, p) {
                    editBase = currentRects();
                    var c = cellAt(p);
                    grab = { x: c.x - editBase[id].x, y: c.y - editBase[id].y };
                    draggingId = id;
                    lastCell = "";
                }
                function dragMove(id, p) {
                    if (!editBase) return;
                    var c = cellAt(p);
                    var r = editBase[id];
                    var nx = Math.max(0, Math.min(plan.cols - r.w, c.x - grab.x));
                    var ny = Math.max(0, c.y - grab.y);
                    var key = nx + "," + ny;
                    if (key === lastCell) return;
                    lastCell = key;
                    // Always start from the layout at drag start, so tiles that
                    // were pushed aside come back when you move on.
                    var m = copyRects(editBase);
                    m[id].x = nx;
                    m[id].y = ny;
                    root.dragRects = Bento.resolve(m, plan.cols, id);
                }
                function endDrag() {
                    if (root.dragRects) root.setRects(root.dragRects);
                    root.dragRects = null;
                    editBase = null;
                    draggingId = "";
                }

                function resizeTo(id, w, h) {
                    if (!editBase) editBase = currentRects();
                    var m = copyRects(editBase);
                    m[id].w = Math.max(1, Math.min(plan.cols - m[id].x, w));
                    m[id].h = Math.max(1, Math.min(8, h));
                    root.dragRects = Bento.resolve(m, plan.cols, id);
                }
                function endResize(id) {
                    if (root.dragRects) root.setRects(root.dragRects);
                    root.dragRects = null;
                    editBase = null;
                }

                // From Settings / the tile's "default size" button.
                function setTileSize(id, value) {
                    var m = currentRects();
                    if (!m[id]) return;
                    var choices = Bento.spansFor(id, plan.cols, root.isPortrait);
                    var size = value === null || value === undefined || value === -1 ? choices[0]
                             : typeof value === "number" ? choices[Math.min(value, choices.length - 1)]
                             : [value.w, value.h];
                    m[id].w = Math.max(1, Math.min(plan.cols - m[id].x, size[0]));
                    m[id].h = Math.max(1, size[1]);
                    root.setRects(Bento.resolve(m, plan.cols, id));
                }

                // Where the dragged tile will land.
                Rectangle {
                    readonly property var r: board.draggingId ? board.rectsById[board.draggingId] : null
                    visible: !!r
                    z: 1
                    x: r ? r.x * (board.plan.cellW + board.gap) : 0
                    y: r ? r.y * (board.plan.cellH + board.gap) : 0
                    width: r ? r.w * board.plan.cellW + (r.w - 1) * board.gap : 0
                    height: r ? r.h * board.plan.cellH + (r.h - 1) * board.gap : 0
                    radius: Kirigami.Units.gridUnit
                    color: Qt.rgba(0.5, 0.55, 1, 0.12)
                    border.width: 2
                    border.color: "#818cf8"
                    Behavior on x { NumberAnimation { duration: Kirigami.Units.shortDuration } }
                    Behavior on y { NumberAnimation { duration: Kirigami.Units.shortDuration } }
                }

                // One delegate per known tile, kept alive across reorders, so
                // a tile keeps its state (and the one being dragged survives).
                Repeater {
                    id: tileRepeater
                    model: root.allTiles

                    Loader {
                        id: slot
                        required property string modelData
                        readonly property bool shown: root.visibleTiles.indexOf(modelData) >= 0
                        readonly property var r: board.rectsById[modelData] || { x: 0, y: 0, w: 1, h: 1, manual: false }
                        readonly property real cellX: r.x * (board.plan.cellW + board.gap)
                        readonly property real cellY: r.y * (board.plan.cellH + board.gap)

                        property bool dragging: false
                        property real dragX: 0
                        property real dragY: 0

                        active: shown
                        visible: shown
                        z: dragging ? 10 : 0
                        x: dragging ? dragX : cellX
                        y: dragging ? dragY : cellY
                        width: r.w * board.plan.cellW + (r.w - 1) * board.gap
                        height: r.h * board.plan.cellH + (r.h - 1) * board.gap

                        Behavior on x { enabled: !slot.dragging; NumberAnimation { duration: Kirigami.Units.veryLongDuration; easing.type: Easing.OutCubic } }
                        Behavior on y { enabled: !slot.dragging; NumberAnimation { duration: Kirigami.Units.veryLongDuration; easing.type: Easing.OutCubic } }
                        Behavior on width { NumberAnimation { duration: Kirigami.Units.longDuration; easing.type: Easing.OutCubic } }
                        Behavior on height { NumberAnimation { duration: Kirigami.Units.longDuration; easing.type: Easing.OutCubic } }

                        // Staggered entrance whenever a tile appears.
                        opacity: 0
                        scale: 0.96
                        onLoaded: { opacity = 0; scale = 0.96; entrance.restart(); }
                        SequentialAnimation {
                            id: entrance
                            PauseAnimation { duration: Math.max(0, root.visibleTiles.indexOf(slot.modelData)) * 60 }
                            ParallelAnimation {
                                NumberAnimation { target: slot; property: "opacity"; to: 1; duration: 500; easing.type: Easing.OutCubic }
                                NumberAnimation { target: slot; property: "scale"; to: 1; duration: 600; easing.type: Easing.OutBack }
                            }
                        }

                        sourceComponent: {
                            switch (modelData) {
                            case "clock":     return clockTile;
                            case "specs":     return specsTile;
                            case "cpu":       return cpuTile;
                            case "gpu":       return gpuTile;
                            case "memory":    return memoryTile;
                            case "temps":     return tempsTile;
                            case "network":   return networkTile;
                            case "cores":     return coresTile;
                            case "processes": return processesTile;
                            case "power":     return powerTile;
                            case "disk":      return diskTile;
                            case "battery":   return batteryTile;
                            case "pet":       return petTile;
                            case "photo":     return photoTile;
                            case "media":     return mediaTile;
                            case "calendar":  return calendarTile;
                            case "quote":     return quoteTile;
                            case "note":      return noteTile;
                            case "worldclock":return worldclockTile;
                            case "focus":     return focusTile;
                            case "uptime":    return uptimeTile;
                            case "bluetooth": return bluetoothTile;
                            case "health":    return healthTile;
                            }
                            return null;
                        }

                        TileEditOverlay {
                            anchors.fill: parent
                            visible: root.editing && slot.shown
                            z: 5
                            app: root
                            boardItem: board
                            tileSlot: slot
                        }
                    }
                }

                PlasmaComponents.Label {
                    textFormat: Text.PlainText
                    visible: root.visibleTiles.length === 0
                    anchors.centerIn: parent
                    width: parent.width * 0.8
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.Wrap
                    text: i18n("All tiles are hidden. Click the pencil, then Settings, to bring some back.")
                    opacity: 0.6
                }
            }
        }

        // ---- Edit-mode toolbar ----
        Rectangle {
            id: toolbar
            visible: root.editing && !root.showSettings
            anchors.horizontalCenter: parent.horizontalCenter
            // At the top of the part of the widget that's on screen, where the
            // Settings button is: clear of a taskbar along the bottom, and in
            // reach even when the widget is taller than the screen.
            y: full.visibleTop + Kirigami.Units.smallSpacing
            z: 20
            width: toolRow.implicitWidth + Kirigami.Units.largeSpacing * 2
            height: toolRow.implicitHeight + Kirigami.Units.smallSpacing * 2
            radius: root.look.radius === 0 ? 0 : height / 2
            color: root.nativeStyle ? "transparent" : Qt.rgba(Qt.color(root.look.body).r, Qt.color(root.look.body).g, Qt.color(root.look.body).b, 0.95)
            border.width: root.nativeStyle ? 0 : root.look.bevel ? 2 : 1
            border.color: Qt.rgba(root.boardText.r, root.boardText.g, root.boardText.b, 0.2)
            Kirigami.Theme.inherit: false
            Kirigami.Theme.textColor: root.boardText

            // Plasma style: a Plasma dialog frame instead of our pill.
            KSvg.FrameSvgItem {
                visible: root.nativeStyle
                anchors.fill: parent
                imagePath: "dialogs/background"
            }

            RowLayout {
                id: toolRow
                anchors.centerIn: parent
                spacing: Kirigami.Units.smallSpacing
                PlasmaComponents.Label {
                    textFormat: Text.PlainText
                    text: i18n("Drag to move · drag the corner to resize")
                    opacity: 0.6
                    font.pointSize: Kirigami.Theme.smallFont.pointSize
                    visible: full.width > Kirigami.Units.gridUnit * 30
                    Layout.rightMargin: Kirigami.Units.smallSpacing
                }
                PlasmaComponents.ToolButton {
                    icon.name: "configure"
                    text: i18n("Settings")
                    display: QQC2.AbstractButton.TextBesideIcon
                    onClicked: root.showSettings = true
                }
                PlasmaComponents.ToolButton {
                    icon.name: "edit-undo"
                    text: i18n("Reset layout")
                    display: QQC2.AbstractButton.TextBesideIcon
                    onClicked: root.resetLayout()
                    QQC2.ToolTip.text: i18n("Back to the %1 preset: its tiles, order and automatic sizes", root.presets[root.currentPreset].name)
                    QQC2.ToolTip.visible: hovered
                }
                PlasmaComponents.Button {
                    icon.name: "dialog-ok-apply"
                    text: i18n("Done")
                    onClicked: root.editing = false
                }
            }
        }

        // ---- Settings sheet floats over the live board ----
        Rectangle {
            anchors.fill: parent
            visible: root.showSettings
            z: 25
            color: Qt.rgba(0, 0, 0, 0.25)
            MouseArea { anchors.fill: parent; onClicked: root.showSettings = false }
        }

        EditPanel {
            id: editor
            app: root
            z: 30
            width: Math.min(full.width, Kirigami.Units.gridUnit * 26)
            y: full.visibleTop
            height: full.visibleBottom - full.visibleTop
            x: root.showSettings ? full.width - width : full.width + Kirigami.Units.gridUnit
            visible: x < full.width
            Behavior on x { NumberAnimation { duration: Kirigami.Units.longDuration; easing.type: Easing.OutCubic } }
        }

        // "Settings" pill, top center: shown on hover, and for a few seconds
        // after loading so it's discoverable. Hidden otherwise to keep the
        // dashboard clean. While a new version waits it says "Update
        // available", until "Later". Turned off, the news stays in Settings.
        property bool introHint: true
        Timer { interval: 5000; running: true; onTriggered: full.introHint = false }

        // Plasma style: Plasma's own button.
        PlasmaComponents.Button {
            anchors.top: parent.top
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.topMargin: Kirigami.Units.smallSpacing
            z: 20
            visible: root.nativeStyle && Plasmoid.configuration.settingsButton && !root.editing && !root.showSettings && opacity > 0
            opacity: hover.hovered || full.introHint ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Kirigami.Units.longDuration } }
            icon.name: root.updateNotice ? "update-low" : "configure"
            text: root.updateNotice ? i18n("Update available") : i18n("Configure…")
            onClicked: root.showSettings = true
        }

        QQC2.AbstractButton {
            id: settingsPill
            anchors.top: parent.top
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.topMargin: Kirigami.Units.smallSpacing
            z: 20
            visible: !root.nativeStyle && Plasmoid.configuration.settingsButton && !root.editing && !root.showSettings && opacity > 0
            opacity: hover.hovered || full.introHint ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Kirigami.Units.longDuration } }
            hoverEnabled: true
            onClicked: root.showSettings = true
            padding: Kirigami.Units.smallSpacing * 1.5
            leftPadding: Kirigami.Units.largeSpacing * 1.5
            rightPadding: Kirigami.Units.largeSpacing * 1.5

            // Theme colors: accent fill on hover, card color otherwise.
            readonly property color accentColor: root.accent("cpu")
            readonly property color fg: hovered ? (accentColor.hslLightness > 0.6 ? "#111111" : "#ffffff") : root.boardText
            background: Rectangle {
                radius: root.look.radius === 0 ? 0 : height / 2
                color: settingsPill.hovered ? settingsPill.accentColor
                     : Qt.rgba(Qt.color(root.look.body).r, Qt.color(root.look.body).g, Qt.color(root.look.body).b, 0.95)
                border.width: root.look.bevel ? 2 : 1
                border.color: settingsPill.hovered ? Qt.darker(settingsPill.accentColor, 1.3)
                    : Qt.rgba(root.boardText.r, root.boardText.g, root.boardText.b, 0.25)
                Behavior on color { ColorAnimation { duration: Kirigami.Units.shortDuration } }
            }
            contentItem: RowLayout {
                spacing: Kirigami.Units.smallSpacing
                Kirigami.Icon {
                    source: "configure"
                    color: settingsPill.fg
                    isMask: true
                    Layout.preferredWidth: Kirigami.Units.iconSizes.small
                    Layout.preferredHeight: Kirigami.Units.iconSizes.small
                }
                PlasmaComponents.Label {
                    textFormat: Text.PlainText
                    text: root.updateNotice ? i18n("Update available") : i18n("Settings")
                    color: settingsPill.fg
                    font.family: root.look.fontFamily || Kirigami.Theme.defaultFont.family
                    font.weight: Font.DemiBold
                }
                // A new version is out (see the banner in Settings).
                Rectangle {
                    visible: root.updateNotice
                    Layout.preferredWidth: Kirigami.Units.smallSpacing * 2
                    Layout.preferredHeight: Layout.preferredWidth
                    radius: root.look.radius === 0 ? 0 : width / 2
                    color: settingsPill.hovered ? settingsPill.fg : settingsPill.accentColor
                }
            }
        }
    }

    Component { id: clockTile;     ClockTile     { tileId: "clock"; app: root; look: root.look } }
    Component { id: specsTile;     SpecsTile     { tileId: "specs"; app: root; look: root.look } }
    Component { id: cpuTile;       CpuTile       { tileId: "cpu"; app: root; look: root.look } }
    Component { id: gpuTile;       GpuTile       { tileId: "gpu"; app: root; look: root.look } }
    Component { id: memoryTile;    MemoryTile    { tileId: "memory"; app: root; look: root.look } }
    Component { id: tempsTile;     TempsTile     { tileId: "temps"; app: root; look: root.look } }
    Component { id: networkTile;   NetworkTile   { tileId: "network"; app: root; look: root.look } }
    Component { id: coresTile;     CoresTile     { tileId: "cores"; app: root; look: root.look } }
    Component { id: processesTile; ProcessesTile { tileId: "processes"; app: root; look: root.look } }
    Component { id: powerTile;     PowerTile     { tileId: "power"; app: root; look: root.look } }
    Component { id: diskTile;      DiskTile      { tileId: "disk"; app: root; look: root.look } }
    Component { id: petTile;        PetTile        { tileId: "pet"; app: root; look: root.look } }
    Component { id: photoTile;      PhotoTile      { tileId: "photo"; app: root; look: root.look } }
    Component { id: mediaTile;      MediaTile      { tileId: "media"; app: root; look: root.look } }
    Component { id: calendarTile;   CalendarTile   { tileId: "calendar"; app: root; look: root.look } }
    Component { id: quoteTile;      QuoteTile      { tileId: "quote"; app: root; look: root.look } }
    Component { id: noteTile;       NoteTile       { tileId: "note"; app: root; look: root.look } }
    Component { id: worldclockTile; WorldClockTile { tileId: "worldclock"; app: root; look: root.look } }
    Component { id: focusTile;      FocusTile      { tileId: "focus"; app: root; look: root.look } }
    Component { id: batteryTile;   BatteryTile   { tileId: "battery"; app: root; look: root.look } }
    Component { id: uptimeTile;     UptimeTile     { tileId: "uptime"; app: root; look: root.look } }
    Component { id: bluetoothTile;  BluetoothTile  { tileId: "bluetooth"; app: root; look: root.look } }
    Component { id: healthTile;     HealthTile     { tileId: "health"; app: root; look: root.look } }
}
