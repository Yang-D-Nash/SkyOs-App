"""Synthetic paired questions. Only test splits use the second set of templates."""
import hashlib
import json
from pathlib import Path
import random
import re
import subprocess
import sys
import time
import numpy as np


def cases(paired=False):
    rng = random.Random(46523)
    rows = []
    for split, names, count in [('fit', 'Mia Ben Sam Lara Theo Anna Piet Lea', 4),
                                ('transfer', 'Ari Liv Pia Tim Ivan Nils', 2)]:
        for lang in ('de', 'en'):
            de = lang == 'de'
            for i in range(count):
                x, y, z = rng.sample(names.split(), 3)
                cap = rng.randint(55, 180)
                days = rng.randint(3, 10)
                cost = cap - 2
                for truth in (True, False):
                    a, b = (x, z) if truth else (z, x)
                    duration = days if truth else days + 1
                    if split == 'fit':
                        questions = [
                            (f'{x} ist älter als {y}. {y} ist älter als {z}. Ist {a} älter als {b}?',
                             f'{x} is older than {y}. {y} is older than {z}. Is {a} older than {b}?'),
                            (f'Limit: {cap} Euro und höchstens {days} Tage. {x} braucht {cost} Euro und {duration} Tage. Passt beides?',
                             f'Limit: {cap} euros and at most {days} days. {x} needs {cost} euros and {duration} days. Do both fit?'),
                            (f'Jeder Bus hält bei {x}. ' + (f'{y} fährt einen Bus. Hält dieser bei {x}?' if truth else
                             f'Das Fahrzeug von {y} hält dort. Ist es zwingend ein Bus?'),
                             f'Every bus stops at {x}. ' + (f'{y} drives a bus. Does it stop at {x}?' if truth else
                             f'The vehicle driven by {y} stops there. Must it be a bus?'))]
                    else:
                        questions = [
                            (f'{x} kommt vor {y} ins Ziel, {z} erst nach {y}. War {a} vor {b} im Ziel?',
                             f'{x} finishes before {y}, who finishes before {z}. Did {a} beat {b}?'),
                            (f'Das Projekt dauert {duration} Tage und kostet {cost} Euro. Genügen {days} Tage und {cap} Euro?',
                             f'The project takes {duration} days and costs {cost} euros. Are {days} days and {cap} euros enough?'),
                            (f'Alle Mitglieder haben einen Pass. {x} ' + ('ist Mitglied. Hat' if truth else 'hat einen Pass. Ist') +
                             f' {x} sicher ' + ('einen Pass?' if truth else 'Mitglied?'),
                             f'All members have badges. {x} ' + ('is a member. Does ' + x + ' have a badge?' if truth else
                             'has a badge. Is ' + x + ' necessarily a member?'))]
                    for family, pair in zip(('order','limits','implication'), questions):
                        rows.append((split, lang, family, pair[int(not de)], int(truth)))
    for lang in ('de', 'en'):
        for i in range(4):
            cap = 10 + i * 4
            for truth in (True, False):
                n = cap - 3 + int(not truth)
                q = (f'Ich habe {cap} Euro. Reicht das für ein Ticket für {n} Euro und ein Getränk für 3 Euro?' if lang == 'de'
                     else f'I have {cap} euros. Can I afford a ticket for {n} euros and a drink for 3 euros?')
                rows.append(('novel',lang,'addition',q,int(truth)))
    assert len(set(r[3] for r in rows)) == len(rows)
    if not paired:
        rng.shuffle(rows)
    return rows


def extract(folder, models, role, replay=False):
    rows = cases()
    if replay:
        rows = []
        inputs = Path('scripts/godai-bench/phase04-reflection.tsv').read_text().splitlines()
        for line in inputs:
            tier, command, _, _, label, _, _ = line.split('\t')
            if tier == 'Chi':
                rows.append(('replay','de' if label in ('Ja','Nein') else 'en','past',
                             command.split(': ',1)[1],int(label in ('Ja','Yes'))))
        assert len(rows)==8 and not {r[3] for r in rows}.intersection(t[3] for t in cases())
    extract_rows(folder, models, role, rows, '-replay' if replay else '')


def extract_rows(folder, models, role, rows, suffix):
    size = {'chi':'0.6', 'ka':'1.7', 'ku':'4'}[role]
    model = models / f'Qwen3-{size}B-Q4_K_M.gguf'
    pin = next(p for p in json.loads(Path('godai/model-candidates.json').read_text()) if p['file'] == model.name)
    digest = hashlib.sha256()
    with model.open('rb') as f:
        for chunk in iter(lambda: f.read(1024 * 1024), b''):
            digest.update(chunk)
    if digest.hexdigest() != pin['sha256']:
        raise ValueError('unexpected model')
    source = Path('godai/core/android/qwen/GodaiDeviceModel.kt').read_text()
    block = source.split('val system = ')[1].split('val current =')[0]
    system = ''.join(json.loads(s) for s in re.findall(r'"[^"]+"', block))
    assert system.startswith('<|im_start|>system\n')
    prompts = [(system + '<|im_start|>user\n' + r[3] + ' Answer only Yes or No.<|im_end|>\n'
                '<|im_start|>assistant\n<think>\n\n</think>\n\n').replace('\n','\x1e') for r in rows]
    start = time.monotonic()
    proc = subprocess.run([folder/'features',model,role], input='\n'.join(prompts)+'\n',
                          text=True, stdout=subprocess.PIPE, check=True, timeout=600)
    values = np.array([np.fromstring(line, sep=' ') for line in proc.stdout.strip().split('\n')])
    assert values.shape == (len(rows), 1025 if role == 'chi' else 1) and np.isfinite(values).all()
    with (folder/(role+suffix+'.npz')).open('xb') as f:
        np.savez(f, values=values, rows=json.dumps(rows), elapsed=time.monotonic()-start,
                 prompt_hash=hashlib.sha256(json.dumps(prompts).encode()).hexdigest())


if __name__ == '__main__':
    assert sys.argv[3] in ('chi','ka')
    extract(Path(sys.argv[1]),Path(sys.argv[2]),sys.argv[3], '--replay' in sys.argv)
