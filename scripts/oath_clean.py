"""Reproduce the Pages build in a fresh directory, from a Git tree only."""
from pathlib import Path
from tempfile import TemporaryDirectory
import subprocess as sp
import sys, tarfile, zipfile, re, hashlib

root=Path(__file__).resolve().parents[1]
tree=sys.argv[1] if len(sys.argv)>1 else 'HEAD'
commit=sp.check_output(['git','rev-parse','--verify',tree+'^{tree}'],cwd=root,text=True).strip()
print('Source tree:',commit,flush=True)
with TemporaryDirectory() as folder:
    directory=Path(folder)
    with sp.Popen(['git','archive',commit,'projects/oath','scripts/oath_pages.py','GAME.md'],
                  stdout=sp.PIPE,cwd=root) as p:
        with tarfile.open(fileobj=p.stdout,mode='r|') as src:
            src.extractall(directory,filter='data')
        assert p.wait()==0
    game=directory/'projects/oath'
    assert not (game/'.godot').exists()
    (game/'build/web').mkdir(parents=True)
    for line in (game/'MEDIA.sha256').read_text().splitlines():
        digest,name=line.split('  ',1)
        assert hashlib.sha256((game/name).read_bytes()).hexdigest()==digest, name
    for flags in [['--import'],['--quit-after','20'],['--export-release','Web','build/web/index.html']]:
        r=sp.run(['godot','--headless',*flags],cwd=game,stdout=sp.PIPE,stderr=sp.STDOUT,text=True,timeout=180)
        print(flags,'rc',r.returncode,flush=True)
        if r.returncode or re.search('ERROR:|SCRIPT ERROR',r.stdout):
            print(r.stdout[-5000:])
            raise SystemExit(1)
    sp.run([sys.executable,'scripts/oath_pages.py','--stage'],cwd=directory,check=True)
    output=root/'projects/oath/build'
    output.mkdir(exist_ok=True,parents=True)
    with zipfile.ZipFile(output/'The-Forgotten-Oath-Web.zip','w',zipfile.ZIP_DEFLATED) as z:
        for item in (game/'.godot/oath-pages').glob('*'):
            z.write(item,item.name)
        z.write(directory/'GAME.md','PLAY.md')
    with zipfile.ZipFile(output/'The-Forgotten-Oath-Web.zip') as z:
        assert z.testzip() is None
    print('Clean rebuild and archive verification passed')
