#!/usr/bin/env python3
"""Builds assets/data/centers.json from the "Aadhaar Center List" Excel files
(one file per district, downloaded from the Bhuvan Aadhaar Centers application).

Usage:  python3 tools/build_centers.py  <folder with the .xlsx files>  [assets/data/centers.json]
Needs:  pip install openpyxl
"""
import collections, glob, json, os, re, sys
from openpyxl import load_workbook

# Spelling variants that the source uses for the same district
MERGE = {'Kanyakumari': 'Kanniyakumari', 'Tirupathur': 'Tirupattur', 'Viluppuram': 'Villupuram'}

# All 38 districts of Tamil Nadu: English (as in the source) -> Tamil
TN = {
    'Ariyalur': 'அரியலூர்', 'Chengalpattu': 'செங்கல்பட்டு', 'Chennai': 'சென்னை',
    'Coimbatore': 'கோயம்புத்தூர்', 'Cuddalore': 'கடலூர்', 'Dharmapuri': 'தருமபுரி',
    'Dindigul': 'திண்டுக்கல்', 'Erode': 'ஈரோடு', 'Kallakurichi': 'கள்ளக்குறிச்சி',
    'Kancheepuram': 'காஞ்சிபுரம்', 'Kanniyakumari': 'கன்னியாகுமரி', 'Karur': 'கரூர்',
    'Krishnagiri': 'கிருஷ்ணகிரி', 'Madurai': 'மதுரை', 'Mayiladuthurai': 'மயிலாடுதுறை',
    'Nagapattinam': 'நாகப்பட்டினம்', 'Namakkal': 'நாமக்கல்', 'Perambalur': 'பெரம்பலூர்',
    'Pudukkottai': 'புதுக்கோட்டை', 'Ramanathapuram': 'இராமநாதபுரம்', 'Ranipet': 'இராணிப்பேட்டை',
    'Salem': 'சேலம்', 'Sivaganga': 'சிவகங்கை', 'Tenkasi': 'தென்காசி', 'Thanjavur': 'தஞ்சாவூர்',
    'The Nilgiris': 'நீலகிரி', 'Theni': 'தேனி', 'Thiruvarur': 'திருவாரூர்',
    'Thoothukkudi': 'தூத்துக்குடி', 'Tiruchirappalli': 'திருச்சிராப்பள்ளி',
    'Tirunelveli': 'திருநெல்வேலி', 'Tirupattur': 'திருப்பத்தூர்', 'Tiruppur': 'திருப்பூர்',
    'Tiruvallur': 'திருவள்ளூர்', 'Tiruvannamalai': 'திருவண்ணாமலை', 'Vellore': 'வேலூர்',
    'Villupuram': 'விழுப்புரம்', 'Virudhunagar': 'விருதுநகர்',
}


def clean(s):
    return re.sub(r'\s+', ' ', str(s)).strip()


# The source joins lines without a space ("Anna SalaiOld Office", "Centre53/37"):
# put a space where a lower-case letter is followed by a capital letter or a digit.
STUCK = re.compile(r'(?<=[a-z])(?=[A-Z0-9])')


def tidy_address(s):
    return clean(STUCK.sub(' ', clean(s)))


def main(folder, out):
    files = sorted(glob.glob(os.path.join(folder, '*.xlsx')))
    if not files:
        sys.exit('No .xlsx files found in ' + folder)
    index, rows, as_of, merged = {}, collections.defaultdict(list), '', 0
    for f in files:
        data = list(load_workbook(f, read_only=True).active.iter_rows(values_only=True))
        for r in data[2:]:                       # row 1 = title, row 2 = column names
            if r[2] is None:                     # blank row or the "report generated on ..." footer
                m = re.search(r'on (\d{4}-\d{2}-\d{2})', str(r[0] or ''))
                if m:
                    as_of = max(as_of, m.group(1))
                continue
            _id, _state, dist, sub, vtc, name, addr, pin = r[:8]
            dist = clean(dist)
            dist = MERGE.get(dist, dist)
            rec = [clean(sub), clean(vtc), clean(name), tidy_address(addr), str(int(float(pin))).zfill(6)]
            key = (dist,) + tuple(rec[2:])
            if key in index:
                # The same center listed again under another village/town name:
                # keep it once and remember every name, so a search by either one finds it.
                have = index[key]
                for i in (0, 1):
                    if rec[i] not in have[i].split(' / '):
                        have[i] += ' / ' + rec[i]
                merged += 1
                continue
            index[key] = rec
            rows[dist].append(rec)
    districts = []
    for dist in sorted(rows):
        recs = sorted(rows[dist], key=lambda x: (x[0].lower(), x[1].lower(), x[2].lower()))
        districts.append({'en': dist, 'ta': TN.get(dist, dist), 'rows': recs})
    doc = {
        'source': 'Bhuvan Aadhaar Centers (https://bhuvan.nrsc.gov.in/aadhaar/)',
        'asOf': as_of,
        'all': [{'en': k, 'ta': v} for k, v in sorted(TN.items())],
        'districts': districts,
    }
    with open(out, 'w', encoding='utf-8') as fh:
        json.dump(doc, fh, ensure_ascii=False, separators=(',', ':'))
    total = sum(len(d['rows']) for d in districts)
    print(f'{len(districts)} districts, {total} centers, {merged} repeated listings merged, as of {as_of} -> {out}')
    unknown = [d['en'] for d in districts if d['en'] not in TN]
    if unknown:
        print('WARNING: no Tamil name for', unknown)


if __name__ == '__main__':
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    main(sys.argv[1], sys.argv[2] if len(sys.argv) > 2 else 'assets/data/centers.json')
