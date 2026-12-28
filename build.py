from pathlib import Path
import titlemap,elites,chaingun,wavefx,emberfx,frostfx,bladefx
import zipfile,subprocess,os,warnings
# Preserve both original sets of mugshots, including duplicate lump names.
warnings.filterwarnings("ignore",message="Duplicate name: .*Graphics/Mugshots/")
root=Path(__file__).resolve().parent
os.chdir(root)
compiler=Path(os.environ.get("ACC_DIR","../DoomBuilderEnhanced/runtime/Compilers/ZDoom")).resolve()
subprocess.run([compiler/"acc.exe","-i",compiler,"source/ACS.acs","ACS.o"],check=True)
out="DoomFighters-Enhanced.pk3"
with zipfile.ZipFile("DoomFighters.v04b.pk3") as original, zipfile.ZipFile(out,"w",8) as pkg:
 voxel_path=Path(os.environ.get("VOXEL_DOOM", Path.home()/"Downloads/VoxelDoom_v2.4.pk3"))
 with zipfile.ZipFile(voxel_path) as voxel:
    pkg.writestr("licenses/VoxelDoom.txt",voxel.read("LICENSE"))
    for asset in voxel.infolist():
        if not asset.is_dir(): pkg.writestr(asset.filename,voxel.read(asset))
 for item in original.infolist():
    n=item.filename
    if n=='======' or n.startswith("Sprites/Monsters/"):continue
    file=Path('source')/n
    data=original.read(item)
    if n=='CREDITS': data+=b"\nIncludes Cheello's Voxel Doom 2.4. See licenses/VoxelDoom.txt.\n"
    if n=='MODELDEF': data+=wavefx.model()+bladefx.models()+Path("source/chaingun.def").read_bytes()
    if n=="GLDEFS": data+=b"\npointlight DFHeat { color 1.0 0.45 0.09 size 86 }\nobject DFFlare { frame DFMZ { light DFHeat } }\npointlight DFIonLight { color 0.1 0.55 1.0 size 98 }\nobject DFIonFlash { frame DFMZ { light DFIonLight } }\npointlight DFNovaLight { color 0.32 1.0 0.14 size 135 }\nobject DFNovaFlash { frame DFMZ { light DFNovaLight } }\n"
    if n=='GLDEFS': data+=Path("source/retro.gldefs").read_bytes()
    if n=='Actors/Cyberdemon.dec': data=data.replace(b' A_GiveToTarget("DamageFlash",1)',b'')
    if n=='SNDINFO': data+=b'\nDFKame sounds/dfkame.wav\nDFThunder sounds/dfzap.wav\nDFGale sounds/dfgale.wav\n'+Path('source/rumble.snd').read_bytes()
    if n=='ACS/ACS.o': data=Path('ACS.o').read_bytes()
    elif file.is_file() and n not in ['CREDITS','CHANGELOG.txt','FONTDEFS','SNDINFO','GLDEFS','DECALDEF','LOADACS'] and not n.startswith('MODELDEF'):
        data=file.read_bytes()
    if n=='Graphics/Menu/TITLEPIC.png': data=Path('source/TITLEPIC.png').read_bytes()
    if n.startswith('Actors/') and (b'Death.DFFinish:' in data or n in ('Actors/Cyberdemon.dec','Actors/SpiderMastermind.dec')):
        data=frostfx.death(data)
    pkg.writestr(n,elites.patch(n,data))
 import chaingun
 wavefx.build(original,pkg)
 emberfx.build(pkg)
 elites.effects(pkg)
 frostfx.build(pkg)
 bladefx.build(pkg)
 chaingun.flash(original,pkg)
 chaingun.meters(pkg)
 chaingun.credit(pkg)
 chaingun.chain_links(pkg)
 chaingun.arc_guide(pkg)
 chaingun.hurricane(pkg)
 chaingun.hurricane(pkg,True)
 pkg.writestr('maps/TITLEMAP.wad',titlemap.build())
 pkg.writestr('maps/DFTRAIN.wad',titlemap.build(True))
 pkg.write('source/ember.fp','shaders/ember.fp')
 pkg.write('source/dfimpact.fp','shaders/dfimpact.fp')
 pkg.write('source/DFELOGO.png','Graphics/Menu/DFELOGO.png')
 pkg.write('source/dfretro.fp','shaders/dfretro.fp')
 pkg.write('source/menu.textures','TEXTURES')
 pkg.writestr('ZSCRIPT',Path('source/ZSCRIPT').read_text().replace('#include "wave.zs"',Path('source/wave.zs').read_text()).replace('#include "spin.zs"',Path('source/spin.zs').read_text()).replace('#include "barrel.zs"',Path('source/barrel.zs').read_text()).replace('#include "squad.zs"',Path('source/squad.zs').read_text()).replace('#include "practice.zs"',Path('source/practice.zs').read_text()).replace('#include "health.zs"',Path('source/health.zs').read_text()).replace('#include "hook.zs"',Path('source/hook.zs').read_text()).replace('#include "blood.zs"',Path('source/blood.zs').read_text())+Path('source/retro.zs').read_text()+Path('source/elite.zs').read_text()+Path('source/inferno.zs').read_text())
with zipfile.ZipFile(out) as pkg,zipfile.ZipFile('DoomFighters.v04b.pk3') as original:
 assert pkg.read("MODELDEF").startswith(original.read("MODELDEF"))
 assert not any(n.startswith('Sprites/Monsters/') for n in pkg.namelist())
 assert all("Sprites/DFEB"+letter+"0.png" in pkg.namelist() for letter in "ABCDEFGH")
 with zipfile.ZipFile(voxel_path) as voxel:
    for asset in voxel.infolist():
        if not asset.is_dir(): assert pkg.read(asset.filename)==voxel.read(asset),asset.filename
 assert pkg.testzip() is None
 for n in original.namelist():
    if n=='Graphics/Menu/TITLEPIC.png':
        assert pkg.read(n)==Path('source/TITLEPIC.png').read_bytes()
        continue
    if not n.startswith('Sprites/Monsters/') and n.startswith(('Graphics/','Sprites/','Models/','Music/','Sounds/')):
        assert original.read(n)==pkg.read(n),n
 assert [original.read(i) for i in original.infolist() if i.filename!="Graphics/Menu/TITLEPIC.png" and i.filename.startswith("Graphics/")] == [pkg.read(i) for i in pkg.infolist() if i.filename!="Graphics/Menu/TITLEPIC.png" and i.filename.startswith("Graphics/") and i.filename in original.NameToInfo]
 print('Verified archive and unchanged HUD art, original models, effect sprites and sound.')

