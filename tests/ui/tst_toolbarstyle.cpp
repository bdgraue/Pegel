// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 Pegel contributors

// ToolbarStyle against the real Plasma platform theme: the KDE setting in kdeglobals decides how toolbar buttons
// show icon and text, and a change reaches a running Pegel through the D-Bus signal KDE sends.

#include "toolbarstyle.h"

#include <QApplication>
#include <QFile>
#include <QProcess>
#include <QSignalSpy>
#include <QTemporaryDir>
#include <QtTest>

namespace
{
// AbstractButton.Display
constexpr int IconOnly = 0;
constexpr int TextOnly = 1;
constexpr int TextBesideIcon = 2;
constexpr int TextUnderIcon = 3;

QTemporaryDir *configDir = nullptr;

void writeToolbarStyle(const QByteArray &value)
{
    QFile file(configDir->filePath(QStringLiteral("kdeglobals")));
    QVERIFY(file.open(QIODevice::WriteOnly | QIODevice::Truncate));
    file.write("[Toolbar style]\nToolButtonStyle=" + value + "\n");
}

void announceChange()
{
    // From another process, as System Settings sends it.
    QCOMPARE(QProcess::execute(QStringLiteral(PEGEL_DBUS_SEND),
                               {QStringLiteral("--session"), QStringLiteral("--type=signal"), QStringLiteral("/KToolBar"),
                                QStringLiteral("org.kde.KToolBar.styleChanged")}),
             0);
}

// The platform theme and Qt register their D-Bus match rules asynchronously after start, so a signal right after
// start can go unheard; System Settings only sends one when the user changes the setting. The test therefore repeats
// the signal until the change arrives.
void changeTo(const ToolbarStyle &style, const QByteArray &value, int display)
{
    writeToolbarStyle(value);
    for (int attempt = 0; attempt < 25; ++attempt) {
        announceChange();
        if (QTest::qWaitFor([&] { return style.display() == display; }, 200))
            return;
    }
    QCOMPARE(style.display(), display);
}
}

class TestToolbarStyle : public QObject
{
    Q_OBJECT
private Q_SLOTS:
    void followsTheDesktopSetting();
};

void TestToolbarStyle::followsTheDesktopSetting()
{
    // main() wrote TextUnderIcon before the application started.
    ToolbarStyle style;
    QCOMPARE(style.display(), TextUnderIcon);

    QSignalSpy changed(&style, &ToolbarStyle::displayChanged);
    changeTo(style, "TextOnly", TextOnly);
    changeTo(style, "NoText", IconOnly);
    changeTo(style, "TextBesideIcon", TextBesideIcon);
    QCOMPARE(changed.count(), 3);
}

int main(int argc, char *argv[])
{
    QTemporaryDir dir;
    if (!dir.isValid())
        qFatal("No temporary directory.");
    configDir = &dir;
    // The Plasma platform theme reads kdeglobals from here when the application starts.
    qputenv("XDG_CONFIG_HOME", dir.path().toUtf8());
    qputenv("QT_QPA_PLATFORM", "offscreen");
    qputenv("QT_QPA_PLATFORMTHEME", "kde");
    writeToolbarStyle("TextUnderIcon");
    QApplication app(argc, argv);
    TestToolbarStyle test;
    return QTest::qExec(&test, argc, argv);
}

#include "tst_toolbarstyle.moc"
