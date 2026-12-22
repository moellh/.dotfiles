#!/usr/bin/env python3
"""Derive themes/moellh-light.json from themes/moellh-dark.json.

The light theme is the dark theme with every color swapped through the tables
below, so both themes always cover the same keys and token rules. Edit the dark
theme (or the tables here), re-run this script, then ./install.sh.

    ./make-light.py [OUT]        # default OUT: themes/moellh-light.json

Running it overwrites OUT: change the light theme here, not in its JSON.

Design
- Neutrals: Obsidian light. Editor #ffffff, side bars and panel #f6f6f6,
  text #222222 (the exact inverse of the dark theme's #dddddd). Floating widgets
  are white with a border and a shadow, not a darker grey.
- Syntax: the Catppuccin Latte palette in the nvim config (ui.lua,
  color_overrides.latte uses these same values). Derived from the original
  nvim latte colors: darkened to about 5.8:1 contrast on white (several were
  3.2:1) and chroma raised by a quarter where sRGB allows it. Blue's hue moves
  from 248 to 254, toward the dark theme's blue, which allows more chroma.
- Accent: #0073ff, the Obsidian accent, the same in both themes.
- Terminal: the Catppuccin Latte ANSI colors that kitty uses in light mode.
- White overlays on black (hover, selection) become black overlays on white.
"""
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(HERE, "themes", "moellh-dark.json")
OUT = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, "themes", "moellh-light.json")

TEXT = "#222222"

# Syntax and status colors: dark pastel -> light counterpart, all >= 5.6:1 on
# #ffffff. Comments name the original nvim latte color each one comes from.
# Sapphire takes the dark theme's hue (blue, not teal) to stay apart from teal.
ACCENT = {
    "#f7dbd6": "#a84455",  # rosewater   nvim #cc7983
    "#f7c7c7": "#b13d46",  # flamingo    nvim #bb5d60
    "#fbb9ea": "#c30082",  # pink        nvim #d54597
    "#cba0fe": "#9530cb",  # mauve       nvim #a65fd5
    "#fc7fa4": "#b10021",  # red         nvim #b7242f
    "#f695a6": "#ca0052",  # maroon      nvim #db3e68
    "#ffad79": "#ac4900",  # peach       nvim #e46f2a
    "#fcde9a": "#875f00",  # yellow      nvim #bc8705
    "#94e58f": "#007722",  # green       nvim #1a8e32
    "#79e4d4": "#007366",  # teal        nvim #00a390
    "#69ddf1": "#00708a",  # sky         nvim #089ec0
    "#54c7f6": "#006f91",  # sapphire    nvim #0ea0a0, hue of dark #54c7f6
    "#82b1ff": "#0065c0",  # blue        nvim #017bca
    "#b1bbff": "#5e4edd",  # lavender    nvim #8584f7
    "#0073ff": "#0073ff",  # accent (Obsidian), unchanged
    "#1a82ff": "#0060d8",  # button hover: darker instead of lighter
    "#99bfff": "#0054a2",  # prominent extension button hover
    "#5b99ff": "#0065c0",  # gitlens remote branch marker -> blue
    "#67dc60": "#007722",  # gitlens upstream marker -> green
    "#aa6179": "#dc8b87",  # unverified breakpoint: muted red, lighter on white
    "#0e4148": "#beebf2",  # other find matches: dark teal -> pale cyan
    "#4d212f": "#ffd4df",  # current find match: dark rose -> pale rose
}

# Terminal: Catppuccin Latte, as kitty's Catppuccin-Latte.conf (dark uses Mocha).
TERMINAL = {
    "terminal.ansiBlack": "#5c5f77",
    "terminal.ansiBrightBlack": "#6c6f85",
    "terminal.ansiRed": "#d20f39",
    "terminal.ansiBrightRed": "#de293e",
    "terminal.ansiGreen": "#40a02b",
    "terminal.ansiBrightGreen": "#49af3d",
    "terminal.ansiYellow": "#df8e1d",
    "terminal.ansiBrightYellow": "#eea02d",
    "terminal.ansiBlue": "#1e66f5",
    "terminal.ansiBrightBlue": "#456eff",
    "terminal.ansiMagenta": "#ea76cb",
    "terminal.ansiBrightMagenta": "#fe85d8",
    "terminal.ansiCyan": "#179299",
    "terminal.ansiBrightCyan": "#2d9fa8",
    "terminal.ansiWhite": "#acb0be",
    "terminal.ansiBrightWhite": "#bcc0cc",
}

# Opaque neutrals: dark grey -> light grey, by role in the dark theme.
NEUTRAL = {
    "#000000": "#ffffff",  # editor, tabs, title and status bar, inputs
    "#111111": "#f6f6f6",  # side bar, panel, terminal, code blocks
    "#222222": "#ffffff",  # floating widgets (menus, hovers, quick input)
    "#333333": "#d4d4d4",  # widget and input borders
    "#555555": "#aaaaaa",  # dim icons, active indent guide
    "#777777": "#888888",  # line numbers, inactive tabs and activity items
    "#999999": "#777777",  # comments, punctuation, bracket match
    "#bbbbbb": "#666666",  # inlay hints, inactive panel titles
    "#dddddd": TEXT,       # text
    "#ffffff": "#000000",  # emphasized text on a selection
}

# Keys whose light value is not the table lookup of their dark value.
KEY = {
    # Text on solid accent backgrounds stays white.
    "activityBarBadge.foreground": "#ffffff",
    "button.foreground": "#ffffff",
    # Selected rows: a lighter accent tint, so black text stays readable.
    "editorSuggestWidget.selectedBackground": "#0073ff4d",
    "quickInputList.focusBackground": "#0073ff4d",
    # White overlays on black -> black overlays on white.
    "list.hoverBackground": "#0000000d",
    "list.activeSelectionBackground": "#0000001a",
    "list.focusBackground": "#0000001a",
    "list.inactiveSelectionBackground": "#0000001a",
    "list.focusAndSelectionBackground": "#00000026",
    "editor.selectionHighlightBackground": "#0000001a",
    "editor.wordHighlightBackground": "#0000001f",
    "editor.wordHighlightStrongBackground": "#0000001f",
    "peekViewResult.selectionBackground": "#0000001a",
    # Shadows and darkening overlays.
    "widget.shadow": "#00000029",
    "scrollbar.shadow": "#00000014",
    "walkThrough.embeddedEditorBackground": "#0000000a",
    "minimap.background": "#ffffff80",
    "editorInlayHint.background": "#ffffffbf",
    "editorInlayHint.parameterBackground": "#ffffffbf",
    "editorInlayHint.typeBackground": "#ffffffbf",
    "gitlens.gutterBackgroundColor": "#0000000d",
    # Fills for non-floating containers (a white fill would vanish on white).
    "commandCenter.background": "#f0f0f0",
    "debugToolBar.background": "#f6f6f6",
    "debugExceptionWidget.background": "#f6f6f6",
    "editorStickyScroll.background": "#f3f3f3",
    "editorStickyScrollHover.background": "#ebebeb",
    "notificationCenterHeader.background": "#f6f6f6",
    "peekViewResult.background": "#f6f6f6",
    "peekViewTitle.background": "#f0f0f0",
    "settings.dropdownBackground": "#f0f0f0",
    "settings.numberInputBackground": "#f0f0f0",
    "settings.textInputBackground": "#f0f0f0",
    "table.headerBackground": "#f0f0f0",
    "testing.messagePeekHeaderBackground": "#eeeeee",
    "testing.peekHeaderBackground": "#eeeeee",
    "badge.background": "#dddddd",
    "banner.background": "#dddddd",
    "checkbox.background": "#ffffff",
    "button.secondaryBackground": "#e0e0e0",
    "button.secondaryHoverBackground": "#d0d0d0",
    "inputOption.activeBackground": "#dddddd",
    "menu.selectionBackground": "#e8e8e8",
    "menubar.selectionBackground": "#e8e8e8",
    "merge.commonContentBackground": "#e8e8e8",
    "merge.commonHeaderBackground": "#cccccc",
    "dropdown.listBackground": "#ffffff",
    # Lines and separators: lighter than plain inversion, because dark lines
    # on white read stronger than light lines on black.
    "editorGroup.border": "#dddddd",
    "editorIndentGuide.background": "#e0e0e0",
    "tree.inactiveIndentGuidesStroke": "#e0e0e0",
    "tree.indentGuidesStroke": "#999999",
    "editorRuler.foreground": "#cccccc",
    "diffEditor.border": "#dddddd",
    "menu.separatorBackground": "#dddddd",
    "terminal.border": "#dddddd",
    "panelSection.border": "#e0e0e0",
    "sideBarSectionHeader.border": "#e0e0e0",
    "surface.border": "#e0e0e0",
    "editorGutter.commentRangeForeground": "#dddddd",
    "editorGutter.foldingControlForeground": "#888888",
    "checkbox.border": "#00000040",
    "commandCenter.border": "#0000001f",
    "commandCenter.inactiveBorder": "#0000001f",
    "statusBar.debuggingBorder": "#0000001f",
    "statusBar.noFolderBorder": "#0000001f",
    # Hover and active overlays.
    "commandCenter.activeBackground": "#00000012",
    "settings.focusedRowBackground": "#00000008",
    "statusBarItem.hoverBackground": "#00000012",
    "statusBarItem.prominentHoverBackground": "#00000012",
    "statusBarItem.activeBackground": "#00000024",
    "terminal.inactiveSelectionBackground": "#0000001f",
    "diffEditor.diagonalFill": "#00000026",
    "minimap.selectionHighlight": "#00000040",
    "minimap.selectionOccurrenceHighlight": "#00000040",
    "minimapSlider.background": "#0000001a",
    "minimapSlider.hoverBackground": "#0000002e",
    "minimapSlider.activeBackground": "#00000040",
    "scrollbarSlider.background": "#00000033",
    "scrollbarSlider.hoverBackground": "#00000047",
    "scrollbarSlider.activeBackground": "#00000059",
    "editorBracketMatch.background": "#0000000f",
    "editor.selectionHighlightBorder": "#00000026",
    "editorWhitespace.foreground": "#00000040",
    # Dim foregrounds.
    "commandCenter.foreground": "#555555",
    "commandCenter.inactiveForeground": "#555555",
    "disabledForeground": "#999999",
    "testing.iconSkipped": "#888888",
    "testing.iconSkipped.retired": "#888888",
    "peekViewTitleDescription.foreground": "#666666b3",
    **TERMINAL,
}


def convert(value, key=None):
    """Light counterpart of one dark color, alpha kept."""
    if key in KEY:
        return KEY[key]
    v = value.lower()
    base, alpha = v[:7], v[7:]
    if base in ACCENT:
        return ACCENT[base] + alpha
    if base in NEUTRAL:
        if alpha and base == "#000000":
            # Black overlays and shadows stay black; every one of them is in
            # KEY except the validation borders, which work as they are.
            return v
        if alpha and base in ("#555555", "#777777", "#999999", "#222222"):
            raise SystemExit(f"{key}: grey overlay {value} needs an entry in KEY")
        return NEUTRAL[base] + alpha
    raise SystemExit(f"{key or 'token'}: no light mapping for {value}")


def main():
    theme = json.load(open(SRC))
    theme["name"] = "Moellh Light"
    theme["type"] = "light"
    theme["colors"] = {k: convert(v, k) for k, v in theme["colors"].items()}
    for setting in theme.get("semanticTokenColors", {}).values():
        if isinstance(setting, dict) and "foreground" in setting:
            setting["foreground"] = convert(setting["foreground"])
    for rule in theme.get("tokenColors", []):
        s = rule.get("settings", {})
        for field in ("foreground", "background"):
            if field in s:
                s[field] = convert(s[field])
    unused = sorted(set(KEY) - set(theme["colors"]))
    if unused:
        raise SystemExit(f"KEY entries missing from the dark theme: {unused}")
    with open(OUT, "w") as f:
        json.dump(theme, f, indent=2, ensure_ascii=False)
        f.write("\n")
    print(f"Wrote {OUT} ({len(theme['colors'])} colors, {len(theme['tokenColors'])} token rules)")


if __name__ == "__main__":
    main()
