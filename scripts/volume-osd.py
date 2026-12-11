#!/usr/bin/python3
"""Display reported sink volume changes without writing audio state."""
import json
import os
import queue
import re
import subprocess
import threading
import time


def snapshot():
    sinks = json.loads(subprocess.check_output(
        ['/usr/bin/pactl', '--format=json', 'list', 'sinks'], timeout=3))
    return {s['index']: s for s in sinks}


def volume_state(sink):
    return (sink['mute'], tuple(sorted(
        (channel, volume['value']) for channel, volume in sink['volume'].items())))


def changes(previous, current, indices, default):
    result = []
    for index in sorted(indices):
        sink = current.get(index)
        if sink is None or index not in previous:
            continue
        # EasyEffects' virtual sink is relevant only when explicitly the default.
        if sink['properties'].get('node.virtual') in ('true', True) and sink['name'] != default:
            continue
        if volume_state(previous[index]) != volume_state(sink):
            result.append(sink)
    return result


_next_osd_restart = 0.0


def show(sink):
    global _next_osd_restart
    percent = round(max(v['value'] for v in sink['volume'].values()) / 65536 * 100)
    muted = sink['mute']
    icon = ('audio-volume-muted' if muted else 'audio-volume-low' if percent < 34
            else 'audio-volume-medium' if percent < 67 else 'audio-volume-high')
    args = [
        '/usr/bin/swayosd-client', '--custom-icon', icon,
        '--custom-progress', str(0 if muted else min(percent / 100, 1)),
        '--custom-progress-text',
        f"{sink['description']} — {'Muted' if muted else str(percent) + '%'}",
    ]

    def send():
        return subprocess.run(args, capture_output=True, text=True, timeout=2).returncode == 0

    try:
        success = send()
        if not success and time.monotonic() >= _next_osd_restart:
            _next_osd_restart = time.monotonic() + 5
            subprocess.run(['systemctl', '--user', 'restart', 'swayosd.service'],
                           check=True, capture_output=True, timeout=3)
            for delay in (.15, .3, .45):
                time.sleep(delay)
                if send():
                    success = True
                    break
        if not success:
            print('Volume OSD unavailable; continuing to monitor audio.', flush=True)
            return False
    except (OSError, subprocess.SubprocessError) as error:
        print('Volume OSD unavailable; continuing to monitor audio: ' + str(error), flush=True)
        return False
    print(f"Volume OSD: {sink['description']}: {'muted' if muted else str(percent) + '%'}", flush=True)
    return True


def bluetooth_sink(path, changed, objects):
    transport = objects.get(path, {}).get('org.bluez.MediaTransport1', {})
    # A2DP source means this computer is sending audio to the headset.
    if (transport.get('UUID', '').lower() != '0000110a-0000-1000-8000-00805f9b34fb'
            or 'Volume' not in changed):
        return None
    raw = int(changed['Volume'])
    if not 0 <= raw <= 127:
        return None
    device_path = transport.get('Device')
    device = objects.get(device_path, {}).get('org.bluez.Device1', {})
    address = device.get('Address')
    if not address:
        return None
    return {'name': 'bluez_output.' + address,
            'description': device.get('Alias') or device.get('Name') or address,
            'mute': False,
            'volume': {'mono': {'value': round(raw / 127 * 65536)}},
            'properties': {'device.api': 'bluez5', 'api.bluez5.path': device_path}}


def bluetooth_events(events):
    # BlueZ reports hardware steps immediately; PipeWire's PulseAudio facade
    # may only update its public sink volume after playback becomes idle.
    try:
        from gi.repository import Gio, GLib
        bus = Gio.bus_get_sync(Gio.BusType.SYSTEM, None)
        result = bus.call_sync('org.bluez', '/', 'org.freedesktop.DBus.ObjectManager',
                               'GetManagedObjects', None, None,
                               Gio.DBusCallFlags.NONE, 3000, None)
        objects = result.unpack()[0]

        def added(_bus, _sender, _path, _iface, _signal, parameters, _data):
            path, interfaces = parameters.unpack()
            objects.setdefault(path, {}).update(interfaces)

        def removed(_bus, _sender, _path, _iface, _signal, parameters, _data):
            path, interfaces = parameters.unpack()
            for interface in interfaces:
                objects.get(path, {}).pop(interface, None)

        def changed(_bus, _sender, path, _iface, _signal, parameters, _data):
            interface, values, _invalid = parameters.unpack()
            objects.setdefault(path, {}).setdefault(interface, {}).update(values)
            if interface == 'org.bluez.MediaTransport1':
                sink = bluetooth_sink(path, values, objects)
                if sink:
                    events.put(('bluetooth', sink))

        bus.signal_subscribe('org.bluez', 'org.freedesktop.DBus.ObjectManager',
                             'InterfacesAdded', None, None, Gio.DBusSignalFlags.NONE, added, None)
        bus.signal_subscribe('org.bluez', 'org.freedesktop.DBus.ObjectManager',
                             'InterfacesRemoved', None, None, Gio.DBusSignalFlags.NONE, removed, None)
        bus.signal_subscribe('org.bluez', 'org.freedesktop.DBus.Properties',
                             'PropertiesChanged', None, None, Gio.DBusSignalFlags.NONE, changed, None)
        print('Monitoring headset hardware volume through BlueZ.', flush=True)
        GLib.MainLoop().run()
    except Exception as error:
        print('Bluetooth volume monitor unavailable: ' + str(error), flush=True)


class Indicator:
    def __init__(self):
        self.displayed = {}

    def update(self, sink):
        key = sink.get('properties', {}).get('api.bluez5.path') or sink['name']
        percent = round(max(v['value'] for v in sink['volume'].values()) / 65536 * 100)
        state = (percent, sink['mute'])
        previous = self.displayed.get(key)
        now = time.monotonic()
        if previous and previous[0] == state and now - previous[1] < 2:
            return  # Suppress PulseAudio's delayed duplicate of a Bluetooth step.
        if show(sink):
            self.displayed[key] = (state, now)


def read_events(subscription, events):
    try:
        for line in subscription.stdout:
            events.put(('pulse', line))
    except (OSError, ValueError) as error:
        print('Audio event reader stopped: ' + str(error), flush=True)
    finally:
        # Wake the main loop even if reading failed rather than reaching EOF.
        events.put(('pulse', None))


def main():
    # Do not use Popen's context manager here: on an error it closes stdout
    # and then waits forever for the long-running pactl child to exit.
    subscription = subprocess.Popen(
        ['/usr/bin/pactl', 'subscribe'], stdout=subprocess.PIPE,
        text=True, bufsize=1, env=dict(os.environ, LC_ALL='C'))
    events = queue.Queue()
    reader = threading.Thread(target=read_events, args=(subscription, events), daemon=True)
    reader.start()
    try:
        previous = snapshot()
        indicator = Indicator()
        threading.Thread(target=bluetooth_events, args=(events,), daemon=True).start()
        dirty = set()
        deadline = None
        while True:
            timeout = max(0, deadline - time.monotonic()) if deadline is not None else None
            try:
                kind, payload = events.get(timeout=timeout)
            except queue.Empty:
                kind, payload = 'flush', None
            if kind == 'bluetooth':
                indicator.update(payload)
            elif kind == 'pulse':
                if payload is None:
                    raise RuntimeError('PulseAudio subscription disconnected')
                match = re.search(r" on sink #(\d+)", payload)
                if match:
                    dirty.add(int(match[1]))
                    if deadline is None:
                        deadline = time.monotonic() + .08
            if dirty and deadline is not None and time.monotonic() >= deadline:
                current = snapshot()
                default = subprocess.check_output(
                    ['/usr/bin/pactl', 'get-default-sink'], text=True, timeout=3).strip()
                for sink in changes(previous, current, dirty, default):
                    indicator.update(sink)
                previous = current
                dirty.clear()
                deadline = None
    finally:
        if subscription.poll() is None:
            subscription.terminate()
        try:
            subscription.wait(timeout=2)
        except subprocess.TimeoutExpired:
            subscription.kill()
            subscription.wait(timeout=2)
        reader.join(timeout=1)
        subscription.stdout.close()


if __name__ == '__main__':
    main()
