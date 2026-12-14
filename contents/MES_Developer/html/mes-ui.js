/* testmes 공용 UI: 메뉴, 표 편집기(DB 테이블 직결), 공통 위젯 */
(function(w){
const M=w.MES,$=s=>document.querySelector(s);
function h(t,a={},...c){const e=document.createElement(t);let v;for(const k in a){if(k=='value')v=a[k];else if(k.startsWith('on'))e[k]=a[k];else e.setAttribute(k,a[k])}c.flat(9).forEach(x=>e.append(x==null?'':x));if(v!==undefined)e.value=v;return e}
const dd=(o,v,f)=>h('select',{value:v,onchange:e=>f(e.target.value)},o.map(x=>Array.isArray(x)?h('option',{value:x[0]},x[1]):h('option',{value:x},x)));
const inp=(v,f,a={})=>h('input',{value:v,onchange:e=>f(e.target.value),...a}),btn=(t,f,c)=>h('button',{onclick:f,class:c||''},t);
const toast=s=>{let t=$('#t');t.textContent=s;t.style.display='block';clearTimeout(toast.i);toast.i=setTimeout(()=>t.style.display='none',3200)};
const run=async f=>{try{return await f()}catch(e){toast('⚠ '+e.message)}};
const tb=(heads,rows,o={})=>h('div',{class:'sc'},h('table',{},h('tr',{},heads.map(x=>h('th',{},x))),rows.map((r,i)=>h('tr',{class:o.cls?o.cls(i):'',onclick:()=>o.on&&o.on(i)},r.map(c=>h('td',{},c))))));
const PAGES=[['index','기준정보'],['process','공정Master'],['management','기종생성'],['mnginfo','기종정보조회'],['mngspec','기종사양'],['bom','BOM정보'],['plan','투입계획'],['lot','LOT생성'],['result','생산실적입력'],['inspection','검사실적입력'],['lotstop','중지실적입력'],['warehousing','자재입고'],['machinestop','설비중지입력'],['employee','작업자별생산실적'],['master','DB마스터'],['analysis','원본 분석']];
const q=new URLSearchParams(location.search);
function page(id,title){document.title='MES Developer - '+title;document.body.append(h('nav',{},PAGES.map(([f,t])=>h('a',{href:f+'.html',class:f==id?'on':''},t)),h('span',{class:'m',style:'margin-left:auto;padding:9px 12px;white-space:nowrap'},M.server?'🗄 SQL Server (TESTDB)':'💾 로컬 저장소')),h('main',{id:'main'},h('h1',{},title)),h('div',{id:'t'}));return $('#main')}
function grid(b,n,o={}){const cols=o.cols||M.COLS[n],rows=[],box=h('div',{class:'sc'});let sl=null;const pk=M.pks(n),ro=o.ro||[];
 const load=()=>{rows.length=0;M.T(n).forEach(r=>rows.push({...r,_o:r}))},chg=(r,c,v)=>{r[c]=M.NUM[n].has(c)?(v===''?'':+v):v;r._c=1;o.auto&&o.auto(r,c);draw()};
 const draw=()=>box.replaceChildren(h('table',{},h('tr',{},h('th'),cols.map(c=>h('th',{},(o.hd||{})[c]||c))),rows.filter(r=>!o.flt||o.flt(r)).map(r=>h('tr',{class:(r._d?'del ':'')+(r===sl?'sel':''),onclick:()=>{sl=r;o.onsel&&o.onsel(r);draw()}},
  h('td',{},h('button',{class:'x',onclick:e=>{e.stopPropagation();r._d=!r._d;draw()}},r._d?'↺':'✕')),
  cols.map(c=>{const op=(o.opts||{})[c],ol=typeof op=='function'?op(r):op,fix=ro.includes(c)||(pk.includes(c)&&!r._n);return h('td',{},fix?String(r[c]??''):ol?dd(ol.includes('')?ol:['',...ol],r[c]??'',v=>chg(r,c,v)):h('input',{value:r[c]??'',onchange:e=>chg(r,c,e.target.value)}))})))));
 const sv=async()=>{let ok=0,er=[];for(const r of rows){try{const d={};cols.forEach(c=>d[c]=r[c]);if(r._n&&!r._d){await M.tx(()=>o.ins?o.ins(d):M.ins(n,d))}else if(r._d&&!r._n){await M.tx(()=>o.del?o.del(r._o):M.del(n,pk.map(k=>r._o[k])))}else if(r._c&&!r._d){await M.tx(()=>o.upd?o.upd(d):M.upd(n,pk.map(k=>r._o[k]),d))}else continue;ok++}catch(e){er.push(e.message)}}load();draw();toast(er.length?`저장 ${ok}건, 실패 ${er.length}건: ${er[0]}`:`저장 완료 (${ok}건)`);o.after&&o.after()};
 b.append(h('div',{class:'bar'},btn('+ 추가',()=>{rows.push({...(o.def?o.def():{}),_n:1,_c:1});draw()},'s'),btn('조회',()=>{load();draw()},'s'),btn('저장',sv),h('span',{class:'m'},'✕=삭제표시 · 저장 시 PK/참조 무결성 검사')),box);load();draw();return{draw,load,rows,get sel(){return sl}}}
w.MES.ui={h,dd,inp,btn,toast,run,tb,page,grid,q,$};
})(window);
