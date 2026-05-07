#Version 7
#BeginDescription



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 2
#KeyWords 
#BeginContents
// // ########################################################################
// Script			:  
// Description	: 
// Author		: 
// Date			: 
// ------------------------------------------------------------------------------------------------------------------------------------
// Changes:
// ---------------
// Date		Change By		Description
// ------------------------------------------------------------------------------------------------------------------------------------
//
//
// #########################################################################

// basics and props
	U(1,"mm");
	String sArNY[] = { T("No"), T("Yes")};
	String sArType[] = { T("Stickframe"), T("Solid wall")};
	String sArAlign[] = { T("Left"), T("Centered"), T("Right"), T("Vertical")};	
	String sArAlignAnt[] = { T("Left"), T("Right")};	
	int nArZns[] = { -5,-4,-3,-2,-1,0,1,2,3,4,5};
		
	PropString sType(11,sArType,T("|Type|"));	
	
	PropString sInstall1(1, "", T("|Installations|") + " 1");
	PropDouble dHeight1(1, 0,"   " + T("|Height|") + " 1");	
	PropString sAlign1(6, sArAlign, "   " + T("|Alignment|") + " 1");
	PropInt nZn1(2, nArZns, "   " + T("|Zone|") + " 1");

	PropString sInstallAnt(13, "", "   " + T("|Installations|") + " " + T("|Antenna/Cat|"));
	PropString sAlignAnt(14, sArAlignAnt, "   " + T("|Alignment|") + " " + T("|Antenna/Cat|"));
	PropDouble dAntOffset (14, U(150), "   " + T("|Offset to main installation|"));	
				
	PropString sInstall2(2, "", T("|Installations|") + " 2");
	PropDouble dHeight2(2, 0, "   " + T("|Height|") + " 2");	
	PropString sAlign2(7, sArAlign, "   " + T("|Alignment|") + " 2");	
	PropInt nZn2(3, nArZns, "   " + T("|Zone|") + " 2");	
	
	PropString sInstall3(3, "", T("|Installations|") + " 3");
	PropDouble dHeight3(3, 0, "   " + T("|Height|") + " 3");
	PropString sAlign3(8, sArAlign, "   " + T("|Alignment|") + " 3");	
	PropInt nZn3(4, nArZns, "   " + T("|Zone|") + " 3");	
	
	PropString sInstall4(4, "", T("|Installations|") + " 4");
	PropDouble dHeight4(4, 0,"   " +  T("|Height|") + " 4");	
	PropString sAlign4(9, sArAlign, "   " + T("|Alignment|") + " 4");	
	PropInt nZn4(5, nArZns, "   " + T("|Zone|") + " 4");	
	
	PropString sInstall5(5, "", T("|Installations|") + " 5");				
	PropDouble dHeight5(5, 0, "   " + T("|Height|") + " 5");
	PropString sAlign5(10, sArAlign,"   " +  T("|Alignment|") + " 5");	
	PropInt nZn5(6, nArZns, "   " + T("|Zone|") + " 5");
		
	String sAllInstall[] = {sInstall1,sInstall2,sInstall3, sInstall4,sInstall5};
	int nAllAlign[] = {sArAlign.find(sAlign1),sArAlign.find(sAlign2),sArAlign.find(sAlign3),sArAlign.find(sAlign4),sArAlign.find(sAlign5)};
	double dAllHeight[] = {dHeight1,dHeight2,dHeight3, dHeight4,dHeight5};
	int  nAllZn[] = {nZn1,nZn2,nZn3, nZn4,nZn5};	
	
	PropDouble dDiam(6,U(68),T("|Diameter|"));
	PropDouble dDepthInst(12,U(68),T("|Depth of installation|"));
	PropDouble dDiamOutsideOutlet(13,U(40),T("Diameter Outside Outlet"));	
				
	PropDouble dHeightOffset (7,U(30),T("|Height Offset|"));
	PropInt nNumBaslineDrills(1,2,T("|Number base drills|"));
	PropDouble dDepthDrillInside (9,U(28),T("|Depth of base drills|"));
	
	String sArMill[] = {T("|None|"),T("|Bottom|"),T("|Both|"),T("|Top|")};
	PropString sMill(12,sArMill,T("|Tube Milling|"));	
	PropDouble dMillDepth(10,U(30),"   " + T("|Depth of milling|"));
	PropDouble dMillWidth(11,U(40),"   " + T("Width of milling"));
	PropDouble dMillHeight(8,U(140),"   " + T("Height of milling"));
	PropInt nZnMill(7, nArZns, "   " + T("|Zone|") + " " + T("|Tube Milling|"));

	String sArWPTool[] = {T("Milling"), T("Drill")};
	PropString sWPTool(11,sArWPTool,T("|CNC Tool|"));
	PropInt nToolingIndexDr(1, 1, "   " + T("|Toolingindex|") + " " + T("|Drills|"));		
	
	//PropString sDir(11,sArDir,T("|Symbol Aspect|"));	
	PropDouble dScale(0,1,T("|Scale factor|"));
	PropString sDimStyle(0,_DimStyles,T("|Dimstyle|"));
	PropInt nColor (0,3,T("|Color|"));

	double dInstOffset = U(72); // offset between drills	
	String sPath = _kPathHsbCompany  + "\\hsbSymbolRecords.xml";
// on insert
	if (_bOnInsert){
		showDialog();
		
		_Element.append(getElement());
		_Pt0 = getPoint();
		_Map.readFromXmlFile(sPath );
		return;
	}// end on insert
//end on insert________________________________________________________________________________

// executionloops
	if (_kNameLastChangedProp == sInstall1 || _kNameLastChangedProp == sInstall2 || _kNameLastChangedProp == sInstall3 || _kNameLastChangedProp == sInstall4 || _kNameLastChangedProp == sInstall5 ||
		_kNameLastChangedProp == sAlign1 || _kNameLastChangedProp == sAlign2 || _kNameLastChangedProp == sAlign3 || _kNameLastChangedProp == sAlign4 || _kNameLastChangedProp == sAlign5)
		setExecutionLoops(2);
		
		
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
		String sSymbolName = getString(T("|enter name:|"));
		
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

	assignToElementGroup(el, TRUE,0, 'J');	
	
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
	dp.addViewDirection(vy);	
	//dp.draw(scriptName(),_Pt0, _XW, _YW, 0,0);

// general
	String sScriptName = "HuS Elektro II";//replace with after debug: scriptName();
	sScriptName.makeUpper();	
	double dTxtDist = U(30);
	
	int nAlign1 = sArAlign.find(sAlign1);
	int nArAling[] = {-1,1};
	int nAlignAnt = nArAling[sArAlignAnt.find(sAlignAnt)];
	int nMill = sArMill.find(sMill);
	int nQtyInstAnt;
	Point3d ptInstCollection[0];// an array of all installation points
	Point3d ptTubeBox[2], ptTubeBoxAnt[0], ptToolRefAnt, ptArTool[0], ptArToolAnt[0];

// loop installations	for display
	for (int i = 0; i < dAllHeight.length();i++)
	{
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
						LineSeg ls = pp.extentInDir(vxSym);
						ptMinMax.append(ls.ptStart());
						ptMinMax.append(ls.ptEnd());
					}
					ptMinMax = Line(ptOrgSym , vxSym ).orderPoints(ptMinMax);
					dXBounds[j] = dScale *  vxSym .dotProduct(ptMinMax[ptMinMax.length()-1] - ptMinMax[0]);

					ptMinMax = Line(ptOrgSym , vySym ).orderPoints(ptMinMax);
					dYBounds[j] = dScale *  vySym .dotProduct(ptMinMax[ptMinMax.length()-1] - ptMinMax[0]);
				}// endif cat
			}// end if token
			else if (sToken != "")// token not found
			{
				reportMessage("\n*********\n" + scriptName() + " " + T("|Element|") + " " + el.number() + " " + T("|Installation|") + " " + j);
				reportMessage("\n" + sToken + ": " + T("|Symbol not found in:|") + _kPathHsbCompany  + "\\hsbSymbolRecords.xml");
				reportMessage("\n" + T("|Alignment of symbols might be incorrect.|") + "\n*********");
			}
			
		  }// next j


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
		_PtG[i].setZ(ptOrg.Z() + dAllHeight[i] + dHeightOffset);
		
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
				while (nCnt< 20 && ppTry.area() > U(10))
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
			dp.draw(sTxt , ptTxt, vxE, -vzE, 1,0);//ptTxt.vis(1);				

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
			ptToolRef.transformBy(vy * (dAllHeight[i] + dHeightOffset));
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
			ptElemTool.transformBy(vzTool * (vzTool.dotProduct(el.zone(nMyZn).ptOrg()- ptElemTool)+el.zone(nMyZn).dH()));ptElemTool.vis(3);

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
			ptElemTool.vis(3);

		// 5 possible installtions per height
			for (int j = 0; j < nQtyInst; j++)
			{
				// collect all installation points
				ptInstCollection.append(ptElemTool);
				if (i==0) ptArTool.append(ptElemTool);
				if (sWPTool == sArWPTool[0]){
					PLine plCirc(vzE);
					plCirc.createCircle(ptElemTool , -vzTool , 	dDiam/2);		
					ElemMill elMill(nMyZn ,plCirc,dDepthInst,  0, _kLeft,_kTurnWithCourse,_kNoOverShoot);
					el.addTool(elMill);
				}
				else{
					ElemDrill elDrill(nMyZn,ptElemTool ,-vzTool, dDepthInst,dDiam,0);
					el.addTool(elDrill);			
				}
				ptElemTool.transformBy(vxTool* dInstOffset);
				//
			}// next j	
			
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
					el.addTool(elMill);
				}
				else{
					ElemDrill elDrill(nMyZn,ptElemToolAnt,-vzTool, dDepthInst,dDiam,0);
					el.addTool(elDrill);			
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
				el.addTool(elNN);
			}
// END TOOLING___________________________________________________________________________________________END TOOLING_________
		}// endif sInstall != ""					
	}// next i
	
// START INSTANCE TOOLING________________________________________________________________________________START INSTANCE TOOLING

	// order all installation points vertical
	ptInstCollection = Line(_Pt0, vy).orderPoints(ptInstCollection);
	// build NN and beamcut
	PLine plTube(vzE),plTubeAnt(vzE);

	ptTubeBox[0] = ptRef - vxE * 0.5 * dMillWidth - vy * U(10000) ;
	ptTubeBox[1] = ptRef + vxE * 0.5 * dMillWidth + vy * U(10000);
	plTube.createRectangle(LineSeg(ptTubeBox[0],ptTubeBox[1]), vxE, vy);
	

	// optional antenna data
	int bAnt = false;
	BeamCut bcAnt[0];
	if (nAllAlign[0] < 3 && sInstallAnt != "")
	{		
		bAnt = true;// flag for later use		
		if(bAnt)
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

	// collect beams and add tools if zone 0 selected
	if (nZnMill == 0)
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
				el.addTool(elNNTube);
			}
			if (ppEnvAnt.area() > U(10))
			{
				ElemNoNail elNNTubeAnt(nZn,plEnvAnt);
				el.addTool(elNNTubeAnt);
			}			
		}
		else
			break;
	}

			ptTubeBoxAnt[0].vis(1);
			ptTubeBoxAnt[1].vis(2);
			
			
			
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
				ElemMill elRailMill(abs(nZnMill) * nSide ,plRailMill,dMillDepth,  0, _kLeft,_kTurnWithCourse,_kNoOverShoot);	
				el.addTool(elRailMill);	
			}
		}
	}

	


// END INSTANCE TOOLING__________________________________________________________________________________END INSTANCE TOOLING
	
	//ppProtected.vis(2);
	
	
	


#End
#BeginThumbnail
M_]C_X``02D9)1@`!``$`8`!@``#__@`?3$5!1"!496-H;F]L;V=I97,@26YC
M+B!6,2XP,0#_VP"$`#LH+#0L)3LT,#1"/SM&691@65%16;:"B6N4U[WBW]2]
MT,SN____[OS__\S0____________YO____________\!/T)"64Y9KF!@KO_U
MT/7_________________________________________________________
M___________$`:(```$%`0$!`0$!```````````!`@,$!08'"`D*"P$``P$!
M`0$!`0$!`0````````$"`P0%!@<("0H+$``"`0,#`@0#!04$!````7T!`@,`
M!!$%$B$Q008346$'(G$4,H&1H0@C0K'!%5+1\"0S8G*""0H6%Q@9&B4F)R@I
M*C0U-C<X.3I#1$5&1TA)2E-455976%E:8V1E9F=H:6IS='5V=WAY>H.$A8:'
MB(F*DI.4E9:7F)F:HJ.DI::GJ*FJLK.TM;:WN+FZPL/$Q<;'R,G*TM/4U=;7
MV-G:X>+CY.7FY^CIZO'R\_3U]O?X^?H1``(!`@0$`P0'!00$``$"=P`!`@,1
M!`4A,08205$'87$3(C*!"!1"D:&QP0DC,U+P%6)RT0H6)#3A)?$7&!D:)B<H
M*2HU-C<X.3I#1$5&1TA)2E-455976%E:8V1E9F=H:6IS='5V=WAY>H*#A(6&
MAXB)BI*3E)66EYB9FJ*CI*6FIZBIJK*SM+6VM[BYNL+#Q,7&Q\C)RM+3U-76
MU]C9VN+CY.7FY^CIZO+S]/7V]_CY^O_``!$(`4$!70,!$0`"$0$#$0'_V@`,
M`P$``A$#$0`_`-&@`H`;(XC0L>@H!NQ!:7!E+*W4<BDG<F+N6:904`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`5[FX\IT4?4_2DW8ENQ7NYQ*0J'Y14MDR=RN
MC%&#+U%(2T+LEX`R;>G\7%5S%\Q:!!`(Z&J*%H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`2@`H`*`$)H`,_6@!"<#B@!?SH`*`#)H`3)H`4$T`(&SZT`&:`#/UH
M`-U`"`F@!<F@!<\4`&>*`%H`6@`H`*`"@`H`1CM4D`G'84`9+%GD.<EB:S,M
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
H!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`'__V0``
`


#End
