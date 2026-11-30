// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kirigamiaddons.formcard as FormCard
import Pegel
import "model.mjs" as Model

FormCard.FormCardPage {
    id: page
    required property var app
    property string profileError: ""
    readonly property var folders: Model.claudeProfiles(Quota.claudeCandidates(app.parsed.claudeManual.value), []).dirs
    objectName: "sourcesPage"
    title: qsTr("quota-axi")

    function setFolder(path, used) {
        const disabled = app.parsed.claudeDisabled.value.slice()
        const index = disabled.indexOf(path)
        if (used && index >= 0)
            disabled.splice(index, 1)
        else if (!used && index < 0)
            disabled.push(path)
        if (app.updateSetting("claudeDisabled", disabled))
            app.configChanged()
    }
    function addFolder() {
        const path = addField.text.trim()
        if (!path)
            return
        const discovered = Model.claudeProfiles(Quota.claudeCandidates([path]), [])
        if (discovered.rejected.length) {
            profileError = discovered.rejected[0].reason
            return
        }
        profileError = ""
        addField.text = ""
        const manual = app.parsed.claudeManual.value
        if (!manual.includes(path) && app.updateSetting("claudeManual", manual.concat([path])))
            app.configChanged()
    }

    FormCard.FormHeader { title: qsTr("Program") }
    FormCard.FormCard {
        FormCard.FormTextFieldDelegate {
            objectName: "quotaPathField"
            label: qsTr("Path to quota-axi")
            placeholderText: qsTr("found automatically")
            text: page.app.settings.quotaPath
            onEditingFinished: {
                const path = text.trim()
                if (page.app.settings.quotaPath !== path) {
                    page.app.settings.quotaPath = path
                    page.app.configChanged()
                }
            }
        }
    }

    FormCard.FormHeader { title: qsTr("Claude profile folders") }
    FormCard.FormCard {
        Repeater {
            model: page.folders
            FormCard.FormCheckDelegate {
                required property string modelData
                objectName: "profile:" + modelData
                text: modelData
                checked: !page.app.parsed.claudeDisabled.value.includes(modelData)
                onToggled: page.setFolder(modelData, checked)
            }
        }
        FormCard.FormDelegateSeparator {}
        FormCard.AbstractFormDelegate {
            background: null
            contentItem: RowLayout {
                Controls.TextField {
                    id: addField
                    objectName: "profileAddField"
                    Layout.fillWidth: true
                    placeholderText: qsTr("Further folder")
                    onAccepted: page.addFolder()
                }
                Controls.Button {
                    objectName: "profileAddButton"
                    text: qsTr("Add folder")
                    icon.name: "list-add"
                    onClicked: page.addFolder()
                }
            }
        }
        FormCard.FormTextDelegate {
            objectName: "profileError"
            visible: text.length > 0
            text: page.profileError
            textItem.color: Kirigami.Theme.negativeTextColor
        }
    }
}
