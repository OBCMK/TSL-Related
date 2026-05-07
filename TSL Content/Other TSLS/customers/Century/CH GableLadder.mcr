#Version 7
#BeginDescription
Version 1.4   2007-03-12   th@hsbCAD.de
   - first and last crossrail also receives dynamic stretching tool to
    inside/outside rail
Version 1.3   2007-02-22   th@hsbCAD.de
   - crossrails receive dynamic stretching tool to
    inside/outside rail
Version 1.2   2006-10-30   th@hsbCAD.de
   - new properties for inside rail
   - correct naming for fire stop
   - if any dimension is smaller or equal to zero the corresponding
     beam will not be created
Version 1.1   2006-04-07   mk@hsb-cad.com
   - sublabel2 now defines the ladder as a Manufactured element
Version 1.0   2005-11-16   th@hsbCAD.de
   - creates a gable ladder
   - if component name is given, gable ladder will be created as component
     (requires CH CreateComponent.mcr to be resident in the dwg)




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
//basics and props
	U(1,"mm");
	int nDebugMaster = false;

	PropString sCompName(1,"",T("Component Name"));	
	PropString sNotes(2,"",T("Notes"));	
	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	
	String sTreated = T("Treated");
	String sWhite = T("White");
	String Types[] = {sWhite,sTreated};
	PropString sMat(3,Types,"Treated/White");

	PropInt nColor (0,171,T("Color"));	
	
	PropDouble dHeightFrontCut(17, U(100), T("Height") + " " + T("Frontcut"));
			
	PropDouble dDistTop(0, U(120), T("Distance from Top"));
	PropDouble dDistBot(1, U(500), T("Distance from Bottom"));

	PropDouble dWidth(2, U(72), T("Width Batten"));
	PropDouble dHeight(3, U(35), T("Height Batten"));

	PropDouble dWidthTiling(4, U(44), T("Width") + " " + T("Tiling Batten"));
	PropDouble dHeightTiling(5, U(35), T("Height") + " " + T("Tiling Batten"));
	PropDouble dWidthInsideRail(18, U(35), T("Width") + " " + T("Inside Rail"));
	PropDouble dHeightInsideRail(19, U(97), T("Height") + " " + T("Inside Rail"));
	PropDouble dWidthOutsideRail(6, U(35), T("Width") + " " + T("Outside Rail"));
	PropDouble dHeightOutsideRail(7, U(97), T("Height") + " " + T("Outside Rail"));
	PropDouble dWidthOutsideRailPacker(8, U(35), T("Width") + " " + T("Outside Rail Packer"));
	PropDouble dHeightOutsideRailPacker(9, U(44), T("Height") + " " + T("Outside Rail Packer"));
	PropDouble dWidthSoffitA(10, U(35), T("Width") + " " + T("Soffit Support Batten") + " A");
	PropDouble dHeightSoffitA(11, U(44), T("Height") + " " + T("Soffit Support Batten") + " A");
	PropDouble dWidthSoffitB(12, U(35), T("Width") + " " + T("Soffit Support Batten") + " B");
	PropDouble dHeightSoffitB(13, U(44), T("Height") + " " + T("Soffit Support Batten") + " B");
	PropDouble dExtLeafThick(16, U(106), T("External Leaf Thickness"));
	PropDouble dWidthFirestop(14, U(50), T("Width") + " " + T("Firestop"));
	PropDouble dHeightFirestop(15, U(35), T("Height") + " " + T("Firestop"));

		
	double dMyDistr = U(600);			
//on insert___________________________________________________________________
	if (_bOnInsert){
		_Beam.append(getBeam(T("Select bounding Beam")));
		
		// check if beam is assigned to eroofplanes
		Entity ents[] = _Beam[0].eToolsConnected();

		// find among the etools the ERoofPlane
		ERoofPlane er;
		for (int e=0; e<ents.length(); e++) {
  			if (ents[e].bIsKindOf(ERoofPlane())) {
				er = (ERoofPlane)ents[e];
   	 		_Entity.append(ents[e]);
    			break; // out of this for loop
  			}
		}

		if (!er.bIsValid()){
			 er  = getERoofPlane(T("Select Roofplane"));
  			_Entity.append(er);
		}
		
		_Element.append(getElement(T("Select Element")));
		showDialog();
		
		
		Group gr = _kCurrentGroup;
		// user wants to create a component
		if (sCompName != ""){
			if (sCompName != "" &&  (gr.namePart(0)=="") || (gr.namePart(1)=="") ) {
				reportMessage("\n" + T("Make a floor group current before inserting this TSL."));
				eraseInstance(); return;
			}
		}

		return;	
	}// end bOnInsert__________________________________________________________
	
	
// declare standards
	if (_Element.length() < 1)
	{
		eraseInstance();
		return;
	}

	Element el = _Element[0];
	if (!el.bIsValid()) return;

	CoordSys cs;
	Point3d ptOrg;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	ptOrg = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();
	
	vx.vis(ptOrg,1);
	vy.vis(ptOrg,3);
	vz.vis(ptOrg,150);		
	
	_Pt0 = ptOrg;
	
// the rafter
	Beam bm = _Beam[0];
	if (!bm.bIsValid())
		return;
			
// get eroof
	ERoofPlane er;
	Entity ents[0];
	ents = _Entity;
	for (int e=0; e<ents.length(); e++) {
		er = (ERoofPlane)ents[e];
		if (er.bIsValid())
			break;
	}
	if (!er.bIsValid()) return;

	CoordSys csEr;
	Point3d ptOrgEr;
	Vector3d vxEr,vyEr,vzEr;
	csEr= er.coordSys();
	ptOrgEr= csEr.ptOrg();
	vxEr = csEr.vecX();
	vyEr = csEr.vecY();
	vzEr = csEr.vecZ();

	vxEr.vis(ptOrgEr,1);
	vyEr.vis(ptOrgEr,3);
	vzEr.vis(ptOrgEr,150);
	
	PLine plEr = er.plEnvelope();
	plEr.vis(2);	
	Point3d ptEr[0];
	ptEr = plEr.vertexPoints(TRUE);
	ptEr = (Line(ptOrgEr,-vz)).orderPoints(ptEr);
	if (ptEr.length() < 1)
		return;
	ptEr[0].vis(2);
	
// get overhang
	double dOverHang = vz.dotProduct(ptEr[0] - ptOrg);

// get eave point at rafter
	Plane pn(bm.ptCen() + vz * 0.5 * bm.dD(vz), vxEr);
	Point3d ptDistr[0];
	ptDistr = plEr.intersectPoints(pn);
	if (ptDistr.length() < 1)
		return;
	ptDistr= Line(ptEr[0], vyEr).orderPoints(ptDistr);
	
// Ladder PLine
	Point3d ptLadder[0];
	ptLadder.append(ptDistr[0]);
	ptLadder.append(ptDistr[1]);	
	ptLadder.append(ptDistr[1] + vz * vz.dotProduct(ptEr[0]-ptDistr[0]));	
	ptLadder.append(ptDistr[0] + vz * vz.dotProduct(ptEr[0]-ptDistr[0]));	

	
// define insertion point at eave
	Point3d ptEave = ptDistr[0];
	Point3d ptRidge = ptDistr[1];
	ptDistr[0].transformBy(vyEr * (dDistBot + dWidth) -vzEr * dHeightTiling);	
	ptDistr[1].transformBy(-vyEr * (dDistTop+ dWidth)-vzEr * dHeightTiling);		
	ptDistr[0].vis(1);
	ptDistr[1].vis(3);	
	
// distribution
	double dDist = abs(vyEr.dotProduct(ptDistr[0]-ptDistr[1]));
	double dNum = dDist / dMyDistr ;
	int nNum =  dNum + 0.5;
	

	
//Display
	Display dp(nColor);
	dp.dimStyle(sDimStyle);	
		
// define cuts
	Vector3d vxCut = vyEr.crossProduct(_ZW).crossProduct(_ZW);
	Cut ctEave(ptEave, vxCut);
	Cut ctRidge(ptRidge, -vxCut);
	Cut ctFrontCut(ptEave - _ZW * dHeightFrontCut , -_ZW);	
	
	double dBattenLength = abs(vz.dotProduct(ptEr[0]-ptDistr[0])-(2*dWidthOutsideRail));//+dWidthInsideRail));
	ptEr[0].vis(3);
	ptDistr[0].vis(5);
// declare insertion points
	// firestop
	double dOutsideZones;
	for (int i = 1; i < 6; i++)
		dOutsideZones = dOutsideZones + el.zone(i).dH();
	Point3d ptFireStop = ptEave + vz * (vz.dotProduct(ptOrg - ptEave) + dOutsideZones) - 
		vzEr * (dHeight + dHeightTiling) ;	
	
	// create Soffit
	Point3d ptSoffit = ptFireStop + vz * (dExtLeafThick + dWidthFirestop);
	ptSoffit.vis(3);	
		
	// declare debugBody and beam collection
	Body bd;
	Beam bmComp[0], bm1, bmCR[0];	
	
// distribute debug bodies	or beams
	if (nDebugMaster){// first and last
		bd = Body(ptDistr[0] + vz * dWidthOutsideRail, vz, vyEr, vzEr, dBattenLength , dWidth, dHeight,1,-1,-1);
		dp.draw(bd);
		bd = Body(ptDistr[1] + vz * dWidthOutsideRail, vz, vyEr, vzEr, dBattenLength , dWidth, dHeight,1,1,-1);
		dp.draw(bd);
	}

// check valid input
	int bOk = FALSE;
	if (nDebugMaster || (dBattenLength > 0 && dWidth>0 && dHeight>0))
		bOk = TRUE;
	
// distribute bodies or beams
	if(nNum > 2 && bOk){  
		for (int i = 0; i < nNum; i++){
			Point3d ptIns = ptDistr[1] - vyEr * (i+1) * dMyDistr + vz * dWidthOutsideRail;
			if (vyEr.dotProduct(ptIns - ptDistr[0] ) > dWidth){
				if (nDebugMaster){
					bd = Body(ptIns , vz, vyEr, vzEr, dBattenLength , dWidth, dHeight,1,1,-1);
					dp.draw(bd);
				}
				else{
					bm1.dbCreate(ptIns , vz, vyEr, vzEr, dBattenLength , dWidth, dHeight,1,1,-1);
					bmComp.append(bm1);	
				}
			}
			else{
				if (nDebugMaster){
					bd = Body(ptDistr[0] + vz * dWidthOutsideRail , vz, vyEr, vzEr, dBattenLength , dWidth, dHeight,1,1,-1);
					dp.draw(bd);
				}					
				else{
					bm1.dbCreate(ptDistr[0] + vz * dWidthOutsideRail , vz, vyEr, vzEr, dBattenLength , dWidth, dHeight,1,1,-1);					
					bmComp.append(bm1);	
				}
			}
		}
	}
	else if(dDist < dMyDistr && bOk){
		if (nDebugMaster){
			bd = Body(ptDistr[1] + vz * dWidthOutsideRail , vz, vyEr, vzEr, dBattenLength , dWidth, dHeight,1,-1,-1);
			dp.draw(bd);
			bd = Body(ptDistr[0] + vz * dWidthOutsideRail , vz, vyEr, vzEr, dBattenLength , dWidth, dHeight,1,1,-1);
			dp.draw(bd);
		}
		else{
			bm1.dbCreate(ptDistr[1] + vz * dWidthOutsideRail , vz, vyEr, vzEr, dBattenLength , dWidth, dHeight,1,-1,-1);				
			bmComp.append(bm1);		
			bm1.dbCreate(ptDistr[0]  + vz * dWidthOutsideRail, vz, vyEr, vzEr, dBattenLength , dWidth, dHeight,1,1,-1);			
			bmComp.append(bm1);	
		}			
	}
	else{
		if (bOk){
			if (nDebugMaster){
				bd = Body(ptDistr[1] + vz * dWidthOutsideRail , vz, vyEr, vzEr, dBattenLength , dWidth, dHeight,1,-1,-1);
				bd.transformBy(-vyEr * dMyDistr);
				dp.draw(bd);
				bd = Body(ptDistr[0]  + vz * dWidthOutsideRail, vz, vyEr, vzEr, dBattenLength , dWidth, dHeight,1,1,-1);
				dp.draw(bd);
			}
			else{
				bm1.dbCreate(ptDistr[1] + vz * dWidthOutsideRail , vz, vyEr, vzEr, dBattenLength , dWidth, dHeight,1,-1,-1);
				bm1.transformBy(-vyEr * dMyDistr);			
				bmComp.append(bm1);			
				bm1.dbCreate(ptDistr[0] + vz * dWidthOutsideRail , vz, vyEr, vzEr, dBattenLength , dWidth, dHeight,1,1,-1);			
				bmComp.append(bm1);	
					
			}
		}			
	}	
	
	
	for (int i = 0; i < bmComp.length(); i++){
		bmComp[i].setColor(1);
		bmComp[i].setName("Crossrail");
		bmComp[i].setGrade(sMat);
		bmComp[i].setSubLabel2("Manufactured Element");			
	}
	// assign the beams to crossrail collection
	bmCR = bmComp;


		
		
// show bodies in debug mode
	if (nDebugMaster){
		//reportNotice("\n" + dBattenLength + " " + dWidthTiling + " / " + dHeightTiling);
	// create Tiling Batten
		bd = Body(ptEave + vz * dBattenLength/2 , vyEr, vxEr, vzEr, U(10000) , dWidthTiling, dHeightTiling,0,0,-1);
		bd.addTool(ctEave,1);
		bd.addTool(ctRidge,1);
		bd.addTool(ctFrontCut,0);	
		dp.color(255);	
		dp.draw(bd);

	// create Inside Rail
		bd = Body(ptEave, vyEr, vxEr, vzEr, U(10000) , dWidthOutsideRail, dHeightOutsideRail,0,1,-1);
		bd.addTool(ctEave,1);
		bd.addTool(ctRidge,1);
		bd.addTool(ctFrontCut,0);	
		dp.color(1);		
		dp.draw(bd);

			
	// create Outside Rail
		bd = Body(ptEave + vz * (dBattenLength + dWidthOutsideRail), vyEr, vxEr, vzEr, U(10000) , dWidthOutsideRail, dHeightOutsideRail,0,1,-1);
		bd.addTool(ctEave,1);
		bd.addTool(ctRidge,1);
		bd.addTool(ctFrontCut,0);	
		dp.color(1);		
		dp.draw(bd);
	
	// create Outside Rail Packer
		bd = Body(ptEave + vz * (dBattenLength + dWidthOutsideRail) - vyEr * dHeightOutsideRail, vyEr, vxEr, vzEr, 
					U(10000) , dWidthOutsideRailPacker, dHeightOutsideRailPacker,0,1,-1);
		bd.addTool(ctEave,1);
		bd.addTool(ctRidge,1);
		bd.addTool(ctFrontCut,0);	
		dp.draw(bd);	
	
	// create FireStop
		bd = Body(ptFireStop, vyEr, vxEr, vzEr, 
					U(10000) , dWidthFirestop, dHeightFirestop,0,1,-1);		
		bd.addTool(ctEave,1);
		bd.addTool(ctRidge,1);
		bd.addTool(ctFrontCut,0);			
		dp.color(5);
		dp.draw(bd);
	

		bd = Body(ptSoffit , vyEr, vxEr, vzEr, 
					U(10000) , dWidthSoffitA, dHeightSoffitA,0,1,-1);		
		bd.addTool(ctEave,1);
		bd.addTool(ctRidge,1);
		bd.addTool(ctFrontCut,0);			
		dp.color(2);
		dp.draw(bd);
		
		bd = Body(ptSoffit , vyEr, vxEr, vzEr, 
					U(10000) , dWidthSoffitB, dHeightSoffitB,0,1,-1);		
		bd.transformBy(-vzEr * dHeightSoffitA);
		bd.addTool(ctEave,1);
		bd.addTool(ctRidge,1);
		bd.addTool(ctFrontCut,0);			
		dp.color(3);
		dp.draw(bd);		
	}// end if debugMaster	

		
//create beams and erase instance
	else{
	// check valid input
		bOk = FALSE;
		if (dBattenLength > 0 &&dWidth>0 && dHeight>0)
			bOk = TRUE;		
		
		if(bOk){
		// first and last
			bm1.dbCreate(ptDistr[0]+ vz * dWidthOutsideRail, vz, vyEr, vzEr, dBattenLength , dWidth, dHeight,1,-1,-1);
			bm1.addTool(ctEave,1);
			bm1.addTool(ctRidge,1);
			bm1.addTool(ctFrontCut,0);	
			bm1.setColor(1);	
			bm1.setName("Crossrail");
			bm1.setSubLabel2("Manufactured Element");
			bm1.setGrade(sMat);						
			bmComp.append(bm1);
			bmCR.append(bm1);
			
			bm1.dbCreate(ptDistr[1]+ vz * dWidthOutsideRail, vz, vyEr, vzEr, dBattenLength , dWidth, dHeight,1,1,-1);
			bm1.addTool(ctEave,1);
			bm1.addTool(ctRidge,1);
			bm1.addTool(ctFrontCut,0);		
			bm1.setColor(1);
			bm1.setName("Crossrail");
			bm1.setSubLabel2("Manufactured Element");
			bm1.setGrade(sMat);								
			bmComp.append(bm1);
			bmCR.append(bm1);			
		}
		
		
		// create Tiling Batten
		bOk = FALSE;
		if (bm.dL() > 0 &&dWidthTiling>0 && dHeightTiling>0)
			bOk = TRUE;		

		if(bOk){		
			bm1.dbCreate(ptEave + vz * dBattenLength/2 , vyEr, vz, vzEr, bm.dL()*2 , dWidthTiling, dHeightTiling,0,0,-1);
			bm1.addToolStatic(ctEave,1);
			bm1.addToolStatic(ctRidge,1);
			bm1.addToolStatic(ctFrontCut,0);	
			bm1.setColor(2);
			bm1.setName("Tiling Batten");
			bm1.setSubLabel2("Manufactured Element");
			bm1.setGrade(sMat);					
			bmComp.append(bm1);	
		}
		
		// create Inside Rail
		bOk = FALSE;
		if (bm.dL() > 0 && dWidthInsideRail>0 && dHeightInsideRail>0)
			bOk = TRUE;	

		if(bOk){
			bm1.dbCreate(ptEave , vyEr, vz, vzEr, bm.dL()*2 , dWidthInsideRail, dHeightInsideRail,0,1,-1);
			bm1.addToolStatic(ctEave,1);
			bm1.addToolStatic(ctRidge,1);
			bm1.addToolStatic(ctFrontCut,0);
			bm1.setColor(2);
			bm1.setName("Inside Rail");
			bm1.setSubLabel2("Manufactured Element");
			bm1.setGrade(sMat);							
			bmComp.append(bm1);
			for (int i = 0; i < bmCR.length();i++)
				bmCR[i].stretchDynamicTo(bm1);
		}	
		
		// create Outside Rail
		bOk = FALSE;
		if (bm.dL() > 0 && dWidthOutsideRail>0 && dHeightOutsideRail>0)
			bOk = TRUE;			

		if(bOk){		
			bm1.dbCreate(ptEave + vz * (dBattenLength + dWidthOutsideRail) , vyEr, vz, vzEr, bm.dL()*2 , dWidthOutsideRail, dHeightOutsideRail,0,1,-1);
			bm1.addToolStatic(ctEave,1);
			bm1.addToolStatic(ctRidge,1);
			bm1.addToolStatic(ctFrontCut,0);
			bm1.setColor(2);
			bm1.setName("Outside Rail");
			bm1.setSubLabel2("Manufactured Element");
			bm1.setGrade(sMat);
			bmComp.append(bm1);
			for (int i = 0; i < bmCR.length();i++)
				bmCR[i].stretchDynamicTo(bm1);
		}
		
		
	// create Outside Rail Packer
		bOk = FALSE;
		if (bm.dL() > 0 && dWidthOutsideRailPacker>0 && dHeightOutsideRailPacker>0)
			bOk = TRUE;		
	
		if (bOk){
			bm1.dbCreate(ptEave + vz * (dBattenLength + dWidthOutsideRail) - vyEr * dHeightOutsideRail, vyEr, vz, vzEr, 
					bm.dL()*2 , dWidthOutsideRailPacker, dHeightOutsideRailPacker,0,1,-1);
			bm1.transformBy(-vzEr * dHeightOutsideRail)	;		
			bm1.addToolStatic(ctEave,1);
			bm1.addToolStatic(ctRidge,1);
			bm1.addToolStatic(ctFrontCut,0);	
			bm1.setColor(2);	
			bm1.setName("Outside Rail Packer");
			bm1.setSubLabel2("Manufactured Element");
			bm1.setGrade(sMat);			
			bmComp.append(bm1);	
		}
		
		
	// create FireStop
		bOk = FALSE;
		if (bm.dL() > 0 && dWidthFirestop>0 && dHeightFirestop>0)
			bOk = TRUE;	
			
		if (bOk){
			bm1.dbCreate(ptFireStop, vyEr, vz, vzEr, 
					bm.dL()*2 , dWidthFirestop, dHeightFirestop,0,1,-1);		
			bm1.addToolStatic(ctEave,1);
			bm1.addToolStatic(ctRidge,1);
			bm1.addToolStatic(ctFrontCut,0);	
			bm1.setColor(2);	
			bm1.setName("Firestop");
			bm1.setSubLabel2("Manufactured Element");
			bm1.setGrade(sMat);						
			bmComp.append(bm1);	
		}


	// create soffit A
		bOk = FALSE;
		if (bm.dL() > 0 && dWidthSoffitA>0 && dHeightSoffitA>0)
			bOk = TRUE;	
		
		if (bOk){		
			bm1.dbCreate(ptSoffit , vyEr, vz, vzEr, 
					bm.dL()*2 , dWidthSoffitA, dHeightSoffitA,0,1,-1);		
			bm1.addToolStatic(ctEave,1);
			bm1.addToolStatic(ctRidge,1);
			bm1.addToolStatic(ctFrontCut,0);	
			bm1.setColor(2);
			bm1.setName("Soffit");
			bm1.setSubLabel2("Manufactured Element");
			bm1.setGrade(sMat);						
			bmComp.append(bm1);
		}
		
	// create soffit B
		bOk = FALSE;
		if (bm.dL() > 0 && dWidthSoffitB>0 && dHeightSoffitB>0)
			bOk = TRUE;
			
		if (bOk){							
			bm1.dbCreate(ptSoffit , vyEr, vz, vzEr, 
					bm.dL()*2 , dWidthSoffitB, dHeightSoffitB,0,1,-1);		
			bm1.transformBy(-vzEr * dHeightSoffitA);
			bm1.addToolStatic(ctEave,1);
			bm1.addToolStatic(ctRidge,1);
			bm1.addToolStatic(ctFrontCut,0);	
			bm1.setColor(2);	
			bm1.setName("Soffit");
			bm1.setSubLabel2("Manufactured Element");
			bm1.setGrade(sMat);				
			bmComp.append(bm1);			
		}		
		
		// user wants to create component
		if (sCompName != ""){
			Group gr = _kCurrentGroup;
			
			// declare tsl props
			TslInst tsl;
			Vector3d vecUcsX = vxEr;
			Vector3d vecUcsY = vyEr;

			Entity lstEnts[0];
			Beam lstBeams[0];
			lstBeams = bmComp;
			Point3d lstPoints[0];
			int lstPropInt[0];
			double lstPropDouble[0];
			String lstPropString[0];
			
			Point3d ptLadderMid;
			ptLadderMid.setToAverage(ptLadder);
			lstPoints.append(ptLadderMid);
			for (int i = 0; i < ptLadder.length();i++)
				lstPoints.append(ptLadder[i]);
			lstPropString.append(sDimStyle);
			lstPropString.append(sCompName);
			lstPropString.append(sNotes);
			lstPropInt.append(nColor);				
			tsl.dbCreate("CH CreateComponent", vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
							lstPropInt, lstPropDouble,lstPropString );
			//Map map;
			//map.setPLine("ComponentOutline", plLadder);
			//tsl.setMap(map);
		}
		eraseInstance();	
	}	




#End
#BeginThumbnail





#End
