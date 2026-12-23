#!/usr/bin/env python3
# gradeall.py <arch>: run gradelab over the .lab files that labrun.py saved in $RUN_DIR/lab-<arch>
# and record whether it produced a grade table, in $RUN_DIR/grades-<arch>.jsonl.
# gradelab uses labtainer.grader on amd64 and labtainer.grader2 elsewhere (HostArch.graderName).
import glob, json, os, subprocess, sys, shutil
W=os.environ['LABTAINER_DIR']; S=os.environ.get('RUN_DIR', os.getcwd()); arch=sys.argv[1]
env=dict(os.environ, LABTAINER_DIR=W, DISPLAY=os.environ.get('DISPLAY', ':0'), PATH='./bin:'+os.environ['PATH'])
if arch=='arm64': env['DOCKER_DEFAULT_PLATFORM']='linux/arm64'
done=set()
try: done={json.loads(l)['lab'] for l in open('%s/grades-%s.jsonl'%(S,arch))}
except Exception: pass
def sh(c,t=600):
    try: return subprocess.run(c,shell=True,cwd=W+'/scripts/labtainer-instructor',env=env,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,timeout=t).stdout.decode(errors='replace')
    except subprocess.TimeoutExpired: return 'TIMEOUT'
if True:
    for f in sorted(glob.glob('%s/lab-%s/*.lab'%(S,arch))):
        lab=os.path.basename(f)[:-4].split('.')[-1]
        if lab in done: continue
        x=os.path.expanduser('~/labtainer_xfer/%s'%lab); os.makedirs(x,exist_ok=True)
        for g in glob.glob(x+'/*.lab'):
            if 'walkthrough' not in g: os.remove(g)
        shutil.copy(f,x)
        sh('docker rm -f %s-igrader'%lab)
        o=sh('timeout -k 10 420 ./bin/gradelab %s'%lab, 460)
        ia=sh("docker inspect -f '{{.Image}}' %s-igrader | xargs docker image inspect -f '{{.Architecture}}'"%lab).strip()
        sh('docker rm -f %s-igrader'%lab)
        rows=[l for l in o.split('\n') if l.startswith('student_at')]
        ok=len(rows)>0 and 'Error occurred' not in o and 'Traceback' not in o
        open('%s/grades-%s.jsonl'%(S,arch),'a').write(json.dumps({'lab':lab,'graded':ok,'grader_arch':ia,'row':rows[0] if rows else '', 'tail':o[-600:] if not ok else ''})+'\n')
print(open('%s/grades-%s.jsonl'%(S,arch)).read().count('"graded": true'), 'graded ok')
