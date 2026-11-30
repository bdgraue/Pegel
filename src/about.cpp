// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 Pegel contributors

#include "about.h"

#include <KAboutData>
#include <QCoreApplication>

void setPegelAboutData(const QString &version)
{
    KAboutData about(QStringLiteral("pegel"),
                     QStringLiteral("Pegel"),
                     version,
                     QCoreApplication::translate("main", "AI coding quota of all your accounts, in the tray."),
                     KAboutLicense::GPL_V3,
                     QStringLiteral("© 2026 Pegel contributors"),
                     QCoreApplication::translate("main", "The quota figures come from quota-axi, which Pegel runs; Pegel itself contacts no provider."),
                     QStringLiteral("https://github.com/bdgraue/Pegel"),
                     "https://github.com/bdgraue/Pegel/issues");
    about.setLicense(KAboutLicense::GPL_V3, KAboutLicense::OrLaterVersions);
    // Registers on D-Bus as io.github.bdgraue.pegel.
    about.setOrganizationDomain("bdgraue.github.io");
    about.setDesktopFileName(QStringLiteral("io.github.bdgraue.Pegel"));
    about.addComponent(QStringLiteral("quota-axi"),
                       QCoreApplication::translate("main", "Reads the quota of the coding accounts; installed separately."),
                       QString(), QStringLiteral("https://github.com/kunchenguid/quota-axi"), KAboutLicense::MIT);
    about.addCredit(QStringLiteral("Lakris2407"),
                    QCoreApplication::translate("main", "The herdr mod quota, which the presentation follows (MIT)."));
    about.addCredit(QStringLiteral("Hafen"), QCoreApplication::translate("main", "The KDE integration follows Hafen."),
                    QString(), QStringLiteral("https://github.com/bdgraue/Hafen"));
    KAboutData::setApplicationData(about);
}
