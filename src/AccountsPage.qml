// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Dialogs
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kirigamiaddons.formcard as FormCard
import "model.mjs" as Model

FormCard.FormCardPage {
    id: page
    required property var app
    // Accounts quota-axi is no longer asked about are missing from the report but must stay listed.
    readonly property var accounts: Model.knownLanes(app.report ? Model.rememberAccounts(app.parsed.accounts.value, app.report)
                                                                : app.parsed.accounts.value)
    readonly property var defaultNames: Model.laneNames(accounts, {})
    objectName: "accountsPage"
    title: qsTr("Accounts")

    function setShown(key, shown) {
        const hidden = app.parsed.hidden.value.slice()
        const index = hidden.indexOf(key)
        if (shown && index >= 0)
            hidden.splice(index, 1)
        else if (!shown && index < 0)
            hidden.push(key)
        // An account that is switched on again has to be read, one switched off no longer is.
        if (app.updateSetting("hidden", hidden))
            app.configChanged()
    }
    function setName(key, name) {
        const names = Object.assign({}, app.parsed.names.value)
        if (name.trim())
            names[key] = name.trim()
        else
            delete names[key]
        app.updateSetting("names", names)
    }
    function setColor(key, color) {
        const colors = Object.assign({}, app.parsed.laneColors.value)
        if (color)
            colors[key] = color
        else
            delete colors[key]
        app.updateSetting("laneColors", colors)
    }

    FormCard.FormCard {
        Layout.topMargin: Kirigami.Units.largeSpacing
        FormCard.FormSwitchDelegate {
            objectName: "showNotSetUpBox"
            text: qsTr("Show providers that are not set up")
            description: qsTr("%n provider(s) not set up", "", page.app.report ? Model.notSetUpCount(page.app.report) : 0)
            checked: page.app.settings.showNotSetUp
            onToggled: page.app.settings.showNotSetUp = checked
        }
    }

    Repeater {
        model: page.accounts
        ColumnLayout {
            id: account
            required property var modelData
            readonly property string key: modelData.key
            readonly property string chosenColor: page.app.parsed.laneColors.value[key] ?? ""
            Layout.fillWidth: true
            spacing: 0
            FormCard.FormHeader { title: page.defaultNames[account.key] ?? account.modelData.label }
            FormCard.FormCard {
                FormCard.FormSwitchDelegate {
                    objectName: "laneVisible:" + account.key
                    text: qsTr("Show and read")
                    checked: !page.app.parsed.hidden.value.includes(account.key)
                    onToggled: page.setShown(account.key, checked)
                }
                FormCard.FormDelegateSeparator {}
                FormCard.FormTextFieldDelegate {
                    objectName: "laneNameField:" + account.key
                    label: qsTr("Name")
                    placeholderText: page.defaultNames[account.key] ?? account.modelData.label
                    text: page.app.parsed.names.value[account.key] ?? ""
                    onEditingFinished: page.setName(account.key, text)
                }
                FormCard.FormDelegateSeparator {}
                FormCard.AbstractFormDelegate {
                    objectName: "laneColorButton:" + account.key
                    text: qsTr("Colour")
                    Accessible.description: qsTr("Colour of %1").arg(page.defaultNames[account.key] ?? account.modelData.label)
                    onClicked: {
                        colorPicker.key = account.key
                        colorPicker.selectedColor = Model.laneColor(account.modelData, page.app.parsed.laneColors.value)
                        colorPicker.open()
                    }
                    contentItem: RowLayout {
                        spacing: Kirigami.Units.largeSpacing
                        Controls.Label {
                            Layout.fillWidth: true
                            text: qsTr("Colour")
                        }
                        Rectangle {
                            objectName: "laneColorSwatch:" + account.key
                            implicitWidth: Kirigami.Units.iconSizes.smallMedium
                            implicitHeight: implicitWidth
                            radius: width / 2
                            color: Model.laneColor(account.modelData, page.app.parsed.laneColors.value)
                        }
                        Controls.ToolButton {
                            objectName: "laneColorReset:" + account.key
                            icon.name: "edit-undo"
                            display: Controls.AbstractButton.IconOnly
                            text: qsTr("Automatic colour")
                            Controls.ToolTip.text: text
                            Controls.ToolTip.visible: hovered
                            Controls.ToolTip.delay: Kirigami.Units.toolTipDelay
                            enabled: account.chosenColor !== ""
                            onClicked: page.setColor(account.key, "")
                        }
                    }
                }
            }
        }
    }

    ColorDialog {
        id: colorPicker
        objectName: "colorPicker"
        property string key: ""
        title: qsTr("Colour of %1").arg(page.defaultNames[key] ?? key)
        onAccepted: page.setColor(key, "#" + [selectedColor.r, selectedColor.g, selectedColor.b]
            .map(v => Math.round(v * 255).toString(16).padStart(2, "0")).join(""))
    }
}
