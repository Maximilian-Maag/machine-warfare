MOD      := MachineWarfare
DIST     := dist
ZIP      := $(DIST)/$(MOD).zip
BUILD    := build

# Where the game reads local (non-workshop) mods from. War of the Chosen
# scans the install-folder Mods directory (XCom2-WarOfTheChosen/XComGame/Mods
# — ModRootDirs=../../XcomGame/Mods/ in the game's engine config) and the
# active list lives in the matching Config/DefaultModOptions.ini. Override on
# the command line if your install differs: make install MODS_DIR=/path/to/Mods
GAME_ROOT ?= $(HOME)/Games/Steam/steamapps/common/XCOM 2/XCom2-WarOfTheChosen/XComGame
MODS_DIR  ?= $(GAME_ROOT)/Mods
MOD_OPTIONS ?= $(GAME_ROOT)/Config/DefaultModOptions.ini

MOD_FILES := $(MOD).XComMod Config Content Localization Src

# --- Windows SDK, run through Proton -----------------------------------------
# The SDK's script compiler (UnrealEd make commandlet) is a Windows binary, so
# it runs under the same Proton install the game uses. War of the Chosen mods
# need the WotC SDK (app 602410) — that SDK's DLC_3/TLE packages are what the
# game actually loads.
SDK_DIR   ?= $(HOME)/Games/Steam/steamapps/common/XCOM 2 War of the Chosen SDK
PROTON    ?= $(HOME)/Games/Steam/steamapps/common/Proton 9.0 (Beta)/proton
PROTON_DATA ?= $(HOME)/.steam/steam/steamapps/compatdata/602410
PROTON_CLIENT ?= $(HOME)/Games/Steam

.PHONY: check art rooms package install build clean

# Sanity checks that do not need the Windows SDK.
check:
	@test -f $(MOD).XComMod || { echo "missing $(MOD).XComMod"; exit 1; }
	@test -f Config/XComGame.ini || { echo "missing Config/XComGame.ini"; exit 1; }
	@test -f Localization/XComGame.int || { echo "missing Localization/XComGame.int"; exit 1; }
	@for t in $$(grep -rho "MW_[A-Za-z0-9][A-Za-z0-9_]*" Src | sort -u); do \
		test -f Src/$(MOD)/Classes/$$t.uc && continue; \
		test -f Content/$$t.upk && continue; \
		grep -q "\[$$t " Localization/XComGame.int || { echo "no localisation for $$t"; exit 1; }; \
	done
	@echo "check ok"

# Compile Src/$(MOD)/Classes into $(BUILD)/$(MOD).u with the SDK's make
# commandlet. The commandlet only compiles packages listed in
# XComEngine.ini's [Editor.EditorEngine] EditPackages block, and its -mods
# switch does not add the package under Proton, so the package is registered
# in the SDK's XComEngine.ini once (idempotent) before the build.
build: check
	@test -d "$(SDK_DIR)" || { echo "missing WotC SDK at $(SDK_DIR)"; exit 1; }
	@test -d "$(SDK_DIR)/Development/Src" || cp -r "$(SDK_DIR)/Development/SrcOrig" "$(SDK_DIR)/Development/Src"
	@mkdir -p "$(SDK_DIR)/Development/Src/$(MOD)/Classes" $(BUILD)
	@cp Src/$(MOD)/Classes/*.uc "$(SDK_DIR)/Development/Src/$(MOD)/Classes/"
	@grep -q "^EditPackages=$(MOD)" "$(SDK_DIR)/XComGame/Config/XComEngine.ini" || \
		perl -0pi -e 's/^(EditPackages=XComEditor\r?$$)/$$1\r\nEditPackages=$(MOD)\r/m' \
			"$(SDK_DIR)/XComGame/Config/XComEngine.ini"
	@# The make commandlet skips every package that is listed in the Script
	@# manifest or whose .u already exists on disk, so both have to go
	@# before the compile or the mod is silently not rebuilt.
	@if [ -f "$(SDK_DIR)/XComGame/Script/Manifest.txt" ]; then \
		grep -v " $(MOD) " "$(SDK_DIR)/XComGame/Script/Manifest.txt" > "$(SDK_DIR)/XComGame/Script/Manifest.txt.tmp"; \
		mv "$(SDK_DIR)/XComGame/Script/Manifest.txt.tmp" "$(SDK_DIR)/XComGame/Script/Manifest.txt"; \
	fi
	@rm -f "$(SDK_DIR)/XComGame/Script/$(MOD).u"
	@# proton returns before the commandlet has exited, and two commandlets
	@# running at once corrupt each other's output, so wait for stragglers.
	@while pgrep -x XComGame.com >/dev/null 2>&1 || pgrep -x XComGame.exe >/dev/null 2>&1; do sleep 1; done
	@cd "$(SDK_DIR)/Binaries/Win64" && \
		STEAM_COMPAT_DATA_PATH="$(PROTON_DATA)" \
		STEAM_COMPAT_CLIENT_INSTALL_PATH="$(PROTON_CLIENT)" \
		"$(PROTON)" run ./XComGame.com make -nopause -unattended >"$(CURDIR)/$(BUILD)/compile.log" 2>&1
	@while pgrep -x XComGame.com >/dev/null 2>&1 || pgrep -x XComGame.exe >/dev/null 2>&1; do sleep 1; done
	@if [ ! -f "$(SDK_DIR)/XComGame/Script/$(MOD).u" ]; then \
		grep -E "Error|Failure" "$(SDK_DIR)/XComGame/Logs/Launch.log" | head -20; \
		echo "compile failed, no $(MOD).u"; exit 1; \
	fi
	@cp "$(SDK_DIR)/XComGame/Script/$(MOD).u" $(BUILD)/$(MOD).u
	@echo "built $(BUILD)/$(MOD).u"

# Icons: build Content/$(MOD)_Art.upk from the template texture in the SDK
# (tools/make_art_upk.py) with pillow+numpy from uv.
art:
	@uv run --python 3.12 --with pillow --with numpy python tools/make_art_upk.py
	@mkdir -p Content
	@cp Art/$(MOD)_Art.upk Content/$(MOD)_Art.upk
	@echo "built Content/$(MOD)_Art.upk"

# Room maps: copy the five vanilla Avenger room packages under MW_ names
# (the cooked name table is compressed, so the file is copied whole; the
# package name comes from the file name).
classes:
	@python3 tools/make_class_data.py >/dev/null
	@echo "built Config/XComClassData.ini"

rooms:
	@python3 tools/make_room_maps.py

package: check art rooms classes
	@rm -rf $(DIST) && mkdir -p $(DIST)/$(MOD)
	@cp -r $(MOD_FILES) $(DIST)/$(MOD)/
	@if [ -f $(BUILD)/$(MOD).u ]; then mkdir -p $(DIST)/$(MOD)/Script && cp $(BUILD)/$(MOD).u $(DIST)/$(MOD)/Script/; fi
	@(cd $(DIST)/$(MOD) && zip -qr ../$(MOD).zip .)
	@echo "packaged $(ZIP)"

install: package
	@mkdir -p "$(MODS_DIR)/$(MOD)"
	@unzip -qo $(ZIP) -d "$(MODS_DIR)/$(MOD)"
	@grep -q '^ActiveMods="$(MOD)"' "$(MOD_OPTIONS)" || printf 'ActiveMods="$(MOD)"\r\n' >> "$(MOD_OPTIONS)"
	@echo "installed to $(MODS_DIR)/$(MOD) and enabled in $(MOD_OPTIONS)"

clean:
	@rm -rf $(DIST) $(BUILD)
