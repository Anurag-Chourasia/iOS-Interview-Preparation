"use strict";
const $=id=>document.getElementById(id);
const cards=[...document.querySelectorAll("article>details")];
const topics=[...document.querySelectorAll("article")];
const fields=["search","topic","status","priority","level","experience"];
const savedFilters="ios-prep-filters-v2";
let memory=Recall.blank(), volatile=false;
function warn(){
  volatile=true;
  $("notice").textContent="Storage unavailable. Changes will last only for this visit.";
}
function sync(){
  if(!volatile)try{memory=Recall.read()}catch{warn()}
}
function persist(){try{Recall.write(memory)}catch{warn()}}
function normalize(s){
  return s.toLowerCase().replace(/[^a-z0-9]+/g," ").trim();
}
function words(s){return normalize(s).split(" ").filter(Boolean)}
const aliases={
 "arc":["Q005","Q031","Q006","Q004","Q034","Q051","Q052","Q594"],
 "automatic reference counting":["Q005","Q031","Q006"],
 "weak unowned":["Q004","Q051","Q052"],"struct class":["Q024","Q001"],
 "protocol class":["Q010","Q011"],"task task detached":["Q086"],
 "task detached":["Q086"],"sendable":["Q801","Q802","Q807"],
 "swift testing":["Q809"],"swiftdata":["Q808"],"swift data":["Q808"],
 "swift package manager":["Q811"],"swiftpm":["Q811"],"spm":["Q811"],
 "actor reentrancy":["Q082","Q818"],"solid":["Q661","Q662","Q663","Q664","Q665","Q666"],
 "async await":["Q079","Q080","Q087"],"async let":["Q806","Q080"],
 "two sum":["C01"],"combine":["Q150","Q177","Q178","Q179","Q180","Q205","Q787"],
 "some any":["Q816"],"any some":["Q816"],"oop pop":["Q011"],"di":["Q155","Q156","Q166","Q250"],
 "gcd":["Q061","Q062","Q063","Q070"],"cow":["Q018"],"mvvm":["Q152","Q790"],
 "main actor":["Q084","Q076"],"run loop":["Q813"],"metric kit":["Q814"]
};
const data=cards.map((c,i)=>{
  if(Recall.ids[i]!==c.id) throw Error("Question order changed");
  const headline=c.querySelector("summary").textContent.slice(4).trim();
  const concept=normalize(headline.split(" · ")[0]);
  const answer=c.querySelector(".answer>p").textContent;
  const follow=c.querySelector(".follow")?.textContent||"";
  const labels=normalize(concept+" "+c.dataset.key);
  const content=normalize(headline+" "+answer+" "+follow+" "+labels);
  const group=c.parentElement;
  const item={c,i,concept,labels,content,group,topic:normalize(group.querySelector("h2").textContent)};
  c.addEventListener("toggle",()=>{
    if(!c.open)return;
    if (!c.querySelector(".feedback")) {
      const link=document.createElement("a");
      link.className="feedback";
      link.textContent="Report an issue";
      link.setAttribute("aria-label","Report an issue with "+c.id);
      link.href="https://github.com/Anurag-Chourasia/iOS-Interview-Preparation/issues/new?template=correction.md&title="+encodeURIComponent("[Correction] "+c.id+" — ");
      c.querySelector(".answer").append(link);
    }
    const extra=c.querySelector("[data-example]");
    if(extra && !extra.firstChild) extra.append($(extra.dataset.example).content.cloneNode(true));
    if(group.hidden || c.hidden)return;
    sync(); memory.last=c.id; persist();
    $("resume").hidden=false;
    $("resume").textContent="Resume "+c.id;
    $("resume").href="#"+c.id;
  });
  for(const button of c.querySelectorAll("button")){
    button.onclick=()=>{
      sync();
      Recall.mark(memory,c.id,button.value);
      persist();
      filter();
      if(c.hidden)(cards.slice(i+1).find(el=>!el.hidden)?.querySelector("summary")||$("status")).focus();
    };
  }
  return item;
});
function rank(item,query){
  if(!query)return 1;
  const {c,i,concept,labels,content,topic}=item;
  const id=query.match(/^([qc]?)\s*0*(\d+)$/);
  if(id)return c.id===(id[1]==="c"?"C"+id[2].padStart(2,"0"):"Q"+id[2].padStart(3,"0"))?100:0;
  if(Object.hasOwn(aliases,query)) {
    const pos=aliases[query].indexOf(c.id);
    return pos===-1?0:200-pos;
  }
  if(concept===query)return 100;
  const terms=query.split(" ");
  const matches=s=>terms.every(w=>(" "+s+" ").includes(" "+w+" "));
  if(matches(labels))return 80;
  if(matches(content))return 60;
  if(matches(topic))return 40;
  if(matches(content+" "+topic))return 30;
  return terms.every(w=>w.length>=4 && content.includes(w))?10:0;
}
function filter(){
  const q=words($("search").value).filter(w=>!["vs","versus","and","between","difference","or"].includes(w)).join(" ");
  const state=$("status").value,topic=$("topic").value;
  let shown=0;
  const totals=new Map(),results=new Map();
  for(const group of topics){totals.set(group,[0,0,0]);results.set(group,[])}
  const dueNow=Recall.ids.filter(id=>Recall.due(memory,id));
  for(const item of data){
    const {c,i,group}=item;
    const mark=memory.marks[i], rec=memory.schedule[c.id];
    const due=dueNow.includes(c.id);
    const stats=totals.get(group);
    stats[0]++;if(mark==="d")stats[1]++;if(due)stats[2]++;
    if(c.dataset.state!==mark){
      c.dataset.state=mark;
      c.querySelectorAll("button").forEach(b=>b.setAttribute("aria-pressed",String(mark===b.value)));
    }
    c.querySelector(".when").textContent=rec?(due?"Due now":"Review "+new Date(rec[0]).toLocaleDateString())+
      (rec[2]?" · missed "+rec[2]+"×":""):"";
    const score=rank(item,q);
    const statusOK=!state || state===mark || (state==="due" && due) || (state==="weak" && rec?.[2]>=2);
    c.hidden=!score || !statusOK || (topic && group.id!==topic) ||
      ["priority","level","experience"].some(k=>$(k).value && $(k).value!==c.dataset[k]);
    if(!c.hidden){shown++;results.get(group).push([score,c])}
  }
  const ordered=[];
  for(const group of topics){
    const found=results.get(group).sort((a,b)=>b[0]-a[0]);
    group.hidden=!found.length;
    const [total,done,due]=totals.get(group);
    group.querySelector(".stats").textContent=done+" of "+total+" done · "+due+" due";
    if(!group.hidden){
      const sorted=found.map(x=>x[1]);
      const current=[...group.querySelectorAll(":scope>details:not([hidden])")];
      if(sorted.some((el,i)=>current[i]!==el))group.append(...sorted);
      ordered.push([found[0][0],group]);
    }
  }
  ordered.sort((a,b)=>b[0]-a[0]);
  const shownGroups=[...$("bank").querySelectorAll("article:not([hidden])")];
  if(ordered.some((x,i)=>shownGroups[i]!==x[1]))$("bank").append(...ordered.map(x=>x[1]));
  $("count").textContent=(shown?shown+" shown":"No matches. Clear filters or try a shorter search.")+
     " · "+memory.marks.split("d").slice(1).length+" done · "+(memory.marks.split("r").length-1)+" to review";
  $("due").textContent="Due today ("+dueNow.length+")";
  $("resume").hidden=!memory.last;
  $("resume").textContent="Resume "+memory.last;
  $("resume").href="#"+memory.last;
  $("more").textContent=["priority","level","experience"].some(id=>$(id).value)?"More filters · active":"More filters";
}
function input(){
  if(location.hash)history.replaceState(null,"",location.pathname+location.search);
  filter();
  try{sessionStorage.setItem(savedFilters,JSON.stringify(fields.map(id=>$(id).value)))}catch{}
}
function reset(){for(const id of fields)$(id).value=""}
function quick(id,value){reset();$(id).value=value;input()}
function jump(){
  const hash=location.hash.slice(1);
  if(hash==="top50"){reset();$("priority").value="Essential";filter();return}
  if(hash==="due"){reset();$("status").value="due";filter();return}
  const card=$(hash);
  if(!card||!card.matches("article, article>details"))return;
  reset();filter();
  if(card.matches("details")){
    card.open=true;
    card.querySelector("summary").focus({preventScroll:true});
  }
  requestAnimationFrame(()=>card.scrollIntoView());
}
$("clear").onclick=()=>{reset();input();$("search").focus()};
$("top50").onclick=()=>quick("priority","Essential");
$("daily").onclick=()=>quick("status","due");
$("resume").onclick=()=>{if(location.hash==="#"+memory.last)jump()};
fields.forEach(id=>$(id).addEventListener("input",input));
try{
 const previous=JSON.parse(sessionStorage.getItem(savedFilters));
 if(Array.isArray(previous))fields.forEach((id,i)=>$(id).value=previous[i]||"");
}catch{}
window.addEventListener("storage",()=>{sync();filter()});
window.addEventListener("pageshow",()=>{sync();filter()});
window.addEventListener("hashchange",jump);
sync();filter();jump();
function topVisibility(){ $("top").hidden=window.scrollY<450 }
window.addEventListener("scroll",topVisibility,{passive:true});
topVisibility();
