kind: manual

# Ohio override of gnome-build-meta's /etc/pam.d/gdm-password (GBM
# core/gdm.bst, files/gdm/gdm-password.pam).
#
# WHY:
# Ohio ships oo7 as its secret-service provider, not gnome-keyring. A
# gdm-password stack that names pam_gnome_keyring.so makes GDM fail to
# load that module on every password reauthentication (lock screen,
# resume), because the image has no such module — pam_oo7.so is the
# provider it ships (issue #190). GBM's pinned stack already calls
# pam_oo7 only; this element pins that stack in Ohio's own tree so a
# future GBM track bump cannot silently reintroduce a
# pam_gnome_keyring.so line, and scripts/test_gdm_password_override.py
# fails the suite if the installed stack ever names it again.
#
# OVERRIDE MECHANICS:
# Depends on core/gdm.bst so this element stages after GBM's stock file
# and wins the compose overlap; overlap-whitelist silences the expected
# overlap warning. The file lands in %{sysconfdir}/pam.d, matching
# bluefin/password-auth.bst.
#
# Exit condition: drop this element once the GBM pin is covered by an
# upstream check that the gdm-password stack never names a module the
# image does not ship. Re-check at every GBM bump that the stack below
# still matches GBM's files/gdm/gdm-password.pam.

public:
  bst:
    overlap-whitelist:
    - /etc/pam.d/gdm-password

build-depends:
- core/sandbox-tools.bst
- freedesktop-sdk.bst:public-stacks/runtime-minimal.bst

depends:
- gnome-build-meta.bst:core/gdm.bst

variables:
  strip-binaries: ""

config:
  install-commands:
  - |
    install -Dm644 /dev/null "%{install-root}%{sysconfdir}/pam.d/gdm-password"
    cat > "%{install-root}%{sysconfdir}/pam.d/gdm-password" <<'EOF'
    auth        substack      password-auth
    auth        optional      pam_oo7.so
    auth        include       postlogin

    account     required      pam_nologin.so
    account     include       password-auth

    password    substack       password-auth
    -password   optional       pam_oo7.so use_authtok

    session     required      pam_loginuid.so
    session     optional      pam_keyinit.so force revoke
    session     required      pam_namespace.so
    session     include       password-auth
    session     optional      pam_oo7.so auto_start
    session     include       postlogin
    EOF
