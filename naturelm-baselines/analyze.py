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

"""
--------------------------------------------------------------------------------
Parsing the JSONL file from NatureLM
--------------------------------------------------------------------------------
"""

results = pd.read_json(f'results/{region}.jsonl', lines=True)

results['audio_path'] = (results['audio_path']
                         .str
                         .replace('birdset-assets/', '', regex=False))

def expand_row(row):
    lines = row['output'].split('\n')
    lines.pop()

    entries = []
    for line in lines:
        time_range, species = line.split('#:', 1)
        time_range = time_range.strip('# ').replace('s', '').split(' - ')
        start = float(time_range[0])
        end = float(time_range[1])
        interval = pd.Interval(left=start, right=end, closed='left')

        species = species.strip()

        if (species == 'None'):
            species = ''
        else:
            species = ';'.join(sorted(set(map(str.strip, species.split(',')))))

        entries.append({
            'filename': row['audio_path'],
            'interval': interval,
            'species': species
        })
    return pd.DataFrame(entries)

results_df = pd.concat(results.apply(expand_row, axis=1).tolist(), 
                           ignore_index=True)

name_to_code = dict()

for _, row in key_df.iterrows():
    name_to_code[row['Scientific Name']] = row['Species eBird Code']
    name_to_code[row['Common Name']] = row['Species eBird Code']

def species_to_code(species_str):
    if (species_str == ''):
        return species_str
    species_list = species_str.split(';')
    code_list = [name_to_code.get(name.strip(), '????') for name in species_list]
    return ';'.join(code_list)

results_df['species'] = results_df['species'].apply(species_to_code)

results_df['species'] = results_df['species'].apply(
    lambda x: ';'.join(sorted(set(map(str.strip, x.split(';'))))) if x else x
)

"""
--------------------------------------------------------------------------------
Calculating cMAP
--------------------------------------------------------------------------------
"""

def parse_species_column(df):
    df = df.copy()
    df['species'] = df['species'].fillna('').apply(lambda x: set(x.split(';')) if x else set())
    return df

results_parsed = parse_species_column(results_df)
truth_parsed = parse_species_column(truth_df)

merged = pd.merge(results_parsed, truth_parsed, on=['filename', 'interval'], suffixes=('_pred', '_true'))

species_stats = []

for species in key_df['Species eBird Code']:
    if (species == '????'):
        continue

    correctly_classified = 0
    incorrectly_classified = 0

    for _, row in merged.iterrows():
        pred_set = row['species_pred']
        true_set = row['species_true']
        
        if species in pred_set:
            if species in true_set:
                correctly_classified += 1
            else:
                incorrectly_classified += 1

    species_stats.append({
        'species': species,
        'correctly_classified': correctly_classified,
        'incorrectly_classified': incorrectly_classified
    })

summary_df = pd.DataFrame(species_stats)

total_average_precision = 0
for _, row in summary_df.iterrows():
    tp = row['correctly_classified']
    fp = row['incorrectly_classified']

    if (tp + fp > 0):
        total_average_precision += tp / (tp + fp)
    else:
        total_average_precision += 1

cmap = total_average_precision / len(summary_df)

print(summary_df)
print(f'cMAP: {cmap}')

"""
--------------------------------------------------------------------------------
Calculating T1-Acc
--------------------------------------------------------------------------------
"""

def overlap(row):
    pred, true = row['species_pred'], row['species_true']

    if not pred and not true:
        return 1
    if len(pred & true) > 0:
        return 1
    return 0

merged['overlap'] = merged.apply(overlap, axis=1)

t1_acc = merged['overlap'].sum() / len(merged)

print(f'T1-Acc: {t1_acc}')

"""
--------------------------------------------------------------------------------
Calculating Incorrect "None" percentages
--------------------------------------------------------------------------------
"""

def falseNegative(row):
    pred, true = row['species_pred'], row['species_true']

    if not pred and true:
        return 1
    return 0

def truthPositive(row):
    true = row['species_true']

    if true:
        return 1
    return 0

merged['false_neg'] = merged.apply(falseNegative, axis=1)
merged['truth_positive'] = merged.apply(truthPositive, axis=1)

false_neg = merged['false_neg'].sum() / merged['truth_positive'].sum()

print(f'False negative: {false_neg}')

"""
--------------------------------------------------------------------------------
Calculating number of "None"s
--------------------------------------------------------------------------------
"""

def none(row):
    pred = row['species_pred']

    if not pred:
        return 1
    return 0

merged['none'] = merged.apply(none, axis=1)

print(f'None amount: {merged['none'].sum()}')