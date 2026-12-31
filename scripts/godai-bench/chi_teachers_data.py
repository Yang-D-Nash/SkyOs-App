"""Paired synthetic counterfactuals. No previous test example becomes training data."""
from pathlib import Path
import sys
from chi_adapt_data import cases, extract_rows


def extension():
    rows = []
    for split, names in [('fit', ['Ada','Mo','Eli','Ria']),('fresh',['Noa','Jan'])]:
        for lang in ('de','en'):
            for i, name in enumerate(names):
                n = (11 if split=='fit' else 41) + 3*i
                for truth in (True,False):
                    total = n + 4 - int(not truth)
                    other = n + (1 if truth else -1)
                    if split == 'fit':
                        pair = [
                            (f'{name} hat {total} Euro. Genügt das für Käufe von {n} und 4 Euro?',
                             f'{name} has {total} euros. Is that enough for purchases of {n} and 4 euros?'),
                            (f'Team A hat {n} Punkte, Team B {other}. Liegt B vorn?',
                             f'Team A has {n} points, team B has {other}. Is B ahead?'),
                            (f'Zutritt erfordert Pass und Ticket. {name} hat ' + ('beides.' if truth else 'nur ein Ticket.') + ' Sind alle Voraussetzungen erfüllt?',
                             f'Entry requires a pass and a ticket. {name} has ' + ('both.' if truth else 'only a ticket.') + ' Are all requirements met?')]
                    else:
                        pair = [
                            (f'{n} Plätze sind belegt. Vier Gäste kommen dazu. Reichen {total} Plätze insgesamt?',
                             f'{n} seats are taken. Four guests arrive. Will {total} seats suffice in total?'),
                            (f'Die Grenze ist {other} kg. Wiegt ein Paket mit {n} kg weniger als die Grenze?',
                             f'The cap is {other} kg. Is a parcel of {n} kg below the cap?'),
                            (f'Für den Export von {name} müssen Bild und Ton fertig sein. Bild ist fertig, Ton ' + ('auch.' if truth else 'noch nicht.') + ' Ist der Export möglich?',
                             f'Export for {name} needs finished visuals and audio. Visuals are ready and audio is ' + ('ready.' if truth else 'missing.') + ' Can we export?')]
                    for topic, prompts in zip(('sum','compare','requirements'),pair):
                        rows.append((split,lang,topic,prompts[lang=='en'],int(truth)))
    return rows


def data():
    rows = extension()
    old = cases()
    assert len({r[3] for r in rows+old}) == len(rows+old)
    return rows


if __name__ == '__main__':
    role = sys.argv[3]
    rows = [r for r in data() if r[0]=='fit' or role=='chi']
    extract_rows(Path(sys.argv[1]), Path(sys.argv[2]), role, rows, '-v2')
