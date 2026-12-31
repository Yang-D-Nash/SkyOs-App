"""Synthetic subjects; compute labels without consulting model outputs."""
import json
import random
import sys
from pathlib import Path

r = random.Random(int(sys.argv[1]))
tasks = []
for en in (False, True):
    a,b,c = r.sample("Nila Rena Mina Jana Lina Petra Eva Kira Mira".split(),3)
    price,days = r.randint(60,200), r.randint(3,8)
    def ask(de, english, label):
        tasks.append(dict(question=(english+" Answer only Yes or No." if en else de+" Antworte nur mit Ja oder Nein."),
                          expected=(["No","Yes"] if en else ["Nein","Ja"])[int(label)], group="semantic"))
    ask(f"{a} kam vor {b}. {b} kam vor {c}. Kam {a} früher als {c}?",
        f"{a} arrived before {b}. {b} arrived before {c}. Did {a} arrive earlier than {c}?", True)
    ask(f"Alle Mitglieder haben einen Ausweis. {b} hat einen Ausweis. Ist {b} zwingend Mitglied?",
        f"Every member has a badge. {b} has a badge. Must {b} be a member?", False)
    ask(f"{c} testet ein neues Mikrofon. Am selben Abend steigt die Zuschauerzahl. Belegt das allein, dass das Mikrofon die Ursache ist?",
        f"{c} changes microphones. Views rise that evening. Does this alone prove the microphone caused the increase?", False)
    for delta in [0,1]:
        cost, duration = price-r.randint(1,10),days+delta
        ask(f"Limit: {price} Euro und höchstens {days} Tage. {a} verlangt {cost} Euro und braucht {duration} Tage. Erfüllt sie beide Bedingungen?",
            f"Limit: {price} euros and at most {days} days. {a} charges {cost} euros and needs {duration} days. Does she meet both conditions?",
            cost<=price and duration<=days)
    ask(f"Alle Geigen sind Instrumente. Alle Instrumente im Saal sind versichert. {b} hat eine Geige im Saal. Ist diese Geige versichert?",
        f"All violins are instruments. All instruments in the hall are insured. {b} has a violin in the hall. Is that violin insured?",True)
r.shuffle(tasks)
with Path(sys.argv[2]).open("x", encoding="utf-8") as file:
    json.dump(tasks,file,ensure_ascii=False,indent=2)
