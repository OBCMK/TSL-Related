#Version 8
#BeginDescription
erzeugt Elektroinstallationen
Version 1.8   28.01.2009   th@hsbCAD.de

- bugFix Sperrflächen
Version 1.7   26.01.2009   th@hsbCAD.de

- Anpassung auf einfache vertikale Schachtfräsungen
- Korrektur Horizontalfräsungen
Version 1.6   16.02.2008   th@hsbCAD.de
- Korrektur bei Leereingaben
Version 1.5   23.02.2007   th@hsbCAD.de
   - Darstellung 'ohne CNC' korrigiert
Version 1.4   23.02.2007   th@hsbCAD.de
   - Sperrfläche bei alternierenden Referenzpunkten ergänzt
Version 1.3   22.02.2007   th@hsbCAD.de
   - Kontrolle ob gültige Symbolbeschreibung vorhanden
Version 1.2   16.02.2007   th@hsbCAD.de
   - debug Info deaktiviert
   - Symbolkollisionsprüfung verbessert
Version 1.1   12.02.2007   th@hsbCAD.de
   - Darstellung bestimmter Symbole verbessert








#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 8
#KeyWords 
#BeginContents
// // ########################################################################
// Script			:  HuS Elektro II
// Description	: inserts electrical installations
// System requirements : ADT7, <hsbCAD>\custom\hus.dll, <hsbCAD>\custom\hsbGeoLib.dll			
// Author		: th@hsbCAD.de
// Date			: 09.02.2007
// ------------------------------------------------------------------------------------------------------------------------------------
// Changes:
// ---------------
// Date		Change By		Description
// ------------------------------------------------------------------------------------------------------------------------------------
// 09.02.07	th@hsbCAD.de	standardoffset of first grip enlarged
//
// #########################################################################

// basics and props
	U(1,"mm");
	String sArNY[] = { T("No"), T("Yes")};
	String sArType[] = { T("Stickframe"), T("Solid wall"), T("without CNC")};
	String sArAlign[] = { T("Left"), T("Center"), T("Right"), T("Vertical")};	
	String sArAlignAnt[] = { T("Left"), T("Right")};	
	int nArZns[] = { -5,-4,-3,-2,-1,0,1,2,3,4,5};
		
	PropString sType(0,sArType,T("|Type|"));	
	
	PropString sInstall1(1, "", T("|Installations|") + " 1");
	PropDouble dHeight1(14, 0,"   " + T("|Height|") + " 1");	
	PropString sAlign1(2, sArAlign, "   " + T("|Alignment|") + " 1");
	PropInt nZn1(7, nArZns, "   " + T("|Zone|") + " 1");

	PropString sInstallAnt(3, "", "   " + T("|Installations|") + " " + T("|Antenna/Cat|"));
	PropString sAlignAnt(4, sArAlignAnt, "   " + T("|Alignment|") + " " + T("|Antenna/Cat|"));
	PropDouble dAntOffset (13, U(150), "   " + T("|Offset to main installation|"));	
				
	PropString sInstall2(5, "", T("|Installations|") + " 2");
	PropDouble dHeight2(12, 0, "   " + T("|Height|") + " 2");	
	PropString sAlign2(6, sArAlign, "   " + T("|Alignment|") + " 2");	
	PropInt nZn2(6, nArZns, "   " + T("|Zone|") + " 2");	
	
	PropString sInstall3(7, "", T("|Installations|") + " 3");
	PropDouble dHeight3(11, 0, "   " + T("|Height|") + " 3");
	PropString sAlign3(8, sArAlign, "   " + T("|Alignment|") + " 3");	
	PropInt nZn3(5, nArZns, "   " + T("|Zone|") + " 3");	
	
	PropString sInstall4(9, "", T("|Installations|") + " 4");
	PropDouble dHeight4(10, 0,"   " +  T("|Height|") + " 4");	
	PropString sAlign4(10, sArAlign, "   " + T("|Alignment|") + " 4");	
	PropInt nZn4(4, nArZns, "   " + T("|Zone|") + " 4");	
	
	PropString sInstall5(11, "", T("|Installations|") + " 5");				
	PropDouble dHeight5(9, 0, "   " + T("|Height|") + " 5");
	PropString sAlign5(12, sArAlign,"   " +  T("|Alignment|") + " 5");	
	PropInt nZn5(3, nArZns, "   " + T("|Zone|") + " 5");
		
	String sAllInstall[] = {sInstall1,sInstall2,sInstall3, sInstall4,sInstall5};
	int nAllAlign[] = {sArAlign.find(sAlign1),sArAlign.find(sAlign2),sArAlign.find(sAlign3),sArAlign.find(sAlign4),sArAlign.find(sAlign5)};
	double dAllHeight[] = {dHeight1,dHeight2,dHeight3, dHeight4,dHeight5};
	int  nAllZn[] = {nZn1,nZn2,nZn3, nZn4,nZn5};	
	
	PropDouble dDiam(8,U(68),T("|Diameter|"));
	PropDouble dDepthInst(7,U(68),T("|Depth of installation|"));
	//PropDouble dDiamOutsideOutlet(6,U(40),T("Diameter Outside Outlet"));	
	String sArWPTool[] = {T("Milling"), T("Drill")};
	PropString sWPTool(14,sArWPTool,T("|CNC Tool|"));
	PropInt nToolingIndexDr(1, 1, "   " + T("|Toolingindex|") + " " + T("|Drills|"));		
				
	PropDouble dHeightOffset (5,U(30),T("|Height Offset|"));
	
	PropInt nNumBaslineDrills(9,2,T("|Number base drills|"));
	PropDouble dDepthDrillInside (4,U(28),"   " + T("|Depth of base drills|"));
	PropDouble dOffsetBaselineDrill(6,U(77),"   " + T("Offset baseline"));
	double dBaseDrillDiam = U(30);	
	
	String sArMill[] = {T("|None|"),T("|Bottom|"),T("|Both|"),T("|Top|")};
	PropString sMill(13,sArMill,T("|Tube Milling|"));	
	PropDouble dMillDepth(3,U(30),"   " + T("|Depth of milling|"));
	PropDouble dMillWidth(2,U(40),"   " + T("Width of milling"));
	PropDouble dMillHeight(1,U(140),"   " + T("Height of milling"));
	PropInt nZnMill(2, nArZns, "   " + T("|Zone|") + " " + T("|Tube Milling|"));
	PropInt nToolingIndexTube(8, 5, "   " + T("|Toolingindex|") + " " + T("|Tube Milling|"));	
	
	
	
	//PropString sDir(11,sArDir,T("|Symbol Aspect|"));	
	PropDouble dScale(0,1,T("|Scale factor|"));
	PropString sDimStyle(15,_DimStyles,T("|Dimstyle|"));
	PropInt nColor (0,3,T("|Color|"));

	double dInstOffset = U(72); // offset between drills	
	
	PropString sPath(16,_kPathHsbCompany  + "\\hsbSymbolRecords.xml",T("|Path of symbol library|"));


	String sPSKey[] = {"Type","InstallAnt","Install1","Align1","AlignAnt","Install2","Align2","Install3","Align3","Install4","Align4","Install5","Align5","Mill","WPTool","DimStyle","Path"};
	String sPDKey[] = {"Scale", "MillHeight","MillWidth","MillDepth", "DepthDrillInside", "HeightOffset","OffsetBaselineDrill", "DepthInst", "Diam","Height5", "Height4", "Height3","Height2","AntOffset", "Height1"};
	String sPNKey[] = {"Color","ToolingIndexDr", "ZnMill","Zn5" ,"Zn4" ,"Zn3" ,"Zn2" ,"Zn1" ,"ToolingIndexTube","NumBaslineDrills",
			"Type","Align1","Align2","Align3","Align4","Align5","AlignAnt","Mill","WPTool"};


	// assign to arrays
	String sPSVal [] = {sType,sInstallAnt,sInstall1,sAlign1,sAlignAnt,sInstall2,sAlign2,sInstall3,sAlign3,sInstall4,sAlign4,sInstall5,sAlign5,sMill,sWPTool,sDimStyle,sPath};
	double dPDVal [] = {dScale, dMillHeight,dMillWidth,dMillDepth, dDepthDrillInside, dHeightOffset,dOffsetBaselineDrill, dDepthInst, dDiam,dHeight5, dHeight4, dHeight3,dHeight2,dAntOffset, dHeight1};
	int nPNVal [] = {nColor,nToolingIndexDr, nZnMill,nZn5 ,nZn4 ,nZn3 ,nZn2 ,nZn1 ,nToolingIndexTube,nNumBaslineDrills,
		sArType.find(sType),sArAlign.find(sAlign1),sArAlign.find(sAlign2),sArAlign.find(sAlign3),sArAlign.find(sAlign4),sArAlign.find(sAlign5),sArAlignAnt.find(sAlignAnt),
		sArMill.find(sMill), sArWPTool.find(sWPTool)};
	// build string array for arguments of calldotnet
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
			
// on insert
	if (_bOnInsert){
	// set properties from catalog
		setPropValuesFromCatalog(_kExecuteKey);	
		
	// assign to arrays
		String sPSVal [] = {sType,sInstallAnt,sInstall1,sAlign1,sAlignAnt,sInstall2,sAlign2,sInstall3,sAlign3,sInstall4,sAlign4,sInstall5,sAlign5,sMill,sWPTool,sDimStyle,sPath};
		double dPDVal [] = {dScale, dMillHeight,dMillWidth,dMillDepth, dDepthDrillInside, dHeightOffset,dOffsetBaselineDrill, dDepthInst, dDiam,dHeight5, dHeight4, dHeight3,dHeight2,dAntOffset, dHeight1};
		int nPNVal[] = {nColor,nToolingIndexDr, nZnMill,nZn5 ,nZn4 ,nZn3 ,nZn2 ,nZn1 ,nToolingIndexTube,nNumBaslineDrills,
		sArType.find(sType),sArAlign.find(sAlign1),sArAlign.find(sAlign2),sArAlign.find(sAlign3),sArAlign.find(sAlign4),sArAlign.find(sAlign5),sArAlignAnt.find(sAlignAnt),
		sArMill.find(sMill), sArWPTool.find(sWPTool)};	// build string array for arguments of calldotnet
		String sIn[0];
		for (int i = 0; i < sPSVal.length(); i++)
		{
			sIn.append("PropString_" + sPSKey[i]);
			sIn.append(sPSVal[i]);				
		}
		for (int i = 0; i < dPDVal.length(); i++)
		{
			sIn.append("PropDouble_" + sPDKey[i]);
			sIn.append(dPDVal[i]);				
		}

		for (int i = 0; i < nPNVal.length(); i++)
		{
			sIn.append("PropInt_" + sPNKey[i]);
			sIn.append(nPNVal[i]);				
		}		
/*		for (int i = 0; i < sCatalogEntries.length(); i++)
		{
			sIn.append("CatalogEntry"+i);
			sIn.append(sCatalogEntries[i]);				
		}	*/
		
		// call .Net	
		String sAssemblyPath =_kPathHsbInstall + "\\custom\\hus.dll";
  		String sClass = "HuS.Form1";
  		String sFunction = "selectElectra";
		String strOutAr[] = callDotNetFunction1(sAssemblyPath , sClass , sFunction , sIn);
		
		// collect values
		for (int i = 0; i < strOutAr.length(); i++)
		{
			String s = strOutAr[i].left(7);
			if (s == "PropStr")
			{
				s = strOutAr[i].right(strOutAr[i].length()-11);
				int n = sPSKey.find(s);
				if (n < 0)
					reportNotice("\nDebug warning: "+i + ": " + s + " not found!");
				else
					sPSVal[n] = strOutAr[i+1];
			}
			else if (s == "PropDou")	
			{	
				s = strOutAr[i].right(strOutAr[i].length()-11);
				int n = sPDKey.find(s);
				if (n < 0)
					reportNotice("\nDebug warning: "+i + ": " + s + " not found!");
				else
					dPDVal[n] = strOutAr[i+1].atof();
			}
			else if (s == "PropInt")	
			{	
				s = strOutAr[i].right(strOutAr[i].length()-8);
				int n = sPNKey.find(s);
				if (n < 0)
					reportNotice("\nDebug warning: "+i + ": " + s + " not found!");
				else
				{
					nPNVal[n] = strOutAr[i+1].atoi();
					//reportNotice("\nValue of c#: "+i + ": " + s + "  = " + nPNVal[n]);
				}
			}
		}// next i   
		//end collect values	


		//showDialog();
		
		_Element.append(getElement());
		_Pt0 = getPoint();
		_Map.readFromXmlFile(sPath );
		
// set the properties
	// strings
	//sType
	sInstallAnt.set(sPSVal[1]);
	sInstall1.set(sPSVal[2]);
	sAlign1.set(sPSVal[3]);
	sAlignAnt.set(sPSVal[4]);	
	sInstall2.set(sPSVal[5]);
	sAlign2.set(sPSVal[6]);
	sInstall3.set(sPSVal[7]);
	sAlign3.set(sPSVal[8]);
	sInstall4.set(sPSVal[9]);
	sAlign4.set(sPSVal[10]);
	sInstall5.set(sPSVal[11]);
	sAlign5.set(sPSVal[12]);
	sMill.set(sPSVal[13]);
	sWPTool.set(sPSVal[14]);
	sDimStyle.set(sPSVal[15]);
	sPath.set(sPSVal[16]);

	// doubles
	dScale.set(dPDVal[0]);
	dMillHeight.set(dPDVal[1]);
	dMillWidth.set(dPDVal[2]);
	dMillDepth.set(dPDVal[3]); 
	dDepthDrillInside.set(dPDVal[4]); 
	dHeightOffset.set(dPDVal[5]);
	dOffsetBaselineDrill.set(dPDVal[6]); 
	dDepthInst.set(dPDVal[7]); 
	dDiam.set(dPDVal[8]);
	dHeight5.set(dPDVal[9]); 
	dHeight4.set(dPDVal[10]); 
	dHeight3.set(dPDVal[11]);
	dHeight2.set(dPDVal[12]);
	dAntOffset.set(dPDVal[13]); 	 
	dHeight1.set(dPDVal[14]); 
	
	//ints
	nColor.set(nPNVal[0]);
	nToolingIndexDr.set(nPNVal[1]); 
	nZnMill.set(nPNVal[2]);
	nZn5.set(nPNVal[3]);
	nZn4.set(nPNVal[4]);
	nZn3.set(nPNVal[5]);
	nZn2.set(nPNVal[6]);
	nZn1.set(nPNVal[7]);
	nToolingIndexTube.set(nPNVal[8]);
	nNumBaslineDrills.set(nPNVal[9]);

	// ints which set a string
	if (nPNVal[10]>-1 && nPNVal[10]<3)// type
		sType.set(sArType[nPNVal[10]]);
	if (nPNVal[11]>-1 && nPNVal[11]<4)// align1
		sAlign1.set(sArAlign[nPNVal[11]]);
	if (nPNVal[12]>-1 && nPNVal[12]<4)// align2
		sAlign2.set(sArAlign[nPNVal[12]]);
	if (nPNVal[13]>-1 && nPNVal[13]<4)// align3
		sAlign3.set(sArAlign[nPNVal[13]]);
	if (nPNVal[14]>-1 && nPNVal[14]<4)// align4
		sAlign4.set(sArAlign[nPNVal[14]]);
	if (nPNVal[15]>-1 && nPNVal[15]<4)// align5
		sAlign5.set(sArAlign[nPNVal[15]]);	
	if (nPNVal[16]>-1 && nPNVal[16]<2)// alignAnt
		sAlignAnt.set(sArAlignAnt[nPNVal[16]]);	
	if (nPNVal[17]>-1 && nPNVal[17]<2)// mill
		sMill.set(sArMill[nPNVal[17]]);	
	if (nPNVal[18]>-1 && nPNVal[18]<2)// wptool
		sWPTool.set(sArWPTool[nPNVal[18]]);					
		
		return;
	}// end on insert
//end on insert________________________________________________________________________________

// executionloops
//	if (_kNameLastChangedProp == sInstall1 || _kNameLastChangedProp == sInstall2 || _kNameLastChangedProp == sInstall3 || _kNameLastChangedProp == sInstall4 || _kNameLastChangedProp == sInstall5 ||
//		_kNameLastChangedProp == sAlign1 || _kNameLastChangedProp == sAlign2 || _kNameLastChangedProp == sAlign3 || _kNameLastChangedProp == sAlign4 || _kNameLastChangedProp == sAlign5)
//		setExecutionLoops(2);
		
		
// add triggers
	String sTrigger[] = {T("|Reread Symbols|"),T("|Define Symbol|")};
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);		

// trigger0: 
	if (_bOnRecalc && _kExecuteKey==sTrigger[0]) 
	{
		_Map.readFromXmlFile(sPath );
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
			_Map.readFromXmlFile(sPath );
			// Map
			Map map;			
			map.setVector3d("vx", _XU);
			map.setVector3d("vy", _YU);		
			map.setVector3d("vz", _ZU);
			map.setPoint3d("ptOrg", _Pt0);
			map.setString("Cat", scriptName());		
		
			for (int i = 0; i < ents.length(); i++)
			{
				EntPLine epl;
				epl = (EntPLine)ents[i];
				if (i == 0)
					map.setInt("Color", epl.color());	 
				map.setPLine("pl"+i, epl.getPLine());
			}
			_Map.setMap(sSymbolName, map);
			_Map.writeToXmlFile(sPath);
		}	
		else
	reportNotice("\n*****************************************************************\n" + 
		scriptName() + ": " + T("Incorrect user input.") + "\n" + 
		T("You must enter a valid name for the symbol") + "\n" + 
	"*****************************************************************");				
	}// end trigger 1	
				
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
	
	vx.vis(ptOrg, 1);
	vy.vis(ptOrg, 3);
	vz.vis(ptOrg, 150);

	assignToElementGroup(el, TRUE,0, 'E');	
	
// project selected point to frame
	_Pt0 = el.plOutlineWall().closestPointTo(_Pt0);
	_Pt0.vis(2);		
	Point3d ptRef= _Pt0 - vz * el.dPosZOutlineFront();
	int nSide = 1;
	if (vz.dotProduct(_Pt0 - ptOrg) <=0)
	{
		double dggg = el.dPosZOutlineBack();
		ptRef = _Pt0 -  vz * (el.dPosZOutlineBack()+el.dBeamWidth());//
		nSide = -1; 
	}	
	Vector3d vxE = nSide * vx;
	Vector3d vzE = nSide * vz;	

	vzE.vis(ptRef,1);	


// protected display area
	PlaneProfile ppProtected(Plane(ptOrg, vy));
	
// Display
	Display dp(nColor);
	dp.dimStyle(sDimStyle);	
	dp.elemZone(el, 0, 'J');
	dp.addViewDirection(vy);	
	//dp.draw(scriptName(),_Pt0, _XW, _YW, 0,0);

// general
	String sScriptName = "HuS Elektro II";//replace with after debug: scriptName();
	sScriptName.makeUpper();	
	double dTxtDist = U(30);

	int nType = sArType.find(sType);	
	int nAlign1 = sArAlign.find(sAlign1);
	int nArAling[] = {-1,1};
	int nAlignAnt,nTmp;
	nTmp = sArAlignAnt.find(sAlignAnt);
	if (nTmp>-1)
		nAlignAnt = nArAling[nTmp];
		
	int nMill = sArMill.find(sMill);
	int nQtyInstAnt, nArQty[5];
	Point3d ptInstCollection[0];// an array of all installation points
	Point3d ptTubeBox[2], ptTubeBoxAnt[0], ptToolRefAnt, ptArTool[0], ptArToolAnt[0];

// loop installations	for display
	for (int i = 0; i < dAllHeight.length();i++)
	{
		Point3d ptInstCollectionThisHeight[0];// an array of all installation points
		
		
		// optional antenna data
		int bAnt = false;
		if (i == 0 && nAllAlign[i] < 3 && sInstallAnt != "")
		{
			bAnt = true;// flag for later use	
		}// end if antenna bounds
		String sTxt = "h:" + dAllHeight[i];
		String sInst = sAllInstall[i];
		// collect bounds of plines to be displayed
		double dXBounds[5],dXBoundsAnt[2];
		double dYBounds[5], dYBoundsAnt[2];
		double dMaxXBound,dMaxXBoundAnt ,dMaxYBound;
		int nQtyInst;	
		if (sInst != "")
		{
		  for (int j = 0; j < 5; j++)
		  {
	
			String sToken = sInst.token(j);
			if (sToken=="") continue;					
			// find map description of installation
			if (_Map.hasMap(sToken))
			{
				Map map = _Map.getMap(sToken);
				String sCat = map.getString("Cat");
				Vector3d vxSym, vySym, vzSym;
				vxSym = map.getVector3d("vx");
				vySym = map.getVector3d("vy");
				vzSym = map.getVector3d("vz");
				Point3d ptOrgSym = map.getPoint3d("ptOrg");
				sCat.makeUpper();
																			//if (_bOnDebug) reportNotice("\ni:" + i + " Cat:" + sCat + " sScriptName:" + sScriptName + "  Install:" + sToken);	
				// check valid category
				if (sCat == sScriptName)
				{
					nQtyInst++;
					// collect plines
					PLine plSym[0];
					for (int k = 0; k < map.length(); k++)
				   		if (map.hasPLine("pl"+k))
         					plSym.append(map.getPLine("pl"+k));
										
					// collect extreme vertices of pline bounds
					Point3d ptMinMax[0];
					for (int k = 0; k < plSym.length(); k++)
					{
						PlaneProfile pp(plSym[k]);
						if (pp.area() < U(1))
							ptMinMax.append(plSym[k].vertexPoints(TRUE));
						else
						{
							LineSeg ls = pp.extentInDir(vxSym);
							ptMinMax.append(ls.ptStart());
							ptMinMax.append(ls.ptEnd());
						}
					}
					ptMinMax = Line(ptOrgSym , vxSym ).orderPoints(ptMinMax);
					dXBounds[j] = dScale *  vxSym .dotProduct(ptMinMax[ptMinMax.length()-1] - ptMinMax[0]);

					ptMinMax = Line(ptOrgSym , vySym ).orderPoints(ptMinMax);
					dYBounds[j] = dScale *  vySym .dotProduct(ptMinMax[ptMinMax.length()-1] - ptMinMax[0]);
				}// endif cat
			}// end if token
			else if (sToken != "")// token not found
			{
				reportNotice("\n*********\n" + scriptName() + " " + T("|Element|") + " " + el.number() + " " + T("|Installation|") + " " + j);
				reportNotice("\n" + sToken + ": " + T("|Symbol not found in:|") + _kPathHsbCompany  + "\\hsbSymbolRecords.xml");
				reportNotice("\n" + T("|Check content of xml definition and/or reread the symbol definition|"));
				reportNotice("\n" + T("|Alignment of symbols and CNC operations might be incorrect.|") + "\n*********");
			}
			
		  }// next j
		  nArQty[i] = nQtyInst; 

		  if(bAnt)//Antenna found
		  {
		  	for (int j = 0; j < 2; j++)
		  	{
				String sToken = sInstallAnt.token(j);
				// find map description of installation
				if (_Map.hasMap(sToken))
				{
					Map map = _Map.getMap(sToken);		
					String sCat = map.getString("Cat");
					Vector3d vxSym, vySym, vzSym;
					vxSym = map.getVector3d("vx");
					vySym = map.getVector3d("vy");
					vzSym = map.getVector3d("vz");
					Point3d ptOrgSym = map.getPoint3d("ptOrg");
					sCat.makeUpper();
				
					// check valid category
					if (sCat == sScriptName)
					{
						nQtyInstAnt++;
						// collect plines
						PLine plSym[0];
						for (int k = 0; k < map.length(); k++)
				   			if (map.hasPLine("pl"+k))
         						plSym.append(map.getPLine("pl"+k));
										
						// collect extreme vertices of pline bounds
						Point3d ptMinMax[0];
						for (int k = 0; k < plSym.length(); k++)
						{
							PlaneProfile pp(plSym[k]);
							LineSeg ls = pp.extentInDir(vxSym);
							ptMinMax.append(ls.ptStart());
							ptMinMax.append(ls.ptEnd());
						}
						ptMinMax = Line(ptOrgSym , vxSym ).orderPoints(ptMinMax);
						dXBoundsAnt[j] = dScale *  vxSym .dotProduct(ptMinMax[ptMinMax.length()-1] - ptMinMax[0]);

						ptMinMax = Line(ptOrgSym , vySym ).orderPoints(ptMinMax);
						dYBoundsAnt[j] = dScale *  vySym .dotProduct(ptMinMax[ptMinMax.length()-1] - ptMinMax[0]);
					}// endif cat
				}// end if token
				else if (sToken != "")// token not found
				{
					reportMessage("\n*********\n" + scriptName() + " " + T("|Element|") + " " + el.number() + " " + T("|Installation|") + " " + j);
					reportMessage("\n" + sToken + ": " + T("|Symbol not found in:|") + _kPathHsbCompany  + "\\hsbSymbolRecords.xml");
					reportMessage("\n" + T("|Alignment of symbols might be incorrect.|") + "\n*********");					
				}
		  	}
		  }	// end if antenna bounds		


		  // store max Y-bound of symbols to determine offset
	  	  if (nAllAlign[i] > 2)// vertical
		  {
			for (int j = 0; j < dYBounds.length(); j++)
			{
				if(dXBounds[j] > dMaxXBound)
					dMaxXBound = dXBounds[j];					
				dMaxYBound += dYBounds[j]*1.1;	
			}
		  }
		  else // horizontal
		  {
			for (int j = 0; j < dYBounds.length(); j++)
			{
				if(dYBounds[j] > dMaxYBound)
					dMaxYBound = dYBounds[j];	
				dMaxXBound += dXBounds[j]*1.1;		
			}	
			// append antenna data
			// append antenna data
			if(bAnt)
			{
				for (int j=0;j< 2; j++)
				{
					dMaxXBound += dXBoundsAnt[j]*1.1;	
					dMaxXBoundAnt += dXBoundsAnt[j]*1.1;	
					if (dMaxYBound < dYBoundsAnt[j])
						dMaxYBound = dYBoundsAnt[j];	
				}//next j
				dMaxXBound += dAntOffset;	
				dMaxXBoundAnt += dAntOffset;		
			}
		  }
		}// end if sInst != ""
//		if (_bOnDebug) reportNotice("\n" + "i: " + i + " dMaxXBound:" + dMaxXBound);		
//		if (_bOnDebug) reportNotice("\n" + "i: " + i + " dMaxYBound:" + dMaxYBound);
			
		
		
				
		// define lineseg for rectangle of all symbols
		Point3d ptBox[2];
		ptBox[0] = _PtW - _XW * 0.5 * dMaxXBound - 0.5 * _YW * dMaxYBound;
		ptBox[1] = _PtW + _XW * 0.5 * dMaxXBound + 0.5 * _YW * dMaxYBound;		
		LineSeg lsDiag(ptBox[0], ptBox[1]);
		if (nAllAlign[i] == 0)// left
			lsDiag.transformBy(-_XW * 0.5 * dMaxXBound);
		else if (nAllAlign[i] == 2)// right
			lsDiag.transformBy(_XW * 0.5 * dMaxXBound);				
		else if (nAllAlign[i] == 3)// vertical
			lsDiag.transformBy(-_YW * 0.5 * dMaxYBound);	
		//lsDiag.vis(i);			
		// set / add z of grip
		if (_PtG.length() < i+1)
			if (i==0)
				_PtG.append(_Pt0 + vzE * 1.5 * dMaxYBound);			
			else
				_PtG.append(_Pt0 + vzE * 0.6 * dMaxYBound);
		_PtG[i].setZ(ptOrg.Z() + dAllHeight[i] );//- dHeightOffset
		
// START GRAPHICS_________________________________________________________________________________________END GRAPHICS_________		
		// add to protected display area
		if (sAllInstall[i] != "")
		{
			PLine plRec(vy);
			CoordSys csTrans;
			csTrans.setToAlignCoordSys(_PtW, _XW, _YW, _ZW, _PtG[i], vxE, -vzE, vy);
			lsDiag.transformBy(csTrans);
			plRec.createRectangle(lsDiag, vxE, -vzE);
			PlaneProfile ppRec(plRec);
			
			// declare a rectangle for txt
			Point3d ptTxt;
			_PtG[i].vis(5);
			if (nAllAlign[i] == 0)// left
				ptTxt = _PtG[i] + vxE * (dTxtDist);
			else if (nAllAlign[i] == 1)// centered
				ptTxt = _PtG[i] + vxE * (0.5 * dMaxXBound + dTxtDist);
			else if (nAllAlign[i] == 2)// right
				ptTxt  = _PtG[i] + vxE * (dMaxXBound + dTxtDist);
			else if (nAllAlign[i] == 3)// vertical
				ptTxt  = _PtG[i] + vxE * (0.5 * dMaxXBound  + dTxtDist)+ vzE * 0.5 * dXBounds[0];
			
			double dTxtX, dTxtY;
			dTxtX = dp.textLengthForStyle(sTxt , sDimStyle);
			dTxtY = dp.textHeightForStyle(sTxt , sDimStyle);
			PLine plRecTxt(vy);
			plRecTxt.createRectangle(LineSeg(ptTxt, ptTxt + vxE * dTxtX + vzE * dTxtY), vxE, vzE);
			plRecTxt.transformBy(-vzE * 0.5 * dTxtY);
			//plRecTxt.vis(3);	
			ppRec.unionWith(PlaneProfile(plRecTxt));		
			Point3d ptPPOrg = ppRec.coordSys().ptOrg();
			ppRec.shrink(-U(10) * dScale);
			
			if (i == 0)
				ppProtected = ppRec;
			else// check intersection
			{
				//Try
				PlaneProfile ppTry = ppProtected;
				int nCnt;
				ppTry.intersectWith(ppRec);
				while (nCnt< 40 && ppTry.area() > U(10))
				{
					//ppTry.vis(nCnt);
					ppRec.transformBy(vzE * U(20) * dScale);
					nCnt++;
					ppTry = ppProtected;
					ppTry.intersectWith(ppRec);
				}
				Vector3d vRec = ppRec.coordSys().ptOrg() - ptPPOrg ;
				_PtG[i].transformBy(vRec);
				ptTxt.transformBy(vRec);
				ppProtected.unionWith(ppRec);
			}
			ppRec.vis(4);
			dp.color(nColor);
			dp.draw(sTxt , ptTxt, vxE, -vzE, 1,0,_kDevice);//ptTxt.vis(1);				

			// declare anchor pline, this symbol shows how the installation is anchored (left, centered...)
			PLine plAnchor(vy);
			plAnchor.addVertex(_PtG[i] - vzE * dScale * U(10));
			plAnchor.addVertex(_PtG[i] - vzE * dScale * U(1) - vxE * dScale * U(.1));
			plAnchor.addVertex(_PtG[i],1);		
			plAnchor.addVertex(_PtG[i] - vzE * dScale * U(1) + vxE * dScale * U(.1),1);		
			plAnchor.close();
			Point3d ptAnchorRef = plAnchor.coordSys().ptOrg();		
			// location and direction of installation
			Point3d ptSym = _PtG[i];				
			if (nAllAlign[i] == 0)// left
			{
				ptSym.transformBy(-vxE * (dMaxXBound - 0.55 * dXBounds[0]));
				plAnchor.transformBy(-vzE * 0.55 * dMaxYBound);
			}
			else if (nAllAlign[i] == 1)// centered
			{
				ptSym.transformBy(-vxE * 0.5 * (dMaxXBound-dXBounds[0]));
				plAnchor.transformBy(-vzE * 0.55 * dMaxYBound);
			}				
			else if (nAllAlign[i] == 2)// right
			{
				ptSym.transformBy(vxE * 0.55 * (dXBounds[0]));	
				plAnchor.transformBy(-vzE * 0.55 * dMaxYBound);
			}					
			else if (nAllAlign[i] == 3)// vertical
			{
				ptSym.transformBy(vzE * 0.5 * (dYBounds[0]));	
				plAnchor.transformBy(-vzE * 0.05 * dMaxXBound);
			}		
			dp.draw(PlaneProfile(plAnchor),_kDrawFilled);
			if (i==0)
			{
				PLine plAnchorRef(vy);
				plAnchorRef.addVertex(plAnchor.coordSys().ptOrg());
				plAnchorRef.addVertex(_Pt0);
				dp.draw(PLine(plAnchorRef));				
			}
			
			Point3d ptSymAnt;
			// 5 possible installtions per height
			for (int j = 0; j < 5; j++)
			{
				ptSym.vis(j);	
				String sToken = sInst.token(j);
				// find map description of installation
				if (_Map.hasMap(sToken))
				{
					Map map = _Map.getMap(sToken);
					String sCat = map.getString("Cat");
					sCat.makeUpper();
				
					// check valid category
					if (sCat == sScriptName)
					{
						int bDrawOk = TRUE;
						PLine plSym[0];
						Point3d ptOrgSym;
						Vector3d vxSym, vySym, vzSym;
					
						for (int k = 0; k < map.length(); k++)
					   		if (map.hasPLine("pl"+k))
  	       					plSym.append(map.getPLine("pl"+k));
						if (map.hasVector3d("vx"))   vxSym = map.getVector3d("vx");     else bDrawOk = FALSE;           
						if (map.hasVector3d("vy"))   vySym = map.getVector3d("vy");     else bDrawOk = FALSE;  
						if (map.hasVector3d("vz"))   vzSym = map.getVector3d("vz");     else bDrawOk = FALSE;        
						if (map.hasPoint3d("ptOrg")) ptOrgSym = map.getPoint3d("ptOrg"); else bDrawOk = FALSE;  
						int nPlColor = nColor;
						if (map.hasInt("Color"))
							nPlColor = map.getInt("Color");
							
						if (i == 0 && j== 0 && bAnt && nAlignAnt == -1)
						{
							ptSymAnt = ptSym;
							ptSym.transformBy(vxE * dMaxXBoundAnt);		
						}
						if (bDrawOk)
						{
							CoordSys csTrans;
							csTrans.setToAlignCoordSys(ptOrgSym, vxSym, vySym, vzSym, ptSym, vxE * dScale, -vzE * dScale, vy * dScale);
						
							for (int k = 0; k < plSym.length(); k++)
							{
								plSym[k].transformBy(csTrans);
								dp.color(nPlColor);
								dp.draw(plSym[k]);
							}
							
								;//ptSym.vis(j);						
							if (j < 4)	
								if (nAllAlign[i] == 3)
									ptSym.transformBy(vzE * 0.5 * (dYBounds[j]+dYBounds[j+1]) * 1.1);
								else if (dXBounds[j+1] > 0)
									ptSym.transformBy(vxE * 0.5 * (dXBounds[j]+dXBounds[j+1]) * 1.1);	
						//reportNotice("\n" + sToken + bDrawOk );	
						}// endif (bDrawOk)			
					}
				}
			}// next j
			
			
		// do antenna graphics	
			if (bAnt)
			{
				if (nAlignAnt == 1)// right aligned antenna
					ptSymAnt = ptSym + vxE * (dAntOffset + 0.5 * dXBoundsAnt[0]);
				// 2 possible installations per height
				for (int j = 0; j < 2; j++)
				{
					ptSymAnt.vis(j);	
					String sToken = sInstallAnt.token(j);
					//	 find map description of installation
					if (_Map.hasMap(sToken))
					{
						Map map = _Map.getMap(sToken);
						int bDrawOk = TRUE;
						PLine plSym[0];
						Point3d ptOrgSym;
						Vector3d vxSym, vySym, vzSym;
					
						for (int k = 0; k < map.length(); k++)
				  			if (map.hasPLine("pl"+k))
 	       				plSym.append(map.getPLine("pl"+k));
					if (map.hasVector3d("vx"))   vxSym = map.getVector3d("vx");     else bDrawOk = FALSE;           
					if (map.hasVector3d("vy"))   vySym = map.getVector3d("vy");     else bDrawOk = FALSE;  
					if (map.hasVector3d("vz"))   vzSym = map.getVector3d("vz");     else bDrawOk = FALSE;        
					if (map.hasPoint3d("ptOrg")) ptOrgSym = map.getPoint3d("ptOrg"); else bDrawOk = FALSE;  
					int nPlColor = nColor;
					if (map.hasInt("Color"))
						nPlColor = map.getInt("Color");
						
					if (bDrawOk)
					{
						CoordSys csTrans;
						csTrans.setToAlignCoordSys(ptOrgSym, vxSym, vySym, vzSym, ptSymAnt, vxE * dScale, -vzE * dScale, vy * dScale);
					
						for (int k = 0; k < plSym.length(); k++)
						{
							plSym[k].transformBy(csTrans);
							dp.color(nPlColor);
							dp.draw(plSym[k]);
						}
					
						if (j < 1)	
							if (nAllAlign[i] == 3)
								ptSymAnt.transformBy(vzE * 0.5 * (dYBounds[j]+dYBounds[j+1]) * 1.1);
							else
								ptSymAnt.transformBy(vxE * 0.5 * (dXBoundsAnt[j]+dXBoundsAnt[j+1]) * 1.1);	
					}// endif (bDrawOk)			
				}
			}// next j						
		}
		ptSymAnt.vis(222);
// END GRAPHICS_________________________________________________________________________________________END GRAPHICS_________	

// START TOOLING_________________________________________________________________________________________START TOOLING_______	
			Point3d ptToolRef = ptRef;
			ptToolRef.transformBy(vy * (dAllHeight[i] ));//- dHeightOffset
			ptToolRef.vis(i);
			// relocate tool ref for vertical installation > qty 3

			Vector3d vxTool= vxE;	
			Vector3d vyTool= vy;
			if (nAllAlign[i] == 0)//left
				ptToolRef.transformBy(-vxE * (nQtyInst-1)*dInstOffset);							
			if (nAllAlign[i] == 1)//centered
				ptToolRef.transformBy(-vxE * (nQtyInst - 1)/2*dInstOffset);		
			if (nAllAlign[i] == 3)// vertical
			{
				if (nQtyInst>2)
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
			ptElemTool.transformBy(vzTool * (vzTool.dotProduct(el.zone(nMyZn).ptOrg()- ptElemTool)+el.zone(nMyZn).dH()));//ptElemTool.vis(3);

		// declare pt ref for antenna and noNail
			Point3d ptNNBox[2];// noNail def
			Point3d ptElemToolAnt = ptElemTool;
			
				
			if (bAnt && nAlignAnt == -1)// left aligned antenna)	
			{
				ptElemToolAnt.transformBy(-vxE * (dAntOffset + (nQtyInstAnt-2) * dInstOffset));
				ptNNBox[0] = ptElemToolAnt- (vxTool+ vyTool) * 0.5 * dInstOffset;				
			}
			else
				ptNNBox[0] = ptElemTool - (vxTool+ vyTool) * 0.5 * dInstOffset;
			ptNNBox[0].vis(5);
			//ptElemTool.vis(3);
																		//if (_bOnDebug) reportNotice("\nappending height i:" + i);	
		// 5 possible installtions per height
			for (int j = 0; j < nQtyInst; j++)
			{
				// collect all installation points
																		//if (_bOnDebug) reportNotice("\n   installation j:"+j + ptElemTool);			
				ptInstCollection.append(ptElemTool);
				ptInstCollectionThisHeight.append(ptElemTool);
				if (i==0) ptArTool.append(ptElemTool);
				if (sWPTool == sArWPTool[0]){
					PLine plCirc(vzE);
					plCirc.createCircle(ptElemTool , -vzTool , 	dDiam/2);		
					ElemMill elMill(nMyZn ,plCirc,dDepthInst,  0, _kLeft,_kTurnWithCourse,_kNoOverShoot);
					if (nType != 2) el.addTool(elMill);
				}
				else{
					ElemDrill elDrill(nMyZn,ptElemTool ,-vzTool, dDepthInst,dDiam,0);
					if (nType != 2) el.addTool(elDrill);
				}	
			// solid wall extra drill
				if (nType)
				{
					if (nType != 2) el.addTool(ElemDrill(nZnMill,ptElemTool ,-vzTool, U(50),U(80),1));	
					if ((j==0 || j == nQtyInst-1) && i == 0)
					if (nType != 2) el.addTool(ElemDrill (nZnMill,ptElemTool - vy * U(45) ,-vzTool, U(50),dDiam,1));						
				}	
				ptElemTool.transformBy(vxTool* dInstOffset);
				//
			}// next j	
			
			
			// collect horzizontal extremes
			if (i>0 && ptInstCollectionThisHeight.length()>1 && nAllAlign[i]<3)
			{
				ptInstCollectionThisHeight = Line(ptInstCollectionThisHeight [0],vxE).orderPoints(ptInstCollectionThisHeight );
				for (int j = 0; j < ptInstCollectionThisHeight .length(); j++)
					ptInstCollectionThisHeight [j].vis(j);			
				PLine plMill(vzE);
				plMill.addVertex(ptInstCollectionThisHeight[0]-(vxE-vy)*.5*dDiam);
				plMill.addVertex(ptInstCollectionThisHeight[ptInstCollectionThisHeight.length()-1]+(vxE+vy)*.5*dDiam);
				plMill.vis(3);
				
				ElemMill elMill(abs(nZnMill) * nSide ,plMill,dMillDepth,  nToolingIndexTube, _kRight,_kTurnWithCourse,_kNoOverShoot);	
				el.addTool(elMill);	
				
				
			}
			
			if (bAnt && nAlignAnt == 1)// right aligned antenna)	
			{
				ptElemToolAnt = ptElemTool;
				ptElemToolAnt.transformBy(vxE * (dAntOffset-dInstOffset));	
				ptElemTool= ptElemToolAnt + vxTool * nQtyInstAnt * dInstOffset;	
			}
		
			
		// 2 possible antenna installations on first height
			if (bAnt)
			{
			for (int j = 0; j < nQtyInstAnt; j++)
			{
				// collect all installation points
				ptInstCollection.append(ptElemToolAnt);
				ptArToolAnt.append(ptElemToolAnt);				
				if (sWPTool == sArWPTool[0]){
					PLine plCirc(vzE);
					plCirc.createCircle(ptElemToolAnt, -vzTool , 	dDiam/2);		
					ElemMill elMill(nMyZn ,plCirc,dDepthInst,  0, _kLeft,_kTurnWithCourse,_kNoOverShoot);
					if (nType != 2) el.addTool(elMill);
				}
				else{
					ElemDrill elDrill(nMyZn,ptElemToolAnt,-vzTool, dDepthInst,dDiam,0);
					if (nType != 2) el.addTool(elDrill);			
				}
				
			// solid wall extra drills
				if (nType)
				{
					el.addTool(ElemDrill (nZnMill,ptElemToolAnt ,-vzTool, U(50),U(80),1));						
					el.addTool(ElemDrill (nZnMill,ptElemToolAnt - vy * U(45) ,-vzTool, U(50),dDiam,1));	
				}
				
				ptTubeBoxAnt.append(ptElemToolAnt);
				ptElemToolAnt.transformBy(vxTool* dInstOffset);
				ptElemToolAnt.vis(j);
			}// next j				
			
		}

			
		// no nail def installation	
			ptNNBox[1] = ptElemTool - (vxTool- vyTool) * 0.5 * dInstOffset;
			ptNNBox[1].vis(2);	
			PLine plNN(vzTool);
			int nSgn = abs(nMyZn)/nMyZn;
			plNN.createRectangle(LineSeg(ptNNBox[0],ptNNBox[1]),vxTool,vyTool);
			for (int j = abs(nMyZn); j > 0; j--)
			{
				ElemNoNail elNN(j * nSgn, plNN);
				if (nType != 2) el.addTool(elNN);
			}
// END TOOLING___________________________________________________________________________________________END TOOLING_________
		}// endif sInstall != ""					
	}// next i





	
// START INSTANCE TOOLING________________________________________________________________________________START INSTANCE TOOLING
	// check optional antenna data
	int bAnt = false;
	if (nAllAlign[0] < 3 && sInstallAnt != "")
		bAnt = true;
		
	// order all installation points vertical
	ptInstCollection = Line(_Pt0, vy).orderPoints(ptInstCollection);
	
	
// check for valid installations
	if (ptInstCollection.length() < 1)
	{
		reportNotice("\n*****************************************************************\n" + 
		"*********\n" + scriptName() + " " + T("|Element|") + " " + el.number() + "\n" +
		T("No valid installations found") + "\n" + 
		T("No CNC tools will be appended") + "\n" + 
		T("Check company path and content of hsbSymbolRecords.xml") + "\n" +
		"*****************************************************************");
	}
	
//START STICKFRAME --------------------------------------------------------
if (nType == 0)
{	
	// build NN and beamcut
	PLine plTube(vzE),plTubeAnt(vzE);
	ptTubeBox[0] = ptRef - vxE * 0.5 * dMillWidth - vy * U(10000) ;
	ptTubeBox[1] = ptRef + vxE * 0.5 * dMillWidth + vy * U(10000);
	plTube.createRectangle(LineSeg(ptTubeBox[0],ptTubeBox[1]), vxE, vy);

	// optional antenna data
	BeamCut bcAnt[0];
	if (bAnt)
	{		
		for (int i = 0; i < nQtyInstAnt; i++)
		{
			bcAnt.append(BeamCut(ptTubeBoxAnt[i], vy, vx, vzE, U(20000), dMillWidth, 2*dMillDepth, -1,0,0));
			// transform to correct element z
			bcAnt[i].transformBy(vzE * vzE.dotProduct(ptRef - ptTubeBoxAnt[i]) + vy * 0.5*dInstOffset);
		}
		if (ptTubeBoxAnt.length() < 2) ptTubeBoxAnt.append(ptTubeBoxAnt[0]);
		ptTubeBoxAnt[0] = ptTubeBoxAnt[0]- vxE * 0.5 * dMillWidth - vy * dHeight1*2;
		ptTubeBoxAnt[1] = ptTubeBoxAnt[1] + vxE * 0.5 * dMillWidth + vy * 0.5 * dInstOffset;
		plTubeAnt.createRectangle(LineSeg(ptTubeBoxAnt[0],ptTubeBoxAnt[1]), vxE, vy);	
	}	
	
	BeamCut bc(ptRef, vy, vx, vzE, U(20000), dMillWidth, 2*dMillDepth, 0,0,0);
	if (nMill == 1)//bottom
	{
		CoordSys cs;
		cs.setToTranslation(-vy * (vy.dotProduct(ptTubeBox[1]-ptInstCollection[ptInstCollection.length()-1])-0.5*dInstOffset));
		plTube.transformBy(cs);
		bc.transformBy(cs);
	}
	if (nMill == 3)//top
	{
		CoordSys cs;
		cs.setToTranslation(-vy * (vy.dotProduct(ptTubeBox[0]-ptInstCollection[0])+0.5*dInstOffset));
		plTube.transformBy(cs);
		bc.transformBy(cs);
	}		

	// STICKFRAME: collect beams and add tools if zone 0 selected
	if (nZnMill == 0 && nType == 0)
	{
		Beam bm[0];
		bm = el.beam();
		if (bm.length() > 0 && nMill >0)
		{
			bc.addMeToGenBeamsIntersect(bm);
			for (int i = 0; i < nQtyInstAnt; i++)
				bcAnt[i].addMeToGenBeamsIntersect(bm);	
		}
	}
		
	// NoNails: find element contour in every zone
	for (int j = 0; j < 6; j++)	
	{	
		int nZn = (j+1)*nSide;
		if (el.zone(nZn).dH()>0)
		{
			Point3d ptEnv = _Pt0 - vzE * vzE.dotProduct(_Pt0 - el.zone(nZn).ptOrg());
			ptEnv.vis(j);
			PLine plEnv, plEnvAnt;
			plEnv = el.plEnvelope(ptEnv );
			
			PlaneProfile ppEnv(plEnv);
			ppEnv.shrink(-U(5));
			PlaneProfile ppEnvAnt = ppEnv;
			ppEnv.intersectWith(PlaneProfile(plTube));
			ppEnvAnt.intersectWith(PlaneProfile(plTubeAnt));
			//ppEnv.vis(2);
			//make sure it's squared
			plEnv.createRectangle(ppEnv.extentInDir(vxE), vxE, vy);
			plEnvAnt.createRectangle(ppEnvAnt.extentInDir(vxE), vxE, vy);
			if (ppEnv.area() > U(10))
			{
				ElemNoNail elNNTube(nZn,plEnv);
				if (nType != 2)el.addTool(elNNTube);
			}
			if (ppEnvAnt.area() > U(10))
			{
				ElemNoNail elNNTubeAnt(nZn,plEnvAnt);
				if (nType != 2) el.addTool(elNNTubeAnt);
			}			
		}
		else
			break;
	}
			
	// bottom element mill if element milling zone != 0
	if (nZnMill != 0 && ptArTool.length() > 0)
	{
		Point3d ptMillRef[0];
		if (nAlign1 == 0)
		{
			ptArTool = Line(_Pt0, -vxE).orderPoints(ptArTool);
			ptMillRef.append(ptArTool[0] - vy * U(100));
			ptMillRef[0].vis(1);		
		}
		else if (nAlign1 == 1 || nAlign1 == 3)
		{
			Point3d ptTmp;
			ptTmp.setToAverage(ptArTool);
			ptMillRef.append(ptTmp);
			ptMillRef[0].vis(3);			
		}		
		if (nAlign1 == 2)
		{
			ptArTool = Line(_Pt0, vxE).orderPoints(ptArTool);
			ptMillRef.append(ptArTool[0] - vy * U(100));
			ptMillRef[0].vis(1);		
		}
		for (int i = 0; i < ptArToolAnt.length(); i++)
			ptMillRef.append(ptArToolAnt[i]);
						

		for (int i = 0; i < ptMillRef.length(); i++)
		{
			PLine plEnv;
			plEnv = el.plEnvelope(el.zone(nZnMill).ptOrg());
			PlaneProfile ppEnv(plEnv);
			PLine plMill(vzE);
			plMill.createRectangle(LineSeg(ptMillRef[i] - vxE * 0.5 * dMillWidth, ptMillRef[i] + vxE * 0.5 * dMillWidth - vy * 2 * dHeight1),vxE, vy);
			ppEnv.intersectWith(PlaneProfile(plMill));
			
			if (ppEnv.area() > U(100))
			{
				ppEnv.vis(i);		
				LineSeg ls = ppEnv.extentInDir(vxE);
				ls.ptMid().vis(3);
				Point3d ptLs[0];
				ptLs.append(ls.ptStart());
				ptLs.append(ls.ptEnd());
				ptLs = Line(ptRef,vy).orderPoints(ptLs);	
				// create mill
				Point3d ptRailMill[0];
				ptRailMill.append(ls.ptMid() + vxE * 0.5 * dMillWidth);
				ptRailMill[0].setZ(ptLs[0].Z());
				ptRailMill.append(ptRailMill[0] + vy * dMillHeight);		
				ptRailMill.append(ptRailMill[0] + vy * dMillHeight - vxE * dMillWidth);	
				ptRailMill.append(ptRailMill[0] - vxE * dMillWidth);	
	
				PLine plRailMill(vzE);
				plRailMill.vis(i);
				for (int j = 0; j < ptRailMill.length(); j++)
				{
					plRailMill.addVertex(ptRailMill[j]);
					ptRailMill[j].vis(j);
				}	
				ElemMill elRailMill(abs(nZnMill) * nSide ,plRailMill,dMillDepth,  nToolingIndexTube, _kLeft,_kTurnWithCourse,_kNoOverShoot);	
				if (nType != 2) el.addTool(elRailMill);	
			}// valid area
		}// next i
	}
}// end STICKFRAME---------------------------------------------------------------

//START SOLID WALL::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
else if (nType) 
{
	// get element contour in milling zone	
	PLine plEnv;
	plEnv = el.plEnvelope(el.zone(nZnMill).ptOrg());
	PlaneProfile ppEnv(plEnv);
	
	//START vertical milling first installation
	ptArTool = Line(_Pt0, vxE).orderPoints(ptArTool);
	Point3d ptMillRef[0];
	ptMillRef.append(ptArTool[0]);
	ptMillRef.append(ptArTool[ptArTool.length()-1]);	
	if (nAlign1 == 0)
	{
		ptMillRef[1].setZ(ptInstCollection[ptInstCollection.length()-1].Z());
		ptMillRef.append(ptArToolAnt);
	}
	else if (nAlign1 == 2)
	{
		ptMillRef[0].setZ(ptInstCollection[ptInstCollection.length()-1].Z());
		ptMillRef.append(ptArToolAnt);		
	}
	else if (nAlign1 == 3)
	{
		ptMillRef.setLength(1);	
		ptMillRef[0].setZ(ptInstCollection[ptInstCollection.length()-1].Z());
	}	
	
	for (int i = 0; i < ptMillRef.length(); i++)
	{
		
	// baseline drills
		Point3d ptBaseDr = ptMillRef[i], pt1, pt2;
		ptBaseDr.setZ(ptOrg.Z()+dOffsetBaselineDrill);
		ptBaseDr.transformBy(-vxE * (nNumBaslineDrills -1)/2 * dBaseDrillDiam);
		pt1 = ptBaseDr - (vx+vy) * 0.5 * dBaseDrillDiam ;
		pt2 = pt1 + vy * dBaseDrillDiam;
		
		for (int j = 0; j < nNumBaslineDrills; j++)
		{
			if (nType != 2) el.addTool(ElemDrill(nZn1, ptBaseDr , -vzE, dDepthDrillInside  , dBaseDrillDiam,nToolingIndexDr));
			ptBaseDr.transformBy(vxE * dBaseDrillDiam);
			pt2.transformBy(vxE * dBaseDrillDiam);
		}
		
		// no nail area baseline drill
		PLine plNN(vzE);
		plNN.createRectangle(LineSeg(pt1,pt2),vxE,vy);
		for (int j = abs(nZn1); j > 0; j--)
			if (nType != 2) el.addTool(ElemNoNail(nSide * j,plNN));
	// end base line drills		
		
		// declare copy of element contour
		PlaneProfile ppTool = ppEnv;
		// get milling geometry from intersection		
		PLine plMill(vzE);
		plMill.createRectangle(LineSeg(ptMillRef[i] - vxE * 0.5 * dMillWidth, ptMillRef[i] + vxE * 0.5 * dMillWidth - vy *U(10000)),vxE, vy);;
		ppTool.intersectWith(PlaneProfile(plMill));
			
		if (ppEnv.area() > U(100) && ppTool.area() > U(100))
		{
			LineSeg ls = ppTool.extentInDir(vxE);
			Point3d ptLs[0];
			ptLs.append(ls.ptStart());
			ptLs.append(ls.ptEnd());
			ptLs = Line(ptRef,vy).orderPoints(ptLs);	
			// create mill
			Point3d ptRailMill[0];
			ptRailMill.append(ls.ptMid() + vxE * 0.5 * dMillWidth);
			ptRailMill[0].setZ(ptLs[0].Z());
			ptRailMill.append(ptRailMill[0]);
			ptRailMill[1].setZ(ptLs[1].Z() + 0.5 * dMillWidth);		
			// Version 1.7 : don't mill two ways as milling head now is of desired width of wirechase
			//ptRailMill.append(ptRailMill[1] - vxE * dMillWidth);	
			//ptRailMill.append(ptRailMill[0] - vxE * dMillWidth);	
			PLine plMill(vzE);
			for (int j = 0; j < ptRailMill.length(); j++)
				plMill.addVertex(ptRailMill[j]);
	
			ElemMill elRailMill(abs(nZnMill) * nSide ,plMill,dMillDepth,  nToolingIndexTube, _kLeft,_kTurnWithCourse,_kNoOverShoot);	
				// abs(nZnMill) * nSide   makes sure milling is always on side of _pt0
			if (nType != 2) el.addTool(elRailMill);	
			
			// Version 1.8 : append the boxed points for NN
			plMill.addVertex(ptRailMill[1] - vxE * dMillWidth);	
			plMill.addVertex(ptRailMill[0] - vxE * dMillWidth);				
			// close pline for NN
			plMill.close();
			// no nail every zone on this side
			for (int j = 0; j < 6; j++)	
			{
				int nZn = (j+1)*nSide;
				if (el.zone(nZn).dH()>0)
				{
					ElemNoNail elNN(nZn,plMill);
					if (nType != 2) el.addTool(elNN);	
				}
			}
		}// valid area
	}// next i
	// end install 1
	
	// add extra vertical mill if centered alignment
	if (nArQty[1] > 0 && nArQty[0]>1 && nAlign1 == 1)
	{
		// declare copy of element coontour
		PlaneProfile ppTool = ppEnv;
		// build NN and mill
		PLine plTool(vzE);
		Point3d pt1, pt2;
		pt1 = ptRef - vxE * 0.5 * dMillWidth - vy * U(10000) ;
		pt2 = ptRef + vxE * 0.5 * dMillWidth + vy * U(10000);
		plTool.createRectangle(LineSeg(pt1,pt2), vxE, vy);
		plTool.vis(1);
		CoordSys cs;
		cs.setToTranslation(-vy * (vy.dotProduct(pt2-ptInstCollection[ptInstCollection.length()-1])-0.5*dInstOffset));
		plTool.transformBy(cs);												//plTool.vis(4);		
		ppTool.intersectWith(PlaneProfile(plTool));	
		LineSeg lsTool = ppTool.extentInDir(vxE);
		
		//Version 1.7	
		//plTool.createRectangle(LineSeg(lsTool.ptStart(),lsTool.ptEnd()), vxE, vy);		
		plTool=PLine(lsTool.ptStart(),lsTool.ptEnd());
		plTool.projectPointsToPlane(Plane(ptRef + vxE * 0.5 * dMillWidth,vxE),vxE);


		ElemMill elTube(nZnMill,plTool,dMillDepth,  nToolingIndexTube, _kRight,_kTurnWithCourse,_kNoOverShoot);	
			// abs(nZnMill) * nSide   makes sure milling is always on side of _pt0
		if (nType != 2) el.addTool(elTube);	
		
			
		// Version 1.8 :
		plTool.createRectangle(LineSeg(lsTool.ptStart(),lsTool.ptEnd()), vxE, vy);		
		// no nail every zone on this side
		for (int j = 0; j < 6; j++)	
		{
			int nZn = (j+1)*nSide;
			if (el.zone(nZn).dH()>0)
			{
				ElemNoNail elNN(nZn,plTool);
				if (nType != 2) el.addTool(elNN);	
			}
		}
		
		
		
	}
	// END vertical milling

	
	//Version 1.7 don't append horizontal mill for single installations
	int bDoHorizontal;
	if(sInstall1.find(";",0)>-1 || nQtyInstAnt>0)
		bDoHorizontal=true;


	// START horizontal milling	
	if (nAlign1 != 3)// do not perform for vertical alignment
	{
		Point3d ptHorMill[0];
		ptHorMill = ptArTool;
		ptHorMill.append(ptArToolAnt);
		ptHorMill = Line(ptRef,vxE).orderPoints(ptHorMill);
		PLine plHorMill(vzE);
		plHorMill.addVertex(ptHorMill [0] - vxE * 0.5 * dMillWidth+ vy * 0.5 * dMillWidth);	
		plHorMill.addVertex(ptHorMill [ptHorMill .length()-1] + vxE * 0.5 * dMillWidth+ vy * 0.5 * dMillWidth);
		ElemMill elHorMill(abs(nZnMill) * nSide ,plHorMill,dMillDepth,  nToolingIndexTube, _kRight ,_kTurnWithCourse,_kNoOverShoot);	
			// abs(nZnMill) * nSide   makes sure milling is always on side of _pt0
		//Version 1.7 don't append horizontal mill for single installations	
		if (nType != 2 &&  bDoHorizontal ) el.addTool(elHorMill);	
	}
	// END horizontal milling		
	
}//END SOLID WALL::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::	


// END STICKFRAME TOOLING__________________________________________________________________________________END STICKFRAME TOOLING
	
	//ppProtected.vis(2);
	
	
	









#End
#BeginThumbnail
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
D0F`[8<$^@S2`<H!QS@4!8,X/`_\`K4[#N`&1QD?2EJ*]C__9
`







#End
