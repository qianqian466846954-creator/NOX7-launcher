(function(){
var r=File($.fileName).parent.parent.fsName,p=app.project;
var f=File(r+'/核验/inspect.log');f.encoding='UTF-8';f.open("w");f.lineFeed="Unix";f.writeln(p.file.fsName);
if(p.file && p.file.fsName===r+'/工程/Wait.aep'){
 for(var i=1;i<=p.numItems;i++){var it=p.item(i); if(it.name==='DNAPlate'){
 for(var n=1;n<=it.numLayers;n++)f.writeln(it.layer(n).name+' '+it.layer(n).solo);
 it.layer(1).solo=true;it.saveFrameToPng(0,File(r+'/核验/dnaCut.png'));
 }}}
f.close()})();
