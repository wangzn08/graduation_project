"""Re-recognize table text crops using an independent local CTC recognizer."""
import importlib.util
import json
import math
import pathlib

import cv2
import numpy as np
import onnxruntime as ort

OUT=pathlib.Path(__file__).resolve().parent
PACKAGE=pathlib.Path(importlib.util.find_spec('rapidocr_onnxruntime').origin).parent
options=ort.SessionOptions()
options.intra_op_num_threads=2
options.inter_op_num_threads=1
session=ort.InferenceSession(str(PACKAGE/'models/ch_PP-OCRv4_rec_infer.onnx'),sess_options=options,providers=['CPUExecutionProvider'])
characters=['blank']+session.get_modelmeta().custom_metadata_map['character'].splitlines()+[' ']


def recognize(crops):
    order=sorted(range(len(crops)),key=lambda i:crops[i].shape[1]/crops[i].shape[0])
    results=[None]*len(crops)
    for start in range(0,len(order),16):
        indices=order[start:start+16]
        width=max(32,math.ceil(max(crops[i].shape[1]/crops[i].shape[0]*48 for i in indices)/16)*16)
        batch=np.zeros((len(indices),3,48,width),dtype=np.float32)
        for j,i in enumerate(indices):
            image=crops[i]
            w=min(width,math.ceil(image.shape[1]/image.shape[0]*48))
            pixels=cv2.resize(image,(w,48)).astype(np.float32)/127.5-1
            batch[j,:,:,:w]=pixels.transpose(2,0,1)
        output=session.run(None,{session.get_inputs()[0].name:batch})[0]
        ids=output.argmax(axis=2);probs=output.max(axis=2)
        for j,i in enumerate(indices):
            keep=np.ones(len(ids[j]),dtype=bool)
            keep[1:]=ids[j][1:]!=ids[j][:-1]
            keep&=ids[j]!=0
            results[i]=(''.join(characters[k] for k in ids[j][keep]),float(probs[j][keep].mean()) if keep.any() else 0)
    return results


def main():
    jobs=json.loads((OUT/'ocr-jobs.json').read_text(encoding='utf8'))
    folder=OUT/'ocr-refined-v2';folder.mkdir(exist_ok=True)
    for job in jobs:
        target=folder/(job['id']+'.json')
        source=OUT/'ocr-results'/(job['id']+'.json')
        if target.exists() or not source.exists():continue
        data=json.loads(source.read_text(encoding='utf-8-sig'))
        image=cv2.imdecode(np.fromfile(job['image'],dtype=np.uint8),cv2.IMREAD_COLOR)
        # Windows OCR splits decimal points and thousands separators into tiny boxes.
        # Join spatially contiguous components on a common text baseline before recognition.
        lines=[]
        for word in sorted(data['words'],key=lambda w:(w['bbox'][3],w['bbox'][0])):
            baseline=word['bbox'][3]
            line=next((v for v in reversed(lines[-3:]) if abs(v['baseline']-baseline)<7),None)
            if line is None:
                line={'baseline':baseline,'words':[]};lines.append(line)
            line['words'].append(word)
        merged=[]
        for line in lines:
            ordered=sorted(line['words'],key=lambda w:w['bbox'][0])
            height=max((w['bbox'][3]-w['bbox'][1] for w in ordered),default=12)
            for word in ordered:
                if merged and merged[-1].get('line_baseline')==line['baseline'] and word['bbox'][0]-merged[-1]['bbox'][2]<height*.35:
                    previous=merged[-1]
                    previous['bbox']=[min(previous['bbox'][0],word['bbox'][0]),min(previous['bbox'][1],word['bbox'][1]),max(previous['bbox'][2],word['bbox'][2]),max(previous['bbox'][3],word['bbox'][3])]
                    previous['text']+=word['text']
                else:merged.append({**word,'bbox':list(word['bbox']),'line_baseline':line['baseline']})
        crops=[];words=[]
        for word in merged:
            x0,y0,x1,y1=map(int,word['bbox'])
            crop=image[max(0,y0-2):min(image.shape[0],y1+2),max(0,x0-2):min(image.shape[1],x1+2)]
            if crop.size and crop.shape[0]>1 and crop.shape[1]>1:
                crops.append(crop);words.append(dict(word))
        result=recognize(crops)
        for word,(text,confidence) in zip(words,result):
            word['windows_text']=word['text'];word['text']=text;word['ctc_confidence']=confidence
            word['engines_agree']=text.strip()==word['windows_text'].strip()
        target.write_text(json.dumps({'id':job['id'],'engine':'Windows detection + independent PP-OCRv4 CTC recognition','words':words},ensure_ascii=False,indent=2),encoding='utf8')
        print(job['id'],len(words),flush=True)


if __name__=='__main__':main()
