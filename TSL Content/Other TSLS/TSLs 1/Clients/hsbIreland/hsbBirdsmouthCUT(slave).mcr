#Version 7
#BeginDescription
Version 1.2   10.01.2006   hs@hsbcad.de
   -minor revision (side of wall icon)
Version 1.1   07.12.2005   hs@hsbcad.de
   -rafter cut extended
Version 1.0   18.11.2005   hs@hsbcad.de
   -satellite tsl for CH-seatcut Master
   -makes a seatcut in to rafters depending either on the wall or the plate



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
//Props
U(1, "mm");

PropDouble dAdd(0, U(0), T("Additional Width"));
PropString sDimStyle (0, _DimStyles, T("Dimstyle"));
PropInt nColor (0,171,T("Color"));

Beam bmRafter = _Beam0;

// declare standards

Entity ent;
if (_Entity.length() > 0)
	ent = _Entity[0];

if (_Element.length() > 0){	
	Element el;
	if (ent.bIsValid()) 
		el = (Element)ent;

		CoordSys cs;
		Point3d ptOrg;
		Vector3d vx,vy,vz;
		PLine plOL;
	
		cs = el.coordSys();
		ptOrg = cs.ptOrg();
		_Pt0 = ptOrg;
		vx = cs.vecX(); vx.vis(ptOrg,1);
		vy = cs.vecY(); vy.vis(ptOrg,3);
		vz = cs.vecZ(); vz.vis(ptOrg,150);
	
		Vector3d vxR, vyR, vzR;
		vxR = bmRafter.vecX();
		vyR = vx;
		vzR = vxR.crossProduct(vyR);

		ElemZone ez0 = el.zone(0);

		//Width for beamcut
		double dThick0 = ez0.dH();
		double dThickAll;
		double dInn = U(0);
		double dOut = U(0);

		for (int i = 1; i < 6; i++)
			if (el.zone(i).dH() > 0)
				dInn = dInn + el.zone(i).dH();
		for (int i = 1; i < 6; i++)
			if (el.zone(-i).dH() > 0)
				dOut = dOut + el.zone(-i).dH();
		dThickAll = dThick0 + dOut + dInn;

		PLine plEl = el.plEnvelope();
		Point3d ptEnvelope[] = plEl.vertexPoints(TRUE);
		Point3d pt3 = (ptOrg + dInn * vz); pt3.vis(2);
		Plane pn0 (pt3, vz); 
		Point3d ptRafter = bmRafter.ptCen(); ptRafter.vis(1);
		vxR.vis(ptRafter, 1);
		Line lnRafter (bmRafter.ptCen(), bmRafter.vecX());
		Point3d pt0 = lnRafter.intersect(pn0, U(0)); pt0.vis(1);
		Plane pn1 (pt0, vx);
		Line lnVx (pt3, vx);
		Point3d pt2 = lnVx.intersect(pn1, U(0)); pt2.vis(3);
		Point3d ptHeight[] = plEl.intersectPoints(pn1);
		Point3d ptSort1[] = lnVx.orderPoints(ptHeight);
		double dHeight = U(0); 
		if (ptHeight.length() > 0)
			dHeight = (ptSort1[0] - ptSort1[ptSort1.length() - 1]).length();
		_Pt0 = pt2 + dHeight * vy; _Pt0.vis();

		//BeamCut
		BeamCut bc (_Pt0 + (dAdd /*+ dThickAll/2*/) * vz, vx, vz, vy, bmRafter.dD(vx), /*dThickAll*/U(5000), U(5000), 0, -1, -1);
		bmRafter.addTool(bc);

		//visualize
		PLine plVis (_Pt0, _Pt0 + U(30) * vx);
		plVis.addVertex(_Pt0 - U(60) * vz);
		plVis.addVertex(_Pt0 - U(30) * vx);
		plVis.close();

		Display dp (nColor);
		dp.draw(plVis);
	}
else{
	Beam bmRafter, bmPlate;
	bmRafter = _Beam1;
	bmPlate = _Beam0;
	
	dAdd.setReadOnly(TRUE);
	
	Vector3d vx, vy, vz;
	vx = bmPlate.vecX(); vx.vis(bmPlate.ptCen(), 1);
	if (_ZW.dotProduct(bmPlate.vecZ()) > 0){
		vz = bmPlate.vecZ(); vz.vis(bmPlate.ptCen(), 150);
	}
	else{
		vz = bmPlate.vecY(); vz.vis(bmPlate.ptCen(), 150);
	}
	vy = vx.crossProduct(vz); vy.vis(bmPlate.ptCen(), 3);
	
	if((bmRafter.ptCen() - bmPlate.ptCen()).dotProduct(vy) < 0)
		vy = - vy;
	
	Plane pn0 (bmRafter.ptCen(), vx);
	Line ln0 (bmPlate.ptCen(), vx);
	Point3d pt0 = ln0.intersect(pn0, U(0)); pt0.vis(1);
	_Pt0 = pt0 - bmPlate.dD(vy)/2 * vy + bmPlate.dD(vz)/2 * vz; _Pt0.vis();
	
	//BeamCut
	BeamCut bc (_Pt0, vx, vy, vz, bmRafter.dD(vx), /*bmPlate.dD(vy)*/U(50000), U(50000), 0, 1, -1);
	bmRafter.addTool(bc);
	
	//visualize
	PLine plVis (_Pt0, _Pt0 + U(30) * vx);
	plVis.addVertex(_Pt0 + U(60) * vy);
	plVis.addVertex(_Pt0 - U(30) * vx);
	plVis.close();

	Display dp (nColor);
	dp.draw(plVis);
}











#End
#BeginThumbnail




#End
