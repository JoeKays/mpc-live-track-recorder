# Live Track Recorder

An insert effect for Akai MPCs that records your tracks **live, whether the MPC plays or is stopped**: one FLAC file (24 bit) per track, all
starting in the same moment. So it also catches what you play or tweak without the sequencer. It works on tracks, submixes and returns, before the fader. On the MPC it is called **Track Rec**.
It has nothing to do with the stem separation of the MPC.

![The page of Track Rec on the MPC](docs/track-rec.png)

## How to use it

1. Put `Track Rec` on **insert slot 4** of every track you want to record. The sound passes through unchanged.
2. Open any of them. The page says how many are ready, for example `5/6 tracks armed`. **Arm Track** leaves a track out.
3. Switch on **Record Tracks** in any of the inserts. It records from that moment on, with or without Play. The same switch stops it.

The files are in `MPC Documents/Recordings` on the internal drive and have the names of the tracks. If the switch goes back to off by itself, nothing is
armed or the files cannot be written.

It works alone. The Live Web Mixer and the OXI E16 script of [mpc-oxi-e16](https://github.com/JoeKays/mpc-oxi-e16) can start it too, then the file
names also have the number of the track. To record the outputs instead, see
[Live Output Recorder](https://github.com/JoeKays/mpc-live-output-recorder).

## Works together with

This is one of seven projects for the MPC. Take only what you need, they find each other. All are in the [Open MPC catalog](https://open-mpc.github.io/).

| Project | What it does | Needs |
| --- | --- | --- |
| **Live Track Recorder** (this one) | an insert that records tracks live, one file each | - |
| [Live Output Recorder](https://github.com/JoeKays/mpc-live-output-recorder) | records the outputs live, and gives mixer and E16 their meters | - |
| [Live Web Mixer](https://github.com/JoeKays/mpc-live-web-mixer) | mixer and clips of the MPC in a browser | Live Library, Live Web Server |
| [OXI E16 for MPC](https://github.com/JoeKays/mpc-oxi-e16) | the OXI E16 as a controller for mixer and Q-Links | Live Library |
| [Live Web E16](https://github.com/JoeKays/mpc-live-web-e16) | the layout editor for the OXI E16, in a browser | Live Web Server |
| [Live Library](https://github.com/JoeKays/mpc-live-library) | what the script API of the MPC does not offer, for scripts | - |
| [Live Web Server](https://github.com/JoeKays/mpc-live-web-server) | one web server for the pages of all of them | - |

## What you need

- An MPC with 64-bit software (Gen2). It is tested on the **MPC Live III with MPC OS 3.11** only.
- To find the name of a track, the plugin follows objects in the memory of the MPC. This is not an official interface: after an update of
  the MPC software the files may be called `inst1` and so on until there is a new version. It only reads.

## Install

With the Plugin Manager of [OpenMPC](https://open-mpc.github.io), or by hand with the `INSTALL.md` in the zip.
Up to v1.9.3 of mpc-oxi-e16 the insert was called OXIE16 Meter. Delete the folder `JoeKays - VST - OXIE16 Meter` first, both have the same ID.

## Build

`python build.py` with a checkout of [mpc-plugin-builder-sdk](https://github.com/inmusic-software/mpc-plugin-builder-sdk) next to this folder,
`sh tests/run.sh` for the tests, `sh package.sh <version>` for the zip. The zips of the releases are built by GitHub Actions, and
`gh attestation verify <zip> --repo JoeKays/mpc-live-track-recorder` shows from which source.

The functions for your own controller script, and how the plugin finds its track: [docs/DEVELOPER.md](docs/DEVELOPER.md).

MIT license.

## Not from Akai

No software or firmware of Akai Professional or inMusic is in this repository. This project is not connected with Akai Professional or inMusic and not
endorsed by them. Akai Professional and MPC are trademarks of inMusic Brands, Inc.
