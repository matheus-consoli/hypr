#!/usr/bin/python3
"""Toggle the default microphone directly; the visual indicator is optional."""
import argparse
import os
import subprocess
import sys


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--status', action='store_true', help='Read mute state without changing it')
    args = parser.parse_args()
    env = dict(os.environ, LC_ALL='C')
    if not args.status:
        subprocess.run(['pactl', 'set-source-mute', '@DEFAULT_SOURCE@', 'toggle'],
                       check=True, timeout=3, env=env)
    status = subprocess.check_output(['pactl', 'get-source-mute', '@DEFAULT_SOURCE@'],
                                     text=True, timeout=3, env=env).strip()
    muted = status.rsplit(' ', 1)[-1] == 'yes'
    message = 'Microphone muted' if muted else 'Microphone on'
    print(message)
    if args.status:
        return
    icon = 'microphone-sensitivity-muted-symbolic' if muted else 'audio-input-microphone-symbolic'
    try:
        subprocess.run(['swayosd-client', '--custom-icon', icon, '--custom-message', message],
                       check=False, capture_output=True, timeout=2)
    except (OSError, subprocess.SubprocessError) as error:
        print('Microphone changed; OSD unavailable: ' + str(error), file=sys.stderr)


if __name__ == '__main__':
    main()
