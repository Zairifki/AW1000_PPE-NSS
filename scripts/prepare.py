#!/usr/bin/env python3
"""Modify only the four freshly cloned worktrees, not the source repositories."""
import pathlib, shutil, sys

project = pathlib.Path(__file__).resolve().parent.parent
work = pathlib.Path(sys.argv[1]).resolve()
owrt = work / "openwrt"
feed = work / "aw1000-feed"
builder = work / "builder-reference"

def replace_once(file, old, new):
    text = file.read_text()
    if text.count(old) != 1:
        raise RuntimeError(f"Expected exactly one pinned-source pattern in {file}: {old!r}")
    file.write_text(text.replace(old, new, 1))

# Preserve the original default LuCI slot; inside.sh replaces it with the
# pinned Julius LuCI feed. Pin every other active default feed explicitly.
defaults = owrt / "feeds.conf.default"
pins = {line.split()[1]: line for line in (project / "config/feeds.lock").read_text().splitlines()
        if line and not line.startswith("#")}
old = defaults.read_text().splitlines()
seen = set()
for i, line in enumerate(old):
    if line.startswith("src-"):
        key = line.split()[1]
        if key == "luci":
            continue
        if key not in pins:
            raise RuntimeError(f"Unexpected unpinned feed: {key}")
        old[i] = pins[key]
        seen.add(key)
if seen != set(pins):
    raise RuntimeError("Unexpected default feed set")
defaults.write_text("\n".join(old) + "\n")
shutil.copyfile(project / "config/extra-feeds.lock", feed / "build/feeds")
with (feed / "build/config").open("a") as f:
    f.write("\n" + (project / "config/hornet.config").read_text())

# First-boot Wi-Fi defaults: replace the stock open AP board script.
shutil.copyfile(project / "config/wifi-board-defaults",
    feed / "aw1000/aw1000-defaults/files/etc/board.d/99-aw1000-wifi")
firstboot = feed / "aw1000/aw1000-defaults/files/etc/uci-defaults/99-zz-aw1000"
replace_once(firstboot,
    "[ -d /www/luci-static/footstrap ] && uci -q set luci.main.mediaurlbase='/luci-static/footstrap'",
    """[ -d /www/luci-static/carbon ] && uci -q set luci.main.mediaurlbase='/luci-static/carbon'
uci set system.@system[0].hostname='HornetWRT'""")
# Fix description of the copied (not upstream) package.
p = feed / "aw1000/aw1000-defaults/Makefile"
replace_once(p, "an open 2.4 GHz Wi-Fi network on first boot,", "WPA2 2.4/5 GHz Wi-Fi on first boot,")
# Do not allow empty SSH passwords on a firmware with a publicly known Wi-Fi default.
ssh = builder / "devices/common/files/etc/ssh/sshd_config.d/10-root-login.conf"
replace_once(ssh, "PermitEmptyPasswords yes", "PermitEmptyPasswords no")
# Also prevent feed's generic sshd_config edit from enabling empty passwords.
inside = feed / "build/inside.sh"
replace_once(inside, "/^PasswordAuthentication/a PermitEmptyPasswords yes",
                     "/^PasswordAuthentication/a PermitEmptyPasswords no")

# Integrate the released APKs directly in the OpenWrt package index using
# their original metadata and maintainer scripts (not a first-boot download).
# The exact payloads are downloaded and checked in scripts/prepare-mods.sh.
mf = owrt / "package/Makefile"
replace_once(mf, "include $(INCLUDE_DIR)/rootfs.mk\n",
"""include $(INCLUDE_DIR)/rootfs.mk

# Verified project APKs are re-signed using this build's key when signing is enabled.
PACKAGE_SUBDIRS += $(TOPDIR)/hornet-mods/signed
""")
replace_once(mf, "$(curdir)/merge:\n",
"""$(curdir)/merge: hornet-mods-ready
""")
replace_once(mf, "APK_INSTALL_ARGS = \\\n",
"""APK_INSTALL_ARGS = \\\n	$(shell cat $(TOPDIR)/hornet-mods/names) \\\n""")
# recipe executes after package compilation and the ordinary APK key exists.
replace_once(mf, "$(curdir)/merge-index: $(curdir)/merge\n",
""".PHONY: hornet-mods-ready
hornet-mods-ready:
	@test -s $(TOPDIR)/hornet-mods/names
	@mkdir -p $(TOPDIR)/hornet-mods/signed
	@set -e; for f in $(TOPDIR)/hornet-mods/verified/*.apk; do \\\n		[ -f "$$$$f" ] || exit 1; \\\n		dest="$(TOPDIR)/hornet-mods/signed/$$$$(basename "$$$$f")"; \\\n		if [ ! -f "$$$$dest" ]; then \\\n			cp "$$$$f" "$$$$dest.tmp"; \\\n			$(if $(CONFIG_SIGNED_PACKAGES),$(STAGING_DIR_HOST)/bin/apk adbsign --allow-untrusted --reset-signatures --sign $(BUILD_KEY_APK_SEC) "$$$$dest.tmp"; test "$$$$(sha256sum < "$$$$dest.tmp")" != "$$$$(sha256sum < "$$$$f")";,) \\\n			mv "$$$$dest.tmp" "$$$$dest"; \\\n		fi; \\\n	done

$(curdir)/merge-index: $(curdir)/merge
""".replace("$$$$", "$$"))
