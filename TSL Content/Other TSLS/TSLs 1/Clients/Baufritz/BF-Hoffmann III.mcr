#Version 8
#BeginDescription
erzeugt Hoffamnn-Verbinder als Gehrungs, Längs oder T-Verbindung
/// Version 2.0   th@hsbCAD.de   04.11.2009
/// bugfix geneigter Nebenträger T-Verbindung

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 2
#MinorVersion 0
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses Tsl erzeugt Hoffamnn-Verbinder als Gehrungs, Längs oder T-Verbindung
/// </summary>

/// <insert>
/// To insert this tsl select an element and insertion point
/// </insert>

/// <command name="Seite wechseln" Lang=de>
/// Die Ausrichtung der Bearbeitung wird gewechselt
///</ command >

/// History
/// Version 2.0   th@hsbCAD.de   04.11.2009
/// bugfix geneigter Nebenträger T-Verbindung
/// Version 1.9   th@hsbCAD.de   23.10.2009
/// Prüfung auf Z-Achse des BKS zum Zeitpunkt des Einfügens ergänzt (T-Verbindung)
/// Version 1.8   th@hsbCAD.de   15.10.2009
/// bugfix T-Verbdinungen
/// Version 1.7   th@hsbCAD.de   30.09.2009
/// bugfix bei bestimmten T-Verbdinungen
/// Version 1.6   th@hsbCAD.de   10.07.2009
///   Bei geschliffener Kontaktfläche wird nur aufstoßende Stab gestreckt
/// Version 1.5   th@hsbCAD.de   30.06.2009
///   Parameter reduziert, bei geschliffener Kontaktfläche wird die Breite auf das Rohmaß bezogen
/// Version 1.4   th@hsbCAD.de   30.06.2009
///   Versionskompatibiltät hsbCAD 2009
/// Version 1.3   th@hsbCAD.de   30.06.2009
/// neue Eigenschaft 'Kontaktfläche geschliffen' bei T-Verbindung. Die Lage der Verbindung wird um das Schleifmaß versetzt.
/// Hinweis: Bei einer Kollisionsprüfung werden Überlagerungen der Bauteile auftreten.
/// Version 1.2   th@hsbCAD.de   11.05.2009
/// katalogbasiertes Einfügen ergänzt
/// Version 1.1   th@hsbCAD.de   18.03.2009
/// - neuer Kontextbefehl Seite wechseln
/// - bei einer Abgratunge des Hauptträgers auf der Kontaktseite wird diese erkannt und als Streckfläche verwendet


// basics and props
	U(1,"mm");
	double dEps = U(0.01);
	String sArNY[] = { T("No"), T("Yes")};
	String sArType[] = { T("|Mitre|"), T("Length connection"), T("|T-Connection|"), T("|Rafter T-Connection|")};	
	PropString sType (0, sArType, T("|Connection type|"));
	sType.setDescription("Der Verbindungstyp kann nur beim Einfügen in die Zeichnung gewählt werden");
	PropString sToolIn0 (1, sArNY, T("Add tool to first beam"), 0);
	int nToolIn0 = sArNY.find(sToolIn0);
	//PropDouble dDoveW(0, U(8.7),T("Dovetail Width"));
	//PropDouble dDoveA(2, U(0),T("Dovetail Angle"));
	double dDoveW = U(8.7);
	double dDoveA = 0;
	PropDouble dDoveD(0, U(14),T("Dovetail Depth"));


	PropDouble dOffBottom(1, U(20),T("Offset from Bottom"));
	PropDouble dXOff(2, U(0),T("Offset from Center"));
	PropDouble dOffsetBetween(3, U(25), T("Offset Between"));

	PropInt nQty(0, 1, T("Quantity of Doves"));
	String sPropD4 = T("|Contact Face sanded|") + " (" + T("|T-Connection|") + ")";
	PropDouble dSanding(4, U(0), sPropD4 );
// on insert
	if (_bOnInsert)
	{
		// set properties from catalog
		setPropValuesFromCatalog(_kExecuteKey);
		
		showDialogOnce();
		int nType  = sArType.find(sType);
		Beam bmMale[0];
		Beam bmFemale;

		// set TSL Props
		TslInst tsl;
		Vector3d vUcsX = _XW;
		Vector3d vUcsY = _YW;
		Beam lstBeams[2];
		Element lstElements[0];
		Point3d lstPoints[0];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];	
		Map mapTsl;
		
		mapTsl.setInt("flip",1);
		
		lstPropString.append(sType);		
		lstPropString.append(sToolIn0);

		//lstPropDouble.append(dDoveW);
		lstPropDouble.append(dDoveD);
		//lstPropDouble.append(dDoveA);
		lstPropDouble.append(dOffBottom);
		lstPropDouble.append(dXOff);	
		lstPropDouble.append(dOffsetBetween);
		lstPropDouble.append(dSanding);		
					
	// select as mitre or length connection
		if (nType == 0 || nType == 1)
		{
			PrEntity ssE(T("Select 2 beams"), Beam());
			Beam ssBeams[0];
			while (ssBeams.length() < 2)
			{
				if (ssE.go()) {
					ssBeams= ssE.beamSet();
				}
				else
					break;
			}
			if (ssBeams.length() < 2){
				eraseInstance();
				return;
			}
			else
			{
				bmMale.append(ssBeams[0]);
				bmFemale = ssBeams[1];				
			}	
		// insertion point length connection
			if (nType == 1)
				lstPoints.append(getPoint("Select insertion point"));	
		}// end if mitre/length
		
	// select as multiple T
		else
		{
			PrEntity ssE(T("Select male beams"), Beam());
			if (ssE.go())
					bmMale= ssE.beamSet();
			if (bmMale.length() < 1){
				eraseInstance();
				return;
			}
			else
			{
				bmFemale = getBeam(T("Select female beam"));		
			}		
		}// end if t-connection


		lstBeams[1] = bmFemale;
		for(int i = 0; i < bmMale.length(); i++)
		{
			lstBeams[0] = bmMale[i];
			tsl.dbCreate(scriptName(), vUcsX,vUcsY,lstBeams, lstElements, lstPoints, 
				lstPropInt, lstPropDouble, lstPropString,_kModelSpace,mapTsl ); // create new instance		
		}
		eraseInstance();
		return;
	}// end boninsert _______________________________________________________________________________________

// set readonly
	sType.setReadOnly(TRUE);
	if (nQty<1)
		nQty.set(1);
	

		
// set props from catalog if remote inserted
	if (_bOnDbCreated && _Map.hasString("catalogEntry"))
	{
		setPropValuesFromCatalog(_Map.getString("catalogEntry"));
	}
		
// stop
	if (_Beam.length() < 2)
	{
		//reportNotice("\n*****************************************************************\n" + 
		//scriptName() + ": " + T("Incorrect amount of beams.") + "\n" + 
		// T("Tool will be deleted") +
		//"*****************************************************************");		
		eraseInstance();
		return;	
	}
	
// standards
	Beam bm0, bm1;
	bm0 = _Beam[0];
	bm1 = _Beam[1];

	Vector3d vx, vy, vz, vxC0, vxC1;
	
// limitations mitre, set to length
	if (bm0.vecX().isParallelTo(bm1.vecX()) && sArType.find(sType) != 1)
	{
		reportNotice("\n*****************************************************************\n" + 
		scriptName() + ": " + T("Incorrect beam orientation.") + "\n" + 
		T("Connection type will be set to:") + " " + T(sArType[1]) +
		"*****************************************************************");
		sType.set(sArType[1]);	
	}
		
// ints
	int nType  = sArType.find(sType);
	int nSide =  _Map.getInt("flip");
	if (nSide ==0)nSide =1;

// add triggers
	String sTrigger[] = {T("|Flip Side|")};
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);

// trigger0: 
	if (_bOnRecalc && _kExecuteKey==sTrigger[0]) 
	{
		nSide*=-1;
		_Map.setInt("flip",nSide);
	}
		
// vectors for mitre
	if (nType == 0)
	{
		_Pt0 = Line(bm0.ptCen(), bm0.vecX()).intersect(Plane(bm1.ptCen(),bm1.vecD(bm0.vecX())),0);
		vxC0 = _Pt0 - bm0.ptCen();
		vxC1 = _Pt0 - bm1.ptCen();
		vxC0.normalize();
		vxC1.normalize();	
		vxC0.vis(_Pt0,2);
		vxC1.vis(_Pt0,2);					
		vy = vxC0 + vxC1;
		
		vz = vy.crossProduct(vxC0);
		
		vx = vz.crossProduct(vy);
		vz *=nSide;
		vx.normalize();
		vy.normalize();
		vz.normalize();
		dSanding.setReadOnly(TRUE);
	}	
	else if (nType == 1)
	{
		_Pt0 = Line(bm0.ptCen(), bm0.vecX()).closestPointTo(_Pt0);
		vx = _Pt0 - bm0.ptCen();
		vx.normalize();	
		if (vx.isParallelTo(_ZU))
			vz = bm0.vecZ();
		else
			vz = bm0.vecD(_ZU);	
		vz *=nSide;					
		vy = vx.crossProduct(vz);	

		vy.normalize();
		vz.normalize();	
		dSanding.setReadOnly(TRUE);		
					
	}
	else if (nType == 2) // t-connection
	{
		LineBeamIntersect lbi(bm0.ptCen(),bm0.vecX(),bm1);
		_Pt0 = lbi.pt1() ;
		
		vx = lbi.vecNrm1();
		vx.vis(_Pt0,2);
		
		// collect all analysedCuts of the bm1
		AnalysedTool tools[] = bm1.analysedTools(); // 1 means verbose reportMessage 
		AnalysedCut aCuts[]= AnalysedCut().filterToolsOfToolType(tools,_kACHip);
		Vector3d vxN=vx;
		double dClosest=0;
		for (int i = 0; i < aCuts.length(); i++)
		{
			//aCuts[i].normal().vis(aCuts[i].ptOrg(),i);
			if (bm1.vecD(aCuts[i].vecSide()).isCodirectionalTo(-vx))
			{
				//_Pt0 = Line(bm0.ptCen(), bm0.vecX()).intersect(Plane(aCuts[i].ptOrg(),vx ),0 );
				
				if (vx.dotProduct(- aCuts[i].normal())>dClosest)
				{
					dClosest = vx.dotProduct(- aCuts[i].normal());
					vxN = - aCuts[i].normal();
					if (!vxN.isPerpendicularTo(bm0.vecX()))
						_Pt0 = Line(bm0.ptCen(), bm0.vecX()).intersect(Plane(aCuts[i].ptOrg(),vxN ),0 );	
				}
			}	
		}

		vx=vxN;
		vy = nSide* bm1.vecX();
		vz = bm1.vecD(vx.crossProduct(vy));
		
		// swap if not codirectional to _zu
		if (vz.isParallelTo(bm1.vecD(_ZU)) && !vz.isCodirectionalTo(bm1.vecD(_ZU)))
		{
			vz*=-1;
			vy*=-1;
		}
		vx.normalize();			
		vy.normalize();
		vz.normalize();	

		vx.vis(_Pt0, 1);
		vy.vis(_Pt0, 3);
		vz.vis(_Pt0, 150);

		// publish vx
		_Map.setVector3d("vx",vx);		
		
	// calc sanding side
		Vector3d vzSanding = -bm1.vecD(vx);
		Vector3d vzArSanding[] = {bm1.vecY(),bm1.vecZ(),-bm1.vecY(),-bm1.vecZ()};
		//version hsbCAD 2009:
		int nFace;
		for (int i=0;i<vzArSanding.length();i++)
			if (vzArSanding[i].isCodirectionalTo(vzSanding))
			{
				nFace=i;
				break;
			}
			
		//version hsbCAD 2009+:
		//int nFace = vzArSanding.find(vzSanding);
	
	// set/get sanding sides from submap
		Map mapSanding = bm1.subMap("Sanding");
		int bHasSandedFace;
		Map mapFace;
		if (mapSanding.hasMap("Face_"+nFace))
		{
			mapFace= mapSanding.getMap("Face_"+nFace);
			bHasSandedFace=true;
		}
		
		double dOldSandingDepth =mapFace.getDouble("SandingDepth");
		if (abs(dOldSandingDepth-dSanding)>dEps)
		{
			mapFace.setDouble("SandingDepth",dSanding);
		}
		
		// manipulate all hoffman connected beams at same side
		if (_bOnDbCreated || _kNameLastChangedProp == sPropD4)
		{
			Entity entTools[]=bm1.eToolsConnected();
			//int nCnt;
			for (int i = 0; i < entTools.length(); i++)
			{
				TslInst tsl = (TslInst)entTools[i];
				// change the property if the following conditions apply
				//   # tsl is valid and has same name
				//   # orientation is on same face
				//   # sanding property varies and T-connection
				if (tsl.bIsValid()  && tsl!=_ThisInst && tsl.scriptName().makeUpper() == scriptName().makeUpper() &&
					tsl.map().getVector3d("vx").isCodirectionalTo(vx) && tsl.propDouble(4)!=dSanding && tsl.propString(0)==sArType[2])//
				{
					tsl.setPropDouble(4,dSanding);
					//nCnt++;	
				}	
				
			}
			//if (nCnt>0)
			//	reportNotice("\n" + scriptName() + ": " + nCnt + " " + T("|Connection(s) on face|") + " " + nFace + " " + T("|adjusted to Sanding|") + " " + dSanding);
			mapSanding.setMap("Face_"+nFace,mapFace);
			bm1.setSubMap("Sanding", mapSanding);			
		}			
	}
	else
	{
		reportNotice("\n**invalidtype**");
		eraseInstance();
		return;			
	}
	
	
	vx.vis(_Pt0, 1);
	vy.vis(_Pt0, 3);
	vz.vis(_Pt0, 150);

// add cuts
	Cut ct0, ct1;
	if (nType == 0 || nType == 1)
	{
		ct0 = Cut(_Pt0, vx);
		bm0.addTool(ct0,1);	
		ct1 = Cut(_Pt0, -vx);
		bm1.addTool(ct1,1);	
	}
	else if (nType == 2)
	{
		ct0 = Cut(_Pt0+vx*dSanding, vx);
		bm0.addTool(ct0,1);	
	}


// reference point
	Point3d ptRef = Line(_Pt0,vz).intersect(Plane(bm1.ptCen(),bm1.vecD(vz)),0.5 * bm1.dD(vz));
	//ptRef =  _Pt0 + vz * vz.dotProduct(ptRef-_Pt0);


//Offset from the Bottom of the dovetail
	double dYHeight;
	if (!bm0.vecX().isParallelTo(vx))
	{
		// detect the height at intersection 
		Body bdTest(_Pt0,vx,vy,vz,U(.5), bm0.dD(vy),U(1000),0,0,0);
		
		Body bdInt0 = bm0.realBody();
		bdTest.vis(2);
		bdInt0.intersectWith(bdTest);
		Body bdInt1 = bm1.realBody();
		bdInt1.intersectWith(bdTest);		
		bdInt0.addPart(bdInt1);
		bdInt0.vis(2);
		dYHeight = bdInt0.lengthInDirection(vz) - dOffBottom;
		
		ptRef = _Pt0 + vz*.5*bdInt0.lengthInDirection(vz);
	}
	else if (bm0.dD(vz)>bm1.dD(vz))
		dYHeight = bm1.dD(vz) - dOffBottom;
	else
		dYHeight = bm0.dD(vz) - dOffBottom;

//basics and props to make the dovetail
	double dAlfa = dDoveA;
	ptRef.transformBy(vy *dXOff);
	ptRef.vis(2);	

// Display
	Display dp(4);

// the hoffmann connector has a fixed geometry
	// dDoveW = 8.7mm;
	double dDoveW2 = U(16);
	double dDoveDepth = U(12);
	
// PLine
	PLine pl(vz);
	pl.addVertex(ptRef + vy * 0.5 * dDoveW);
	pl.addVertex(ptRef + vy * 0.5 * dDoveW2 + vx * dDoveD);
	pl.addVertex(ptRef - vy * 0.5 * dDoveW2 + vx * dDoveD);
	pl.addVertex(ptRef - vy * 0.5 * dDoveW);
	if(nToolIn0)
	{
		pl.addVertex(ptRef - vy * 0.5 * dDoveW2 - vx * dDoveD);	
		pl.addVertex(ptRef + vy * 0.5 * dDoveW2 - vx * dDoveD);
	}
	pl.close();
	pl.projectPointsToPlane(Plane(ptRef,bm1.vecD(vz)),bm1.vecD(vz));

// calc sanding ref point
	//Point3d pt0 = ptRef + vy * 0.5 * dDoveW;
	//Point3d pt1 = 	ptRef + vy * 0.5 * dDoveW2 + vx * dDoveDepth;
	//Line lnDoveEdge(pt0,pt0-pt1);
	//Point3d pt2 = lnDoveEdge.intersect(Plane(ptRef,vx),-dSanding);
	//pt0.vis(5);
	//double dDoveWSanded = abs(vy.dotProduct(ptRef-pt2))*2;


// the doves
	// basic ref offset
	ptRef.transformBy(-vy * (nQty-1)/2 * dOffsetBetween);
	pl.transformBy(-vy * (nQty-1)/2 * dOffsetBetween);	
	for (int i = 0; i < nQty; i++)
	{
		Dove dv0 (ptRef+vx*dSanding, vy, vz, -vx, dDoveW, dYHeight, dDoveD, dAlfa, _kFemaleEnd);	
		dv0.setDepthCorrection(FALSE);
		if(nToolIn0) bm0.addTool(dv0);

		
		Dove dv1 (ptRef, vy, vz, vx, dDoveW, dYHeight, dDoveD, dAlfa, _kFemaleSide);	
		// depreciated since only the male should be stretched
		// Dove dv1 (ptRef-vx*dSanding, vy, vz, vx, dDoveWSanded, dYHeight, dDoveD+dSanding, dAlfa, _kFemaleSide);			
		
		dv1.setDepthCorrection(FALSE);
		bm1.addTool(dv1);

		/*Dove dv2 (ptRef, vy, vz, -vx, dDoveW, dYHeight, dDoveD, dAlfa, _kFemaleSide);	
		dv2.setDepthCorrection(FALSE);
		dv2.excludeMachineForCNC(_kAnyMachine);
		bm1.addTool(dv2);*/
						
		// draw
		dp.draw(pl);
		ptRef.transformBy(vy * dOffsetBetween);		
		pl.transformBy(vy * dOffsetBetween);	
	}

			
// display
			
	
// check elements
	Element el0,el1;
	el0 = _Beam[0].element();
	el1 = _Beam[1].element();

// add weinmann drills if elements are different
	if (el0 != el1){
		Vector3d vyDr = _Beam[0].vecD(_X1);
		assignToElementGroup(el0, TRUE, 0, 'E');
		Vector3d vzEl = el0.vecZ();
		Point3d ptDr = _Pt0 - vzEl * (vzEl.dotProduct(_Pt0 - el0.zone(1).ptOrg()) - el0.zone(1).dH());
		ElemDrill elDr(1, ptDr, -vzEl,el0.zone(1).dH() + U(2), U(50),1 );
		el0.addTool(elDr);			
		ptDr.vis(3);
	}	
	









#End
#BeginThumbnail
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
K<9QQQQ1'96FSR_LD`0Q^25$8QL_N_3D\5<1%C1410J*,*JC``]!28TC_V3.<
`





#End
