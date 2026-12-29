## Launch wrapper example

Create a script `~/.local/share/feral-interactive/XCOM 2 WotC/XCOM2WotC.sh` with the following content:

```bash
#!/bin/bash
# Wrapper that points the launcher at the SDK binary
export FERAL_GAME_NAME="/home/mmaag/Games/Steam/steamapps/common/XCOM 2/WotC"
exec "$FERAL_GAME_NAME" "$@"
```

Make it executable (`chmod +x XCOM2WotC.sh`).

The wrapper exports the absolute path and then execs it, so the Feral launcher finds the binary even though the SDK lives outside the standard `XCOM 2 WotC` directory.

---

*This file is used by the `xcom2-proton-launch` skill.*