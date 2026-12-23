# Translations (Markus 2026-12-23)

**Step 1 (in progress): make every visible text translatable.** Step 2: the languages – German first, then
French, Spanish, Italian, Portuguese (Brazil), US English. Names and their wordplay taglines stay English
(Avola, SLIDE, PTLA, Pulse).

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

**Done:** Terminal Table (German too) – the proof of the pipeline.
**To do (step 1):** Avola settings (~600 texts), Avola Center, Pulse, wallpaper, scripts' messages,
SLIDE and PTLA (Linux-Apps), PTLA's catalogue (~8,000 words – its own format), menu entries (.desktop).
**VM check of the proof:** set KDE's language to Deutsch, log out/in → the Terminal Table's tooltip is German.
