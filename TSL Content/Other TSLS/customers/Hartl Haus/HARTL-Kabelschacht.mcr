#Version 7
#BeginDescription
Erzeugt elektrische Installationen an einem Wandelement.

Hinweise zur Handhabung und näheren Dokumentation finden Sie in der Hilfe hsbHartl.chm
Version 1.3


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
// COPYRIGHT
//  ---------
//  Copyright (C) 2007 by
//  hsb SYSTEMS gmbh
//  Germany
//
//  The program may be used and/or copied only with the written
//  permission from hsb SYSTEMS gmbh., or in accordance with
//  the terms and conditions stipulated in the agreement/contract
//  under which the program has been supplied.
//
//  All rights reserved.
//  System requirements : ADT7, <hsbCAD>\custom\hsbHartl.dll, <hsbCAD>\custom\hsbGeoLib.dll, hsbHartl.chm	

// basics and props
	U(1,"mm");
	String sArNY[] = { T("No"), T("Yes")};
	String sArType[] = { T("Stickframe")};//, T("Solid wall"), T("without CNC")};	
	String sArAlign[] = { T("Left"), T("Center"), T("Right"), T("Vertical")};	
	int nArZns[] = { -5,-4,-3,-2,-1,0,1,2,3,4,5};
	

	String sArMill[] = {T("|None|"),T("|Bottom|"),T("|Both|"),T("|Top|")};
	PropString sMill(0,sArMill,T("|Wirechase milling|"));	
	PropDouble dMillDepth(0,U(27),"   " + T("|Depth of milling|"));
	PropDouble dMillWidth(1,U(57),"   " + T("Width of milling"));
	String sArMillWith[] = {T("Milling"), T("Drill")};
	double dMillWithDrillDiam = U(57);
	PropString sMillWith(1,sArMillWith,"   " +T("|Wirechase operation|"));
	
	PropInt nZnMill(0, nArZns, "   " + T("|Zone|") + " " + T("|Wirechase Milling|"));
	nZnMill.setDescription(T("|Describes the zone of the wirechase milling. If the value is not 0 the milling will be done by a multifunctional bridge. Zone 0 will generate CNC data for a cutting unit.|"));
	PropInt nToolingIndexTube(1, 0, "   " + T("|Toolingindex|") + " " + T("|Wirechase Milling|"));	
	
		
	PropString sInstall1(2, "", T("|Installations|") + " 1");
	PropDouble dHeight1(2, 0,"   " + T("|Height|") + " 1");	
	PropString sAlign1(3, sArAlign, "   " + T("|Alignment|") + " 1");
	PropInt nZn1(2, nArZns, "   " + T("|Zone|") + " 1");
				
	PropString sInstall2(4, "", T("|Installations|") + " 2");
	PropDouble dHeight2(3, 0, "   " + T("|Height|") + " 2");	
	PropString sAlign2(5, sArAlign, "   " + T("|Alignment|") + " 2");	
	PropInt nZn2(3, nArZns, "   " + T("|Zone|") + " 2");	
	
	PropString sInstall3(6, "", T("|Installations|") + " 3");
	PropDouble dHeight3(4, 0, "   " + T("|Height|") + " 3");
	PropString sAlign3(7, sArAlign, "   " + T("|Alignment|") + " 3");	
	PropInt nZn3(4, nArZns, "   " + T("|Zone|") + " 3");	
	
	PropString sInstall4(8, "", T("|Installations|") + " 4");
	PropDouble dHeight4(5, 0,"   " +  T("|Height|") + " 4");	
	PropString sAlign4(9, sArAlign, "   " + T("|Alignment|") + " 4");	
	PropInt nZn4(5, nArZns, "   " + T("|Zone|") + " 4");	
	
	PropString sInstall5(10, "", T("|Installations|") + " 5");				
	PropDouble dHeight5(6, 0, "   " + T("|Height|") + " 5");
	PropString sAlign5(11, sArAlign,"   " +  T("|Alignment|") + " 5");	
	PropInt nZn5(6, nArZns, "   " + T("|Zone|") + " 5");
		
	String sAllInstall[] = {sInstall1,sInstall2,sInstall3, sInstall4,sInstall5};
	int nAllAlign[] = {sArAlign.find(sAlign1),sArAlign.find(sAlign2),sArAlign.find(sAlign3),sArAlign.find(sAlign4),sArAlign.find(sAlign5)};
	double dAllHeight[] = {dHeight1,dHeight2,dHeight3, dHeight4,dHeight5};
	int  nAllZn[] = {nZn1,nZn2,nZn3, nZn4,nZn5};	

	String sArCNCTool[] = {T("Milling"), T("Drill"), T("None")};
	PropString sCNCTool(12,sArCNCTool,T("|CNC Tool|"));

	PropDouble dDiam(7,U(68),T("|Diameter|"));
	PropDouble dDepthInst(8,U(68),T("|Depth of installation|"));
	
	PropDouble dScale(9,1,T("|Scale factor|"));
	PropDouble dTxtH(10,U(40),T("|Text Height Number|"));	
	PropInt nColorTxt (7,20,T("|Color Number|"));
	PropString sDimStyle(13,_DimStyles,T("|Dimstyle|"));
	PropInt nColor (8,3,T("|Color|"));
	
	PropString sPath(14,_kPathHsbCompany  + "\\hsbSymbolRecords.xml",T("|Path of symbol library|"));
	PropString sType(15,sArType,T("|Type|"));	

			
// on insert
	if (_bOnInsert){
		if (insertCycleCount()>1) { eraseInstance(); return; }		
		
	// set properties from catalog
		setPropValuesFromCatalog(_kExecuteKey);	

	// assign to arrays
	
	// .net key/value mapping
		String sPSKey[] = {"sMill", "sMillWith", "sInstall1", "sAlign1", "sInstall2", "sAlign2", "sInstall3", "sAlign3", 
					     "sInstall4", "sAlign4", "sInstall5", "sAlign5", "sCNCTool", "sDimStyle", "sPath", "sType"};
		String sPDKey[] = {"dMillDepth", "dMillWidth", "dHeight1", "dHeight2", "dHeight3", "dHeight4", "dHeight5", 
						  "dDiam", "dDepthInst", "dScale", "dTxtH"};
		String sPNKey[] = {"nZnMill", "nToolingIndexTube", "nZn1", "nZn2", "nZn3", "nZn4", "nZn5", "nColorTxt ", "nColor",
						  "nType","nAlign1","nAlign2","nAlign3","nAlign4","nAlign5", "nMill"};
	
	
		String sPSVal [] = {sMill, sMillWith, sInstall1, sAlign1, sInstall2, sAlign2, sInstall3, sAlign3, 
							sInstall4, sAlign4, sInstall5, sAlign5, sCNCTool, sDimStyle, sPath, sType};
		double dPDVal [] = {dMillDepth, dMillWidth, dHeight1, dHeight2, dHeight3, dHeight4, dHeight5, 
							dDiam, dDepthInst, dScale, dTxtH};
		int nPNVal [] = {nZnMill, nToolingIndexTube, nZn1, nZn2, nZn3, nZn4, nZn5, nColorTxt , nColor,
							sArType.find(sType),	sArAlign.find(sAlign1),sArAlign.find(sAlign2),sArAlign.find(sAlign3),sArAlign.find(sAlign4),sArAlign.find(sAlign5),sArMill.find(sMill) };

		String sIn[0];
		for (int i = 0; i < sPSVal.length(); i++)
		{
			sIn.append(sPSKey[i]);
			sIn.append(sPSVal[i]);				
		}
		for (int i = 0; i < dPDVal.length(); i++)
		{
			sIn.append(sPDKey[i]);
			sIn.append(dPDVal[i]);				
		}

		for (int i = 0; i < nPNVal.length(); i++)
		{
			sIn.append(sPNKey[i]);
			sIn.append(nPNVal[i]);				
		}
		
		// call .Net	
		String sAssemblyPath =_kPathHsbInstall + "\\custom\\hsbHartl.dll";
  		String sClass = "hsbHartl.Form1";
  		String sFunction = "Electra";
		String strOutAr[] = callDotNetFunction1(sAssemblyPath , sClass , sFunction , sIn);
		
		// collect values
		for (int i = 0; i < strOutAr.length(); i=i+2)
		{
			String s = strOutAr[i].left(1);
			
			if (s == "s")
			{
				int n = sPSKey.find(strOutAr[i]);
				if (n < 0)
					;//reportNotice("\nDebug warning: "+i + ": " + strOutAr[i] + " not found!");
				else
					sPSVal[n] = strOutAr[i+1];
			}
			else if (s == "d")	
			{	
				int n = sPDKey.find(strOutAr[i]);
				if (n < 0)
					;//reportNotice("\nDebug warning: "+i + ": " + strOutAr[i] + " not found!");
				else
					dPDVal[n] = strOutAr[i+1].atof();
			}
			else if (s == "n")	
			{	
				int n = sPNKey.find(strOutAr[i]);
				if (n < 0)
					;//reportNotice("\nDebug warning: "+i + ": " + strOutAr[i] + " not found!");
				else
				{
					nPNVal[n] = strOutAr[i+1].atoi();
				}
			}
		}// next i   
		//end collect values	
		
// set the properties
		int nX;
	// strings	
		nX = sPSKey.find("sMill"); 		if (nX > -1)		sMill.set(sPSVal[nX]);	
		nX = sPSKey.find("sMillWith"); 	if (nX > -1)		sMillWith.set	(sPSVal[nX]);	
		nX = sPSKey.find("sInstall1"); 	if (nX > -1)		sInstall1.set	(sPSVal[nX]);	
		nX = sPSKey.find("sInstall2"); 	if (nX > -1)		sInstall2.set	(sPSVal[nX]);	
		nX = sPSKey.find("sInstall3"); 	if (nX > -1)		sInstall3.set	(sPSVal[nX]);	
		nX = sPSKey.find("sInstall4"); 	if (nX > -1)		sInstall4.set	(sPSVal[nX]);	
		nX = sPSKey.find("sInstall5"); 	if (nX > -1)		sInstall5.set	(sPSVal[nX]);	
		// replace with remarked line	
		// disable CNC functionality to avoid user error input		
		//nX = sPSKey.find("sCNCTool"); 	if (nX > -1)		sCNCTool.set	(sPSVal[nX]);	
		sCNCTool.set(sArCNCTool[2]);
		sCNCTool.setReadOnly(TRUE);
		// end replacement
		nX = sPSKey.find("sDimStyle"); 	if (nX > -1)		sDimStyle.set	(sPSVal[nX]);	
		nX = sPSKey.find("sPath"); 		if (nX > -1)		sPath.set	(sPSVal[nX]);	
		nX = sPSKey.find("sType"); 		if (nX > -1)		sType.set	(sPSVal[nX]);	

	// doubles
		nX = sPDKey.find("dMillDepth"); 	if (nX > -1)		dMillDepth.set(dPDVal[nX]);
		nX = sPDKey.find("dMillWidth"); 	if (nX > -1)		dMillWidth.set(dPDVal[nX]);
		nX = sPDKey.find("dHeight1"); 	if (nX > -1)		dHeight1.set(dPDVal[nX]);
		nX = sPDKey.find("dHeight2"); 	if (nX > -1)		dHeight2.set(dPDVal[nX]);	
		nX = sPDKey.find("dHeight3"); 	if (nX > -1)		dHeight3.set(dPDVal[nX]);
		nX = sPDKey.find("dHeight4"); 	if (nX > -1)		dHeight4.set(dPDVal[nX]);	
		nX = sPDKey.find("dHeight5"); 	if (nX > -1)		dHeight5.set(dPDVal[nX]);	
		nX = sPDKey.find("dDiam"); 		if (nX > -1)		dDiam.set(dPDVal[nX]);
		nX = sPDKey.find("dDepthInst"); 	if (nX > -1)		dDepthInst.set(dPDVal[nX]);
		nX = sPDKey.find("dScale"); 		if (nX > -1)		dScale.set(dPDVal[nX]);
		nX = sPDKey.find("dTxtH"); 		if (nX > -1)		dTxtH.set(dPDVal[nX]);
		
	// ints
		nX = sPNKey.find("nZnMill"); 		if (nX > -1 && nPNVal[nX] > -1)		nZnMill.set(nPNVal[nX]);
		nX = sPNKey.find("nToolingIndexTube");if (nX > -1 && nPNVal[nX] > -1)	nToolingIndexTube.set(nPNVal[nX]);
		nX = sPNKey.find("nZn1"); 			if (nX > -1 && nPNVal[nX] > -1)		nZn1.set(nPNVal[nX]);
		nX = sPNKey.find("nZn2"); 			if (nX > -1 && nPNVal[nX] > -1)		nZn2.set(nPNVal[nX]);
		nX = sPNKey.find("nZn3"); 			if (nX > -1 && nPNVal[nX] > -1)		nZn3.set(nPNVal[nX]);
		nX = sPNKey.find("nZn4"); 			if (nX > -1 && nPNVal[nX] > -1)		nZn4.set(nPNVal[nX]);
		nX = sPNKey.find("nZn5"); 			if (nX > -1 && nPNVal[nX] > -1)		nZn5.set(nPNVal[nX]);
		nX = sPNKey.find("nColorTxt"); 	if (nX > -1 && nPNVal[nX] > -1)		nColorTxt.set	(nPNVal[nX]);
		nX = sPNKey.find("nColor"); 		if (nX > -1 && nPNVal[nX] > -1)		nColor.set(nPNVal[nX]);
		
	// ints which set a string
		nX = sPNKey.find("nType");			if (nX >-1 && nPNVal[nX] > -1)		sType.set(sArType[nPNVal[nX]]);
		nX = sPNKey.find("nAlign1");		if (nX >-1 && nPNVal[nX] > -1) 	sAlign1.set(sArAlign[nPNVal[nX]]);	
		nX = sPNKey.find("nAlign2");		if (nX >-1 && nPNVal[nX] > -1) 	sAlign2.set(sArAlign[nPNVal[nX]]);	
		nX = sPNKey.find("nAlign3");		if (nX >-1 && nPNVal[nX] > -1) 	sAlign3.set(sArAlign[nPNVal[nX]]);	
		nX = sPNKey.find("nAlign4");		if (nX >-1 && nPNVal[nX] > -1) 	sAlign4.set(sArAlign[nPNVal[nX]]);	
		nX = sPNKey.find("nAlign5");		if (nX >-1 && nPNVal[nX] > -1) 	sAlign5.set(sArAlign[nPNVal[nX]]);													
		nX = sPNKey.find("nMill");			if (nX >-1 && nPNVal[nX] > -1) 	sMill.set(sArMill[nPNVal[nX]]);	
		//showDialog(T("|_Default|"));

		PrEntity ssE(T("|Select wall element|"),ElementWall());
		Entity ents[0];
		if (ssE.go())
			_Element = ssE.elementSet();
		
		if (_Element.length() < 1)
		{
			eraseInstance();
			return;	
		}

		_Pt0 = getPoint();
		_Map.readFromXmlFile(sPath );		
		

		return;
	}
//end on insert________________________________________________________________________________
	
	
// add triggers
	String sTrigger[] = {T("|Reread Symbols|"),T("|Define Symbol|")};
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);	
		
// trigger0: 
	if (_bOnRecalc && _kExecuteKey==sTrigger[0]) 
	{
		Map mapAllInstall;
		if (_Map.hasMap("AllInstall"))
			mapAllInstall = _Map.getMap("AllInstall");
		_Map.readFromXmlFile(sPath );
		_Map.setMap("AllInstall",mapAllInstall);
	}		
	
// trigger1: 
	if (_bOnRecalc && _kExecuteKey==sTrigger[1]) 
	{
		PLine pl[0];
		Entity ents[0];
		String sSymbolName = getString(T("|enter name|"));
		
		if (sSymbolName != "")
		{
			PrEntity ssE(T("Select a set of polylines"), EntPLine());
  			if (ssE.go())
  	  		ents = ssE.set();
			_Pt0 = getPoint(T("|Select midpoint of symbol|"));		
			Map mapXml;
			mapXml.readFromXmlFile(sPath );
			// Map
			Map map;			
			map.setVector3d("vx", _XU);
			map.setVector3d("vy", _YU);		
			map.setVector3d("vz", _ZU);
			map.setPoint3d("ptOrg", _Pt0);
			map.setString("Cat", "HARTL-E-Installation");		
		
			for (int i = 0; i < ents.length(); i++)
			{
				EntPLine epl;
				epl = (EntPLine)ents[i];
				if (i == 0)
					map.setInt("Color", epl.color());	 
				map.setPLine("pl"+i, epl.getPLine());
			}
			mapXml.setMap(sSymbolName, map);
			mapXml.writeToXmlFile(sPath);
		}	
		else
	reportNotice("\n*****************************************************************\n" + 
		scriptName() + ": " + T("Incorrect user input.") + "\n" + 
		T("You must enter a valid name for the symbol") + "\n" + 
	"*****************************************************************");				
	}
// end trigger 1	


// declare standards
	if (_Element.length() < 1)
	{
		eraseInstance();
		return;
	}
	
	Element el = _Element[0];
	Point3d ptOrg;
	Vector3d vx,vy,vz;
	ptOrg = el.ptOrg();	
	vx=el.vecX();					vx.vis(ptOrg, 1);
	vy=el.vecY();					vy.vis(ptOrg, 3);
	vz=el.vecZ();					vz.vis(ptOrg, 150);
	assignToElementGroup(el, TRUE,0, 'E');		

// project selected point to frame
	_Pt0 = el.plOutlineWall().closestPointTo(_Pt0);
	_Pt0.vis(2);	
	Point3d ptRef= _Pt0 - vz * el.dPosZOutlineFront();
	int nSide = 1;
	if (vz.dotProduct(_Pt0 - ptOrg) <=0)
	{
		ptRef = _Pt0 -  vz * (el.dPosZOutlineBack()+el.dBeamWidth());//
		nSide = -1; 
	}	
	Vector3d vxE = nSide * vx;
	Vector3d vzE = nSide * vz;				vzE.vis(ptRef,1);	
	
// protected display area
	PlaneProfile ppProtected(el.plOutlineWall());
	
	
// Display
	Display dp(nColor), dpPlan(nColor);
	dpPlan.dimStyle(sDimStyle);	
	dpPlan.elemZone(el, 0, 'J');
	dpPlan.addViewDirection(vy);

	dp.dimStyle(sDimStyle);	
	dp.elemZone(el, 0, 'J');
	dp.addHideDirection(vy);	
		

	if (_bOnDebug)	
		dp.draw(scriptName(),_Pt0, _XW, _YW, 0,0);	
	
// general	
	double dTxtDist = U(30);
	double dInstOffset = U(72); // offset between drills
	
	int nType = sArType.find(sType);	
	int nAlign1 = sArAlign.find(sAlign1);
	int nCNCTool= sArCNCTool.find(sCNCTool);
	int nMillWith= sArMillWith.find(sMillWith);	
	
	int nArAling[] = {-1,1};
	int nMill = sArMill.find(sMill);	
	int nArQty[5];
	Point3d ptInst[0];// an array of all installation points		
	Point3d ptTubeBox[2], ptTubeBoxAnt[0], ptToolRefAnt, ptArTool[0];
	
// preset empty map	
	if (!_Map.hasMap("AllInstall"))
		_Map.setMap("AllInstall",Map());
			
// loop installations	for display

	for (int i = 0; i < dAllHeight.length();i++)
	{
		String sTxt;
		sTxt.formatUnit(dAllHeight[i],2,0);
		sTxt = "h:" + sTxt;
		String sInst = sAllInstall[i];
		String sSingleInst[0];
		// collect bounds of plines to be displayed
		LineSeg lsBounds[0];
		Point3d ptRefSym = _PtW;
		double dLastWidth = 0;
		PlaneProfile ppInst;
		if (sInst != "")
		{
			// loop max 5 installations per height
			for (int j = 0; j < 5; j++)
		  	{		
				String sToken = sInst.token(j);	
				// find map description of installation
				if (_Map.hasMap(sToken))
				{
					nArQty[i]++;
					sSingleInst.append(sToken);
					
					Map map = _Map.getMap(sToken);
					// category not used
					//String sCat = map.getString("Cat");
					//sCat.makeUpper();
					
					// coordsys of symbol at time of definition
					Vector3d vxSym, vySym, vzSym;
					vxSym = map.getVector3d("vx");
					vySym = map.getVector3d("vy");
					vzSym = map.getVector3d("vz");
					Point3d ptOrgSym = map.getPoint3d("ptOrg");

					// collect planeprofiles
					PlaneProfile ppSym(Plane(_PtW,vy));
					for (int k = 0; k < map.length(); k++)
						if (map.hasPLine("pl"+k))
						{
							PLine plSym = map.getPLine("pl"+k);
							// align to world
							CoordSys cs;
							cs.setToAlignPlaneToWorld(Plane(ptOrgSym,vzSym));
							plSym.transformBy(cs);
							
							PlaneProfile pp(plSym);
							Point3d pt[] = plSym.vertexPoints(TRUE);
							// the pline describes a line
							if(pp.area() < U(1) && pt.length() > 0)
							{
								pt = Line(_PtW,_XW).orderPoints(pt);
								double dX = 0.5 * abs(_XW.dotProduct(pt[0]-pt[pt.length()-1]));
								if (dX <= U(1)) dX = U(1);
								pt = Line(_PtW,_YW).orderPoints(pt);
								double dY = 0.5 * abs(_YW.dotProduct(pt[0]-pt[pt.length()-1]));
								if (dY <= U(1)) dY = U(1);
								Point3d ptMidLs = (pt[0]+pt[pt.length()-1])/2;
								LineSeg lsStraight(ptMidLs - _XW * dX - _YW * dY,ptMidLs + _XW * dX + _YW * dY);							
								PLine pl(vy);
								pl.createRectangle(lsStraight,_XW,_YW);
								pp=PlaneProfile(pl);
							}
							if (ppSym.area() < U(1))
								ppSym = pp;
							else
								ppSym.unionWith(pp);
						}
					CoordSys cs;
					cs.setToAlignCoordSys(_PtW , _XW,_YW,_ZW, _PtW , _XW * dScale,_YW * dScale,_ZW * dScale);
					ppSym.transformBy(cs);
					
					LineSeg ls = ppSym.extentInDir(_XW);
					Vector3d vDir = _XW;
					if (nAllAlign[i] == 3)
						vDir = _YW;
					if (dLastWidth == 0)
						dLastWidth = 0.5 * abs(vDir.dotProduct(ls.ptStart()-ls.ptEnd()));
					else
					{
						dLastWidth +=0.5 * abs(vDir.dotProduct(ls.ptStart()-ls.ptEnd())) + dScale * U(5);
						ppSym.transformBy(vDir * dLastWidth);
						dLastWidth +=0.5 * abs(vDir.dotProduct(ls.ptStart()-ls.ptEnd()));
					}
					//ppSym.vis(j);
					lsBounds.append(ppSym.extentInDir(vDir));
					
					// union with installation pp
					if (ppInst.area() < U(10))
						ppInst = ppSym;
					else
						ppInst.unionWith(ppSym);
				}
			}// next j
		}// end if sInst != ""	
		LineSeg lsInst = ppInst.extentInDir(_XW);

		if (lsBounds.length() < 1)
			continue;

		// geometry
		double dX0 = abs(_XW.dotProduct(lsBounds[0].ptStart()-lsBounds[0].ptEnd()));
		double dY0 = abs(_YW.dotProduct(lsBounds[0].ptStart()-lsBounds[0].ptEnd()));
		double dXMid = abs(_XW.dotProduct(lsInst.ptMid()-lsBounds[0].ptMid()));
		double dXRight = abs(_XW.dotProduct(lsBounds[0].ptMid()-lsBounds[lsBounds.length()-1].ptMid()));
		double dXLast = abs(_XW.dotProduct(lsBounds[lsBounds.length()-1].ptStart()-lsBounds[lsBounds.length()-1].ptEnd()));

		// realign
		CoordSys csRe, csReEl;

		if (nAllAlign[i] == 1)// center
			csRe.setToTranslation(-_XW * dXMid);//0.5 * (dX0 + abs(_XW.dotProduct(_PtW-lsInst.ptMid()))));
		else if (nAllAlign[i] == 2)// right
			csRe.setToTranslation(-_XW * dXRight);//(dXLast  - abs(_XW.dotProduct(lsInst.ptStart()-lsInst.ptEnd()))));					
		lsInst.transformBy(csRe);

		csRe.transformLineSegs(lsBounds);
		csReEl.transformLineSegs(lsBounds);
		
		
//		lsInst.vis(3);
		
		
		// set / add z of grip
		double dMaxYBound = abs(_YW.dotProduct(lsInst.ptStart()-lsInst.ptEnd()));
		if (_PtG.length() < i+1)
			if (i==0)
				_PtG.append(_Pt0 + vzE * 1.5 * dMaxYBound);			
			else
				_PtG.append(_Pt0 + vzE * 0.6 * dMaxYBound);
		_PtG[i].setZ(ptOrg.Z() + dAllHeight[i] );//- dHeightOffset	
		
			
		csReEl.setToAlignCoordSys(_PtW, _XW, _YW,_ZW,_PtG[i],vxE,vzE,vy);
		lsInst.transformBy(csReEl);

	
// START GRAPHICS_________________________________________________________________________________________END GRAPHICS_________		
		// add to txt box and add to protected display area		
		if (sAllInstall[i] != "")
		{

			
			
			
			Map mapLocalInstall;
			double dMaxXBound = abs(vxE.dotProduct(lsInst.ptStart()-lsInst.ptEnd()));
			double dMaxYBound = abs(vzE.dotProduct(lsInst.ptStart()-lsInst.ptEnd()));			
			
			PLine plRec(vy);
			plRec.createRectangle(lsInst, vxE, -vzE);
			PlaneProfile ppRec(plRec);
			
			// draw guideLine in planview
			if (i == 0)
			{
				Point3d ptStart = _Pt0;							
				Point3d ptEnd = plRec.closestPointTo(_Pt0) ;
				Point3d ptMidDepends = (ptStart  + ptEnd )/2;
							
				// draw dependency pline
				PLine plDepends();
				plDepends.addVertex(ptStart);
				Point3d pt = ptStart  + vzE * vzE.dotProduct(ptMidDepends - ptStart );
				plDepends.addVertex(pt);
				pt = ptEnd  + vzE * vzE.dotProduct(ptMidDepends - ptEnd );
				plDepends.addVertex(pt);
				plDepends.addVertex(ptEnd);
				dpPlan.draw(plDepends);
			}
				
			Beam lstBeams[0];
			Entity lstEnts[0];
			int lstPropInt[0];
			double lstPropDouble[0];
			String lstPropString[0];
			Point3d lstPoints[3];
			
			lstPropInt.append(nColorTxt );
			lstPropDouble.append(dScale);
			lstPropDouble.append(dTxtH);			
			lstEnts.append(el);
			
		
			for (int j = 0; j < lsBounds.length(); j++)
			{	
				lstPropString.setLength(0);
				lsBounds[j].transformBy(csRe);
				lsBounds[j].transformBy(csReEl);
				
				lstPropString.append(sDimStyle);
				lstPropString.append(sSingleInst[j]);
				lstPoints[0]  = lsBounds[j].ptMid();
				lstPoints[2]  = lsBounds[j].ptStart();
				lstPoints[1]  = lsBounds[j].ptStart() - vzE * abs(vzE.dotProduct(lsBounds[j].ptStart()-lsBounds[j].ptEnd()))	;
				
				lsBounds[j].vis(j);		
				//dp.draw(sSingleInst[j], , _XW,_YW,0,0);
				
				TslInst tslLocal;
							
				// check if single inst exists
				Entity entLocal = _Map.getEntity(i + "_" + j);
				if (entLocal.bIsValid())
				{
					// control single instance
					tslLocal = (TslInst)entLocal;
					Map mapLocal = tslLocal.map();
					tslLocal.setPropString(1,sSingleInst[j]);
					tslLocal.setPropDouble(0,dScale);
					tslLocal.transformBy( lstPoints[0] - tslLocal.ptOrg());
					
					mapLocal.setPoint3d("Pt0", lstPoints[0],_kAbsolute);
					mapLocal.setVector3d("vx", vxE);
					mapLocal.setVector3d("vy", -vzE);

					// get grip vectors
					tslLocal.setMap(mapLocal);
					tslLocal.transformBy(Vector3d(0,0,0));
					
				}
				else // create the instance
				{
					tslLocal.dbCreate("HARTL-E-Installation", _XW,_YW,lstBeams, lstEnts, lstPoints, 
						lstPropInt, lstPropDouble, lstPropString); // create new instance
					_Entity.append(tslLocal);
				}
				_Map.setEntity(i + "_" + j, tslLocal);
				
				//mapLocalInstall.
				
				
				
				
						
			}
			// declare a rectangle for txt
			Point3d ptTxt = lsBounds[lsBounds.length()-1].ptMid() + vxE * (0.5 * dXLast);	
			ptTxt.vis(i);			
			
			double dTxtX, dTxtY;
			dTxtX = dpPlan.textLengthForStyle(sTxt , sDimStyle);
			dTxtY = dpPlan.textHeightForStyle(sTxt , sDimStyle);
			PLine plRecTxt(vy);
			plRecTxt.createRectangle(LineSeg(ptTxt - vzE * 0.5 * dTxtY, ptTxt + vxE * (dTxtX + dTxtDist) + vzE * 0.5 * dTxtY), vxE, vzE);
			
			// draw txt
			dpPlan.draw(sTxt, ptTxt, vxE, -vzE,1,0);
			
			ppRec.joinRing(plRecTxt,_kAdd);
			ppRec.vis(i);		
			Point3d ptPPOrg = ppRec.coordSys().ptOrg();
			ppRec.shrink(-U(10) * dScale);
			
			//Try
			PlaneProfile ppTry = ppProtected;
			int nCnt;
			ppTry.intersectWith(ppRec);
			while (nCnt< 40 && ppTry.area() > U(10))
			{
				ppTry.vis(nCnt);
				ppRec.transformBy(vzE * U(20) * dScale);
				nCnt++;
				ppTry = ppProtected;
				ppTry.intersectWith(ppRec);
			}
			Vector3d vRec = ppRec.coordSys().ptOrg() - ptPPOrg ;
			_PtG[i].transformBy(vRec);
			ptTxt.transformBy(vRec);
			ppProtected.unionWith(ppRec);	

// START TOOLING_________________________________________________________________________________________START TOOLING_______	

			Point3d ptToolRef = ptRef;
			ptToolRef.transformBy(vy * (dAllHeight[i] ));//- dHeightOffset
			ptToolRef.vis(i);
			
			// relocate tool ref for vertical installation > qty 3
			Vector3d vxTool= -vxE;	
			Vector3d vyTool= vy;
			if (nAllAlign[i] == 0)//left
				ptToolRef.transformBy(vxE * (nArQty[i]-1)*dInstOffset);							
			if (nAllAlign[i] == 1)//centered
				ptToolRef.transformBy(vxE * (nArQty[i]- 1)/2*dInstOffset);		
			if (nAllAlign[i] == 3)// vertical
			{
				if (nArQty[i]>2)
					ptToolRef.transformBy(vy * dInstOffset);				
				vxTool= -vy;
				vyTool= vxE;				
			}	
			
			// make sure the installation is within a valid zone 
			int nMyZn = nAllZn[i];
			if (nMyZn < 0) // oppposite icon
			{
				int nOutmostZn;
				for (int j = 0; j < 6; j++)		
					if (el.zone(-j-1).dH()>0)
						nOutmostZn--;	
				if 	(nMyZn < nOutmostZn)
					nMyZn = nOutmostZn;						
			}
			else // icon side
			{
				int nOutmostZn;
				for (int j = 0; j < 6; j++)		
					if (el.zone(j+1).dH()>0)
						nOutmostZn++;	
				if 	(nMyZn > nOutmostZn)
					nMyZn = nOutmostZn;						
			}	

					
		// tooling declarations
			Point3d ptElemTool = ptToolRef;
			Vector3d vzTool = el.zone(nMyZn).vecZ();
			// transform to z coord of zone 
			ptElemTool.transformBy(vzTool * (vzTool.dotProduct(el.zone(nMyZn).ptOrg()- ptElemTool)+el.zone(nMyZn).dH()));ptElemTool.vis(3);

		// declare pt ref noNail
			Point3d ptNNBox[2];// noNail def
			
		// declare pt ref for antenna and noNail	
		// *** remove remarks do add antenna
		/* Point3d ptElemToolAnt = ptElemTool;
			if (bAnt && nAlignAnt == -1)// left aligned antenna)	
			{
				ptElemToolAnt.transformBy(-vxE * (dAntOffset + (nQtyInstAnt-2) * dInstOffset));
				ptNNBox[0] = ptElemToolAnt- (vxTool+ vyTool) * 0.5 * dInstOffset;				
			}
			else*/
				ptNNBox[0] = ptElemTool - (vxTool+ vyTool) * 0.5 * dInstOffset;
			ptNNBox[0].vis(5);
			ptElemTool.vis(3);
		// declare a local display
			Display dpCirc(5);
			dpCirc.dimStyle(sDimStyle);	
			dpCirc.elemZone(el, nMyZn, 'J');
			dpCirc.addHideDirection(vy);	
			
			
																		//if (_bOnDebug) reportNotice("\nappending height i:" + i);	
		// 5 possible installtions per height
			for (int j = 0; j < nArQty[i]; j++)
			{
				// collect all installation points
																		//if (_bOnDebug) reportNotice("\n   installation j:"+j + ptElemTool);			
				ptInst.append(ptElemTool);
				if (i==0) ptArTool.append(ptElemTool);
				if (nCNCTool == 0){							// mill
					PLine plCirc(vzE);
					plCirc.createCircle(ptElemTool , -vzTool , 	dDiam/2);		
					ElemMill elMill(nMyZn ,plCirc,dDepthInst,  0, _kLeft,_kTurnWithCourse,_kNoOverShoot);
					if (nType != 2) el.addTool(elMill);
				}
				else if (nCNCTool == 1){						// drill
					ElemDrill elDrill(nMyZn,ptElemTool ,-vzTool, dDepthInst,dDiam,0);
					if (nType != 2) el.addTool(elDrill);
				}	
				else{											// no cnc
					PLine plCirc(-vzTool);
					plCirc.createCircle(ptElemTool, -vzTool, dDiam/2);
					dpCirc.draw(plCirc);			
				}
			// solid wall extra drill
				if (nType)
				{
					if (nType != 2) el.addTool(ElemDrill(nZnMill,ptElemTool ,-vzTool, U(50),U(80),1));	
					if ((j==0 || j == nArQty[i]-1) && i == 0)
					if (nType != 2) el.addTool(ElemDrill (nZnMill,ptElemTool - vy * U(45) ,-vzTool, U(50),dDiam,1));						
				}	
				ptElemTool.transformBy(vxTool* dInstOffset);
				//
			}// next j	

		// no nail def installation	
			if (nCNCTool < 2) // no nailzones with cnc operations
			{
				ptNNBox[1] = ptElemTool - (vxTool- vyTool) * 0.5 * dInstOffset;			ptNNBox[1].vis(2);	
				PLine plNN(vzTool);
				int nSgn = abs(nMyZn)/nMyZn;
				plNN.createRectangle(LineSeg(ptNNBox[0],ptNNBox[1]),vxTool,vyTool);
				for (int j = abs(nMyZn); j > 0; j--)
				{
					ElemNoNail elNN(j * nSgn, plNN);
					if (nType != 2) el.addTool(elNN);
				}
			}
// END TOOLING___________________________________________________________________________________________END TOOLING_________
		}// endif sInstall != ""					
	}// next i		

// START INSTANCE TOOLING________________________________________________________________________________START INSTANCE TOOLING

// set width of wirechase milling onDbCreated if more than 3 installation
	if (ptInst.length() > 3 && _bOnDbCreated)
		dMillWidth.set(U(84));
// order all installation points vertical
	ptInst= Line(_Pt0, vy).orderPoints(ptInst);
	
	
// check for valid installations
	if (ptInst.length() < 1)
	{
		reportNotice("\n*****************************************************************\n" + 
		"*********\n" + scriptName() + " " + T("|Element|") + " " + el.number() + "\n" +
		T("No valid installations found") + "\n" + 
		T("No CNC tools will be appended") + "\n" + 
		T("Check company path and content of hsbSymbolRecords.xml") + "\n\n" +
		T("Tool will be deleted.") + "\n" + 
		"*****************************************************************");
		eraseInstance();
		return;
	}
	
//START STICKFRAME --------------------------------------------------------
if (nType == 0 && nMill > 0)
{	
	// STICKFRAME: collect beams and add tools if zone 0 selected
	Beam bm[0];
	if (nZnMill == 0)
		bm = el.beam();
	
	// build NN and beamcut
	PLine plTube(vzE),plTubeAnt(vzE);
	ptTubeBox[0] = ptRef - vxE * 0.5 * dMillWidth - vy * U(10000) ;
	ptTubeBox[1] = ptRef + vxE * 0.5 * dMillWidth + vy * U(10000);
	plTube.createRectangle(LineSeg(ptTubeBox[0],ptTubeBox[1]), vxE, vy);
	
	CoordSys cs;
	if (nMill == 1)//bottom
		cs.setToTranslation(-vy * (vy.dotProduct(ptTubeBox[1]-ptInst[ptInst.length()-1])-0.5*dInstOffset));
	if (nMill == 3)//top
		cs.setToTranslation(-vy * (vy.dotProduct(ptTubeBox[0]-ptInst[0])+0.5*dInstOffset));	
	
	BeamCut bc;
	if (nMillWith == 0)
	{
		bc = BeamCut(ptRef, vy, vx, vzE, U(20000), dMillWidth, 2*dMillDepth, 0,0,0);
		bc.transformBy(cs);	
		//bc.cuttingBody().vis(5);
		bc.addMeToGenBeamsIntersect(bm);
	}
	else if(nMillWith == 1)// as drill
	{
		double dIntersect = U(30);
		double dNumDr = (dMillWidth / (dMillWithDrillDiam - dIntersect ) + 0.99);
		int nNumDr = (int)dNumDr ;
		Point3d ptDr = ptRef - vzE * (dMillDepth - dMillWithDrillDiam/2);

		ptDr.transformBy(-vxE * 0.5 * (dMillWidth - dMillWithDrillDiam));
		// create drill distribution
		for (int p = 0; p < nNumDr; p++)
		{
			double dXDr = vxE.dotProduct((ptRef + vxE * 0.5 * dMillWidth)-ptDr);
			if (dXDr  < 0.5  * dMillWithDrillDiam)
				ptDr.transformBy(-vxE * (0.5  * dMillWithDrillDiam-dXDr));
					
			Drill dr(ptDr - vy * U(10000) , ptDr + vy * U(10000), dMillWithDrillDiam/2);
			dr.transformBy(cs);
			dr.addMeToGenBeamsIntersect(bm);	
			ptDr.transformBy(vxE * (dMillWithDrillDiam - dIntersect ));	
		}
	}
	

	plTube.transformBy(cs);
	

}	


// publish information to other customized tsl's
	// dim points
	_Map.setPoint3d("ptExtraDim0", _Pt0);
	
	//protected area 
	PLine plProtected(vy);
	plProtected.createRectangle(LineSeg(ptRef - vxE * U(200) + vzE * U(1000),ptRef + vxE * U(200) - vzE * U(1000) ), vxE, vzE);
	PlaneProfile ppP1(plProtected);
	ppP1.intersectWith(PlaneProfile(el.plOutlineWall()));
	PLine plP2[] = ppP1.allRings();
	if (plP2.length() > 0)
		plProtected = plP2[0];
	if (_bOnDebug)
	{
		Hatch hatchNet("ANSI31",U(30));
		dpPlan.draw(ppP1,hatchNet);
	}
	_Map.setPLine("plProtected", plProtected);

//loops
	if (_bOnDbCreated)
		setExecutionLoops(2);
	
										



#End
#BeginThumbnail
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
<GM6;5BAV.U"`7'&?04`.`Z=J`L)TH&'X4"/_V0``
`



#End
