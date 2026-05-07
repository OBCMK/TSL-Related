#Version 7
#BeginDescription



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
Unit(1,"mm");

if(_bOnInsert){
	_Pt0 = getPoint(T("Select an insert point"));
	_Beam.append(getBeam(T("Select a beam")));
	
	return;
}

if( _Beam.length() == 0 ){eraseInstance(); return;}

Beam bm = _Beam[0];
Vector3d vCut;

if( _Map.hasVector3d("vCut") ){
	vCut = _Map.getVector3d("vCut");
}
else{
	return;
}

Cut cut(_Pt0, vCut);
bm.addTool(cut);

setDependencyOnBeamLength(bm);


#End
#BeginThumbnail



#End
