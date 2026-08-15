import fs from 'node:fs/promises';
import { Presentation, PresentationFile } from '@oai/artifact-tool';

const out = 'C:/FYP/PakistanOne/outputs/PakistanOne_Assignment4_Complete_Themed_Presentation.pptx';
const tmp = 'C:/FYP/PakistanOne/.codex-work/presentations/pakistanone/tmp';
const logo = 'C:/FYP/PakistanOne/frontend/assets/images/pakistanone_logo1.png';
const banner = 'C:/FYP/PakistanOne/frontend/assets/images/dashboard/pakistan_banner.jpg';
const pres = Presentation.create({slideSize:{width:1280,height:720}});
const C={green:'#087A46',dark:'#102A24',lime:'#8AC926',cream:'#F5F7F2',white:'#FFFFFF',gold:'#E8B44A',red:'#C94C4C',muted:'#5B6C66',line:'#CAD5D0'};
async function blob(p){const b=await fs.readFile(p);return b.buffer.slice(b.byteOffset,b.byteOffset+b.byteLength)}
function box(s,x,y,w,h,fill=C.white,r='roundRect',line=C.line){const cfg={geometry:r,position:{left:x,top:y,width:w,height:h},fill,line:{style:'solid',fill:line,width:1}};if(r==='roundRect')cfg.borderRadius='rounded-xl';return s.shapes.add(cfg);}
function text(s,t,x,y,w,h,size=24,color=C.dark,bold=false,align='left'){const z=s.shapes.add({geometry:'textbox',position:{left:x,top:y,width:w,height:h},fill:'none',line:{style:'solid',fill:'none',width:0}});z.text=t;z.text.style={fontSize:size,color,bold,alignment:align,typeface:bold?'Aptos Display':'Aptos'};z.text.verticalAlignment='middle';z.text.insets={left:4,right:4,top:2,bottom:2};return z;}
function title(s,t,n){text(s,t,64,34,1080,60,36,C.dark,true);text(s,String(n).padStart(2,'0'),1170,42,54,34,17,C.green,true,'right');const l=box(s,64,102,1152,4,C.green,'rect',C.green);return l;}
function footer(s){text(s,'PAKISTANONE  •  SOFTWARE PROJECT MANAGEMENT PLAN',64,682,700,22,11,C.muted,true);}
function bullet(s,t,x,y,w,color=C.dark){text(s,'•  '+t,x,y,w,34,20,color,false);}
function metric(s,label,val,x,y,w=210,accent=C.green){box(s,x,y,w,108,C.white);text(s,val,x+14,y+14,w-28,44,29,accent,true);text(s,label,x+14,y+61,w-28,28,15,C.muted,true);}
function base(){const s=pres.slides.add();s.background.fill=C.cream;return s;}

// 1 — cover
{
 const s=base(); s.background.fill=C.dark;
 s.images.add({blob:await blob(banner),contentType:'image/jpeg',fit:'cover',position:{left:690,top:0,width:590,height:720},alt:'Pakistan civic landmark at sunset'});
 box(s,0,0,1280,720,'#102A24CC','rect','#102A24CC');
 s.images.add({blob:await blob(logo),contentType:'image/png',fit:'contain',position:{left:70,top:62,width:112,height:112},alt:'PakistanOne logo'});
 text(s,'PakistanOne',70,205,570,90,58,C.white,true); text(s,'Software Project Management Plan',72,300,560,54,28,'#D9E7E0',false);
 text(s,'A unified Android platform for citizen services',72,375,560,42,20,C.gold,true);
 text(s,'Alaina Khan  •  Fatima Khan  •  Maryam Khan',72,540,590,34,18,C.white,true);
 text(s,"Course: Software Project Management\nInstructor: Ma'am Fizza Seemab Nazli",72,584,590,64,16,'#D9E7E0');
 text(s,'COMSATS University Islamabad — Abbottabad Campus',72,660,600,26,14,'#BFD0C8');
}

// 2 overview
{
 const s=base();title(s,'One secure app replaces a fragmented citizen-service experience',2);
 text(s,'THE PROBLEM',70,136,310,30,15,C.red,true); bullet(s,'Services are scattered across multiple apps',70,174,500);bullet(s,'Information is difficult to find and manage',70,217,500);bullet(s,'Citizens face inconsistent access and navigation',70,260,500);
 text(s,'THE SOLUTION',70,326,310,30,15,C.green,true);text(s,'PakistanOne brings daily-life and government services into one integrated Android application.',70,365,500,100,26,C.dark,true);
 const xs=[690,850,1010], labels=['Flutter\nAndroid app','Node.js + Express\nREST API','MongoDB Atlas\nCloud data'];
 for(let i=0;i<3;i++){box(s,xs[i],205,140,170,i===1?C.green:C.white);text(s,labels[i],xs[i]+10,245,120,80,20,i===1?C.white:C.dark,true,'center');if(i<2)text(s,'→',xs[i]+140,260,20,40,28,C.gold,true,'center');}
 box(s,705,420,420,84,'#E3F1EA');text(s,'JWT authentication protects every service request',725,436,380,52,22,C.green,true,'center');footer(s);
}

// 3 charter
{
 const s=base();title(s,'The charter fixes the project around a 24-week, PKR 1.15M delivery',3);
 metric(s,'PROJECT DURATION','24 weeks',70,150,230);metric(s,'TOTAL BUDGET','PKR 1.15M',325,150,230,C.gold);metric(s,'DELIVERY MODEL','Scrumban',580,150,230);metric(s,'SERVICE MODULES','11+',835,150,230);metric(s,'PLATFORM','Mobile',1090,150,130);
 text(s,'Purpose',70,300,220,34,22,C.green,true);text(s,'Develop a unified citizen-services mobile application.',70,338,410,75,23,C.dark,true);
 text(s,'Measurable objectives',520,300,280,34,22,C.green,true);['95% functional-test pass rate','API response ≤ 3 seconds','No critical defects at acceptance'].forEach((v,i)=>bullet(s,v,520,340+i*44,410));
 box(s,70,510,1140,105,'#E4F3EB');text(s,'PM AUTHORITY',94,527,180,28,15,C.green,true);text(s,'Assign work  •  manage schedule  •  accept internal packages  •  monitor risks  •  escalate baseline changes',275,520,905,48,19,C.dark,true);
 text(s,'Key constraints: 3-person team, academic semester, Android-first release, limited official APIs',275,568,905,30,16,C.muted);
 footer(s);
}

// 4 organization & agile
{
 const s=base();title(s,'A balanced matrix team delivers through two-week Scrumban cycles',4);
 text(s,'BALANCED MATRIX',70,132,300,26,14,C.green,true);box(s,70,166,430,68,C.green);text(s,'Project Manager',95,178,380,42,23,C.white,true,'center');
 const roles=['Backend','Frontend','UI / UX']; roles.forEach((r,i)=>{box(s,70+i*145,258,130,64,C.white);text(s,r,80+i*145,270,110,38,17,C.dark,true,'center');});
 text(s,'HYBRID DELIVERY',560,132,300,26,14,C.green,true);const steps=['Plan','Develop','Review','Release'];steps.forEach((v,i)=>{box(s,560+i*155,176,120,78,i===3?C.green:C.white);text(s,v,570+i*155,194,100,42,18,i===3?C.white:C.dark,true,'center');if(i<3)text(s,'→',680+i*155,194,35,38,22,C.gold,true,'center');});
 box(s,70,370,1140,245,C.white);text(s,'SPRINT: AUTHENTICATION + DASHBOARD INTEGRATION',95,392,740,34,21,C.green,true);text(s,'2 weeks',1010,392,160,34,20,C.gold,true,'right');
 text(s,'Goal',95,445,100,28,15,C.muted,true);text(s,'Connect secure authentication to the home dashboard',205,442,920,34,20,C.dark,true);
 text(s,'Backlog',95,490,100,28,15,C.muted,true);text(s,'Registration  •  Login  •  JWT  •  OTP  •  Dashboard navigation  •  Integration testing',205,487,920,42,18,C.dark);
 text(s,'Done',95,544,100,28,15,C.muted,true);text(s,'Reviewed  •  Tested  •  Documented  •  Merged  •  Demonstrated',205,541,920,38,18,C.dark,true);footer(s);
}

// 5 scope
{
 const s=base();title(s,'Scope prioritizes citizen services and limits high-risk expansion',5);
 text(s,'IN SCOPE',70,140,470,34,18,C.green,true);box(s,70,182,545,414,'#E4F3EB');
 const inside=['Registration & login','Dashboard','Education','Health','Government services','Transport','Alerts','Real estate'];inside.forEach((v,i)=>bullet(s,v,100+(i%2)*245,215+Math.floor(i/2)*78,220));
 text(s,'OUT OF SCOPE',675,140,470,34,18,C.red,true);box(s,675,182,545,414,'#F8E9E7');
 ['Banking transactions','Desktop application','iOS version','AI recommendation system'].forEach((v,i)=>bullet(s,v,710,225+i*78,455));
 text(s,'CONTROL RULE  •  Any request affecting time, cost or deliverables requires formal change approval.',80,620,1120,36,17,C.green,true,'center');
 footer(s);
}

// 6 WBS
{
 const s=base();title(s,'A three-level WBS connects scope to 12 controllable work packages',6);
 box(s,500,125,280,58,C.green);text(s,'L1  PAKISTANONE',520,132,240,42,21,C.white,true,'center');
 const groups=[
  {h:'L2  GOVERN',x:60,a:['1.0 Project Management','2.0 Requirements','3.0 System Design']},
  {h:'L2  EXPERIENCE',x:355,a:['4.0 UI/UX','6.0 Dashboard','7.0 Education']},
  {h:'L2  BUILD',x:650,a:['5.0 Backend Core','8.0 Service Modules','9.0 Integration']},
  {h:'L2  ASSURE',x:945,a:['10.0 Testing','11.0 Deployment','12.0 Closure']}
 ];
 groups.forEach(g=>{box(s,g.x,215,255,54,'#D9E9E1');text(s,g.h,g.x+12,224,231,36,17,C.green,true,'center');g.a.forEach((v,i)=>{box(s,g.x,292+i*80,255,58,C.white);text(s,v,g.x+10,302+i*80,235,38,16,C.dark,true,'center');});});
 text(s,'L3 work packages define ownership, duration, cost, dependencies and acceptance.',70,564,1140,40,18,C.muted,true,'center');footer(s);
}

// 7 dictionary
{
 const s=base();title(s,'Authentication APIs illustrate how every work package is controlled',7);
 box(s,70,150,1140,430,C.white);text(s,'AUTHENTICATION APIs',105,182,600,48,30,C.green,true);text(s,'Secure registration, login and token-based access',105,230,600,42,20,C.muted);
 const rows=[['Owner','Alaina'],['Duration','3 weeks'],['Estimated cost','PKR 85,000'],['Deliverable','Secure login APIs']];rows.forEach((r,i)=>{text(s,r[0],105,308+i*58,230,34,16,C.muted,true);text(s,r[1],350,308+i*58,300,34,20,C.dark,true);});
 box(s,720,205,420,300,'#E4F3EB');text(s,'Acceptance criteria',750,236,360,36,22,C.green,true);['User registration succeeds','Login validates credentials','JWT protects private endpoints'].forEach((v,i)=>bullet(s,v,750,295+i*66,350));footer(s);
 text(s,'SPMP evidence: 6 complete WBS Dictionary entries (assignment minimum: 5).',105,540,1035,28,16,C.green,true);
}

// 8 schedule
{
 const s=base();title(s,'The 24-week schedule is driven by a single critical chain',8);
 metric(s,'ACTIVITIES','14',70,145,210);metric(s,'DURATION','24 weeks',300,145,230);metric(s,'CRITICAL ACTIVITIES','12',550,145,250,C.red);metric(s,'SUPPORTING ACTIVITIES','M + N',820,145,300,C.gold);
 text(s,'AON CRITICAL PATH  •  duration shown in weeks',70,300,500,30,16,C.red,true);
 const dur=[1,1,2,2,2,2,3,3,4,2,1,1];const letters='ABCDEFGHIJKL'.split('');letters.forEach((v,i)=>{const x=70+i*92;box(s,x,350,62,58,i===11?C.green:C.white,'roundRect',i===11?C.green:C.line);text(s,`${v}\n${dur[i]}w`,x+2,355,58,48,17,i===11?C.white:C.dark,true,'center');if(i<11)text(s,'→',x+62,360,30,35,19,C.gold,true,'center');});
 box(s,348,458,76,58,C.white);text(s,'M\n1w',352,463,68,48,17,C.dark,true,'center');text(s,'D ↘',278,440,80,28,16,C.gold,true,'center');text(s,'Test planning',324,522,125,24,14,C.muted,true,'center');
 box(s,900,458,76,58,C.white);text(s,'N\n1w',904,463,68,48,17,C.dark,true,'center');text(s,'J ↘',830,440,80,28,16,C.gold,true,'center');text(s,'Presentation',880,522,116,24,14,C.muted,true,'center');
 text(s,'Weekly control: review any critical-path delay greater than 3 working days.',70,574,1140,34,19,C.dark,true,'center');footer(s);
}

// 9 gantt
{
 const s=base();title(s,'Work moves from definition to release across six milestone bands',9);
 const tasks=[['Planning',1,3],['Design',4,7],['Backend',7,15],['Frontend',9,18],['Testing',16,22],['Deployment',23,24]];
 text(s,'WEEKS',320,135,840,28,14,C.muted,true);for(let w=1;w<=24;w+=2)text(s,String(w),320+(w-1)*35,166,36,25,12,C.muted,false,'center');
 tasks.forEach((r,i)=>{const y=220+i*62;text(s,r[0],70,y,220,36,18,C.dark,true);box(s,320,y,840,28,'#E1E7E4','rect','#E1E7E4');box(s,320+(r[1]-1)*35,y,(r[2]-r[1]+1)*35,28,i===5?C.gold:C.green,'roundRect',i===5?C.gold:C.green);});footer(s);
}

// 10 cost
{
 const s=base();title(s,'Bottom-up estimates establish a PKR 1.05M performance baseline',10);
 text(s,'LARGEST WORK-PACKAGE ESTIMATES',70,132,450,26,15,C.green,true);
 const vals=[['8.0 Remaining service modules',190,190],['5.0 Backend core',130,190],['3.0 System design',90,190],['10.0 Testing & QA',90,190]];
 let y=176;vals.forEach(v=>{text(s,v[0],70,y,340,32,17,C.dark,true);box(s,420,y,455,28,'#E0E7E3','rect','#E0E7E3');box(s,420,y,455*(v[1]/190),28,C.green,'rect',C.green);text(s,`PKR ${v[1]}K`,895,y,120,32,17,C.dark,true,'right');y+=61;});
 box(s,1035,166,175,235,'#E4F3EB');text(s,'12',1055,188,135,52,38,C.green,true,'center');text(s,'work packages',1055,239,135,34,16,C.muted,true,'center');text(s,'PKR 1.01M',1055,294,135,42,24,C.dark,true,'center');text(s,'combined estimate',1055,337,135,30,14,C.muted,true,'center');
 box(s,70,454,1140,145,C.dark);text(s,'WORK PACKAGES',95,472,230,28,14,'#BFD0C8',true);text(s,'PKR 1.010M',95,505,230,38,24,C.white,true);
 text(s,'+ CONTINGENCY',355,472,230,28,14,'#BFD0C8',true);text(s,'PKR 0.040M',355,505,230,38,24,C.gold,true);
 text(s,'= COST BASELINE',625,472,230,28,14,'#BFD0C8',true);text(s,'PKR 1.050M',625,505,230,38,24,C.white,true);
 text(s,'+ MANAGEMENT RESERVE',895,472,270,28,14,'#BFD0C8',true);text(s,'TOTAL  PKR 1.150M',895,505,270,38,24,C.gold,true);footer(s);
}

// 11 EVM
{
 const s=base();title(s,'Earned value signals a project that is over budget and behind schedule',11);
 text(s,'MEASUREMENT CHECKPOINT  •  END OF WEEK 12',70,112,520,28,15,C.green,true);
 metric(s,'PLANNED VALUE','PKR 520K',70,150,220);metric(s,'EARNED VALUE','PKR 470K',315,150,220,C.gold);metric(s,'ACTUAL COST','PKR 500K',560,150,220,C.red);
 metric(s,'CPI','0.94',850,150,160,C.red);metric(s,'SPI','0.90',1035,150,160,C.red);
 box(s,70,325,530,230,'#F8E9E7');text(s,'− PKR 30K',100,355,470,58,38,C.red,true);text(s,'Cost variance: spending exceeds value earned',100,420,460,70,22,C.dark,true);
 box(s,650,325,545,230,'#F8E9E7');text(s,'− PKR 50K',680,355,485,58,38,C.red,true);text(s,'Schedule variance: delivered work trails the plan',680,420,470,70,22,C.dark,true);footer(s);
}

// 12 exact source content: quality management plan
{
 const s=base();title(s,'Quality Management Plan – PakistanOne',12);
 const pairs=[
  ['Quality Objectives','Define goals for reliability, usability, security, and performance.'],
  ['Quality Standards','Follow development standards for Flutter, Node.js, MongoDB, APIs, and secure authentication.'],
  ['Quality Assurance Activities','Requirement reviews, design reviews, code reviews, and process monitoring.'],
  ['Quality Control Activities','Testing, defect identification, bug fixing, and verification.'],
  ['Testing Strategy','Unit testing, integration testing, API testing, and system testing.'],
  ['Quality Metrics','Measure quality using Defect Density and Test Coverage.'],
  ['Process Improvement Plan','Use Pareto Analysis to identify major defect causes and prioritize improvements.']
 ];
 pairs.forEach((p,i)=>{const col=i<4?0:1,row=i<4?i:i-4;const x=70+col*575,y=140+row*124,w=535;box(s,x,y,w,104,i%2===0?C.white:'#E4F3EB');text(s,p[0],x+20,y+12,w-40,28,17,C.green,true);text(s,p[1],x+20,y+42,w-40,52,17,C.dark,false);});
 footer(s);
}

// 13 exact source content: quality metrics table and Pareto chart
{
 const s=base();title(s,'QUALITY METRICES TABLE',13);
 text(s,'Project',70,120,90,24,14,C.muted,true);text(s,'PakistanOne',160,120,160,24,15,C.dark,true);
 text(s,'Project #',340,120,90,24,14,C.muted,true);text(s,'FYP-01',430,120,100,24,15,C.dark,true);
 text(s,'Project Manager',550,120,125,24,14,C.muted,true);text(s,'Warda, Fatima, Alaina, Maryam',675,120,260,24,15,C.dark,true);
 text(s,'Sponsor',950,120,80,24,14,C.muted,true);text(s,'COMSATS University Abbottabad',1030,120,200,34,14,C.dark,true);
 const xs=[70,130,330,555,630,825,1055],ws=[60,200,225,75,195,230,155];
 const hdr=['ID','Critical Success Criteria','Potential Quality Metric','Priority','Metric Target','Action Plan',''];
 const rows=[
  ['QM-01','Application should work reliably with minimum failures','Defect Density (Number of defects identified during testing)','High','Critical defects should be reduced before final deployment','Analyze defects, fix issues, perform regression testing',''],
  ['QM-02','All major PakistanOne modules should meet requirements','Test Coverage (Percentage of requirements covered by test cases)','High','At least 90% coverage of major functionalities','Add missing test cases and verify module functionality','']
 ];
 hdr.slice(0,6).forEach((h,i)=>{box(s,xs[i],170,ws[i],54,C.green,'rect',C.green);text(s,h,xs[i]+5,178,ws[i]-10,38,13,C.white,true,'center');});
 rows.forEach((r,ri)=>r.slice(0,6).forEach((v,i)=>{const y=224+ri*118;box(s,xs[i],y,ws[i],118,ri===0?C.white:'#E4F3EB','rect',C.line);text(s,v,xs[i]+6,y+7,ws[i]-12,104,i===0?14:13,C.dark,i===0,'center');}));
 text(s,'Pareto chart',540,478,250,30,18,C.green,true);
 s.images.add({blob:await blob('C:/FYP/PakistanOne/.codex-work/source-slide-assets/word/media/image1.png'),contentType:'image/png',fit:'contain',position:{left:410,top:508,width:600,height:165},alt:'Pareto chart'});
 footer(s);
}

// 14 exact source content: human resource management
{
 const s=base();title(s,'Human Resource Management Plan – PakistanOne',14);
 text(s,'RACI MATRIX',70,120,300,28,18,C.green,true);
 const heads=['Activity','Alaina','Maryam','Fatima','Warda','Supervisor'];const widths=[350,125,125,125,125,150];let x=70;
 heads.forEach((h,i)=>{box(s,x,155,widths[i],44,C.green,'rect',C.green);text(s,h,x+5,160,widths[i]-10,32,14,C.white,true,'center');x+=widths[i];});
 const raci=[['Backend & Database Development','R','C','C','C','I'],['Module Development','R','R','R','R','I'],['UI/UX & Documentation','C','R','R','R','I'],['Testing & Bug Fixing','R','R','R','R','A'],['Final Review & Approval','I','I','I','I','A']];
 raci.forEach((r,ri)=>{let xx=70;r.forEach((v,i)=>{box(s,xx,199+ri*43,widths[i],43,ri%2===0?C.white:'#E4F3EB','rect',C.line);text(s,v,xx+5,204+ri*43,widths[i]-10,32,14,C.dark,i===0,'center');xx+=widths[i];});});
 box(s,70,438,545,190,C.white);text(s,'2. Resource Management Plan',90,450,505,30,18,C.green,true);
 ['Assign tasks according to team members\' technical expertise.','Distribute workload according to project modules.','Monitor progress through meetings and milestone reviews.','Use GitHub for collaboration and version control.','Resolve technical issues through team coordination.'].forEach((v,i)=>text(s,'• '+v,90,486+i*27,505,26,15,C.dark));
 box(s,665,438,545,190,'#E4F3EB');text(s,'3. Team Development Strategy',685,450,505,30,18,C.green,true);
 ['Conduct weekly progress meetings.','Perform peer code reviews for quality improvement.','Share knowledge about Flutter, Node.js, MongoDB, APIs, and testing.','Encourage communication and teamwork.','Use feedback sessions to improve performance.'].forEach((v,i)=>text(s,'• '+v,685,486+i*27,505,26,15,C.dark));
 footer(s);
}

const notes = [
`Assalam-o-Alaikum. We are presenting the Software Project Management Plan for PakistanOne. We are acting as the project-management team seeking approval for a practical plan. I will cover the charter and foundation, scope, schedule and cost management before handing over to my teammates.`,
`Before defining the plan, I identified the management problem: citizens use disconnected sources for education, health, government and daily-life information. As project manager, I translated that need into a controlled Android project. The technology choices affect scope, estimates, required skills, risks and schedule.`,
`The charter formally authorizes PakistanOne and gives me authority to coordinate delivery. The project runs for 24 weeks, targets at least 11 modules, a 95 percent test-pass rate, API response within three seconds and no critical defects at acceptance. The cost baseline is PKR 1.05 million; with management reserve, the total authorized budget is PKR 1.15 million. I can assign work, manage the schedule, accept internal packages, monitor risks and escalate baseline changes.`,
`I selected a balanced matrix because our three-person team retains specialist responsibilities while supporting work across modules. The culture is collaborative, transparent, adaptable and quality-conscious. Hybrid Scrumban fits because authorization, architecture and baselines need predictive control, while development benefits from iteration. This two-week sprint connects authentication to the dashboard; work is done only when reviewed, tested, documented, merged and demonstrated.`,
`I established the scope baseline so the sponsor and team share the same delivery boundary. The approved services are in scope; banking transactions, desktop, iOS and AI recommendations are excluded from release one. Any request affecting time, cost or deliverables goes through formal change control.`,
`I decomposed the project into a three-level, deliverable-oriented WBS. Level one is PakistanOne, level two groups control areas, and level three contains 12 work packages. The WBS drives ownership, activities, duration, cost and monitoring. Work outside the WBS requires an approved change.`,
`The WBS Dictionary explains how a package is executed and accepted. This authentication package is owned by me, lasts three weeks and costs PKR 85,000. Its output is a tested authentication API. The complete SPMP contains six detailed entries, exceeding the assignment minimum of five.`,
`I converted the WBS into 14 activities and sequenced them by dependency. A through L form the 24-week critical path. M starts after D and covers test planning; N starts after J and covers presentation preparation. A delay greater than three working days on the critical path triggers formal review and corrective action.`,
`The Gantt chart converts the network into a calendar plan. Key approvals occur at Weeks 1, 6, 10, 13, 20, 22, 23 and 24. I control the schedule through weekly updates, task-board and milestone reviews, resource reallocation and scope reprioritization where needed.`,
`I used bottom-up estimating, expert judgement, analogous estimates and reserve analysis. Twelve work packages total PKR 1.01 million. A PKR 40,000 contingency reserve creates a PKR 1.05 million cost baseline. A separate PKR 100,000 management reserve requires sponsor authorization and produces a PKR 1.15 million total budget.`,
`At the end of Week 12, planned value was PKR 520,000, earned value PKR 470,000 and actual cost PKR 500,000. CV is negative PKR 30,000 and CPI is 0.94, so we are over budget. SV is negative PKR 50,000 and SPI is 0.90, so we are behind schedule. I would investigate the causes, prioritize critical-path work, reduce avoidable expenditure and prepare corrective action. That completes my assigned areas: charter, scope, schedule and cost management.`,
``,
``,
``,
`As Project Manager, I created a communication plan so every stakeholder receives the right information at the right time. We held weekly supervisor meetings, daily team coordination through WhatsApp and GitHub, milestone presentations for the committee, and collected user feedback during testing. If any issue couldn't be solved within the team, it was escalated to the supervisor and then the FYP committee.`,
`As Project Manager, I identified project risks, prioritized them based on probability and impact, and prepared response strategies. High-risk items received mitigation plans, such as fallback mechanisms for APIs and shared API contracts for integration. Resource risks were managed through documentation, time buffers, and workload sharing to keep the project on schedule.`,
`PakistanOne is managed through integrated baselines and control processes. The next step is to complete the planned modules and prepare the platform for public deployment.`
];
// 15 communication management
{
 const s=base();title(s,'Communication Management Plan',15);
 const items=[
  'Weekly meeting with Supervisor to discuss progress and blockers.',
  'Daily WhatsApp/GitHub updates among team members.',
  'Milestone presentations to FYP Committee.',
  'End-user feedback collected during MVP testing.'
 ];
 items.forEach((v,i)=>{const y=150+i*94;box(s,70,y,830,70,i%2===0?C.white:'#E4F3EB');text(s,v,100,y+12,770,46,20,C.dark,true);});
 box(s,960,150,250,352,C.dark);text(s,'ESCALATION',990,180,190,34,18,C.gold,true,'center');
 ['Team','Supervisor','FYP Committee'].forEach((v,i)=>{box(s,995,240+i*88,180,54,i===2?C.green:C.white);text(s,v,1007,248+i*88,156,38,18,i===2?C.white:C.dark,true,'center');if(i<2)text(s,'↓',1065,292+i*88,40,28,20,C.gold,true,'center');});
 text(s,'Escalation: Team → Supervisor → FYP Committee.',70,560,1140,46,22,C.green,true,'center');footer(s);
}

// 16 risk management
{
 const s=base();title(s,'Risk Management Plan',16);
 const risks=[
  'GPS/Maps API failure → Manual fallback + caching.',
  'Team member unavailable → Time buffer + task redistribution.',
  'Module integration mismatch → Shared API contracts & early integration testing.',
  'Web scraping/API downtime monitored with backup plan.'
 ];
 risks.forEach((r,i)=>{const y=150+i*108;box(s,70,y,1140,82,i===2?'#F8E9E7':C.white);text(s,r,100,y+14,1080,48,20,i===2?C.red:C.dark,true);});footer(s);
}

// 17 conclusion
{
 const s=base();title(s,'Project discipline makes PakistanOne ready for deployment',17);
 text(s,'The plan integrates scope, schedule, cost, quality, risk and stakeholder management around one measurable delivery path.',70,145,1120,86,27,C.dark,true,'center');
 const stages=['Plan','Design','Build','Test','Deploy','Scale'];stages.forEach((v,i)=>{const x=70+i*190;box(s,x,315,140,76,i===5?C.green:C.white);text(s,v,x+10,332,120,42,21,i===5?C.white:C.dark,true,'center');if(i<5)text(s,'→',x+140,332,50,40,26,C.gold,true,'center');});
 box(s,245,470,790,96,'#E4F3EB');text(s,'Next: complete all planned service modules and prepare the platform for public deployment.',280,488,720,58,24,C.green,true,'center');
 footer(s);
}

pres.slides.items.forEach((s,i)=>{s.speakerNotes.textFrame.setText(notes[i]||'');s.speakerNotes.setVisible(true);});

await fs.mkdir(tmp+'/preview',{recursive:true});await fs.mkdir(tmp+'/layout',{recursive:true});
for(const [i,s] of pres.slides.items.entries()){
 const stem=`slide-${String(i+1).padStart(2,'0')}`;
 const png=await pres.export({slide:s,format:'png',scale:1});await fs.writeFile(`${tmp}/preview/${stem}.png`,new Uint8Array(await png.arrayBuffer()));
 const lay=await s.export({format:'layout'});await fs.writeFile(`${tmp}/layout/${stem}.json`,await lay.text());
}
const pptx=await PresentationFile.exportPptx(pres);await pptx.save(out);
console.log(out);
