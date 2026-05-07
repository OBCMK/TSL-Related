#Version 7
#BeginDescription
Version 1.1   16.10.2007   th@hsbCAD.de
   - Materialeigenschaften ergänzt
   - Objektfarbe kann über Farbe der Polylininen gesteuert werden
   - Stellbretter ergänzt (benötigt TSL 'hsbStellbrettnut'
   - die Kontur der Kehlbohle kann über eine optionale zusätzliche Poyllinie gesteuert werden
Version 1.0   11.10.2007   th@hsbCAD.de
DE erzeugt eine Freiformgaube aus eine 2D Polylinienkontur
EN creates a free dormer shape from a 2D polyline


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
// basics and props
	U(1,"mm");
	String sArNY[] = { T("No"), T("Yes")};
	//PropInt nXX(0, 0, T("Int"));
	PropDouble dElevation(0, U(1000), T("Elevation over 3D reference point"));
	dElevation.setDescription(T("|defines the elevation above the 3D reference point|"));	

	PropDouble dDormerAngle(4, 0, T("Roof angle dormer"));
	dDormerAngle.setDescription(T("|defines the angle of the dormer ridge|"));		
	dDormerAngle.setFormat(_kAngle);		

		
	PropDouble dThickBoard(1, U(120),"(A)  " +  T("Thickness valley board"));
	PropString sMatBoard(1,"","      " +T("|Material|"));	
	PropString sGradeBoard(2,"","      "+T("|Grade|"));	
	PropString sLabelBoard(3,"","      "+T("|Label|"));		
	dThickBoard.setDescription(T("|defines the thickness of the valley board perpendicular to the main roof|"));	
	
	PropDouble dThickRafter(2, U(60), "(B)  " + T("|Rafter|") + " " + T("|Width|"));
	PropString sMatRafter(4,"","      " +T("|Material|") + " ");	
	PropString sGradeRafter(5,"","      "+T("|Grade|") + " ");	
	PropString sLabelRafter(6,"","      "+T("|Label|")+ " ");	
	PropDouble dModule(3, U(650),"      "+ T("Module")+ " ");	

	PropString sMatPlate(7,"","(C)  " +T("|Top plate|") +" " + T("|Material|"));	
	PropString sGradePlate(8,"","      "+T("|Grade|")+ "  ");	
	PropString sLabelPlate(9,"","      "+T("|Label|")+ "  ");	
	
	PropString sMatBlock(10,"","(D)  " +T("|Stellbrett|") +" " + T("|Material|"));	
	PropString sGradeBlock(11,"","      "+T("|Grade|")+ "   ");	
	PropString sLabelBlock(12,"","      "+T("|Label|")+ "   ");	
		
	PropString sGroup(0,"",T("|Auto group dormer (seperate Level by '\')|"));	
	sGroup.setDescription(T("|Determines the group of dormer (seperate level by '\')|"));		
	
// on insert
	if (_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }
		showDialog();	
		
		ERoofPlane erp = getERoofPlane();
		_Map.setEntity("erp",erp);
				
		_Pt0 = getPoint(T("|Select 3D reference point|"));
	
		//  insertion point and direction of dormer
		Point3d ptLast;
		PrPoint ssP("\n" + T("|Select eave point of dormer|")); 
		while (1 && _PtG.length() < 2)
			if (ssP.go()==_kOk)
			{
				ptLast = ssP.value();
				_PtG.append(ptLast);
				ssP = PrPoint("\n" +  T("|Select point on projected dormer ridge|"), ptLast);
			}
			
		// the frontal contour
		EntPLine epl = getEntPLine(T("|Select closed pline which describes the contour|"));
		_Map.setEntity("pl0",epl);	
		

		PrEntity ssVB(T("Select (optional) pline which defines projected front view of valley board"), EntPLine());
  		if (ssVB.go())
		{
			Entity ents[0];
    		ents = ssVB.set();
			for (int i = 0; i < ents.length(); i++)
				if(ents[i].bIsKindOf(EntPLine()))
				{
					// store as entity in global map
					_Map.setEntity("plValleyBoard", ents[i]);
					break;					
				}
		}
	
			
		_PtG.append(getPoint(T("|Select reference point on 2D contour|")));		
		
		//get plate plines	
		PrEntity ssPlate(T("Select (optional) plines which describe plates"), EntPLine());
  		if (ssPlate.go()){
			Entity ents[0];
    		ents = ssPlate.set();
			int n = 0;
			for (int i = 0; i < ents.length(); i++)
				if(ents[i].bIsKindOf(EntPLine()))
				{
					// store as entity in global map
					_Map.setEntity("plPlate" + n , ents[i]);
					n ++;					
				}
		}


		//get stellbrett plines	
		PrEntity ssBlock(T("Select (optional) plines which describe blockings"), EntPLine());
  		if (ssBlock.go()){
			Entity ents[0];
    		ents = ssBlock.set();
			int n = 0;
			for (int i = 0; i < ents.length(); i++)
				if(ents[i].bIsKindOf(EntPLine()))
				{
					// store as entity in global map
					_Map.setEntity("plBlock" + n , ents[i]);
					n ++;					
				}
		}
		return;
	}	
//end on insert_____________________________________________________________________________

// get the entities
	ERoofPlane erp;
	PLine pl0, plPlate[0],plValleyBoard, plBlock[0];
	int bHasPline = FALSE, bHasValleyBoardPline = FALSE;	
	int nColorBoard = 20,nColorPlate = 4,nColorRafter = 56,nColorBlock=94;		
	for (int i = 0; i < _Map.length(); i++){
		Entity ent;
		// checking roofplane
		if (_Map.hasEntity("erp"))
		{
			ent =  _Map.getEntity("erp");
			if (_Entity.find(ent)< 0)
				_Entity.append(ent);
			erp = (ERoofPlane)ent;
		}
		
		//checking pline
		if (_Map.hasEntity("pl0"))
		{
			ent =  _Map.getEntity("pl0");
			if (_Entity.find(ent)< 0)
				_Entity.append(ent);
			setDependencyOnEntity(ent);
			EntPLine epl = (EntPLine)ent;
			if (epl.bIsValid())
			{
				pl0 = epl.getPLine();
				nColorRafter = epl.color();
				bHasPline = true;
			}
		}	

		//checking pline
		if (_Map.hasEntity("plValleyBoard"))
		{
			ent =  _Map.getEntity("plValleyBoard");
			if (_Entity.find(ent)< 0)
				_Entity.append(ent);
			setDependencyOnEntity(ent);				
			EntPLine epl = (EntPLine)ent;
			if (epl.bIsValid())
			{
				plValleyBoard = epl.getPLine();
				nColorBoard = epl.color();
				bHasValleyBoardPline = true;
			}
		}			
		

		//checking plate pline
		if (_Map.hasEntity("plPlate" + i))
		{
			ent =  _Map.getEntity("plPlate" + i);
			if (_Entity.find(ent)< 0)
				_Entity.append(ent);
			EntPLine epl = (EntPLine)ent;
			if (epl.bIsValid())
			{
				nColorPlate = epl.color();
				plPlate.append(epl.getPLine());	
			}
		}	

		//checking plate pline
		if (_Map.hasEntity("plBlock" + i))
		{
			ent =  _Map.getEntity("plBlock" + i);
			if (_Entity.find(ent)< 0)
				_Entity.append(ent);
			EntPLine epl = (EntPLine)ent;
			if (epl.bIsValid())
			{
				nColorBlock = epl.color();
				plBlock.append(epl.getPLine());	
			}
		}
	}


	
// stopp
	
	if (!bHasPline  || !erp.bIsValid())
	{
		eraseInstance();
		return;	
	}	

// add triggers
	String sTrigger[] = {T("|Generate Dormer|")};
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);


// Group
	int bAutoGroup = FALSE;
	Group gr();
	if (sGroup != "")
	{	
		gr.setName(sGroup);
		gr.addEntity(_ThisInst, TRUE);
		bAutoGroup = TRUE;
	}
// convert pline into linesegs
	pl0.convertToLineApprox(U(.5)); 



// declare standards
	Point3d ptOrg;
	Vector3d vx,vy,vz, vyN, vyDir;
	ptOrg = erp.coordSys().ptOrg();
	vx=erp.coordSys().vecX();
	vy=erp.coordSys().vecY();
	vz=erp.coordSys().vecZ();
	vyN = vy.crossProduct(_ZW).crossProduct(-_ZW); vyN.normalize();

	
	vx.vis(ptOrg, 1);
	vy.vis(ptOrg, 3);
	vz.vis(ptOrg, 150);
	vyN.vis(ptOrg, 3);
	
// relocate grips
	_PtG[0] = _PtG[0] - _ZW * (_ZW.dotProduct(_PtG[0] -_Pt0) - dElevation); // eave point
	_PtG[1] = _PtG[1] - _ZW * (_ZW.dotProduct(_PtG[1] -_Pt0) - dElevation); // eave point
	//set pitch
	CoordSys csRot;
	csRot.setToRotation(dDormerAngle, vx, _PtG[0]);
	_PtG[1].transformBy(csRot);
	
	vyDir = _PtG[1] - _PtG[0];vyDir.normalize();		vyDir.vis(ptOrg, 6);
	for (int i = 0; i < _PtG.length(); i++)
		_PtG[i].vis(i);	
//	_PtG[1] = _PtG[1] - _ZW * (_ZW.dotProduct(_PtG[1] -_Pt0) - dElevation);
	
// transform plines
	CoordSys csTrans;
	csTrans.setToAlignCoordSys(_PtG[2], _XW,_YW,_ZW,_PtG[0], vx,_ZW, vx.crossProduct(_ZW));
	pl0.transformBy(csTrans);
	for (int i = 0; i < plPlate.length(); i++)
	{
		plPlate[i].transformBy(csTrans);
		plPlate[i].vis(nColorPlate);	
	}
	for (int i = 0; i < plBlock.length(); i++)
	{
		plBlock[i].transformBy(csTrans);
		plBlock[i].vis(nColorBlock);	
	}	
// find the intersection at top
	Body bd(pl0, vyN * U(10),1);
	Point3d ptExtr[] = bd.extremeVertices(_ZW);
	Line ln(_PtG[0] + _ZW * _ZW.dotProduct(ptExtr[1] - _PtG[0]), vyDir);
	Point3d ptBack = ln.intersect(Plane(ptOrg, vz),0);	ptBack.vis(8);

// create Bodies
	double dRange = abs(vyDir.dotProduct(_PtG[0] - ptBack));
	bd = Body(pl0, vyDir * dRange * 2,1);
	bd.addTool(Cut(ptOrg,-vz),0);	
	Body bdKeBo;
	
	if (bHasValleyBoardPline)
	{
		plValleyBoard.transformBy(csTrans);
		plValleyBoard.convertToLineApprox(U(.5)); 
		Body bd2(plValleyBoard, vyDir * dRange * 2,1);
		bd2.addTool(Cut(ptOrg,-vz),0);
		bdKeBo = bd2;
	}
	else
		bdKeBo = bd;
	Cut ct0(ptOrg + vz * dThickBoard,vz);
	Cut ct1(ptOrg + vz * dThickBoard,-vz);
	bdKeBo .addTool(ct0,0);	
	//bdKeBo.vis(3);

// generate
// trigger0: 
	if (!(_bOnRecalc && _kExecuteKey==sTrigger[0])) 
	{
	// Display
		Display dp(nColorRafter);
		dp.draw(bd);
		if (!bHasValleyBoardPline)
			dp.color(20);
		else
			dp.color(nColorBoard);		
		dp.draw(bdKeBo);
		return;
	}

// check pitch
	double dAngle = vy.angleTo(vyN);
	//reset pitch	
	if (dDormerAngle < -65 || dDormerAngle > dAngle)
	{
		reportNotice("\n*****************************************************************\n" + 
		scriptName() + ": " + T("|Incorrect user input.|") + "\n" + 
		T("|The dormer angle may not be smaller than 65° or bigger than the angle of the main roof|") + "\n" + 
		T("|Tool will be deletd|") + "\n" +
			"*****************************************************************");
		eraseInstance();
		return;	
	}

	
// get shadow from kebo
	PlaneProfile ppShadow = bdKeBo.shadowProfile(Plane(ptOrg,vz));
	LineSeg lsShadow = ppShadow.extentInDir(vx);
	double dLengthBoard= abs(vx.dotProduct(lsShadow.ptStart()-lsShadow.ptEnd()));
	double dWidthBoard= abs(vy.dotProduct(lsShadow.ptStart()-lsShadow.ptEnd()));
	Point3d ptMid = lsShadow.ptMid();
	ppShadow.shrink(-U(100));
	lsShadow = ppShadow.extentInDir(vx);
	
	//lsShadow.vis(6);
	PLine plShadow(vz);
	plShadow.createRectangle(lsShadow,vx,vy);
	Body bdShadow(plShadow, vz * dThickBoard, 1);
	bdShadow.subPart(bdKeBo);
	bdShadow.vis(4);
	
	
// create the plates
	Beam bmPlate[0], bmRafter[0];
	PLine plExtrude[0];
	plExtrude = plPlate;
	String s[] = {sMatPlate,sGradePlate,sLabelPlate};
	int n[] = {_kTopPlate, nColorPlate};
	for (int i = 0; i < plExtrude.length(); i++)
	{
		PlaneProfile ppPlate(plExtrude[i]);
		LineSeg lsPlate = ppPlate.extentInDir(vx);
		if (!_bOnDebug)
		{
			Beam bm;
			Vector3d  vxPlate, vyPlate, vzPlate;
			vxPlate = vyDir.crossProduct(_ZW).crossProduct(-_ZW); vxPlate.normalize();
			vyPlate = -vxPlate.crossProduct(_ZW);			vyPlate.vis(lsPlate.ptMid(),3);	
			vzPlate = vxPlate .crossProduct(vyPlate);	vzPlate.vis(lsPlate.ptMid(),150);	
			
			double dWidthPlate= abs(vx.dotProduct(lsPlate .ptStart()-lsPlate .ptEnd()));
			double dHeightPlate= abs(_ZW.dotProduct(lsPlate .ptStart()-lsPlate .ptEnd()));
			
			bm.dbCreate(lsPlate.ptMid(), vxPlate , vyPlate , vzPlate ,dRange * 1.5,dWidthPlate, dHeightPlate, 1,0,0);
			bm.addToolStatic(Cut(ptOrg,-vz),1);

			bm.setMaterial(s[0]);
			bm.setGrade(s[1]);
			bm.setLabel(s[2]);	
			bm.setType(n[0]);		
			bm.setColor(n[1]);	
			if (bAutoGroup)
				gr.addEntity(bm, TRUE);
				
			bmPlate.append(bm);
		}
		else
		{
			Body bdPlate(plExtrude[i], vyDir * dRange * 1.5, 1);
			bdPlate.addTool(Cut(ptOrg,-vz),0);
			bdPlate.vis(nColorPlate);	
		}				
	}	// next i



// create the kebo
	if (!_bOnDebug)
	{
		Beam bm;
		bm.dbCreate(ptMid , vx, vy, vz,dLengthBoard,dWidthBoard, dThickBoard, 0,0,1);
		bm.addToolStatic(SolidSubtract(bdShadow));
		bm.setColor(20);	
		bm.setMaterial(sMatBoard);
		bm.setGrade(sGradeBoard);
		bm.setLabel(sLabelBoard);	
		bm.setType(_kValleyBoard);		
		if (bAutoGroup)
			gr.addEntity(bm, TRUE);	
		for (int b = 0; b < bmPlate.length(); b++)
		{
			if (bm.realBody().hasIntersection(bmPlate[b].realBody()))
				bm.addToolStatic(
					BeamCut(bmPlate[b].ptCen(),bmPlate[b].vecX(),bmPlate[b].vecY(),bmPlate[b].vecZ(),
							 bmPlate[b].dL() ,bmPlate[b].dD(bmPlate[b].vecY()),bmPlate[b].dD(bmPlate[b].vecZ()),0,0,0));		
		}		
	}
	
	
// create the rafters
	Vector3d  vyDirNorm = vyDir.crossProduct(_ZW).crossProduct(-_ZW); vyDirNorm.normalize();
	double dRangeRafters = abs(vyDirNorm.dotProduct(_PtG[0] - ptBack));
	Body bdAllRafters[0];
	int nNum=(dRangeRafters - 2 * dThickRafter) / dModule+1;
	for (int i = 0; i < nNum; i++)
	{
		Body bdRafter = bd;
		bdRafter .addTool(Cut(_PtG[0] + vyN * i * dModule,-vyN),0);	
		bdRafter .addTool(Cut(_PtG[0] + vyN * (i * dModule + dThickRafter),vyN),0);	
		bdRafter .addTool(Cut(ptOrg + vz * dThickBoard,-vz),0);	
		bdAllRafters.append(bdRafter);
		PlaneProfile ppShadowRafter = bdRafter.shadowProfile(Plane(_PtG[0] + vyN * i * dModule,vyN));
		LineSeg lsShadowRafter = ppShadowRafter.extentInDir(vx);
		double dLengthRafter= abs(vx.dotProduct(lsShadowRafter.ptStart()-lsShadowRafter.ptEnd()));
		double dWidthRafter= abs(_ZW.dotProduct(lsShadowRafter.ptStart()-lsShadowRafter.ptEnd()));	
		Point3d ptMid = lsShadowRafter.ptMid();
		lsShadowRafter.vis(1);
		ppShadowRafter.shrink(-U(100));
		lsShadowRafter = ppShadowRafter.extentInDir(vx);	
		PLine plShadowRafter(vyN);
		plShadowRafter.createRectangle(lsShadowRafter,vx,_ZW);
		Body bdShadowRafter(plShadowRafter, vyN * dThickRafter, 1);
		bdShadowRafter.subPart(bdRafter);
		//bdShadowRafter.vis(3);
		lsShadowRafter.ptMid().vis(1);
		if (!_bOnDebug)
		{
			Beam bm;
			bm.dbCreate(ptMid, -vx, _ZW, vyN,dLengthRafter,dWidthRafter, dThickRafter, 0,0,1);
			bm.addToolStatic(SolidSubtract(bdShadowRafter));
			bm.setColor(56);
			bm.setMaterial(sMatRafter);
			bm.setGrade(sGradeRafter);
			bm.setLabel(sLabelRafter);	
			bm.setType(_kRafter);	
			bmRafter.append(bm);				
			if (bAutoGroup)
				gr.addEntity(bm, TRUE);
			for (int b = 0; b < bmPlate.length(); b++)
			{
				if (bm.realBody().hasIntersection(bmPlate[b].realBody()))
					bm.addToolStatic(
						BeamCut(bmPlate[b].ptCen(),bmPlate[b].vecX(),bmPlate[b].vecY(),bmPlate[b].vecZ(),
								 bmPlate[b].dL() ,bmPlate[b].dD(bmPlate[b].vecY()),bmPlate[b].dD(bmPlate[b].vecZ()),0,0,0));	
			}
			
		}
		bdRafter.vis(i);			
	}
	
	
// create the blockings
	plExtrude = plBlock;
	
	// declare tsl props
	TslInst tsl;
	Vector3d vecUcsX = vyN;
	Vector3d vecUcsY = vx;
	Beam lstBeams[0];
	Entity lstEnts[0];
	int lstPropInt[0];
	double lstPropDouble[] = {U(5), U(5), U(2)};
	String lstPropString[0];
	Point3d lstPoints[0];

	for (int i = 0; i < plExtrude.length(); i++)
	{
		lstBeams.setLength(0);
		Body bdBlock(plExtrude[i], vyDir * dRange * 1.5, 1);
		bdBlock.addTool(Cut(ct1),1);
		bdBlock.vis(nColorBlock);	
		
		// calc the quantity of blockings needed
		int nNumIntersections;
		for (int r = 0; r < bdAllRafters.length(); r++)
			if (bdAllRafters[r].hasIntersection(bdBlock))
				nNumIntersections++;
				
				
		PlaneProfile ppPlate(plExtrude[i]);
		LineSeg lsPlate = ppPlate.extentInDir(vx);
		if (!_bOnDebug)
		{
			Beam bm;
			Vector3d  vxPlate, vyPlate, vzPlate;
			vxPlate = vyDir.crossProduct(_ZW).crossProduct(-_ZW); vxPlate.normalize();
			vyPlate = -vxPlate.crossProduct(_ZW);			vyPlate.vis(lsPlate.ptMid(),3);	
			vzPlate = vxPlate .crossProduct(vyPlate);	vzPlate.vis(lsPlate.ptMid(),150);	
			
			double dWidthPlate= abs(vx.dotProduct(lsPlate .ptStart()-lsPlate .ptEnd()));
			double dHeightPlate= abs(_ZW.dotProduct(lsPlate .ptStart()-lsPlate .ptEnd()));
			
			for (int r = 0; r < nNumIntersections-1; r++)
			{
				lsPlate.transformBy(vxPlate * vxPlate.dotProduct(bdAllRafters[r].ptCen()-lsPlate.ptMid()));
				lstBeams.setLength(0);
				bm.dbCreate(lsPlate.ptMid(), vxPlate , vyPlate , vzPlate ,dModule,dWidthPlate, dHeightPlate, 1,0,0);
				lstBeams.append(bm);
				if (r<bmRafter.length())
				{
					lstBeams.append(bmRafter[r]);
					tsl.dbCreate("hsbStellbrettnut", vecUcsX,vecUcsY,lstBeams, lstEnts, lstPoints, 
						lstPropInt, lstPropDouble, lstPropString); // create new instance
					lstBeams[1] = bmRafter[r+1];
					tsl.dbCreate("hsbStellbrettnut", vecUcsX,vecUcsY,lstBeams, lstEnts, lstPoints, 
						lstPropInt, lstPropDouble, lstPropString); // create new instance
				}
				bm.addToolStatic(ct1,0);
				bm.setMaterial(sMatBlock);
				bm.setGrade(sGradeBlock);
				bm.setLabel(sLabelBlock);	
				bm.setType(_kBlocking);		
				bm.setColor(nColorBlock);	
				if (bAutoGroup)
					gr.addEntity(bm, TRUE);
			}
		}
	}	// next i


	
	if (!_bOnDebug)	
		eraseInstance();
	
	
		


#End
#BeginThumbnail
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
(!0`4`%`'_]D`
`


#End
