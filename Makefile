MOD      := MachineWarfare
DIST     := dist
ZIP      := $(DIST)/$(MOD).zip

# Where the game reads local (non-workshop) mods from. Override on the command
# line if your install differs: make install MODS_DIR=/path/to/Mods
MODS_DIR ?= $(HOME)/Games/Steam/steamapps/common/XCOM 2/XComGame/Mods

MOD_FILES := $(MOD).XComMod Config Localization Src

.PHONY: check package install clean

# Sanity checks that do not need the Windows SDK.
check:
	@test -f $(MOD).XComMod || { echo "missing $(MOD).XComMod"; exit 1; }
	@test -f Config/XComGame.ini || { echo "missing Config/XComGame.ini"; exit 1; }
	@test -f Localization/XComGame.int || { echo "missing Localization/XComGame.int"; exit 1; }
	@for t in $$(grep -rho "MW_[A-Za-z0-9][A-Za-z0-9_]*" Src | sort -u); do \
		grep -q "\[$$t " Localization/XComGame.int || { echo "no localisation for $$t"; exit 1; }; \
	done
	@echo "check ok"

package: check
	@rm -rf $(DIST) && mkdir -p $(DIST)/$(MOD)
	@cp -r $(MOD_FILES) $(DIST)/$(MOD)/
	@(cd $(DIST)/$(MOD) && zip -qr ../$(MOD).zip .)
	@echo "packaged $(ZIP)"

install: package
	@mkdir -p "$(MODS_DIR)/$(MOD)"
	@unzip -qo $(ZIP) -d "$(MODS_DIR)/$(MOD)"
	@echo "installed to $(MODS_DIR)/$(MOD)"

clean:
	@rm -rf $(DIST)
