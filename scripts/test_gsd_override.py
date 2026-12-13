#!/usr/bin/env python3
"""GNOME Settings Daemon with the patches Ohio carries (tuna/gnome-settings-daemon.bst)."""

from pathlib import Path
import re
import unittest

ROOT = Path(__file__).resolve().parents[1]
ELEMENT = ROOT / "elements/tuna/gnome-settings-daemon.bst"
PATCHES = ROOT / "patches/gnome-settings-daemon"

class GsdOverrideTests(unittest.TestCase):
    def test_the_junction_replaces_gnome_build_metas_element(self) -> None:
        junction = (ROOT / "elements/gnome-build-meta.bst").read_text()
        self.assertIn("    core/gnome-settings-daemon.bst: tuna/gnome-settings-daemon.bst\n", junction)

    def test_the_element_builds_the_release_with_the_patch_queue(self) -> None:
        element = ELEMENT.read_text()
        self.assertRegex(
            element,
            r"url: https://download\.gnome\.org/sources/gnome-settings-daemon/\d+/gnome-settings-daemon-\d+\.\d+\.tar\.xz",
        )
        self.assertIn("- kind: patch_queue\n  path: patches/gnome-settings-daemon\n", element)

    def test_every_patch_says_where_it_stands_upstream(self) -> None:
        patches = sorted(PATCHES.glob("*.patch"))
        self.assertTrue(patches)
        for number, patch in enumerate(patches, 1):
            self.assertTrue(patch.name.startswith(f"{number:04d}-"), patch.name)
            self.assertRegex(
                patch.read_text(),
                r"\nUpstream-Status: (Submitted|Pending|Inappropriate|Accepted|Backport)",
                patch.name,
            )

    def test_keyboard_options_are_not_unrefd_when_missing(self) -> None:
        # g_settings_get_user_value() returns NULL with no explicit user
        # value, the normal fresh-login case (issue #184).
        text = "".join(p.read_text() for p in sorted(PATCHES.glob("*.patch")))
        self.assertIn("plugins/keyboard/gsd-keyboard-manager.c", text)
        self.assertTrue(re.search(r"^\+ +else\n\+ +g_variant_unref \(options\);$", text, re.M))
        self.assertTrue(re.search(r"^- +g_variant_unref \(options\);$", text, re.M))

if __name__ == "__main__":
    unittest.main()
