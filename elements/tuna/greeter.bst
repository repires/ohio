# Ohio's login screen integration and the boot-time reconciliation of a
# retained /etc/gdm/custom.conf.
#
# The login screen is Tuna Desktop's greeter on GDM's daemon in place of GNOME
# Shell (tuna-desktop docs/greeter.md, "Integration point").  The package
# installs the gnome-login drop-in inactive; Ohio enables it by placing it in
# /etc, where it replaces GDM's drop-in of the same name.  Tuna is GDM's
# FallbackSession, and the GNOME Shell sessions that gnome-session installs
# are removed: Ohio ships no gnome-shell.  GNOME Initial Setup's session gets
# the same replacement.
#
# A switch from another GNOME deployment can retain /etc/gdm/custom.conf in
# /etc without FallbackSession=tuna.  GDM then falls back to its built-in
# "gnome" name and, failing that, to the first installed session in
# alphabetical order; /usr/share/gdm/greeter/wayland-sessions/gnome-greeter.desktop
# can win, which starts the greeter inside the user's session instead of the
# login screen (tuna-os/ohio#170).  ohio-gdm-custom-migrate.service runs before
# GDM and fills in a missing or unresolvable FallbackSession while preserving
# local GDM settings.  The upstream greeter session guard is the second line
# of defence.
kind: manual

variables:
  strip-binaries: ""

sources:
- kind: local
  path: files/tuna/custom.conf
- kind: local
  path: files/tuna/gdm-custom-migrate

build-depends:
- core/sandbox-tools.bst
- freedesktop-sdk.bst:public-stacks/runtime-minimal.bst

depends:
- tuna/tuna-desktop.bst
- gnome-build-meta.bst:core/gdm.bst
- freedesktop-sdk.bst:components/python3.bst

config:
  install-commands:
  - install -Dm0644 custom.conf "%{install-root}%{sysconfdir}/gdm/custom.conf"
  # Immutable reference copy for the boot migration; it must not live in
  # /usr/etc, which bootc uses for its own defaults.
  - install -Dm0644 custom.conf "%{install-root}%{datadir}/ohio/gdm/custom.conf"
  - install -Dm0755 ohio-gdm-custom-migrate "%{install-root}%{prefix}/libexec/ohio-gdm-custom-migrate"
  - install -Dm0644 ohio-gdm-custom-migrate.service "%{install-root}%{indep-libdir}/systemd/system/ohio-gdm-custom-migrate.service"
  - install -d "%{install-root}%{indep-libdir}/systemd/system/multi-user.target.wants"
  - ln -sf ../ohio-gdm-custom-migrate.service "%{install-root}%{indep-libdir}/systemd/system/multi-user.target.wants/ohio-gdm-custom-migrate.service"
  - install -Dm0644 /dev/null "%{install-root}%{indep-libdir}/systemd/system-preset/80-ohio-gdm-custom-migrate.preset"
  - |
    cat > "%{install-root}%{indep-libdir}/systemd/system-preset/80-ohio-gdm-custom-migrate.preset" <<'PRESET'
    enable ohio-gdm-custom-migrate.service
    PRESET

public:
  bst:
    integration-commands:
    - install -Dm0644 %{datadir}/tuna-desktop/greeter/gnome-login.session.conf %{sysconfdir}/systemd/user/gnome-session@gnome-login.target.d/gnome-login.session.conf
    - rm -fv %{datadir}/wayland-sessions/gnome*.desktop %{datadir}/xsessions/gnome*.desktop
    # GNOME Initial Setup without GNOME Shell (tuna-desktop #1430/#1431):
    # once Tuna Desktop ships the drop-in, it replaces gnome-initial-setup's
    # own, so a fresh install can create its first account.
    - |
      if [ -f %{datadir}/tuna-desktop/initial-setup/gnome-initial-setup.conf ]; then
        install -Dm0644 %{datadir}/tuna-desktop/initial-setup/gnome-initial-setup.conf \
          %{sysconfdir}/systemd/user/gnome-session@gnome-initial-setup.target.d/gnome-initial-setup.conf
      fi
