#!/bin/bash
# Builds the app with the Connect IQ SDK.
#   tools/build.sh run [DEVICE]     - build, start in the simulator (opened if needed)
#   tools/build.sh device [DEVICE]  - build bin/device/micgrid-<DEVICE>.prg to copy to GARMIN/APPS on the watch
#                                     (the model in the name: one file per watch, easy to tell apart)
# DEVICE is a Connect IQ device id (default fenix9pro51mm); its profile must be installed in the SDK Manager.
# The key that signs the build: CIQ_KEY, default ~/.connectiq/developer_key.der (never in the repository).
set -euo pipefail
cd "$(dirname "$0")/.."
SDK="${CIQ_SDK:-$(sed 's:/*$::' "$HOME/Library/Application Support/Garmin/ConnectIQ/current-sdk.cfg")}"
KEY="${CIQ_KEY:-$HOME/.connectiq/developer_key.der}"
DEVICE="${2:-fenix9pro51mm}"

case "${1:-run}" in
    run)
        mkdir -p bin
        "$SDK/bin/monkeyc" -f monkey.jungle -d "$DEVICE" -o bin/micgrid.prg -y "$KEY" -l 3 -w
        pgrep -f "MacOS/simulator" >/dev/null || { open "$SDK/bin/ConnectIQ.app"; sleep 7; }
        nohup "$SDK/bin/monkeydo" bin/micgrid.prg "$DEVICE" >bin/simulator.log 2>&1 &
        echo "started in the simulator on $DEVICE"
        ;;
    device)
        # The compiler's own files stay in bin/build; bin/device holds only the files for the watches
        mkdir -p bin/build bin/device
        "$SDK/bin/monkeyc" -f monkey.jungle -d "$DEVICE" -o "bin/build/micgrid-$DEVICE.prg" -y "$KEY" -l 3 -w -r
        cp "bin/build/micgrid-$DEVICE.prg" bin/device/
        echo "bin/device/micgrid-$DEVICE.prg - copy it to GARMIN/APPS on the watch"
        ;;
    *)
        echo "usage: $0 run|device [DEVICE]" >&2
        exit 1
        ;;
esac
