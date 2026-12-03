// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import QtTest
import Pegel

TestCase {
    id: suite
    name: "Pegel"
    when: true
    property var win
    Component { id: mainComponent; Main {} }
    SignalSpy { id: notified; signalName: "notified" }
    function init() { fixture.reset() }
    function open() {
        win = createTemporaryObject(mainComponent, suite, {startHidden: false})
        verify(win)
        tryCompare(win, "loaded", true, 5000)
    }
    function named(name) {
        const obj = findChild(win.contentItem, name) ?? findChild(win, name)
        verify(obj, "Missing " + name)
        return obj
    }
    // Opens the settings window on one module and returns its page; settings apply without OK.
    function settingsPage(module) {
        const configuration = named("configuration")
        if (configuration.configViewItem)
            configuration.configViewItem.close()
        tryCompare(configuration, "configViewItem", null)
        win.openSettings(module)
        verify(configuration.configViewItem)
        // The about page is Kirigami Addons' own and has no object name; it is the only page with about data.
        const isModule = page => module === "about" ? page?.aboutData !== undefined : page?.objectName === module + "Page"
        tryVerify(() => isModule(configuration.configViewItem.pageStack.currentItem))
        return configuration.configViewItem.pageStack.currentItem
    }
    function inPage(page, name) {
        const obj = findChild(page, name)
        verify(obj, "Missing " + name)
        return obj
    }
    function setSwitch(page, name, checked) {
        const box = inPage(page, name)
        box.checked = checked
        box.toggled()
    }
    function setText(page, name, text) {
        const field = inPage(page, name)
        field.text = text
        field.editingFinished()
    }
    function readAgain() {
        win.refresh(true)
        tryCompare(win, "reading", false, 5000)
    }
    function test_accounts() {
        open()
        compare(named("laneName:claude/profile:aaa").text, "Claude · Default")
        compare(named("laneName:claude/profile:bbb").text, "Claude · work")
        compare(named("lanePlan:claude/profile:aaa").text, "Pro")
        compare(named("lanePlan:claude/profile:bbb").text, "Team")
        compare(named("percent:claude/profile:aaa:five_hour").text, "82 %")
        compare(named("percent:claude/profile:bbb:five_hour").text, "100 %")
        compare(named("percent:openrouter/default:credits").text, "—")
        compare(named("detail:openrouter/default:credits").text, "12.40 of 50.00 $")
        verify(!findChild(win.contentItem, "bar:openrouter/default:credits"))
        verify(named("lane:agy/default").opacity < 1)
        verify(named("laneAge:agy/default").text.includes("3 h ago"))
        compare(named("laneProblem:grok/default").text, "Session expired")
        verify(!findChild(win.contentItem, "lane:cursor/default"))
        compare(fixture.calls().length, 1)
        compare(fixture.calls()[0].env.QUOTA_AXI_CLAUDE_PROFILES, fixture.path("home/.claude") + ":" + fixture.path("home/.claude-work"))
        verify(!("CLAUDE_CONFIG_DIR" in fixture.calls()[0].env))
        // The lanes are laid out when the window is polished, which may come after the report has loaded.
        const list = named("list")
        for (let i = 0; i < 50 && !(list.contentHeight > list.height); i++) wait(100)
        verify(list.contentHeight > list.height, `content ${list.contentHeight}, viewport ${list.height}, window ${win.height}`)
        const tray = named("tray")
        compare(tray.fill, 1)
        compare(tray.warning, true)
        compare(tray.subtitle.split("\n")[0], "Claude · Default: 82 %")
    }
    function test_keeps_cards_on_reading() {
        open()
        const card = named("lane:claude/profile:aaa")
        const row = named("window:claude/profile:aaa:five_hour")
        // Equal data would leave the old model in place as well; a real reading brings new figures.
        const response = fixture.scenario()
        response.providers[0].windows[0].percentUsed = 83
        fixture.setResponse(response)
        readAgain()
        verify(named("lane:claude/profile:aaa") === card)
        verify(named("window:claude/profile:aaa:five_hour") === row)
        compare(named("percent:claude/profile:aaa:five_hour").text, "83 %")
    }
    function test_keeps_windows_of_unreadable_account() {
        open()
        const response = fixture.scenario()
        const account = response.providers[0]
        account.windows = []
        account.state = {status: "unavailable", error: "not running"}
        fixture.setResponse(response)
        readAgain()
        compare(named("percent:claude/profile:aaa:five_hour").text, "82 %")
        verify(named("detail:claude/profile:aaa:five_hour").text.length > 0)
        compare(named("laneProblem:claude/profile:aaa").text, "Not available: not running")
        verify(named("laneAge:claude/profile:aaa").text.startsWith("Reading from"))
        verify(named("lane:claude/profile:aaa").opacity < 1)
    }
    function test_failure() {
        open()
        fixture.failWith(3, "boom")
        readAgain()
        verify(named("errorBanner").visible)
        verify(named("errorBanner").text.includes("exit 3"))
        verify(named("errorBanner").text.includes("boom"))
        compare(named("percent:claude/profile:aaa:five_hour").text, "82 %")
    }
    function test_missing_program() {
        fixture.hideProgram(true)
        open()
        verify(named("errorBanner").text.includes("quota-axi was not found"))
        verify(named("errorBanner").text.includes("npm install -g quota-axi"))
        compare(named("tray").fill, -1)
        compare(named("tray").warning, true)
    }
    function test_unknown_version() {
        fixture.setResponse({schemaVersion: 7, providers: []})
        open()
        verify(named("errorBanner").text.includes("schema version 7"))
    }
    function test_no_parallel_read() {
        open()
        fixture.setDelayMs(250)
        named("tray").refreshRequested()
        win.refresh(true)
        win.refresh(true)
        tryCompare(win, "reading", false, 5000)
        compare(fixture.calls().length, 2)
    }
    function test_reads_on_show() {
        open()
        win.hide()
        win.lastAttemptAt -= 61000
        win.show()
        tryVerify(() => fixture.calls().length === 2)
        tryCompare(win, "reading", false)
    }
    function test_preferences() {
        open()
        const page = settingsPage("accounts")
        setText(page, "laneNameField:claude/profile:bbb", "Arbeit")
        setSwitch(page, "laneVisible:codex/default", false)
        setSwitch(page, "showNotSetUpBox", true)
        compare(named("laneName:claude/profile:bbb").text, "Claude · Arbeit")
        tryVerify(() => !findChild(win.contentItem, "lane:codex/default"))
        verify(named("lane:cursor/default"))
        const general = settingsPage("general")
        const interval = inPage(general, "intervalField")
        interval.value = 7
        compare(named("settings").refreshMinutes, 7)
        setSwitch(general, "kind:model", true)
        compare(JSON.parse(named("settings").kinds).model, true)
    }
    function test_account_colors() {
        open()
        // A colour read from a property stays bound to it in QML, so the test keeps the text.
        const automatic = String(named("laneBadge:claude/profile:bbb").color)
        compare(String(named("laneBadge:claude/profile:aaa").color), automatic)
        const page = settingsPage("accounts")
        inPage(page, "laneColorButton:claude/profile:bbb").clicked()
        const picker = inPage(page, "colorPicker")
        picker.selectedColor = "#a1b2c3"
        picker.accept()
        compare(String(named("laneBadge:claude/profile:bbb").color), "#a1b2c3")
        compare(String(named("laneBadge:claude/profile:aaa").color), automatic)
        compare(named("settings").laneColors, '{"claude/profile:bbb":"#a1b2c3"}')
        compare(String(inPage(page, "laneColorSwatch:claude/profile:bbb").color), "#a1b2c3")
        inPage(page, "laneColorReset:claude/profile:bbb").clicked()
        compare(String(named("laneBadge:claude/profile:bbb").color), automatic)
        compare(named("settings").laneColors, "{}")
    }
    function test_hidden_accounts_are_not_read() {
        open()
        const argsOf = call => call.args.join(" ")
        compare(argsOf(fixture.calls()[0]), "--json --full")
        let page = settingsPage("accounts")
        setSwitch(page, "laneVisible:agy/default", false)
        tryCompare(win, "reading", false)
        setSwitch(page, "laneVisible:claude/profile:bbb", false)
        tryVerify(() => fixture.calls().length === 3)
        tryCompare(win, "reading", false)
        compare(argsOf(fixture.calls()[2]), "--json --full --provider claude,codex,opencode-go,openrouter,grok,cursor")
        compare(fixture.calls()[2].env.QUOTA_AXI_CLAUDE_PROFILES, fixture.path("home/.claude"))
        verify(!win.report.lanes.some(l => l.provider === "agy"))
        page = settingsPage("accounts")
        compare(inPage(page, "laneVisible:agy/default").checked, false)
        setSwitch(page, "laneVisible:agy/default", true)
        tryCompare(win, "reading", false)
        setSwitch(page, "laneVisible:claude/profile:bbb", true)
        tryVerify(() => fixture.calls().length === 5)
        tryCompare(win, "reading", false)
        compare(argsOf(fixture.calls()[4]), "--json --full")
        verify(win.report.lanes.some(l => l.provider === "agy"))
    }
    function test_nothing_is_read_when_every_account_is_hidden() {
        open()
        fixture.setDelayMs(0)
        const page = settingsPage("accounts")
        for (const lane of win.report.lanes) {
            setSwitch(page, "laneVisible:" + lane.key, false)
            tryCompare(win, "reading", false)
        }
        const calls = fixture.calls().length
        win.refresh(true)
        tryCompare(win, "reading", false)
        compare(fixture.calls().length, calls)
        compare(win.report.lanes.length, 0)
        compare(win.readError, null)
    }
    function test_toolbar_buttons() {
        open()
        const shows = name => [named(name + "Icon").visible, named(name + "Label").visible]
        // Without the Plasma platform theme the desktop style is Qt's own; tst_toolbarstyle.cpp covers the KDE setting.
        compare(named("refreshButton").buttonStyle, ToolbarStyle.display)
        win.width = 600
        const page = settingsPage("general")
        setSwitch(page, "toolbarButtons:both", true)
        compare(named("settings").toolbarButtons, "both")
        compare(shows("refreshButton"), [true, true])
        compare(shows("settingsButton"), [true, true])
        // Too narrow for the labels: every button falls back to its icon, with the name as tooltip.
        win.width = 260
        tryCompare(named("refreshButton"), "buttonStyle", 0)
        compare(shows("settingsButton"), [true, false])
        compare(named("refreshButton").Accessible.name, "Refresh")
        setSwitch(page, "toolbarButtons:text", true)
        compare(shows("refreshButton"), [false, true])
        setSwitch(page, "toolbarButtons:icons", true)
        win.width = 600
        compare(shows("refreshButton"), [true, false])
    }
    function test_toolbar_setting_rejected() {
        fixture.setSetting("toolbarButtons", "huge")
        open()
        verify(win.settingErrors.includes("The setting toolbarButtons is unreadable and was ignored."))
        compare(named("refreshButton").buttonStyle, ToolbarStyle.display)
        compare(named("settings").toolbarButtons, "huge")
    }
    function test_about_from_menu() {
        open()
        named("aboutItem").triggered()
        const configuration = named("configuration")
        tryVerify(() => configuration.configViewItem?.pageStack.currentItem?.aboutData !== undefined)
    }
    function test_about() {
        open()
        const page = settingsPage("about")
        compare(page.aboutData.componentName, "pegel")
        compare(page.aboutData.displayName, "Pegel")
        compare(page.aboutData.licenses[0].spdx, "GPL-3.0+")
        compare(page.aboutData.components[0].name, "quota-axi")
    }
    function test_profiles() {
        open()
        const page = settingsPage("sources")
        setSwitch(page, "profile:" + fixture.path("home/.claude-work"), false)
        tryCompare(win, "reading", false)
        inPage(page, "profileAddField").text = "/srv/a:b"
        inPage(page, "profileAddButton").clicked()
        verify(inPage(page, "profileError").text.includes("colon"))
        inPage(page, "profileAddField").text = "/srv/team"
        inPage(page, "profileAddButton").clicked()
        tryCompare(win, "reading", false)
        const last = fixture.calls()[fixture.calls().length - 1]
        compare(last.env.QUOTA_AXI_CLAUDE_PROFILES, fixture.path("home/.claude") + ":/srv/team")
        verify(!findChild(win.contentItem, "lane:claude/profile:bbb"))
    }
    function test_all_profiles_disabled_with_legacy_default_lane() {
        fixture.setSetting("claudeDisabled", JSON.stringify([fixture.path("home/.claude"), fixture.path("home/.claude-work")]))
        const response = fixture.scenario()
        const account = response.providers[0]
        delete account.accountKey
        delete account.accountLocator
        response.providers = [account, response.providers[2]]
        fixture.setResponse(response)
        open()
        compare(win.report.lanes.map(lane => lane.provider), ["codex"])
    }
    function test_threshold_and_remedy() {
        open()
        named("copy:grok/default").clicked()
        compare(fixture.clipboard(), "grok")
        notified.target = named("tray")
        notified.clear()
        const response = fixture.scenario()
        response.providers[2].windows[1].percentUsed = 91
        const reset = new Date(win.report.lanes[2].windows[1].resetsAt).toISOString()
        response.providers[2].windows[1].resetsAt = reset
        fixture.setResponse(response)
        readAgain()
        verify(notified.signalArguments.some(args => args[0] === "Codex" && args[1] === "Week at 91 %"))
        notified.clear()
        readAgain()
        compare(notified.count, 0)
        notified.target = null
    }
    function test_broken_setting_preserved() {
        fixture.setSetting("hidden", "[oops")
        open()
        compare(win.settingErrors[0], "The setting hidden is unreadable and was ignored.")
        settingsPage("accounts")
        compare(named("settings").hidden, "[oops")
    }
    function test_artifacts() {
        open()
        waitForRendering(win.contentItem)
        grabImage(win.contentItem.parent).save(fixture.artifact("list.png"))
        win.width = 560
        waitForRendering(win.contentItem)
        grabImage(win.contentItem.parent).save(fixture.artifact("list-wide.png"))
        win.width = 340
        for (const module of ["general", "accounts", "sources", "about"]) {
            const page = settingsPage(module)
            const window = page.Window.window
            waitForRendering(window.contentItem)
            grabImage(window.contentItem).save(fixture.artifact("settings-" + module + ".png"))
            if (page.flickable.contentHeight > page.flickable.height) {
                page.flickable.contentY = page.flickable.contentHeight - page.flickable.height
                waitForRendering(window.contentItem)
                grabImage(window.contentItem).save(fixture.artifact("settings-" + module + "-end.png"))
            }
        }
    }
}
