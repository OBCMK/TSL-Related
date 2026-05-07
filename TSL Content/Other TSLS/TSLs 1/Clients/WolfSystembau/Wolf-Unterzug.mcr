#Version 7
#BeginDescription
Version 1.0   30.08.2004   th@hsb-systems.de
   initial version
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
U(1,"mm");

PropDouble dGapAtSide(0, U(10), T("Gap"));

// bOnInsert
	if(_bOnInsert){
		_Element.append(getElement());
		_Beam.append(getBeam());
		_Map.setEntity("UZ", _Beam[0]);




// declare standards
	Element el = _Element[0];
	if (!el.bIsValid()) return;

	CoordSys cs;
	Point3d p0;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	p0 = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();

// get unterzug
	Beam bmUZ;
	Entity ent;
	ent =_Map.getEntity("UZ");
	bmUZ = (Beam)ent;


// find intersection with element
	Line lnUZ(bmUZ.ptCen(), bmUZ.vecX());
	Plane pnEl(p0, vz);
	if (bmUZ.vecX().isParallelTo(vx)) {
		reportNotice("\n" + T("Wrong selection, tool will be deleted."));
		eraseInstance();  
		return;
	}
	_Pt0 = lnUZ.intersect(pnEl,0);
	_Pt0.setZ(p0.Z());
	_Pt0.vis(1);


// add one grip while inserting
	_PtG.append(_Pt0 - vz * U(500));
	// stick to Z of _Pt0
	_PtG[0] = _PtG[0] - vy.dotProduct(_PtG[0] - _Pt0) * vy ;

// point on bottom of beam at intersection
	Point3d p1;
	p1 = _Pt0;
	p1.setZ(bmUZ.ptCen().Z() - 0.5 *  bmUZ.dD(vy));
	p1.vis(3);

// get all beams of element
	Beam bm[0];
	bm = el.beam();

	
// find bottom and top beam
	Beam bmH[0];
	Body bd0(_Pt0, vy, vx, vz, U(20000), U(10), U(1000), 0,0,0);
	for (int i = 0; i < bm.length(); i++) {
		/*LineBeamIntersect lb1(_Pt0, vy, bm[i]);
		if (lb1.nNumPoints() > 0) {
			Point3d p2 = lb1.pt1();
			p2.vis(2);
		}*/
		if (bd0.hasIntersection(bm[i].realBody())) 
			bmH.append(bm[i]);
	}

// sort horizontals
	bmH = vy.filterBeamsPerpendicularSort(bmH);
	//for (int i = 0; i < bmH.length(); i++) 
		//bmH[i].setColor(i);

// find bottom beam
	Beam bmBot[0];
	for (int i = 0; i < bmH.length(); i++){
		double dDist = vy.dotProduct( bmH[i].ptCen()-p1);
		if ( dDist < 0) bmBot.append(bmH[i]);
	}

// sort bottoms
	bmBot = (-vy).filterBeamsPerpendicularSort(bmBot);
	for (int i = 0; i < bmBot.length(); i++) 
		bmBot[i].setColor(i+10);

// create beam
	Beam bmPost;
	bmPost.dbCreate((_Pt0 + p1)/2, vy, vx, vz, U(500), U(60), U(120),0,0,-1);
	bmPost.setColor(2);
	bmPost.transformBy(vx * U(30));
	Beam bmPost2;
	bmPost2 = bmPost.dbCopy();
	bmPost2.transformBy(-vx * U(60));
	bmPost2.setColor(3);

	bmPost.stretchDynamicTo(bmUZ);
	bmPost2.stretchDynamicTo(bmUZ);
	bmPost.stretchDynamicTo(bmBot[0]);
	bmPost2.stretchDynamicTo(bmBot[0]);

	}	// end bOnInsert___________________________________________________



// declare standards
	Element el = _Element[0];
	if (!el.bIsValid()) return;

	CoordSys cs;
	Point3d p0;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	p0 = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();

// get unterzug
	Beam bmUZ;
	Entity ent;
	ent =_Map.getEntity("UZ");
	bmUZ = (Beam)ent;


// add tools to sheets
	// first get sheets
	Sheet sh[0];
	sh = el.sheet();
	
	// now the tool
	BeamCut bcUZ(bmUZ.ptCen(), 
		bmUZ.vecX(), bmUZ.vecY(), bmUZ.vecZ(), 
		bmUZ.dL(), bmUZ.dD(vx) + dGapAtSide, bmUZ.dD(vy), 0 , 0, 0);

	// now add tools only to intersecting sheets
	int nTool = bcUZ.addMeToGenBeamsIntersect(sh);



// add to element
	assignToElementGroup(el, TRUE,0,'E');
	
// and show some display stuff
	Display dpPlan(3);
	//show display only with element in zone 0 on layer I = Info
	dpPlan.elemZone(el,0,'I');
	dpPlan.draw(scriptName() + " " + T("Code") + ": " + el.code(), _PtG[0], vx, -vz, 0,0);
		









#End
#BeginThumbnail

#End
