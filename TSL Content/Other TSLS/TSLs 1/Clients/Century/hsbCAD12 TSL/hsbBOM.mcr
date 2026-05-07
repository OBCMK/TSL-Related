#Version 7
#BeginDescription
DE
   erzeugt Stücklisten im Modell- oder Papierbereich, im Papierbereich können optional
   die Positionsnummern der Stäbe und TSL's dargestellt werden.

EN
   creates BOM in Modelspace (entity based) or Paperspace (element based), in PS 
   optional numbering of beams and tsl's can be toggled
   
Version 1.6   01.12.2005   th@hsbCAD.de
DE
   - neue Optionen 'Filter Material' und 'Filter Label' ergänzt.
     Die Eingabe eines eindeutigen Teiles der Material und/oder
     Labelbezeichnung filtern die entsprechenden Bauteile aus.
EN
   - new options 'Filter Material' and 'Filter Label'
     filters non matching materials and/or labels from the list
     
Version 1.5   12.10.2005   th@hsbCAD.de
   - zur besseren Lesbarkeit verdecken die Rahmen der Positionsnummern nun
     die Bauteilkanten
Version 1.4   11.08.2005   th@hsbCAD.de
   - Verschiebungsfaktor als Eigenschaft veröffentlicht
Version 1.3   05.08.2005   th@hsbCAD.de
   - bestimmte TSL's werden im PS gelistet und nummeriert
   - optionale Nummerierung der TSL's im Papierbereich. Die Darstellung dieser Nummern
     kann mit einer separaten Farbe gesteuert werden
Version 1.2   04.08.2005   th@hsbCAD.de
   - optionale Nummerierung der Stäbe im Papierbereich
Version 1.1   03.08.2005   th@hsbCAD.de
   - erzeugt die Stückliste wahlweise im Modell- oder Papierbereich
   - im Modellbereich können alle gewünschten Objkete durch den Benutzer gewählt werden,
     im Papierbereich werden alle Stäbe und Platten des aktuellen Elementansichtsfensters 
     ausgewertet
Version 1.0   27.07.2005   th@hsbCAD.de
   - erzeugt eine Stückliste (Stäbe, TSL's) im Modellbereich






#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	String sArSpace[] = {T("Modelspace"), T("Paperspace")};
	PropString sSpace(2,sArSpace,T("Drawing Space"));
	String sArNY[] = {T("No"), T("Yes")};
	PropString sAllZones(3,sArNY,T("BOM of complete Element"));
	String sArDisplay[] = {T("BOM"), T("PosNums in PS"), T("Both")};
	PropString sDisplay(4,sArDisplay,T("Display"));
	PropDouble dScale(2, 1, T("Scale"));
	PropDouble dOffsetFactor(21, 3, T("Offset Factor"));
		
	String sHeaderNames[] = {T("Pos"), T("Name"), T("Pcs"), T("Length"), T("Width"), T("Height"), T("Material"), T("Grade"), T("Info"), T("Weight"), T("Profile"), T("Label"), T("Sublabel"), T("Type")};
	int nAlign[] = {1,1,-1,-1,-1,-1,1,1,1,-1,1,1,1,1};
	int nCol[] = {0,1,2,3,4,5,6,7,8,0,10,11,12,13,14};
	

	PropDouble dNum(3, U(100), T("Width") + " " + sHeaderNames[0]);
	PropDouble dName(4, U(150), T("Width") + " " + sHeaderNames[1]);
	PropDouble dPcs(5, U(100), T("Width") + " " + sHeaderNames[2]);
	PropDouble dLength(6, U(100), T("Width") + " " + sHeaderNames[3]);
	PropDouble dWidth(7, U(100), T("Width") + " " + sHeaderNames[4]);
	PropDouble dHeight(8, U(100), T("Width") + " " + sHeaderNames[5]);
	PropDouble dMat(9, U(100), T("Width") + " " + sHeaderNames[6]);
	PropDouble dGrade(10, U(100), T("Width") + " " + sHeaderNames[7]);
	PropDouble dInfo(11, U(100), T("Width") + " " + sHeaderNames[8]);
	PropDouble dWeight(12, U(100), T("Width") + " " + sHeaderNames[9]);
	PropDouble dProfile(13, U(100), T("Width") + " " + sHeaderNames[10]);
	PropDouble dLabel(14, U(100), T("Width") + " " + sHeaderNames[11]);
	PropDouble dSublabel(15, U(100), T("Width") + " " + sHeaderNames[12]);	
	PropDouble dType(16, U(100), T("Width") + " " + sHeaderNames[13]);	
	double dAllWidth[] = {dNum * dScale, dName * dScale, dPcs * dScale, dLength * dScale, dWidth * dScale, 
				dHeight * dScale, dMat * dScale, dGrade * dScale, dInfo * dScale, dWeight * dScale, 
				dProfile * dScale, dLabel* dScale, dSublabel* dScale, dType* dScale};

	PropInt nNum(3, nCol, T("Column No.") + " " + sHeaderNames[0],1);
	PropInt nName(4, nCol,T("Column No.") + " " + sHeaderNames[1],2);	
	PropInt nAmount(5, nCol,T("Column No.") + " " + sHeaderNames[2],3);
	PropInt nLength(6, nCol,T("Column No.") + " " + sHeaderNames[3],4);
	PropInt nWidth(7, nCol,T("Column No.") + " " + sHeaderNames[4],5);
	PropInt nHeight(8, nCol,T("Column No.") + " " + sHeaderNames[5],6);
	PropInt nMat(9, nCol,T("Column No.") + " " + sHeaderNames[6],7);
	PropInt nGrade(10, nCol,T("Column No.") + " " + sHeaderNames[7],8);
	PropInt nInfo(11, nCol,T("Column No.") + " " + sHeaderNames[8],9);
	PropInt nWeight(12, nCol,T("Column No.") + " " + sHeaderNames[9],10);
	PropInt nProfile(13, nCol,T("Column No.") + " " + sHeaderNames[10],11);
	PropInt nLabel(14, nCol,T("Column No.") + " " + sHeaderNames[11],12);
	PropInt nSublabel(15, nCol,T("Column No.") + " " + sHeaderNames[12],13);	
	PropInt nType(16, nCol,T("Column No.") + " " + sHeaderNames[13],14);	
	int nAllCols[] = {nNum, nName, nAmount, nLength, nWidth, nHeight, nMat, nGrade, nInfo, nWeight, nProfile, nLabel, nSublabel,nType};

	PropString sFilterMaterial(5, "", T("Filter Material"));
	PropString sFilterLabel(6, "", T("Filter Label"));
	
	String sArUnit[] = {"mm", "cm", "m", "inch", "feet"};
	PropString sUnit(1,sArUnit,T("Unit"));
	int nArDecimals[] = {0,1,2,3,4};
	PropInt nDecimals(1,nArDecimals,T("Decimals"));
	PropDouble dPropCharSize(0,17,T("character size"));
	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	PropInt nColor (0,171,T("Color"));
	PropInt nColorTsl (20,143,T("Color") + " " + T("TSL PosNum"));


// bOnInsert
	if(_bOnInsert){
		//get sset	
		showDialog();
		int nSpace = sArSpace.find(sSpace);
		_Pt0 = getPoint();
		if (nSpace==0){		
			String sExcludeList[] = {"HSBEELEMENTSAW", "TEXT", "LWPOLYLINE", "CIRCLE", "AEC_DIMENSION_GROUP"};
			PrEntity sset(T("Select Entities"), Entity());
  			if (sset.go()){
				Entity ents[0];
    			ents = sset.set();
				for (int i = 0; i < ents.length(); i++){
					//reportNotice("\n" + sExcludeList.find(ents[i].typeDxfName()));
					if (sExcludeList.find(ents[i].typeDxfName()) < 0){
						_Entity.append(ents[i]);
					}
				}
			}
		}// end space 0
		else if (nSpace==1){
  			Viewport vp = getViewport(T("Select the viewport from which the element is taken")); // select viewport
		  _Viewport.append(vp);
		}
	}//end OnInsert
	
// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(171);
	if (nColorTsl > 255 || nColorTsl < -1) nColorTsl.set(143);
		
// find space type
	int nSpace = sArSpace.find(sSpace,0);
	sSpace.setReadOnly(TRUE);
	
// display type
	int nDisplay = sArDisplay.find(sDisplay);
	if (nSpace == 0){
		sDisplay.set(sArDisplay[0]);
		sDisplay.setReadOnly(TRUE);
		nDisplay = 0;
	}
	
//filter criteria
	String sFilterMat = sFilterMaterial;
	sFilterMat.makeUpper();
	String sFilterLab = sFilterLabel;
	sFilterLab.makeUpper();
		

// declare some arrays
	Beam bm[0];
	Sheet sh[0];
	TslInst tsl[0];
	
// paperspace 
	Viewport vp;
	CoordSys ms2ps, ps2ms;
	Element el;
	if (nSpace == 1){
		if (_Viewport.length()==0) return; // _Viewport array has some elements
		vp = _Viewport[_Viewport.length()-1]; // take last element of array
		_Viewport[0] = vp; // make sure the connection to the first one is lost
		
		// check if the viewport has hsb data
		if (!vp.element().bIsValid()) return;
		
		ms2ps = vp.coordSys();
		ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps
		el = vp.element();
		int nZoneIndex = vp.activeZoneIndex();
		if (sAllZones == sArNY[1])
			_GenBeam = el.genBeam();
		else
			_GenBeam = el.genBeam(nZoneIndex);
			
		for (int i = 0; i < _GenBeam.length(); i++){
			Entity entET[] = _GenBeam[i].eToolsConnected();
			Entity ent;
			for (int e = 0; e < entET.length(); e++){
				ent=entET[e];
				TslInst tsl0 = (TslInst)ent;
				if (tsl0.map().hasMap("TSLBOM") && tsl.find(tsl0) == -1)
					tsl.append(tsl0);
			}
				
		}
	}
	
	
// some doubles
	double dCharSize = dPropCharSize * dScale;
	double dBO = U(dCharSize/3);
// get total width
	double dTotalWidth;
	int nNumCols;
	for (int i = 0; i < nAllCols.length(); i++)
		if (nAllCols[i] > 0){
			dTotalWidth = dTotalWidth + dAllWidth[i];
			nNumCols++;
		}



// sort to column index
	int nTmp;
	int dTmpWidth;
	String sTmp;
	
	int nOrder[0];
	int nMyCol[0];
	for (int i = 0; i < nAllCols.length(); i++) {
		if (nAllCols[i] != 0){
			nOrder.append(nAllCols[i]);
			nMyCol.append(i);	
		}
	}
	
	for (int i = 0; i < nOrder.length(); i++) {
		for (int j = 0; j < nOrder.length()-1; j++) {
			if (nOrder[j] > nOrder[j+1]){	
				nTmp = nMyCol[j];
				nMyCol[j] = nMyCol[j+1];
				nMyCol[j+1] = nTmp;

				nTmp = nOrder[j];
				nOrder[j] = nOrder[j+1];
				nOrder[j+1] = nTmp;		
			}
		}
	}

	
// add Grips to columns onInsert and if props change
	
	/*int bPropChanged;
	for (int i = 0; i < nAllCols.length(); i++)
		if (_kNameLastChangedProp == sHeaderNames[i])
			bPropChanged = TRUE;
		
		
	if (_bOnInsert || bPropChanged){
		_PtG.setLength(0);
		for (int i =0; i < nNumCols-1; i++){
			dSumOffset = dSumOffset + dAllWidth[nIndexList[i]];
			_PtG.append(_Pt0 + _XW * dSumOffset);
		}
	}
	
	for (int i =0; i < _PtG.length(); i++){
		_PtG[i] = _PtG[i] - _YW * _YW.dotProduct(_PtG[i] - _Pt0);
		if (_kNameLastChangedProp == "_PtG"+i){
			if (i==0)
				dAllWidth[nIndexList[i]] = _XW.dotProduct(_PtG[0] - _Pt0);
			else
				dAllWidth[nIndexList[i]] = _XW.dotProduct(_PtG[i] - _PtG[i-1]);
				
			if (sHeaderNames[nIndexList[i]] == sHeaderNames[0])
				dNum.set(dAllWidth[nIndexList[i]]);
			else if (sHeaderNames[nIndexList[i]] == sHeaderNames[1])
				dName.set(dAllWidth[nIndexList[i]]);
			else if (sHeaderNames[nIndexList[i]] == sHeaderNames[2])
				dPcs.set(dAllWidth[nIndexList[i]]);
			else if (sHeaderNames[nIndexList[i]] == sHeaderNames[3])
				dLength.set(dAllWidth[nIndexList[i]]);				
			else if (sHeaderNames[nIndexList[i]] == sHeaderNames[4])
				dWidth.set(dAllWidth[nIndexList[i]]);					
			else if (sHeaderNames[nIndexList[i]] == sHeaderNames[5])
				dHeight.set(dAllWidth[nIndexList[i]]);		
			else if (sHeaderNames[nIndexList[i]] == sHeaderNames[6])
				dMat.set(dAllWidth[nIndexList[i]]);
			else if (sHeaderNames[nIndexList[i]] == sHeaderNames[7])
				dGrade.set(dAllWidth[nIndexList[i]]);								
			else if (sHeaderNames[nIndexList[i]] == sHeaderNames[8])
				dInfo.set(dAllWidth[nIndexList[i]]);	
			else if (sHeaderNames[nIndexList[i]] == sHeaderNames[9])
				dWeight.set(dAllWidth[nIndexList[i]]);	
													
		}	
	}*/	
	
// Display
	Display dp(nColor);
	dp.dimStyle(sDimStyle);
	dp.textHeight(dCharSize);	
	
// write header
	Point3d ptRef = _Pt0;
	for (int i = 0; i < nMyCol.length(); i++){
		PLine pl(ptRef, ptRef + _XW * dAllWidth[nMyCol[i]], 
					ptRef + _XW * dAllWidth[nMyCol[i]] - _YW * (dCharSize + 2 * dBO),
					ptRef - _YW * (dCharSize + 2 * dBO));
		pl.close();
		dp.draw(pl);
		dp.draw(sHeaderNames[nMyCol[i]], ptRef + 0.5 * _XW * dAllWidth[nMyCol[i]], _XW, _YW, 0, -1.5);
		ptRef.transformBy(_XW * dAllWidth[nMyCol[i]]);
	}//next i
	ptRef.transformBy(-_XW * dTotalWidth - _YW * (dCharSize + dBO * 2));
	ptRef.vis(20);
	int nOff = -1;
	
	
	
// collect and cast entities
	if (nSpace == 0){
		bm.append(_Beam);		
		for (int i = 0; i < _Entity.length(); i++){
			Entity ent = _Entity[i];
			if (_Entity[i].bIsKindOf(Beam())){
				bm.append((Beam)ent);
				//reportNotice("\n" + bm[0].posnum());
			}
			else if (_Entity[i].bIsKindOf(Sheet()))
				sh.append((Sheet)ent);
			else if (_Entity[i].bIsKindOf(TslInst()))
				tsl.append((TslInst)ent);
		}
	}
	else if (nSpace == 1){
		for (int i = 0; i < _GenBeam.length(); i++){
			GenBeam gbX = _GenBeam[i];
			if (_GenBeam[i].bIsKindOf(Beam())){
				bm.append((Beam)gbX);
			}
			else if (_GenBeam[i].bIsKindOf(Sheet()))
				sh.append((Sheet)gbX);
		}			
	}


// declare sum of weight
	double dSumWeight;
	
	
//BEAM______________________________________________________________________________________
// sort beams
	Beam bmTmp;
	for (int i = 0; i < bm.length(); i++){
		for (int j = 0; j < bm.length()-1; j++){
			if ( bm[j].posnum() > bm[j+1].posnum()){
				bmTmp = bm[j+1];
				bm[j+1] = bm[j];
				bm[j] = bmTmp;
			}
		}
	}


// collect identical beams 
	Beam bmList[0];
	int nPcsList[0];
	int nPcs = 1;
	for (int j = 0; j < bm.length(); j++){
		if (j==bm.length()-1){
			bmList.append(bm[j]);
			nPcsList.append(nPcs);
			nPcs = 1;			
		}
		else{
			if (bm[j].posnum() == bm[j+1].posnum())
				nPcs++;
			else{
				bmList.append(bm[j]);
				nPcsList.append(nPcs);
				nPcs = 1;
			}
		}
	} // next j
		
// set vertical transformation
	CoordSys cs;
	cs.setToTranslation(-_YW * (dCharSize  + 2 * dBO));
	
// write beam data
	for (int i = 0; i < bmList.length(); i++){
		
		//filter material and label
		String sMyMat = bmList[i].name("material");
		String sMyLab = bmList[i].name("label");		
		sMyMat.makeUpper();
		sMyLab.makeUpper();		
		if ((sFilterMat != "" && sMyMat.find(sFilterMat,0) < 0) || 
			 (sFilterLab != "" && sMyLab.find(sFilterLab,0) < 0))
			continue; 

	
		
		String sValue;
		
		String sList[nAllCols.length()];
		sList[0] = bmList[i].posnum();
		sList[1] = bmList[i].name("name");
		sList[2] = nPcsList[i];		
		sValue.formatUnit(bmList[i].dL() / U(1,sUnit,2),2,nDecimals);
		sList[3] = sValue;
		sValue.formatUnit(bmList[i].dW() / U(1,sUnit,2),2,nDecimals);		
		sList[4] = sValue;
		sValue.formatUnit(bmList[i].dH() / U(1,sUnit,2),2,nDecimals);			
		sList[5] = sValue;	
		sList[6] = bmList[i].name("material");
		sList[7] = bmList[i].name("grade");
		sList[8] = bmList[i].name("information");
		sList[9] = bmList[i].name("profile");
		sList[11] = bmList[i].name("label");
		sList[12] = bmList[i].name("sublabel");
		sList[13] = T(bmList[i].name("type"));				
		
		for (int j = 0; j < nMyCol.length(); j++){
			Point3d ptRefTxt = ptRef + _XW * dBO;
			if (nAlign[nMyCol[j]] == -1){
				ptRefTxt = ptRef + _XW * (dAllWidth[nMyCol[j]] - 2 * dBO);
				ptRefTxt.vis(3);
			}
			dp.draw(sList[nMyCol[j]], ptRefTxt -_YW * dBO, _XW, _YW, nAlign[nMyCol[j]],-1);
			
			PLine pl(ptRef, ptRef + _XW * dAllWidth[nMyCol[j]], 
					ptRef + _XW * dAllWidth[nMyCol[j]] - _YW * (dCharSize + 2 * dBO),
					ptRef - _YW * (dCharSize + 2 * dBO));
			pl.close();
			dp.draw(pl);
			ptRef.transformBy(_XW * (dAllWidth[nMyCol[j]] )); //+ 2 * dBO
		} // next j
		// bring ptIns back to start
		ptRef.transformBy(-_XW * dTotalWidth);	//dTotalWidth	
		ptRef.transformBy(cs);
		
	}
	
//SHEET_____________________________________________________________________________________
// sort sheets
	Sheet shTmp;
	for (int i = 0; i < sh.length(); i++){
		for (int j = 0; j < sh.length()-1; j++){
			if ( sh[j].posnum() > sh[j+1].posnum()){
				shTmp= sh[j+1];
				sh[j+1] = sh[j];
				sh[j] = shTmp;
			}
		}
	}


// collect identical sheets 
	Sheet shList[0];
	nPcsList.setLength(0);
	nPcs = 1;
	for (int j = 0; j < sh.length(); j++){
		if (j==sh.length()-1){
			shList.append(sh[j]);
			nPcsList.append(nPcs);
			nPcs = 1;			
		}
		else{
			if (sh[j].posnum() == sh[j+1].posnum())
				nPcs++;
			else{
				shList.append(sh[j]);
				nPcsList.append(nPcs);
				nPcs = 1;
			}
		}
	} // next j
		
// write sheet data
	for (int i = 0; i < shList.length(); i++){
		//filter material and label
		String sMyMat = shList[i].name("material");
		String sMyLab = shList[i].name("label");		
		sMyMat.makeUpper();
		sMyLab.makeUpper();		
		if ((sFilterMat != "" && sMyMat.find(sFilterMat,0) < 0) || 
			 (sFilterLab != "" && sMyLab.find(sFilterLab,0) < 0))
			continue; 		
		
		
		
		
		String sValue;
		
		String sList[nAllCols.length()];
		sList[0] = shList[i].posnum();
		sList[1] = shList[i].name("name");
		sList[2] = nPcsList[i];		
		sValue.formatUnit(shList[i].solidLength() / U(1,sUnit,2),2,nDecimals);
		sList[3] = sValue;
		sValue.formatUnit(shList[i].solidWidth() / U(1,sUnit,2),2,nDecimals);		
		sList[4] = sValue;
		sValue.formatUnit(shList[i].dH() / U(1,sUnit,2),2,nDecimals);			
		sList[5] = sValue;	
		sList[6] = shList[i].name("material");
		sList[7] = shList[i].name("grade");
		sList[8] = shList[i].name("information");
		
		sList[11] = shList[i].name("label");
		sList[12] = shList[i].name("sublabel");
		
		//sList[10] = shList[i].name("profile");
		sList[13] = T("Sheet") + "/" + T("Lath");
		for (int j = 0; j < nMyCol.length(); j++){
			Point3d ptRefTxt = ptRef + _XW * dBO;
			if (nAlign[nMyCol[j]] == -1){
				ptRefTxt = ptRef + _XW * (dAllWidth[nMyCol[j]] - 2 * dBO);
				ptRefTxt.vis(3);
			}
			dp.draw(sList[nMyCol[j]], ptRefTxt -_YW * dBO, _XW, _YW, nAlign[nMyCol[j]],-1);
			
			PLine pl(ptRef, ptRef + _XW * dAllWidth[nMyCol[j]], 
					ptRef + _XW * dAllWidth[nMyCol[j]] - _YW * (dCharSize + 2 * dBO),
					ptRef - _YW * (dCharSize + 2 * dBO));
			pl.close();
			dp.draw(pl);
			ptRef.transformBy(_XW * (dAllWidth[nMyCol[j]] )); //+ 2 * dBO
		} // next j
		// bring ptIns back to start
		ptRef.transformBy(-_XW * dTotalWidth);	//dTotalWidth	
		ptRef.transformBy(cs);
		
	}


//TSL_______________________________________________________________________________________
// sort tsls
	TslInst tslTmp;
	for (int i = 0; i < tsl.length(); i++){
		for (int j = 0; j < tsl.length()-1; j++){
			if ( tsl[j].posnum() > tsl[j+1].posnum()){
				tslTmp = tsl[j+1];
				tsl[j+1] = tsl[j];
				tsl[j] = tslTmp;
			}
		}
	}


// collect identical tsls 
	TslInst tslList[0];
	nPcsList.setLength(0);
	nPcs = 1;
	for (int j = 0; j < tsl.length(); j++){
		if (j==tsl.length()-1){
			tslList.append(tsl[j]);
			nPcsList.append(nPcs);
			nPcs = 1;			
		}
		else{
			if (tsl[j].posnum() == tsl[j+1].posnum())
				nPcs++;
			else{
				tslList.append(tsl[j]);
				nPcsList.append(nPcs);
				nPcs = 1;
			}
		}
	} // next j

// write tsl data
	dp.color(nColorTsl);
	for (int i = 0; i < tslList.length(); i++){
		String sValue;
		TslInst tsl0 = tslList[i];
		String sList[nAllCols.length()];	
		//main part listing
		if (tsl0.map().hasMap("TSLBOM")){
			Map mapSub = tsl0.map().getMap("TSLBOM");
			sList[0] = tsl0.posnum();
			sList[1] = mapSub.getString("Name");
			sList[2] = mapSub.getInt("Qty") * nPcsList[i];
			if ( mapSub.getDouble("Length")!=0)
				sList[3] = mapSub.getDouble("Length");
			if ( mapSub.getDouble("Width")!=0)					
				sList[4] = mapSub.getDouble("Width");
			if ( mapSub.getDouble("Height")!=0)						
			sList[5] = mapSub.getDouble("Height");
			sList[6] = mapSub.getString("Mat");
			sList[7] = mapSub.getString("Grade");
			sList[8] = mapSub.getString("Info");
			sList[10] = mapSub.getString("Profile");
			sList[13] = mapSub.getString("Type");
			
		}
		//draw row
		for (int j = 0; j < nMyCol.length(); j++){
			Vector3d vxW =  _XW * dAllWidth[nMyCol[j]];
			Point3d ptRefTxt = ptRef + _XW * dBO;
			if (nAlign[nMyCol[j]] == -1)
				ptRefTxt = ptRef + vxW - _XW * 2 * dBO;
			PLine pl(ptRef, ptRef + vxW,	ptRef + vxW - _YW * (dCharSize + 2 * dBO),ptRef - _YW * (dCharSize + 2 * dBO));
			pl.close();
			dp.draw(pl);
			dp.draw(sList[nMyCol[j]], ptRefTxt -_YW * dBO, _XW, _YW, nAlign[nMyCol[j]],-1);
			ptRef.transformBy(vxW);
		} // next j
		// bring ptIns back to start
		ptRef.transformBy(-_XW * dTotalWidth);		
		ptRef.transformBy(cs);

		//Subpart listing
		for (int t = 0; t < tsl0.map().length(); t++){
			if (tsl0.map().hasMap("mp" + t)){
				Map mapSub = tsl0.map().getMap("mp" + t);
				sList[0] = tsl0.posnum() + "." + (t+1);
				sList[1] = mapSub.getString("Desc");
				sList[2] = mapSub.getInt("Qty") * nPcsList[i];
				if ( mapSub.getDouble("Length")!=0)
					sList[3] = mapSub.getDouble("Length");
				if ( mapSub.getDouble("Width")!=0)					
					sList[4] = mapSub.getDouble("Width");
				if ( mapSub.getDouble("Height")!=0)						
				sList[5] = mapSub.getDouble("Height");
				sList[6] = mapSub.getString("Mat");
				sList[7] = mapSub.getString("Grade");
				sList[8] = mapSub.getString("Info");
				
				// collect weight data
				double dMyWeight = mapSub.getDouble("Weight");
				dSumWeight = dSumWeight + dMyWeight;
				sValue.formatUnit( dMyWeight ,2,1);
				sList[9] =	sValue;		
				
				//profile								
				sList[10] = mapSub.getString("Profile");
				sList[13] = mapSub.getString("Desc");
				
				//draw row
				for (int j = 0; j < nMyCol.length(); j++){
					Vector3d vxW =  _XW * dAllWidth[nMyCol[j]];
					Point3d ptRefTxt = ptRef + _XW * dBO;
					if (nAlign[nMyCol[j]] == -1)
						ptRefTxt = ptRef + vxW - _XW * 2 * dBO;
					PLine pl(ptRef, ptRef + vxW,	ptRef + vxW - _YW * (dCharSize + 2 * dBO),ptRef - _YW * (dCharSize + 2 * dBO));
					pl.close();
					dp.draw(pl);
					dp.draw(sList[nMyCol[j]], ptRefTxt -_YW * dBO, _XW, _YW, nAlign[nMyCol[j]],-1);
					ptRef.transformBy(vxW);
				} // next j
				// bring ptIns back to start
				ptRef.transformBy(-_XW * dTotalWidth);		
				ptRef.transformBy(cs);
			}
		}		
	}
	dp.color(nColor);
	
	
// writesum
	if (nWeight>0 && dSumWeight > 0){
		PLine pl(ptRef, ptRef + _XW * dTotalWidth , 
				ptRef + _XW * dTotalWidth  - _YW * (dCharSize + 2 * dBO),
				ptRef - _YW * (dCharSize + 2 * dBO));
		pl.close();
		dp.draw(pl);			
				
		for (int i = 0; i < nAllCols.length(); i++){
			if (sHeaderNames[i] == sHeaderNames[9]){
				Point3d ptRefTxt = ptRef;
				if (nAlign[nMyCol[i]] == -1)
					ptRefTxt = ptRef + _XW * (dAllWidth[nMyCol[i]] - 2 * dBO);
				String sValue;
				sValue.formatUnit( dSumWeight,2,1);
				dp.draw(sValue, ptRefTxt, _XW, _YW, nAlign[nMyCol[i]], -1.5);
			}
			ptRef.transformBy(_XW * dAllWidth[i]);
		}//next i
		ptRef.transformBy(-_XW * dTotalWidth - _YW * (dCharSize + dBO * 2));
	}

	
// writeposnum in paperspace
	if (nDisplay > 0){
		Point3d ptPS[0];
		for (int i = 0 ; i < bm.length(); i++){
			Vector3d vBmX = bm[i].vecX();
			vBmX.transformBy(ms2ps);
			vBmX.normalize();
			Point3d ptX = bm[i].ptCen();
			ptX.transformBy(ms2ps);
			Point3d ptXX = ptX;
			int nMaxTrial = 30;
			int nTrialCount, nTry;
		
			double dFact = 1;// box enlargment factor
			if (bm[i].posnum()> 99)
				dFact = 1.5;
				
			//draw posnum for first beam			
			if (ptPS.length() == 0){	
				ptPS.append(ptX);
				PLine plBox(ptX - (dFact * _XW + _YW) * dCharSize, ptX - (dFact * _XW - _YW) * dCharSize,
						ptX + (dFact * _XW + _YW) * dCharSize, ptX + (dFact * _XW - _YW) * dCharSize);
				plBox.close();		
				dp.color(41);
				dp.draw(PlaneProfile(plBox),_kDrawFilled);
				dp.color(nColor);
				dp.draw(bm[i].posnum(),ptX, _XW,_YW,0,0);
			}
			else{
				double dDist;
				double dMinDist = dOffsetFactor * dCharSize;
				for (int j = 0 ; j < ptPS.length(); j++){
					dDist = Vector3d(ptPS[j] - ptXX).length();
					while (dDist < dMinDist  && nTrialCount < nMaxTrial){
						if (nTry >=0)
							nTry++;
						//alter direction
						nTry = -nTry;
						ptXX = ptX + nTry * vBmX * dMinDist;
						ptXX.vis(i);
						nTrialCount++;
						dDist = Vector3d(ptPS[j] - ptXX).length();
					}
				}
				ptPS.append(ptXX);
				PLine plBox(ptXX - (dFact * _XW + _YW) * dCharSize, ptXX - (dFact * _XW - _YW) * dCharSize,
						ptXX + (dFact * _XW + _YW) * dCharSize, ptXX + (dFact * _XW - _YW) * dCharSize);	
				plBox.close();
				dp.color(41);
				dp.draw(PlaneProfile(plBox),_kDrawFilled);
				dp.color(nColor);
				dp.draw(bm[i].posnum(),ptXX, _XW,_YW,0,0);
			}
		}
		
		// tsl numbering
		dp.color(nColorTsl);
		for (int i = 0 ; i < tsl.length(); i++){
			Vector3d vBmX = _XW + _YW;
			vBmX.normalize();
			Point3d ptX = tsl[i].ptOrg();
			ptX.transformBy(ms2ps);
			
			int nMaxTrial = 20;
			int nTrialCount, nTry;
		
			double dMinDist = dOffsetFactor * dCharSize;
			ptX = ptX + (_XW + _YW) *dCharSize; 
			Point3d ptXX = ptX;
			double dFact = 1;// box enlargment factor
			if (tsl[i].posnum()> 99)
				dFact = 1.5;
				
			//draw posnum for first tsl			
			if (ptPS.length() == 0){	
				ptPS.append(ptX);
				PLine plBox;
				plBox.createCircle(ptXX, _ZW, dCharSize * dFact);		
				dp.draw(plBox);
				dp.draw(tsl[i].posnum(),ptX, _XW,_YW,0,0);
			}
			else{
				double dDist;
				
				for (int j = 0 ; j < ptPS.length(); j++){
					dDist = Vector3d(ptPS[j] - ptXX).length();
					while (dDist < dMinDist  && nTrialCount < nMaxTrial){
						if (nTry >=0)
							nTry++;
						//alter direction
						nTry = -nTry;
						ptXX = ptX + nTry * vBmX * dMinDist;
						ptXX.vis(i);
						nTrialCount++;
						dDist = Vector3d(ptPS[j] - ptXX).length();
					}
				}
				ptPS.append(ptXX);
				PLine plBox;
				plBox.createCircle(ptXX, _ZW, dCharSize * dFact);	
				dp.color(41);				
				dp.draw(PlaneProfile(plBox),_kDrawFilled);
				dp.color(nColorTsl);
				dp.draw(tsl[i].posnum(),ptXX, _XW,_YW,0,0);
			}
		}
		dp.color(nColor);		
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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"[0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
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
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
I"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`_]D`
`







#End
