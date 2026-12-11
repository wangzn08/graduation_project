"""End-to-end OCR of raster table regions, with independently detected text boxes."""
import importlib.util
import json
import pathlib
import sys

import yaml
from rapidocr_onnxruntime import RapidOCR

OUT=pathlib.Path(__file__).resolve().parent
package=pathlib.Path(importlib.util.find_spec('rapidocr_onnxruntime').origin).parent
config=yaml.safe_load((package/'config.yaml').read_text())
config['Global'].update({'intra_op_num_threads':2,'inter_op_num_threads':1,'max_side_len':2400,'use_cls':False,'text_score':.4})
config['Det'].update({'intra_op_num_threads':2,'inter_op_num_threads':1,'limit_side_len':2000,'limit_type':'max','max_candidates':2000})
for name in ['Det','Rec','Cls']:
    config[name]['model_path']=str(package/config[name]['model_path'])
    config[name]['intra_op_num_threads']=2
    config[name]['inter_op_num_threads']=1
path=OUT/'ocr-config.yaml';path.write_text(yaml.safe_dump(config),encoding='utf8')
engine=RapidOCR(config_path=str(path))
folder=OUT/(sys.argv[2] if len(sys.argv)>2 else 'ocr-rapid');folder.mkdir(exist_ok=True)
jobs=json.loads((OUT/(sys.argv[1] if len(sys.argv)>1 else 'ocr-jobs.json')).read_text(encoding='utf8'))
for job in jobs:
    target=folder/(job['id']+'.json')
    if target.exists():continue
    try:
        result,times=engine(job['image'],use_cls=False)
        words=[]
        for box,text,score in result or []:
            words.append({'text':text,'bbox':[min(p[0] for p in box),min(p[1] for p in box),max(p[0] for p in box),max(p[1] for p in box)],'confidence':float(score),'polygon':box})
        target.write_text(json.dumps({'id':job['id'],'engine':'PP-OCRv4 DB+CTC','pdf_bbox':job['bbox'],'scale':job['scale'],'words':words,'timing':times},ensure_ascii=False,indent=2),encoding='utf8')
        print(job['id'],len(words),flush=True)
    except Exception as error:
        print(job['id'],'ERROR',error,flush=True)
