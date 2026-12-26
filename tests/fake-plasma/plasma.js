// A stand-in for Plasma's desktop scripting (tests/screens-test.sh). State: $FAKE_PLASMA/state.json; screens: $SCR.
// Like Plasma 6.8 it "crashes" when a script touches a panel's size, place or behaviour while the panel's screen is
// unplugged (KDE bug 529480), and it turns a list written as one text into a single entry (dock pins).
const fs=require('fs'),vm=require('vm');const F=process.env.FAKE_PLASMA+'/state.json';
let S=fs.existsSync(F)?JSON.parse(fs.readFileSync(F)):{next:1,screens:+(process.env.SCR||1),panels:[]};
if(process.env.SCR)S.screens=+process.env.SCR;
function cfg(o,store){o.currentConfigGroup=[];const g=()=>{let c=store;for(const k of o.currentConfigGroup){c.g[k]=c.g[k]||{k:{},g:{}};c=c.g[k];}return c;};
 o.readConfig=(k,d)=>{const v=g().k[k];return v===undefined?(d===undefined?"":d):(typeof d==="boolean"?String(v)==="true":Array.isArray(v)?v.join(","):v)};
 o.writeConfig=(k,v)=>{const a=v&&typeof v==='object'&&v.length!==undefined;if(k==='launchers'&&!a)v=[String(v).replace(/,/g,'\\,')];g().k[k]=(k==='launchers'||a)?Array.from(v):v};
 Object.defineProperty(o,'configKeys',{get:()=>Object.keys(g().k)});Object.defineProperty(o,'configGroups',{get:()=>Object.keys(g().g)});o.reloadConfig=()=>{};}
function W(p,w){const o={id:w.id,type:w.type,remove(){p.w=p.w.filter(x=>x!==w)}};Object.defineProperty(o,'index',{get:()=>p.w.indexOf(w),set:i=>{p.w=p.w.filter(x=>x!==w);p.w.splice(i,0,w)}});cfg(o,w.c);return o;}
function P(p){const o={id:p.id,remove(){S.panels=S.panels.filter(x=>x!==p)},widgets:()=>p.w.map(w=>W(p,w)),addWidget(t){const w={id:S.next++,type:t,c:{k:{},g:{}}};p.w.push(w);return W(p,w)}};
 for(const k of ['location','height','floating','hiding','lengthMode','alignment','offset','minimumLength','maximumLength','screen'])Object.defineProperty(o,k,{get:()=>{gone(p,k);return p.a[k]},set:v=>{if(k!=='screen')gone(p,k);p.a[k]=v}});cfg(o,p.c);return o;}
function gone(p,k){if(k!=='screen'&&k!=='location'&&p.a.screen>=S.screens){fs.appendFileSync(process.env.FAKE_PLASMA+'/crashes',`panel ${p.id}.${k}\n`);process.exit(139);}}
let out="";const known=["org.kde.plasma.weather","org.kde.plasma.quicklaunch","org.avola.center","org.avola.settings","org.avola.meters","org.avola.terminaltable","org.avola.plug"];
const ctx={print:x=>out+=x+"\n",gridUnit:18,knownWidgetTypes:known,desktopById:()=>null,screenGeometry:n=>({width:n>0&&n<S.screens?1440:2648,height:900}),
 Panel:function(){const p={id:S.next++,a:{screen:0,lengthMode:"fill"},c:{k:{},g:{}},w:[]};S.panels.push(p);return P(p)},panels:()=>S.panels.map(P)};
Object.defineProperty(ctx,'screenCount',{get:()=>S.screens});
try{vm.runInNewContext(process.argv[2],ctx)}catch(e){out+="THROWN "+e.stack}
fs.writeFileSync(F,JSON.stringify(S));console.log("s "+JSON.stringify(out));
