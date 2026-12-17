#!/usr/bin/env python3
import json, os, subprocess, time, sys, shutil, pathlib, glob, tempfile, fcntl, hashlib
from contextlib import contextmanager
HOME=pathlib.Path.home(); WAY=HOME/'.config/waybar'; CACHE=HOME/'.cache/ikaros-widgets'
NOTES=HOME/'.local/state/ikaros/notes.txt'
@contextmanager
def notes_lock():
 NOTES.parent.mkdir(mode=0o700,parents=True,exist_ok=True)
 fd=os.open(NOTES.parent/'.notes.lock',os.O_CREAT|os.O_RDWR|os.O_CLOEXEC,0o600)
 try:
  fcntl.flock(fd,fcntl.LOCK_EX)
  yield
 finally:
  os.close(fd)
def notes_state():
 try: data=NOTES.read_bytes()
 except FileNotFoundError: return {'text':'','version':'missing'}
 return {'text':data.decode('utf-8'),'version':hashlib.sha256(data).hexdigest()}
def read_notes():
 with notes_lock(): return notes_state()
def write_notes(text,version):
 with notes_lock():
  if notes_state()['version']!=version: return None
  fd,path=tempfile.mkstemp(prefix='.notes-',dir=NOTES.parent)
  try:
   with os.fdopen(fd,'w',encoding='utf-8',newline='') as f:
    f.write(text); f.flush(); os.fsync(f.fileno())
   os.replace(path,NOTES)
   directory=os.open(NOTES.parent,os.O_RDONLY|os.O_DIRECTORY)
   try: os.fsync(directory)
   finally: os.close(directory)
  finally:
   if os.path.exists(path): os.unlink(path)
  return hashlib.sha256(text.encode('utf-8')).hexdigest()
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
def phone():
 base=('busctl','--user','--auto-start=no','--timeout=2','--json=short')
 service='org.kde.kdeconnect'; interface='org.kde.kdeconnect.device'
 deadline=time.monotonic()+8
 def query(*args):
  remaining=deadline-time.monotonic()
  if remaining<=0: return None
  try: return subprocess.check_output((*base,*args),stderr=subprocess.DEVNULL,text=True,timeout=min(2,remaining)).strip()
  except (OSError,subprocess.SubprocessError): return None
 def prop(path,iface,name):
  try: return json.loads(query('get-property',service,path,iface,name))['data']
  except (ValueError,KeyError,TypeError): return None
 tree=query('tree',service,'--list')
 if tree is None: return 'Phone unavailable'
 found=False; unknown=False
 for p in tree.splitlines():
  if not p.startswith('/modules/kdeconnect/devices/') or p.count('/')!=4: continue
  kind=prop(p,interface,'type')
  if kind is None: unknown=True; continue
  if kind!='phone': continue
  paired=prop(p,interface,'isPaired')
  if paired is None: unknown=True; continue
  if not paired: continue
  found=True
  reachable=prop(p,interface,'isReachable')
  if reachable is None: unknown=True; continue
  if reachable:
   charge=prop(p+'/battery',interface+'.battery','charge')
   return 'Connected · Battery '+(str(charge)+'%' if isinstance(charge,int) and 0<=charge<=100 else 'unavailable')
 return 'Phone disconnected' if found and not unknown else 'Phone unavailable'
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
 return dict(cpu=cpu(),ram=round(100*(1-m['MemAvailable']/m['MemTotal'])),disk=round(sum(bat)/len(bat)) if bat else -1,cpuTemp=script('temperature.sh','cpu'),gpuTemp=script('temperature.sh','gpu'),fan=script('fan.sh'),coffee=script('coffee-mode.sh','--status'),tlp=script('tlp-profile.sh'),media=script('media.sh'),volume=volume,brightness=brightness,wifi=run('nmcli','radio','wifi'),bluetooth='yes' if 'Powered: yes' in run('bluetoothctl','show') else 'no',dnd=run('dunstctl','is-paused'),notices=notices)
if __name__=='__main__':
 if sys.argv[1:]==['weather']:
  print(run('curl','-fsS','--max-time','3','https://wttr.in/?format=%c+%t+%C') or 'Weather unavailable')
 elif sys.argv[1:]==['phone']:
  print(phone())
 elif sys.argv[1:]==['notes-read']:
  try: print(json.dumps(read_notes(),ensure_ascii=True))
  except (OSError,UnicodeError): sys.exit(1)
 elif sys.argv[1:]==['notes-write']:
  try:
   data=json.loads(sys.stdin.readline())
   if not isinstance(data,dict) or not isinstance(data.get('text'),str) or not isinstance(data.get('version'),str): sys.exit(1)
   version=write_notes(data['text'],data['version'])
   if version is None: sys.exit(3)
   print(json.dumps(version))
  except (OSError,UnicodeError,ValueError): sys.exit(1)
 else: print(json.dumps(state()))
