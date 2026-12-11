"""Join raw rows, measurements, citations, and source coordinates into result records."""
import collections
import json
import pathlib
import re

OUT=pathlib.Path(__file__).resolve().parent
tables=json.loads((OUT/'tables.json').read_text(encoding='utf8'))
measurements=json.loads((OUT/'measurements.json').read_text(encoding='utf8'))
by_row=collections.defaultdict(list)
for fact in measurements:by_row[fact['record_id']].append(fact)
result=[]
for table in tables:
 for row in table['rows']:
    contexts=' '.join([table['caption_raw']]+row['context_rows_before']+[row['raw_text']])
    params=re.findall(r'\bHQC[- ]?(128|192|256|1|3|5)\b',contexts,re.I)
    parameter='HQC-'+params[-1] if params else None
    operations=[]
    for op,pattern in [('keygen',r'key.?gen|key generation'),('encaps',r'encap'),('decaps',r'decap')]:
        if re.search(pattern,table['caption_raw']+' '+row['raw_text'],re.I):operations.append(op)
    caption=table['caption_raw'].lower()
    scope='unified_KEM' if 'unified' in caption else 'polynomial_multiplier' if 'mult' in caption and ('poly' in caption or 'sparse' in caption) else 'hash' if 'shake' in caption or 'keccak' in caption else None
    result.append({'record_id':row['record_id'],'reporting_paper':row['paper_id'],'result_origin':row['result_origin'],'design_and_configuration_raw':row['raw_text'],'configuration_context_raw':row['context_rows_before'],'parameter_label_raw':parameter,'operations_detected':operations,'scope_from_caption':scope,'metrics':by_row[row['record_id']],'citation_keys':row['reference_keys'],'original_references':row['bibliography'],'source':{'pdf':table['source_pdf'],'sha256':table['source_sha256'],'pdf_page':table['pdf_page'],'table_number_raw':table['table_number_raw'],'table_caption_raw':table['caption_raw'],'table_bbox':table['bbox'],'row_bbox':row['bbox'],'table_image':table['image']},'source_value_status':row['source_value_status'],'normalization_status':'Original units and missing fields preserved; column alignment recorded separately.'})
(OUT/'results.json').write_text(json.dumps(result,ensure_ascii=False,indent=2),encoding='utf8')
with (OUT/'results.jsonl').open('w',encoding='utf8') as f:
 for row in result:f.write(json.dumps(row,ensure_ascii=False)+'\n')
print('joined results',len(result))
