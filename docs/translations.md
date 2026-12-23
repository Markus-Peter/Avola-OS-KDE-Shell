# Translations (Markus 2026-12-23)

**Languages (Markus 2026-12-23, for every Avola project):** British English (the base, in the code),
US English (`en_US` – only the spellings that differ: colour → color …), German (`de`), Italian (`it`),
French (`fr`), Spanish (`es`), Portuguese (Brazil, `pt_BR`), Hindi (`hi`), Simplified Chinese (`zh_CN`),
Russian (`ru`). Names and their wordplay taglines stay English (Avola, SLIDE, PTLA, PULSE – "Peek Under the
Lovely System Engine", the small "settings" under "Avola" on the bar button).

**KDE first:** KDE's own translation system (KI18n / gettext). Avola follows the language set in KDE's
System Settings → Region & Language; no language switch of its own. A text without a translation shows in
English, so nothing breaks while a language is incomplete.

| Where | How a text is marked | Domain / file |
|---|---|---|
| Plasma widgets (QML) | `i18n("…")`, `i18nc("context", "…")`, `i18np("1 app", "%1 apps", n)` | `plasma_applet_<id>` |
| Avola Desktop wallpaper | the same | `plasma_wallpaper_org.avola.desktop` |
| Scripts (bin/, libexec/) | still to come: gettext, domain `avola-shell` | |
| SLIDE, PTLA (Linux-Apps) | still to come: Qt's `qsTr` (already used) + `.ts`/`.qm` | |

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
**To do:** scripts' messages (bin/, libexec/), SLIDE and PTLA (Linux-Apps), PTLA's catalogue (~8,000
words – its own format), menu entries (.desktop), widget names (metadata.json).
**VM check:** set KDE's language to Deutsch (or any of the others), log out/in → Avola settings, the Center,
Pulse and the tooltips are in that language.
