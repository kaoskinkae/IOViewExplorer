"""Generate localized, self-contained Sparkle descriptions from notes.tsv."""
import csv
from html import escape
from pathlib import Path
from itertools import groupby

def descriptions():
    with Path(__file__).with_name('notes.tsv').open(encoding='utf-8') as stream:
        table = csv.reader(stream, delimiter='\t')
        languages = next(table)[1:]
        titles = next(table)[1:]
        rows = list(table)
    if len(titles) != len(languages) or any(len(row)!=len(languages)+1 or not all(row) for row in rows):
        raise ValueError('Missing translation')
    for column, lang in enumerate(languages, 1):
        yield f'      <description xml:lang="{lang}"><![CDATA['
        yield '<html><head><meta charset="utf-8"><style>'
        yield ':root{color-scheme:light dark}body{font:13px/1.45 -apple-system,sans-serif;margin:10px}h2{font-size:15px;margin:0 0 6px}ul{padding-left:22px;margin:0 0 16px}li{margin-bottom:4px}'
        yield '</style></head><body>'
        for version, changes in groupby(rows, lambda row: row[0]):
            yield f'<h2>{escape(titles[column-1])} {escape(version)}</h2><ul>'
            for row in changes:
                yield f'<li>{escape(row[column])}</li>'
            yield '</ul>'
        yield '</body></html>]]></description>'

if __name__ == '__main__':
    print('\n'.join(descriptions()))
