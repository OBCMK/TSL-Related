#Version 7
#BeginDescription
Version 1.2   29.11.2006    th@hsbCAD.de
   - Planausgabe über BF-Einzelzeichnung wird unterstützt
Version 1.1   17.11.2006    th@hsbCAD.de
   - X, Y-Versatz und Tiefe Bohrungen werden aus Dialog übernommen
Version 1.0   01.09.2006    th@hsbCAD.de
   - erzeugt BF-Rohrverbinder



#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
//basics and props
	U(1,"mm");
	String sArNY[] = {T("No"), T("Yes")};
	String sArSide[] = {T("Bottom"), T("Top")};
	int nArSide[] = {-1, 1};	
	PropDouble dLength(0,U(200), T("Length"));
	PropDouble dDiam(1,U(40), T("Diameter"));
	PropDouble dGap(2,U(20), T("Gap"));
	PropDouble dDepthDrill(11,U(80),T("Drill depth in main beam"));		
	PropDouble dXOff(12,U(0), T("Offset") + " " + T("Side"));	
	PropDouble dYOff(13,U(0), T("Offset") + " " + T("Height"));		
	PropDouble dDiamDrills(14,U(12), T("Diameter") + " " + T("Drills"));

	PropInt nDrill1(0,2, T("Number of drills") + " 1");		
	PropDouble dOff1(3,U(200), "   " + T("Offset between drills") + " 1");		
	PropDouble dOffStart(4,U(200), "   " + T("Offset to start"));		
	PropDouble dDepthPeg1(5,U(0), "   " + T("Depth peg holes") + " 1" + " " + T("(0 = complete)"));	
	PropDouble dSink1(6,U(10), "   " + T("Extra Depth") + " 1");	
	
	PropInt nDrill2(1,2, T("Number of drills") + " 2");		
	PropDouble dOff2(7,U(200), "   " + T("Offset between drills") + " 2");		
	PropDouble dOffEnd(8,U(200), "   " + T("Offset to end"));		
	PropDouble dDepthPeg2(9,U(0), "   " + T("Depth peg holes") + " 2" + " " + T("(0 = complete)"));	
	PropDouble dSink2(10,U(10), "   " + T("Extra Depth") + " 2");		
	PropString sSide2(0,sArSide, "    " + T("Side")+ " 2");	
	
// on insert
	if(_bOnInsert){
		showDialog();
		PrEntity ssE(T("Select male beam(s)"), Beam());
		Beam ssBeams[0];
		if (ssE.go()) {
			ssBeams= ssE.beamSet();
			reportMessage ("\nNumber of beams selected: " + ssBeams.length());
		}
		Beam bmFemale = getBeam(T("Select female beam"));		
		
		
		// set TSL Props
		TslInst tsl;
		Vector3d vecUcsX = _XW;
		Vector3d vecUcsY = _YW;
		Beam lstBeams[2];
		Element lstElements[0];
		Point3d lstPoints[0];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];

		PropDouble dLength(0,U(200), T("Length"));
		PropDouble dDiam(1,U(40), T("Diameter"));
		PropDouble dGap(2,U(20), T("Gap"));
			
		PropInt nDrill1(0,2, T("Number of drills") + " 1");		
		PropDouble dOff1(3,U(200), "   " + T("Offset between drills") + " 1");		
		PropDouble dOffStart(4,U(200), "   " + T("Offset to start"));		
		PropDouble dDepthPeg1(5,U(10), "   " + T("Depth peg holes") + " 1" + " " + T("(0 = complete)"));	
		PropDouble dSink1(6,U(10), "   " + T("Extra Depth") + " 1");	
		
		PropInt nDrill2(1,2, T("Number of drills") + " 2");		
		PropDouble dOff2(7,U(200), "   " + T("Offset between drills") + " 2");		
		PropDouble dOffEnd(8,U(200), "   " + T("Offset to start"));		
		PropDouble dDepthPeg2(9,U(10), "   " + T("Depth peg holes") + " 2" + " " + T("(0 = complete)"));	
		PropDouble dSink2(10,U(10), "   " + T("Extra Depth") + " 2");	
		
		lstPropDouble.append(dLength);
		lstPropDouble.append(dDiam);
		lstPropDouble.append(dGap);
		lstPropDouble.append(dOff1);
		lstPropDouble.append(dOffStart);	
		lstPropDouble.append(dDepthPeg1);
		lstPropDouble.append(dSink1);
		lstPropDouble.append(dOff2);
		lstPropDouble.append(dOffEnd);	
		lstPropDouble.append(dDepthPeg2);
		lstPropDouble.append(dSink2);	
		lstPropDouble.append(dDepthDrill);
		lstPropDouble.append(dXOff);
		lstPropDouble.append(dYOff);	
		lstPropDouble.append(dDiamDrills);			
		
		lstPropInt.append(nDrill1);
		lstPropInt.append(nDrill2);	
		
		lstBeams[1] = bmFemale;
		int nInvalid;
		for(int i = 0; i < ssBeams.length(); i++)
		{
			if (!ssBeams[i].vecX().isParallelTo(bmFemale.vecX()))
			{
				lstBeams[0] = ssBeams[i];
				tsl.dbCreate(scriptName(), vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, 
					lstPropInt, lstPropDouble, lstPropString ); // create new instance		
			}	
		}
		eraseInstance();
		return;
	}	
	
// stop
	if (_Beam.length() < 2)
	{
		eraseInstance();
		return;	
	}	
	if (_Beam[0].vecX().isParallelTo(_Beam[1].vecX()))
	{
		eraseInstance();
		return;		
	}
// standards
	Beam bm0, bm1;
	bm0 = _Beam[0];
	bm1 = _Beam[1];

	Vector3d vx, vy, vz;

// ints
	int nSide2 = nArSide[sArSide.find(sSide2)];

// add triggers
	String sTrigger[] = {"Ausrichtung Bohrung Hauptträger wechseln"};//, T("Remove Point")
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);

// trigger
	if (_bOnRecalc && _kExecuteKey==sTrigger[0]) 
	{
		if (sSide2 == sArSide[0])// bottom
			sSide2.set(sArSide[1]);
		else
			sSide2.set(sArSide[0]);				
	}
		
// cut
	Cut ct(_Pt0 - _Z1 * dGap, _Z1);
	bm0.addTool(ct,1);
			
// Display
	Display dp(251);

// reference
	Point3d ptRef = _Pt0;
	CoordSys csOff;
	csOff.setToTranslation(_X1 * dXOff + _Y1 * dYOff);
	ptRef.transformBy(csOff);
	ptRef.vis(1);
	
// Body
	Body bd(ptRef - _X0 *  dLength, ptRef, dDiam/2);
	bd.transformBy(_X0 * dDepthDrill);
	
// Maindrill in plate
	Drill drMain(ptRef - _X0 * (dLength + dSink1), ptRef + _X0 * dSink2, dDiam/2);
	drMain.transformBy(_X0 * dDepthDrill);	
	bm0.addTool(drMain);
	bm1.addTool(drMain);



// map the drills for shopdrawing
	Map mapShop;
	int nDrillIndex = -1;


// collect Points to dim
	Point3d  ptDimTop[0], ptDimSide[0], ptDimFront[0];
	ptDimSide.append(ptRef - _Y0 * 0.5 * dDiam);
	ptDimSide.append(ptRef + _Y0 * 0.5 * dDiam);
			
	ptDimTop.append(ptRef - _X0 * (dLength - dDepthDrill));			
	ptDimTop.append(ptRef + _X0 * dDepthDrill);	
	
	
	
	ptDimFront.append(ptRef + _Z0 * 0.5 * dDiam);		
	ptDimFront.append(ptRef - _Z0 * 0.5 * dDiam);	



// drills 1
	if (dOffStart > 0.5 * dLength)
		dOffStart.set(U(20));
	Point3d ptDr1 = ptRef - _X0 * (dLength-dDepthDrill - dOffStart) + _Z0 * (0.5 * bm0.dD(_Z0));
	ptDr1.transformBy(-_Z0  * _Z0.dotProduct(ptRef-bm0.ptCen()));
	_Z0.vis(ptDr1,150);
	double dDr1Depth = dDepthPeg1;
	if (dDr1Depth == 0) dDr1Depth = bm0.dD(_Z0);
	Drill dr1(ptDr1,ptDr1 - _Z0 * dDr1Depth ,dDiamDrills/2);
	Drill dr1Bd(ptDr1,ptDr1 - _Z0 * bm0.dD(_Z0) ,dDiamDrills/2);
	for (int i = 0; i < nDrill1; i++)
	{
		bm0.addTool(dr1);
		bd.addTool(dr1Bd);
		dr1.transformBy(_X0 * dOff1);	
		dr1Bd.transformBy(_X0 * dOff1);
		nDrillIndex++;
		Map mapDrill;
		mapDrill.setPoint3d("ptStart", ptDr1);
		mapDrill.setPoint3d("ptEnd", ptDr1 - _Z0 * dDr1Depth);
		mapDrill.setDouble("dDiamDrills",dDiamDrills);		
		mapShop.setMap("drill"+	nDrillIndex, mapDrill);
		ptDr1.transformBy(_X0 * dOff1);
	}
	

// drills 2
	if (dOffEnd > 0.5 * dLength)
		dOffEnd.set(U(20));
	Point3d ptDr2 = ptRef + _X0 * (dDepthDrill - dOffEnd);
	double dYY = _Y1.dotProduct(ptRef-bm1.ptCen());
	ptDr2 = ptDr2 + _Y1 * (nSide2 * 0.5 * bm1.dD(_Y1) - dYY);
	_Y1.vis(ptDr2,3);	
	double dDr2Depth = dDepthPeg2;
	if (dDr2Depth == 0) dDr2Depth = bm1.dD(_Y1);
	Drill dr2(ptDr2,ptDr2 - nSide2 * _Y1 * dDr2Depth ,dDiamDrills/2);
	Drill dr2Bd(ptDr2,ptDr2 - nSide2 * _Y1 * bm1.dD(_Y1),dDiamDrills/2);
	for (int i = 0; i < nDrill2; i++)
	{
		bm1.addTool(dr2);
		bd.addTool(dr2Bd);
		dr2.transformBy(-_X0 * dOff2);
		dr2Bd.transformBy(-_X0 * dOff2);	
		nDrillIndex++;
		Map mapDrill;
		mapDrill.setPoint3d("ptStart", ptDr2);
		mapDrill.setPoint3d("ptEnd", ptDr2 - nSide2 * _Y1 * dDr2Depth);
		mapDrill.setDouble("dDiamDrills",dDiamDrills);		
		mapShop.setMap("drill"+	nDrillIndex, mapDrill);
		ptDr1.transformBy(-_X0 * dOff2);					
	}	

// draw the body
	dp.draw(bd);


// output
	setCompareKey(String(nDrill1) + String(nDrill2) + String(dLength) + String(dDiam) + String(dOffStart) + String(dOff1) + 
		String(dOffEnd) + String(dOff2) + String(abs(_Z0.dotProduct(_Y1))));
	model("Bf-Rohrverbinder " + dLength +  "/" + dDiam);
	material("verzinkt");
	dxaout("Length", dLength / U(1,"mm"));
	dxaout("Diameter", dDiam / U(1,"mm"));
	dxaout("Info", "Werk");
	Hardware( "Stabdübel", "Stabdübel", "Stabdübel", dDr1Depth - U(5), U(12), nDrill1, "galvanisch verz.", "Werk");
	Hardware( "Stabdübel", "Stabdübel", "Stabdübel", dDr2Depth - U(5), U(12), nDrill2, "galvanisch verz.", "Montage");
	
//export to dxa if linked to element
	Element el;
	el = bm0.element();
	if (el.bIsValid()){
		exportWithElementDxa(el);
		Map mapSub;
		mapSub.setString("Name", scriptName());
		mapSub.setInt("Qty", 1 );
		mapSub.setDouble("Width", 0 );
		mapSub.setDouble("Length", dLength );
		mapSub.setDouble("Height", dDiam );				
		mapSub.setString("Mat", "");
		mapSub.setString("Grade", "");
		mapSub.setString("Info", "");
		mapSub.setString("Volume", "");						
		mapSub.setString("Profile", "");	
		mapSub.setString("Label", "");					
		mapSub.setString("Sublabel", "");	
		mapSub.setString("Type", scriptName() + ": " + dLength + "x" + dDiam);	
		//mapSub.setInt("Iconside",nSide);					
		_Map.setMap("TSLBOM", mapSub);
	}	

		
// write to map
	//Map mapShop;
	mapShop.setVector3d("vx", _X0);
	mapShop.setVector3d("vy", _Y0);
	mapShop.setVector3d("vz", _Z0);	
	mapShop.setPoint3d("ptOrg", ptRef + _X0 * dDepthDrill);	
	mapShop.setString("desc0", scriptName() + ": " + dLength + "x" + dDiam);			
	//mapShop.setString("desc1", sInfo);
	mapShop.setPoint3dArray("ptSide", ptDimSide);
	mapShop.setPoint3dArray("ptFront", ptDimFront);
	mapShop.setPoint3dArray("ptTop", ptDimTop);	
	_Map.setMap("TslShop", mapShop);		


#End
#BeginThumbnail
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
L`"@!KHDD;1R('1@0RL,@CT(H`R?!TLDW@S1Y)79Y&M4)9CDGCUI#-R@#_]D`
`



#End
