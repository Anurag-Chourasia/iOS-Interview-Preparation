// The first 840 positions retain the original Q001–Q799, C01–C41 order.
// Modern questions are appended. Never infer a position from the filtered list.
const Recall = (() => {
  const key = "ios-prep-recall-v2", previous = "ios-prep-questions-v1";
  const ids = [...Array.from({length:799},(_,i)=>'Q'+String(i+1).padStart(3,'0')),
    ...Array.from({length:41},(_,i)=>'C'+String(i+1).padStart(2,'0')),
    ...Array.from({length:20},(_,i)=>'Q'+(800+i))];
  const blank = () => ({marks:"-".repeat(ids.length), schedule:{}, last:""});
  function validate(data) {
    if (!data || typeof data.marks !== "string" || !/^[dr-]{860}$/.test(data.marks) ||
        !(data.last==="" || ids.includes(data.last)) || !data.schedule ||
        typeof data.schedule!=="object" || Array.isArray(data.schedule)) return false;
    return Object.entries(data.schedule).every(([id,x])=>ids.includes(id) && Array.isArray(x) &&
      x.length===3 && x.every(Number.isSafeInteger) && x[0]>=0 && x[0]<9e15 &&
      x[1]>=0 && x[1]<=4 && x[2]>=0 && x[2]<10000000);
  }
  function legacy(s) {
    if (typeof s!=="string" || !/^[dr-]{840}$/.test(s)) throw Error();
    return {...blank(),marks:s.padEnd(ids.length,"-")};
  }
  function read() {
    const value=localStorage.getItem(key);
    if(value!==null) {
      const data=JSON.parse(value);
      if(!validate(data)) throw Error();
      return data;
    }
    const old=localStorage.getItem(previous);
    return old===null ? blank() : legacy(old);
  }
  function write(data) {
    if(!validate(data)) throw Error();
    localStorage.setItem(key,JSON.stringify(data));
  }
  function due(data,id) {
    const record=data.schedule[id];
    return record ? record[0]<=Date.now() : data.marks[ids.indexOf(id)]==="r";
  }
  function mark(data,id,choice) {
    const index=ids.indexOf(id);
    if(index<0) throw Error();
    const old=data.schedule[id]||[0,0,0];
    if(choice==="-") delete data.schedule[id];
    else {
      const pass=choice==="d";
      const now=Date.now();
      // Before the due time, only the first lapse can change the schedule.
      // Stage zero records that lapse even if the user toggles back to Done.
      if (now>=old[0] || (!pass && old[1]>0)) {
        const stage=pass ? Math.min(4,old[1]+1) : 0;
        const days=[1,1,3,7,14][stage];
        data.schedule[id]=[now+days*86400000,stage,old[2]+(pass?0:1)];
      }
    }
    data.last=id;
    data.marks=data.marks.slice(0,index)+choice+data.marks.slice(index+1);
  }
  return {ids,blank,read,write,mark,validate,legacy,due,key};
})();
