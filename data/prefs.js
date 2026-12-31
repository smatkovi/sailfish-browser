user_pref("general.useragent.updates.enabled", true);
user_pref("gfx.compositor.external-window", true);
user_pref("gfx.compositor.clear-context", false);
user_pref("apz.allow_zooming", true);
user_pref("dom.meta-viewport.enabled", true);
user_pref("intl.locale.requested", "");
user_pref("browser.download.useDownloadDir", true);
user_pref("browser.download.dir", "~/Downloads");
// Without this the file picker never appears when a page opened in a
// background tab asks for a file (OpenRepos fix, thanks to pauligrinder).
user_pref("browser.disable_pickers_background_tabs", false);
// EmbedLite hat kein BrowserGlue; EmbedLiteAddons startet die
// WebExtension-Maschinerie und haengt hinter diesem Schalter.
user_pref("embedlite.addons.enabled", true);
