// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import org.kde.kirigamiaddons.formcard as FormCard
import Pegel

// Settings apply as soon as they change; the window has no OK or Cancel.
FormCard.FormCardPage {
    id: page
    required property var app
    objectName: "generalPage"
    title: qsTr("General")

    FormCard.FormHeader { title: qsTr("Reading and notifications") }
    FormCard.FormCard {
        FormCard.FormSpinBoxDelegate {
            objectName: "intervalField"
            label: qsTr("Read every (minutes)")
            from: 1
            to: 60
            value: page.app.settings.refreshMinutes
            // valueModified is missing from older Kirigami Addons (Ubuntu 26.04), so the change is compared instead.
            onValueChanged: if (page.app.settings.refreshMinutes !== value) page.app.settings.refreshMinutes = value
        }
        FormCard.FormDelegateSeparator {}
        FormCard.FormSwitchDelegate {
            id: notify
            objectName: "notifyBox"
            text: qsTr("Notify")
            description: qsTr("When a limit reaches the threshold, is used up or is available again")
            checked: page.app.settings.notify
            onToggled: page.app.settings.notify = checked
        }
        FormCard.FormDelegateSeparator {}
        FormCard.FormSpinBoxDelegate {
            objectName: "thresholdField"
            label: qsTr("Notify at (%)")
            enabled: notify.checked
            from: 50
            to: 99
            value: page.app.settings.threshold
            // valueModified is missing from older Kirigami Addons (Ubuntu 26.04), so the change is compared instead.
            onValueChanged: if (page.app.settings.threshold !== value) page.app.settings.threshold = value
        }
    }

    FormCard.FormHeader { title: qsTr("Count for the tray icon and notifications") }
    FormCard.FormCard {
        Repeater {
            model: Object.keys(page.app.kindLabels)
            FormCard.FormCheckDelegate {
                required property string modelData
                objectName: "kind:" + modelData
                text: page.app.kindLabels[modelData]
                checked: !!page.app.parsed.kinds.value[modelData]
                onToggled: {
                    const kinds = Object.assign({}, page.app.parsed.kinds.value)
                    kinds[modelData] = checked
                    page.app.updateSetting("kinds", kinds)
                }
            }
        }
    }

    FormCard.FormHeader { title: qsTr("Buttons in the main window") }
    FormCard.FormCard {
        Repeater {
            model: [
                { value: "desktop", text: qsTr("Like the desktop"), description: qsTr("Follows the toolbar style set for the desktop") },
                { value: "both", text: qsTr("Icons and text"), description: "" },
                { value: "icons", text: qsTr("Icons only"), description: "" },
                { value: "text", text: qsTr("Text only"), description: "" }
            ]
            FormCard.FormRadioDelegate {
                required property var modelData
                objectName: "toolbarButtons:" + modelData.value
                text: modelData.text
                description: modelData.description
                checked: page.app.parsed.toolbarButtons.value === modelData.value
                onToggled: if (checked) page.app.settings.toolbarButtons = modelData.value
            }
        }
    }

    FormCard.FormHeader { title: qsTr("Session") }
    FormCard.FormCard {
        FormCard.FormCheckDelegate {
            objectName: "autostartBox"
            text: qsTr("Start with the session")
            checked: Launcher.autostart
            onToggled: if (Launcher.autostart !== checked) Launcher.autostart = checked
        }
    }
}
