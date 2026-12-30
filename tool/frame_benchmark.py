"""Replay the release smoke flow with repeatable Android gestures on a fresh CI emulator."""
import statistics
import json
import re
import time
from release_smoke import PKG, OUT, find, launch, prepare_emulator, shell, tap

prepare_emulator()
results = {}


def measure(name, action):
    time.sleep(2)
    pid = shell('pidof', PKG)
    shell('logcat', '-c')
    action()
    time.sleep(2)
    assert shell('pidof', PKG) == pid
    log = shell('logcat', '-d', '--pid=' + pid)
    frames = [tuple(map(int, row)) for row in re.findall(r'PipFrame (\d+) (\d+) (\d+)', log)]
    assert len(frames) >= 5, (name, len(frames), log[-1600:])
    (OUT / (name + '.csv')).write_text('build_us,raster_us,span_us\n' +
        '\n'.join(','.join(map(str, frame)) for frame in frames))
    values = {'samples': len(frames), 'over16': sum(max(x,y)>16667 for x,y,_ in frames)}
    for label, col in zip(['build','raster','span'], zip(*frames)):
        values[label] = [round(statistics.median(col)/1000,2),
                         round(sorted(col)[int(.95*len(col))]/1000,2)]
    results[name] = values
    print('FRAME_RESULT', name, json.dumps(values), flush=True)
    (OUT / 'results.json').write_text(json.dumps(results))
    (OUT / (name+'.txt')).write_text(shell('dumpsys','meminfo',PKG))


def scroll():
    for _ in range(4):
        for a,b in [('1300','500'),('500','1300')]:
            shell('input','swipe','450',a,'450',b,'400')
            time.sleep(.75)


launch()
tap('Skip setup & open app')
find('Add Trade')
measure('overview', scroll)
tap('Journal')
find('Calendar')
measure('journal', scroll)
tap('Insights')
find('Performance')
measure('insights', scroll)
measure('tabs', lambda: [tap(tab) for tab in ['Overview','Journal','Insights']*2])
