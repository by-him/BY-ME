+      '<small style="color:var(--mu);font-size:11px">'+(r.on?'داخل دلوقتي':(r.seen?ago(r.seen):'ولا مرة'))+'</small></div>').join('')+'</div>':'<div style="padding:8px 12px 12px;color:var(--mu);font-size:12px">مفيش حد هنا</div>')+'</details>';
+  $('#at-body').innerHTML=sec('دخلوا النهاردة',d.today,'g')+sec('امبارح',d.yest,'n')+sec('غايبين ٣ أيام أو أكتر',d.away,'r')+sec('عمرهم ما دخلوا',d.never,'n')
+}
+
+/* ───── استرجاع امتحان متمسوح ───── */
+function restorable(id){
+  const a=(D.archive||{})[id];
+  if(!a)return {ok:false,why:'مفيش نسخة محفوظة للامتحان ده'};
+  if(a.builtin)return {ok:true,builtin:true,a};
+  if(!a.qj)return {ok:false,why:'النسخة دي اتحفظت قبل ما الأسئلة تتسجل، فمينفعش ترجع كاملة'};
+  let qs;try{qs=JSON.parse(a.qj)}catch(e){return {ok:false,why:'الأسئلة المحفوظة مش سليمة'}}
+  if(!Array.isArray(qs)||!qs.length)return {ok:false,why:'مفيش أسئلة في النسخة المحفوظة'};
+  return {ok:true,a,qs}
+}
+function restorePlan(id){
+  const r=restorable(id);
+  if(!r.ok)return r;
+  if(r.builtin)return {ok:true,builtin:true,up:{['exams_meta/'+id+'/removed']:false,['exams_meta/'+id+'/removedAt']:null}};
+  const a=r.a,qs=r.qs,now=Date.now(),total=qs.reduce((x,q)=>x+(+q.pts||1),0);
+  const kind=a.kind||'mixed';
+  return {ok:true,up:{
+    ['exams_custom/'+id]:{title:a.title,desc:a.desc||'',kind:kind,layout:null,qj:a.qj,n:qs.length,total:total,createdAt:now,updatedAt:now,v:3},
+    ['exams_idx/'+id]:{title:a.title,desc:a.desc||'',kind:kind,n:qs.length,createdAt:now,updatedAt:now},
+    ['exams_meta/'+id]:{open:true,minutes:+a.minutes||null,lessons:(a.lessons&&a.lessons.length)?a.lessons:null,theme:a.theme||['#2d5bff','#1c3fc4'],icon:a.icon||null,desc:a.desc||null,opensAt:null,closesAt:null,autoDelete:true,removed:null,updatedAt:now}
+  }}
+}
+async function restoreExam(id){
+  const p=restorePlan(id);
+  if(!p.ok)return toast(p.why,'m');
+  try{await ref('').update(p.up);toast('الامتحان رجع','g');try{drawArchive()}catch(e){}}catch(e){toast('مقدرتش أرجّعه، جرّب تاني','m')}
+}
+(function(){
+  const wrap=()=>{
+    if(typeof drawArchive!=='function'||drawArchive.__rs)return;
+    const orig=drawArchive;
+    const f=function(){
+      const r=orig.apply(this,arguments);
+      try{
+        const host=$('#ar');
+        if(host)host.querySelectorAll('details.xc').forEach(dt=>{
+          if(dt.querySelector('[data-xrest]'))return;
+          const b=dt.querySelector('b');
+          const name=b?b.textContent:'';
+          const hit=(typeof allExams==='function'?allExams():[]);
+          let id=null;
