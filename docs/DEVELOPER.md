# For developers

How a controller script reads the levels from the inserts and starts the recorder, and how the plugin finds its track.

Every insert registers itself in a list inside the plugin library. A script of the MPC reads that list with `package.loadlib`: no files, no MIDI,
nothing on the drive. The sound passes through unchanged.

## Lua API (device script side)

All calls follow the in-place integer-slot contract (caller passes INTEGER
literals; results replace the argument slots) and RETURN THE SLOT COUNT:
with `return 0` the Lua caller receives an empty result set, even though the
slots were written (the 12.12.2026 "mi probe: read bad" lesson — meter.c's
proven `out_nums(...) ? 16 : 0`):

    local rd = package.loadlib("<plugin folder>/VST/live-track-recorder-arm64.so", "oxie16_meter_read")
    -- 82 int slots: [1]=magic 0x4F584D31, [2]=instance count, then per
    -- instance (16 max): id, blocks, peak x1e6 (max since last read),
    -- assigned track slot (-1 unknown), reserved.
    -- "blocks" counts process() calls (manual host bypass may stop them);
    -- "peak" is max(|L|,|R|) since the previous read.

    local as = package.loadlib(..., "oxie16_meter_assign")
    -- (id, track, 0) -> (status, id, track); status 1 = assigned. The third
    -- arg is a mandatory placeholder: results replace the three argument slots.

    local vst = package.loadlib(..., "oxie16_meter_vst")
    -- Cmd10: vst(10, page, 0, 0, 0) -> (rows, id, nameHash1, nameHash2, valid).
    -- page 0 starts a background scan and reports rows = -1 until it is done;
    -- pages 1..rows-1 read the same result. The hashes are FNV-1a and DJB2,
    -- each 32-bit over the full track name.

    local rec = package.loadlib(..., "oxie16_meter_rec")
    -- the stem recorder, see the end of src/oxie16_stem.h. rec(3, id, on, 0, 0, 0) sets
    -- the parameter "Arm Track" of one instance; instances switched off are not recorded.

## Automatic track mapping

The standard VST2 API passes no track context to an insert, so the bridge
follows the host's own objects (read-only): track -> program -> insert list ->
this plugin. The offsets are listed in `src/oxie16_trackmap.h`.
The Lua
controller matches the returned track name against the current normal-track,
submix and return names and stores the slot with
`oxie16_meter_assign(id, slot, 0)`.

* No insert is bypassed or muted, no track is renamed, no audio is needed.
* The scan runs on a low-priority thread, only while an instance is unmapped or
  after a change of the track names. The MPC UI does not wait for it.
* Track names must be unique. If several tracks share one program, the first
  matching slot is used.
* Slots are 0-15 normal tracks, 16-23 submixes and 24-27 returns. The outputs
  keep the existing pair meter.
* Proven on an MPC Live III (MPC 3.x) with drum tracks, a submix and a return.
  Other track types and firmware versions are untested. If an instance stays
  unmapped, `/data/tmp/oxie16-map.txt` shows how far the scan got.

## Manual fallback: the "Meter N" preset marker

No MPC Lua API needed at all: select the preset **"Meter N"** on the
instance inserted in track N. The plugin polls its program index every
block and writes `slot = N-1` into the registry row itself — the `s` field
of `oxie16_meter_read` then carries the track index. Program 0 ("Track Rec", the neutral default)
never writes the slot. The program index also rides in the plugin chunk
(`saveExtraState`), so the marker survives a project reload even if the
host does not re-send `effSetProgram`.

## Levels are before the fader

The insert sits before the fader and the mute. A script that wants to show what is heard adds the gain of the fader, and shows nothing for a muted track.

## Without a script

Scripts read the inserts all the time and start the recorder when `Record Tracks` is pressed. If none has done that for 8 seconds, a thread in the plugin
does it (`src/oxie16_solo.h`). It starts at once and looks up the names of the tracks while the sound waits in memory.

## Build

`build.py` changes one file of the SDK checkout: `tools/exports.map` also has to export the functions above, because the SDK removes everything but
`VSTPluginMain`. The functions for scripts work on 64-bit MPCs only. A 32-bit build passes the sound through and measures, but refuses these calls.

## Tests

`sh tests/run.sh` runs all of them (Linux, g++). They are not in `src/`, because the SDK compiles every `.cpp` there into the plugin.

* `test_trackmap.cpp` -- stand-ins with the host's class names and field
  offsets; checks that Cmd10 finds the track of a drum-track insert and of a
  submix insert, leaves an unknown instance unmapped and forgets closed ones.
* `test_solo.cpp` -- `Record Tracks` without a script: recording, file names, and
  that it leaves the work to a script that is there.
* `test_stem.cpp` — 10 instances on 5 worker threads with per-cycle barriers,
  bypass windows and start/stop from a control thread; writes WAV/FLAC stems to
  `OXIE16_STEM_DIR` for checking with `../src/verify_stem.py`.
* `test_switches.cpp` -- the two parameters of the insert; it needs the framework of the SDK.
