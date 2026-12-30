#!/usr/bin/env python3
"""Entfernt die SoftKeys-/SoftKeyAction-Nutzung aus den QML-Dateien.

Silica bringt SoftKeyAction und die angehaengte Eigenschaft SoftKeys erst ab
SailfishOS 5.2 mit. Auf 5.0 scheitert dadurch das Laden von BrowserPage.qml
komplett ("SoftKeyAction is not a type"), die Startseite wird nie erzeugt und
die Anwendung zeigt gar kein Fenster. Angehaengte Eigenschaften lassen sich in
QML nicht bedingt verwenden, deshalb werden die Stellen vor dem Bauen entfernt.
Wird nur aufgerufen, wenn das Target Silica den Typ nicht kennt.
"""
import re
import sys


def drop_blocks(text, type_name):
    """Entfernt 'TypeName { ... }'-Bloecke samt passender Klammerung."""
    out = text
    while True:
        m = re.search(r"\n[ \t]*" + re.escape(type_name) + r"[ \t]*\{", out)
        if not m:
            return out
        start = m.start()
        i = out.index("{", m.start())
        depth = 0
        while i < len(out):
            if out[i] == "{":
                depth += 1
            elif out[i] == "}":
                depth -= 1
                if depth == 0:
                    break
            i += 1
        end = i + 1
        while end < len(out) and out[end] in " \t":
            end += 1
        if end < len(out) and out[end] == "\n":
            end += 1
        out = out[:start] + "\n" + out[end:]


def drop_attached_bindings(text):
    """Entfernt 'SoftKeys.<name>: <ausdruck>'-Bindungen, auch mehrzeilige."""
    lines = text.split("\n")
    kept = []
    i = 0
    while i < len(lines):
        if re.match(r"^[ \t]*SoftKeys\.\w+[ \t]*:", lines[i]):
            indent = len(lines[i]) - len(lines[i].lstrip())
            i += 1
            # Fortsetzungszeilen der Bindung sind staerker eingerueckt.
            while i < len(lines) and lines[i].strip() and (
                    len(lines[i]) - len(lines[i].lstrip())) > indent:
                i += 1
            continue
        kept.append(lines[i])
        i += 1
    return "\n".join(kept)


REPLACEMENTS = [
    ("visible: !SoftKeys.active", "visible: true"),
    ('property var __inputMethodExtensions: ({ "softKeyBar": SoftKeys.active })',
     "property var __inputMethodExtensions: ({})"),
    ("""readonly property bool leftSoftKeyCloses: SoftKeys.active && !keypadClears
                                              && !webView.imOpened && !webView.canGoBack""",
     "readonly property bool leftSoftKeyCloses: false"),
]

for path in sys.argv[1:]:
    src = open(path).read()
    text = src
    for old, new in REPLACEMENTS:
        text = text.replace(old, new)
    text = drop_blocks(text, "SoftKeyAction")
    text = drop_attached_bindings(text)
    if "SoftKey" in text.replace("leftSoftKeyCloses", ""):
        leftover = [l for l in text.split("\n")
                    if "SoftKey" in l and "leftSoftKeyCloses" not in l]
        sys.exit("%s: SoftKeys nicht vollstaendig entfernt: %s" % (path, leftover))
    if text != src:
        open(path, "w").write(text)
        print("SoftKeys entfernt: %s" % path)
