function install_disk_cleanup() {
  local bin="$HOME/.local/bin" units="$HOME/.config/systemd/user"
  mkdir -p "$bin" "$units" || return
  install -m755 "$THIS_DIR/initializers/disk-cleanup" "$bin/" || return
  cat > "$units/disk-cleanup.service" <<UNIT
[Service]
Type=oneshot
Environment="WSL_DISTRO_NAME=$WSL_DISTRO_NAME" "WT_EXE=$(command -v wt.exe)"
ExecStart=%h/.local/bin/disk-cleanup --check
UNIT
  cat > "$units/disk-cleanup.timer" <<'UNIT'
[Timer]
OnActiveSec=1s
OnUnitActiveSec=8h

[Install]
WantedBy=timers.target
UNIT
  systemctl --user daemon-reload && systemctl --user enable --now disk-cleanup.timer
}
