#!/usr/bin/env python3
# labrun.py <arch> <lab> [keep]
# Build one lab with rebuild.py -b -L, start it with labtainer -q -r, check each container
# (architecture, systemd state, capinout, a login shell), stop it, and append a JSON line to
# $RUN_DIR/results-<arch>.jsonl.  arch is arm64 or amd64; on an x86_64 host arm64 runs under
# qemu-user emulation (DOCKER_DEFAULT_PLATFORM).  Needs LABTAINER_DIR and an X display (DISPLAY).
# Removes the lab's images afterwards unless a third argument is given.
import json, os, subprocess, sys, time, glob, re
W=os.environ['LABTAINER_DIR']; S=os.environ.get('RUN_DIR', os.getcwd())
arch, lab = sys.argv[1], sys.argv[2]
keep = len(sys.argv) > 3
env = dict(os.environ, LABTAINER_DIR=W, DISPLAY=os.environ.get('DISPLAY', ':0'), PATH='./bin:'+os.environ['PATH'])
if arch == 'arm64': env['DOCKER_DEFAULT_PLATFORM']='linux/arm64'
else: env.pop('DOCKER_DEFAULT_PLATFORM', None)
SD=W+'/scripts/labtainer-student'
def run(cmd, t=1800, cwd=SD):
    try:
        p=subprocess.run(cmd, shell=True, cwd=cwd, env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=t)
        return p.returncode, p.stdout.decode(errors='replace')
    except subprocess.TimeoutExpired as e:
        return 124, (e.stdout or b'').decode(errors='replace')+'\nTIMEOUT'
want_arch = 'aarch64' if arch=='arm64' else 'x86_64'
r={'lab':lab,'arch':arch,'when':time.strftime('%Y-%m-%dT%H:%M:%SZ', time.gmtime())}
log=open('%s/run-%s-%s.log' % (S, arch, lab),'w')
def L(t, o): log.write('=== %s\n%s\n' % (t, o)); log.flush()
conts=[l.split()[1] for l in open(W+'/labs/%s/config/start.config'%lab) if l.strip().startswith('CONTAINER')]
r['containers']=len(conts)
def images():
    rc,o=run("docker images --format '{{.Repository}}' | grep -E '^%s\\.[^/]+\\.student$'" % re.escape(lab)); return [x for x in o.split() if x]
# build
ok=False
for n in (1,2):
    rc,o=run('./bin/rebuild.py -b -L %s' % lab, 2400); L('build %d rc=%s'%(n,rc), o[-6000:])
    im=images()
    archs=[run("docker image inspect -f '{{.Architecture}}' %s" % i)[1].strip() for i in im]
    if len(im)>=len(conts) and all(a==arch for a in archs): ok=True; break
r['built']=ok; r['images']=len(images())
if ok:
    sizes={}
    for i in images(): sizes[i]=run("docker image inspect -f '{{.Size}}' %s" % i)[1].strip()
    r['image_bytes']=sizes
    for f in glob.glob(os.path.expanduser('~/labtainer_xfer/%s/*.lab' % lab)): 
        if 'walkthrough' not in f: os.remove(f)
    rc,o=run('timeout -k 10 420 ./bin/labtainer %s -q -r' % lab, 460); L('start rc=%s'%rc, o[-4000:]); r['start_rc']=rc
    time.sleep(20 if arch=='arm64' else 8)
    rc,o=run("docker ps --format '{{.Names}}' | grep -E '^%s\\.'" % re.escape(lab)); up=[x for x in o.split() if x]
    r['running']=len(up); st={}; good=0
    for c in up:
        rc,o=run("docker exec %s sh -c 'uname -m; (systemctl is-system-running 2>&1 | head -1); file -L /usr/sbin/capinout 2>/dev/null | grep -c -i -E \"aarch64|x86-64\"; su - $(ls /home | head -1) -c \"echo shell-ok\" 2>&1 | tail -1'" % c, 120)
        p=o.strip().split('\n'); st[c.split('.')[1]]=' / '.join(p)
        if p and p[0]==want_arch: good+=1
    r['state']=st; r['started']= (len(up)>=len(conts) and good==len(up))
    r['systemd']= 'running' if st and all(('running' in v or 'degraded' in v) for v in st.values()) else ('partial' if any(('running' in v or 'degraded' in v) for v in st.values()) else 'not running')
    r['exercised']= bool(st) and all('shell-ok' in v for v in st.values())
    rc,o=run('timeout -k 10 600 ./bin/stoplab %s' % lab, 640); L('stop rc=%s'%rc, o[-3000:])
    labs=[f for f in glob.glob(os.path.expanduser('~/labtainer_xfer/%s/*.lab' % lab)) if 'walkthrough' not in f]
    r['stopped']= len(labs)>0
    os.makedirs('%s/lab-%s' % (S, arch), exist_ok=True)
    for f in labs: run('cp "%s" %s/lab-%s/' % (f, S, arch))
    run("docker ps -aq --filter name='^%s\\.' | xargs -r docker rm -f" % re.escape(lab))
    if not keep:
        for i in images(): run('docker rmi -f %s %s.tmp' % (i,i))
open('%s/results-%s.jsonl' % (S, arch),'a').write(json.dumps(r)+'\n')
print(json.dumps({k:v for k,v in r.items() if k not in ('state','image_bytes')}))
