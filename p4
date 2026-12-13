  if(aid){const el=document.getElementById(aid);if(el&&el!==document.activeElement){try{if(aval!=null&&'value' in el&&el.value!==aval)el.value=aval;el.focus();if(asel!=null&&'setSelectionRange' in el)el.setSelectionRange(asel,asel)}catch(e){}}}
 }
 
@@ -2193,6 +2193,172 @@
   },()=>{ if($('#fl-list'))$('#fl-list').innerHTML='<div style="padding:16px;color:var(--mu);font-size:12px">مش عارف أقرا الإعدادات دلوقتي. الطلاب شغالين عادي بالمفاتيح الافتراضية.</div>' })
 }
 
+
+/* ───── تصدير الدرجات: شيت واحد يفتح في إكسل ───── */
+function csvCell(v){
+  const t=String(v==null?'':v);
+  return /[",\n;]/.test(t)?'"'+t.replace(/"/g,'""')+'"':t
+}
+function csvData(){
+  const uids=allUids(),exams=[],seen={},rows=[];
+  uids.forEach(u=>info(u).hist.forEach(h=>{const k=String(h.exId||gTitle(h));if(!seen[k]){seen[k]=1;exams.push({k,t:gTitle(h)})}}));
+  exams.sort((a,b)=>a.t.localeCompare(b.t,'ar'));
+  uids.forEach(u=>{
+    const i=info(u),best={};
+    i.hist.forEach(h=>{const k=String(h.exId||gTitle(h)),v=+h.score;if(!isFinite(v))return;if(best[k]==null||v>best[k])best[k]=v});
+    const vals=Object.values(best);
+    rows.push({name:i.name,code:(i.s&&i.s.code)||'',best,avg:vals.length?Math.round(vals.reduce((a,b)=>a+b,0)/vals.length):null,n:vals.length});
+  });
+  rows.sort((a,b)=>String(a.name).localeCompare(String(b.name),'ar'));
+  return {exams,rows}
+}
+function csvText(){
+  const d=csvData();
+  const head=['الطالب','الكود'].concat(d.exams.map(e=>e.t)).concat(['المتوسط','عدد الامتحانات']);
+  const lines=[head.map(csvCell).join(',')];
+  d.rows.forEach(r=>{
+    const line=[r.name,r.code].concat(d.exams.map(e=>{const v=r.best[e.k];return v==null?'':Math.round(v)}))
+      .concat([r.avg==null?'':r.avg,r.n]);
+    lines.push(line.map(csvCell).join(','))
+  });
+  return '\ufeff'+lines.join('\r\n')+'\r\n'
+}
+function csvName(){
+  const t=new Date(),p=n=>(n<10?'0':'')+n;
+  return 'byhim-grades-'+t.getFullYear()+'-'+p(t.getMonth()+1)+'-'+p(t.getDate())+'.csv'
+}
+function csvSave(){
+  const txt=csvText();
+  try{
+    const blob=new Blob([txt],{type:'text/csv;charset=utf-8'});
+    const url=URL.createObjectURL(blob);
+    const a=document.createElement('a');
+    a.href=url;a.download=csvName();
+    document.body.appendChild(a);a.click();
+    setTimeout(()=>{try{URL.revokeObjectURL(url);a.remove()}catch(e){}},1500);
+    toast('الملف اتنزّل','g')
+  }catch(e){toast('المتصفح منع التنزيل','m')}
+}
+(function(){
+  const wrap=()=>{
+    if(typeof drawExams!=='function'||drawExams.__csv)return;
+    const orig=drawExams;
+    const f=function(){
+      const r=orig.apply(this,arguments);
+      try{
+        const box=$('#pn-exams'),xbi=$('#xbi',box||document);
