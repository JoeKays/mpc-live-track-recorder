#!/bin/sh
# sh package.sh <version>: builds the plugin and makes the zip for the OpenMPC catalog in dist/.
# MPC_VST = a checkout of open-mpc/mpc-vst-plugins, MPC_PLUGIN_SDK = one of mpc-plugin-builder-sdk.
set -e
cd "$(dirname "$0")"
V=${1:?version}; : "${MPC_VST:?a checkout of open-mpc/mpc-vst-plugins}"
grep -q "\"version\": \"$V\"" plugin.json || { echo "error: plugin.json has another version than $V" >&2; exit 1; }
[ -n "$NO_BUILD" ] || { rm -rf build; python3 build.py; }
rm -rf dist
python3 "$MPC_VST/tools/sdk_release.py" "build/JoeKays - VST - Track Rec" --version "$V" --id live-track-recorder --repo JoeKays/mpc-live-track-recorder \
    --license MIT -o dist -- --asset-name Live-Track-Recorder \
    --about "Records your tracks live, whether the MPC plays or is stopped, one FLAC file per track." \
    --requires "An MPC with 64-bit software (Gen2); tested on the MPC Live III with MPC OS 3.11"
rm -f dist/*-mpc-armv7.zip                                # the names of the tracks are only known on 64 bit, and nobody has tried it
python3 "$MPC_VST/tools/catalog_check.py" dist/*-mpc-aarch64.zip --catalog
