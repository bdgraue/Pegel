// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 Pegel contributors
#pragma once

#include <QString>

// Sets application name, display name, version, organisation domain and desktop file name, and fills the about page
// in the settings. Call it after the translator is installed, so that its texts are translated.
void setPegelAboutData(const QString &version);
