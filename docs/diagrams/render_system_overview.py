from pathlib import Path
from xml.sax.saxutils import escape
from PIL import Image, ImageDraw, ImageFont

OUT = Path(__file__).parent
W, H = 2400, 1700
im = Image.new('RGB', (W, H), 'white')
d = ImageDraw.Draw(im)
svg = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}"><rect width="100%" height="100%" fill="white"/>']
cells = []

def text(x, y, s, size=28, bold=False):
    f = ImageFont.truetype('C:/Windows/Fonts/' + ('arialbd.ttf' if bold else 'arial.ttf'), size)
    d.text((x, y), s, font=f, fill='black', anchor='mm')
    svg.append(f'<text x="{x}" y="{y}" text-anchor="middle" dominant-baseline="middle" font-family="Arial" font-size="{size}" font-weight="{700 if bold else 400}">{escape(s)}</text>')

def box(id, x, y, w, h, lines, size=28):
    d.rectangle((x,y,x+w,y+h), fill='white', outline='black', width=3)
    svg.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" fill="white" stroke="black" stroke-width="3"/>')
    for i,line in enumerate(lines):
        text(x+w/2,y+h/2+(i-(len(lines)-1)/2)*39,line,size,i==0)
    value=escape('\n'.join(lines), {'"':'&quot;'})
    cells.append(f'<mxCell id="{id}" value="{value}" style="rounded=0;whiteSpace=wrap;html=0;fillColor=#ffffff;strokeColor=#000000;fontColor=#000000;fontSize={size};" vertex="1" parent="1"><mxGeometry x="{x}" y="{y}" width="{w}" height="{h}" as="geometry"/></mxCell>')

def arrow(id, pts):
    d.line(pts,fill='black',width=3)
    x,y=pts[-1]; px,py=pts[-2]
    tip=[(x,y),(x-10,y-18),(x+10,y-18)] if y>py else [(x,y),(x-18,y-10),(x-18,y+10)]
    d.polygon(tip,fill='black')
    svg.append('<polyline points="'+' '.join(f'{a},{b}' for a,b in pts)+'" fill="none" stroke="black" stroke-width="3"/>')
    svg.append('<polygon points="'+' '.join(f'{a},{b}' for a,b in tip)+'" fill="black"/>')
    cells.append(f'<mxCell id="{id}" style="endArrow=block;strokeColor=#000000;" edge="1" parent="1"><mxGeometry relative="1" as="geometry"><mxPoint x="{pts[0][0]}" y="{pts[0][1]}" as="sourcePoint"/><mxPoint x="{x}" y="{y}" as="targetPoint"/><Array as="points">'+''.join(f'<mxPoint x="{a}" y="{b}"/>' for a,b in pts[1:-1])+'</Array></mxGeometry></mxCell>')

text(1200,65,'Pakistan One System Architecture Diagram',48,True)
box('citizen',970,130,460,75,['Citizen'])
arrow('a1',[(1200,205),(1200,250)])
box('mobile',670,250,1060,115,['PakistanOne Mobile Application','Flutter • Unified access to all modules'])
arrow('a2',[(1200,365),(1200,440)])
text(1390,402,'HTTPS / REST',23)
box('gateway',670,440,1060,100,['API Gateway','Request routing • Authentication token forwarding'])
arrow('a3',[(1200,540),(1200,620)])

# A subsystem container groups independently deployable services.
d.rectangle((100,620,2300,915),outline='black',width=3)
svg.append('<rect x="100" y="620" width="2200" height="295" fill="none" stroke="black" stroke-width="3"/>')
text(1200,661,'Independent Microservices',32,True)
labels=[['Authentication','Service'],['E-Identity','Service'],['Government','Service'],['Education','Service'],['Health','Service'],['Islamic','Services'],['Other Modules','Bills • Transport','Tourism • More']]
for i,lines in enumerate(labels):
    box('service'+str(i),130+i*310,715,280,145,lines,25)
text(1200,891,'Internal REST communication • Each service owns its data',23)

arrow('ai-link',[(980,915),(980,1055)])
text(980,956,'Government • Education • Health • Islamic Services',24)
text(980,997,'AI requests and results',23)
box('ai',420,1055,1120,130,['AI Capabilities','Classification • Recommendations • Module-specific assistance'])
box('external',1720,1055,580,130,['External APIs and Sources','Official portals • Maps • Content providers'])
arrow('external-link',[(2040,915),(2040,1055)])

# Data access is a separate path and does not pass through AI.
arrow('data-link',[(220,915),(220,1290)])
text(445,1238,'Service-owned persistence',24)
box('storage',100,1290,2200,245,[],28)
text(1200,1330,'Independent Data Stores',30,True)
for i,label in enumerate(['Auth DB','Identity DB','Government DB','Education DB','Health DB','Islamic DB','Other module DBs']):
    box('db'+str(i),130+i*310,1390,280,90,[label],24)
text(1200,1590,'Logical architecture: AI capabilities may be shared or implemented within individual services.',25)
text(1200,1630,'Database ownership is per service; document files may use separate cloud storage.',25)

im.save(OUT/'pakistanone-system-architecture.png',dpi=(300,300))
svg.append('</svg>')
(OUT/'pakistanone-system-architecture.svg').write_text('\n'.join(svg),encoding='utf-8')
title='Pakistan One System Architecture Diagram'
cells.insert(0,'<mxCell id="services-boundary" value="Independent Microservices" style="swimlane;startSize=60;fillColor=#ffffff;strokeColor=#000000;fontSize=30;" vertex="1" parent="1"><mxGeometry x="100" y="620" width="2200" height="295" as="geometry"/></mxCell>')
for nid,nx,ny,nw,nh,label in [('storage-title',500,1300,1400,60,'Independent Data Stores'),('ai-label',430,930,1100,90,'Government • Education • Health • Islamic Services\nAI requests and results'),('note',100,1560,2200,90,'Logical architecture: AI capabilities may be shared or implemented within individual services.\nDatabase ownership is per service; document files may use separate cloud storage.')]:
    cells.append(f'<mxCell id="{nid}" value="{escape(label)}" style="text;html=0;fontSize=24;whiteSpace=wrap;" vertex="1" parent="1"><mxGeometry x="{nx}" y="{ny}" width="{nw}" height="{nh}" as="geometry"/></mxCell>')
cells.append(f'<mxCell id="title" value="{title}" style="text;html=0;fontSize=38;fontStyle=1;" vertex="1" parent="1"><mxGeometry x="300" y="30" width="1800" height="70" as="geometry"/></mxCell>')
(OUT/'pakistanone-system-architecture.drawio').write_text('<mxfile host="app.diagrams.net"><diagram name="System Architecture"><mxGraphModel page="1" pageWidth="2400" pageHeight="1700" background="#ffffff"><root><mxCell id="0"/><mxCell id="1" parent="0"/>'+''.join(cells)+'</root></mxGraphModel></diagram></mxfile>',encoding='utf-8')
print(OUT/'pakistanone-system-architecture.png')
