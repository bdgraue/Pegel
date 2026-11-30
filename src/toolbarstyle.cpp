// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 Pegel contributors

#include "toolbarstyle.h"

#include <QApplication>
#include <QDBusConnection>
#include <QStyle>
#include <QTimer>

namespace
{
// Qt::ToolButtonStyle and AbstractButton.Display list the same four styles in the same order; FollowStyle has no
// Display counterpart.
int displayFor(int toolButtonStyle)
{
    switch (toolButtonStyle) {
    case Qt::ToolButtonIconOnly:
    case Qt::ToolButtonTextOnly:
    case Qt::ToolButtonTextBesideIcon:
    case Qt::ToolButtonTextUnderIcon:
        return toolButtonStyle;
    }
    qFatal("The style reported the tool button style %d, which names no fixed style.", toolButtonStyle);
}

int currentDisplay()
{
    return displayFor(QApplication::style()->styleHint(QStyle::SH_ToolButtonStyle));
}
}

ToolbarStyle::ToolbarStyle(QObject *parent)
    : QObject(parent)
    , m_display(currentDisplay())
{
    // The signal KDE sends when the setting changes; the Plasma platform theme rereads kdeglobals on it as well.
    QDBusConnection::sessionBus().connect(QString(), QStringLiteral("/KToolBar"), QStringLiteral("org.kde.KToolBar"),
                                          QStringLiteral("styleChanged"), this, SLOT(desktopStyleChanged()));
}

int ToolbarStyle::display() const
{
    return m_display;
}

void ToolbarStyle::reload()
{
    const int display = currentDisplay();
    if (display != m_display) {
        m_display = display;
        Q_EMIT displayChanged();
    }
}

void ToolbarStyle::desktopStyleChanged()
{
    // The platform theme updates its hint in its own handler of the same signal, which may run after this one.
    QTimer::singleShot(0, this, &ToolbarStyle::reload);
}
