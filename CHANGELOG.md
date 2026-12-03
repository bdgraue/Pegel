# Changelog

## 0.1.7 · 3 December 2026

An account that cannot be read, for example because its app is not running, keeps the limits of its last reading on show, dimmed and with the time of that reading, so the reset times stay visible; before, only the error remained. These old limits count for neither the tray icon nor the notifications. A new reading updates the account cards in place instead of building them anew. quota-axi reporting the same limit window twice for one account is rejected as an invalid report.

## 0.1.6 · 30 November 2026

The settings let you choose how the buttons in the main window look: like the desktop, icons and text, icons only or text only. All header buttons now share one design, and when their labels do not fit, they all switch to icons together instead of moving into a menu one by one. The header shows only the time of the last reading, so it is no longer cut off; About Pegel is in the menu next to the buttons.

## 0.1.5 · 30 November 2026

The settings open in a window of their own with the pages General, Accounts, quota-axi and About Pegel, and apply every change at once. About Pegel shows the version, the licence, the libraries in use and the projects Pegel builds on. The toolbar follows the desktop's toolbar style (on KDE `[Toolbar style] ToolButtonStyle` in kdeglobals: icon only, text only, text beside or under the icon), also when it changes while Pegel runs; Refresh turns only its icon while a reading runs, and About Pegel sits in the overflow menu. The package now also depends on Kirigami Addons (FormCard, Settings, Components) and the CoreAddons QML module.

## 0.1.4 · 30 November 2026

Unticked accounts are no longer read. Pegel leaves a provider out of the quota-axi call once all its accounts are unticked and no longer hands unticked Claude profiles to quota-axi; the default Claude profile is still read while any Claude account is ticked. Unticked accounts stay in the settings so they can be ticked again, and changing the ticks reads at once.

## 0.1.3 · 29 November 2026

Each account's badge colour can be chosen in the settings, next to its name. Without a choice Pegel keeps the automatic colour of the provider. The package now depends on `qml6-module-qtquick-dialogs` for the colour dialog.

## 0.1.2 · 26 November 2026

A limit that is used up is reported once per cycle. Before, Pegel repeated the notification whenever the provider reported a slightly different reset time for the same cycle.

## 0.1.1 · 25 November 2026

The settings dialog keeps its right margin when a scrollbar appears. Profile folders, the path to quota-axi and autostart now come before the account list, and "Show providers that are not set up" sits directly above it. README, changelog, CI step names and the design documents are in English.

## 0.1.0 · 24 November 2026

First release as a KDE tray app. Pegel shows the quota reported by quota-axi per account, with reset times, pace and warnings. Several Claude profiles can be shown and named separately.
