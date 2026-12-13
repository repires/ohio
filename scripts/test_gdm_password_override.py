#!/usr/bin/env python3
"""GDM's password stack uses pam_oo7, never pam_gnome_keyring (ohio#190)."""

import re
import unittest

from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
ELEMENT = ROOT / "elements/bluefin/gdm-password.bst"
DEPS = ROOT / "elements/bluefin/deps.bst"


def installed_stack() -> str:
    text = ELEMENT.read_text()
    match = re.search(r"<<'EOF'\n(.*?)\n    EOF", text, re.S)
    assert match, "gdm-password element has no heredoc stack"
    return match.group(1)


class GdmPasswordOverrideTests(unittest.TestCase):
    def test_the_element_is_in_the_image_stack(self) -> None:
        self.assertIn("- bluefin/gdm-password.bst\n", DEPS.read_text())

    def test_the_element_stages_after_gnome_build_metas_gdm(self) -> None:
        text = ELEMENT.read_text()
        self.assertIn("- gnome-build-meta.bst:core/gdm.bst\n", text)
        self.assertIn("- /etc/pam.d/gdm-password\n", text)

    def test_the_stack_installs_to_the_pam_directory(self) -> None:
        text = ELEMENT.read_text()
        self.assertIn("%{sysconfdir}/pam.d/gdm-password", text)

    def test_the_stack_calls_pam_oo7(self) -> None:
        stack = installed_stack()
        self.assertRegex(stack, r"(?m)^\s*auth\s+optional\s+pam_oo7\.so$")
        self.assertRegex(stack, r"(?m)^\s*-password\s+optional\s+pam_oo7\.so use_authtok$")
        self.assertRegex(stack, r"(?m)^\s*session\s+optional\s+pam_oo7\.so auto_start$")

    def test_the_stack_never_names_pam_gnome_keyring(self) -> None:
        # Ohio ships pam_oo7.so, not pam_gnome_keyring.so; naming it makes
        # every GDM password reauthentication fail to load the module.
        self.assertNotIn("pam_gnome_keyring", installed_stack())


if __name__ == "__main__":
    unittest.main()
