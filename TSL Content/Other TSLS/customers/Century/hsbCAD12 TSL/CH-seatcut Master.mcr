#Version 7
#BeginDescription
Version 1.0   18.11.2005   hs@hsbcad.de
   -Master tsl for CH-seatcut satellite
   -makes a seatcut in to rafters depending either on the wall or the plate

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
//Props
U(1, "mm");

PropDouble dAdd(0, U(0), T("Additional Width"));
PropString sDimStyle (0, _DimStyles, T("Dimstyle"));
PropInt nColor (2,171,T("Color"));

//get data
if(_bOnInsert){
	
	PrEntity ssE(T("Select element"), Element());
	if (ssE.go() && _Element.length()<2){
		Entity ents[0];
		ents = ssE.set();
		for (int i = 0; i<ents.length(); i++)
		_Element.append((Element)ents[i]);
	}
	
	if (_Element.length() > 0){
		PrEntity ssE1(T("Select rafters"), Beam());
		if (ssE1.go()){
			Entity ents[0];
			ents = ssE1.set();
			for (int i=0; i<ents.length(); i++)
				_Beam.append((Beam)ents[i]);
		}
	}
		
	else{
		_Beam.append(getBeam(T("Select Plate")));
		
		PrEntity ssE1(T("Select rafters"), Beam());
		if (ssE1.go()){
			Entity ents[0];
			ents = ssE1.set();
			for (int i=0; i<ents.length(); i++)
				_Beam.append((Beam)ents[i]);
		}
	}
	
	showDialog();
	
	return;
}
	
if (_Element.length() > 0){
		
	Beam bmRafter = _Beam0;	
	Element el = _Element0;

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
	Point3d pt3 = (ptOrg - (dOut + dThick0) * vz); pt3.vis(2);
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
	_Pt0 = pt2 + dHeight * vy;

	//BeamCut
	BeamCut bc (_Pt0 + (-dAdd + dThickAll/2) * vz, vx, vz, vy, bmRafter.dD(vx), dThickAll, U(5000), 0, 0, -1);
	bmRafter.addTool(bc);

	//visualize
	PLine plVis (_Pt0, _Pt0 + U(30) * vx);
	plVis.addVertex(_Pt0 + U(60) * vz);
	plVis.addVertex(_Pt0 - U(30) * vx);
	plVis.close();

	Display dp (nColor);
	dp.draw(plVis);

	// declare tsl props
	TslInst tsl;
	Vector3d vecUcsX = _XW;
	Vector3d vecUcsY = _YW;
		
	Entity lstEnts[0];
	Beam lstBeams[1];
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
	
	lstEnts.append(_Element0);
	lstPropDouble.append(dAdd);
	lstPropString.append(sDimStyle);
	lstPropInt.append(nColor);
	//lstBeams.append(_Beam);
					
	for (int i = 0; i < _Beam.length(); i++){	
		lstBeams[0] = _Beam[i];
		lstPoints.append(ptOrg);
		tsl.dbCreate("CH-seatcut satellite", vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble,lstPropString);
	}
}
	
else{

	Beam bmRafter[0], bmPlate;
	bmPlate = _Beam0;
		
	Vector3d vx, vy, vz;

	for (int j = 1; j < _Beam.length(); j++){
		bmRafter.append(_Beam[j]);
	}
		
	for (int i = 0; i < bmRafter.length(); i++){		
		vx = bmPlate.vecX(); vx.vis(bmPlate.ptCen(), 1);
		if (_ZW.dotProduct(bmPlate.vecZ()) > 0){
			vz = bmPlate.vecZ(); vz.vis(bmPlate.ptCen(), 150);
		}
		else{
			vz = bmPlate.vecY(); vz.vis(bmPlate.ptCen(), 150);
		}
		vy = vx.crossProduct(vz); vy.vis(bmPlate.ptCen(), 3);
	
		Plane pn0 (bmRafter[i].ptCen(), vx);
		Line ln0 (bmPlate.ptCen(), vx);
		Point3d pt0 = ln0.intersect(pn0, U(0)); pt0.vis(1);
		_Pt0 = pt0 + bmPlate.dD(vz)/2 * vz;
	
		//BeamCut
		BeamCut bc (_Pt0, vx, vy, vz, bmRafter[i].dD(vx), bmPlate.dD(vy), U(50000), 0, 0, -1);
		bmRafter[i].addTool(bc);
	
		//visualize
		PLine plVis (_Pt0, _Pt0 + U(30) * vx);
		plVis.addVertex(_Pt0 + U(60) * vy);
		plVis.addVertex(_Pt0 - U(30) * vx);
		plVis.close();

		Display dp (nColor);
		dp.draw(plVis);
		
		// declare tsl props
		TslInst tsl;
		Vector3d vecUcsX = _XW;
		Vector3d vecUcsY = _YW;
		
		Entity lstEnts[0];
		Beam lstBeams[2];
		Point3d lstPoints[0];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
			
		lstPropDouble.append(dAdd);
		lstPropString.append(sDimStyle);
		lstPropInt.append(nColor);
		lstBeams[0] = bmPlate;
		
		lstBeams[1] = bmRafter[i];
		lstPoints.append(_Pt0);
		tsl.dbCreate("CH-seatcut satellite", vecUcsX, vecUcsY, lstBeams, 
					lstEnts, lstPoints, lstPropInt, lstPropDouble,lstPropString);
	}
}

eraseInstance();







#End
#BeginThumbnail


#End
