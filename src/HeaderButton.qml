// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// One button of the main window's header. All of them share this so that they look alike; the KDE style paints
// text and icon of a ToolButton into its background, so this one carries no text property and draws its own.
Controls.ToolButton {
    id: button
    required property string label
    required property string iconName
    // A value of AbstractButton.Display.
    required property int buttonStyle
    property bool spinning: false
    // Width with icon and text beside it, whatever buttonStyle shows; the header uses it to decide when to fall
    // back to icons only.
    readonly property real fullWidth: leftPadding + rightPadding + Kirigami.Units.iconSizes.small
        + Kirigami.Units.smallSpacing + labelMetrics.advanceWidth

    Accessible.name: label
    Controls.ToolTip.text: label
    Controls.ToolTip.visible: hovered && buttonStyle === Controls.AbstractButton.IconOnly
    Controls.ToolTip.delay: Kirigami.Units.toolTipDelay

    TextMetrics {
        id: labelMetrics
        font: text.font
        text: button.label
    }
    contentItem: GridLayout {
        flow: button.buttonStyle === Controls.AbstractButton.TextUnderIcon ? GridLayout.TopToBottom : GridLayout.LeftToRight
        columnSpacing: Kirigami.Units.smallSpacing
        rowSpacing: 0
        Kirigami.Icon {
            id: icon
            objectName: button.objectName + "Icon"
            visible: button.buttonStyle !== Controls.AbstractButton.TextOnly
            source: button.iconName
            Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter
            Layout.preferredWidth: Kirigami.Units.iconSizes.small
            Layout.preferredHeight: Kirigami.Units.iconSizes.small
            RotationAnimator on rotation {
                running: button.spinning
                from: 0; to: 360; duration: 1000; loops: Animation.Infinite
                onRunningChanged: if (!running) icon.rotation = 0
            }
        }
        Controls.Label {
            id: text
            objectName: button.objectName + "Label"
            visible: button.buttonStyle !== Controls.AbstractButton.IconOnly
            text: button.label
            Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter
        }
    }
}
