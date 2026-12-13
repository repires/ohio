#!/usr/bin/env python3
"""fusermount3 must ship setuid root so unprivileged users can mount FUSE
filesystems (tuna-os/ohio#161).

BuildStream staging strips suid bits from staged dependencies, so the
fuse3 copy in the image is 0755 and every unprivileged mount() fails with
EPERM. elements/tuna/bazaar.bst therefore depends on fuse3 explicitly and
reinstalls fusermount3 4755 from the staged sysroot, the same pattern
sudo-rs.bst uses for sudo.
"""
import unittest
from pathlib import Path

import yaml

ELEMENT = Path(__file__).resolve().parent.parent / "elements/tuna/bazaar.bst"


def load_element(path=ELEMENT):
    with open(path, encoding="utf-8") as f:
        return yaml.safe_load(f)


class BazaarFusermountTest(unittest.TestCase):
    def setUp(self):
        self.el = load_element()

    def test_fuse3_is_a_build_depend(self):
        depends = self.el.get("build-depends", [])
        self.assertTrue(
            any(d.endswith("components/fuse3.bst") for d in depends),
            f"fuse3.bst missing from build-depends: {depends}",
        )

    def test_fusermount3_installed_setuid(self):
        commands = self.el["config"]["install-commands"]
        matches = [
            c
            for c in commands
            if "fusermount3" in c and "-Dm4755" in c
        ]
        self.assertEqual(len(matches), 1, commands)
        self.assertIn('%{sysroot}%{bindir}/fusermount3', matches[0])
        self.assertIn('%{install-root}%{bindir}/fusermount3', matches[0])


if __name__ == "__main__":
    unittest.main()
