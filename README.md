# Pegel

Pegel shows the quota of your AI coding accounts in the KDE system tray. The fill level of the icon is the highest usage among the limits you selected. A click opens the account view. There you see the usage per limit and the time until the next reset. The mark in the bar shows how much of the time window has already passed.

## Getting started

Pegel needs [quota-axi](https://github.com/kunchenguid/quota-axi) and a Node version that suits it (at least 22.19 for quota-axi 0.1.69). If the program is missing, install it with `npm install -g quota-axi`. Pegel looks for it at the configured program path first, then in the search path of the desktop and finally in the search path of your login shell.

Open the AMD64 package that matches your Ubuntu version in the package installer. After that you find **Pegel** in the application menu. `pegel --hidden` starts it in the tray. Autostart can be turned on in the settings.

## Accounts and notifications

By default Pegel reads the output of `quota-axi --json --full` every five minutes. The percentages come from the reported limit windows. If a value is missing, Pegel shows a dash. After a read error the last successful reading stays visible together with its age. Old values do not count for the tray icon or the notifications.

Pegel recognises Claude profiles by their usual contents in `~/.claude` and `~/.claude-*`. You can add further folders in the settings and give accounts names of your own. If quota-axi reports an expired session for a secondary profile, the sign-in command it shows can be copied.

The settings open in a window of their own, with the pages General, Accounts, quota-axi and About Pegel. Changes apply at once; there is no OK button. In the settings you set the read interval, the kinds of limits that count and the warning threshold. Per account, limit and cycle Pegel reports reaching the threshold, a limit that is used up and its release after the reset. The first successful read serves as the baseline.

Each account has a colour for its badge. Pegel picks one from the provider name; the colour button next to the name field in the settings replaces it, and the reset button next to it brings the automatic colour back. Accounts you untick in the settings are not read. A provider whose accounts are all unticked is left out of the quota-axi call, and an unticked Claude profile is not handed to quota-axi. Two limits come from quota-axi: it always reads the default Claude profile `~/.claude` as long as any Claude account is ticked, and while a provider is left out, providers that a newer quota-axi adds only show up once every provider is ticked again. You can put your own SVG logos in `~/.local/share/pegel/icons/<provider>.svg`, for example `claude.svg`. Without a logo the provider's initial is shown. The settings are stored in `~/.config/pegel/pegel.conf`.

The buttons in the main window show icons and text, icons only or text only, as chosen under General in the settings. The default follows the desktop's toolbar style; on KDE that is `ToolButtonStyle` in the group `[Toolbar style]` of `~/.config/kdeglobals`, and Pegel picks up a change while it runs. When the labels do not fit beside the time of the last reading, all buttons show their icons only. About Pegel, in the settings and in the menu of the main window, names the version, the licence (GPL-3.0-or-later), the libraries in use and the projects Pegel builds on.

## Running from source

The build needs CMake, Ninja, a C++20 compiler, Qt 6.5 or later with Qt Quick, Linguist and Quick Test, KF6 Kirigami, StatusNotifierItem, DBusAddons, CoreAddons and I18n, and Kirigami Addons. The Ubuntu package list is in the [CI workflow](.github/workflows/ci.yml).

```sh
cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build build
./build/pegel
```

## Tests and packaging

```sh
node --test tests/*.test.mjs
ctest --test-dir build --output-on-failure
(cd build && cpack -G DEB)
```

GitHub builds no packages on its own. The [Package workflow](.github/workflows/package.yml) builds the `.deb` for Ubuntu 26.04 and 26.10 when it is started by hand, in the Actions tab or with `gh workflow run package.yml --ref <branch or tag>`. The packages are then attached to that run as artifacts.

`PEGEL_TEST_DESKTOP=kde` renders the screenshots with the Plasma platform theme and your own `kdeglobals`, and `PEGEL_TEST_LANGUAGE=de` in German; the other tests then fail on their texts. The UI tests use invented accounts, a temporary home directory and a D-Bus session of their own. The screenshots are then in `build/tests/ui/artifacts/`. `cmake --build build --target update_translations` updates the text catalogue for the German translation.

The presentation follows the herdr mod **quota** by Lakris2407 (MIT). The KDE integration follows [Hafen](https://github.com/bdgraue/Hafen). The quota data comes from quota-axi.
