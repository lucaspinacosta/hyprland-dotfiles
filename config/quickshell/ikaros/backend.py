#!/usr/bin/env python3
import json, os, subprocess, time, sys, shutil, pathlib, glob
HOME=pathlib.Path.home(); WAY=HOME/'.config/waybar'; CACHE=HOME/'.cache/ikaros-widgets'
def run(*args):
 try: return subprocess.check_output(args,stderr=subprocess.DEVNULL,text=True,timeout=4).strip()
 except (OSError,subprocess.SubprocessError): return ''
def script(name,*args):
 try: return json.loads(run('sh',str(WAY/name),*args)).get('text','—')
 except (ValueError,AttributeError): return '—'
def cpu():
 def sample():
  a=list(map(int,open('/proc/stat').readline().split()[1:9])); return sum(a),a[3]+a[4]
 a,b=sample(); time.sleep(.15); c,d=sample(); return round(100*(1-(d-b)/max(1,c-a)))
def state():
 m={k.rstrip(':'):int(v.split()[0]) for k,v in (l.split(':',1) for l in open('/proc/meminfo'))}; disk=shutil.disk_usage(HOME)
 bat=[]
 for p in glob.glob('/sys/class/power_supply/*/capacity'):
  try: bat.append(int(pathlib.Path(p).read_text()))
  except OSError: pass
 vol=run('wpctl','get-volume','@DEFAULT_AUDIO_SINK@'); bright=run('brightnessctl','-m').split(',');
 try: volume=round(float(vol.split()[1])*100)
 except (ValueError,IndexError): volume=0
 try: brightness=int(bright[3].rstrip('%'))
 except (ValueError,IndexError): brightness=0
 try: hist=json.loads(run('dunstctl','history')); entries=hist.get('data',[]); entries=entries[0] if entries and isinstance(entries[0],list) else entries; notices=[str(x.get('summary',{}).get('data',''))+' — '+str(x.get('body',{}).get('data','')) for x in entries[:5] if isinstance(x,dict)]
 except (ValueError,AttributeError,TypeError): notices=[]
 return dict(cpu=cpu(),ram=round(100*(1-m['MemAvailable']/m['MemTotal'])),disk=round(100*disk.used/disk.total),battery=round(sum(bat)/len(bat)) if bat else -1,cpuTemp=script('temperature.sh','cpu'),gpuTemp=script('temperature.sh','gpu'),fan=script('fan.sh'),coffee=script('coffee-mode.sh','--status'),tlp=script('tlp-profile.sh'),media=script('media.sh'),volume=volume,brightness=brightness,wifi=run('nmcli','radio','wifi'),bluetooth='yes' if 'Powered: yes' in run('bluetoothctl','show') else 'no',dnd=run('dunstctl','is-paused'),notices=notices)
if sys.argv[1:]==['weather']:
 print(run('curl','-fsS','--max-time','3','https://wttr.in/?format=%c+%t+%C') or 'Weather unavailable')
else: print(json.dumps(state()))
