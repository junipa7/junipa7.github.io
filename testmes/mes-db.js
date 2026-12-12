/* testmes - MESDB(MSSQL) 구조를 localStorage 관계형 저장소로 재현. 테이블/PK/참조무결성/저장프로시저 이식 */
(function(w){
const K='testmes_db_v1',fm=d=>new Date(d-d.getTimezoneOffset()*6e4).toISOString().slice(0,19).replace('T',' '),now=()=>fm(new Date());
const addMin=(s,m)=>fm(new Date(+new Date(s.replace(' ','T'))+m*6e4)),dsec=(a,b)=>Math.round((new Date(b.replace(' ','T'))-new Date(a.replace(' ','T')))/1e3);
const DEF={Alarm:'Alarm|Name',BillOfMaterial:'Management|Seq#|Level#|Parents|Material|Process#|Qty#',Code:'KeyID|Code#|Name',Defect:'Defect|Name|Process#|SortSeq#',DefectResult:'Lot|Seq#|Defect|Qty#',
Employee:'Employee#|Name|Process#|Status',Factory:'Factory#|Name',Line:'Line#|Name',InputPlan:'PlanID#|PlanDate|Management|Status|PlanQty#|ResultQty#',LastSerial:'YearMonth|SerialType|MaxSerial#',
Lot:'Lot|Seq#|Factory#|Line#|Management|PlanID#|RoutingNo#|LotStatus|StartTime|PlanTime|EndTime|InputQty#|DefectQty#|CurrentQty#|PrevProcessTime',
LotStop:'StopID#|Lot|Seq#|Alarm|Status|StopTime|StopReason|StopWorker|LotStatus|ReleaseTime|ReleaseReason|ReleaseWorker',Machine:'Machine|Name|Factory#|Line#|Process#|CycleType|Cycle#|StopID#|Status',
MachineLoss:'SumDate|Machine|Loss|LossTime#',MachineStop:'StopID#|Machine|StopCode|Status|StopTime|StopReason|StopWorker|PrevStatus|ReleaseTime|ReleaseReason|ReleaseWorker',
Management:'Management|Name|Routing#|Customer|Memory|PCB|Lens|Battery|CPU|Screen|LotSize#',ManagementSpec:'Management|Process#|Spec#|Value|Min#|Max#',Material:'Material|Name|Type',
MaterialInventory:'WhereHouse|Material|Status|Qty#',MaterialMove:'MoveID#|MoveTime|Material|Qty#|WhereHouse|Status|MoveHouse|MoveStatus',Process:'Process#|Name|Work|Type|MachineFlag',
ProcessResult:'Lot|Seq#|RoutingNo#|Process#|RepeatSeq#|Work|PlanTime|InputTime|FinishTime|InputQty#|DefectQty#|ResultQty#|Machine|StopTime#',Routing:'Routing#|Name',
RoutingProcess:'RoutingNo#|Routing#|Process#|Work|PrevNo#|NextNo#|ReworkNo#|PlanLeadTime#',Spec:'Spec#|Name|Type|COMBO',SpecResult:'Lot|Seq#|Spec#|Result|Judgment',WhereHouse:'WhereHouse|Name|Type|Factory#|Line#'};
const PK={Alarm:'Alarm',BillOfMaterial:'Management,Seq',Code:'KeyID,Code',Defect:'Defect',DefectResult:'Lot,Seq,Defect',Employee:'Employee',Factory:'Factory',Line:'Line',InputPlan:'PlanID',LastSerial:'YearMonth,SerialType',Lot:'Lot',LotStop:'StopID',Machine:'Machine',MachineLoss:'SumDate,Machine,Loss',MachineStop:'StopID',Management:'Management',ManagementSpec:'Management,Process,Spec',Material:'Material',MaterialInventory:'WhereHouse,Material,Status',MaterialMove:'MoveID',Process:'Process',ProcessResult:'Lot,Seq',Routing:'Routing',RoutingProcess:'RoutingNo',Spec:'Spec',SpecResult:'Lot,Seq,Spec',WhereHouse:'WhereHouse'};
const ID={InputPlan:['PlanID',1],LotStop:['StopID',1000],MachineStop:['StopID',1],MaterialMove:['MoveID',1]};
const FK='BillOfMaterial.Management>Management,BillOfMaterial.Material>Material,Defect.Process>Process,InputPlan.Management>Management,Lot.Factory>Factory,Lot.Line>Line,Lot.Management>Management,Lot.PlanID>InputPlan,LotStop.Lot>Lot,LotStop.Alarm>Alarm,Machine.Factory>Factory,Machine.Line>Line,Machine.Process>Process,MachineStop.Machine>Machine,Management.Routing>Routing,ManagementSpec.Management>Management,ManagementSpec.Spec>Spec,MaterialInventory.WhereHouse>WhereHouse,MaterialInventory.Material>Material,ProcessResult.Lot>Lot,RoutingProcess.Routing>Routing,RoutingProcess.Process>Process,SpecResult.Spec>Spec,DefectResult.Defect>Defect'.split(',').map(s=>{const[a,t]=s.split('>'),[n,c]=a.split('.');return[n,c,t]});
const COLS={},NUM={};for(const n in DEF){COLS[n]=DEF[n].split('|').map(c=>c.replace('#',''));NUM[n]=new Set(DEF[n].split('|').filter(c=>c.endsWith('#')).map(c=>c.slice(0,-1)))}
let D;try{D=JSON.parse(localStorage.getItem(K))}catch(e){}if(!D)D=JSON.parse(JSON.stringify(w.MES_SEED));
const save=()=>{try{localStorage.setItem(K,JSON.stringify(D))}catch(e){}},T=n=>D[n]||(D[n]=[]),pks=n=>PK[n].split(','),key=(n,r)=>pks(n).map(k=>r[k]).join('|');
const fail=m=>{throw new Error(m)},find=(n,f)=>T(n).find(f),get=(n,...v)=>T(n).find(r=>pks(n).every((k,i)=>r[k]==v[i]));
const tx=fn=>{const s=JSON.stringify(D);try{const v=fn();save();return v}catch(e){D=JSON.parse(s);throw e}};
const user=()=>{try{return localStorage.getItem('testmes_user')||'SYSTEM'}catch(e){return'SYSTEM'}};
function chkFK(n,r){FK.filter(f=>f[0]==n).forEach(([,c,t])=>{if(r[c]===''||r[c]==null)return;if(!T(t).some(x=>x[pks(t)[0]]==r[c]))fail(`${n}.${c}=${r[c]} 는 ${t} 에 없습니다 (참조 무결성)`)})}
function ins(n,r,u){const row={};COLS[n].forEach(c=>{const v=r[c];row[c]=NUM[n].has(c)?(v===''||v==null?0:+v):(v??'')});const id=ID[n];if(id&&!row[id[0]])row[id[0]]=Math.max(id[1]-1,...T(n).map(x=>x[id[0]]))+1;
 if(T(n).some(x=>key(n,x)==key(n,row)))fail(`${n}: 중복 키 [${key(n,row)}]`);chkFK(n,row);row.EventTime=now();row.EventUser=u||user();T(n).push(row);return row}
function upd(n,pk,ch,u){const r=get(n,...[].concat(pk));if(!r)fail(n+': 대상 없음');const o={...r};for(const c in ch)if(COLS[n].includes(c)&&!pks(n).includes(c))o[c]=NUM[n].has(c)?+ch[c]:ch[c];chkFK(n,o);return Object.assign(r,o,{EventTime:now(),EventUser:u||user()})}
function refChk(n,r){if(r)FK.filter(f=>f[2]==n).forEach(([t,c])=>{if(T(t).some(x=>x[c]==r[pks(n)[0]]))fail(`${t} 에서 사용 중이라 삭제할 수 없습니다 (${n}=${r[pks(n)[0]]})`)})}
function del(n,pk){const r=get(n,...[].concat(pk));if(!r)return;refChk(n,r);D[n]=T(n).filter(x=>x!==r)}
const bomRoh=(m,f)=>T('BillOfMaterial').filter(b=>b.Management==m&&(get('Material',b.Material)||{}).Type=='ROH'&&f(b));
const fld=l=>find('WhereHouse',w=>w.Type=='현장창고'&&w.Factory==l.Factory&&w.Line==l.Line)||fail(`현장창고 없음 [Factory=${l.Factory}, Line=${l.Line}]`);
const P={
serial(t,u){const ym=now().slice(0,4)+now().slice(5,7),r=find('LastSerial',x=>x.YearMonth==ym&&x.SerialType==t),n=r?r.MaxSerial+1:1;r?r.MaxSerial=n:ins('LastSerial',{YearMonth:ym,SerialType:t,MaxSerial:n},u);return(t=='LOTID'?'L':'HP')+ym.slice(2)+String(n).padStart(4,'0')},
planSave(p,u){return tx(()=>{if(!get('Management',p.Management))fail('InputPlan_Save: 관리번호(기종)가 없습니다');const r=+p.PlanID&&get('InputPlan',+p.PlanID);
 return r?upd('InputPlan',r.PlanID,{PlanQty:p.PlanQty,Status:r.ResultQty>=p.PlanQty?'생산완료':r.Status},u):ins('InputPlan',{PlanDate:p.PlanDate,Management:p.Management,Status:'계획수립',PlanQty:p.PlanQty,ResultQty:0},u)})},
planQty(id,q,u){const p=get('InputPlan',id),rest=p.PlanQty-p.ResultQty;if(q>0&&rest<q)fail('투입계획 잔량 부족');const left=rest-q;upd('InputPlan',id,{ResultQty:p.ResultQty+q,Status:left<1?'투입완료':p.ResultQty+q==0?'계획수립':'투입진행'},u)},
lotCreate(pid,fac,line,max,u){return tx(()=>{const p=get('InputPlan',pid);if(!p)fail('Lot_Create: PlanID 없음');if(!get('Factory',fac))fail('Factory 없음');if(!get('Line',line))fail('Line 없음');const m=get('Management',p.Management),ns=T('RoutingProcess').filter(x=>x.Routing==m.Routing);
 if(!ns.length)fail(`Routing 없음 [Routing=${m.Routing}] — 마스터 > RoutingProcess 에 공정 흐름을 등록하세요`);let rest=p.PlanQty-p.ResultQty;if(rest<1)fail('투입잔량 부족');let cnt=Math.min(Math.floor(rest/m.LotSize),max),made=[];const first=Math.min(...ns.map(x=>x.RoutingNo)),lead=Math.max(...ns.map(x=>x.PlanLeadTime)),t=now();
 while(cnt-->0){const id=P.serial('LOTID',u),q=m.LotSize;ins('Lot',{Lot:id,Seq:1,Factory:fac,Line:line,Management:p.Management,PlanID:pid,RoutingNo:first,LotStatus:'생성',StartTime:t,PlanTime:addMin(t,lead),EndTime:'',InputQty:q,DefectQty:0,CurrentQty:q,PrevProcessTime:t},u);rest-=q;P.planQty(pid,q,u);P.lotMat(id,'생성','%',u);made.push(id)}
 if(!made.length)fail('생성할 수 있는 Lot가 없습니다 (투입잔량 < LotSize)');return made})},
lotDelete(id,g,u){return tx(()=>{const del_=g=='DELETE',l=get('Lot',id);if(!l||l.LotStatus!=(del_?'생성':'취소'))fail(del_?'생성 상태의 Lot만 취소할 수 있습니다':'취소 상태의 Lot만 복원할 수 있습니다');
 upd('Lot',id,{LotStatus:del_?'취소':'생성',EndTime:del_?now():''},u);P.planQty(l.PlanID,del_?-l.InputQty:l.InputQty,u);P.lotMat(id,del_?'취소':'생성','%',u)})},
lotMat(id,st,proc,u){const l=get('Lot',id),raw=find('WhereHouse',w=>w.Factory==0)||fail('원자재창고(Factory=0) 없음'),f=fld(l),[a,b]=st=='취소'?[f,raw]:[raw,f];
 bomRoh(l.Management,x=>proc=='%'||x.Process==proc).forEach(x=>P.moving(x.Material,x.Qty*l.InputQty,a.WhereHouse,'정상',b.WhereHouse,'정상',u))},
procMat(id,seq,a,u){const l=get('Lot',id),pr=get('ProcessResult',id,seq);if(!pr||pr.Work!='완료')return;const f=fld(l);
 bomRoh(l.Management,x=>x.Process==pr.Process).forEach(x=>P.moving(x.Material,x.Qty*pr.InputQty,f.WhereHouse,a=='소진'?'정상':'취소',f.WhereHouse,a=='소진'?'소진':'정상',u))},
moving(m,q,wh,st,mh,ms,u){if(wh&&!get('WhereHouse',wh))fail('창고 없음 '+wh);if(!get('WhereHouse',mh))fail('이동창고 없음 '+mh);const cs=T('Code').filter(c=>c.KeyID=='MaterialMove.Status').map(c=>c.Name);if(!cs.includes(st)||!cs.includes(ms))fail('자재상태 코드 오류');
 const stock=['정상','폐기'].includes(st);if(stock){const v=get('MaterialInventory',wh,m,st);if(!v||v.Qty<q)fail(`재고 부족 [${wh} / ${m} / ${st} : ${v?v.Qty:0} < ${q}]`)}
 ins('MaterialMove',{MoveTime:now(),Material:m,Qty:q,WhereHouse:wh,Status:st,MoveHouse:mh,MoveStatus:ms},u);if(stock)P.inv(wh,m,st,-q,u);if(ms!='소진')P.inv(mh,m,ms,q,u)},
inv(wh,m,st,q,u){const r=get('MaterialInventory',wh,m,st);r?upd('MaterialInventory',[wh,m,st],{Qty:r.Qty+q},u):ins('MaterialInventory',{WhereHouse:wh,Material:m,Status:st,Qty:q},u)},
invCreate(wh,m,st,q,u){return tx(()=>{const h=get('WhereHouse',wh);if(!h||h.Type!='원자재창고')fail('자재입고는 원자재창고에만 가능합니다');if(q<1)fail('수량을 입력하세요');ins('MaterialMove',{MoveTime:now(),Material:m,Qty:q,WhereHouse:'',Status:'입고',MoveHouse:wh,MoveStatus:st},u);P.inv(wh,m,st,q,u)})},
move2(m,q,wh,st,u){return tx(()=>{const h=get('WhereHouse',wh),raw=find('WhereHouse',w=>w.Factory==0);if(!h||h.Type!='현장창고')fail('자재이동은 현장창고로만 가능합니다');if(q<1)fail('수량을 입력하세요');P.moving(m,q,raw.WhereHouse,st,wh,st,u)})},
judge(id){const l=get('Lot',id),n=get('RoutingProcess',l.RoutingNo),p=n&&get('Process',n.Process);if(!p||p.Type!='검사공정')return'OK';const s=T('SpecResult').filter(x=>x.Lot==id&&x.Seq==l.Seq);return!s.length?'ER':s.some(x=>x.Judgment=='NG')?'NG':'OK'},
specSave(id,list,u){return tx(()=>{const l=get('Lot',id),n=get('RoutingProcess',l.RoutingNo);list.forEach(x=>{if(!get('ManagementSpec',l.Management,n.Process,x.spec))fail(`기종사양에 없는 사양입니다 [${x.spec}]`);const r=get('SpecResult',id,l.Seq,x.spec);r?upd('SpecResult',[id,l.Seq,x.spec],{Result:x.result,Judgment:x.judgment},u):ins('SpecResult',{Lot:id,Seq:l.Seq,Spec:x.spec,Result:x.result,Judgment:x.judgment},u)})})},
mRun(m,p,wk){const r=get('Machine',m);if(!r)fail('설비 없음');if(r.Status=='STOP')fail('중지된 설비');if(r.Process!=p)fail('설비 공정 불일치');r.Status=wk=='완료'?'WAIT':'RUN'},
mCancel(m,rno){const n=get('RoutingProcess',rno),pv=n&&get('RoutingProcess',n.PrevNo);get('Machine',m).Status=(pv?pv.Work:'완료')=='시작'?'RUN':'WAIT'},
loss(m,l,sec){const d=now().slice(0,10),r=get('MachineLoss',d,m,l);r?r.LossTime+=sec:ins('MachineLoss',{SumDate:d,Machine:m,Loss:l,LossTime:sec})},
lotStatus(id,seq,rno,dq,t,u){const l=get('Lot',id),end=rno==99999;upd('Lot',id,{Seq:seq,RoutingNo:rno,LotStatus:end?'종료':'진행',EndTime:end?t:'',DefectQty:l.DefectQty+dq,CurrentQty:l.CurrentQty-dq,PrevProcessTime:t},u)},
lotRun(id,rno,mach,dq,defs,u){return tx(()=>{const n=get('RoutingProcess',rno),l=get('Lot',id);if(!n||!l)fail('Lot 또는 Routing 없음');const p=get('Process',n.Process);if(!['생성','진행'].includes(l.LotStatus))fail(`LOT 상태가 생성/진행이 아닙니다 [${l.LotStatus}]`);
 const fl=p.MachineFlag=='Y';if(fl){const m=get('Machine',mach);if(!m)fail('설비를 선택하세요');if(m.Status=='STOP')fail('중지된 설비입니다')}else mach='';if(dq>l.CurrentQty)fail('불량수량이 현재수량보다 큽니다');
 const t=now(),res=P.judge(id);if(res=='ER')fail('ER: 검사실적을 먼저 입력하세요');const rep=Math.max(0,...T('ProcessResult').filter(x=>x.Lot==id&&x.Process==n.Process&&x.Work==n.Work).map(x=>x.RepeatSeq))+1,rq=l.CurrentQty-dq,seq=l.Seq;
 defs.filter(d=>d.qty>0).forEach(d=>ins('DefectResult',{Lot:id,Seq:seq,Defect:d.defect,Qty:d.qty},u));
 ins('ProcessResult',{Lot:id,Seq:seq,RoutingNo:rno,Process:n.Process,RepeatSeq:rep,Work:n.Work,PlanTime:addMin(l.StartTime,n.PlanLeadTime),InputTime:l.PrevProcessTime,FinishTime:t,InputQty:l.CurrentQty,DefectQty:dq,ResultQty:rq,Machine:mach,StopTime:0},u);
 let lead=0;if(fl)P.mRun(mach,n.Process,n.Work);if(n.Work=='완료'){lead=dsec(l.PrevProcessTime,t);P.procMat(id,seq,'소진',u)}if(res=='NG')P.lotMat(id,'정상',n.Process,u);if(fl)P.loss(mach,'RUN',lead);
 rq==0?upd('Lot',id,{LotStatus:'종료',EndTime:t,DefectQty:l.DefectQty+dq,CurrentQty:0,PrevProcessTime:t},u):P.lotStatus(id,seq+1,res=='NG'?n.ReworkNo:n.NextNo,dq,t,u);return res})},
lotCancel(id,seq,u){return tx(()=>{const l=get('Lot',id);if(!l||l.Seq!=seq)fail('현재 Seq 불일치');if(!['생성','진행','종료'].includes(l.LotStatus))fail(`취소할 수 없는 상태입니다 [${l.LotStatus}]`);const ps=seq-1,pr=get('ProcessResult',id,ps);if(!pr)fail('취소할 이전 공정 실적이 없습니다');
 const fl=get('Process',pr.Process).MachineFlag=='Y',dq=-T('DefectResult').filter(x=>x.Lot==id&&x.Seq==ps).reduce((a,x)=>a+x.Qty,0);
 if(pr.Work=='완료')P.procMat(id,ps,'취소',u);if(pr.RepeatSeq>1)P.lotMat(id,'취소',pr.Process,u);if(fl){P.loss(pr.Machine,'RUN',dsec(pr.FinishTime,pr.InputTime));P.mCancel(pr.Machine,pr.RoutingNo)}
 ['DefectResult','SpecResult','ProcessResult'].forEach(t=>D[t]=T(t).filter(x=>!(x.Lot==id&&x.Seq==ps)));P.lotStatus(id,ps,pr.RoutingNo,dq,now(),u)})},
lotStop(id,alarm,reason,u){return tx(()=>{const l=get('Lot',id);if(!l||!['생성','진행'].includes(l.LotStatus))fail('생성/진행 상태의 Lot만 중지할 수 있습니다');if(!get('Alarm',alarm))fail('Alarm 없음');if((reason||'').length<5)fail('중지사유는 5글자 이상');
 ins('LotStop',{Lot:id,Seq:l.Seq,Alarm:alarm,Status:'중지',StopTime:now(),StopReason:reason,StopWorker:u||user(),LotStatus:l.LotStatus,ReleaseTime:'',ReleaseReason:'',ReleaseWorker:''},u);upd('Lot',id,{LotStatus:'중지'},u)})},
lotRelease(sid,reason,u){return tx(()=>{const s=find('LotStop',x=>x.StopID==sid&&x.Status=='중지');if(!s)fail('중지 이력 없음');if((reason||'').length<5)fail('해제사유는 5글자 이상');upd('LotStop',sid,{Status:'해제',ReleaseTime:now(),ReleaseReason:reason,ReleaseWorker:u||user()},u);upd('Lot',s.Lot,{LotStatus:s.LotStatus},u)})},
machStop(m,code,reason,u){return tx(()=>{const r=get('Machine',m);if(!r)fail('설비 없음');if(r.Status=='STOP')fail('이미 중지 상태입니다');if((reason||'').length<5)fail('중지사유는 5글자 이상');const s=ins('MachineStop',{Machine:m,StopCode:code,Status:'STOP',StopTime:now(),StopReason:reason,StopWorker:u||user(),PrevStatus:r.Status,ReleaseTime:'',ReleaseReason:'',ReleaseWorker:''},u);upd('Machine',m,{Status:'STOP',StopID:s.StopID},u)})},
machRelease(sid,reason,u){return tx(()=>{const s=find('MachineStop',x=>x.StopID==sid&&x.Status=='STOP');if(!s)fail('중지 이력 없음');if((reason||'').length<5)fail('해제사유는 5글자 이상');upd('MachineStop',sid,{Status:'RELEASE',ReleaseTime:now(),ReleaseReason:reason,ReleaseWorker:u||user()},u);upd('Machine',s.Machine,{Status:s.PrevStatus,StopID:0},u);P.loss(s.Machine,s.StopCode,dsec(s.StopTime,now()))})},
lotInfo(id){const l=get('Lot',id);if(!l)return null;const n=get('RoutingProcess',l.RoutingNo),p=n&&get('Process',n.Process),m=get('Management',l.Management),done=T('ProcessResult').filter(x=>x.Lot==id).sort((a,b)=>a.Seq-b.Seq),
 rest=l.RoutingNo==99999?[]:T('RoutingProcess').filter(x=>x.Routing==m.Routing&&x.RoutingNo>=l.RoutingNo).sort((a,b)=>a.RoutingNo-b.RoutingNo);
 return{lot:l,node:n,proc:p,mng:m,judge:n?P.judge(id):'-',defects:p?T('Defect').filter(d=>d.Process==p.Process).sort((a,b)=>a.SortSeq-b.SortSeq):[],
 steps:[...done.map(x=>({seq:x.Seq,process:x.Process,rep:x.RepeatSeq,work:x.Work,machine:x.Machine,plan:x.PlanTime,finish:x.FinishTime,inq:x.InputQty,dq:x.DefectQty,rq:x.ResultQty,done:1})),
 ...rest.map(x=>({seq:x.RoutingNo,process:x.Process,rep:1,work:x.Work,machine:'',plan:addMin(l.StartTime,x.PlanLeadTime),finish:'',inq:'',dq:'',rq:'',done:0,cur:x.RoutingNo==l.RoutingNo}))]}},
empReport(sd,ed){const rows=T('ProcessResult').filter(x=>x.Work=='완료'&&x.FinishTime>=sd&&x.FinishTime<=ed+' 99'),g={},tot={w:0,i:0,d:0,r:0,s:0},out=[];
 rows.forEach(x=>{const k=x.EventUser+'|'+x.Process,a=g[k]||(g[k]={u:x.EventUser,p:x.Process,w:0,i:0,d:0,r:0,s:0});a.w+=Math.floor(dsec(x.InputTime,x.FinishTime)/60);a.i+=x.InputQty;a.d+=x.DefectQty;a.r+=x.ResultQty;a.s+=x.StopTime?1:0});
 [...new Set(Object.values(g).map(a=>a.u))].sort().forEach(u=>{const s={w:0,i:0,d:0,r:0,s:0};Object.values(g).filter(a=>a.u==u).sort((a,b)=>a.p-b.p).forEach(a=>{out.push([u,a.p,a.w,a.i,a.d,a.r,a.s]);for(const k in s){s[k]+=a[k];tot[k]+=a[k]}});out.push([u,'인별합계',s.w,s.i,s.d,s.r,s.s])});
 out.push(['전체합계','인별합계',tot.w,tot.i,tot.d,tot.r,tot.s]);return out}};
w.MES={setData:d=>{D=d},chkFK,refChk,T,get,find,ins,upd,del,tx,P,COLS,NUM,PK,FK,now,addMin,fail,pks,key,get user(){return user()},set user(v){try{localStorage.setItem('testmes_user',v)}catch(e){}},
 dump:()=>JSON.stringify(D),restore:s=>{D=JSON.parse(s);save()},reset:()=>{D=JSON.parse(JSON.stringify(w.MES_SEED));save()}};
})(window);
