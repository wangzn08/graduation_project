"""Configurations reconciled explicitly against the displayed original tables."""
import hashlib
import json
import pathlib

ROOT=pathlib.Path(__file__).resolve().parents[1]
OUT=ROOT/'metrics'
records=json.loads((OUT/'checked-records.json').read_text(encoding='utf8'))


def add(identifier,paper,page,table,design,origin,scope,metrics,**conditions):
    manifests=json.loads((ROOT/'fulltext-manifest.json').read_text(encoding='utf8'))
    source=next(x for x in manifests if x['id']==paper)
    records.append({'record_id':identifier,'reporting_paper':paper,'result_origin':origin,'design_label_raw':design,'parameter_set':conditions.pop('parameter_set','HQC-128'),'measurement_scope':scope,'conditions':conditions,'raw_metrics':metrics,'source':{'pdf':source['file'],'pdf_sha256':source['sha256'],'pdf_page':page,'table':table,'row_label':design},'review_status':'explicit_table_transcription','comparison_status':'requires_matching_algorithm_version_scope_and_unit_definition'})


poly=[
('Polynomial Multiplication','own','polynomial_multiplier',2239,0,612,4,198,10921,55.16,'123k'),
('[6] Polynomial Multiplication','cited','polynomial_multiplier',1834,0,573,4,228,18765,82.30,'150k'),
('Key Generation','own','keygen_engine',2813,0,1318,10,172,16188,94.12,'264k'),
('[6] Key Generation','cited','keygen_engine',2350,0,1106,9.5,164,23480,140,'336k'),
('Encryption','own','encryption_engine',2716,0,1894,13,192,24016,125,'339k'),
('[6] Encryption','cited','encryption_engine',2245,0,1667,13,245,44982,183,'411k'),
('Decryption','own','decryption_engine',6641,0,5466,13,187,14769,78.97,'524k'),
('[6] Decryption','cited','decryption_engine',5747,0,4801,12.5,204,24889,120,'701k')]
for i,x in enumerate(poly,1):
    design,origin,scope,lut,dsp,ff,bram,f,cycles,time,adp=x
    add(f'FD23-T1-{i:02d}','2023-FastDesign',5,'I',design,origin,scope,{'LUT':lut,'DSP':dsp,'FF':ff,'BRAM':bram,'frequency_MHz':f,'cycles':cycles,'time_us':time,'ADP_raw':adp},platform='Artix-7 xc7a200t-3',shared_SHAKE256_included=False,area_boundary_evidence='PDF page 5 says shared SHAKE256 is excluded from Table I',original_reference='[6]' if origin=='cited' else None)
table2=[
('HQC-128 (this work)','own',19794,0,11079,68,178,[.02,.04,.07],[.11,.22,.38]),
('Classic McEliece [14]','cited',40018,4,61881,178,113,[.97,.03,.10],[8.60,.30,.90]),
('BIKE [15]','cited',52967,13,7035,49,96,[.26,.01,.19],[2.60,.10,1.90]),
('HQC-128-RTL [6]','cited',16956,0,9837,66,204,[.03,.06,.08],[.12,.30,.43]),
('HQC-128-HLS [7]','cited',20169,0,16374,25,148,[.04,.09,.19],[.27,.59,1.27])]
for i,x in enumerate(table2,1):
    design,origin,lut,dsp,ff,br,f,c,t=x
    add(f'FD23-T2-{i:02d}','2023-FastDesign',5,'II',design,origin,'unified_KEM',{'LUT':lut,'DSP':dsp,'FF':ff,'BRAM':br,'frequency_MHz':f,'reported_Mcycles_in_header_order':c,'reported_time_ms_in_header_order':t},parameter_set='HQC-128' if 'HQC' in design else None,platform='Artix-7',operation_header_order_raw=['Encap','Decap','KeyGen'],operation_order_status='source header conflicts with HQC narrative on PDF page 6; no implicit permutation applied')

hash_values=[
(1,496,1437,0,498,0,163,2408,14.77,7325),
(2,537,1558,0,466,0,167,1206,7.22,3877),
(4,560,1625,0,370,0,157,604,3.85,2156),
(8,675,1958,0,280,0,158,302,1.91,1289),
(16,972,2819,0,236,0,164,150,.91,884),
(32,1654,4797,0,191,0,166,74,.45,744)]
for x in hash_values:
    p,slices,lut,dsp,ff,br,f,c,t,at=x
    add(f'D23-T1-P{p}','2023-Deshpande',5,'1',f'parallel slices={p}','own','SHAKE256_module',{'Slice':slices,'LUT':lut,'DSP':dsp,'FF':ff,'BRAM':br,'frequency_MHz':f,'cycles':c,'time_us':t,'Slice_time_us_reported':at},parameter_set=None,platform='Artix-7 xc7a200t-3',input_bits=320,output_bits=1088,parallel_slices=p)

for security,times,ats in [('HQC-128',[39,82,128],[488,1027,1597]),('HQC-192',[96,200,305],[1200,2497,3799]),('HQC-256',[181,378,574],[2262,4718,7158])]:
    add(f'TC25-T4-{security}','2025-UnifiedRTL',13,'IV',f'our unified {security}','own','unified_KEM',{'LUT':26561,'FF':13636,'BRAM':28,'DSP':0,'eSlices_author_definition':12471,'frequency_MHz':143,'time_us_KG_E_D':times,'AT_author_KG_E_D':ats},parameter_set=security,platform='Artix-7',supports_all_parameter_sets=True)

configs=[
(128,'S',12619,4739,24,7027,166,[12,27,42],.487,3422,[12,29,44],.513,3601),
(128,'P',14403,4975,22,7217,166,[12,16,31],.355,2562,[12,18,33],.378,2728),
(256,'S',17706,12192,29.5,9003,166,[7,17,27],.307,2763,[7,18,29],.327,2940),
(256,'P',20316,13051,25.5,9143,166,[7,11,21],.234,2139,[7,12,23],.256,2343),
(512,'S',22848,15804,40,11632,166,[5,11,19],.210,2442,[5,13,21],.233,2711),
(512,'P',26802,17430,32.5,11661,162,[5,8,16],.179,1997,[5,10,18],.199,2324),
(1024,'S',30384,22451,61,16204,167,[4,9,15],.167,2706,[4,10,17],.186,3007),
(1024,'P',36193,25623,46.5,15801,161,[4,7,13],.149,2354,[4,8,15],.170,2680)]
for width,variant,lut,ff,br,area,f,c,t,at,cc,ct,cat in configs:
 for compressed,cycles,time,area_time in [(False,c,t,at),(True,cc,ct,cat)]:
    add(f'SAC26-T10-{width}{variant}-KC{int(compressed)}','2026-SAC',24,'10',f'Ours({variant}) W={width}, key compression={compressed}','own','unified_KEM',{'LUT':lut,'FF':ff,'DSP':8,'BRAM':br,'eSlices_reported':area,'frequency_MHz':f,'Kcycles_KG_E_D_reported':cycles,'total_time_ms_reported':time,'AT_author_reported':area_time},parameter_set='HQC-1',platform='Artix-7 xc7a200tfbv484-3',datapath_width=width,encryption_variant=variant,key_compression=compressed,cycles_precision='rounded to Kcycles',arithmetic_issue='see discrepancies.json' if width==512 and variant=='P' and not compressed else None)

(OUT/'reviewed-configurations.json').write_text(json.dumps(records,ensure_ascii=False,indent=2),encoding='utf8')
print('explicitly transcribed configurations',len(records),'papers',len({x['reporting_paper'] for x in records}))
