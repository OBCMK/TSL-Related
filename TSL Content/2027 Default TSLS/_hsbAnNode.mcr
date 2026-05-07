#Version 8
#BeginDescription


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#FileState 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
Unit(1,"mm");

PropInt pIndex(1,-1,"Node_Index");
PropString pHandle(0,"","Handle");
double dSize = U(100);

// check groups during first execution
if (_bOnDbCreated) {
	// add to special group
	Group arGrps[] = _ThisInst.groups();
	if (arGrps.length()==0) {
		Group grp("aa");
		arGrps.append(grp);
	}
	for (int g=0; g<arGrps.length(); g++) {
		Group grp = arGrps[g];
		grp.setNamePart(0,"AM");
		grp.addEntity(_ThisInst);
	}
}

if (_XU.length()<0.1) {
	_XU = _XW;
	_YU = Vector3d(0,1,0);
	_ZU = _ZW;
}

Display dp(-1);

_Pt0.vis();
_YU.vis(_Pt0);
if (_bOnDebug) {
	dp.draw(scriptName(),_Pt0,_XU,_YU,1,1);
}

Body bd(_Pt0,_XU,_YU,_ZU, dSize,dSize,dSize);
dp.draw(bd);



#End
#BeginThumbnail


#End
