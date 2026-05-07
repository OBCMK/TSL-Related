#Version 7
#BeginDescription

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
// basics and props
	//setExecutionLoops(2);
	U(1,"mm");
	String sArNY[] = {T("No"), T("Yes")};
	PropString sGKB(1,sArNY,T("with Zone"),0);
	int nArZn[] = {-5,-4,-3,-2,-1,1,2,3,4,5};
	PropInt nZn (1,nArZn,T("Zone"),3);
	
	PropString sDetH1(2,"D6",T("Outer Corner Detail"));	
	PropString sDetH2(3,"D10",T("Inner Corner Detail"));	
	PropString sDetH3(4,"D7",T(" H3 Connection Detail"));
	PropString sDetH4(5,"D8",T("H4 Connection Detail"));
	PropString sDetT(6,"D7",T("T-Connection Detail"));
	PropString sDetS(7,"D8",T("Sloped Connection Detail"));		
	PropString sDetM(8,"D8",T("Mitre Connection Detail"));	

	PropString sMat(9,"",T("Material"));	
	PropInt nSheetColor (2,3,T("Color") );	
	PropDouble dWidth(0,0,T("Width"));		
	PropDouble dHeight(1,0,T("Height"));		
	PropDouble dThick(2,0,T("Thickness"));			
	PropDouble dGap(3,0,T("Gap"));				
	PropDouble dModule(4,0,T("Module"));		

	PropInt nColor (0,171,T("Color"));		
	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	
// bOnInsert
	if(_bOnInsert){
		PrEntity ssEl("Select element(s)", Element());
		Element el[0];
  		if (ssEl.go()){
    		el = ssEl.elementSet();	
		}
		String sValidCodes[] = {"A", "B", "C", "D", "E", "F", "G", "H"};
		for (int e = 0; e < el.length(); e++){
			if (sValidCodes.find(el[e].code()) > -1)
				_Element.append(el[e]);	
		}//next e
		sDimStyle.set("HSB10");
	}
	
		
// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(171);	
	

// MASTER mode
	if (!_Map.hasInt("bSlave"))
	{
			
		
		
	// declare tsl props
		TslInst tsl;
		Vector3d vecUcsX = _XW;
		Vector3d vecUcsY = _YW;
		GenBeam lstGenBeams[0];
		Entity lstEnts[0];
		Point3d lstPoints[0];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
		lstPropInt.append(nColor);//				0 Color
		lstPropInt.append(nZn);//					1 Zone		
		lstPropInt.append(nSheetColor);//		2 SheetColor
		
		lstPropString.append(sDimStyle);//		0 Dimstyle
		lstPropString.append(sGKB);//				1 with Zone			
		lstPropString.append(sDetH1);//			2 H1 Corner			
		lstPropString.append(sDetH2);//			3 H2 Corner
		lstPropString.append(sDetH3);//			4 H3 Corner
		lstPropString.append(sDetH4);//			5 H4 Corner						
		lstPropString.append(sDetT);//			6 T-Con		
		lstPropString.append(sDetS);//			7 Sloped
		lstPropString.append(sDetM);//			8 Mitre	
		lstPropString.append(sMat);//				9 Material	

			

		Map mapTsl;
		mapTsl.setInt("bSlave", TRUE);
			
		for (int i = 0; i < _Element.length(); i++){	
			Element el = _Element[i];
			ElemZone ez;
			ez = el.zone(nZn);	
			sMat.set(ez.material());
			dWidth.set(ez.dVar("width"));				
			dGap.set(ez.dVar("gap"));				
			dModule.set(ez.dVar("module"));					
			dHeight.set(ez.dVar(5));//"max. length"
			nSheetColor.set(ez.color());
			dThick.set(ez.dH());				

			lstPropInt[2] = nSheetColor;
			lstPropString[9] = sMat;
			
			lstPropDouble.setLength(0);	
			lstPropDouble.append(dWidth);//			0 Width	
			lstPropDouble.append(dHeight);//			1 Height
			lstPropDouble.append(dThick);//			2 dThick		lstPropDouble.append(dGap);//				3 Gap
			lstPropDouble.append(dModule);//			4 Module					
			
			lstEnts.setLength(0);		
			lstEnts.append(_Element[i]);
			tsl.dbCreate(scriptName(), vecUcsX,vecUcsY,lstGenBeams, lstEnts,lstPoints,
							lstPropInt, lstPropDouble,lstPropString,_kModelSpace, mapTsl );	
			//tsl.setPropString(1,sArNY[0]);		
		}	
		eraseInstance();
		return;	
	}	// end master
	
	
	
	
//SLAVE mode_______________________________________________________________________________________________________________SLAVE mode	
	else{
		// set readOnly
		nZn.setReadOnly(TRUE);	
	
	// declare standards
		if (_Entity.length() < 1){
			eraseInstance();
			return;	
		}
		Entity entEl = _Entity[0];
		Element el = (Element)entEl;//_Element[0];
		if (!el.bIsValid()) return;

		CoordSys cs;
		Point3d ptOrg, ptMid;
		Vector3d vx,vy,vz;

		cs = el.coordSys();
		_Pt0 = cs.ptOrg();
		vx=cs.vecX();
		vy=cs.vecY();
		vz=cs.vecZ();
		PLine plOL = el.plOutlineWall();
		Point3d ptOL[] = plOL.vertexPoints(TRUE);
	
		ptMid.setToAverage(ptOL);	
		Group gr[] = el.groups();	
		
		
	// ints
		int n1_1[] = {-1,1};	
		int nGKB = n1_1[sArNY.find(sGKB)];			

	// set zone
		ElemZone ez;
		ez = el.zone(nZn);	
		if (nGKB == 1){
			if (sMat != "")		ez.setMaterial(sMat);
			else						sMat.set(ez.material());
				
			if (dWidth != 0)		ez.setDVar("width", dWidth); 	
			else						dWidth.set(ez.dVar("width"));				
				
			if (dGap != 0)	 		ez.setDVar("gap", dGap);
			else						dGap.set(ez.dVar("gap"));				
				 	
			if (dModule!= 0)		ez.setDVar("module", dModule); 
			else						dModule.set(ez.dVar("module"));					
					
			if (dHeight!= 0)		ez.setDVar("max. length", dHeight); 	
			else						dHeight.set(ez.dVar("max. length"));
									
			if (nSheetColor!= 0)	ez.setColor(nSheetColor); 
			else						nSheetColor.set(ez.color());
								
			if (dThick!= 0)		ez.setDH(dThick); 
			else						dThick.set(ez.dH());					
		}// end if nGKB == 1
		else
			ez.setDH(0);
		
		el.setZone(nZn,ez);
	// end set zone
	
	// Display
		Display dp(nColor), dpSym(2);
		dp.dimStyle(sDimStyle);
		
		
	// collect thickness each element side
		double dBack;
		double dFront;
		double dFrame = el.zone(0).dH();
		for (int i = 1; i < 6; i++){
			if (nZn != i)
				dFront = dFront + el.zone(i).dH();
			if (nZn != -i)	
				dBack = dBack + el.zone(-i).dH();	
		}
		dBack = -dBack;
		if (nZn < 0 && sGKB == sArNY[1])
			dBack = dBack - dThick;
		if (nZn > 0 && sGKB == sArNY[1])
			dFront = dFront + dThick;

	// set Width of element
		el.setDPosZOutlineBack(dBack-dFrame);	
		el.setDPosZOutlineFront(dFront);


	// get adt alignment
		Wall wall;
		wall = (Wall)el;
		if (!wall.bIsValid())
		{
			eraseInstance();
			return;	
		}
		wall.ptStart().vis(3);

				
		
	// check wall alignment
		double dRefOffset = vz.dotProduct(wall.ptStart() - _Pt0);
				
		int nWallAlign = 0;// 0=Left, 1=Middle, 2=Right
		if (nGKB == -1){
			//Middle
			if ((dRefOffset == (dFront - dFrame + dBack - dThick)/2) ||
				 (dRefOffset - dThick/2 == (dFront - dFrame + dBack )/2))
				nWallAlign = 1;			
			// right			
			if (dRefOffset == (dBack - dThick - dFrame))
				nWallAlign = 2;			
		}
		else{	
			//Middle
			if ((dRefOffset == (dFront - dFrame + dBack - dThick)/2) ||
				 (dRefOffset - dThick/2 == (dFront - dFrame + dBack )/2))
				nWallAlign = 1;
			// right
			else if (dRefOffset == (dBack - dFrame + dThick))
				nWallAlign = 2;
		}

		wall.setInstanceWidth(dFront + dFrame - dBack);
		
		
		
		
		
			
	// get connected elements ( also elements with different Z)
		Element elC[0];
		Point3d ptX[0];
		Vector3d vxT[0];
		int bIsMale[0], nCType[0];
		
		for (int g = 0; g < gr.length(); g++)
		{
			Entity ents[0];
			ents = gr[g].collectEntities(TRUE,Element(),_kModelSpace);		

			for (int e = 0; e < ents.length(); e++)
			{
				Element elC0 = (Element)ents[e];
				//don't add the main element to the list of connected elements
				if (el != elC0 )
				{
					//get projected plOutlineWall to find also elements with different z
					PLine plOLC = elC0.plOutlineWall();
					plOLC.projectPointsToPlane(Plane(_Pt0, vy), vy);
					//plOLC.vis(e);
					Point3d ptOLC[] = plOLC.vertexPoints(TRUE);
					
					// check points of elC on el
					Point3d ptCom[0];
					for (int p = 0; p < ptOLC.length();p++)
						if (plOL.isOn(ptOLC[p]))
							ptCom.append(ptOLC[p]);
							
					// check points of el on elC
					Point3d ptComC[0];
					for (int p = 0; p < ptOL.length();p++)
						if (plOLC.isOn(ptOL[p]))
							ptComC.append(ptOL[p]);
								
					// get mid pointof connection
					Point3d ptMidC;
					ptMidC.setToAverage(plOLC.vertexPoints(TRUE));
					
					double dX0, dXC;
					dX0 = vz.dotProduct(ptOrg - ptMidC);
					dXC = elC0.vecZ().dotProduct(ptOrg - ptMid);					
					
					Vector3d vt0;	
					Point3d ptTmp;				
					int nConnectionType, bTmpMale;	 
					// Corners
					if (ptCom.length() == 1 && ptComC.length() == 2 || ptCom.length() == 2 && ptComC.length() == 1)
					{
						if (dX0 < 0 && dXC < 0)				nConnectionType = 1;	// H1
						else if (dX0 > 0 && dXC > 0)		nConnectionType = 2;	// H2									
						else if (dX0 < 0 && dXC > 0)		nConnectionType = 3;	// H3											
						else if (dX0 > 0 && dXC < 0)		nConnectionType = 4;	// H4						
					
						if (ptCom.length() == 1)
						{
							ptTmp.setToAverage(ptComC);
							vt0 = ptMid - (ptTmp - vz * vz.dotProduct(ptTmp - ptMid));
							bTmpMale = FALSE;
						}
						else
						{			
							ptTmp.setToAverage(ptCom);										
							vt0 = ptTmp - ptMidC;
							bTmpMale = 	TRUE;					
						}
					}
					if (ptCom.length() > 0 && ptComC.length() == 0)
					{
						ptTmp.setToAverage(ptCom);
						nConnectionType = 5;	// T
						vt0 = ptTmp - ptMidC;
						bTmpMale = TRUE;						
					}		
					

					// mitre or parallel
					else if (ptCom.length() == 2 && ptComC.length() == 2)	
					{	
						if (vx.isParallelTo(elC0.vecX()))
						{
							nConnectionType = 6;	// parallel	
							bTmpMale = FALSE;							
						}
						else
						{
							nConnectionType = 7;	//mitre
							bTmpMale = FALSE;							
						}		
						ptTmp.setToAverage(ptCom);
						vt0 = ptTmp - ptMidC;		
					}									
					else if (ptCom.length() == 1 && ptComC.length() == 1)
					{
						ptTmp = (ptCom[0] + ptComC[0])/2;
						vt0 = vx;
						bTmpMale = FALSE;								
					}
						

					vt0.normalize();

					if (ptCom.length()>0 || ptComC.length() > 0){
						ptX.append(ptTmp);
						elC.append(elC0);
						vxT.append(vt0);
						bIsMale.append(bTmpMale);
						nCType.append(nConnectionType);
					}
						
					dp.draw("CType =" + nConnectionType, elC0.ptOrg(), _XW, _YW, 1,1,_kDeviceX);
					
				}//end if not main element
				
			}// next e			
		}// next g						
	
	
	// no connecting elements found
	/*if (elC.length() < 1){
		eraseInstance();
		return;
	}*/
	
	
	// 
	int bDoStretch[0];	
	for (int e = 0; e < elC.length(); e++)
	{
		_Entity.append(elC[e]);
		setDependencyOnEntity(_Entity[e]);
		elC[e].plOutlineWall().vis(e);
		ptX[e].vis(e);
		vxT[e].vis(ptX[e],bIsMale[e]);

		Vector3d vxN;
		if (vx.isPerpendicularTo(elC[e].vecX()))
			vxN = vxT[e];
		else
			vxN = vx.crossProduct(vxT[e].crossProduct(vx));
		if (!vxN.isCodirectionalTo(vz) || nCType[e] == 6)
			bDoStretch.append(FALSE);
		else
			bDoStretch.append(TRUE);
			
		vxN.vis(ptX[e],6);
	}
	

	if (_kNameLastChangedProp == T("with Zone"))
	{
		// transform the main element if not left aligned
		if (nWallAlign == 2)//el right align
			el.transformBy(-nGKB * vz * dThick);
		else if (nWallAlign == 1)// el mid align
			el.transformBy(-nGKB * vz * dThick * 0.5);

		//stretch
		for (int e = 0; e < elC.length(); e++)
		{
			Vector3d vxC = elC[e].vecX();
			if (bDoStretch[e])
			{
				wall = (Wall)elC[e];
				if (!wall.bIsValid())
					continue;
				Point3d ptS, ptE;
				ptS = wall.ptStart();
				ptE = wall.ptEnd();		
				
				Vector3d vSE = ptE-ptS;
				vSE.normalize();
				vSE.vis(ptX[e],4);
				if (vSE.isCodirectionalTo(vxT[e]))
					ptE = ptE - nGKB * vSE * dThick/sin(vxC.angleTo(vx)); 	
				else
					ptS = ptS + nGKB * vSE * dThick/sin(vxC.angleTo(vx)); 	
				wall.setStartEnd(ptS, ptE);
				ptE.vis(2);
			}

		}
	}

	
		
	// draw txt
		String sTxt = el.number() + " " + T("without") + " " + sMat;
		int nYAllign;
		if (nGKB == 1)
			sTxt = el.number() + " " + T("with") + " " + sMat;
		
		if (nZn < 0){
			if (_PtG.length() < 1)
				_PtG.append(_Pt0 + vx * U(250) - vz * (dFrame + dBack + U(50)));
			nYAllign = 2;
		}
		else{
			if (_PtG.length() < 1)
				_PtG.append(_Pt0 + vx * U(250) + vz * (dFront + U(50)));	
			nYAllign = -2;
		}					
		dp.draw(sTxt,_PtG[0], vx, -vz, 1, nYAllign );		
			
	// assigning
		assignToElementGroup (el,TRUE, 0, 'E');		
	}// end slave mode
	
					
		
		
		
#End
#BeginThumbnail

#End
