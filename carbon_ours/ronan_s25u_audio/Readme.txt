S25 Ultra audio and LHDC V5 for UN1CA
Galaxy S23 Ultra, dm3q. One UI 9, Android 17.
Target SM-S918B S918BXXSAGZK4. Donor SM-S938B S938BXXSEDZL1.

Build input only. Do not flash this ZIP.

Use this kit in place of the previous S25 audio kit. Start with a clean target. Keep your own Settings integration. No UI, sounds collection or separate speaker switch is included.

The 40 audio files include the S23 speaker calibration with 20 appended EQ rows. The importer edits three values across two floating-feature XMLs. LHDC V5 is unchanged and has a separate source patch and matching prebuilt.

Speaker EQ

The normal speaker path adds two 1 dB peaks at 176 and 220 Hz to the 95 and 120 Hz filters. The fast path keeps the 95 and 120 Hz pair. Media uses the low bank through step 11 and tapers from step 12. The two 64-bit SoundBooster libraries align level detection and bank selection. Original protection and processing code stays in place. Leave the vendor HAL and 32-bit libraries alone.

The S25 speaker gain table has five adjusted accessibility steps. Fixed ringtone references stay at the GZK4 gain. System, ringtone and notification use the integrated speaker stages. Accessibility stays on the shared speaker route. The A2DP, BLE headset and USB music routes omit the extra software effects in stage_policy.conf.

The exact changes are in tools/speaker_eq.py, tools/port_speaker_curves.py and reference. CoreFx-edits.json covers the donor merge. stage_policy.diff covers the final policy.

From the extracted directory on Linux

sha256sum --strict -c SHA256SUMS --quiet
export S25_AUDIO_KIT="$PWD"

Rezoss source integration

Use a clean checkout of 748eb9e7cf10e802a4c4a3f11feb129cf8a992af. In the same terminal, change to the repository root and run

git apply --check "$S25_AUDIO_KIT/source/paradigm-audio.patch"
git apply "$S25_AUDIO_KIT/source/paradigm-audio.patch"

Keep S25_AUDIO_KIT exported during the build. With this variable set on dm3q, the hook stages the S25 files in place of the old audio import block. That branch keeps the target call path, AudioMirroring, SoundAlive_C and framework. It skips the separate call-screening route and video editor imports in that block. Other targets use the original branch. The hook leaves the upstream sounds collection and Settings alone.

Keep this port as the final audio import. Leave competing speaker generators and the S26 audio block out of this build. They can replace the calibration, stage policy and detector libraries. A separate switch needs to take its own snapshot after this import. Verify the default files again before packaging.

LHDC source build

Use LHDC/GUIDE.txt. Set MOD="$S25_AUDIO_KIT/LHDC" for those commands. The source patch is the preferred path. It runs in UN1CA's Bluetooth build, using the existing signing setup. Its changes stay inside lib64/libbluetooth_jni.so in com.android.bt.apex. To check the rate controller bytes independently, run python3 -B "$S25_AUDIO_KIT/tools/check_abr.py" with Clang 18 and LLD 18. The linker command uses --no-relax.

Manual integration on a prepared work tree

Use this route if the source hook does not fit the branch. Run in an initialized UN1CA build shell with TARGET_CODENAME=dm3q and WORK_DIR set. Start with the target call path and no older donor providers. Choose a new directory outside the merged tree.

tmp=$(mktemp -d)
stage="$tmp/tree"
python3 -B "$S25_AUDIO_KIT/tools/stage.py" "$WORK_DIR" "$stage"
cat "$stage/review.tsv"

An empty review.tsv means the four known old providers are absent. Resolve any entries in the build recipe and stage again. Check downstream imports before removing a provider. The helper never deletes them. Import from a successful clean stage only.

source "$S25_AUDIO_KIT/tools/import.sh" "$stage"
python3 -B "$S25_AUDIO_KIT/tools/verify_tree.py" "$WORK_DIR" "$stage"

For the prebuilt Bluetooth option, first confirm the two signing identities in LHDC/GUIDE.txt. Append --signed-lhdc to the stage.py command and import after the normal Bluetooth repack step. Use either the source change or the matching prebuilt. Run the APEX verifier after the last operation on that package.

python3 -B "$S25_AUDIO_KIT/LHDC/source/unica/patches/bluetooth/verify_lhdc.py" "$WORK_DIR/system/system/apex/com.android.bt.apex"

Rebuild the audio payload from stock

Set TARGET_FW and DONOR_FW to extracted firmware roots containing system/system and vendor. Use an unused output path. Initialize tmp with mktemp -d if the manual integration step was skipped. The script replays the callbacks, routes, speaker tables and gain patch, then compares every result with payload.

python3 -B "$S25_AUDIO_KIT/tools/rebuild_audio.py" "$TARGET_FW" "$DONOR_FW" "$tmp/rebuilt"

reference contains comparison inputs, XML fragments, the policy diff, effect UUIDs and exact metadata. Never import that directory as a partition. The two audio-only XML fragments would discard unrelated features if used as complete files. manifest.json records the expected inputs and outputs. The supplied binaries are build-specific. Recheck native symbols and routing before adapting another firmware. Begin speaker tests at a low volume. Media step 11 is 11.4 dB higher than stock GZK4.

The source helpers carry their own license notices. The GPL text applies to the GPL code. Firmware components retain their original ownership and terms.
