(function(){
var r=File($.fileName).parent.parent.fsName,p=app.project;
var f=File(r+'/核验/build.log');f.encoding='UTF-8';f.open("w");f.lineFeed="Unix";
function note(s){f.writeln(s)}function find(s){for(var i=1;i<=p.numItems;i++){var a=p.item(i);if(a.name.indexOf(s)===0)return a}throw Error(s)}
function load(p){var a=File(r+'/工程/'+p);a.open('r');var d=eval('('+a.read()+')');a.close();return d}
app.beginSuppressDialogs();
try{
if(!p.file||p.file.fsName!==r+'/工程/source.aep')throw Error('guard');
var ring=find('03a   |'),hair=find('04a   |'),a=load('curves.json'),times=[];
for(var n=0;n<180;n++)times.push((n+570)/30);
for(var j=0;j<3;j++){
 var l=ring.layer(3-j);l.transform.rotation.setValuesAtTimes(times,a[0][j]);l.transform.opacity.setValuesAtTimes(times,a[1][j]);
 note('HUD '+l.name+' '+a[0][j][0]+' '+a[0][j][179]);
}
for(var j=1;j<=hair.numLayers;j++){
 var l=hair.layer(j);if(l.name==='Neutral')continue;
 var fc=l.property('ADBE Effect Parade').property(1).property(3),v=[];
 for(var n=0;n<180;n++)v.push(fc.valueAtTime((570+(n+1)*179/180)/30,false));
 fc.setValuesAtTimes(times,v);note(l.name);
}
var seal=find('SealPlate'),mark=seal.layer(1),v=[];
for(var n=0;n<180;n++)v.push(540+a[2][n]);
mark.transform.rotation.setValuesAtTimes(times,v);
var logo=p.items.addComp('LogoLoop',840,840,1,6,30);var q=logo.layers.add(seal);q.startTime=-19;q.inPoint=0;q.outPoint=6;
var fg=find('IDLE_02'),full=fg.duplicate();full.name='PortraitSeal';var z=full.layers.add(logo);z.transform.position.setValue([285,1047]);z.transform.scale.setValue([50,50]);
var dna=find('DNAPlate');var cut=dna.layers.add(fg);cut.blendingMode=BlendingMode.SILHOUETE_ALPHA;
var path=File(r+'/工程/Wait.aep');
if(path.exists)throw Error('already exists');
p.save(path);
note("SUCCESS");
}catch(e){note("ERROR "+String(e)+" line "+String(e.line))}finally{f.close();app.endSuppressDialogs(false)}
})();
