import sys
import pandas as pd
import numpy as np

regions = ['hsn', 'nes', 'per', 'sne', 'ssw', 'uhh']

if (len(sys.argv) < 2 or (not (sys.argv[1] in regions))):
    print('USAGE: python3 analyze.py {REGION}')
    print('Region can be hsn, nes, per, sne, ssw, uhh')
    sys.exit()

region = sys.argv[1]

"""
--------------------------------------------------------------------------------
Parsing the key file
--------------------------------------------------------------------------------
"""

key_df = pd.read_csv(f'keys/{region}.csv')

""" 
--------------------------------------------------------------------------------
Parsing the ground truth annotations
--------------------------------------------------------------------------------
"""

truth = pd.read_csv(f'ground_truth/{region}.csv')

all_parsed = []

for fname, group in truth.groupby('Filename'):

    max_time = (truth['End Time (s)'].max() // 10) * 10
    bins = pd.interval_range(start=0, end=max_time, freq=10, closed='left')

    parsed = pd.DataFrame({'interval': bins})
    parsed['species'] = ''
    parsed['filename'] = fname

    for _, row in group.iterrows():
        duration = pd.Interval(left=row['Start Time (s)'],
                               right=row['End Time (s)'],
                               closed='both')
        overlapping = parsed['interval'].apply(lambda x: x.overlaps(duration))
        parsed.loc[overlapping, 'species'] += row['Species eBird Code'] + ';'

    parsed['species'] = parsed['species'].str.rstrip(';')

    all_parsed.append(parsed)

truth_df = pd.concat(all_parsed, ignore_index=True)

# Remove duplicates
truth_df['species'] = truth_df['species'].apply(
    lambda x: ';'.join(sorted(set(x.split(';')))) if x else x
)

truth_df = truth_df[['filename', 'interval', 'species']]

pct_empty = ((truth_df['species'].isna()) | (truth_df['species'].astype(str).str.strip() == '')).mean() * 100
pct_multi = (truth_df['species'].astype(str).str.count(';') >= 1).mean() * 100

print(f"Percentage empty: {pct_empty:.2f}%")
print(f"Percentage with multiple entries: {pct_multi:.2f}%")
