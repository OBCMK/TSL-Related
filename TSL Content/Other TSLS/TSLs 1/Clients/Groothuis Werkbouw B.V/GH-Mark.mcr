#Version 7
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
01.07.2009  -  version 1.2






#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents

/// <summary Lang=en>
/// This creates a mark on a beam
/// </summary>

/// <insert>
/// Select a beam and an insertion point
/// </insert>

/// <remark Lang=en>
/// Move _PtG[0] to change the face of beam (mark location)
/// </remark>

/// <version  value="1.02" date="01.07.2009"></version>

/// <history>
/// AS - 1.00 - 27.01.2006 - Pilot version
/// AS - 1.01 - 24.06.2006 - Also add a manual insert possibility
/// AS - 1.02 - 01.07.2006 - Plane::closestPointTo is not implemented in hsb12, create workaround with Plane::projectPoints
/// </history>

Unit(1,"mm");

if(_bOnInsert){
	_Pt0 = getPoint(T("Select an insert point"));
	_Beam.append(getBeam(T("Select a beam")));
	
	return;
}

if( _Beam.length() == 0 ){eraseInstance(); return;}

Beam bm = _Beam[0];
//CoordSys
CoordSys csBm = bm.coordSys();
Point3d ptBm = csBm.ptOrg();
Vector3d vxBm = csBm.vecX();

//Put _Pt0 on axis of beam
Line lnBmX(ptBm, vxBm);
_Pt0 = lnBmX.closestPointTo(_Pt0);

//get the normal
Vector3d vMark;
if( _Map.hasVector3d("vMark") ){
	vMark = _Map.getVector3d("vMark");
}
else{
	if( _PtG.length() == 0 )
		_PtG.append(_Pt0 + bm.vecY() * .5 * bm.dW());
	
	
	Plane pn(_Pt0, vxBm);
	Point3d arPtTmp[] = {_PtG[0]};
	arPtTmp = pn.projectPoints(arPtTmp);
	_PtG[0] = arPtTmp[0];
	
	vMark = Vector3d(_PtG[0] - _Pt0);
	vMark.normalize();
}

Mark mark(_Pt0, vMark);
bm.addTool(mark);

//Small marble
setMarbleDiameter(U(1));

Group arGrp[] = bm.groups();
if( arGrp.length() == 1 ){
	Group grp = arGrp[0];
	grp.addEntity(_ThisInst, TRUE, 0, 'T');
}


#End
#BeginThumbnail



#End
