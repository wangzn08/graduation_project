"""Check source provenance, detect arithmetic discrepancies, and publish coverage."""
import collections
import hashlib
import json
import math
import pathlib
import re
import sqlite3

import fitz

ROOT=pathlib.Path(__file__).resolve().parents[1]
OUT=ROOT/'metrics'


def load(name):return json.loads((OUT/name).read_text(encoding='utf8'))


def number(fact):
    raw=fact['value_raw'].replace(',','')
    match=re.fullmatch(r'([+-]?\d+(?:\.\d+)?)([kKmMgG]?)',raw)
    if not match:return None
    return float(match[1])*{'':1,'k':1e3,'m':1e6,'g':1e9}[match[2].lower()]


def main():
    papers=load('papers.json');tables=load('tables.json');rows=load('rows.json');facts=load('measurements.json')
    refs=load('bibliography.json')
    index={x['table_id']:x for x in tables};row_index={x['record_id']:x for x in rows}
    by_row=collections.defaultdict(list)
    for fact in facts:by_row[fact['record_id']].append(fact)
    source_checks=[];issues=[];verified=0;ocr=0
    for paper in papers:
        file=ROOT/paper['source_pdf']
        actual=hashlib.sha256(file.read_bytes()).hexdigest()
        assert actual==paper['source_sha256'],str(file)
        doc=fitz.open(file);words={}
        paper_facts=[f for f in facts if f['paper_id']==paper['paper_id']]
        failed=[];exact=0;ocr_count=0
        for fact in paper_facts:
            if fact['source_method']=='pdf_text':
                page=int(fact['pdf_page'])
                if page not in words:words[page]=doc[page-1].get_text('words')
                bbox=fact['bbox']
                matches=[w for w in words[page] if w[4]==fact['value_raw'] and max(abs(w[i]-bbox[i]) for i in range(4))<1]
                if not matches and fact.get('metric_assignment_status')=='symbolic_missing_or_unparsed_value':
                    inside=[w for w in words[page] if bbox[0]-.1<=(w[0]+w[2])/2<=bbox[2]+.1 and bbox[1]-.1<=(w[1]+w[3])/2<=bbox[3]+.1]
                    inside.sort(key=lambda w:w[0])
                    if ' '.join(w[4] for w in inside)==fact['value_raw']:matches=inside
                if matches:exact+=1
                else:failed.append({'record_id':fact['record_id'],'value_raw':fact['value_raw'],'bbox':bbox})
            else:ocr_count+=1
        verified+=exact;ocr+=ocr_count
        source_checks.append({'paper_id':paper['paper_id'],'sha256_verified':True,'literal_pdf_values_verified':exact,'ocr_values':ocr_count,'pdf_value_mismatches':failed})
        doc.close()
    for row_id,measurements in by_row.items():
        frequency=[f for f in measurements if f['metric']=='frequency' and f['unit'] in ['MHz','GHz'] and number(f) is not None]
        if len(frequency)!=1:continue
        mhz=number(frequency[0])*(1000 if frequency[0]['unit']=='GHz' else 1)
        if mhz<=0:continue
        cycles=[f for f in measurements if f['metric']=='cycles' and f['unit'] in ['cycle','kcycle'] and number(f) is not None]
        times=[f for f in measurements if f['metric']=='time' and f['unit'] in ['ns','us','µs','ms'] and number(f) is not None]
        for c in cycles:
            corresponding=[t for t in times if t.get('operation')==c.get('operation')]
            if len(corresponding)!=1:continue
            t=corresponding[0]
            count=number(c)*(1000 if c['unit']=='kcycle' else 1)
            predicted_us=count/mhz
            reported_us=number(t)*{'ns':.001,'us':1,'µs':1,'ms':1000}[t['unit']]
            if predicted_us<=0:continue
            # Account for published decimal rounding before flagging a discrepancy.
            raw=t['value_raw'].replace(',','')
            decimals=len(raw.split('.')[1]) if '.' in raw else 0
            rounding=.5*10**(-decimals)*{'ns':.001,'us':1,'µs':1,'ms':1000}[t['unit']]
            if abs(reported_us-predicted_us)>max(rounding,predicted_us*.03):
                table=index[c['table_id']]
                issues.append({'kind':'cycles_frequency_time_discrepancy','record_id':row_id,'paper_id':c['paper_id'],'pdf_page':c['pdf_page'],'table_id':c['table_id'],'operation':c.get('operation'),'reported_cycles':c['value_raw'],'cycle_unit':c['unit'],'reported_frequency':frequency[0]['value_raw'],'frequency_unit':frequency[0]['unit'],'reported_time':t['value_raw'],'time_unit':t['unit'],'cycles_over_frequency_us':predicted_us,'reported_time_us':reported_us,'status':'requires_source_interpretation; source values retained','source_pdf':table['source_pdf']})
    manual=[
        {'kind':'corrected_transcription','paper_id':'2026-Zhang-TVLSI','pdf_page':12,'table':'IV','row':'HQC-1 [9]','metric':'FF','previous_transcription':11079,'correct_source_transcription':11097,'evidence':'papers/2026-Zhang-TVLSI/2026-Zhang-TVLSI-P012-T01.png'},
        {'kind':'citation_value_difference','reporting_paper':'2026-Zhang-TVLSI','reporting_pdf_page':12,'reporting_table':'IV','reference':'[9]','metric':'FF','reported_value':11097,'original_paper':'2023-FastDesign','original_pdf_page':5,'original_table':'II','original_value':11079,'status':'both observations retained; no silent replacement'},
        {'kind':'operation_header_narrative_conflict','paper_id':'2023-FastDesign','pdf_page':5,'table':'II','row':'HQC-128 (this work)','table_header_order':['Encap','Decap','KeyGen'],'times_ms_in_table_order':[.11,.22,.38],'narrative_pdf_page':6,'narrative_mapping_ms':{'KeyGen':.11,'Encaps':.22,'Decaps':.38},'status':'operation labels conflict; use requires explicit interpretation'},
        {'kind':'reported_AT_arithmetic_discrepancy','paper_id':'2026-SAC','pdf_page':24,'table':'10','configuration':'No key compression; Ours(P), W=512','reported_eSlices':11661,'reported_time_ms':.179,'reported_AT':1997,'eSlices_times_time':11661*.179,'status':'difference exceeds printed time rounding; raw AT and derived AT remain separate'},
        {'kind':'area_formula_discrepancy','paper_id':'2026-SAC','pdf_page':24,'table':'10','configuration':'Bal-HW [12]','LUT':13865,'DSP':8,'BRAM':22,'reported_eSlices':6283,'using_stated_formula':13865/4+8*100+22*128,'status':'reported area differs from stated formula; retain original resource vector'},
        {'kind':'area_formula_discrepancy','paper_id':'2026-SAC','pdf_page':24,'table':'10','configuration':'HS-HW [12]','LUT':15214,'DSP':8,'BRAM':24,'reported_eSlices':6876,'using_stated_formula':15214/4+8*100+24*128,'status':'reported area differs from stated formula; retain original resource vector'},
        {'kind':'area_formula_discrepancy','paper_id':'2026-SAC','pdf_page':24,'table':'10','configuration':'HW [6]','LUT':26561,'DSP':0,'BRAM':28,'reported_eSlices':12471,'using_stated_formula':26561/4+28*128,'status':'reported area differs from stated formula; retain original resource vector'},
    ]
    (OUT/'source-validation.json').write_text(json.dumps(source_checks,ensure_ascii=False,indent=2),encoding='utf8')
    (OUT/'arithmetic-checks.json').write_text(json.dumps(issues,ensure_ascii=False,indent=2),encoding='utf8')
    (OUT/'discrepancies.json').write_text(json.dumps(manual,ensure_ascii=False,indent=2),encoding='utf8')
    catalog=json.loads((ROOT/'search/catalog.json').read_text(encoding='utf8'))
    unavailable=[]
    for item in catalog:
        if item.get('downloaded'):continue
        observations=[]
        for row in rows:
            if any(item['id'] in b.get('matched_archive_ids',[]) for b in row['bibliography']):observations.append(row['record_id'])
        unavailable.append({'paper_id':item['id'],'title':item['title'],'doi':item.get('doi'),'source':item.get('pdf_url') or item.get('source'),'status':'primary_fulltext_not_obtained','secondary_observation_rows':observations})
    (OUT/'unavailable-papers.json').write_text(json.dumps(unavailable,ensure_ascii=False,indent=2),encoding='utf8')
    all_refs_count=len(refs);linked=sum(bool(x['matched_archive_ids']) for x in refs)
    summary={'archived_fulltexts':len(papers),'table_regions':len(tables),'raw_data_rows':len(rows),'numeric_table_cells':len(facts),'exact_pdf_text_values_verified':verified,'ocr_values':ocr,'pdf_literal_mismatches':sum(len(x['pdf_value_mismatches']) for x in source_checks),'bibliographic_entries':all_refs_count,'linked_bibliographic_entries':linked,'source_statements':len(load('source-statements.json')),'primary_fulltexts_unavailable':len(unavailable),'automated_arithmetic_flags':len(issues),'manual_discrepancy_entries':len(manual),'semantic_assignment':'Original column headers and configuration context retained; automatic field alignment remains separately identified.'}
    summary['measurement_cells_total']=summary.pop('numeric_table_cells')
    summary['plain_numeric_cells']=sum(number(f) is not None for f in facts)
    summary['symbolic_missing_or_unparsed_cells']=sum(f.get('metric_assignment_status')=='symbolic_missing_or_unparsed_value' for f in facts)
    summary['validation_scope']='PDF text checks establish literal transcription and coordinates, not correct column interpretation. OCR and automatic semantic assignments require source-image review before rankings.'
    (OUT/'coverage.json').write_text(json.dumps(summary,ensure_ascii=False,indent=2),encoding='utf8')
    print(json.dumps(summary,ensure_ascii=False,indent=2))
    assert summary['pdf_literal_mismatches']==0,'PDF numeric-source validation failed'


if __name__=='__main__':main()
