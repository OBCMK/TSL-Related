#Version 7
#BeginDescription
Version 1.0   23.11.2006  HemmeterM@LuxHaus.de 
  - Gruppenbezeichnung  abgeändert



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
// basics and props
	U(1,"mm");
	
	PropDouble dOffset(0,U(118), T("Offset") + " " + T("horizontal"));
	PropDouble dWidth(3,U(140), T("Width") + " " + T("Lasche"));	
	PropDouble dThick(7,U(30), T("Thickness") + " " + T("Lasche"));	
	PropDouble dHeight(2,U(239), T("Height"));
	PropDouble dAngle(1,38, T("Angle"));
	dAngle.setFormat(_kAngle);

	PropDouble dOffsetB(4,U(5), T("Offset") + " " + T("bottom"));
	PropDouble dOffsetT(5,U(5), T("Offset") + " " + T("top"));
			
	String sArNY[] = {T("No"), T("Yes")};
	PropString sType(1,sArNY, T("Fußpunkt 1"));	
	PropDouble dKnagge(6,U(320), T("Knagge") + " " + "(nur Fußpunkt 1)");	
	dKnagge.setDescription("Abstandsmaß OK Sparren bis UK Knagge");
	
	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	PropInt nColor (0,20,T("Color"));
		
// bOnInsert
	if(_bOnInsert)
	{

		//_Beam.append(getBeam(T("Select Plate")));
		// wir speichern in diesem fall besser in einem map
		_Map.setEntity("bmPlate", getBeam(T("Select Plate")));
		
		PrEntity ssK(T("Kehl- oder Deckenbalken wählen (optional)"), Beam());
		Beam bmK[0];
  		if (ssK.go())
			bmK = ssK.beamSet();
		
		if (bmK.length() > 0)
		{
			dHeight.set(bmK[0].dD(_ZW));
			_Map.setEntity("bmK", bmK[0]);	
				
		}
		
		Beam bmRafter[0];		
		PrEntity ssE(T("Select a set of rafters"), Beam());
  		if (ssE.go())
    		bmRafter = ssE.beamSet();	

		for (int i = 0; i < bmRafter.length(); i++)
			_Map.setEntity("bmRafter"+ i, bmRafter[i]);
			
	
		showDialog();
	}// einfügevorgang abgeschlossen

// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(20);

// restrict angle
	if (dAngle > 90 || dAngle <= 0){
		dAngle.set(42);		
		reportNotice("\n" + "Der Winkel muss im Bereich zwischen 0° und 90° liegen.");
	}
	
// get beams from map
	Beam bmRafter[0], bmK, bmPlate;
	Entity ent;
	if (_Map.hasEntity("bmK"))
	{
		ent = _Map.getEntity("bmK");
		bmK = (Beam)ent;
	}
	if (_Map.hasEntity("bmPlate"))
	{
		ent = _Map.getEntity("bmPlate");
		bmPlate= (Beam)ent;
	}
	for (int i = 0; i < _Map.length(); i++)
		if (_Map.hasEntity("bmRafter" + i))
		{
			ent = _Map.getEntity("bmRafter" + i);
			bmRafter.append((Beam)ent);	
		}



	
	
// declare roofplane
	ERoofPlane erp;

// collect tools from beam
	Entity ents[0];
	ents = bmPlate.eToolsConnected();
	for (int i = 0; i < ents.length(); i++)
		if (ents[i].bIsKindOf(ERoofPlane()))
		{
			erp = (ERoofPlane)ents[i];
			break;
		}

// stop conditions
	if (!erp.bIsValid() || !bmPlate.bIsValid() || bmRafter.length() < 1)
	{
		eraseInstance();
		return;	
	}
	
	
// declare standards
	CoordSys cs;
	Point3d ptOrg;
	Vector3d vx,vy,vz;

	cs = erp.coordSys();
	ptOrg = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();	
	
	vx.vis(ptOrg,1);
	vy.vis(ptOrg,3);
	vz.vis(ptOrg,150);
	
// declare tsl props
	TslInst tsl;
	Vector3d vecUcsX = _XW;
	Vector3d vecUcsY = _YW;
	Entity lstEnts[0];
	Beam lstBeams[0];
	Point3d lstPoints[1];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];	
	
// group assignments
	Group gr0("05 Dachstuhl\\01 Stäbe-Hölzer\\01 Sparren-Blindsparren");
	Group gr1("05 Dachstuhl\\01 Stäbe-Hölzer\\05 Freie Objekte");	
	
	
// find type
	int nType = sArNY.find(sType);	
	
// projected vector
	Vector3d vyN = vy.crossProduct(_ZW).crossProduct(-_ZW);
	vyN.normalize();
	vyN.vis(ptOrg, 2);
	
	double dRoofAngle;
	dRoofAngle = vy.angleTo(vyN);
	if (nType)
	{
		dAngle.set(90 - dRoofAngle);
		dAngle.setReadOnly(TRUE);
		lstBeams.append(bmPlate);
		tsl.dbCreate("LUX-Längsschnitt", vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
			lstPropInt, lstPropDouble,lstPropString );	
		lstBeams.setLength(0);
	}
	else
		dAngle.setReadOnly(FALSE);		

		
	
// relocate _Pt0
	_Pt0 = bmPlate.ptCen();



	
	
// ref pointfor cut
	Point3d ptCut;
	if (nType)
	{
	
		ptCut = 	_Pt0 - vyN * (0.5 * bmPlate.dD(vyN) - dOffset) + _ZW * 0.5 * bmPlate.dD(_ZW);
		ptCut.vis(1);	
		
	}
	else
	{
		ptCut = 	_Pt0 + vyN * (0.5 * bmPlate.dD(vyN) + dOffset) + _ZW * 0.5 * bmPlate.dD(_ZW);	
		ptCut.vis(2);
	}
	

// vectors of lasche
	Vector3d vxL, vyL, vzL;
	vxL = vyN;
	
	
// calculatelength of lasche
	Plane pnBottom;
	if (nType)// Fußpunkt 1
		pnBottom = Plane(ptOrg - vz * dKnagge, vz);				
	else// nicht FP 1
	{
		if (bmK.bIsValid())
			pnBottom = Plane(bmK.ptCen() - _ZW * 0.5 * bmK.dD(_ZW), _ZW);	
		else
			pnBottom = Plane(bmPlate.ptCen() - _ZW * (0.5 * bmPlate.dD(_ZW) + dHeight), _ZW);	
	}
	
	pnBottom.vis(11);
	
	
		
// Schnittpunkt an DF errechnen
	Plane pn(ptOrg, vz);
	Line ln(ptCut, vyN);	
	CoordSys csRot;
	csRot.setToRotation(-dAngle, vx,ptCut);
	ln.transformBy(csRot);
	Point3d ptX = ln.intersect(pn,-dOffsetT);
	Point3d ptXB = ln.intersect(pnBottom,dOffsetB);	
	

// vektoren von lasche
	vxL.transformBy(csRot);
	//vxL.normalize();
	//vxL = -vxL;
	vxL.vis(ptX,1);
	vzL = vx;
	vzL.vis(ptX,150);
	vyL = vzL.crossProduct(vxL);
	vyL.vis(ptX,3);

// zweite linie für schnittpunkt
	ln.transformBy(vyL * dWidth);
	Point3d ptX2 = ln.intersect(pn,-dOffsetT);
	ptXB.vis(3);
	
// referenzpunkt zuordnen	
	Point3d ptRef;
	double dX1 = vxL.dotProduct(ptCut - ptX );	
	double dX2 = vxL.dotProduct(ptCut - ptX2);	
	
// seite der bauteilerzeugung festlegen	
	int nFlip = 1;
	if (dX1 > dX2)
	{
		ptRef = ptX2;
		nFlip = -1;
	}
	else
		ptRef = ptX;
	ptRef.vis(3);
	
// länge der lasche
	double dLengthLasche = vxL.dotProduct(ptXB - ptRef);	



// sort rafters
	for (int i = 0; i < bmRafter.length(); i++)
	{
		for (int r = 0; r < bmRafter.length()-1; r++)
		{
			double dDist0 = vx.dotProduct(bmRafter[r].ptCen() - ptOrg);
			double dDist1 = vx.dotProduct(bmRafter[r+1].ptCen() - ptOrg);
			if (dDist0 > dDist1)
				bmRafter.swap(r, r+1);
		}		
	}


	for (int i = 0; i < bmRafter.length(); i++)	
	{
		bmRafter[i].ptCen().vis(i);
		Point3d ptRefAmSparren = ptRef - vx * vx.dotProduct(ptRef - bmRafter[i].ptCen());
		
		Beam bmLasche;
		bmLasche.dbCreate(ptRefAmSparren , vxL, vyL, vzL,dLengthLasche , dWidth,dThick, 1, nFlip, 0);
		bmLasche.setLabel("K");
		bmLasche.setMaterial("NH");	
		bmLasche.setGrade("S10");			
		bmLasche.setColor(60);
		bmLasche.setName("Lasche");
		gr0.addEntity(bmLasche);
		gr1.addEntity(bmLasche);						
		
		//Body bd(ptRefAmSparren , vxL, vyL, vzL,dLengthLasche , dWidth,dThick, 1, nFlip, 0);
		
		if (i == 0)
			bmLasche.transformBy(vx * 0.5 * (bmRafter[i].dD(vx) + dThick));
			//bd.transformBy(vx * 0.5 * (bmRafter[i].dD(vx) + dThick));
		else if (i == bmRafter.length() -1)
			bmLasche.transformBy(-vx * 0.5 * (bmRafter[i].dD(vx) + dThick));		
			//bd.transformBy(-vx * 0.5 * (bmRafter[i].dD(vx) + dThick));
		else
		{
			bmLasche.transformBy(vx * 0.5 * (bmRafter[i].dD(vx) + dThick));		
			Beam bmLasche2;
			bmLasche2 = bmLasche.dbCopy();
			bmLasche2.transformBy(-vx *  (bmRafter[i].dD(vx) + dThick));
			
			//bd.transformBy(vx * 0.5 * (bmRafter[i].dD(vx) + dThick));	
			//bd.vis(3);
			//bd.transformBy(-vx *  (bmRafter[i].dD(vx) + dThick));	
		}	
		//bd.vis(3);

	}
	
	
		
// Display
	Display dp(nColor);
	dp.dimStyle(sDimStyle);
	dp.draw(scriptName(),_Pt0, _XW, _YW, 0,0,_kDeviceX);	
	
	eraseInstance();
		
			



#End
#BeginThumbnail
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
%!0!__]D`
`



#End
