import json,re,zipfile
from pathlib import Path
root=Path(__file__).resolve().parents[2]; out=Path(__file__).resolve().parent
old=json.loads((out/'class_diagram.json').read_text(encoding='utf-8'))
classes=list(old['classes']); relationships=list(old['relationships'])
for file in sorted((root/'frontend/lib').rglob('*.dart')):
    source=file.read_text(encoding='utf-8',errors='replace'); path=file.relative_to(root).as_posix()
    for m in re.finditer(r'^\s*(abstract\s+)?class\s+(\w+)(?:<[^>{}]+>)?(?:\s+extends\s+(\w+)(?:<[^>{}]+>)?)?',source,re.M):
        abstract,name,parent=m.groups(); block=source[m.end():source.find('\nclass ',m.end()) if source.find('\nclass ',m.end())>=0 else len(source)]
        attrs=[]; methods=[]
        for a in re.finditer(r'^\s{2,4}(?:(?:final|late|static|const)\s+)*([\w<>?, ]+)\s+(_?\w+)\s*(?:[;=])',block,re.M):
            typ,field=a.groups()
            if '(' in typ or typ.strip() in ('return','if','else','await','var','const'):continue
            attrs.append({'name':field,'type':typ.strip(),'visibility':'private' if field.startswith('_') else 'public','static':'static' in a.group(0),'optional':None,'default':None,'inherited':False,'evidence':f'{path}:{source[:m.end()+a.start()].count(chr(10))+1}'})
        for z in re.finditer(r'^\s{2,4}(?:@override\s*)?(?:(?:static|async|Future<[^>]+>|Future|void|Widget|String|bool|int|double)\s+)*(_?\w+)\s*\(([^)]*)\)\s*(?:async\s*)?(?:\{|=>)',block,re.M):
            method,params=z.groups()
            if method in ('if','for','while','switch','catch'):continue
            methods.append({'name':method,'parameters':params,'return_type':None,'visibility':'private' if method.startswith('_') else 'public','static':'static' in z.group(0),'async':'async' in z.group(0),'abstract':False,'evidence':f'{path}:{source[:m.end()+z.start()].count(chr(10))+1}'})
        group=path.split('/')[3] if path.startswith('frontend/lib/features/') else 'core'
        classes.append({'id':'flutter.'+path.replace('/','.').replace('.dart','')+'.'+name,'name':name,'type':'Flutter/Dart class','module':group,'source_file':path,'responsibility':'Flutter class in '+group,'attributes':attrs,'methods':methods,'parent':parent,'notes':'Automated extraction; complex Dart declarations require manual verification.','language':'Dart','abstract':bool(abstract)})
ids={c['id'] for c in classes}
for c in classes:
    if c.get('language')!='Dart' or not c.get('parent'):continue
    parents=[x for x in classes if x.get('language')=='Dart' and x['name']==c['parent']]
    if len(parents)==1: relationships.append({'source':c['id'],'target':parents[0]['id'],'type':'generalization','source_multiplicity':None,'target_multiplicity':None,'label':'extends','evidence':c['source_file'],'confidence':'high'})
data={'project':{'name':'PakistanOne','architecture':'Flutter client, Express gateway and services, MongoDB/Mongoose, Python AI','languages':['Dart','JavaScript','Python'],'frameworks':['Flutter','Express','Mongoose','scikit-learn'],'modules':sorted({c['module'] for c in classes})},'classes':classes,'relationships':relationships,'main_diagram_class_ids':old['main_diagram_class_ids']}
assert all(r['source'] in ids and r['target'] in ids for r in relationships)
(out/'pakistanone_complete_uml.json').write_text(json.dumps(data,indent=2),encoding='utf-8')
inventory=['# PakistanOne class inventory','','| Name | Type | Module | File |','|---|---|---|---|']
for c in classes:inventory.append(f'| {c["name"]} | {c["type"]} | {c["module"]} | `{c["source_file"]}` |')
(out/'pakistanone_class_inventory.md').write_text('\n'.join(inventory)+'\n',encoding='utf-8')
details=['# PakistanOne class details','','Automated extraction from the local source. Types left null when not declared. Review the validation report before diagram generation.']
for c in classes:
    details.extend(['',f'## {c["name"]} — `{c["source_file"]}`',f'Type: {c["type"]}; module: {c["module"]}; parent: {c.get("parent") or "none"}.','Attributes:'])
    details.extend([f'- `{a["name"]}: {a["type"] or "unknown"}` — `{a["evidence"]}`' for a in c['attributes']] or ['- None extracted.'])
    details.append('Methods:')
    details.extend([f'- `{m["name"]}({m["parameters"]})` — `{m["evidence"]}`' for m in c['methods']] or ['- No application-defined methods extracted.'])
(out/'pakistanone_class_details.md').write_text('\n'.join(details)+'\n',encoding='utf-8')
matrix=['# Relationships','','| Source ID | Type | Target ID | Multiplicities | Evidence |','|---|---|---|---|---|']
for r in relationships:matrix.append(f'| {r["source"]} | {r["type"]} | {r["target"]} | {r["source_multiplicity"] or "unknown"} / {r["target_multiplicity"] or "unknown"} | `{r["evidence"]}` |')
(out/'pakistanone_relationships.md').write_text('\n'.join(matrix)+'\n',encoding='utf-8')
(out/'pakistanone_overall_class_diagram.mmd').write_text((out/'class_diagram.mmd').read_text(encoding='utf-8'),encoding='utf-8')
modules=out/'pakistanone_module_diagrams';modules.mkdir(exist_ok=True)
for group in sorted({c['module'] for c in classes}):
    subset=[c for c in classes if c['module']==group]; selected=subset[:24]
    lines=['classDiagram','direction TB']
    for c in selected:
        lines.append(f'class {c["name"]} {{')
        lines.extend(f'  +{a["name"]}: {a["type"] or "unknown"}' for a in c['attributes'][:8])
        lines.extend(f'  +{m["name"]}()' for m in c['methods'][:8])
        lines.append('}')
    slug=re.sub(r'[^a-z0-9]+','_',group.lower()).strip('_');(modules/(slug+'.mmd')).write_text('\n'.join(lines)+'\n',encoding='utf-8')
report=f'''# UML validation report\n\nDiscovered {len(classes)} class/model declarations, including {sum(c.get('language')=='Dart' for c in classes)} Dart declarations; {len(old['main_diagram_class_ids'])} selected for the overall backend diagram; {len(relationships)} recorded relationships.\n\n**Completeness limitation:** The Dart inventory and attribute/method extraction were generated by source patterns and have not been manually audited for all Flutter classes. The overall diagram remains backend-focused. The JSON is therefore a traceable extraction draft, **not a verified complete thesis-ready specification**. Do not ask Copilot to invent missing compartments.\n\n- {sum(not c['attributes'] for c in classes)} classes have no extracted explicit attributes. Some may be utility classes or extraction misses.\n- {sum(not c['methods'] for c in classes)} classes/models have no extracted application-defined methods; Mongoose models primarily use inherited library operations.\n- Return and parameter types in untyped JavaScript are null where not declared.\n- Most association multiplicities remain null because identifiers and refs do not enforce cardinality.\n- Python functions, controller modules, repository modules and nested schemas are not promoted to invented classes.\n- No unverified cross-service class reference is represented as inheritance.\n- Files not fully analyzed: complex Dart bodies, nested Mongoose schema field metadata, all Python function internals.\n\nFor each class, source verification is given by its `source_file`; relationships examined are those in `pakistanone_relationships.md`. The field extraction is provisional where the source parser could not distinguish nested declarations.\n'''
(out/'pakistanone_uml_validation_report.md').write_text(report,encoding='utf-8')
zip_path=out/'PakistanOne_Complete_UML_Analysis.zip'
names=['pakistanone_complete_uml.json','pakistanone_class_inventory.md','pakistanone_class_details.md','pakistanone_relationships.md','pakistanone_overall_class_diagram.mmd','pakistanone_uml_validation_report.md']
with zipfile.ZipFile(zip_path,'w',zipfile.ZIP_DEFLATED) as z:
    for name in names:z.write(out/name,name)
    for p in modules.glob('*.mmd'):z.write(p,p.relative_to(out))
print(zip_path,len(classes),len(relationships))
