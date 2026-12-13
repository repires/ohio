description: Remove stale GNOME Keyring autostart files left after migration (ohio#167)
kind: manual
config:
  - |
    install -d "%{install-root}%{indep-libdir}/tmpfiles.d"
    printf '%s\n' \
      '# Stale GNOME Keyring autostart files from a migrated GNOME session.' \
      '# Ohio image uses oo7 (org.freedesktop.secrets) instead of gnome-keyring.' \
      '# Files survive image switch, so systemd-xdg-autostart-generator errors' \
      '# on login if not cleaned.' \
      'r /etc/xdg/autostart/gnome-keyring-secrets.desktop' \
      'r /etc/xdg/autostart/gnome-keyring-pkcs11.desktop' \
      > "%{install-root}%{indep-libdir}/tmpfiles.d/ohio-gnome-keyring-stale-autostart.conf"