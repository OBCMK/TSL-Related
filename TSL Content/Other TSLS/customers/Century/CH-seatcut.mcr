#Version 7
#BeginDescription
Version 1.1   16.11.2005   hs@hsbcad.de
   -choosing either one element or one plate
Version 1.0   15.11.2005   hs@hsbcad.de
   -cut the shape of the wall out of the rafter

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 1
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
		PrEntity ssE1(T("Select beams"), Beam());
		if (ssE1.go()){
			Entity ents[0];
			ents = ssE1.set();
			for (int i=0; i<ents.length(); i++)
				_Beam.append((Beam)ents[i]);
		}
	}
		
	else{
		_Beam.append(getBeam(T("Select Rafter")));
		
		_Beam.append(getBeam(T("Select Plate")));
	}
	
	showDialog();
	
	/*// declare tsl props
		TslInst tsl;
		Vector3d vecUcsX = _XW;
		Vector3d vecUcsY = _YW;

		Entity lstEnts[0];
		Beam lstBeams[1];
		Point3d lstPoints[0];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
	
	if (_Element.length() > 0){
	
		lstEnts.append(_Element0);
		lstPropDouble.append(dAdd);
		lstPropInt.append(nColor);
		lstPropString.append(sDimStyle);
		lstBeams.append(_Beam);
					
		for (int i = 0; i < _Beam.length(); i++){
			lstBeams[0] = _Beam[i];
			tsl.dbCreate(scriptName(), vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble,lstPropString);
		}
	}*/
	
	/*else{						

		lstPropDouble.append(dAdd);
		lstPropInt.append(nColor);
		lstPropString.append(sDimStyle);
		lstBeams.append(_Beam0);
		lstBeams.append(_Beam1);
					
		for (int i = 0; i < _Beam.length(); i++){
			lstBeams[0] = _Beam[i];
			tsl.dbCreate(scriptName(), vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble,lstPropString);
		}
	}*/
	
	//eraseInstance();
	
	return;
}

Beam bmRafter = _Beam0;

// declare standards
/*Entity ent;
if (_Entity.length() > 0)
	ent = _Entity[0];
Element el;
if (ent.bIsValid()) 
	el = (Element)ent;*/
	
if (_Element.length() > 0){	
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
}

else{
	Beam bmRafter, bmPlate;
	bmRafter = _Beam0;
	bmPlate = _Beam1;
	
	Vector3d vx, vy, vz;
	vx = bmPlate.vecX(); vx.vis(bmPlate.ptCen(), 1);
	if (_ZW.dotProduct(bmPlate.vecZ()) > 0){
		vz = bmPlate.vecZ(); vz.vis(bmPlate.ptCen(), 150);
	}
	else{
		vz = bmPlate.vecY(); vz.vis(bmPlate.ptCen(), 150);
	}
	vy = vx.crossProduct(vz); vy.vis(bmPlate.ptCen(), 3);
	
	Plane pn0 (bmRafter.ptCen(), vx);
	Line ln0 (bmPlate.ptCen(), vx);
	Point3d pt0 = ln0.intersect(pn0, U(0)); pt0.vis(1);
	_Pt0 = pt0 + bmPlate.dD(vz)/2 * vz;
	
	//BeamCut
	BeamCut bc (_Pt0, vx, vy, vz, bmRafter.dD(vx), bmPlate.dD(vy), U(50000), 0, 0, -1);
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
