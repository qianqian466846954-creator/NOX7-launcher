/* White Lily — eye motion • 4096 master • 30fps. Root is the absolute 制作_v01 path.
   Both original-resolution stacks register to [1080,1820] and hold 26 states:
   state 0 transparent/open; state 25 closed. Source frames never affect the base plate. */
function addEyes(c,root) {
    if (c.width !== 4096 || c.height !== 4096 || Math.abs(c.frameRate - 30) > .001)
        throw Error("addEyes requires 4096 × 4096 @ 30.");
    var group = app.project.items.addFolder("Baili • Eye relief / 眼部序列");
    var timings = [
        [0,25], [480,25], [497,25],
        [498,24], [499,23], [500,21], [501,18], [502,15], [503,11],
        [504,8], [505,5], [506,3], [507,2], [508,1], [509,0],
        [540,0], [541,5], [542,15], [543,23], [544,25], [545,25],
        [546,21], [547,14], [548,8], [549,4], [550,2], [551,1], [552,0], [569,0],
        [649,0], [650,5], [651,15], [652,23], [653,25], [654,25], [655,21],
        [656,14], [657,8], [658,4], [659,2], [660,1], [661,0], [749,0]
    ];
    function addStack(sub,title) {
        var source = new File(root+"/眼部/"+sub+"/"+sub+"_000.png");
        if (!source.exists) throw Error("Missing eye stack: "+source.fsName);
        var opts = new ImportOptions(source);
        opts.sequence = true;
        opts.forceAlphabetical = false;
        var clip = app.project.importFile(opts);
        clip.parentFolder = group;
        clip.mainSource.conformFrameRate = 30;
        if (clip.mainSource.hasAlpha) clip.mainSource.alphaMode = AlphaMode.STRAIGHT;
        if (Math.round(clip.duration * 30) !== 26) throw Error("Expected 26 eye poses: "+sub+" got "+clip.duration*30);
        var l = c.layers.add(clip);
        l.name = title;
        l.comment = "时间重映射为眼睑闭合度。源帧 0 全睁，25 闭合。双层对应关键帧一起移动。";
        l.property("ADBE Transform Group").property("ADBE Anchor Point").setValue([0,0]);
        l.property("ADBE Transform Group").property("ADBE Position").setValue([1080,1820]);
        l.timeRemapEnabled = true;
        l.outPoint = c.duration;
        var remap = l.property("ADBE Time Remapping");
        var k;
        for (k=remap.numKeys; k>1; k--) remap.removeKey(k);
        for (k=0;k<timings.length;k++) remap.setValueAtTime(timings[k][0]/30,timings[k][1]/30);
        for (k=1;k<=remap.numKeys;k++) remap.setInterpolationTypeAtKey(k,KeyframeInterpolationType.HOLD,KeyframeInterpolationType.HOLD);
        return l;
    }
    return [addStack("Lid","白璃 • 眼睑与下眼缘"),addStack("Lash","白璃 • 睫毛与眼线")];
}
