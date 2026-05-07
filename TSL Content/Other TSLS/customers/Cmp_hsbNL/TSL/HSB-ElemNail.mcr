#Version 8
#BeginDescription

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#FileState 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
Unit(1,"mm"); // U(x) in this script means x mm

PropInt nZoneIndex(0,1,T("Zone index"));
PropDouble dSpacing(0,U(10),T("Spacing"));
PropInt nToolingIndex(1,0,T("Tooling index"));

if (_bOnDebug) {
	reportMessage("\nZone index:" + nZoneIndex);
	reportMessage("\nSpacing:" + dSpacing);
	reportMessage("\nTooling index:" + nToolingIndex);
}

if (_bOnInsert) {
	_Element.append(getElement());
	_Pt0 = getPoint();
	_PtG.append(getPoint());
}

// check if the instance was added to another element 
if (_Element.length()>1) {
	for (int i=1; i<_Element.length(); i++) {
		if (_Element[i].bIsValid()) {
			_Element[0] = _Element[i]; // take last element as THE reference
			_Element0 = _Element[0];
			_Element[i] = Element(); // set to no reference
		}
	}
}

// check if the _Element0 was added to the instance
if (_Element0.bIsValid()) {
	int nZoneInc = (nZoneIndex>=0)?1:-1;
	ElemZone ez = _Element0.zone(nZoneIndex+nZoneInc); // go on top surface of zone: (nZoneIndex+1)

	CoordSys cs = ez.coordSys(_Pt0);
	_Pt0 = cs.ptOrg(); // move the _Pt0 point to the projected point on the zone

	// also move the grippoint to the surface of the zone
	Vector3d vec = _PtG[0]-_Pt0;
	double dxv = vec.dotProduct(cs.vecX());
	double dyv = vec.dotProduct(cs.vecY());

	_PtG[0] = _Pt0 + dxv*cs.vecX() + dyv*cs.vecY();

	PLine nailline(cs.vecZ()); // sets the normal of the polyline
	nailline.addVertex(_Pt0);
	nailline.addVertex(_PtG[0]);

	ElemNail nailtool(nZoneIndex,nailline,dSpacing,nToolingIndex);
	_Element0.addTool(nailtool);
	
	// add the script entity to the element group itself
	assignToElementGroup(_Element0,TRUE,0,'E');
	
	Vector3d vecX = cs.vecX();
	Vector3d vecY = cs.vecY();
	Vector3d vecZ = cs.vecZ();
	vecX.vis(_Pt0);
	vecY.vis(_Pt0);
	vecZ.vis(_Pt0);
}

#End
#BeginThumbnail

#End
