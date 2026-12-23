# Translations (Markus 2026-12-23)

**Languages (Markus 2026-12-23, for every Avola project):** British English (the base, in the code),
US English (`en_US` – only the spellings that differ: colour → color …), German (`de`), Italian (`it`),
French (`fr`), Spanish (`es`), Portuguese (Brazil, `pt_BR`), Hindi (`hi`), Simplified Chinese (`zh_CN`),
Russian (`ru`). **Names stay English everywhere, also inside translated sentences** (Markus 2026-12-23): Avola,
Pulse / PULSE, Avola Center, Avola Desktop, Avola Menu, Terminal Table, Boot Table, SLIDE, PTLA-portal / Portal,
Bootc Image Switcher – and the wordplay taglines ("Peek Under the Lovely System Engine", "Switch Lovely
Images Directly and Easily", "Portal To Lovely Apps"), which only work in English; also the small
"settings" under "Avola" on the bar button. Descriptive titles are translated ("Avola settings", "World clock").

**KDE first:** KDE's own translation system (KI18n / gettext). Avola follows the language set in KDE's
System Settings → Region & Language; no language switch of its own. A text without a translation shows in
English, so nothing breaks while a language is incomplete.

| Where | How a text is marked | Domain / file |
|---|---|---|
| Plasma widgets (QML) | `i18n("…")`, `i18nc("context", "…")`, `i18np("1 app", "%1 apps", n)` | `plasma_applet_<id>` |
| Avola Desktop wallpaper | the same | `plasma_wallpaper_org.avola.desktop` |
| Commands (bin/, libexec/) – what Settings shows after an action, notifications | Python `_t("… {name} …").format(name=…)`, bash `t "…"` / `tf "… %s …" "$x"` (printf: a literal % is `%%`) | `avola-shell` |
| SLIDE, PTLA (Linux-Apps) | Qt's `qsTr()`/`tr()`, `i18n/<app>_<lang>.ts` + compiled `.qm` built in (`tools/i18n.sh` there) | – |

Files: `po/<domain>.pot` = the template, made from the code; `po/<lang>/<domain>.po` = one language.

    tools/i18n.sh extract      # after changing texts: new templates
    tools/i18n.sh update       # bring each language up to date (new texts appear untranslated)
    tools/i18n.sh check        # errors + how much is translated
    tools/i18n.sh install DIR  # compile to DIR/<lang>/LC_MESSAGES/<domain>.mo

`install.sh` installs them to `/usr/share/locale` (the image build needs `msgfmt` from gettext);
`dev-install.sh` to `~/.local/share/locale`.

Rules for texts in code: whole sentences in one `i18n()` (no gluing pieces together – word order differs);
numbers with `%1` (`i18n("%1 px", v)`); short words that can mean two things get a context
(`i18nc("dock position", "Floating")`). Keep German in mind: about 30 % longer – rows of buttons need room.

Empty on purpose: a translation that must show nothing (Hindi/Chinese "In" before the reminder minutes –
the word order is "[25] min-in") is a zero-width space, because an empty one falls back to English.
`tools/i18n.sh extract` marks the texts `kde-format`, so `msgfmt -c` checks that every `%1` is kept.

**Done (all 9 languages):** Avola settings (278 texts), Avola Center (33), Pulse (25), Boot Table (7),
Terminal Table (4), Avola Desktop wallpaper settings (27).
Also done: widget names and descriptions (metadata.json `Name[xx]`), the .desktop entries, the commands'
messages (`avola-shell`, 216 texts; machine output that Settings parses – status, json, lists – and usage
lines stay English), SLIDE and PTLA (Linux-Apps).
**To do:** PTLA's catalogue (~8,000 words – its own format) and PTLA's backend progress lines.
Bash needs the language's locale installed (glibc ignores LANGUAGE in the C locale) – KDE's own
translations need it too, so a system set to German has it.
**VM check:** set KDE's language to Deutsch (or any of the others), log out/in → Avola settings, the Center,
Pulse and the tooltips are in that language.
