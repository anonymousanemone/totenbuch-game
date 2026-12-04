"""Run all gameplay and script regression suites, rejecting unexpected engine errors."""

import argparse
import os
from pathlib import Path
import shutil
import subprocess
import tempfile

from hitbox_diagnostics import diagnose_hitbox_mismatches
from trace_launch_check import check as check_trace_launch

# The longest a suite may run. Dangers takes about 20 seconds on a laptop and over a minute on a busy CI runner.
SUITE_SECONDS = 180


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--godot", help="Path to the Godot executable")
    args = parser.parse_args()
    godot = args.godot or shutil.which("godot") or shutil.which("godot4")
    if not godot:
        macos_binary = Path("/Applications/Godot.app/Contents/MacOS/Godot")
        if macos_binary.exists():
            godot = str(macos_binary)
    if not godot:
        parser.error("Godot was not found; pass its executable with --godot")

    project = Path(__file__).resolve().parents[1]
    suites = [
        (level, ["--", f"--level={level}", "--autotest"], "AUTOTEST OK")
        for level in ("procession", "dangers")
    ]
    suites.append(("regressions", ["--script", "res://tests/script_regressions.gd"], "REGRESSIONS OK"))
    suites.append(("procession_interactions", ["--script", "res://tests/procession_interaction_regressions.gd"], "PROCESSION INTERACTIONS OK"))
    suites.append(("moveable_objects", ["--script", "res://tests/moveable_object_regressions.gd"], "MOVEABLE OBJECT REGRESSIONS OK"))
    suites.append(("descriptions", ["--script", "res://tests/description_regressions.gd"], "DESCRIPTION REGRESSIONS OK"))
    suites.append(("journal", ["--script", "res://tests/journal_regressions.gd"], "JOURNAL REGRESSIONS OK"))
    suites.append(("caption_hits", ["--script", "res://tests/caption_hit_regressions.gd"], "CAPTION HIT REGRESSIONS OK"))
    suites.append(("life_mode", ["--script", "res://tests/life_mode_regressions.gd"], "LIFE MODE REGRESSIONS OK"))
    suites.append(("hints", ["--script", "res://tests/hint_regressions.gd"], "HINT REGRESSIONS OK"))
    suites.append(("cosmos", ["--script", "res://tests/cosmos_regressions.gd"], "COSMOS REGRESSIONS OK"))
    suites.append(("field", ["--script", "res://tests/field_regressions.gd"], "FIELD REGRESSIONS OK"))
    suites.append(("walk", ["--script", "res://tests/walk_regressions.gd"], "WALK REGRESSIONS OK"))
    suites.append(("prologue", ["--script", "res://tests/prologue_regressions.gd"], "PROLOGUE REGRESSIONS OK"))
    suites.append(("camera_ends", ["--script", "res://tests/camera_ends_regressions.gd"], "CAMERA ENDS REGRESSIONS OK"))
    suites.append(("gates", ["--script", "res://tests/gates_regressions.gd"], "GATES REGRESSIONS OK"))
    suites.append(("survival", ["--script", "res://tests/survival_regressions.gd"], "SURVIVAL REGRESSIONS OK"))
    suites.append(("survival_rites", ["--script", "res://tests/survival_rites_regressions.gd"], "SURVIVAL RITES REGRESSIONS OK"))
    suites.append(("survival_minigames", ["--script", "res://tests/survival_minigames_regressions.gd"], "SURVIVAL MINIGAMES REGRESSIONS OK"))
    suites.append(("survival_dodge_gaps", ["--script", "res://tests/survival_dodge_gaps_regressions.gd"], "SURVIVAL DODGE GAPS REGRESSIONS OK"))
    suites.append(("survival_fixes", ["--script", "res://tests/survival_fixes_regressions.gd"], "SURVIVAL FIXES REGRESSIONS OK"))
    suites.append(("survival_ending", ["--script", "res://tests/survival_ending_regressions.gd"], "SURVIVAL ENDING REGRESSIONS OK"))
    suites.append(("mouth", ["--script", "res://tests/opening_mouth_regressions.gd"], "MOUTH REGRESSIONS OK"))
    suites.append(("ui", ["--script", "res://tests/ui_regressions.gd"], "UI REGRESSIONS OK"))
    suites.append(("menu_scenes", ["--script", "res://tests/menu_scene_regressions.gd"], "MENU SCENE REGRESSIONS OK"))
    suites.append(("popup_boxes", ["--script", "res://tests/popup_boxes_regressions.gd"], "POPUP BOXES REGRESSIONS OK"))
    suites.append(("palette", ["--script", "res://tests/palette_regressions.gd"], "PALETTE REGRESSIONS OK"))
    suites.append(("debug_menu", ["--script", "res://tests/debug_menu_regressions.gd"], "DEBUG MENU REGRESSIONS OK"))
    suites.append(("view_mode", ["--script", "res://tests/view_mode_regressions.gd"], "VIEW MODE REGRESSIONS OK"))
    suites.append(("playtest_trace", ["--script", "res://tests/playtest_trace_regressions.gd"], "PLAYTEST TRACE REGRESSIONS OK"))
    suites.append(("audio", ["--script", "res://tests/audio_regressions.gd"], "AUDIO REGRESSIONS OK"))
    suites.append(("levels", ["--script", "res://tests/levels_regressions.gd"], "LEVELS REGRESSIONS OK"))
    suites.append(("session", ["--script", "res://tests/session_regressions.gd"], "SESSION REGRESSIONS OK"))
    suites.append(("saving", ["--script", "res://tests/saving_regressions.gd"], "SAVING REGRESSIONS OK"))
    # These also occur in the committed baseline. The sampler diagnostic is specific
    # to compiling the existing glow shader with Godot's headless dummy renderer.
    baseline_diagnostics = (
        '!actions.custom_samplers.has(function->arguments[j].tex_builtin)',
        'Condition "ret != noErr" is true. Returning: ""',  # macOS certificate access
    )
    failures = []
    total_checks = 0
    with tempfile.TemporaryDirectory(prefix="totenbuch-tests-") as logs:
        for name, arguments, expected in suites:
            command = [godot, "--headless", "--path", str(project),
                       "--log-file", str(Path(logs) / f"{name}.log"), *arguments]
            try:
                env = None
                if name in ("survival_dodge_gaps", "playtest_trace", "levels", "session", "saving"):
                    home = str(Path(logs) / f"{name}-home")
                    env = {**os.environ, "HOME": home, "XDG_DATA_HOME": home}
                result = subprocess.run(command, capture_output=True, text=True, timeout=SUITE_SECONDS, env=env, start_new_session=True)
            except subprocess.TimeoutExpired:
                print(f"FAIL {name}: exceeded {SUITE_SECONDS} seconds")
                failures.append(name)
                continue
            output = result.stdout + result.stderr
            checks = sum(line.startswith("PASS ") for line in output.splitlines())
            errors = [line for line in output.splitlines()
                      if "ERROR:" in line and not any(known in line for known in baseline_diagnostics)]
            passed = result.returncode == 0 and expected in output and not errors and "FAIL " not in output
            total_checks += checks
            print(f"{'PASS' if passed else 'FAIL'} {name}: {checks} checks")
            diagnostics = sum(any(known in line for known in baseline_diagnostics)
                              for line in output.splitlines())
            if diagnostics:
                print(f"  {diagnostics} known baseline engine diagnostic(s)")
            if "ObjectDB instances were leaked" in output:
                print("  Engine reported the existing exit-time object leak warning")
            if not passed:
                failures.append(name)
                print(output)
                if "HITBOX_MISMATCH " in output:
                    diagnose_hitbox_mismatches(project, output)
    try:
        check_trace_launch(godot, project)
    except (AssertionError, OSError, ValueError, StopIteration, subprocess.TimeoutExpired) as error:
        failures.append("trace_launch")
        print(f"FAIL trace_launch: {error}")
    print(f"{total_checks} suite checks across {len(suites)} suites; {len(failures)} failed suites")
    return 1 if failures else 0


if __name__ == "__main__":
    raise SystemExit(main())
