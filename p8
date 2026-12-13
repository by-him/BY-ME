  hist=uids.flatMap(u=>info(u).hist),avg=hist.length?Math.round(hist.reduce((a,b)=>a+b.score,0)/hist.length):0;
