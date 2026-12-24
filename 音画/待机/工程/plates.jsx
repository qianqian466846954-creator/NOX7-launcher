(function(){
var r=File($.fileName).parent.parent.fsName,src=File(r+'/工程/source.aep'),p=app.project;
var f=File(r+'/核验/plates.log');f.encoding="UTF-8";f.open("w");f.lineFeed="Unix";
function note(s){f.writeln(s)}
app.beginSuppressDialogs();
try{
if(p.numItems===0&&!p.file&&!p.dirty){app.open(src);p=app.project}
if(!p.file||p.file.fsName!==src.fsName)throw Error('guard');
function find(s){for(var i=1;i<=p.numItems;i++){var a=p.item(i);if(a.name.indexOf(s)===0)return a}throw Error(s)}
var ui=find('UI • 00'),idle=find('IDLE_01'),fg=find('IDLE_02'),mark=ui.layer(1);
for(var i=1;i<=p.numItems;i++){var a=p.item(i);if(a instanceof FootageItem&&a.file&&a.footageMissing)throw Error('missing '+a.file.fsName)}
for(var n=1;n<=idle.numLayers;n++)note(n+' '+idle.layer(n).name);
var t=749/30;
note('F749 '+mark.transform.position.valueAtTime(t,false).join(",")+' scale '+mark.transform.scale.valueAtTime(t,false).join(",")+' angle '+mark.transform.rotation.valueAtTime(t,false));
var s=ui.duplicate();s.name='SealPlate';s.width=s.height=840;
var l=s.layer(mark.index);l.solo=true;
function fix(prop,x){while(prop.numKeys>0)prop.removeKey(1);prop.setValue(x)}
var z=l.transform.scale.valueAtTime(t,false)[0]*2;
fix(l.transform.scale,[z,z]);fix(l.transform.position,[420,420]);
var type=ui.duplicate();type.name='TypePlate';type.layer(mark.index).enabled=false;
var paper=idle.duplicate();paper.name='PaperPlate';paper.layer(3).solo=true;
var dna=idle.duplicate();dna.name='DNAPlate';dna.layer(2).solo=true;dna.duration=48/30;
var plain=idle.duplicate();plain.name='WaitPlate';plain.layer(2).enabled=false;
function shot(c,t,name){c.saveFrameToPng(t,File(r+'/交付/'+name+'.png'));note(name)}
shot(s,t,'seal');shot(type,t,'type');shot(paper,0,'paper');shot(dna,0,'dna');
note("SUCCESS");
}catch(e){note("ERROR "+String(e)+" line "+String(e.line))}finally{f.close();app.endSuppressDialogs(false)}
})();
