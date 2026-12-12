/* testmes 서버 모드: testmes-server(Node) 가 있으면 SQL Server(TESTDB)에 연결, 없으면(file://) 로컬 저장소 모드 유지 */
(function(w){const M=w.MES,P=M.P;
const J=async(url,body)=>{const r=await fetch(url,body?{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify(body)}:{});let j={};try{j=await r.json()}catch(e){}if(!r.ok){const e=new Error(j.error||('서버 오류 '+r.status));e.srv=1;throw e}return j};
const refresh=async()=>M.setData(await J('/api/tables')),U=()=>M.user;
const ex=async(proc,params)=>{await J('/api/exec',{proc,params});await refresh()};
const pkObj=(n,pk)=>Object.fromEntries(M.pks(n).map((k,i)=>[k,[].concat(pk)[i]]));
M.ready=(location.protocol=='file:'?Promise.reject(new Error('file')):refresh()).then(()=>{
 M.server=true;M.tx=fn=>fn();M.reset=()=>M.fail('서버 모드에서는 지원하지 않습니다 (DB에서 직접 관리)');M.restore=M.reset;
 M.ins=async(n,r)=>{M.chkFK(n,r);await J('/api/table/'+n,{op:'ins',row:r,user:U()});await refresh()};
 M.upd=async(n,pk,ch)=>{const o={...M.get(n,...[].concat(pk)),...ch};M.chkFK(n,o);await J('/api/table/'+n,{op:'upd',pk:pkObj(n,pk),row:ch,user:U()});await refresh()};
 M.del=async(n,pk)=>{if(n=='InputPlan')return ex('InputPlan_Delete',{PlanID:+[].concat(pk)[0]});M.refChk(n,M.get(n,...[].concat(pk)));await J('/api/table/'+n,{op:'del',pk:pkObj(n,pk)});await refresh()};
 P.planSave=p=>ex('InputPlan_Save',{PlanID:+p.PlanID||0,Plandate:p.PlanDate,Management:p.Management,Status:'계획수립',PlanQty:+p.PlanQty,ResultQty:0,EventTime:M.now(),EventUser:U()});
 P.lotCreate=async(pid,fac,line,max)=>{const b=new Set(M.T('Lot').map(l=>l.Lot));await ex('Lot_Create',{PlanID:pid,Factory:fac,Line:line,MaxLotQty:max,EventUser:U()});return M.T('Lot').filter(l=>!b.has(l.Lot)).map(l=>l.Lot)};
 P.lotDelete=(id,g)=>ex('Lot_Delete',{Lot:id,Gubun:g,EventUser:U()});
 P.invCreate=(wh,m,st,q)=>ex('MaterialInventory_Create',{WhereHouse:wh,Material:m,Status:st,Qty:q,EventUser:U()});
 P.move2=(m,q,wh,st)=>ex('MaterialMove_Moving2',{Material:m,Qty:q,MoveHouse:wh,MoveStatus:st,EventUser:U()});
 P.specSave=(id,list)=>ex('SpecResult_Save',{Lot:id,Seq:M.get('Lot',id).Seq,SpecInfo:list.map(x=>`${x.spec},${x.result},${x.judgment}`).join(';'),EventUser:U()});
 P.lotRun=async(id,rno,mach,dq,defs)=>{const j=P.judge(id);await ex('Lot_Process_Run',{Lot:id,RoutingNo:rno,Machine:mach||'',DefectQty:dq,DefectInfo:defs.filter(d=>d.qty>0).map(d=>`${d.defect},${d.qty}`).join(';'),EventUser:U()});return j};
 P.lotCancel=(id,seq)=>ex('Lot_Process_Cancel',{Lot:id,Seq:seq,EventUser:U()});
 P.lotStop=(id,al,r)=>ex('LotStop_Stop',{Lot:id,Seq:M.get('Lot',id).Seq,Alarm:al,StopReason:r,EventUser:U()});
 P.lotRelease=(sid,r)=>ex('LotStop_Release',{StopID:sid,ReleaseReason:r,EventUser:U()});
 P.machStop=(m,c,r)=>ex('MachineStop_Stop',{Machine:m,StopCode:c,StopReason:r,EventUser:U()});
 P.machRelease=(sid,r)=>ex('MachineStop_Release',{StopID:sid,ReleaseReason:r,EventUser:U()})
}).catch(e=>{if(e.message=='file'||/fetch|network/i.test(e.message)){M.server=false;return}
 document.addEventListener('DOMContentLoaded',()=>document.body.prepend(Object.assign(document.createElement('div'),{style:'background:#c62828;color:#fff;padding:12px 16px',textContent:'⚠ SQL Server 연결 오류: '+e.message})));throw e});
})(window);
