import json, re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUT = Path(__file__).resolve().parent
MODEL_DIRS = [
    ('Auth & finance', 'backend/services/auth-service/src/models'),
    ('Government', 'backend/services/government-service/models'),
    ('Identity', 'backend/services/identity-service/models'),
    ('Health', 'backend/services/health-service/models'),
    ('Education', 'backend/services/education-service/src/models'),
    ('Alerts & safety', 'backend/services/alerts-service/src/models'),
    ('Islamic', 'backend/services/islamic-service/src/models'),
]
REAL_FILES = [
    'backend/services/government-service/services/applicationService.js',
    'backend/services/government-service/providers/IGovernmentProvider.js',
    'backend/services/government-service/providers/MockNadraProvider.js',
    'backend/services/government-service/crawlers/BaseCrawler.js',
    'backend/services/government-service/crawlers/DgipPassportCrawler.js',
    'backend/services/government-service/crawlers/StructuredOfficialCrawler.js',
    'backend/services/health-service/crawlers/AyubHospitalCrawler.js',
    'backend/services/health-service/crawlers/JinnahHospitalCrawler.js',
    'backend/services/health-service/crawlers/MedicineCrawler.js',
    'backend/shared/authSession.js',
]

def extract_schema_fields(text, start):
    fields=[]
    tail=text[start:]
    for m in re.finditer(r'^  ([A-Za-z][\w]*):\s*(?:\{|\[|String|Number|Date|Boolean)',tail,re.M):
        name=m.group(1)
        if name in ('type','default','required','timestamps','collection'): continue
        snippet=tail[m.end():m.end()+180]
        typ=re.search(r'\btype:\s*(?:mongoose\.Schema\.Types\.)?(ObjectId|Mixed|String|Number|Date|Boolean|\[)',snippet)
        value=m.group(0).split(':',1)[1].strip()
        t=(typ.group(1) if typ else ('Array' if value.startswith('[') else value if value in ('String','Number','Date','Boolean') else 'Object'))
        fields.append({'name':name,'type':t,'visibility':None,'static':False,'optional':None,'default':None,'inherited':False,'evidence':None})
    return fields

classes=[]
for group,directory in MODEL_DIRS:
    for file in sorted((ROOT/directory).glob('*.js')):
        text=file.read_text(encoding='utf-8')
        match=re.search(r"mongoose\.model\(\s*['\"](\w+)['\"]",text)
        if not match: continue
        name=match.group(1); path=file.relative_to(ROOT).as_posix()
        start=text.rfind('new mongoose.Schema(')
        fields=extract_schema_fields(text,start)
        for f in fields: f['evidence']=path
        classes.append({'id':group.lower().replace(' ','_').replace('&','and')+'.'+name,'name':name,'type':'Mongoose-generated model','module':group,'source_file':path,'responsibility':f'Persists {name} documents','attributes':fields,'methods':[],'parent':None,'notes':'No custom schema instance methods declared; standard Mongoose operations are library-provided.'})

for path in REAL_FILES:
    text=(ROOT/path).read_text(encoding='utf-8')
    group='Government' if '/government-service/' in path else 'Health' if '/health-service/' in path else 'Shared auth'
    for match in re.finditer(r'^class\s+(\w+)(?:\s+extends\s+(\w+))?\s*\{',text,re.M):
        name,parent=match.groups()
        following=text[match.end():]
        depth=1; end=0
        for i,c in enumerate(following):
            if c=='{': depth+=1
            elif c=='}':
                depth-=1
                if depth==0: end=i; break
        body=following[:end]
        methods=[]
        for m in re.finditer(r'^\s{2}(async\s+)?(constructor|[A-Za-z]\w+)\s*\(([^)]*)\)\s*\{',body,re.M):
            methods.append({'name':m.group(2),'parameters':m.group(3).strip(),'return_type':None,'visibility':'public (JS convention)','static':False,'async':bool(m.group(1)),'abstract':False,'evidence':path})
        attrs=[]
        for nameattr in dict.fromkeys(re.findall(r'\bthis\.(\w+)\s*=',body)):
            attrs.append({'name':nameattr,'type':None,'visibility':'public (JS convention)','static':False,'optional':None,'default':None,'inherited':False,'evidence':path})
        classes.append({'id':group.lower().replace(' ','_')+'.'+name,'name':name,'type':'Concrete JavaScript class' if name!='IGovernmentProvider' else 'Base contract class (not JS interface)','module':group,'source_file':path,'responsibility':f'Implements {name} behavior','attributes':attrs,'methods':methods,'parent':parent,'notes':'Parameter/return types unspecified where source has no type annotations.'})

byname={c['name']:c for c in classes}; rel=[]
def add(a,b,typ,label,evidence,sm=None,tm=None):
    if a in byname and b in byname:
        rel.append({'source':byname[a]['id'],'target':byname[b]['id'],'type':typ,'source_multiplicity':sm,'target_multiplicity':tm,'label':label,'evidence':evidence,'confidence':'high' if typ=='generalization' or 'ref' in label else 'medium'})
for c in classes:
    if c['parent'] in byname: add(c['name'],c['parent'],'generalization','extends',c['source_file'])
add('ApplicationService','IGovernmentProvider','association','provider instance','backend/services/government-service/services/applicationService.js','1','1')
for a,b,label,path in [
('Otp','User','ObjectId ref','backend/services/auth-service/src/models/Otp.js'),
('FinanceBook','User','ObjectId ref','backend/services/auth-service/src/models/FinanceBook.js'),
('UserPersonalization','User','ObjectId ref','backend/services/auth-service/src/models/UserPersonalization.js'),
('MedicineFeedback','Medicine','ObjectId ref','backend/services/health-service/models/MedicineFeedback.js'),
('AlertInteraction','Announcement','ObjectId ref','backend/services/alerts-service/src/models/AlertInteraction.js'),
('DocumentConsent','IdentityDocument','ObjectId array ref','backend/services/identity-service/models/DocumentConsent.js'),
('IdentityNotification','IdentityDocument','ObjectId ref','backend/services/identity-service/models/IdentityNotification.js'),
('MosqueManager','Mosque','ObjectId ref','backend/services/islamic-service/src/models/MosqueManager.js'),
('JamaatTiming','Mosque','ObjectId ref','backend/services/islamic-service/src/models/JamaatTiming.js'),
('JamaatTiming','MosqueManager','ObjectId ref','backend/services/islamic-service/src/models/JamaatTiming.js'),
('ManagerRating','MosqueManager','ObjectId ref','backend/services/islamic-service/src/models/ManagerRating.js'),
('ManagerRating','Mosque','ObjectId ref','backend/services/islamic-service/src/models/ManagerRating.js'),
('SilentModeSubscription','Mosque','ObjectId ref','backend/services/islamic-service/src/models/SilentModeSubscription.js')]: add(a,b,'association',label,path)
for a,b,path in [('GovernmentApplication','GovernmentService','backend/services/government-service/models/GovernmentApplication.js'),('GovernmentServiceSnapshot','GovernmentService','backend/services/government-service/models/GovernmentServiceSnapshot.js'),('OfficeFeedback','GovernmentOffice','backend/services/government-service/models/OfficeFeedback.js'),('SosSession','SafetyNetwork','backend/services/alerts-service/src/services/sosService.js')]: add(a,b,'dependency','identifier lookup / snapshot, no database ref',path)

selected=[c for c in classes if c['type'].startswith('Concrete') or c['name'] in {'IGovernmentProvider','User','FinanceBook','GovernmentService','GovernmentApplication','IdentityDocument','DocumentConsent','Institute','Medicine','MedicineFeedback','Announcement','SafetyNetwork','SosSession','Mosque','MosqueManager','JamaatTiming'}]
selected_ids={c['id'] for c in selected}; selected_rel=[r for r in rel if r['source'] in selected_ids and r['target'] in selected_ids]
payload={'project':{'name':'PakistanOne','stack':['Flutter/Dart','Node.js/Express','MongoDB/Mongoose','Python/scikit-learn'],'source_root':'D:/FYP/PakistanOne'},'diagram_title':'PakistanOne implementation-backed UML classes','architectural_groups':[g for g,_ in MODEL_DIRS]+['Shared auth'],'classes':classes,'relationships':rel,'main_diagram_class_ids':[c['id'] for c in selected],'uncertainties':['Cross-service string IDs are not Mongoose refs or enforced foreign keys.','JavaScript has no declared types for many methods.','Mongoose models declare no custom schema instance methods.']}
(OUT/'class_diagram.json').write_text(json.dumps(payload,indent=2),encoding='utf-8')

lines=['classDiagram','direction TB']
for c in selected:
    lines.append(f'class {c["name"]} {{')
    for a in c['attributes'][:5]: lines.append(f'  +{a["name"]}: {a["type"] or "unspecified"}')
    for m in c['methods'][:8]: lines.append(f'  +{m["name"]}()')
    lines.append('}')
for r in selected_rel:
    a=next(c['name'] for c in selected if c['id']==r['source']); b=next(c['name'] for c in selected if c['id']==r['target'])
    arrow='--|>' if r['type']=='generalization' else '-->' if r['type']=='association' else '..>'
    lines.append(f'{a} {arrow} {b} : {r["label"]}')
(OUT/'class_diagram.mmd').write_text('\n'.join(lines)+'\n',encoding='utf-8')

arch='''# Project architecture summary\n\nPakistanOne is a Flutter/Dart citizen-services mobile app. Its Node.js/Express API gateway proxies auth/finance, government, e-identity, education, health, alerts and Islamic services; it fetches local news itself. MongoDB/Mongoose stores domain records. A Python/scikit-learn classifier supports government intent matching; education has a separate AI service. The backend combines JavaScript classes (government application/provider and crawlers) with predominantly function-based controllers/services and generated Mongoose model constructors. Authentication checks may call the auth service over HTTP. Cross-service IDs are logical identifiers, not shared in-process object references.\n\nMain entry points: `frontend/lib/main.dart`, `backend/api-gateway/server.js`, each service's `server.js` or `src/server.js`, and `backend/services/ai-service/app.py`. Source of truth is the current local working tree.\n'''
(OUT/'project_architecture_summary.md').write_text(arch,encoding='utf-8')
inventory=['# Class inventory','','| Class | Type | Module | Responsibility | Source file |','|---|---|---|---|---|']
for c in classes: inventory.append(f'| {c["name"]} | {c["type"]} | {c["module"]} | {c["responsibility"]} | `{c["source_file"]}` |')
(OUT/'class_inventory.md').write_text('\n'.join(inventory)+'\n',encoding='utf-8')
spec=['# Class specifications','','The fields and methods below are derived from local source. `unspecified` means JavaScript does not declare the type. Mongoose-generated CRUD methods are omitted because they are library methods, not custom schema methods.']
for c in classes:
    spec.extend(['',f'## {c["name"]}',f'**Type:** {c["type"]}  ',f'**Module:** {c["module"]}  ',f'**Source:** `{c["source_file"]}`  ',f'**Responsibility:** {c["responsibility"]}  ',f'**Parent:** {c["parent"] or "none declared"}  ',f'**Note:** {c["notes"]}','', '**Attributes (selected top-level fields):**'])
    spec.extend([f'- `{a["name"]}: {a["type"] or "unspecified"}` ({a["visibility"] or "schema field; JS visibility unspecified"})' for a in c['attributes']] or ['- None declared.'])
    spec.append('**Declared methods:**')
    spec.extend([f'- `{m["name"]}({m["parameters"]}): unspecified` — {"async" if m["async"] else "sync"}; {m["visibility"]}; `{m["evidence"]}`' for m in c['methods']] or ['- None; Mongoose persistence operations are inherited from the library.'])
    spec.append('**Relationships:** '+(', '.join(r['type']+' to '+next(x['name'] for x in classes if x['id']==r['target']) for r in rel if r['source']==c['id']) or 'No selected direct class relationship established.'))
(OUT/'class_specifications.md').write_text('\n'.join(spec)+'\n',encoding='utf-8')
matrix=['# Verified relationship matrix','','Null multiplicity means the source does not enforce or establish a precise bound. Cross-service identifiers are dependencies unless stronger structural evidence exists.','','| Source | Type | Target | Source multiplicity | Target multiplicity | Evidence |','|---|---|---|---|---|---|']
for r in rel:
    a=next(c['name'] for c in classes if c['id']==r['source']); b=next(c['name'] for c in classes if c['id']==r['target'])
    matrix.append(f'| {a} | {r["type"]}: {r["label"]} | {b} | {r["source_multiplicity"] or "unknown"} | {r["target_multiplicity"] or "unknown"} | `{r["evidence"]}` ({r["confidence"]}) |')
(OUT/'class_relationships.md').write_text('\n'.join(matrix)+'\n',encoding='utf-8')
assert all((ROOT/c['source_file']).is_file() for c in classes)
assert all(r['source'] in {c['id'] for c in classes} and r['target'] in {c['id'] for c in classes} for r in rel)
json.loads((OUT/'class_diagram.json').read_text(encoding='utf-8'))
print(f'{len(classes)} classes; {len(selected)} main; {len(rel)} relationships')
