import { execFileSync } from 'node:child_process';
import fs from 'node:fs';
import { join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const [platform, rootArg, archive, models] = process.argv.slice(2);
if (!['iphoneos','iphonesimulator','android'].includes(platform) || !rootArg || !archive || !models)
  throw Error('Expected iphoneos|iphonesimulator|android OUT ARCHIVE MODEL_DIR');
const root = resolve(rootArg);
const repo = fileURLToPath(new URL('../', import.meta.url));
const run = (bin, ...args) => execFileSync(bin, args, {cwd:repo, stdio:'inherit'});
const metadata = JSON.parse(fs.readFileSync(join(repo,'godai/model-candidates.json')));
run(process.execPath, 'scripts/check_godai_model_candidates.mjs', resolve(models));
const out = join(root, platform);
fs.mkdirSync(root, {recursive:true});
const tmp = fs.mkdtempSync(join(root, '.staging-'));
if (fs.existsSync(out)) throw Error('Choose a new output directory');
function build(id, ...flags) {
  const dir = join(root, id);
  run('cmake','-S','godai/native','-B',dir,'-G','Ninja','-DGODAI_ARCHIVE='+resolve(archive),
    '-DCMAKE_BUILD_TYPE=Release','-DCMAKE_TRY_COMPILE_TARGET_TYPE=STATIC_LIBRARY',...flags);
  run('cmake','--build',dir,'--target','godai_native','--parallel','3');
  return dir;
}
if (platform === 'android') {
  const ndk = process.env.ANDROID_NDK_HOME;
  if (!ndk) throw Error('ANDROID_NDK_HOME required');
  for (const abi of ['arm64-v8a','x86_64']) {
    const dir = build(abi,'-DCMAKE_TOOLCHAIN_FILE='+join(ndk,'build/cmake/android.toolchain.cmake'),
      '-DCMAKE_HAVE_LIBC_PTHREAD=1','-DANDROID_PLATFORM=android-26','-DANDROID_STL=c++_static','-DANDROID_ABI='+abi);
    const dest = join(tmp,'jni',abi);
    fs.mkdirSync(dest,{recursive:true});
    fs.copyFileSync(join(dir,'libgodai_native.so'),join(dest,'libgodai_native.so'));
  }
  const dest = join(tmp,'assets/godai');
  fs.mkdirSync(dest,{recursive:true});
  for (const [tier,m] of metadata.entries()) {
    const fd = fs.openSync(join(models,m.file),'r');
    m.parts = 0;
    try {
      const buf = Buffer.alloc(1024*1024);
      for (let left=m.bytes;left>0;) {
        const part = fs.openSync(join(dest,tier+'-'+(m.parts++)+'.gpart'),'wx');
        try {
          for (let count=Math.min(left,512*1024*1024);count>0;) {
            const n = fs.readSync(fd,buf,0,Math.min(count,buf.length),null);
            if (!n) throw Error('Incomplete model');
            fs.writeFileSync(part,buf.subarray(0,n));
            count-=n; left-=n;
          }
        } finally { fs.closeSync(part); }
      }
    } finally { fs.closeSync(fd); }
  }
  fs.writeFileSync(join(dest,'models.json'),JSON.stringify(metadata));
} else {
  const dir = build(platform==='iphoneos'?'ios':'sim','-DCMAKE_SYSTEM_NAME=iOS',
    '-DCMAKE_OSX_ARCHITECTURES=arm64','-DCMAKE_OSX_DEPLOYMENT_TARGET=18.5','-DCMAKE_OSX_SYSROOT='+platform);
  const libs = fs.readdirSync(dir,{recursive:true}).filter(p=>/^lib(godai_native|llama|ggml[-a-z0-9_]*)\.a$/.test(p.split('/').pop()));
  if (libs.length<5) throw Error('Incomplete native archives');
  run('xcrun','libtool','-static','-o',join(tmp,'libgodai_native.a'),...libs.map(p=>join(dir,p)));
  fs.mkdirSync(join(tmp,'GodaiModels'));
  for (const m of metadata) fs.copyFileSync(join(models,m.file),join(tmp,'GodaiModels',m.file));
}
fs.renameSync(tmp,out);
