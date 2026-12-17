# python -I make_csv.py <folder>: twelve months of made-up orders for the CSVSweep pictures. Always the same rows.
import csv, pathlib, random, sys
out = pathlib.Path(sys.argv[1]); out.mkdir(parents=True, exist_ok=True)
r = random.Random(7)
people = ["John Carter", "Maria Lopez", "Ahmed Khan", "Emma Wilson", "Wei Chen", "Grace Okafor", "Lucas Meyer", "Sofia Rossi", "Noah Dubois", "Aisha Malik"]
places = ["12 Mill Road", "3 Station Street", "48 Park Avenue", "7 Bridge Close", "21 Hill View", "90 Church Lane"]
goods = ["Desk lamp", "Office chair", "Paper, A4, 5 boxes", "Monitor arm", "Whiteboard", "Filing cabinet"]
months = "January February March April May June July August September October November December".split()
special = {1: ("Maria Lopez", "14 Harbour Lane"), 3: ("Wei Chen", "14 Harbour Lane"), 4: ("John Carter", "2 Harbour View"), 6: ("Emma Wilson", "14 Harbour Lane"),
           8: ("John Carter", "2 Harbour View"), 9: ("Ahmed Khan", "14 Harbour Lane"), 10: ("Wei Chen", "14 Harbour Lane"), 12: ("John Carter", "2 Harbour View")}
no = 48000
for i, m in enumerate(months, 1):
    with open(out / f"Orders {i:02} {m}.csv", "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        for k in range(40):
            no += r.randint(1, 4)
            who, where = r.choice([p for p in people if p != "John Carter"]), r.choice(places)
            if k == 17 and i in special:
                who, where = special[i]
            w.writerow([no, f"2026-{i:02}-{1 + k * 27 // 40:02}", who, where, r.choice(goods), f"{r.randint(20, 400)}.00"])
