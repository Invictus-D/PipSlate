"""Exercise the release APK on a fresh hosted Android emulator, never a personal device."""
import pathlib
import re
import subprocess
import time
import xml.etree.ElementTree as ET

PKG = 'com.app.PipSlate'
OUT = pathlib.Path('perf-smoke-evidence')
OUT.mkdir(exist_ok=True)


def adb(*args):
    return subprocess.check_output(['adb', *args], timeout=40)


def shell(*args):
    return adb('shell', *args).decode().strip()


def capture(name):
    (OUT / (name + '.png')).write_bytes(adb('exec-out', 'screencap', '-p'))


def find(label, retries=12):
    for _ in range(retries):
        time.sleep(1)
        shell('uiautomator', 'dump', '/sdcard/views.xml')
        raw = adb('exec-out', 'cat', '/sdcard/views.xml')
        (OUT / 'views.xml').write_bytes(raw)
        nodes = list(ET.fromstring(raw).iter('node'))
        if any(n.get('text') == "Quickstep isn't responding" for n in nodes):
            for n in nodes:
                if n.get('text') == 'Close app' and n.get('package') == 'android':
                    x, y, x2, y2 = map(int, re.findall(r'\d+', n.get('bounds')))
                    shell('input', 'tap', str((x+x2)//2), str((y+y2)//2))
                    time.sleep(3)
                    break
            continue
        for node in nodes:
            if node.get('package') != PKG:
                continue
            if any(label.casefold() in node.get(key, '').casefold().splitlines()
                   for key in ('text', 'content-desc', 'hint')):
                return map(int, re.findall(r'\d+', node.get('bounds')))
    capture('last-view')
    raise AssertionError(f'Missing Android view: {label}')


def tap(label):
    x, y, x2, y2 = find(label)
    shell('input', 'tap', str((x+x2)//2), str((y+y2)//2))
    time.sleep(1)


def launch():
    print(shell('am', 'start', '-W', '-n', PKG + '/.MainActivity'))
    time.sleep(5)


def prepare_emulator():
    assert shell('getprop', 'ro.kernel.qemu') == '1' or shell('getprop', 'ro.boot.qemu') == '1'
    if int(float(shell('cat', '/proc/uptime').split()[0])) < 100:
        time.sleep(55)
    shell('logcat', '-c')


if __name__ == '__main__':
    prepare_emulator()
    try:
        launch()
        tap('Skip setup & open app')
        find('Add Trade')
        capture('overview')
        pid = shell('pidof', PKG)
        assert pid
        tap('Journal')
        find('Calendar')
        capture('journal')
        shell('input', 'swipe', '450', '1300', '450', '500', '450')
        tap('Calendar')
        find('Previous month')
        capture('calendar')
        tap('Insights')
        find('Performance')
        capture('insights')
        tap('Overview')
        find('Add Trade')
        capture('overview-return')
        assert shell('pidof', PKG) == pid
        shell('am', 'force-stop', PKG)
        launch()
        find('Add Trade')
        capture('warm-launch')
        print('Release smoke passed: onboarding, Overview, Journal, Calendar, Insights, restart.')
    finally:
        logs = shell('logcat', '-d', 'AndroidRuntime:E', 'flutter:E', '*:S')
        (OUT / 'runtime.txt').write_text(logs)
        print(logs[-16000:])
        assert not ('FATAL EXCEPTION' in logs and f'Process: {PKG}' in logs)
        assert 'Unhandled Exception' not in logs
