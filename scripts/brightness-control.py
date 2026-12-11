#!/usr/bin/python3
"""Change the real backlight first; recover a disconnected SwayOSD if needed."""
import fcntl
import math
import os
from pathlib import Path
import subprocess
import sys
import time

DEVICE = 'dp_aux_backlight'
BACKLIGHT = Path('/sys/class/backlight') / DEVICE


def show_osd():
    maximum = int((BACKLIGHT / 'max_brightness').read_text())
    current = int((BACKLIGHT / 'brightness').read_text())
    percent = round(current / maximum * 100)
    result = subprocess.run([
        'swayosd-client', '--custom-icon', 'display-brightness-symbolic',
        '--custom-progress', str(min(1, current / maximum)),
        '--custom-progress-text', f'Brightness — {percent}%',
    ], capture_output=True, timeout=2)
    return result.returncode == 0


def main():
    action = {'up': '5%+', 'down': '5%-'}[sys.argv[1]]
    maximum = int((BACKLIGHT / 'max_brightness').read_text())
    subprocess.run(['brightnessctl', '--quiet', '--device=' + DEVICE,
                    '--min-value=' + str(max(1, math.ceil(maximum * .01))),
                    'set', action], check=True, timeout=3)
    try:
        if show_osd():
            return
        # Repeated key presses must not queue multiple server restarts.
        lock = Path(os.environ['XDG_RUNTIME_DIR']) / 'brightness-osd-recovery.lock'
        with lock.open('a') as handle:
            try:
                fcntl.flock(handle, fcntl.LOCK_EX | fcntl.LOCK_NB)
            except BlockingIOError:
                return
            if show_osd():
                return
            subprocess.run(['systemctl', '--user', 'restart', 'swayosd.service'],
                           check=True, capture_output=True, timeout=3)
            for delay in (.15, .3, .45):
                time.sleep(delay)
                if show_osd():
                    return
    except (OSError, subprocess.SubprocessError) as error:
        # The key already changed brightness even if its visual indicator failed.
        print('Brightness changed; OSD unavailable: ' + str(error), file=sys.stderr)


if __name__ == '__main__':
    main()
