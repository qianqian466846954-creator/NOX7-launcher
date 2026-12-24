(function(){
var r=File($.fileName).parent.parent.fsName,p=app.project;
if(!p.file||p.file.fsName!==r+'/工程/Wait.aep')return;
var f=File(r+'/工程/flow.json');f.open('r');var dat=eval('('+f.read()+')');f.close();
for(var j=1;j<=p.numItems;j++){
 var it=p.item(j);
 if(it.name==='SealPlate'){
 var rot=it.layer(1).transform.rotation;
 for(var k=0;k<180;k++)rot.setValueAtTime((570+k)/30,540+dat[k]);
 }
 if(it.name==='LogoLoop')it.name='LogoFlow';
 if(it.name==='PortraitSeal')it.name='PairFlow';
}
p.save(File(r+'/工程/Flow.aep'));
})();
