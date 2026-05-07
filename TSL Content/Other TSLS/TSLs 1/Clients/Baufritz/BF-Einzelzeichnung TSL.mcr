#Version 7
#BeginDescription
erzeugt Einzelzeichnungen von ausgewählten Tsl's
Version 1.2   30.11.2006   th@hsbCAD.de
   - Maßketten fest implementiert
   - benötigt das Tsl 'hsbTslDim' nicht mehr in der Zeichnung

   - gleiche Bohrungen der jeweiligen Ansicht werden nur einmal beschriftet
   - Ansichtsabstand skalierbar
   - Bemassungen dynamisch zu verbundenen Objekten
   - bei einer großen Anzahl an Einzelzeichnungen empfiehlt es sich u.U. 
     die Einzelzeichnungen zu frieren, um die LAdezeiten zu verkürzen
Version 1.1   29.11.2006   th@hsbCAD.de
   - Bohrungen werden beschriftet und vermaßt
Version 1.0   29.11.2006   th@hsbCAD.de
   - Systemvorraussetzungen:
       * ADT 7 oder AutoCAD2007
      * benötigt das Tsl 'hsbTslDim' in der Zeichnung
      * benötigt <hsbCAD>\Custom\BaufritzDLL.dll

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
// // ########################################################################
// Script			:  BF-Einzelzeichnung TSL
// Description	:  creates shodrawings of certain BF-Tsl's
// Author		: th@hsbCAD.de
// Date			: 24.11.2006
// 
// requires BaufritzDLL.dll in <hsbCAD>\custom folder
// requires hsbTslDim.mcr in the current drawing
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
	PropDouble dXDim(0, U(400), T("|X-Offset between dimlines|"));
	PropDouble dYDim(1, U(400), T("|Y-Offset between dimlines|"));	
	PropInt nColor (0,171,T("Color"));	
	PropInt nColorHidden (1,252,T("|Color hidden Lines|"));	
	PropInt nColorDim (2,6,T("|Color Dimlines|"));	
	PropString sDimStyle(0,"HSB-Nummerierung",T("Dimstyle"));//_DimStyles
	PropString sShowGuideLines(1,sArNY ,T("Show guidelines"));	
	sShowGuideLines.setDescription("Zeigt Hilfslinien zu den referenzierten Bauteilen an");

// Display
	Display dp(nColor), dpHidden(nColorHidden), dpDim(nColorDim);
	dp.dimStyle(sDimStyle);
	dpDim.dimStyle(sDimStyle);
	dp.addViewDirection(_ZW);
	dpHidden.addViewDirection(_ZW);
	dpDim.addViewDirection(_ZW);
	double dTxtH = dpDim.textHeightForStyle("8", sDimStyle);
	double dDimFactor = 4.6;
	double dFrameOffset = U(170);		
	
// on insert
	if (_bOnInsert)
	{
		String sAssemblyPath = _kPathHsbInstall + "\\custom\\baufritzdll.dll";
  		String sClass = "BaufritzDLL.hsbBFShopdrawingCL";
  		String sFunction = "selectTslFromList";

	// TSL selection
		TslInst tslAr[0];
		int nInvalidTslInSet;
		PrEntity ssTsl(T("Select tsl's"), TslInst());
		if (ssTsl.go())
		{
			Entity ents[0];
    		ents = ssTsl.set();
			for (int i = 0; i < ents.length(); i++){
				TslInst tsl;
				tsl = (TslInst)ents[i];
				Map mapTsl = tsl.map();
				if (mapTsl.hasMap("TslShop"))
				{
					if (tsl.posnum() > -1)
						tslAr.append(tsl);
					else
						nInvalidTslInSet++;
				}
			}//next i
		}	// end if go
		
		if (nInvalidTslInSet > 0)
		{
			reportNotice("\n*****************************************************************\n" + 
				scriptName() + ": " + T("Incorrect user input.") + "\n" + 
				nInvalidTslInSet + " " + "Tsl's waren nicht nummeriert" + "\n" + 			
				T("Für die Einzelteilzeichnungen müssen alle Tsl's nummeriert sein") + "\n" + 
				"*****************************************************************");
		}
			
	// sort by number
		for (int i = 0; i < tslAr.length(); i++)
		{
			for (int j = 0; j < tslAr.length()-1; j++)
			{
				if (tslAr[j].posnum()>tslAr[j+1].posnum())
				{
					TslInst tslTmp = tslAr[j];
					tslAr[j]= tslAr[j+1];
					tslAr[j+1]= tslTmp ;			
				}
			}		
		}		

	// sort by name
		for (int i = 0; i < tslAr.length(); i++)
		{
			for (int j = 0; j < tslAr.length()-1; j++)
			{
				if (tslAr[j].scriptName()>tslAr[j+1].scriptName())
				{
					TslInst tslTmp = tslAr[j];
					tslAr[j]= tslAr[j+1];
					tslAr[j+1]= tslTmp ;			
				}
			}		
		}	
	// get map data
		Map mapShop;
				
	// compose arguments for .Net call 		
  		String strInAr[0];
		int nQtyIn = 1;
		// append a dummy tsl to the array
		tslAr.append(TslInst());//tslAr[tslAr.length()-1]
		for (int i = 0; i < tslAr.length()-1; i++)
		{
			if (tslAr[i].posnum() != tslAr[i+1].posnum())
			{
				mapShop = tslAr[i].map().getMap("TslShop");
				// build extra information string
				String sInfo = mapShop.getString("desc0");
				String sInfo2 = mapShop.getString("desc1");
				if  (sInfo2!= "")
					sInfo = sInfo + "   " + sInfo2;	
				strInAr.append(tslAr[i].posnum() + "|" + tslAr[i].scriptName() + " " + sInfo + " (" + nQtyIn + ")");
				nQtyIn = 1;
			}
			else
				nQtyIn ++;	
		}// next i

	// store all indices of identical tsl's
		String sIndexList[strInAr.length()];
		int nCnt = 0;
		for (int i = 0; i < tslAr.length()-1; i++)
		{
			sIndexList[nCnt] = sIndexList[nCnt] + i + "|";
			if (tslAr[i].posnum() != tslAr[i+1].posnum())
				nCnt++;		
		}// next i
		
	// call .Net		
		String strOutAr[] = callDotNetFunction1(sAssemblyPath , sClass , sFunction , strInAr);
		if (strOutAr.length()<1)
		{
			eraseInstance();
			return;
		}	
		
	// get location from user
	  	Point3d ptIns = getPoint(); // be sure to request some input if you do not call eraseInstance
	
	// declare TSL Props
		TslInst tsl;
		Vector3d vUcsX = _XU;
		Vector3d vUcsY = _YU;
		Beam lstBeams[0];
		Entity lstEnts[0];
		Point3d lstPoints[1];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
		
		lstPropDouble.append(dXDim);
		lstPropDouble.append(dYDim);		
		
		lstPropInt.append(nColor );	
		lstPropInt.append(nColorHidden );	
		lstPropInt.append(nColorDim );
		
		lstPropString	.append(sDimStyle);	
		lstPropString	.append(sShowGuideLines);						
			
	// create individual tsl's for selected types	
		for (int i = 0; i < strOutAr.length(); i++)
		{		
			if(strOutAr[i] == "True")
			{
				// add the tsl entities based on the index list
				String sList = sIndexList[i];
				int nFound = sList.find("|",0);
				while (nFound >-1)
				{
					int n = sList.mid(0,nFound).atoi();
					lstEnts.append(tslAr[n]);
					sList.delete(0,nFound+1);
					nFound = sList.find("|",0);
				}

				lstPoints[0] = ptIns;
			
				// create new instance	
				tsl.dbCreate(scriptName(), vUcsX,vUcsY,lstBeams, lstEnts, lstPoints, 
					lstPropInt, lstPropDouble, lstPropString); 	
				
				// cast the first entry back to tsl to calculate the offset to next shopdrawing
				if (lstEnts.length() > 0)
				{
					TslInst tslBd = (TslInst)lstEnts[0];
					Map mapTslBd = tslBd.map().getMap("TslShop");
					Body bdTsl = tslBd.realBody();
					double dX, dY, dZ, dTxt;
					dX = bdTsl.lengthInDirection(mapTslBd .getVector3d("vx"));
					dY = bdTsl.lengthInDirection(mapTslBd .getVector3d("vy"));
					dZ = bdTsl.lengthInDirection(mapTslBd .getVector3d("vz"));					
					// text
					String sTxt[0], sTmp;
					sTxt.append("Pos. " + tslBd.posnum());
					sTxt.append(tslBd.scriptName());
					sTmp = mapTslBd .getString("desc0");
					if (sTmp != "")	sTxt.append(sTmp);
					sTmp = mapTslBd .getString("desc1");
					if (sTmp != "")	sTxt.append(sTmp);
					sTxt.append(T("Stück"));
					dTxt = dTxtH * sTxt.length() * 1.7;
					ptIns.transformBy(_YW * (dY + dZ + dTxt + 3 * dDimFactor * dTxtH + 2 * dYDim));
				}
				lstEnts.setLength(0);	
			}		
		}// next i
		
  	eraseInstance();
  	return;
	}	
//end on insert________________________________________________________________________________



// check the linked entity
	if (_Entity.length() < 1)
	{
  		eraseInstance();
  		return;			
	}

// qty and posnum
	int nQty;	
	int nMyPosNum = -1;
		
// cast to tsl
	Entity ents[0];
	ents = _Entity;
	TslInst tslAr[0];
	for (int i = 0; i < ents.length() ; i++)
	{
		if (ents[i].bIsKindOf(TslInst()))
		{
			TslInst tslTmp = (TslInst)ents[i];
			// set the first valid posnum as standard
			if (nMyPosNum < 0)
				nMyPosNum = tslTmp.posnum();
			// double check the posnum - i.e. if the linked entity has changed
			if (nMyPosNum == tslTmp.posnum())
			{
				tslAr.append(tslTmp);
				// dependencies
				setDependencyOnEntity(ents[i]);
				nQty++;
			}
		}
	}
	if (tslAr.length() < 1)
	{
		reportNotice("\n*****************************************************************\n" + 
		scriptName() + ": " + T("Properties of the linked metalpart(s) have changed.") + "\n" + 
		T("No valid and numbered metalpart could be found.") + "\n" + 
		T("Tool will be deleted") + "\n" +
		"*****************************************************************");
		eraseInstance();
		return;		
	}

// ints
	int nShowGuideLines = sArNY.find(sShowGuideLines);

// get data from  shopMap
	Map mapShop;
	mapShop = tslAr[0].map().getMap("TslShop");	
	Vector3d vxModel, vyModel, vzModel;
	vxModel = mapShop.getVector3d("vx");
	vyModel = mapShop.getVector3d("vy");
	vzModel = mapShop.getVector3d("vz");
	Point3d ptOrgModel = mapShop.getPoint3d("ptOrg");
	vxModel.normalize();vyModel.normalize();vzModel.normalize();
	vxModel.vis(ptOrgModel,1);
	vyModel.vis(ptOrgModel,3);	
	vzModel.vis(ptOrgModel,150);	
	
// get and transform the realBody
	Body bd = tslAr[0].realBody();
	CoordSys cs;
	cs.setToAlignCoordSys( ptOrgModel ,vxModel ,vyModel ,vzModel ,_Pt0, _XW, _YW,_ZW);
	bd.transformBy(cs);
	
// references
	Point3d ptRefFront, ptRefSide, ptRefTop, ptRefTxt; 

// Boundaries	
	double dX, dY, dZ;
	dX = bd.lengthInDirection(_XW);
	dY = bd.lengthInDirection(_YW);
	dZ = bd.lengthInDirection(_ZW);


	PlaneProfile ppBounds[3], ppProtected;
	double dXBound[4], dYBound[4];	

	//Side
	ppBounds[0] = bd.shadowProfile(Plane(_Pt0, _XW));
	dXBound[0] = dZ;
	dYBound[0] = dY;

	//Front
	ppBounds[1] = bd.shadowProfile(Plane(_Pt0, _YW));
	dXBound[1] = dX;
	dYBound[1] = dZ;

	// Top
	ppBounds[2] = bd.shadowProfile(Plane(_Pt0, _ZW));
	dXBound[2] = dX;
	dYBound[2] = dY;

	// text
	String sTxt[0], sTmp;
	sTxt.append("Pos. " + tslAr[0].posnum());
	sTxt.append(tslAr[0].scriptName());
	sTmp = mapShop.getString("desc0");
	if (sTmp != "")	sTxt.append(sTmp);
	sTmp = mapShop.getString("desc1");
	if (sTmp != "")	sTxt.append(sTmp);
	sTxt.append(nQty + " " + T("Stück"));
	for (int i = 0; i < sTxt.length() ; i++)	
	{		
		double dTxtL = dpDim.textLengthForStyle(sTxt[i], sDimStyle)*1.2;
		if (dXBound[3] < dTxtL )		
			dXBound[3] = dTxtL;
	}
	dYBound[3] = dTxtH * sTxt.length() * 1.7;	



// START LAYOUT____________________________________________________________________________________________________________Layout___________
	double dXOffset = dXBound[3];
	double dYOffset = dYBound[3];
	// if side view extends over the text
	if (dXBound[3]<dXBound[0] + 2 * dDimFactor * dTxtH)
		dXOffset = dXBound[0]+ 2 * dDimFactor * dTxtH;
	if (dYBound[3]<dYBound[1])
		dYOffset = dYBound[1];

	CoordSys csAlign;
	CoordSys csView;
	CoordSys csDim;
	
// vis the drawing areas
	PLine plBox(_ZW);
	Point3d ptRefBox = _Pt0;
	int nBox;
	//Text
	nBox = 3;
	plBox.createRectangle(LineSeg (ptRefBox  , ptRefBox  + _XW  * dXBound[nBox] +_YW * dYBound[nBox]), _XW, _YW);
	plBox.vis(nBox );
	plBox.coordSys().ptOrg().vis(nBox );
	double dYY = dYDim;
	if (dYBound[nBox] > dYDim && dYBound[1] + dYDim<dYBound[nBox])
		dYY = dYBound[nBox];
		

	ptRefBox.transformBy(_XW  * (dXBound[nBox] + 0.25 * dXDim) + _YW * dYY);
	Point3d ptTest = _Pt0 + _XW *(dXBound[3] - 0.75 * dXDim - dXBound[0] - dXDim);	
	if (_XW.dotProduct(ptTest - _Pt0)<0)
		ptRefBox.transformBy(_XW * abs(_XW.dotProduct(ptTest - _Pt0)));
	ppProtected = PlaneProfile(plBox);
	
	
//FRONT VIEW____________________________________________________________________________________________________________front view
	nBox = 1;
	plBox.createRectangle(LineSeg (ptRefBox, ptRefBox  + _XW  * dXBound[nBox] +_YW * dYBound[nBox]), _XW, _YW);
	plBox.vis(nBox );
	
	plBox.coordSys().ptOrg().vis(nBox );
	ptRefFront = plBox.coordSys().ptOrg() + _XW  * 0.5 * dXBound[nBox] +_YW * dYBound[nBox];
	ptRefFront.vis(2);
	ppProtected.unionWith(PlaneProfile(plBox));
	//drawing
	csView = CoordSys (_Pt0, _XW, _ZW,-_YW);
	csAlign.setToAlignCoordSys(_Pt0, _XW, _ZW, -_YW, ptRefFront, _XW, _YW, _ZW);
	LineSeg lsFront[] = bd.hideDisplay(csView, FALSE, FALSE,TRUE);	
	LineSeg lsFrontHidden[] = bd.hideDisplay(csView, TRUE, TRUE,FALSE);	
	for (int i = 0; i <lsFront.length() ; i++)
		lsFront[i].transformBy(csAlign);	
	lsFront = Plane(_Pt0, _ZW).projectLineSegs(lsFront);	

	for (int i = 0; i <lsFrontHidden.length() ; i++)
		lsFrontHidden[i].transformBy(csAlign);
	lsFrontHidden= Plane(_Pt0, _ZW).projectLineSegs(lsFrontHidden);	
	
	dp.draw(lsFront);
	dpHidden.draw(lsFrontHidden);	
	
	// dimension
	csDim.setToAlignCoordSys(mapShop.getPoint3d("ptOrg"), vxModel,vzModel,vyModel, _Pt0, _XW, _YW,_ZW);
	Point3d ptDimFront[0],ptDimFrontDrill[0];
	ptDimFront = mapShop.getPoint3dArray("ptFront");
	for (int i = 0; i <ptDimFront.length() ; i++)	
	{
		ptDimFront [i].transformBy(cs);
		ptDimFront [i].transformBy(csAlign);
		ptDimFront [i].vis(4);
	}	
	

	
// start dim holes________________________________________________dim holes front___________________________________________START
	if (mapShop.hasMap("drill0"))
	{
		int nView = 1;//front view
		//filter holes
		ppBounds[nView].transformBy(csAlign);
		
		// append extremes to the drill dim
		LineSeg lsBound = ppBounds[nView].extentInDir(_XW);
		ptDimFrontDrill.append(lsBound.ptStart());
		ptDimFrontDrill.append(lsBound.ptEnd());		
			
		ppProtected.unionWith(ppBounds[nView]);
		PLine plAllRings[] = ppBounds[nView ].allRings();
		int nIsOp[] = ppBounds[nView ].ringIsOpening();
		// loop all rings
		double dStandardDiam;
		for (int i = 0; i <plAllRings.length() ; i++)
		{
			if (nIsOp[i])
			{
				// loop all drills from map
				
				for (int d = 0; d < mapShop.length() ; d++)
				{
					if (mapShop.hasMap("drill"+d))
					{	
						PlaneProfile ppOp(plAllRings[i]);
						// get and transform the drill points
						Point3d ptStart = mapShop.getMap("drill"+d).getPoint3d("ptStart");	
						Point3d ptEnd = mapShop.getMap("drill"+d).getPoint3d("ptEnd");
						ptStart.transformBy(cs);ptStart.transformBy(csAlign);
						ptEnd.transformBy(cs);ptEnd.transformBy(csAlign);
						double dDrillDiam = mapShop.getMap("drill"+d).getDouble("dDiamDrills");
						
						if (plAllRings[i].coordSys().vecZ().isParallelTo(Vector3d(ptEnd-ptStart)) &&
							ppOp.pointInProfile(ptStart) == _kPointInProfile)
							{// finally found
								ptDimFrontDrill.append(ptStart);
								if(	dDrillDiam != dStandardDiam)
								{
								// remind the last diam
									dStandardDiam = dDrillDiam;
									ptStart.vis(d);
									String sDiam;
									sDiam.formatUnit(dDrillDiam,sDimStyle);
									sDiam = "Ø" + sDiam;
									double dTxtL = dp.textLengthForStyle(sDiam , sDimStyle);
									// create guideline
									if (dTxtL > dDrillDiam)
									{
										Point3d ptGuide = ptStart + (_XW+_YW) * (0.5 * (dYBound[nView]+dTxtH));
										PLine plBox;
										double dBoxLength, dBoxHeight;
										dBoxLength = dpDim.textLengthForStyle(sDiam,sDimStyle) * 1.2;
										dBoxHeight= dpDim.textHeightForStyle(sDiam,sDimStyle) * 1.1;
										plBox.createRectangle(LineSeg (ptGuide  - (_XW * 0.1 * dBoxLength + _YW * 0.5 * dBoxHeight), ptGuide  + (_XW  * (dTxtH+dBoxLength/1.2*1.1) +_YW * 0.5 * dBoxHeight)), _XW, _YW);	

										//Try
										PlaneProfile ppTry = ppProtected;
										int nCnt;
										ppTry.intersectWith(PlaneProfile(plBox));
										while (nCnt< 10 && ppTry.area() > U(10))
										{
											ppTry.vis(nCnt);
											plBox.transformBy(_YW * 0.6 * dTxtH);
											ptGuide.transformBy(_YW * 0.6 * dTxtH);
											nCnt++;
											ppTry = ppProtected;
											ppTry.intersectWith(PlaneProfile(plBox));
										}
										ptGuide.vis(1);
										dpDim.draw(PLine(ptStart,ptGuide,ptGuide + _XW * dTxtH));	
										dpDim.draw(sDiam , ptGuide+ _XW * dTxtH , _XW, _YW, 1.1,0);
										ppProtected.unionWith(PlaneProfile(plBox));
										break;
									}
									else
										dpDim.draw(sDiam , ptStart, _XW, _YW, 0,0);
								}//endif(	dDrillDiam != dStandardDiam)									
							}
					}
				}// next d	
			}// endif is op			
		}// next i
		ppBounds[nView].vis(3);	
	}	
// end dim holes________________________________________________dim holes front___________________________________________END	

	ppProtected.vis(1);
	LineSeg lsProtect;
	lsProtect = ppProtected.extentInDir(_YW);
	lsProtect.vis(1);

// dimension of drills in front view
	Point3d ptDrLoc0 = ptRefBox - _XW *  0.25 * dXDim - _YW * 0.375 * dYDim;
	ptDrLoc0.vis(1);
	Point3d ptDrLoc1 = ptRefBox + _XW * (dXBound[nBox] + 0.5 * dXDim) +
									  _YW * (abs(_YW.dotProduct(lsProtect.ptEnd()-ptRefBox)) + 0.1 * dYDim);
	ptDrLoc1.vis(1);
	ptRefBox.transformBy(_YW * (abs(_YW.dotProduct(lsProtect.ptEnd()-ptRefBox)) + 1.25 * dYDim));
	

DimLine dl;
Dim dim;
if (ptDimFront.length()>1){
dl = DimLine (ptDrLoc0, _XW, _YW);	
dim= Dim(dl,  ptDimFront, "<>",  "<>",_kDimPar,_kDimPar);
dpDim.draw(dim);	

dl = DimLine (ptDrLoc0, _YW, -_XW);	
dim= Dim(dl,  ptDimFront, "<>",  "<>",_kDimPar,_kDimNone);
dpDim.draw(dim);
}

if(ptDimFrontDrill.length()>1){
dl = DimLine(ptDrLoc1, _XW, _YW);	
dim = Dim (dl,  ptDimFrontDrill, "<>",  "<>",_kDimPar,_kDimNone);
dpDim.draw(dim);

dl = DimLine (ptDrLoc1, _YW, -_XW);		
dim= Dim(dl,  ptDimFrontDrill, "<>",  "<>",_kDimPar,_kDimPar);
dpDim.draw(dim);
}





//TOP VIEW____________________________________________________________________________________________________________top view
	nBox = 2;
	plBox.createRectangle(LineSeg (ptRefBox, ptRefBox  + _XW  * dXBound[nBox] +_YW * dYBound[nBox]), _XW, _YW);
	plBox.vis(nBox );
	plBox.coordSys().ptOrg().vis(nBox );
	ptRefTop = plBox.coordSys().ptOrg() + _XW  * 0.5 * dXBound[nBox] +_YW * 0.5 * dYBound[nBox];
	ptRefTop.vis(2);
	ppProtected.unionWith(PlaneProfile(plBox));
	ppProtected.vis(2);

	csView = CoordSys (_Pt0, _XW, _YW,_ZW);
	csAlign.setToTranslation(ptRefTop - _Pt0);	
	LineSeg lsTop[] = bd.hideDisplay(csView, FALSE, FALSE,TRUE);
	LineSeg lsTopHidden[] = bd.hideDisplay(csView, TRUE, TRUE,FALSE);	
	for (int i = 0; i <lsTop.length() ; i++)
		lsTop[i].transformBy(csAlign);		
	lsTop = Plane(_Pt0, _ZW).projectLineSegs(lsTop);
	for (int i = 0; i <lsTopHidden.length() ; i++)
		lsTopHidden[i].transformBy(csAlign);			
	lsTopHidden= Plane(_Pt0, _ZW).projectLineSegs(lsTopHidden);
	dp.draw(lsTop);
	dpHidden.draw(lsTopHidden);

	// dimension
	csDim.setToAlignCoordSys(mapShop.getPoint3d("ptOrg"), vxModel,vyModel,vzModel, _Pt0, _XW, _YW,_ZW);
	Point3d ptDimTop[0], ptDimTopDrill[0];
	ptDimTop= mapShop.getPoint3dArray("ptTop");
	for (int i = 0; i <ptDimTop.length() ; i++)	
	{
		ptDimTop[i].transformBy(cs);
		ptDimTop[i].transformBy(csAlign);
		ptDimTop[i].vis(i);
	}	

	
// start dim holes________________________________________________dim holes top___________________________________________START
	if (mapShop.hasMap("drill0"))
	{
		int nView = 2;//front view
		//filter holes
		ppBounds[nView].transformBy(csAlign);
		
		// append extremes to the drill dim
		LineSeg lsBound = ppBounds[nView].extentInDir(_XW);
		ptDimTopDrill.append(lsBound.ptStart());
		ptDimTopDrill.append(lsBound.ptEnd());		
			
		ppProtected.unionWith(ppBounds[nView]);
		PLine plAllRings[] = ppBounds[nView ].allRings();
		int nIsOp[] = ppBounds[nView ].ringIsOpening();
		// loop all rings
		double dStandardDiam;
		for (int i = 0; i <plAllRings.length() ; i++)
		{
			if (nIsOp[i])
			{
				// loop all drills from map
				
				for (int d = 0; d < mapShop.length() ; d++)
				{
					if (mapShop.hasMap("drill"+d))
					{	
						PlaneProfile ppOp(plAllRings[i]);
						// get and transform the drill points
						Point3d ptStart = mapShop.getMap("drill"+d).getPoint3d("ptStart");	
						Point3d ptEnd = mapShop.getMap("drill"+d).getPoint3d("ptEnd");
						ptStart.transformBy(cs);ptStart.transformBy(csAlign);
						ptEnd.transformBy(cs);ptEnd.transformBy(csAlign);
						double dDrillDiam = mapShop.getMap("drill"+d).getDouble("dDiamDrills");
						
						if (plAllRings[i].coordSys().vecZ().isParallelTo(Vector3d(ptEnd-ptStart)) &&
							ppOp.pointInProfile(ptStart) == _kPointInProfile)
							{// finally found
								ptDimTopDrill.append(ptStart);
								if(	dDrillDiam != dStandardDiam)
								{
								// remind the last diam
									dStandardDiam = dDrillDiam;
									ptStart.vis(d);
									String sDiam;
									sDiam.formatUnit(dDrillDiam,sDimStyle);
									sDiam = "Ø" + sDiam;
									double dTxtL = dp.textLengthForStyle(sDiam , sDimStyle);
									// create guideline
									if (dTxtL > dDrillDiam)
									{
										Point3d ptGuide = ptStart + (_XW+_YW) * (0.5 * (dYBound[nView]+dTxtH));
										PLine plBox;
										double dBoxLength, dBoxHeight;
										dBoxLength = dpDim.textLengthForStyle(sDiam,sDimStyle) * 1.2;
										dBoxHeight= dpDim.textHeightForStyle(sDiam,sDimStyle) * 1.1;
										plBox.createRectangle(LineSeg (ptGuide  - (_XW * 0.1 * dBoxLength + _YW * 0.5 * dBoxHeight), ptGuide  + (_XW  * (dTxtH+dBoxLength/1.2*1.1) +_YW * 0.5 * dBoxHeight)), _XW, _YW);	

										//Try
										PlaneProfile ppTry = ppProtected;
										int nCnt;
										ppTry.intersectWith(PlaneProfile(plBox));
										while (nCnt< 10 && ppTry.area() > U(10))
										{
											ppTry.vis(nCnt);
											plBox.transformBy(_YW * 0.6 * dTxtH);
											ptGuide.transformBy(_YW * 0.6 * dTxtH);
											nCnt++;
											ppTry = ppProtected;
											ppTry.intersectWith(PlaneProfile(plBox));
										}
										ptGuide.vis(1);
										dpDim.draw(PLine(ptStart,ptGuide,ptGuide + _XW * dTxtH));	
										dpDim.draw(sDiam , ptGuide+ _XW * dTxtH , _XW, _YW, 1.1,0);
										ppProtected.unionWith(PlaneProfile(plBox));
										break;
									}
									else
										dpDim.draw(sDiam , ptStart, _XW, _YW, 0,0);
								}//endif(	dDrillDiam != dStandardDiam)									
							}
					}
				}// next d	
			}// endif is op			
		}// next i
		ppBounds[nView].vis(3);	
	}
// end dim holes________________________________________________dim holes top___________________________________________END	
	ppProtected.vis(2);
	lsProtect = ppProtected.extentInDir(_YW);
	lsProtect.vis(2);

// dimension of drills in top view
	ptDrLoc0 = ptRefBox - _XW *  0.25 * dXDim - _YW * 0.25 * dYDim;
	ptDrLoc0.vis(2);
	ptDrLoc1 = ptRefBox + _XW * (dXBound[nBox] + 0.5 * dXDim) +
									  _YW * (abs(_YW.dotProduct(lsProtect.ptEnd()-ptRefBox)) + 0.1 * dYDim);
	ptDrLoc1.vis(2);
	
if (ptDimTop.length()>1){
dl = DimLine (ptDrLoc0, _XW, _YW);	
dim= Dim(dl,  ptDimTop, "<>",  "<>",_kDimPar,_kDimPar);
dpDim.draw(dim);	

dl = DimLine (ptDrLoc0, _YW, -_XW);	
dim= Dim(dl,  ptDimTop, "<>",  "<>",_kDimPar,_kDimNone);
dpDim.draw(dim);
}

if(ptDimFrontDrill.length()>1){
dl = DimLine(ptDrLoc1, _XW, _YW);	
dim = Dim (dl,  ptDimTopDrill, "<>",  "<>",_kDimPar,_kDimNone);
dpDim.draw(dim);

dl = DimLine (ptDrLoc1, _YW, -_XW);		
dim= Dim(dl,  ptDimTopDrill, "<>",  "<>",_kDimPar,_kDimPar);
dpDim.draw(dim);
}	



//SIDE VIEW____________________________________________________________________________________________________________SIDE view
	
	//side
	nBox = 0;
	ptRefBox.transformBy(-_XW *(dXBound[nBox] + dXDim));	
	plBox.createRectangle(LineSeg (ptRefBox, ptRefBox  + _XW  * dXBound[nBox] +_YW * dYBound[nBox]), _XW, _YW);
	plBox.vis(nBox );
	plBox.coordSys().ptOrg().vis(nBox );
	ptRefSide = plBox.coordSys().ptOrg() + _XW  * dXBound[nBox] + _YW * 0.5 * dYBound[nBox];
	ptRefSide.vis(1);
		

	csView = CoordSys (_Pt0, _YW, _ZW,_XW);
	csAlign.setToAlignCoordSys(_Pt0, _YW, _ZW,_XW, ptRefSide, _YW, _XW, _ZW);
	LineSeg lsSide[] = bd.hideDisplay(csView, FALSE, FALSE,TRUE);
	LineSeg lsSideHidden[] = bd.hideDisplay(csView, TRUE, TRUE,FALSE);	
	for (int i = 0; i <lsSide.length() ; i++)
		lsSide[i].transformBy(csAlign);
	lsSide= Plane(_Pt0, _ZW).projectLineSegs(lsSide);	

	for (int i = 0; i <lsSideHidden.length() ; i++)
		lsSideHidden[i].transformBy(csAlign);
	lsSideHidden= Plane(_Pt0, _ZW).projectLineSegs(lsSideHidden);
		
	dp.draw(lsSide);
	dpHidden.draw(lsSideHidden);

	// dimension
	csDim.setToAlignCoordSys(mapShop.getPoint3d("ptOrg"), vyModel,vzModel,vxModel, _Pt0, _XW, _YW,_ZW);
	Point3d ptDimSide[0], ptDimSideDrill[0];
	ptDimSide = mapShop.getPoint3dArray("ptSide");
	for (int i = 0; i <ptDimSide .length() ; i++)	
	{
		ptDimSide[i].transformBy(cs);
		ptDimSide[i].transformBy(csAlign);
		ptDimSide[i].vis(i);
	}	
	
// start dim holes________________________________________________dim holes side___________________________________________START
	if (mapShop.hasMap("drill0"))
	{
		int nView = 0;//front view
		//filter holes
		ppBounds[nView].transformBy(csAlign);
		
		// append extremes to the drill dim
		LineSeg lsBound = ppBounds[nView].extentInDir(_XW);
		ptDimTopDrill.append(lsBound.ptStart());
		ptDimTopDrill.append(lsBound.ptEnd());		
			
		ppProtected.unionWith(ppBounds[nView]);
		PLine plAllRings[] = ppBounds[nView ].allRings();
		int nIsOp[] = ppBounds[nView ].ringIsOpening();
		// loop all rings
		double dStandardDiam;
		for (int i = 0; i <plAllRings.length() ; i++)
		{
			if (nIsOp[i])
			{
				// loop all drills from map
				
				for (int d = 0; d < mapShop.length() ; d++)
				{
					if (mapShop.hasMap("drill"+d))
					{	
						PlaneProfile ppOp(plAllRings[i]);
						// get and transform the drill points
						Point3d ptStart = mapShop.getMap("drill"+d).getPoint3d("ptStart");	
						Point3d ptEnd = mapShop.getMap("drill"+d).getPoint3d("ptEnd");
						ptStart.transformBy(cs);ptStart.transformBy(csAlign);
						ptEnd.transformBy(cs);ptEnd.transformBy(csAlign);
						double dDrillDiam = mapShop.getMap("drill"+d).getDouble("dDiamDrills");
						
						if (plAllRings[i].coordSys().vecZ().isParallelTo(Vector3d(ptEnd-ptStart)) &&
							ppOp.pointInProfile(ptStart) == _kPointInProfile)
							{// finally found
								ptDimSideDrill.append(ptStart);
								if(	dDrillDiam != dStandardDiam)
								{
								// remind the last diam
									dStandardDiam = dDrillDiam;
									ptStart.vis(d);
									String sDiam;
									sDiam.formatUnit(dDrillDiam,sDimStyle);
									sDiam = "Ø" + sDiam;
									double dTxtL = dp.textLengthForStyle(sDiam , sDimStyle);
									// create guideline
									if (dTxtL > dDrillDiam)
									{
										Point3d ptGuide = ptStart + (_XW+_YW) * (0.5 * (dYBound[nView]+dTxtH));
										PLine plBox;
										double dBoxLength, dBoxHeight;
										dBoxLength = dpDim.textLengthForStyle(sDiam,sDimStyle) * 1.2;
										dBoxHeight= dpDim.textHeightForStyle(sDiam,sDimStyle) * 1.1;
										plBox.createRectangle(LineSeg (ptGuide  - (_XW * 0.1 * dBoxLength + _YW * 0.5 * dBoxHeight), ptGuide  + (_XW  * (dTxtH+dBoxLength/1.2*1.1) +_YW * 0.5 * dBoxHeight)), _XW, _YW);	

										//Try
										PlaneProfile ppTry = ppProtected;
										int nCnt;
										ppTry.intersectWith(PlaneProfile(plBox));
										while (nCnt< 10 && ppTry.area() > U(10))
										{
											ppTry.vis(nCnt);
											plBox.transformBy(_YW * 0.6 * dTxtH);
											ptGuide.transformBy(_YW * 0.6 * dTxtH);
											nCnt++;
											ppTry = ppProtected;
											ppTry.intersectWith(PlaneProfile(plBox));
										}
										ptGuide.vis(1);
										dpDim.draw(PLine(ptStart,ptGuide,ptGuide + _XW * dTxtH));	
										dpDim.draw(sDiam , ptGuide+ _XW * dTxtH , _XW, _YW, 1.1,0);
										ppProtected.unionWith(PlaneProfile(plBox));
										break;
									}
									else
										dpDim.draw(sDiam , ptStart, _XW, _YW, 0,0);
								}//endif(	dDrillDiam != dStandardDiam)									
							}
					}
				}// next d	
			}// endif is op			
		}// next i
	}
// end dim holes________________________________________________dim holes side___________________________________________END	
	
// dimension of drills in top view
	ptDrLoc0 = ptRefBox - _XW *  0.25 * dXDim - _YW * 0.25 * dYDim;
	ptDrLoc0.vis(2);
	ptDrLoc1 = ptRefBox + _XW * (dXBound[nBox] + 0.5 * dXDim) +
									  _YW * (abs(_YW.dotProduct(lsProtect.ptEnd()-ptRefBox)) + 0.1 * dYDim);
	ptDrLoc1.vis(2);
	
if (ptDimSide.length()>1){
dl = DimLine (ptDrLoc0, _XW, _YW);	
dim= Dim(dl,  ptDimSide, "<>",  "<>",_kDimPar,_kDimPar);
dpDim.draw(dim);	

dl = DimLine (ptDrLoc0, _YW, -_XW);	
dim= Dim(dl,  ptDimSide, "<>",  "<>",_kDimPar,_kDimNone);
dpDim.draw(dim);
}

if(ptDimSideDrill.length()>1){
dl = DimLine(ptDrLoc1, _XW, _YW);	
dim = Dim (dl,  ptDimSideDrill, "<>",  "<>",_kDimPar,_kDimNone);
dpDim.draw(dim);

dl = DimLine (ptDrLoc1, _YW, -_XW);		
dim= Dim(dl,  ptDimSideDrill, "<>",  "<>",_kDimPar,_kDimPar);
dpDim.draw(dim);
}	
	

		
// Text
	Point3d ptTxt = _Pt0 + _XW * 0.2 * dTxtH + _YW * (dYBound[3] - 0.2 * dTxtH);
	ptTxt.vis(3);
	double dTxtOffset=-1;
	for (int i = 0; i <sTxt.length() ; i++)	
	{
		dpDim.draw(sTxt[i], ptTxt, _XW,_YW,1,dTxtOffset);	
		dTxtOffset -= 3;
	}
/* replace with regular dim commands to create seperate dimlines
// declare TSL Props
	TslInst tsl;
	Vector3d vUcsX = _XU;
	Vector3d vUcsY = _YU;
	Beam lstBeams[0];
	Entity lstEnts[0];
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
	
	lstPropInt.append(5);		
	lstPropString.append(sDimStyle);
	
	//String sArDisplayMode[] = {T("Parallel"),T("Perpendicular"),T("None")};
	lstPropString.append(T("Perpendicular"));
	lstPropString.append(T("Perpendicular"));		
	lstPropString.append(sArNY[0]);	
	lstPropString.append("");

	
	Map mapDim;
	
// create dim lines
	if (_bOnDbCreated)
	{
		// side
		mapDim.setVector3d("vx", _YW);
		lstPoints.append(ptRefSide - _XW * (1.5 * dDimFactor * dTxtH + dXBound[0]));	
		lstPoints.append(ptDimSide);
		// create new instance	
		if (lstPoints.length() > 1)
			tsl.dbCreate("hsbTslDim", vUcsX,vUcsY,lstBeams, lstEnts, lstPoints, 
				lstPropInt, lstPropDouble, lstPropString,_kModelSpace, mapDim); 

		// front
		mapDim.setVector3d("vx", _YW);	
		lstPoints.setLength(0);
		lstPoints.append(ptTxt );	
		lstPoints.append(ptDimFront);
		// create new instance	
		if (lstPoints.length() > 1)
			tsl.dbCreate("hsbTslDim", vUcsX,vUcsY,lstBeams, lstEnts, lstPoints, 
				lstPropInt, lstPropDouble, lstPropString,_kModelSpace, mapDim); 
		// top
		mapDim.setVector3d("vx", _XW);	
		lstPoints.setLength(0);
		lstPoints.append(ptTxt );	
		lstPoints.append(ptDimTop);
		lstPropString[1] = T("Parallel");
		lstPropString[2] = T("Parallel");
		// create new instance	
		if (lstPoints.length() > 1)
			tsl.dbCreate("hsbTslDim", vUcsX,vUcsY,lstBeams, lstEnts, lstPoints, 
				lstPropInt, lstPropDouble, lstPropString,_kModelSpace, mapDim); 
	}
*/
// draw frame
	Display dpFrame(9);
	dpFrame.addViewDirection(_ZW);
	dpFrame.textHeight(dTxtH/4);

	Point3d ptFrame = ptRefTop + _XW * 0.5 * dXBound[2] + _YW * 0.5 * dYBound[2] + (_XW+_YW) * (dXDim + dTxtH);
	ptFrame.vis(3);
	PLine plFrame(_ZW);
	plFrame.createRectangle(LineSeg(_Pt0, ptFrame), _XW, _YW);
	//String sDate;
	//sDate.formatTime("%c");
	dpFrame.draw(plFrame);
	//dpFrame.draw(sDate + "   " + dwgFullName(), _Pt0 - _XW * 0.9 * dXDim, _XW, _YW, 1,-2);
	dpFrame.draw(projectName() + "   " + projectUser(), _Pt0, _XW, _YW, 1,-2);
// guidelines
	if(nShowGuideLines)
	{
		Display dpGuide(1);
		for (int i = 0; i <tslAr.length() ; i++)
			dpGuide.draw(PLine(_Pt0, tslAr[i].ptOrg()));
	}	

#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0```0`!``#__@`N26YT96PH4BD@2E!%1R!,:6)R87)Y
M+"!V97)S:6]N(%LQ+C4Q+C$R+C0T70#_VP!#`%`W/$8\,E!&049:55!?>,B"
M>&YN>/6ON9'(________________________________________________
M____VP!#`55:6GAI>.N"@NO_____________________________________
M____________________________________Q`&B```!!0$!`0$!`0``````
M`````0(#!`4&!P@)"@L0``(!`P,"!`,%!00$```!?0$"`P`$$042(3%!!A-1
M80<B<10R@9&A""-"L<$54M'P)#-B<H()"A87&!D:)28G*"DJ-#4V-S@Y.D-$
M149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@X2%AH>(B8J2DY25EI>8
MF9JBHZ2EIJ>HJ:JRL[2UMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KAXN/DY>;G
MZ.GJ\?+S]/7V]_CY^@$``P$!`0$!`0$!`0````````$"`P0%!@<("0H+$0`"
M`0($!`,$!P4$!``!`G<``0(#$00%(3$&$D%1!V%Q$R(R@0@40I&AL<$)(S-2
M\!5B<M$*%B0TX27Q%Q@9&B8G*"DJ-38W.#DZ0T1%1D=(24I35%565UA96F-D
M969G:&EJ<W1U=G=X>7J"@X2%AH>(B8J2DY25EI>8F9JBHZ2EIJ>HJ:JRL[2U
MMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KBX^3EYN?HZ>KR\_3U]O?X^?K_P``1
M"`&9`9P#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"V`-HX'2@`^7VH`/E]J`#Y
M?:@`^7VH`/E]J`#Y?:@`^7VH`/E]J`#Y?:@`^7VH`/E]J`#Y?:@`^7VH`/E]
MJ`#Y?:@`^7VH`/E]J`#Y?:@`^7VH`/E]J`#Y?:@`^7VH`/E]J`#Y?:@`^7VH
M`/E]J`#Y?:@`^7VH`/E]J`#Y?:@`^7VH`/E]J`#Y?:@`^7VH`/E]J`#Y?:@`
M^7VH`/E]J`#Y?:@`^7VH`/E]J`#Y?:@`^7VH`/E]J`#Y?:@`^7VH`/E]J`#Y
M?:@`^7VH``%/3%`#'&#Q0`_^#\*`%/%`!GZ_E0`9^OY4`&?K^5`!GZ_E0`F>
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
!V0%`
`


#End
