"""Build the two silent website cuts from the approved previews, at their native 25 fps.

Run with Python 3, numpy, opencv-python and FFmpeg (or imageio-ffmpeg).
The preview sources stay intact. The browser uses the same chapter frames as this edit.
"""
from pathlib import Path
import shutil
import subprocess as sp
import tempfile

import cv2 as cv
import numpy as np

ROOT = Path(__file__).resolve().parents[1] / 'site' / 'assets'
FFMPEG = shutil.which('ffmpeg')
if not FFMPEG:
    from imageio_ffmpeg import get_ffmpeg_exe
    FFMPEG = get_ffmpeg_exe()

# Source frame order. Exclude the one-frame insert in Zweifel and the five-frame
# tail of Crumble. Cut from the stage rig to the garage ceiling, then end on the hand.
EDIT = [
    ('zweifel', [*range(42), *range(43, 87)]),
    ('live', list(range(79))),
    ('crumble', [*range(26, 52), *range(13, 26), *range(13)]),
]
FPS = 25
STARTS = [sum(len(frames) for _, frames in EDIT[:i]) for i in range(len(EDIT))]
LENGTH = sum(len(frames) for _, frames in EDIT)


def shots(name, order, portrait):
    suffix = 'mobile' if portrait and name == 'zweifel' else 'preview'
    path = ROOT / f'{name}-{suffix}.mp4'
    # Specify the colour matrix on both sides of RGB compositing.
    decoder = sp.Popen([FFMPEG, '-v', 'error', '-i', str(path), '-an', '-vf',
                        'scale=in_color_matrix=bt709:in_range=tv:out_range=full',
                        '-pix_fmt', 'bgr24', '-f', 'rawvideo', '-'], stdout=sp.PIPE)
    shape = (1080, 1920, 3) if name == 'zweifel' and not portrait else (1920, 1080, 3)
    cache = {}
    read = 0
    with decoder:
        for index in order:
            while read <= index:
                data = decoder.stdout.read(1920 * 1080 * 3)
                if len(data) != 1920 * 1080 * 3:
                    raise ValueError(f'Missing frame {read} in {path}')
                if read in order:
                    cache[read] = np.frombuffer(data, np.uint8).reshape(shape)
                read += 1
            yield cache.pop(index)
        decoder.stdout.read()
    if decoder.returncode:
        raise RuntimeError(f'Cannot decode {path}')


def smooth(t):
    t = np.clip(t, 0, 1)
    return t * t * (3 - 2 * t)


def push(image, factor, x=.5, y=.5):
    if factor <= 1:
        return image
    h, w = image.shape[:2]
    matrix = cv.getRotationMatrix2D((w*x, h*y), 0, factor)
    return cv.warpAffine(image, matrix, (w, h), flags=cv.INTER_CUBIC,
                         borderMode=cv.BORDER_REFLECT_101)


def stage(name):
    # For 16:9, keep the full height of the camera negative on the left.
    # A wider, darker view from the same project carries across behind the title.
    festival = name == 'live'
    back = cv.imread(str(ROOT / ('in-litore-2.webp' if festival else 'crumble-1.webp')))
    x = np.arange(1920, dtype=np.float32)[None, :]
    gain = (.28 + .36 * smooth((x-920) / 1100) + .18 * smooth((270-x)/270))[..., None]
    if not festival:
        gain *= .67
    left, width = 300, 608
    axis = np.arange(width, dtype=np.float32)[None, :]
    # Fine, directional film-edge falloff. Keep the centre and original logos clean.
    alpha = (smooth(axis/3) * smooth((width-1-axis)/3))[..., None]

    def project(shot, t):
        k = (1.05 if festival else 1.31) + .075 * smooth(t)
        y = (.709 - .025*t) if festival else (.28 + .02*t)
        scale = 1920 / back.shape[1] * k
        matrix = np.float32([[scale, 0, (1-k)*960], [0, scale, 540-y*scale*back.shape[0]]])
        base = cv.warpAffine(back, matrix, (1920, 1080), flags=cv.INTER_CUBIC,
                             borderMode=cv.BORDER_REFLECT_101)
        out = (base * gain).astype(np.uint8)
        plane = cv.resize(shot, (width, 1080), interpolation=cv.INTER_AREA)
        crop = out[:, left:left+width]
        crop[:] = plane*alpha + crop*(1-alpha)
        return out
    return project


def cut(portrait):
    for name, order in EDIT:
        compose = stage(name) if not portrait and name != 'zweifel' else None
        for n, frame in enumerate(shots(name, order, portrait)):
            if name == 'zweifel':
                # Ease towards the first close-up, then follow the hand into the stage light.
                if n < 42:
                    frame = push(frame, 1+.067*smooth(n/41), .49, .405)
                if n >= 80:
                    frame = push(frame, 1+.085*smooth((n-80)/6), .53, .62)
            elif name == 'crumble' and n >= 39:
                frame = push(frame, 1+.035*smooth((n-39)/12), .56, .39)
            # Match the cyan raised hands to the overhead beam with a short
            # highlight bloom. It is driven only by existing highlights.
            if (name == 'zweifel' and n >= 82) or (name == 'live' and n < 4):
                strength = [0.08, .20, .40, .65][n-82 if name == 'zweifel' else 3-n]
                low = cv.resize(frame, None, fx=.125, fy=.125, interpolation=cv.INTER_AREA)
                glow = cv.GaussianBlur(cv.subtract(low, (99, 99, 99, 0)), (0,0), 6)
                bloom = cv.resize(glow, (frame.shape[1],frame.shape[0]))
                frame = cv.addWeighted(frame, 1, bloom, strength, 0)
            if compose:
                frame = compose(frame, n/(len(order)-1))
            yield frame


def encode(folder, portrait):
    size = '1080x1920' if portrait else '1920x1080'
    dest = folder / ('studio-cut-mobile.mp4' if portrait else 'studio-cut.mp4')
    command = [FFMPEG, '-loglevel', 'error', '-y', '-f', 'rawvideo', '-pix_fmt', 'bgr24',
               '-s', size, '-r', str(FPS), '-i', '-', '-an',
               '-vf', 'scale=out_color_matrix=bt709:in_range=full:out_range=tv,format=yuv420p',
               '-colorspace', 'bt709', '-color_primaries', 'bt709', '-color_trc', 'bt709',
               '-c:v', 'libx264', '-crf', '20', '-preset', 'slow', '-maxrate', '5300k',
               '-bufsize', '7400k', '-g', '25', '-force_key_frames',
               ','.join(str(i/FPS) for i in STARTS), '-movflags', '+faststart', str(dest)]
    with sp.Popen(command, stdin=sp.PIPE) as encoder:
        for i, frame in enumerate(cut(portrait)):
            encoder.stdin.write(frame.tobytes())
        encoder.stdin.close()
    if encoder.returncode or i+1 != LENGTH:
        raise RuntimeError(f'Incomplete render of {dest.name}')
    return dest


def filmstrip(source):
    # 16 columns of frame-accurate previews for the edit ruler. No second decoder at runtime.
    path = source.with_name('studio-frames.webp')
    sp.run([FFMPEG, '-v', 'error', '-y', '-i', str(source), '-vf',
            'scale=160:90:flags=area,tile=16x14', '-frames:v', '1',
            '-c:v', 'libwebp', '-quality', '76', str(path)], check=True)
    return path


if __name__ == '__main__':
    with tempfile.TemporaryDirectory(dir=ROOT.parent.parent) as temp:
        outputs = [encode(Path(temp), mobile) for mobile in (False, True)]
        outputs.append(filmstrip(outputs[0]))
        for output in outputs:
            output.replace(ROOT / output.name)
    print(f'{LENGTH} frames at {FPS} fps. Project starts: {STARTS}')
