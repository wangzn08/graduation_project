"""Verify dataset joins, evidence paths, hashes and SQLite parity."""
import collections
import hashlib
import json
import pathlib
import sqlite3
import re

OUT=pathlib.Path(__file__).resolve().parent;ROOT=OUT.parent
def load(name):return json.loads((OUT/name).read_text(encoding='utf8'))
papers=load('papers.json');tables=load('tables.json');rows=load('rows.json');facts=load('measurements.json');results=load('results.json')
for items,key in [(papers,'paper_id'),(tables,'table_id'),(rows,'record_id'),(results,'record_id')]:
    assert len(items)==len({x[key] for x in items}),key
paper_ids={x['paper_id'] for x in papers};table_ids={x['table_id'] for x in tables};row_ids={x['record_id'] for x in rows}
for p in papers:
    assert hashlib.sha256((ROOT/p['source_pdf']).read_bytes()).hexdigest()==p['source_sha256']
    assert (OUT/'papers'/p['paper_id']/'records.json').is_file()
    assert (OUT/'papers'/p['paper_id']/'numeric-evidence.json').is_file()
for t in tables:
    assert t['paper_id'] in paper_ids
    assert (OUT/t['image']).is_file(),t['image']
for r in rows:assert r['table_id'] in table_ids and r['paper_id'] in paper_ids
for f in facts:assert f['record_id'] in row_ids and f['table_id'] in table_ids
assert {r['record_id'] for r in results}==row_ids
assert sum(len(r['metrics']) for r in results)==len(facts)
for r in load('reviewed-configurations.json'):
    src=r['source'];assert (ROOT/src['pdf']).is_file()
    assert hashlib.sha256((ROOT/src['pdf']).read_bytes()).hexdigest()==src['pdf_sha256']
db=sqlite3.connect(OUT/'metrics.sqlite')
assert db.execute('PRAGMA integrity_check').fetchone()[0]=='ok'
for name,items in [('papers',papers),('tables',tables),('rows',rows),('measurements',facts)]:
    assert db.execute('SELECT count(*) FROM "'+name+'"').fetchone()[0]==len(items),name
assert db.execute('SELECT count(*) FROM numeric_evidence').fetchone()[0]==load('numeric-evidence-summary.json')['numeric_source_blocks']
db.close()
broken=[]
for file in [OUT/'README.md',OUT/'COVERAGE.md',OUT/'ALL-PAPERS.md',*(OUT/'papers').glob('*/README.md')]:
    for target in re.findall(r'(?<!\\)\]\(([^)]+)\)',file.read_text(encoding='utf8')):
        if re.match(r'https?://',target):continue
        target=target.split('#')[0]
        if target and not (file.parent/target).exists():broken.append({'file':str(file.relative_to(OUT)),'target':target})
assert not broken,broken[:10]
report={'papers':len(papers),'table_regions':len(tables),'rows':len(rows),'measurement_cells':len(facts),'source_hashes':'all match','record_ids':'unique','joins':'all valid','joined_result_metric_count':'matches source cells','sqlite_integrity':'ok','sqlite_counts':'match JSON','markdown_local_links':'all exist','reviewed_configuration_source_hashes':'all match','semantic_completeness':'Not established by this structural verification; see pending-review.json.'}
(OUT/'verification.json').write_text(json.dumps(report,ensure_ascii=False,indent=2),encoding='utf8')
print(json.dumps(report,ensure_ascii=False,indent=2))
