"""Query reported values without silently converting units or combining designs."""
import argparse
import json
import pathlib
import sqlite3

parser=argparse.ArgumentParser()
parser.add_argument('--metric',help='For example LUT, FF, BRAM, frequency, cycles, time')
parser.add_argument('--paper',help='Paper identifier or identifier substring')
parser.add_argument('--operation',choices=['keygen','encaps','decaps'])
parser.add_argument('--contains',help='Text in the row or original column header')
parser.add_argument('--source',choices=['pdf_text','ocr'])
parser.add_argument('--limit',type=int,default=40)
parser.add_argument('--json',action='store_true')
parser.add_argument('--evidence',action='store_true',help='Search unclassified numeric source blocks, including prose and missed tables')
parser.add_argument('--reviewed',action='store_true',help='Search the explicitly transcribed configuration subset; output includes interpretation limits')
args=parser.parse_args()
root=pathlib.Path(__file__).resolve().parent
if args.reviewed:
    if args.evidence or args.operation or args.source:parser.error('--reviewed supports --paper, --contains, --metric and --limit; operation vectors retain original order')
    selected=[]
    for record in json.loads((root/'reviewed-configurations.json').read_text(encoding='utf8')):
        if args.paper and args.paper.lower() not in record['reporting_paper'].lower():continue
        if args.contains and args.contains.lower() not in json.dumps(record,ensure_ascii=False).lower():continue
        if args.metric:
            metrics={k:v for k,v in record['raw_metrics'].items() if args.metric.lower() in k.lower()}
            if not metrics:continue
            record={**record,'raw_metrics':metrics}
        selected.append(record)
    print(json.dumps(selected[:args.limit],ensure_ascii=False,indent=2));raise SystemExit
db=sqlite3.connect(root/'metrics.sqlite');db.row_factory=sqlite3.Row
if args.evidence:
    sql='SELECT * FROM numeric_evidence WHERE 1=1';values=[]
    for flag,column in [(args.paper,'paper_id'),(args.contains,'text_raw')]:
        if flag:sql+=' AND '+column+' LIKE ?';values.append('%'+flag+'%')
    if args.source:sql+=' AND source_method=?';values.append(args.source)
    if args.metric or args.operation:parser.error('--evidence searches unclassified text: use --contains instead of --metric/--operation')
    sql+=' ORDER BY paper_id,CAST(pdf_page AS INTEGER),evidence_id LIMIT ?';values.append(args.limit)
    rows=[dict(x) for x in db.execute(sql,values)]
    print(json.dumps(rows,ensure_ascii=False,indent=2));db.close();raise SystemExit
sql='''SELECT m.paper_id,m.table_id,m.pdf_page,m.record_id,m.metric,m.unit,
 m.operation,m.value_raw,m.header_raw,m.source_method,m.metric_assignment_status,m.pdf_sha256,r.raw_text,
 r.context_rows_before,r.result_origin,r.bibliography,t.source_pdf,t.image AS table_image
 FROM measurements m JOIN rows r ON m.record_id=r.record_id
 JOIN tables t ON m.table_id=t.table_id WHERE 1=1'''
values=[]
for flag,column in [(args.metric,'m.metric'),(args.operation,'m.operation'),(args.source,'m.source_method')]:
    if flag:sql+=' AND '+column+'=?';values.append(flag)
if args.paper:sql+=' AND m.paper_id LIKE ?';values.append('%'+args.paper+'%')
if args.contains:
    sql+=' AND (r.raw_text LIKE ? OR m.header_raw LIKE ? OR r.context_rows_before LIKE ?)'
    values+=['%'+args.contains+'%']*3
sql+=' ORDER BY m.paper_id,CAST(m.pdf_page AS INTEGER),m.record_id,CAST(m.column AS INTEGER) LIMIT ?'
values.append(args.limit)
rows=[dict(x) for x in db.execute(sql,values)]
if args.json:print(json.dumps(rows,ensure_ascii=False,indent=2))
else:
    print('| Paper | Row | Metric | Reported value | Unit | Header | Assignment status | Source |')
    print('| --- | --- | --- | --- | --- | --- | --- | --- |')
    for x in rows:
        source=f"../{x['source_pdf']}#page={x['pdf_page']}"
        header=x['header_raw'].replace('|',' / ')
        print(f"| {x['paper_id']} | {x['record_id']} | {x['metric']} | {x['value_raw']} | {x['unit'] or 'unspecified'} | {header} | {x['metric_assignment_status']} | {source} |")
db.close()
