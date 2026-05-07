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

if( _bOnInsert ){
	_Sip.append(getSip(T("Select a panel")));
	_Beam.append(getBeam(T("Select a beam")));
	
	return;
}

if( _Sip.length()==0 || _Beam.length()==0 ){eraseInstance(); return;}

setMarbleDiameter(U(1));

Sip sp = _Sip[_Sip.length() - 1];
Beam bm = _Beam[0];

assignToGroups(bm);

Point3d ptEdge;
if( _Map.hasPoint3d("ptEdge") ){
	ptEdge = _Map.getPoint3d("ptEdge");
}
else{
	return;
}
Vector3d vNormalEdge;
if( _Map.hasVector3d("vNormalEdge") ){
	vNormalEdge = _Map.getVector3d("vNormalEdge");
}
else{
	return;
}

_Pt0 = ptEdge;

PanelStop panelStop(bm, "", ptEdge, vNormalEdge);
sp.addTool(panelStop);



#End
#BeginThumbnail




#End
