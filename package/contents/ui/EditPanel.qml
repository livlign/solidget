import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import QtQuick.Dialogs as Dialogs
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.plasmoid
import "../code/palette.js" as Palette

// Settings sheet over the live dashboard, in tabs. It wears the chosen style
// and theme itself (own controls, since Plasma's buttons can't take theme
// colors). Every change applies and saves immediately; the board behind is
// the preview.
GlassTile {
    id: panel
    required property var app

    // ---- Theme for the panel's own controls ----
    readonly property color pText: app.boardText
    readonly property color pAccent: app.accent("cpu")
    readonly property color pOnAccent: pAccent.hslLightness > 0.6 ? "#111111" : "#ffffff"
    readonly property bool pSharp: app.look.radius === 0
    readonly property real pRadius: pSharp ? 0 : Kirigami.Units.cornerRadius * 1.6
    readonly property int pBorder: app.look.bevel ? 2 : 1
    readonly property string pFont: app.look.fontFamily
    readonly property real gap: Kirigami.Units.largeSpacing
    // Plasma style: Plasma's own controls instead of the themed ones.
    readonly property bool stock: app.nativeStyle
    function tint(a) { return Qt.rgba(pText.r, pText.g, pText.b, a); }
    // Thin lines between rows, and the card under menus.
    readonly property color pLine: tint(0.12)
    readonly property color menuColor: Qt.tint(app.look.body, tint(0.04))

    property int tab: 0

    look: app.look
    solid: true
    showHeader: false
    accent: pAccent
    accent2: app.accent2("cpu")
    level: 0.3

    // Labels inside follow the theme's text color.
    Kirigami.Theme.inherit: false
    Kirigami.Theme.textColor: pText
    Kirigami.Theme.backgroundColor: app.look.body

    // ---- Building blocks -----------------------------------------------------

    component Hint: PlasmaComponents.Label {
        textFormat: Text.PlainText
        color: panel.pText
        opacity: 0.6
        font.pointSize: Kirigami.Theme.smallFont.pointSize
        wrapMode: Text.Wrap
        Layout.fillWidth: true
    }

    // A group of rows under a small muted title, closed by a thin line.
    // No card: the lines between rows do the grouping. Give it a border
    // (the update notice does) and it becomes a padded box instead.
    component Section: Rectangle {
        id: sec
        property string title
        property string hint
        default property alias content: inner.data
        readonly property bool boxed: border.width > 0
        Layout.fillWidth: true
        implicitHeight: secCol.implicitHeight + (boxed ? panel.gap * 2 : 0)
        radius: panel.pRadius
        color: "transparent"
        border.width: 0
        border.color: panel.pLine
        ColumnLayout {
            id: secCol
            anchors.fill: parent
            anchors.margins: sec.boxed ? panel.gap : 0
            spacing: Kirigami.Units.smallSpacing
            PlasmaComponents.Label {
                textFormat: Text.PlainText
                text: sec.title
                visible: text !== ""
                color: panel.pText
                opacity: 0.62
                font.family: panel.pFont || Kirigami.Theme.defaultFont.family
                font.pointSize: Kirigami.Theme.smallFont.pointSize
            }
            Hint { visible: sec.hint !== ""; text: sec.hint }
            ColumnLayout {
                id: inner
                Layout.fillWidth: true
                spacing: Kirigami.Units.smallSpacing
            }
            Rectangle {
                visible: !sec.boxed
                Layout.fillWidth: true
                implicitHeight: 1
                color: panel.pLine
            }
        }
    }

    // The controls below come in two builds: Plasma's own (the Plasma style,
    // where theme colors are the system's) and our own drawn ones, which can
    // wear any theme. Each is a small wrapper that loads one or the other.

    // Button, outlined. `primary` fills it with the accent (Done only);
    // `checked` (set by binding) outlines it in the accent.
    component SButton: Item {
        id: sb
        property string text
        property string iconName: ""
        property string tip: ""
        property bool primary: false
        property bool checked: false
        signal clicked()
        implicitWidth: sbLoader.implicitWidth
        implicitHeight: sbLoader.implicitHeight
        Loader {
            id: sbLoader
            anchors.fill: parent
            sourceComponent: panel.stock ? (sb.text === "" ? sbStockIcon : sbStock) : sbOwn
        }
        Component {
            id: sbStock
            PlasmaComponents.Button {
                text: sb.text
                icon.name: sb.iconName
                checked: sb.checked
                QQC2.ToolTip.text: sb.tip
                QQC2.ToolTip.visible: sb.tip !== "" && hovered
                QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
                onClicked: sb.clicked()
            }
        }
        Component {
            id: sbStockIcon
            PlasmaComponents.ToolButton {
                icon.name: sb.iconName
                checked: sb.checked
                QQC2.ToolTip.text: sb.tip
                QQC2.ToolTip.visible: sb.tip !== "" && hovered
                QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
                Accessible.name: sb.tip
                onClicked: sb.clicked()
            }
        }
        Component {
            id: sbOwn
            QQC2.AbstractButton {
                id: b
                readonly property bool filled: sb.primary
                text: sb.text
                hoverEnabled: true
                padding: Kirigami.Units.smallSpacing * 1.4
                leftPadding: Kirigami.Units.largeSpacing
                rightPadding: Kirigami.Units.largeSpacing
                opacity: enabled ? 1 : 0.4
                QQC2.ToolTip.text: sb.tip
                QQC2.ToolTip.visible: sb.tip !== "" && hovered
                QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
                Accessible.name: sb.text || sb.tip
                onClicked: sb.clicked()
                background: Rectangle {
                    radius: panel.pRadius
                    color: b.filled ? (b.hovered ? Qt.lighter(panel.pAccent, 1.12) : panel.pAccent)
                                    : panel.tint(b.hovered ? 0.08 : 0)
                    border.width: sb.checked && !b.filled ? Math.max(2, panel.pBorder) : panel.pBorder
                    border.color: b.filled ? Qt.darker(panel.pAccent, 1.35) : sb.checked ? panel.pAccent : panel.tint(0.2)
                }
                contentItem: RowLayout {
                    spacing: Kirigami.Units.smallSpacing
                    Item { Layout.fillWidth: true; visible: b.text !== "" }
                    Kirigami.Icon {
                        visible: sb.iconName !== ""
                        source: sb.iconName
                        color: b.filled ? panel.pOnAccent : panel.pText
                        isMask: true
                        Layout.preferredWidth: Kirigami.Units.iconSizes.small
                        Layout.preferredHeight: Kirigami.Units.iconSizes.small
                    }
                    PlasmaComponents.Label {
                        textFormat: Text.PlainText
                        visible: b.text !== ""
                        text: b.text
                        color: b.filled ? panel.pOnAccent : panel.pText
                        font.family: panel.pFont || Kirigami.Theme.defaultFont.family
                        font.weight: b.filled || sb.checked ? Font.DemiBold : Font.Normal
                        elide: Text.ElideRight
                    }
                    Item { Layout.fillWidth: true; visible: b.text !== "" }
                }
            }
        }
    }

    // On/off switch. Toggling sets `checked` and emits toggled(); the inner
    // control is re-bound afterwards so later outside changes still show.
    component SToggle: Item {
        id: tg
        property bool checked: false
        signal toggled()
        implicitWidth: tgLoader.implicitWidth
        implicitHeight: tgLoader.implicitHeight
        function flip(on, ctl) {
            tg.checked = on;
            tg.toggled();
            ctl.checked = Qt.binding(function () { return tg.checked; });
        }
        Loader {
            id: tgLoader
            anchors.fill: parent
            sourceComponent: panel.stock ? tgStock : tgOwn
        }
        Component {
            id: tgStock
            PlasmaComponents.Switch {
                id: sw
                checked: tg.checked
                onToggled: tg.flip(checked, sw)
            }
        }
        Component {
            id: tgOwn
            QQC2.AbstractButton {
                id: tgl
                checkable: true
                checked: tg.checked
                hoverEnabled: true
                implicitWidth: Kirigami.Units.gridUnit * 2.4
                implicitHeight: Kirigami.Units.gridUnit * 1.3
                onToggled: tg.flip(checked, tgl)
                background: Rectangle {
                    radius: panel.pSharp ? 0 : height / 2
                    color: tgl.checked ? panel.pAccent : panel.tint(tgl.hovered ? 0.28 : 0.2)
                    border.width: panel.pSharp ? panel.pBorder : 0
                    border.color: panel.tint(0.25)
                    Rectangle {
                        width: parent.height - 6; height: width
                        radius: panel.pSharp ? 0 : width / 2
                        y: 3
                        x: tgl.checked ? parent.width - width - 3 : 3
                        color: tgl.checked ? panel.pOnAccent : "#ffffff"
                        Behavior on x { NumberAnimation { duration: Kirigami.Units.shortDuration } }
                    }
                }
            }
        }
    }

    // One-line text field; edited() fires when editing finishes.
    component SField: Item {
        id: fld
        property string text
        property string placeholder
        signal edited(string value)
        implicitWidth: fldLoader.implicitWidth
        implicitHeight: fldLoader.implicitHeight
        function finish(input) {
            fld.edited(input.text.trim());
            input.text = Qt.binding(function () { return fld.text; });
        }
        Loader {
            id: fldLoader
            anchors.fill: parent
            sourceComponent: panel.stock ? fldStock : fldOwn
        }
        Component {
            id: fldStock
            PlasmaComponents.TextField {
                id: tf
                text: fld.text
                placeholderText: fld.placeholder
                onEditingFinished: fld.finish(tf)
            }
        }
        Component {
            id: fldOwn
            Rectangle {
                implicitHeight: Kirigami.Units.gridUnit * 1.9
                radius: panel.pRadius
                color: panel.tint(input.activeFocus ? 0.06 : 0)
                border.width: panel.pBorder
                border.color: input.activeFocus ? panel.pAccent : panel.tint(0.2)
                TextInput {
                    id: input
                    anchors.fill: parent
                    anchors.leftMargin: Kirigami.Units.largeSpacing
                    anchors.rightMargin: Kirigami.Units.largeSpacing
                    verticalAlignment: TextInput.AlignVCenter
                    text: fld.text
                    color: panel.pText
                    selectionColor: panel.pAccent
                    selectedTextColor: panel.pOnAccent
                    font: Kirigami.Theme.defaultFont
                    clip: true
                    onEditingFinished: fld.finish(input)
                }
                PlasmaComponents.Label {
                    textFormat: Text.PlainText
                    anchors.fill: input
                    verticalAlignment: Text.AlignVCenter
                    visible: input.text === "" && !input.activeFocus
                    text: fld.placeholder
                    color: panel.pText
                    opacity: 0.45
                    elide: Text.ElideRight
                }
            }
        }
    }

    // Pick one of a few options: the current one, and a small menu of them
    // all. Plasma style: Plasma's own dropdown.
    component Segmented: Item {
        id: seg
        property var options: []      // [{ value, text }]
        property var current
        signal picked(var value)
        readonly property int currentIndex: {
            for (var i = 0; i < options.length; i++)
                if (options[i].value === current) return i;
            return -1;
        }
        implicitWidth: segLoader.implicitWidth
        implicitHeight: segLoader.implicitHeight
        Loader {
            id: segLoader
            anchors.fill: parent
            sourceComponent: panel.stock ? segStock : segOwn
        }
        Component {
            id: segStock
            PlasmaComponents.ComboBox {
                model: seg.options
                textRole: "text"
                currentIndex: seg.currentIndex
                onActivated: (i) => seg.picked(seg.options[i].value)
            }
        }
        Component {
            id: segOwn
            QQC2.AbstractButton {
                id: segBtn
                hoverEnabled: true
                padding: Kirigami.Units.smallSpacing
                leftPadding: Kirigami.Units.smallSpacing * 2
                implicitHeight: Kirigami.Units.gridUnit * 1.7
                Accessible.role: Accessible.ComboBox
                Accessible.name: seg.currentIndex >= 0 ? seg.options[seg.currentIndex].text : ""
                onClicked: segPop.opened ? segPop.close() : segPop.open()
                background: Rectangle {
                    radius: panel.pRadius
                    color: panel.tint(segBtn.hovered || segPop.opened ? 0.08 : 0)
                }
                contentItem: RowLayout {
                    spacing: Kirigami.Units.smallSpacing
                    PlasmaComponents.Label {
                        textFormat: Text.PlainText
                        text: seg.currentIndex >= 0 ? seg.options[seg.currentIndex].text : ""
                        color: panel.pText
                        font.family: panel.pFont || Kirigami.Theme.defaultFont.family
                    }
                    Chevron { open: segPop.opened }
                }
                MenuPopup {
                    id: segPop
                    anchor: segBtn
                    Repeater {
                        model: seg.options
                        MenuRow {
                            required property var modelData
                            text: modelData.text
                            checked: seg.current === modelData.value
                            onClicked: { segPop.close(); seg.picked(modelData.value); }
                        }
                    }
                }
            }
        }
    }

    // The small ▾ after a value that opens a menu.
    component Chevron: Kirigami.Icon {
        property bool open: false
        source: open ? "go-up" : "go-down"
        color: panel.pText
        opacity: 0.55
        isMask: true
        Layout.preferredWidth: Kirigami.Units.iconSizes.small * 0.75
        Layout.preferredHeight: Kirigami.Units.iconSizes.small * 0.75
    }

    // A menu that drops from under its button, right edges lined up, and
    // stays inside the window.
    component MenuPopup: QQC2.Popup {
        id: mp
        property Item anchor
        default property alias content: mpCol.data
        y: anchor ? anchor.height + 2 : 0
        x: anchor ? anchor.width - width : 0
        margins: Kirigami.Units.smallSpacing
        padding: Kirigami.Units.smallSpacing / 2
        width: Math.max(anchor ? anchor.width : 0, Kirigami.Units.gridUnit * 7, mpCol.implicitWidth + padding * 2)
        background: Rectangle {
            radius: panel.pRadius
            color: panel.menuColor
            border.width: panel.pBorder
            border.color: panel.tint(0.2)
        }
        contentItem: ColumnLayout {
            id: mpCol
            spacing: 0
        }
    }

    // One choice in a menu; the one that's on gets a check.
    component MenuRow: QQC2.AbstractButton {
        id: mr
        hoverEnabled: true
        Layout.fillWidth: true
        padding: Kirigami.Units.smallSpacing
        leftPadding: Kirigami.Units.smallSpacing * 2
        implicitHeight: Kirigami.Units.gridUnit * 1.6
        Accessible.role: Accessible.MenuItem
        Accessible.name: text
        background: Rectangle {
            radius: panel.pRadius
            color: panel.tint(mr.hovered ? 0.08 : 0)
        }
        contentItem: RowLayout {
            spacing: Kirigami.Units.smallSpacing * 2
            PlasmaComponents.Label {
                textFormat: Text.PlainText
                text: mr.text
                color: panel.pText
                font.family: panel.pFont || Kirigami.Theme.defaultFont.family
                font.weight: mr.checked ? Font.DemiBold : Font.Normal
                Layout.fillWidth: true
            }
            Kirigami.Icon {
                source: "checkmark"
                color: panel.pAccent
                isMask: true
                opacity: mr.checked ? 1 : 0
                Layout.preferredWidth: Kirigami.Units.iconSizes.small
                Layout.preferredHeight: Kirigami.Units.iconSizes.small
            }
        }
    }

    // The panel's tabs: words spread evenly over a thin line; the open one
    // in full ink with the accent under it.
    component Tabs: Item {
        id: tabs
        property var options: []
        property var current
        signal picked(var value)
        implicitHeight: tabRow.implicitHeight
        Rectangle {
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
            height: 1
            color: panel.pLine
        }
        RowLayout {
            id: tabRow
            anchors { left: parent.left; right: parent.right }
            spacing: 0
            Repeater {
                model: tabs.options
                QQC2.AbstractButton {
                    id: tb
                    required property var modelData
                    readonly property bool on: tabs.current === modelData.value
                    Layout.fillWidth: true
                    Layout.preferredWidth: 1     // equal widths, whatever the words
                    hoverEnabled: true
                    padding: 0
                    implicitHeight: Kirigami.Units.gridUnit * 2.1
                    Accessible.role: Accessible.PageTab
                    Accessible.name: modelData.text
                    onClicked: tabs.picked(modelData.value)
                    background: Item {
                        Rectangle {
                            anchors.fill: parent
                            anchors.bottomMargin: 2
                            radius: panel.pRadius
                            color: panel.tint(tb.hovered && !tb.on ? 0.06 : 0)
                        }
                        Rectangle {
                            visible: tb.on
                            anchors { bottom: parent.bottom; horizontalCenter: parent.horizontalCenter }
                            width: Math.min(parent.width - Kirigami.Units.smallSpacing * 2, tbLabel.implicitWidth + Kirigami.Units.largeSpacing * 2)
                            height: 2
                            radius: panel.pSharp ? 0 : 1
                            color: panel.pAccent
                        }
                    }
                    contentItem: PlasmaComponents.Label {
                        id: tbLabel
                        textFormat: Text.PlainText
                        text: tb.modelData.text
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        color: panel.pText
                        opacity: tb.on ? 1 : tb.hovered ? 0.85 : 0.6
                        font.family: panel.pFont || Kirigami.Theme.defaultFont.family
                        font.weight: tb.on ? Font.DemiBold : Font.Normal
                        elide: Text.ElideRight
                    }
                }
            }
        }
    }

    // "Label ...... [control]" row, with a thin line above it.
    component SettingRow: Item {
        id: srow
        property string label
        property string hint
        property bool line: true
        default property alias control: slot.data
        Layout.fillWidth: true
        implicitWidth: srowLay.implicitWidth
        implicitHeight: Math.max(srowLay.implicitHeight + Kirigami.Units.smallSpacing * 3, Kirigami.Units.gridUnit * 2.2)
        Rectangle {
            visible: srow.line
            anchors { left: parent.left; right: parent.right; top: parent.top }
            height: 1
            color: panel.pLine
        }
        RowLayout {
            id: srowLay
            anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter }
            spacing: panel.gap
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0
                PlasmaComponents.Label {
                    textFormat: Text.PlainText
                    text: srow.label
                    color: panel.pText
                    font.family: panel.pFont || Kirigami.Theme.defaultFont.family
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                }
                Hint { visible: srow.hint !== ""; text: srow.hint }
            }
            Item {
                id: slot
                implicitWidth: childrenRect.width
                implicitHeight: childrenRect.height
            }
        }
    }

    // Mini tile drawn in a given style and theme, over a bit of wallpaper:
    // its corners, card, title mark, number and dial are the style's own.
    component Preview: Item {
        id: pv
        property string styleKey: "glass"
        property string themeKey: "plasma"
        readonly property var st: Palette.STYLES[styleKey]
        readonly property var th: Palette.THEMES[themeKey]
        readonly property bool plasmaFrame: st.plasmaFrame === true
        readonly property bool dark: th.dark === null ? panel.app.plasmaDark : th.dark
        readonly property color body: th.body || panel.app.plasmaBody
        readonly property color ink: th.text || panel.app.plasmaText
        readonly property color acc: panel.app.accentPair(themeKey, "cpu", plasmaFrame)[0]
        readonly property color acc2: panel.app.accentPair(themeKey, "cpu", plasmaFrame)[1]
        readonly property real s: Math.min(width, height)
        readonly property real cardR: plasmaFrame ? s * 0.06 : Math.min(s * 0.2, st.radius * s * 0.09)
        readonly property real alpha: th.opaque || st.bodyAlpha === 1 || st.bodyAlpha >= 0.97 ? 1
            : st.bodyAlpha === null ? 0.72 : typeof st.bodyAlpha === "object" ? (dark ? 0.45 : 0.7) : st.bodyAlpha
        readonly property string header: plasmaFrame ? "plain" : (st.header || "caps")
        implicitWidth: Kirigami.Units.gridUnit * 4
        implicitHeight: Kirigami.Units.gridUnit * 3

        // Wallpaper, so see-through styles look see-through.
        Rectangle {
            anchors.fill: parent
            radius: panel.pSharp ? 0 : Kirigami.Units.cornerRadius
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0; color: pv.dark ? Qt.darker(pv.acc, 2.6) : Qt.lighter(pv.acc, 1.7) }
                GradientStop { position: 1; color: pv.dark ? "#141726" : "#d8d2c8" }
            }
        }
        Item {
            id: pvCard
            anchors.fill: parent
            anchors.margins: pv.s * 0.11
            Rectangle {   // hard shadow (Pixel; Brutal in ink)
                visible: pv.st.hardShadow
                x: 3; y: 3; width: parent.width; height: parent.height
                color: pv.st.inkBorder ? pv.ink : Qt.rgba(0, 0, 0, 0.5)
            }
            Rectangle {   // Soft: light above, shade below
                visible: pv.st.raised === true
                x: -2; y: -2; width: parent.width; height: parent.height
                radius: pv.cardR
                color: Qt.rgba(1, 1, 1, pv.dark ? 0.08 : 0.9)
            }
            Rectangle {
                visible: pv.st.raised === true
                x: 3; y: 3; width: parent.width; height: parent.height
                radius: pv.cardR
                color: Qt.rgba(0, 0, 0, pv.dark ? 0.5 : 0.18)
            }
            Rectangle {   // soft shadow (Glass, Bento)
                visible: pv.st.shadow && !pv.st.hardShadow
                x: 0; y: pv.s * 0.03; width: parent.width; height: parent.height
                radius: pv.cardR
                color: Qt.rgba(0, 0, 0, pv.dark ? 0.35 : 0.12)
            }
            Rectangle {
                anchors.fill: parent
                radius: pv.cardR
                color: {
                    var c = pv.st.tint > 0 && !pv.th.opaque ? Qt.tint(pv.body, Qt.rgba(pv.acc.r, pv.acc.g, pv.acc.b, pv.st.tint)) : pv.body;
                    return Qt.rgba(c.r, c.g, c.b, pv.alpha);
                }
                border.width: pv.st.inkBorder ? 2 : pv.st.edge === "neon" ? 1.5
                    : pv.st.bevel ? 2 : (pv.st.border > 0 || pv.th.edge) && !pv.plasmaFrame ? 1 : 0
                border.color: pv.st.inkBorder ? pv.ink : pv.st.edge === "neon" ? pv.acc
                    : pv.th.edge ? pv.th.edge : pv.st.bevel ? Qt.rgba(1, 1, 1, 0.3)
                    : Qt.rgba(pv.ink.r, pv.ink.g, pv.ink.b, 0.14)
            }
            // Flat: the thick rule on top.
            Rectangle {
                visible: pv.header === "bar"
                width: parent.width; height: Math.max(2, pv.s * 0.035)
                color: pv.ink
            }
            // Title row: the color mark and a stand-in title.
            Row {
                x: pvCard.width * 0.12; y: pvCard.height * 0.14
                spacing: pv.s * 0.04
                Rectangle {
                    visible: pv.header !== "bar" && pv.header !== "quiet"
                    width: pv.s * (pv.header === "plain" ? 0.1 : 0.065); height: width
                    anchors.verticalCenter: parent.verticalCenter
                    radius: pv.header === "plain" ? width * 0.3 : pv.header === "rule" || pv.st.radius === 0 ? 0 : width / 2
                    color: pv.acc
                }
                Rectangle {
                    width: pvCard.width * (pv.header === "caps" ? 0.34 : 0.26)
                    height: Math.max(2, pv.s * (pv.header === "plain" ? 0.06 : 0.04))
                    anchors.verticalCenter: parent.verticalCenter
                    radius: pv.st.radius === 0 || pv.header === "rule" ? 0 : height / 2
                    color: Qt.rgba(pv.ink.r, pv.ink.g, pv.ink.b, pv.header === "plain" ? 0.8 : 0.45)
                }
            }
            Row {   // Instrument: the dashed line under the title
                visible: pv.header === "rule"
                x: pvCard.width * 0.12; y: pvCard.height * 0.32
                spacing: 2
                Repeater {
                    model: 9
                    Rectangle { width: 3; height: 1; color: Qt.rgba(pv.ink.r, pv.ink.g, pv.ink.b, 0.3) }
                }
            }
            // A big number in the style's own figures.
            PlasmaComponents.Label {
                textFormat: Text.PlainText
                x: pvCard.width * 0.12
                anchors.bottom: parent.bottom
                anchors.bottomMargin: pvCard.height * 0.08
                text: "23"
                color: pv.ink
                font.family: pv.st.font === "pixel" ? panel.app.pixelFontName
                           : pv.st.figures === "mono" ? "JetBrains Mono" : pv.st.figures === "round" ? "Manrope" : Kirigami.Theme.defaultFont.family
                font.pixelSize: pv.s * (pv.st.font === "pixel" ? 0.26 : 0.34)
                font.weight: pv.st.font === "pixel" || pv.plasmaFrame ? Font.Normal
                           : ({ hairline: Font.Thin, thin: Font.ExtraLight, regular: Font.Normal, semi: Font.DemiBold, bold: Font.Bold, heavy: Font.ExtraBold })[pv.st.figureWeight] || Font.Light
            }
            // Bar styles (Plasma, Flat, Pixel): a bar under the number.
            Row {
                visible: pv.st.gauge === "bar" || pv.st.gauge === "hp"
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.margins: pvCard.width * 0.1
                spacing: pv.st.gauge === "hp" ? 1 : 0
                Repeater {
                    model: pv.st.gauge === "hp" ? 5 : 1
                    Rectangle {
                        required property int index
                        width: pv.st.gauge === "hp" ? pv.s * 0.07 : pv.s * 0.38
                        height: Math.max(2, pv.s * 0.06)
                        radius: pv.st.roundCaps ? height / 2 : 0
                        color: pv.st.gauge === "hp" && index > 2 ? Qt.rgba(pv.ink.r, pv.ink.g, pv.ink.b, 0.15) : pv.acc
                    }
                }
            }
            // The dial: ring, blocks or ticks.
            Item {
                id: dial
                visible: pv.st.gauge !== "bar" && pv.st.gauge !== "hp"
                width: pv.s * 0.36; height: width
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.margins: pvCard.width * 0.1
                Rectangle {
                    visible: pv.st.meter === "ring" || pv.st.meter === "thick" || pv.st.meter === "hairline"
                    anchors.fill: parent
                    radius: width / 2
                    color: "transparent"
                    border.width: pv.st.meter === "hairline" ? 1 : Math.max(2, width * (pv.st.meter === "thick" ? 0.18 : 0.12))
                    border.color: pv.acc
                }
                Grid {
                    visible: pv.st.meter === "blocks"
                    anchors.centerIn: parent
                    columns: 3; spacing: 1
                    Repeater {
                        model: 9
                        Rectangle {
                            required property int index
                            width: dial.width * 0.28; height: width
                            color: index < 6 ? (index % 2 ? pv.acc2 : pv.acc) : Qt.rgba(pv.ink.r, pv.ink.g, pv.ink.b, 0.15)
                        }
                    }
                }
                Repeater {
                    model: pv.st.meter === "ticks" ? 11 : 0
                    Rectangle {
                        required property int index
                        readonly property real a: (135 + 27 * index) * Math.PI / 180
                        width: 1.5; height: dial.width * 0.22
                        x: dial.width / 2 + dial.width * 0.4 * Math.cos(a) - width / 2
                        y: dial.height / 2 + dial.width * 0.4 * Math.sin(a) - height / 2
                        rotation: a * 180 / Math.PI + 90
                        antialiasing: true
                        color: index < 5 ? pv.acc : Qt.rgba(pv.ink.r, pv.ink.g, pv.ink.b, 0.25)
                    }
                }
            }
        }
    }

    // A dropdown whose choices come with a picture: a look or style as a
    // tiny board, colors as a swatch. Any number fit; the list scrolls.
    // items: [{ key, name, hint, styleKey, themeKey }], or { header: "Dark" }
    // for a heading inside the list.
    component Picker: QQC2.AbstractButton {
        id: pk
        property var items: []
        property string currentKey: ""
        property string emptyText: ""
        property bool swatches: false      // colors: a swatch, not a board
        property bool plain: false         // just names
        signal picked(var item)
        readonly property int currentIndex: {
            for (var i = 0; i < items.length; i++)
                if (!items[i].header && items[i].key === currentKey) return i;
            return -1;
        }
        readonly property var current: currentIndex >= 0 ? items[currentIndex] : null
        hoverEnabled: true
        padding: Kirigami.Units.smallSpacing
        leftPadding: Kirigami.Units.smallSpacing * 2
        implicitHeight: Kirigami.Units.gridUnit * 1.7
        implicitWidth: Math.min(Kirigami.Units.gridUnit * 13, pkRow.implicitWidth + leftPadding + rightPadding)
        Accessible.role: Accessible.ComboBox
        Accessible.name: current ? current.name : emptyText
        onClicked: pkPop.opened ? pkPop.close() : pkPop.open()
        background: Rectangle {
            radius: panel.pRadius
            color: panel.tint(pk.hovered || pkPop.opened ? 0.08 : 0)
        }
        contentItem: RowLayout {
            id: pkRow
            spacing: Kirigami.Units.smallSpacing
            PickFace {
                item: pk.current
                plain: pk.plain
                swatches: pk.swatches
                emptyText: pk.emptyText
                Layout.fillWidth: true
            }
            Chevron { open: pkPop.opened }
        }
        QQC2.Popup {
            id: pkPop
            y: pk.height + 2
            x: pk.width - width
            width: Kirigami.Units.gridUnit * 13
            height: Math.min(pkList.contentHeight + padding * 2, Kirigami.Units.gridUnit * 20)
            margins: Kirigami.Units.smallSpacing    // stays inside the window
            padding: Kirigami.Units.smallSpacing / 2
            onOpened: if (pk.currentIndex >= 0) pkList.positionViewAtIndex(pk.currentIndex, ListView.Contain)
            background: Rectangle {
                radius: panel.pRadius
                color: panel.menuColor
                border.width: panel.pBorder
                border.color: panel.tint(0.2)
            }
            contentItem: ListView {
                id: pkList
                clip: true
                model: pk.items
                boundsBehavior: Flickable.StopAtBounds
                QQC2.ScrollBar.vertical: PlasmaComponents.ScrollBar { visible: pkList.contentHeight > pkList.height }
                delegate: QQC2.AbstractButton {
                    id: row
                    required property var modelData
                    readonly property bool isHead: modelData.header !== undefined
                    readonly property bool isCurrent: !isHead && modelData.key === pk.currentKey
                    width: ListView.view.width - (pkList.contentHeight > pkList.height ? Kirigami.Units.largeSpacing : 0)
                    enabled: !isHead
                    hoverEnabled: true
                    padding: Kirigami.Units.smallSpacing
                    leftPadding: Kirigami.Units.smallSpacing * 2
                    implicitHeight: isHead ? headLabel.implicitHeight + Kirigami.Units.smallSpacing * 2.5
                                           : Kirigami.Units.gridUnit * 1.8
                    Accessible.role: Accessible.MenuItem
                    Accessible.name: isHead ? modelData.header : modelData.name
                    QQC2.ToolTip.text: !isHead && modelData.hint ? modelData.hint : ""
                    QQC2.ToolTip.visible: hovered && QQC2.ToolTip.text !== ""
                    QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    onClicked: { pkPop.close(); pk.picked(modelData); }
                    background: Rectangle {
                        visible: !row.isHead
                        radius: panel.pRadius
                        color: panel.tint(row.hovered ? 0.08 : 0)
                    }
                    contentItem: Item {
                        PlasmaComponents.Label {
                            id: headLabel
                            visible: row.isHead
                            anchors.left: parent.left
                            anchors.bottom: parent.bottom
                            textFormat: Text.PlainText
                            text: row.isHead ? row.modelData.header : ""
                            color: panel.pText
                            opacity: 0.62
                            font.pointSize: Kirigami.Theme.smallFont.pointSize
                        }
                        PickFace {
                            visible: !row.isHead
                            anchors.fill: parent
                            item: row.isHead ? null : row.modelData
                            plain: pk.plain
                            swatches: pk.swatches
                            checked: row.isCurrent
                        }
                    }
                }
            }
        }
    }

    // One choice in a Picker: its tiny picture and its name.
    component PickFace: RowLayout {
        id: pf
        property var item: null
        property bool swatches: false
        property bool plain: false
        property bool checked: false
        property string emptyText: ""
        spacing: Kirigami.Units.smallSpacing * 2
        Preview {
            visible: !pf.plain && !pf.swatches && pf.item !== null
            styleKey: pf.item && pf.item.styleKey ? pf.item.styleKey : "glass"
            themeKey: pf.item && pf.item.themeKey ? pf.item.themeKey : "plasma"
            Layout.preferredWidth: Kirigami.Units.gridUnit * 1.7
            Layout.preferredHeight: Kirigami.Units.gridUnit * 1.2
        }
        Swatch {
            visible: !pf.plain && pf.swatches && pf.item !== null
            themeKey: pf.swatches && pf.item ? pf.item.key : "plasma"
            Layout.preferredWidth: Kirigami.Units.gridUnit * 2.1
            Layout.preferredHeight: Kirigami.Units.gridUnit * 1.1
        }
        PlasmaComponents.Label {
            textFormat: Text.PlainText
            text: pf.item ? pf.item.name : pf.emptyText
            color: panel.pText
            font.family: panel.pFont || Kirigami.Theme.defaultFont.family
            font.weight: pf.checked ? Font.DemiBold : Font.Normal
            elide: Text.ElideRight
            Layout.fillWidth: true
        }
        Kirigami.Icon {
            visible: pf.checked
            source: "checkmark"
            color: panel.pAccent
            isMask: true
            Layout.preferredWidth: Kirigami.Units.iconSizes.small
            Layout.preferredHeight: Kirigami.Units.iconSizes.small
        }
    }

    // A theme's card with dots of its first colors, like paint drops.
    component Swatch: Rectangle {
        id: sw
        property string themeKey: "plasma"
        readonly property var th: Palette.THEMES[themeKey]
        radius: panel.pRadius
        color: th.body || panel.app.plasmaBody
        border.width: 1
        border.color: panel.tint(0.15)
        Row {
            anchors.centerIn: parent
            spacing: -Kirigami.Units.gridUnit * 0.15
            Repeater {
                model: ["cpu", "gpu", "memory", "processes"]
                Rectangle {
                    required property string modelData
                    width: Kirigami.Units.gridUnit * 0.7; height: width
                    radius: panel.pSharp ? 0 : width / 2
                    color: panel.app.accentPair(sw.themeKey, modelData)[0]
                    border.width: 1
                    border.color: sw.color
                }
            }
        }
    }

    // One scrollable tab page.
    component Page: Flickable {
        id: page
        default property alias content: col.data
        clip: true
        contentWidth: width
        contentHeight: col.implicitHeight + panel.gap
        boundsBehavior: Flickable.StopAtBounds
        QQC2.ScrollBar.vertical: PlasmaComponents.ScrollBar { visible: page.contentHeight > page.height }
        ColumnLayout {
            id: col
            // Clear of the scrollbar, so switches at the right edge show.
            width: page.width - (page.contentHeight > page.height ? Kirigami.Units.gridUnit * 1.4 : 0)
            spacing: panel.gap * 1.6
        }
    }

    // ---- Layout ------------------------------------------------------------------

    ColumnLayout {
        anchors.fill: parent
        spacing: panel.gap

        // Header
        RowLayout {
            Layout.fillWidth: true
            PlasmaComponents.Label {
                textFormat: Text.PlainText
                text: i18n("Settings")
                color: panel.pText
                font.family: panel.pFont || Kirigami.Theme.defaultFont.family
                font.pixelSize: Kirigami.Theme.defaultFont.pixelSize * 1.15
                font.weight: Font.DemiBold
                Layout.fillWidth: true
            }
            SButton {
                text: i18n("Done")
                primary: true
                onClicked: panel.app.showSettings = false
            }
        }

        // A new version is out: say so on every tab, until "Later" (then
        // General → Updates can bring it back).
        Section {
            id: updateBanner
            visible: panel.app.updateNotice
            property bool notesOpen: false
            border.width: 1
            border.color: panel.pAccent
            readonly property string upgradeCommand: "sudo dnf upgrade solidget"   // guard: text only
            SettingRow {
                line: false
                label: i18n("Solidget %1 is out", panel.app.latestVersion)
                hint: panel.app.systemInstall
                    ? i18n("You have %1. Your package manager updates it: %2", panel.app.version, updateBanner.upgradeCommand)
                    : i18n("You have %1. Update it in Discover, or get it from the Releases page. Installed with install.sh? Run git pull, then ./install.sh.", panel.app.version)
                RowLayout {
                    spacing: Kirigami.Units.smallSpacing
                    SButton {
                        text: i18n("Later")
                        tip: i18n("Hide this until the next version")
                        onClicked: Plasmoid.configuration.updateDismissed = panel.app.latestVersion
                    }
                    SButton {
                        visible: panel.app.systemInstall
                        text: i18n("Copy")
                        tip: i18n("Copy the update command")
                        onClicked: panel.app.copyToClipboard(updateBanner.upgradeCommand)
                    }
                    // The notes, right here; the web page only when there
                    // are none to show.
                    SButton {
                        text: i18n("What's new")
                        checked: updateBanner.notesOpen
                        onClicked: if (panel.app.updateNotes.length) updateBanner.notesOpen = !updateBanner.notesOpen
                                   else panel.app.openReleases()
                    }
                }
            }
            ColumnLayout {
                visible: updateBanner.notesOpen
                Layout.fillWidth: true
                spacing: Kirigami.Units.smallSpacing
                Repeater {
                    model: updateBanner.notesOpen ? panel.app.updateNotes : []
                    RowLayout {
                        required property string modelData
                        Layout.fillWidth: true
                        spacing: Kirigami.Units.smallSpacing
                        PlasmaComponents.Label {
                            textFormat: Text.PlainText
                            text: "•"
                            color: panel.pAccent
                            Layout.alignment: Qt.AlignTop
                        }
                        PlasmaComponents.Label {
                            textFormat: Text.PlainText
                            text: modelData
                            color: panel.pText
                            wrapMode: Text.Wrap
                            Layout.fillWidth: true
                        }
                    }
                }
                SButton {
                    Layout.alignment: Qt.AlignRight
                    text: i18n("Release page")
                    iconName: "internet-services"
                    tip: i18n("The full notes and downloads, on GitHub")
                    onClicked: panel.app.openReleases()
                }
            }
        }

        // Tabs
        Tabs {
            Layout.fillWidth: true
            options: [
                { value: 0, text: i18n("Look") },
                { value: 1, text: i18n("Layout") },
                { value: 2, text: i18n("Tiles") },
                { value: 3, text: i18n("Personal") },
                { value: 4, text: i18n("General") }
            ]
            current: panel.tab
            onPicked: (v) => panel.tab = v
        }

        StackLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            currentIndex: panel.tab

            // ================= Look =================
            Page {
                id: lookPage
                // The ready-made look being worn, or null for a mix.
                readonly property var currentLook: {
                    if (panel.app.lookTweaked) return null;   // fine-tuned: a mix of its own
                    for (var i = 0; i < Palette.LOOKS.length; i++)
                        if (Palette.LOOKS[i].style === panel.app.styleId && Palette.LOOKS[i].theme === panel.app.themeId)
                            return Palette.LOOKS[i];
                    return null;
                }
                // Choices for the dropdowns, with Light and Dark headings.
                // Follow Plasma goes first: it's light or dark with the system.
                function grouped(list, themeOf) {
                    var out = [], heads = { light: i18n("Light"), dark: i18n("Dark") }, last = "";
                    Palette.byLightness(list, panel.app.plasmaBody.toString()).forEach(function (it) {
                        var d = Palette.THEMES[themeOf(it)].dark;
                        var g = d === null ? "" : d ? "dark" : "light";
                        if (g !== "" && g !== last) out.push({ header: heads[g] });
                        last = g || last;
                        out.push(it);
                    });
                    var follow = out.filter(function (it) { return !it.header && Palette.THEMES[themeOf(it)].dark === null; });
                    return follow.concat(out.filter(function (it) { return it.header || Palette.THEMES[themeOf(it)].dark !== null; }));
                }
                readonly property var lookItems: grouped(Palette.LOOKS.map(function (l) {
                    return { key: l.style + ":" + l.theme, name: l.name, styleKey: l.style, themeKey: l.theme, theme: l.theme,
                             hint: i18n("%1 style, %2 colors", Palette.STYLES[l.style].name, Palette.THEMES[l.theme].name) };
                }), function (it) { return it.theme; })
                readonly property var styleItems: Palette.STYLE_ORDER.map(function (k) {
                    // Each style shown in the colors it would get.
                    return { key: k, name: Palette.STYLES[k].name, hint: Palette.STYLES[k].hint, styleKey: k,
                             themeKey: Palette.STYLES[k].plasmaFrame ? "plasma" : panel.app.themeSetting };
                })
                readonly property var colorItems: grouped(Palette.THEME_ORDER.map(function (k) {
                    var dots = Palette.THEMES[k].dark === null ? i18n("Your system's colors and accent") : "";
                    return { key: k, theme: k, name: Palette.THEMES[k].name, hint: dots };
                }), function (it) { return it.theme; })
                // What's on now, with a way to try something new.
                RowLayout {
                    Layout.fillWidth: true
                    spacing: panel.gap
                    Preview {
                        styleKey: panel.app.styleId
                        themeKey: panel.app.themeId
                        Layout.preferredWidth: Kirigami.Units.gridUnit * 5
                        Layout.preferredHeight: Kirigami.Units.gridUnit * 3.5
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 0
                        PlasmaComponents.Label {
                            textFormat: Text.PlainText
                            text: lookPage.currentLook ? lookPage.currentLook.name : i18n("Your own mix")
                            color: panel.pText
                            font.family: panel.pFont || Kirigami.Theme.defaultFont.family
                            font.pixelSize: Kirigami.Theme.defaultFont.pixelSize * 1.25
                            font.weight: Font.DemiBold
                            Layout.fillWidth: true
                            elide: Text.ElideRight
                        }
                        Hint {
                            text: panel.app.nativeStyle ? Palette.STYLES.plasma.hint
                                : i18n("%1 style with %2 colors", Palette.STYLES[panel.app.styleId].name, Palette.THEMES[panel.app.themeId].name)
                        }
                    }
                    SButton {
                        text: i18n("Random")
                        tip: i18n("Wear a random style with random colors")
                        onClicked: {
                            var styles = Palette.STYLE_ORDER.filter(function (k) { return k !== "plasma" && k !== panel.app.styleId; });
                            var themes = Palette.THEME_ORDER.filter(function (k) { return k !== "plasma" && k !== panel.app.themeId; });
                            panel.app.applyLook(styles[Math.floor(Math.random() * styles.length)],
                                                themes[Math.floor(Math.random() * themes.length)]);
                        }
                    }
                }

                Section {
                    SettingRow {
                        label: i18n("Ready-made look")
                        Picker {
                            items: lookPage.lookItems
                            currentKey: lookPage.currentLook ? lookPage.currentLook.style + ":" + lookPage.currentLook.theme : ""
                            emptyText: i18n("None, mixed by hand")
                            onPicked: (it) => panel.app.applyLook(it.styleKey, it.themeKey)
                        }
                    }
                    SettingRow {
                        label: i18n("Style")
                        Picker {
                            items: lookPage.styleItems
                            currentKey: panel.app.styleId
                            onPicked: (it) => Plasmoid.configuration.style = it.key
                        }
                    }
                    SettingRow {
                        label: i18n("Colors")
                        hint: panel.app.nativeStyle ? i18n("The Plasma style uses your system's colors. Pick another style to use these.") : ""
                        Picker {
                            enabled: !panel.app.nativeStyle
                            opacity: enabled ? 1 : 0.5
                            swatches: true
                            items: lookPage.colorItems
                            currentKey: panel.app.themeSetting
                            onPicked: (it) => Plasmoid.configuration.theme = it.key
                        }
                    }
                }

                // The cards under any style (Bento with square, solid cards,
                // Glass without shadows…). Default keeps what the style has.
                Section {
                    title: i18n("Fine-tune the cards")
                    hint: panel.app.nativeStyle ? i18n("The Plasma style draws Plasma's own cards. Pick another style to fine-tune them.") : ""
                    ColumnLayout {
                        Layout.fillWidth: true
                        enabled: !panel.app.nativeStyle
                        opacity: enabled ? 1 : 0.5
                        spacing: Kirigami.Units.smallSpacing
                        SettingRow {
                            label: i18n("Corners")
                            Segmented {
                                options: [{ value: "", text: i18n("Default") }, { value: "square", text: i18n("Square") },
                                          { value: "small", text: i18n("Small") }, { value: "round", text: i18n("Round") }]
                                current: panel.app.lookTweaks.corners
                                onPicked: (v) => Plasmoid.configuration.lookCorners = v
                            }
                        }
                        SettingRow {
                            label: i18n("Card")
                            Segmented {
                                options: [{ value: "", text: i18n("Default") }, { value: "solid", text: i18n("Solid") },
                                          { value: "frosted", text: i18n("Frosted") }, { value: "clear", text: i18n("See-through") }]
                                current: panel.app.lookTweaks.surface
                                onPicked: (v) => Plasmoid.configuration.lookSurface = v
                            }
                        }
                        SettingRow {
                            label: i18n("Shadow")
                            Segmented {
                                options: [{ value: "", text: i18n("Default") }, { value: "none", text: i18n("None") },
                                          { value: "soft", text: i18n("Soft") }]
                                current: panel.app.lookTweaks.shadow
                                onPicked: (v) => Plasmoid.configuration.lookShadow = v
                            }
                        }
                        SettingRow {
                            label: i18n("Numbers")
                            Segmented {
                                options: [{ value: "", text: i18n("Default") }, { value: "light", text: i18n("Light") },
                                          { value: "regular", text: i18n("Regular") }, { value: "semi", text: i18n("Semibold") },
                                          { value: "bold", text: i18n("Bold") }]
                                current: panel.app.lookTweaks.weight
                                onPicked: (v) => Plasmoid.configuration.lookWeight = v
                            }
                        }
                        SettingRow {
                            visible: panel.app.lookTweaked
                            label: i18n("Back to the style's own cards")
                            SButton {
                                text: i18n("Reset")
                                onClicked: panel.app.resetLookTweaks()
                            }
                        }
                    }
                }
            }
            // ================= Layout =================
            Page {
                Section {
                    title: i18n("Arrange")
                    hint: i18n("Drag tiles to move them and drag a corner to resize. Reset goes back to the preset's automatic layout.")
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Kirigami.Units.smallSpacing
                        SButton {
                            Layout.fillWidth: true
                            visible: !panel.app.editing
                            iconName: "transform-move"
                            text: i18n("Edit layout")
                            onClicked: { panel.app.showSettings = false; panel.app.editing = true; }
                        }
                        SButton {
                            Layout.fillWidth: true
                            iconName: "edit-undo"
                            text: i18n("Reset layout")
                            tip: i18n("Back to the %1 preset", panel.app.presets[panel.app.currentPreset].name)
                            onClicked: panel.app.resetLayout()
                        }
                    }
                }

                Section {
                    title: i18n("Place on this screen")
                    Hint { visible: !panel.app.canPlace(); text: i18n("Placement works when Solidget is on the desktop.") }
                    GridLayout {
                        visible: panel.app.canPlace()
                        Layout.fillWidth: true
                        columns: panel.app.isPortrait ? 6 : 4
                        columnSpacing: Kirigami.Units.smallSpacing
                        rowSpacing: Kirigami.Units.smallSpacing
                        Repeater {
                            model: panel.app.placements
                            QQC2.AbstractButton {
                                id: placeButton
                                required property var modelData
                                Layout.fillWidth: true
                                Layout.preferredHeight: width * (panel.app.isPortrait ? 1.4 : 0.62)
                                hoverEnabled: true
                                onClicked: panel.app.place(modelData.r)
                                QQC2.ToolTip.text: modelData.name
                                QQC2.ToolTip.visible: hovered
                                QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
                                background: Rectangle {
                                    radius: panel.pSharp ? 0 : Kirigami.Units.cornerRadius
                                    color: panel.tint(placeButton.hovered ? 0.14 : 0.06)
                                    border.width: panel.pBorder
                                    border.color: panel.tint(0.15)
                                    Rectangle {
                                        readonly property real m: 3
                                        x: m + placeButton.modelData.r[0] * (parent.width - 2 * m)
                                        y: m + placeButton.modelData.r[1] * (parent.height - 2 * m)
                                        width: placeButton.modelData.r[2] * (parent.width - 2 * m)
                                        height: placeButton.modelData.r[3] * (parent.height - 2 * m)
                                        radius: panel.pSharp ? 0 : 2
                                        color: panel.pAccent
                                        opacity: placeButton.hovered ? 1 : 0.7
                                    }
                                }
                            }
                        }
                    }
                }

                Section {
                    title: i18n("Grid")
                    SettingRow {
                        label: i18n("Screen orientation")
                        Segmented {
                            options: [{ value: "auto", text: i18n("Auto") }, { value: "landscape", text: i18n("Landscape") }, { value: "portrait", text: i18n("Portrait") }]
                            current: panel.app.orientationSetting
                            onPicked: (v) => Plasmoid.configuration.orientation = v
                        }
                    }
                    SettingRow {
                        label: i18n("Tile size")
                        Segmented {
                            options: [
                                { value: "auto", text: i18n("Auto") },
                                { value: "compact", text: i18n("Small") },
                                { value: "comfortable", text: i18n("Medium") },
                                { value: "large", text: i18n("Large") },
                                { value: "huge", text: i18n("Extra large") }
                            ]
                            current: panel.app.density
                            onPicked: (v) => panel.app.setDensity(v)
                        }
                    }
                }

                Section {
                    title: i18n("Presets")
                    hint: i18n("Which tiles to show, in a ready-made arrangement.")
                    GridLayout {
                        Layout.fillWidth: true
                        columns: 2
                        columnSpacing: Kirigami.Units.smallSpacing
                        rowSpacing: Kirigami.Units.smallSpacing
                        Repeater {
                            model: panel.app.presetIds
                            SButton {
                                required property string modelData
                                Layout.fillWidth: true
                                text: panel.app.presets[modelData].name
                                tip: panel.app.presets[modelData].hint
                                checked: panel.app.currentPreset === modelData && !panel.app.customized
                                onClicked: panel.app.applyPreset(modelData)
                            }
                        }
                    }
                }
            }

            // ================= Tiles =================
            Page {
                Section {
                    title: i18n("Tiles")
                    hint: i18n("Show or hide tiles and pick their size in grid cells (columns × rows).")
                    Repeater {
                        model: panel.app.order

                        Rectangle {
                            id: row
                            required property string modelData
                            required property int index
                            readonly property bool available: panel.app.isAvailable(modelData)
                            readonly property bool shown: panel.app.hidden.indexOf(modelData) < 0
                            readonly property var choices: panel.app.spanChoices(modelData)
                            // Current size: on screen in a hand-edited layout, else the saved choice.
                            readonly property var cur: panel.app.manualRects && panel.app.boardRef && panel.app.boardRef.rectsById[modelData]
                                ? { w: panel.app.boardRef.rectsById[modelData].w, h: panel.app.boardRef.rectsById[modelData].h }
                                : panel.app.spans[modelData]
                            readonly property int match: {
                                if (cur === undefined) return 0;
                                if (typeof cur === "number") return cur + 1;
                                for (var i = 0; i < choices.length; i++)
                                    if (choices[i][0] === cur.w && choices[i][1] === cur.h) return i + 1;
                                return -1;
                            }

                            Layout.fillWidth: true
                            implicitHeight: rowLayout.implicitHeight + Kirigami.Units.smallSpacing * 3
                            color: "transparent"
                            Rectangle {
                                anchors { left: parent.left; right: parent.right; top: parent.top }
                                height: 1
                                color: panel.pLine
                            }

                            RowLayout {
                                id: rowLayout
                                anchors.fill: parent
                                spacing: Kirigami.Units.smallSpacing

                                Kirigami.Icon {
                                    source: panel.app.tileInfo[row.modelData].icon
                                    Layout.preferredWidth: Kirigami.Units.iconSizes.small
                                    Layout.preferredHeight: Kirigami.Units.iconSizes.small
                                    opacity: row.shown && row.available ? 1 : 0.4
                                }
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 0
                                    PlasmaComponents.Label {
                                        textFormat: Text.PlainText
                                        Layout.fillWidth: true
                                        text: panel.app.tileInfo[row.modelData].name
                                        color: panel.pText
                                        elide: Text.ElideRight
                                        opacity: row.shown && row.available ? 1 : 0.5
                                    }
                                    Hint { visible: !row.available; text: i18n("Not detected on this PC") }
                                }
                                // Size: click to step through Auto and the tile's sizes.
                                SButton {
                                    visible: row.shown && row.available
                                    Layout.preferredWidth: Kirigami.Units.gridUnit * 4
                                    text: row.match === 0 ? i18n("Auto")
                                        : row.match > 0 ? row.choices[row.match - 1][0] + " × " + row.choices[row.match - 1][1]
                                        : row.cur.w + " × " + row.cur.h
                                    tip: i18n("Click to change size")
                                    onClicked: {
                                        var next = (Math.max(0, row.match) + 1) % (row.choices.length + 1);
                                        if (next === 0) panel.app.setTileSpan(row.modelData, null);
                                        else panel.app.setTileSpan(row.modelData, { w: row.choices[next - 1][0], h: row.choices[next - 1][1] });
                                    }
                                }
                                SButton {
                                    visible: !panel.app.manualRects   // order only matters in the automatic layout
                                    iconName: "go-up"
                                    enabled: row.index > 0
                                    tip: i18n("Move up")
                                    onClicked: panel.app.moveTile(row.modelData, -1)
                                }
                                SButton {
                                    visible: !panel.app.manualRects
                                    iconName: "go-down"
                                    enabled: row.index < panel.app.order.length - 1
                                    tip: i18n("Move down")
                                    onClicked: panel.app.moveTile(row.modelData, 1)
                                }
                                SToggle {
                                    checked: row.shown && row.available
                                    enabled: row.available
                                    onToggled: panel.app.setTileShown(row.modelData, checked)
                                }
                            }
                        }
                    }
                }
            }

            // ================= Personal =================
            Page {
                Section {
                    title: i18n("Uptime")
                    hint: i18n("How long your PC has been on, over a scene. Tip: click the tile to try the next scene.")

                    SettingRow {
                        label: i18n("Scene")
                        Segmented {
                            options: [
                                { value: "sky", text: i18n("Sky") },
                                { value: "ticks", text: i18n("Ticks") },
                                { value: "binary", text: i18n("Binary") },
                                { value: "terminal", text: i18n("Terminal") },
                                { value: "pulse", text: i18n("Pulse") },
                                { value: "mood", text: i18n("Mood") },
                                { value: "orbit", text: i18n("Orbit") },
                                { value: "aurora", text: i18n("Aurora") },
                                { value: "image", text: i18n("Picture") },
                                { value: "plain", text: i18n("Plain") }
                            ]
                            current: panel.app.uptimeOptions.scene
                            onPicked: (v) => Plasmoid.configuration.uptimeScene = v
                        }
                    }

                    // The picture scene
                    ColumnLayout {
                        visible: panel.app.uptimeOptions.scene === "image"
                        Layout.fillWidth: true
                        spacing: Kirigami.Units.smallSpacing
                        RowLayout {
                            Layout.fillWidth: true
                            SButton {
                                Layout.fillWidth: true
                                iconName: "document-open"
                                text: panel.app.uptimeOptions.image ? i18n("Change picture…") : i18n("Choose a picture…")
                                onClicked: imagePicker.open()
                            }
                            SButton {
                                visible: panel.app.uptimeOptions.image !== ""
                                iconName: "edit-clear"
                                tip: i18n("Remove the picture")
                                onClicked: Plasmoid.configuration.uptimeImage = ""
                            }
                        }
                        Hint {
                            visible: panel.app.uptimeOptions.image !== ""
                            text: decodeURIComponent(panel.app.uptimeOptions.image.replace(/^file:\/\//, ""))
                            elide: Text.ElideMiddle
                            maximumLineCount: 1
                        }
                        SettingRow {
                            label: i18n("Picture")
                            Segmented {
                                options: [{ value: "fill", text: i18n("Fill") }, { value: "fit", text: i18n("Fit") }]
                                current: panel.app.uptimeOptions.fit
                                onPicked: (v) => Plasmoid.configuration.uptimeImageFit = v
                            }
                        }
                        SettingRow {
                            label: i18n("Darken")
                            Segmented {
                                options: [{ value: 0, text: "0" }, { value: 25, text: "25%" }, { value: 50, text: "50%" }, { value: 75, text: "75%" }]
                                current: panel.app.uptimeOptions.dim
                                onPicked: (v) => Plasmoid.configuration.uptimeImageDim = v
                            }
                        }
                        Dialogs.FileDialog {
                            id: imagePicker
                            title: i18n("Choose a picture")
                            nameFilters: [i18n("Pictures (*.png *.jpg *.jpeg *.webp *.gif *.bmp)")]
                            onAccepted: Plasmoid.configuration.uptimeImage = selectedFile.toString()
                        }
                    }

                    SettingRow {
                        label: i18n("Show as")
                        Segmented {
                            options: [{ value: "short", text: "3d 2h" }, { value: "long", text: i18n("Words") },
                                      { value: "clock", text: "74:12:05" }, { value: "days", text: i18n("Days") }]
                            current: panel.app.uptimeOptions.format
                            onPicked: (v) => Plasmoid.configuration.uptimeFormat = v
                        }
                    }
                    SettingRow {
                        label: i18n("Title")
                        SField {
                            width: Kirigami.Units.gridUnit * 9
                            text: Plasmoid.configuration.uptimeLabel
                            placeholder: i18n("Up for")
                            onEdited: (v) => Plasmoid.configuration.uptimeLabel = v.slice(0, 40)
                        }
                    }
                    SettingRow {
                        label: i18n("Font")
                        Picker {
                            plain: true
                            items: [""].concat(["pixel"], Qt.fontFamilies()).map(function (f) {
                                return { key: f, name: f === "" ? i18n("Same as the look") : f === "pixel" ? i18n("Pixel") : f };
                            })
                            currentKey: panel.app.uptimeOptions.font
                            onPicked: (it) => Plasmoid.configuration.uptimeFont = it.key
                        }
                    }
                    SettingRow {
                        label: i18n("Weight")
                        Segmented {
                            options: [{ value: "auto", text: i18n("Auto") }, { value: "light", text: i18n("Thin") },
                                      { value: "regular", text: i18n("Normal") }, { value: "bold", text: i18n("Bold") }]
                            current: panel.app.uptimeOptions.weight
                            onPicked: (v) => Plasmoid.configuration.uptimeWeight = v
                        }
                    }
                    SettingRow {
                        label: i18n("Size")
                        Segmented {
                            options: [{ value: "s", text: "S" }, { value: "m", text: "M" }, { value: "l", text: "L" }, { value: "xl", text: "XL" }]
                            current: panel.app.uptimeOptions.size
                            onPicked: (v) => Plasmoid.configuration.uptimeSize = v
                        }
                    }
                    SettingRow {
                        label: i18n("Color")
                        Segmented {
                            options: [{ value: "auto", text: i18n("Auto") }, { value: "light", text: i18n("Light") },
                                      { value: "dark", text: i18n("Dark") }, { value: "accent", text: i18n("Accent") }]
                            current: panel.app.uptimeOptions.color
                            onPicked: (v) => Plasmoid.configuration.uptimeColor = v
                        }
                    }
                    SettingRow {
                        label: i18n("Position")
                        Segmented {
                            options: [{ value: "top", text: i18n("Top") }, { value: "center", text: i18n("Middle") }, { value: "bottom", text: i18n("Bottom") }]
                            current: panel.app.uptimeOptions.align
                            onPicked: (v) => Plasmoid.configuration.uptimeAlign = v
                        }
                    }
                    SettingRow {
                        label: i18n("Show when it started")
                        SToggle {
                            checked: Plasmoid.configuration.uptimeShowBoot
                            onToggled: Plasmoid.configuration.uptimeShowBoot = checked
                        }
                    }
                    SettingRow {
                        label: i18n("Show your record")
                        hint: i18n("The longest your PC has stayed on.")
                        SToggle {
                            checked: Plasmoid.configuration.uptimeShowRecord
                            onToggled: Plasmoid.configuration.uptimeShowRecord = checked
                        }
                    }
                }

                Section {
                    title: i18n("Bluetooth")
                    hint: i18n("Your connected headphones, mice and keyboards with their batteries.")

                    SettingRow {
                        label: i18n("Names")
                        hint: panel.app.masked ? i18n("Hide personal info is on, so only the kind of device shows.") : ""
                        Segmented {
                            options: [{ value: "name", text: i18n("Device's own") }, { value: "kind", text: i18n("Kind") }]
                            current: panel.app.bluetoothOptions.names
                            onPicked: (v) => Plasmoid.configuration.bluetoothNames = v
                        }
                    }
                    SettingRow {
                        label: i18n("Colors")
                        Segmented {
                            options: [{ value: "accent", text: i18n("One") }, { value: "rainbow", text: i18n("Rainbow") },
                                      { value: "charge", text: i18n("By charge") }]
                            current: panel.app.bluetoothOptions.colors
                            onPicked: (v) => Plasmoid.configuration.bluetoothColors = v
                        }
                    }
                    SettingRow {
                        label: i18n("Warn when low")
                        hint: i18n("The device turns red and the tile glows.")
                        Segmented {
                            options: [{ value: 0, text: i18n("Never") }, { value: 10, text: "10%" },
                                      { value: 20, text: "20%" }, { value: 30, text: "30%" }]
                            current: panel.app.bluetoothOptions.low
                            onPicked: (v) => Plasmoid.configuration.bluetoothLow = v
                        }
                    }
                    SettingRow {
                        label: i18n("Title")
                        SField {
                            width: Kirigami.Units.gridUnit * 9
                            text: Plasmoid.configuration.bluetoothLabel
                            placeholder: i18n("Bluetooth")
                            onEdited: (v) => Plasmoid.configuration.bluetoothLabel = v.slice(0, 40)
                        }
                    }
                }

                Section {
                    title: i18n("Desk pet")
                    hint: i18n("Use the buttons on the tile to pet, feed, wash, clean up after, walk and play with it. Click the pet to pet it.")
                    SettingRow {
                        label: i18n("Pet")
                        Segmented {
                            options: [{ value: "dog", text: i18n("Poodle") }, { value: "cat", text: i18n("Cat") }]
                            current: panel.app.petKind
                            onPicked: (v) => Plasmoid.configuration.petKind = v
                        }
                    }
                    SettingRow {
                        label: i18n("Name")
                        SField {
                            width: Kirigami.Units.gridUnit * 9
                            text: Plasmoid.configuration.petName
                            placeholder: i18n("No name")
                            onEdited: (v) => Plasmoid.configuration.petName = v.slice(0, 24)
                        }
                    }
                    SettingRow {
                        label: i18n("Size")
                        Segmented {
                            options: [{ value: "s", text: i18n("Small") }, { value: "m", text: i18n("Medium") }, { value: "l", text: i18n("Large") }]
                            current: panel.app.petOptions.size
                            onPicked: (v) => Plasmoid.configuration.petSize = v
                        }
                    }
                    SettingRow {
                        label: i18n("Walks go to")
                        hint: i18n("Mix picks somewhere new each time. Weather goes out in the snow when it's snowing where you are.")
                        Segmented {
                            options: [{ value: "mix", text: i18n("Mix") }, { value: "auto", text: i18n("Weather") },
                                      { value: "grass", text: i18n("The park") }, { value: "snow", text: i18n("The snow") },
                                      { value: "sand", text: i18n("The beach") }]
                            current: panel.app.petOptions.ground
                            onPicked: (v) => Plasmoid.configuration.petGround = v
                        }
                    }
                    SettingRow {
                        label: i18n("Care buttons")
                        Segmented {
                            options: [{ value: "always", text: i18n("Always") }, { value: "hover", text: i18n("On hover") }, { value: "off", text: i18n("Off") }]
                            current: panel.app.petOptions.buttons
                            onPicked: (v) => Plasmoid.configuration.petButtons = v
                        }
                    }
                    SettingRow {
                        label: i18n("Needs looking after")
                        hint: i18n("Food, fun, baths and walks run down over time, only while it's on screen. Off: always happy.")
                        SToggle {
                            checked: Plasmoid.configuration.petNeeds
                            onToggled: Plasmoid.configuration.petNeeds = checked
                        }
                    }
                    SettingRow {
                        label: i18n("Furnished room")
                        hint: i18n("Off shows just the pet, like before.")
                        SToggle {
                            checked: Plasmoid.configuration.petRoom
                            onToggled: Plasmoid.configuration.petRoom = checked
                        }
                    }
                    SettingRow {
                        visible: Plasmoid.configuration.petRoom
                        label: i18n("Room")
                        hint: i18n("Nerd: a dark den with a desk setup, game covers and a server rack.")
                        Segmented {
                            options: [{ value: "cozy", text: i18n("Cozy") }, { value: "nerd", text: i18n("Nerd") }]
                            current: panel.app.petOptions.roomStyle
                            onPicked: (v) => Plasmoid.configuration.petRoomStyle = v
                        }
                    }
                }
            }

            // ================= General =================
            Page {
                Section {
                    title: i18n("Weather")
                    SettingRow {
                        label: i18n("Show weather on the clock")
                        SToggle {
                            id: weatherSwitch
                            checked: Plasmoid.configuration.weatherEnabled
                            onToggled: Plasmoid.configuration.weatherEnabled = checked
                        }
                    }
                    SField {
                        Layout.fillWidth: true
                        visible: weatherSwitch.checked
                        text: Plasmoid.configuration.weatherCity
                        placeholder: panel.app.shownPlace ? i18n("Automatic (%1)", panel.app.shownPlace) : i18n("City — leave empty for automatic")
                        onEdited: (v) => Plasmoid.configuration.weatherCity = v
                    }
                    Hint {
                        visible: weatherSwitch.checked
                        text: panel.app.weather.error !== "" ? panel.app.weather.error
                            : i18n("Location is guessed from your internet connection; type a city if it's off.")
                    }
                }

                Section {
                    title: i18n("World clocks")
                    hint: i18n("Up to 6 cities, separated by commas. Each name is looked up once to find its time zone.")
                    SField {
                        Layout.fillWidth: true
                        text: panel.app.worldClocks.map(function (c) { return c.name; }).join(", ")
                        placeholder: i18n("London, New York, Tokyo")
                        onEdited: (v) => panel.app.setWorldCities(v)
                    }
                }

                Section {
                    title: i18n("Focus timer")
                    SettingRow {
                        label: i18n("Focus / break")
                        Segmented {
                            options: [{ value: "25/5", text: "25 / 5" }, { value: "50/10", text: "50 / 10" }, { value: "15/3", text: "15 / 3" }]
                            current: Plasmoid.configuration.focusMinutes + "/" + Plasmoid.configuration.breakMinutes
                            onPicked: (v) => {
                                var p = v.split("/");
                                Plasmoid.configuration.focusMinutes = parseInt(p[0]);
                                Plasmoid.configuration.breakMinutes = parseInt(p[1]);
                                panel.app.focusReset();
                            }
                        }
                    }
                }

                Section {
                    title: i18n("Units")
                    SettingRow {
                        label: i18n("Clocks")
                        Segmented {
                            options: [{ value: "auto", text: i18n("Auto") }, { value: "12", text: i18n("12-hour") }, { value: "24", text: i18n("24-hour") }]
                            current: panel.app.clockFormat
                            onPicked: (v) => Plasmoid.configuration.clockFormat = v === "auto" ? "" : v
                        }
                    }
                    SettingRow {
                        label: i18n("Weather")
                        Segmented {
                            options: [{ value: false, text: "°C" }, { value: true, text: "°F" }]
                            current: panel.app.weatherFahrenheit
                            onPicked: (v) => Plasmoid.configuration.weatherUnit = v ? "f" : "c"
                        }
                    }
                    SettingRow {
                        label: i18n("PC temperatures")
                        Segmented {
                            options: [{ value: false, text: "°C" }, { value: true, text: "°F" }]
                            current: panel.app.useFahrenheit
                            onPicked: (v) => Plasmoid.configuration.sensorUnit = v ? "f" : "c"
                        }
                    }
                    SettingRow {
                        label: i18n("Sizes")
                        Segmented {
                            options: [{ value: false, text: "GiB" }, { value: true, text: "GB" }]
                            current: panel.app.decimalUnits
                            onPicked: (v) => Plasmoid.configuration.dataUnits = v ? "decimal" : "binary"
                        }
                    }
                    SettingRow {
                        label: i18n("Network speed")
                        Segmented {
                            options: [{ value: false, text: "MB/s" }, { value: true, text: "Mbps" }]
                            current: panel.app.networkBits
                            onPicked: (v) => Plasmoid.configuration.networkBits = v
                        }
                    }
                }

                // What's missing on this system, and how to get it.
                Section {
                    title: i18n("Refresh")
                    SettingRow {
                        label: i18n("Update readings")
                        hint: i18n("Every 2 seconds, Plasma redraws half as often and uses less CPU. Seconds on clocks then move in steps of 2.")
                        Segmented {
                            options: [{ value: 1, text: i18n("Every second") }, { value: 2, text: i18n("Every 2 s") }]
                            current: panel.app.tickSec
                            onPicked: (v) => Plasmoid.configuration.updateSeconds = v
                        }
                    }
                }

                Section {
                    id: sysCheck
                    title: i18n("System check")
                    readonly property var specs: panel.app.specs
                    readonly property bool helperOk: specs.cpu !== undefined
                    // Give the sensors a few seconds before calling them missing.
                    readonly property bool sensorsOk: panel.app.memTotal.value > 0 || panel.app.tick < 5
                    readonly property var missing: specs.check ? specs.check.missing : []
                    readonly property bool allGood: helperOk && sensorsOk && missing.length === 0

                    Hint {
                        text: sysCheck.specs.system
                            ? i18n("%1 · Plasma %2", sysCheck.specs.system.os, sysCheck.specs.system.plasma || "6")
                            : ""
                        visible: text !== ""
                    }
                    SettingRow {
                        visible: sysCheck.allGood
                        label: i18n("Everything's in place")
                        hint: i18n("All tiles have what they need.")
                    }
                    SettingRow {
                        visible: !sysCheck.helperOk && panel.app.tick > 5
                        label: i18n("Can't read your hardware")
                        hint: i18n("PC specs, fans and battery need python3. Install it, then restart Plasma.")
                    }
                    SettingRow {
                        visible: !sysCheck.sensorsOk
                        label: i18n("No live stats")
                        hint: i18n("CPU, memory and network numbers come from KDE's system monitor service. Install the \"ksystemstats\" package, then restart Plasma.")
                    }
                    Repeater {
                        model: sysCheck.missing
                        SettingRow {
                            required property var modelData
                            label: modelData.purpose
                            hint: modelData.install
                                ? i18n("Needs %1. To add it: %2", modelData.tool, modelData.install)
                                : i18n("Needs %1 from your distribution.", modelData.tool)
                            SButton {
                                visible: modelData.install !== ""
                                text: i18n("Copy")
                                tip: i18n("Copy the install command")
                                onClicked: panel.app.copyToClipboard(modelData.install)
                            }
                        }
                    }
                }

                Section {
                    title: i18n("Updates")
                    SettingRow {
                        label: i18n("Solidget %1", panel.app.version)
                        hint: panel.app.updateNotice ? i18n("Version %1 is out: see the top of Settings.", panel.app.latestVersion)
                            : panel.app.updateAvailable ? i18n("Version %1 is out.", panel.app.latestVersion)
                            : Plasmoid.configuration.updateCheck ? i18n("You have the latest version.") : ""
                        // Hidden with "Later": bring it back.
                        SButton {
                            visible: panel.app.updateAvailable && !panel.app.updateNotice
                            text: i18n("Show")
                            tip: i18n("Show the update notice again")
                            onClicked: Plasmoid.configuration.updateDismissed = ""
                        }
                    }
                    SettingRow {
                        label: i18n("Check for new versions")
                        hint: i18n("Once a day, asks GitHub for the latest version number. Nothing is installed by itself.")
                        SToggle {
                            checked: Plasmoid.configuration.updateCheck
                            onToggled: Plasmoid.configuration.updateCheck = checked
                        }
                    }
                }

                Section {
                    title: i18n("Settings button")
                    SettingRow {
                        label: i18n("Show when hovering")
                        hint: i18n("Off: right-click the widget and pick Configure Solidget to open Settings.")
                        SToggle {
                            checked: Plasmoid.configuration.settingsButton
                            onToggled: Plasmoid.configuration.settingsButton = checked
                        }
                    }
                }

                Section {
                    title: i18n("Privacy")
                    SettingRow {
                        label: i18n("Hide personal info")
                        hint: i18n("Computer name, network name, IP address, Bluetooth device names and weather location. Keep on to share screenshots safely.")
                        SToggle {
                            checked: Plasmoid.configuration.maskSensitive
                            onToggled: Plasmoid.configuration.maskSensitive = checked
                        }
                    }
                }
            }
        }
    }
}
