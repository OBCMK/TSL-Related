#Version 7
#BeginDescription
Version 1.7   06.04.2006   mk@hsb-cad.com
   - no longer looks to sublabel2 for the component value
Version 1.6   31.01.2006   th@hsbCAD.de
   - Preview mode will we displayed
   - Parent location will be displayed on preview
   - increment bugfix
Version 1.5   30.01.2006   th@hsbCAD.de
   - new option 'end preview' added
   - if the option is set to yes the labeling will be done by a satellite
     called 'CH-RoofSingleIndex'. This tsl must be resident in the dwg
   - preview and alert of overlapping labeling added - this feature only compares
     the CH-RoofIndex with existing instances of CH-RoofSingleIndex and not relations
     to other instances of CH-RoofIndex
   - if the preview of the labeling matches users expectations
     one should set the option 'end preview' to yes, which will
     remove the CH-RoofIndex from the database and will replace it
     by multiple instances of CH-RoofSingleIndex
Version 1.4   11.01.2006   th@hsbCAD.de
   - bugFix display parent on mode user
Version 1.3   11.01.2006   th@hsbCAD.de
   - Postfix starting number corrected
Version 1.2   10.01.2006   th@hsbCAD.de
   - new options 'Allow Joining', 'Skip Components'
   - beams marked as 'components' in sublabel2 will be skipped if option 'Skip Components' is enabled
Version 1.1   10.01.2006   th@hsbCAD.de
   - Loose Material will not be labeled
Version 1.0   23.12.2005   th@hsbCAD.de
   - generates labeling of roof beams






#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 6
#KeyWords 
#BeginContents
//basics and props
	U(1,"mm");

	PropString sLabelPrefix(2,"",T("Label Prefix"));	
	sLabelPrefix.setDescription(T("Defines the prefix of the labeling."));


	String sArSelMode[] = {T("Auto"), T("User")};
	PropString sSelMode(1,sArSelMode,T("Selection Mode"));
	sSelMode.setDescription(T("Mode 'Auto' will take all beams of the group to find matching beams.") + " " + T("Mode 'User' will prompt the user to select beams"));
	int nSelMode = sArSelMode.find(sSelMode);	

	String sArCompareMode[] = {T("single"), T("multiple")};			
	PropString sCompareMode(4,sArCompareMode,T("Compare Mode"));
	sCompareMode.setDescription(T("Sets the mode to find matching beams.") + " " + T("'Single' will allow only  one beam on the axis, while 'Multiple' allows also multiple (splitted) beams on the same axis"));
	int nCompareMode= sArCompareMode.find(sCompareMode);

	String sArNY[] = {T("No"), T("Yes")};			
	PropString sAllowJoin(5,sArNY,T("Allow Joining"));
	sAllowJoin.setDescription(T("Allows multiple beams to be virtual joined to receive same labeling."));
	int nAllowJoin= sArNY.find(sAllowJoin);

	PropString sSkipComponent(6,sArNY,T("Skip Components"));
	sSkipComponent.setDescription(T("Skips componnents on labeling") + " " + T("Beams marked as 'components' in Information will be skipped if option 'Skip Components' is enabled"));
	int nSkipComponent= sArNY.find(sSkipComponent);

	PropString sEndPreview(7,sArNY,T("End Preview"));
	sEndPreview.setDescription(T("Ends preview mode.") + " " + T("Beams marked in preview will receive the final index label."));
	int nEndPreview= sArNY.find(sEndPreview);	
	
	
	
	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	sDimStyle.setDescription(T("Sets the dimstyle of the text display"));
	PropInt nColor (0,0,T("Color"));	
	nColor.setDescription(T("Sets the color of the text display"));
	PropDouble dTolA(0, U(2000), T("Tolerance in Length"));
	dTolA.setDescription(T("Sets the tolerance in length of which the cloned beams may be shorter than the parent beam selection"));

	//setExecutionLoops(2);
	
//on insert
	if(_bOnInsert){
		showDialog();
		
		nSelMode = sArSelMode.find(sSelMode);
		
		Beam bm[0];
		PrEntity ssE("\n" + T("Select beams  which define the parent"),Beam());
		if (ssE.go())
			bm = ssE.beamSet();

		int bIsLoose = FALSE;
		for (int i=0; i<bm.length(); i++){
			_Map.setEntity("bmPar" + i, bm[i]);
			String sBmName = bm[i].name();
			sBmName.makeUpper();
			if (sBmName.find("LOOSE",0) > -1)	
				bIsLoose = TRUE;		
		}
		if (bIsLoose){
			reportNotice("\n***********************************************\n" + 
							 T("You may not use this command on loose material."));
			eraseInstance();
			return;	
		}
		
		
		
		
		if (nSelMode == 1){
			PrEntity ssE2("\n" + T("Select beams to clone"),Beam());
			if (ssE2.go())
				bm = ssE2.beamSet();
			for (int i=0; i<bm.length(); i++){
				_Map.setEntity("bmClone" + i, bm[i]);		
			}
		}
		else{// exclusion beams for automode
			PrEntity ssE2("\n" + T("Select beams to exclude"),Beam());
			if (ssE2.go())
				bm = ssE2.beamSet();
			for (int i=0; i<bm.length(); i++){
				_Map.setEntity("bmExclude" + i, bm[i]);		
			}				
		}
		return;	
	}

// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(252);
	
// Display
	Display dp(nColor);
	dp.dimStyle(sDimStyle);

// needs label prefix
	if (sLabelPrefix == ""){
		reportMessage("\n" + T("Requires a prefix"));
		eraseInstance();
		return;	
	}	
		
// declare standards
	Beam bmPar[0], bmClone[0], bmExclude[0];
	for (int i = 0; i < _Map.length(); i++){
		Entity ent;
		if (_Map.hasEntity("bmPar" + i)){
			ent = _Map.getEntity("bmPar" + i);		
			bmPar.append((Beam)ent);
			if (nSelMode == 1)
				bmClone.append((Beam)ent);
		}
		if (nSelMode == 1){
			if (_Map.hasEntity("bmClone" + i)){
				ent = _Map.getEntity("bmClone" + i);		
				bmClone.append((Beam)ent);
			}
		}
		else{
			if (_Map.hasEntity("bmExclude" + i)){
				ent = _Map.getEntity("bmExclude" + i);		
				bmExclude.append((Beam)ent);
			}						
		}
	}// next i

	if (bmPar.length() < 1)
		return;
		
	CoordSys cs;
	Point3d ptOrg;
	Vector3d vx,vy,vz;

	cs = bmPar[0].coordSys();
	ptOrg = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();
	
	vx.vis(ptOrg,1);
	vy.vis(ptOrg,3);
	vz.vis(ptOrg,150);		
	
	_Pt0 = bmPar[0].ptCen();	
	//dp.draw(sLabelPrefix , _Pt0, _XW, _YW, 0,0,_kDeviceX);

	
// make up the box
	int nNumPar = bmPar.length();
	Body bdBox;
	for(int i = 0; i < bmPar.length(); i++)
		bdBox.addPart(bmPar[i].envelopeBody());			
	bdBox.vis(55);		

// control compare mode dependent from selected parents
	if (bmPar.length() > 1){
		for(int i = 1; i < bmPar.length(); i++){	
			if (nCompareMode == 0 && (abs(vy.dotProduct(bmPar[0].ptCen() - bmPar[i].ptCen()) < U(0.1)))){
				// beam on same axis found
				sCompareMode.set(sArCompareMode[1]);
				nCompareMode = 1;
				reportMessage("\n" + T("The compare mode can not be set to 'single' if the parent selection set consists of beams which are on the same axis"));
			}
		}
	}


 
//	get extremes
	Point3d  ptExt[0];
	double dWidth, dLength, dHeight;
	ptExt = bdBox.extremeVertices(vx);
	dLength = abs(vx.dotProduct(ptExt[0] - ptExt[1]));
	
	ptExt = bdBox.extremeVertices(vy);
	dWidth = abs(vy.dotProduct(ptExt[0] - ptExt[1]));	

	ptExt = bdBox.extremeVertices(vz);
	dHeight = abs(vz.dotProduct(ptExt[0] - ptExt[1]));

	double dRangeTol = dWidth - bmPar[0].dW() + U(0.01);
	double dTolLength = U(1);// accept a tolrenace in length of 1mm
	double dTolWidth = U(1);// accept a tolrenace in width of 1mm	

// get beams from groups
	Group grAll[0];
	Beam bmAll[0];
	grAll = bmPar[0].groups();
		
	Entity ents[0];
	for (int g = 0; g < grAll.length(); g++){
		ents = grAll[g].collectEntities(FALSE, Beam(), _kModelSpace);
		for (int b = 0; b < ents.length(); b++){
			Beam bmTmp = (Beam)ents[b];
			
			//if in mode auto
			if (nSelMode == 0 && bmClone.find(bmTmp)<0  && bmExclude.find(bmTmp) < 0)
			{
				bmClone.append(bmTmp);	
				bmTmp.ptCen().vis(1);
			}
			bmAll.append(bmTmp);
		}
	}

int bmCloneL = bmClone.length();

	
// collect beams to label
	Body bdLabel[0];
	Map mapSingle;
	String sAllLab[0];// collect existing labels
	Beam bmLabel[0];
	Map mapClone;
	int bSearchLabels = TRUE;
	int nQty;
	for(int i = 0; i < bmClone.length(); i++){
		CoordSys csC;
		Vector3d vxC,vyC,vzC;
		Point3d ptOrgC;
			
		csC = bmClone[i].coordSys();
		ptOrgC = csC.ptOrg();
		vxC=csC.vecX();
		vyC=csC.vecY();
		vzC=csC.vecZ();


		// declare tsl props
		TslInst tsl;
		Vector3d vecUcsX = _XW;
		Vector3d vecUcsY = _YW;
		Entity lstEnts[0];
		Beam lstBeams[0];
		Point3d lstPoints[0];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];	
		Map mapTsl;
		
		lstPropString.append(sDimStyle);				//Dimstyle			
		lstPropString.append(sLabelPrefix);				//label	
		lstPropInt.append(nColor );						//Color	
		
			
		// check if loose from name
			int bIsLoose;
			String sGbName = bmClone[i].name();
			sGbName.makeUpper();
			if (sGbName.find("LOOSE",0) > -1)
				bIsLoose = TRUE;
	
	
		// do only for beams which arenot flaged to be cloned and which are not in the exclusion list
		if (!mapClone.hasInt(bmClone[i].handle()) && !bIsLoose){// && bmExclude.find(bmClone[i]) < 0
			// search all labels only once
			if (bSearchLabels == TRUE){
				for(int j = 0; j < bmAll.length(); j++){
					String sLab = bmAll[j].label();
					if (sAllLab.find(sLab) < 0 && sLab != "" && bmAll.find(bmClone[i]) > -1)
						sAllLab.append(sLab);	
				}
				bSearchLabels = FALSE;
			}//endif search all labels		
		
			Beam bmX[0], bmTmp[0];
			bmX = bmClone[i].filterBeamsCenterDistanceYZRange(bmClone,dRangeTol ,U(0.1));	
			bmX = bmClone[i].vecX().filterBeamsParallel(bmX);
			
			Body bdCloneBox;
			
			//single compare mode			
			if(nCompareMode == 0){
				bmTmp = bmX;
				bmX.setLength(0);
				for(int j = 0; j < bmTmp.length(); j++){	
					//if (bmTmp[j].hasDimensions(bmPar[0].dL(), bmPar[0].dW(), bmPar[0].dH(), U(0.1)))
					if((bmTmp[j].dW() >= bmPar[0].dW()- U(0.1) && bmTmp[j].dW() < bmPar[0].dW()+ U(0.1)) &&
						(bmTmp[j].dH() >= bmPar[0].dH()- U(0.1) && bmTmp[j].dH() < bmPar[0].dH()+ U(0.1)) &&
						(bmTmp[j].dL() >= bmPar[0].dL()- dTolA && bmTmp[j].dL() < bmPar[0].dL()+ U(0.1)))
					{
						String sMyName = bmTmp[j].name();
						sMyName.makeUpper();
						if (sMyName.find("LOOSE",0) < 0)
						{
							bmX.append(bmTmp[j]);
							bmTmp[j].ptCen().vis(2);
						}	
					}
				}
			}				
			
			if (bmX.length() < 1 || (!nAllowJoin && nNumPar != bmX.length()))
				continue;
			
			int bSkipComponent = FALSE;
			

			for(int j = 0; j < bmX.length(); j++){				
				String sSub2 = bmX[j].information();
				sSub2.makeUpper();
				if (sSub2 == "COMPONENT" && nSkipComponent)
					bSkipComponent = TRUE;
				else{
					mapClone.setInt(bmX[j].handle(),TRUE);
					bdCloneBox.addPart(bmX[j].envelopeBody());
				}
			}
			
			if (bSkipComponent)
				continue;
				
				
			double dWidthC, dLengthC, dHeightC;
			ptExt = bdCloneBox.extremeVertices(vxC);		
			dLengthC = abs(vxC.dotProduct(ptExt[0] - ptExt[1]))- dTolLength ;
	
			ptExt = bdCloneBox.extremeVertices(vyC);
			dWidthC = abs(vyC.dotProduct(ptExt[0] - ptExt[1])) ;	

			ptExt = bdCloneBox.extremeVertices(vzC);
			dHeightC = abs(vzC.dotProduct(ptExt[0] - ptExt[1])) ;					
			
			if ((dLengthC <= dLength && dLengthC > dLength - dTolA ) &&
				 (dHeightC - U(1) <= dHeight && dHeightC + U(1) > dHeight) &&
				 (dWidthC - U(1) <= dWidth&& dWidthC + U(1) > dWidth)){
				bdLabel.append(bdCloneBox);
				nQty++;
				//dp.draw(sLabelPrefix + "?" , bdCloneBox.ptCen(), _XW, _YW, 0,0,_kDeviceX);//
				if (_bOnDebug){
					dp.draw(dLengthC , bdCloneBox.ptCen(), _XW, _YW, 0,-3,_kDeviceX);
					dp.draw(dWidthC , bdCloneBox.ptCen(), _XW, _YW, 0,-6,_kDeviceX);
					dp.draw(dHeightC, bdCloneBox.ptCen(), _XW, _YW, 0,-9,_kDeviceX);											
				}
				bmLabel.append(bmX);
				
				// send childs for final mode
				String sTslName = "CH-RoofSingleIndex";
				if (nEndPreview)
				{	
					Map map;
					// set parent info
					map.setEntity("bmPar", bmPar[0]);
					map.setDouble("Length", dLength);
					map.setDouble("Width", dWidth);
					map.setDouble("Height", dHeight);	
														
					lstBeams.setLength(0);
					//append parent to _beam
					lstBeams.append(bmPar[0]);
					
					lstPoints.setLength(0);
					
					// loop over all identified beams
					
					for(int k = 0; k < bmX.length(); k++)
					{
						TslInst tslAll[] = bmX[k].tslInstAttached();
						for (int t = 0; t < tslAll.length(); t++)
						{
							if (tslAll[t].scriptName() == sTslName)
							{
								reportMessage("\n" + T("Erasing previously added label of beam:") + bmX[k].posnum() + " " + bmX[k].dL() + "/" + bmX[k].dW() + "/"  + bmX[k].dW());
								tslAll[t].dbErase();	
							}	
						}
						
						
						
						
						if(lstPoints.length() < 1)
							lstPoints.append(bmX[k].ptCen());	
						lstEnts.append(bmX[k]);
						map.setEntity("gb" + k, bmX[k]);
						
						tsl.dbCreate(sTslName , vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
							lstPropInt, lstPropDouble,lstPropString, TRUE, map );
						mapSingle.setEntity("tslSingle" + mapSingle.length(), tsl);
						
					}	
				}// endif no preview
				else
				{
					for(int k = 0; k < bmLabel.length(); k++)
					{
						TslInst tslAll[] = bmLabel[k].tslInstAttached();
						for (int t = 0; t < tslAll.length(); t++)
						{
							if (tslAll[t].scriptName() == sTslName)
							{
								Display dpErr(1);
								dpErr.dimStyle(sDimStyle);
								PLine plCirc1(_ZW);
								plCirc1.createCircle(bmLabel[k].ptCen(), _ZW, U(150));
								PLine plCirc2(_ZW);
								plCirc2.createCircle(bmLabel[k].ptCen(), _ZW, U(130));
								PlaneProfile ppCirc(plCirc1);
								ppCirc.joinRing(plCirc2,TRUE);
								dpErr.draw(ppCirc,_kDrawFilled);
								dpErr.color(2);
								dpErr.draw(tslAll[t].propString(1) + " " + T("will be deleted"),bmLabel[k].ptCen(), _XW + _YW, _YW - _XW, 0,0);
							}	
						}// next t
					}// next k
				}
				
				
				
				
			}// end if valid section
		}// end ifnot cloned yet  			//and not in exclusion list		
	}// next i
	
	
	
// declare flag if qty of labeled instances has changed
	int bQtyHasChanged = FALSE;
	if (_Map.hasInt("Qty")){
		if (_Map.getInt("Qty") != nQty)	
			bQtyHasChanged = TRUE;		
	}
	else
		bQtyHasChanged = TRUE;
	_Map.setInt("Qty", nQty);
		
//search free label
	int nFreeLabel = 1;
	String sCode = sLabelPrefix + String(nFreeLabel);
	if (!_Map.hasInt("Labelindex"))
	{	
		while(sAllLab.find(sCode) > -1 && nFreeLabel < 5000){
			nFreeLabel++;
			sCode = sLabelPrefix + String(nFreeLabel);
		}
		_Map.setInt("Labelindex", nFreeLabel);
	}
	else
		sCode = sLabelPrefix + String(_Map.getInt("Labelindex"));
	



// no preview
	if (nEndPreview)
	{
		// update inserted tsl's via map		
		for (int i = 0; i < mapSingle.length(); i++)
		{
			if (mapSingle.hasEntity("tslSingle"+i))
			{
				Entity ent;
				TslInst tslSingle;
				ent = mapSingle.getEntity("tslSingle"+i);
				tslSingle = (TslInst)ent;
				Point3d ptTsl[] = tslSingle.gripPoints();
				tslSingle.setPropString(1,sCode);
			}
		}
		eraseInstance();
		return;
	}// end if nEndPreview
	
// is preview
	else
	{
		for(int i = 0; i < bmLabel.length(); i++){
			bmLabel[i].setLabel(sCode);
		}	

	// reset grips if qty of beams to be labeled has changed
		if (bQtyHasChanged)
			_PtG.setLength(0);		
		
		
	// display labels for preview mode
		for(int i = 0; i < bdLabel.length(); i++){
			if (bQtyHasChanged)
				_PtG.append(bdLabel[i].ptCen());
			if (_PtG.length() > i)
			{
				dp.draw(T("Preview"), _PtG[i], _XW, _YW, 0,1.5,_kDeviceX);//
				dp.draw(bmPar[0].label() , _PtG[i], _XW, _YW, 0,-1.5,_kDeviceX);//
			}
		}	
	// display parent
		dp.color(1);
		dp.draw(T("Parent") , _Pt0, _XW, _YW, 3,0,_kDeviceX);
		
	// write data to dxi
		if (grAll.length() > 0){
			grAll[0].addEntity(_ThisInst,TRUE,0,'I');	
			dxaout("DESCRIPTION", scriptName());
			dxaout("LENGTH", dLength);
			dxaout("WIDTH", dWidth);
			dxaout("HEIGHT", dHeight);
			dxaout("AMOUNT",nQty); 
			dxaout("MATERIAL",bmPar[0].material());
			dxaout("LABEL",bmPar[0].label());
			exportToDxi(true);	
		}
	}
	






#End
#BeginThumbnail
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
6%NJ,`H`*`"@`H`*`"@`H`*`"@#__V0``
`






#End
