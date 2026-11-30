// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 Pegel contributors

#pragma once

#include <QObject>
#include <QtQml/qqmlregistration.h>

// How toolbar buttons show icon and text, as set for the whole desktop (KDE: [Toolbar style] ToolButtonStyle in
// kdeglobals). Kirigami's ActionToolBar does not read it, so Pegel hands it on itself.
class ToolbarStyle : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    // A value of AbstractButton.Display: IconOnly, TextOnly, TextBesideIcon or TextUnderIcon.
    Q_PROPERTY(int display READ display NOTIFY displayChanged)
public:
    explicit ToolbarStyle(QObject *parent = nullptr);
    int display() const;
    // Reads the style again; public so that tests can call it after changing the desktop setting.
    Q_INVOKABLE void reload();

Q_SIGNALS:
    void displayChanged();

private Q_SLOTS:
    void desktopStyleChanged();

private:
    int m_display;
};
