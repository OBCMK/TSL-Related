#Version 7
#BeginDescription
Version 1.0   14.02.2005   th@hsb-systems.de
   - wertet 'HuS Rasterstiele Slave' aller gewählten Elemente  aus
   - Elemente können auch nachträglich der Liste zugeordnet werden
   - die Sortierung der Liste läßt sich über die Eigenschaften steuern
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
// props
	U(1,"mm");

	int nArZone[] = {5,4,3,2,1,0,-1,-2,-3,-4,-5};
	//PropInt nZone(0,nArZone,T("Zone"),0);
	PropInt nColor (0,8,T("Color"));

	PropDouble dCharSize(0,U(200),T("character size"));


	PropString sDimstyle(2,_DimStyles,T("Dimstyle"));
	PropString sHeader(1,T(""),T("Table headHeightder"));
	String sArNY[]={T("No"),T("Yes")};

	String sHeaderNames[] = {T("Number"), T("Element"), T("Pcs"), T("Lfm"), T("Width"), T("Height"), T("Material"), T("SK"), T("Information")};
	int nIndexList[] = {0,1,2,3,4,5,6,7,8};
	int nCol[] = {0,1,2,3,4,5,6,7,8,9};
	PropInt nNum(3, nCol, T("Column") + " " + sHeaderNames[0],0);
	PropInt nName(4, nCol, T("Column") + " " + sHeaderNames[1],1);
	PropInt nAmount(5, nCol, T("Column") + " " + sHeaderNames[2],0);
	PropInt nLength(6, nCol, T("Column") + " " + sHeaderNames[3],2);
	PropInt nWidth(7, nCol, T("Column") + " " + sHeaderNames[4],3);
	PropInt nHeight(8, nCol, T("Column") + " " + sHeaderNames[5],4);
	PropInt nMat(9, nCol, T("Column") + " " + sHeaderNames[6],5);
	PropInt nGrade(10, nCol, T("Column") + " " + sHeaderNames[7],6);
	PropInt nInfo(11, nCol, T("Column") + " " + sHeaderNames[8],0);
	int nAllCols[] = {nNum, nName, nAmount, nLength, nWidth, nHeight, nMat, nGrade, nInfo};

	PropDouble dNum(3, U(1000), T("Width") + " " + sHeaderNames[0]);
	PropDouble dName(4, U(1500), T("Width") + " " + sHeaderNames[1]);
	PropDouble dPcs(5, U(1000), T("Width") + " " + sHeaderNames[2]);
	PropDouble dLength(6, U(1000), T("Width") + " " + sHeaderNames[3]);
	PropDouble dWidth(7, U(1000), T("Width") + " " + sHeaderNames[4]);
	PropDouble dHeight(8, U(1000), T("Width") + " " + sHeaderNames[5]);
	PropDouble dMat(9, U(1200), T("Width") + " " + sHeaderNames[6]);
	PropDouble dGrade(10, U(1000), T("Width") + " " + sHeaderNames[7]);
	PropDouble dInfo(11, U(1000), T("Width") + " " + sHeaderNames[8]);
	int dAllWidth[] = {dNum, dName, dPcs, dLength, dWidth, dHeight, dMat, dGrade, dInfo};


	double DCH =dCharSize;//10;
	double DCW =dCharSize;//10;
	
	
// bOnInsert
	if(_bOnInsert){

		showDialog();
		PrEntity ssE(T("Select elements"),Element());
		Element el[0];
  		if (ssE.go()){
			el = ssE.elementSet();
			for (int i = 0; i < el.length(); i++)
				if (!el[i].bIsKindOf(ERoofPlane()))
					_Element.append(el[i]);
		}
    	_Pt0 = getPoint(T("Select insertion point"));

		return;
	}	

// declare standards
	Element el[0];
	el = _Element;

	CoordSys cs[0];
	Point3d pt0[0];
	Vector3d vx[0],vy[0],vz[0];

	for(int i = 0; i < el.length(); i++){
		cs.append(el[i].coordSys());
		pt0.append(cs[i].ptOrg());
		vx.append(cs[i].vecX());
		vy.append(cs[i].vecY());
		vz.append(cs[i].vecZ());
	}
	
// limit color
	if (nColor > 255 || nColor < 0) nColor.set(93);


// Display
	Display dp(nColor);
	dp.dimStyle(sDimstyle);
	dp.addViewDirection(_ZW);
	dp.textHeight(U(dCharSize));


// do for all elements selected
	String lstMat[0];
	String lstGrade[0];
	double lstWidth[0];
	double lstHeight[0];
	double lstLength[0];
	String lstElNumer[0];
	String lstElCode[0];

	Point3d ptT = _Pt0 - _XW * U(50);
	for (int j = 0; j < el.length(); j++){
		// check if HuS Rasterstiele Slave is already linked with element
		TslInst tslList[0],tslSlave;
		tslList = el[j].tslInstAttached();
		for (int t = 0; t < tslList.length();t++)
			if (tslList[t].scriptName() == "HuS Rasterstiele Slave")
				tslSlave = tslList[t];	


		Map mapSlave = tslSlave.map();


		if (mapSlave.hasString("el"))lstElNumer.append(mapSlave.getString("el")	);
			else lstElNumer.append(""	);	
		if (mapSlave.hasString("sMat"))lstMat.append(mapSlave.getString("sMat")	);
			else lstMat.append(""	);			
		if (mapSlave.hasString("sGrade")) lstGrade.append(mapSlave.getString("sGrade")	);
			else lstGrade.append(""	);	
		if (mapSlave.hasDouble("dWidth"))	lstWidth.append(mapSlave.getDouble("dWidth")	);
			else	lstWidth.append(0);	
		if (mapSlave.hasDouble("dHeight"))	lstHeight.append(mapSlave.getDouble("dHeight")	);
			else	lstHeight.append(0	);
		if (mapSlave.hasDouble("dLength"))	lstLength.append(mapSlave.getDouble("dLength")	);
			else	lstLength.append(0	);



		// assigning
		assignToElementGroup(el[j],FALSE, 0, 'E');
	}// next j

// insertion pointand vectors
	Point3d ptIns = ptT;
	Vector3d vIns[0];
	vIns.append(_XW);
	vIns.append(_YW);

	double dBO = U(dCharSize/3);
// set vertical transformation
	CoordSys csV;
	csV.setToTranslation(-vIns[1] * (dCharSize  + 2 * dBO));

	// get total width
	double dTotalWidth;
	int nNumCols;
	for (int i = 0; i < nAllCols.length(); i++)
		if (nAllCols[i] > 0){
			dTotalWidth = dTotalWidth + dAllWidth[i] + 2 * dBO;
			nNumCols++;
		}

// sort to column index
	int nTmp;
	int dTmpWidth;
	String sTmp;
	for (int i = 0; i < nAllCols.length(); i++) {
		for (int j = 0; j < nAllCols.length()-1; j++) {
			if (nAllCols[j] > nAllCols[j+1] && nAllCols[j] != 0 && nAllCols[j+1] != 0) {
				nTmp = nAllCols[j];
				nAllCols[j] = nAllCols[j+1];
				nAllCols[j+1] = nTmp;

				nTmp = nIndexList[j];
				nIndexList[j] = nIndexList[j+1];
				nIndexList[j+1] = nTmp;

				dTmpWidth= dAllWidth[j];
				dAllWidth[j] = dAllWidth[j+1];
				dAllWidth[j+1] = dTmpWidth;

				sTmp= sHeaderNames[j];
				sHeaderNames[j] = sHeaderNames[j+1];
				sHeaderNames[j+1] = sTmp;
			}
		} // next j
	}// next i

// draw header
	if (sHeader == "")
		sHeader.set(scriptName());
	dp.draw(sHeader, ptIns + (vIns[0] - vIns[1])* dBO, vIns[0], vIns[1], 1, -1);

// draw box
	PLine pl(_ZW);
	pl.addVertex(ptIns);
	pl.addVertex(ptIns + vIns[0] * (dTotalWidth));
	pl.addVertex(ptIns + vIns[0] * (dTotalWidth) - vIns[1] * (dCharSize  + 2* dBO));
	pl.addVertex(ptIns - vIns[1] * (dCharSize  + 2 * dBO));
	pl.close();
	dp.draw(pl);



// write header
	ptIns.transformBy(-vIns[1] * (dCharSize  + 2 * dBO));
	// draw box around the header
	  pl.transformBy(csV);
	  dp.draw(pl);
	// draw vertical line
	  PLine  pl2(ptIns, ptIns - vIns[1] * (dCharSize  + 2 * dBO));

	for (int i = 0; i < nAllCols.length(); i++){
		if (nAllCols[i] > 0){

			dp.draw(sHeaderNames[i], ptIns + (vIns[0] - vIns[1])* dBO, vIns[0], vIns[1], 1 , -1);
			ptIns.transformBy(vIns[0] * (dAllWidth[i]  + 2 * dBO));
			pl2.transformBy(vIns[0] * (dAllWidth[i]  + 2 * dBO));
			dp.draw(pl2);
		}
	}
	// bring ptIns back to start
	ptIns.transformBy(-vIns[0] * dTotalWidth);	
	pl2.transformBy(-vIns[0] * dTotalWidth);	


// sort to element
	double dTmp;
	// sorting material
	for (int i = 0; i < lstMat.length(); i++){
		for (int j = 0; j < lstMat.length()-1; j++){
			if (lstMat[j] > lstMat[j+1]){
				sTmp= lstMat[j+1];
				lstMat[j+1] = lstMat[j];
				lstMat[j] = sTmp;

				sTmp= lstGrade[j+1];
				lstGrade[j+1] = lstGrade[j];
				lstGrade[j] = sTmp;

				sTmp= lstElNumer[j+1];
				lstElNumer[j+1] = lstElNumer[j];
				lstElNumer[j] = sTmp;

				dTmp = lstWidth[j+1];
				lstWidth[j+1] = lstWidth[j];
				lstWidth[j] = dTmp;

				dTmp= lstHeight[j+1];
				lstHeight[j+1] = lstHeight[j];
				lstHeight[j] = dTmp;

				dTmp= lstLength[j+1];
				lstLength[j+1] = lstLength[j];
				lstLength[j] = dTmp;
			}
		}
	}

	// sorting by width
	for (int i = 0; i < lstWidth.length(); i++){
		for (int j = 0; j < lstWidth.length()-1; j++){
			if (lstWidth[j] > lstWidth[j+1]){
				sTmp= lstMat[j+1];
				lstMat[j+1] = lstMat[j];
				lstMat[j] = sTmp;

				sTmp= lstGrade[j+1];
				lstGrade[j+1] = lstGrade[j];
				lstGrade[j] = sTmp;

				sTmp= lstElNumer[j+1];
				lstElNumer[j+1] = lstElNumer[j];
				lstElNumer[j] = sTmp;

				dTmp= lstWidth[j+1];
				lstWidth[j+1] = lstWidth[j];
				lstWidth[j] = dTmp;

				dTmp= lstHeight[j+1];
				lstHeight[j+1] = lstHeight[j];
				lstHeight[j] = dTmp;

				dTmp= lstLength[j+1];
				lstLength[j+1] = lstLength[j];
				lstLength[j] = dTmp;
			}
		}
	}

	// sorting by height
	for (int i = 0; i < lstHeight.length(); i++){
		for (int j = 0; j < lstHeight.length()-1; j++){
			if (lstHeight[j] > lstHeight[j+1]){
				sTmp= lstMat[j+1];
				lstMat[j+1] = lstMat[j];
				lstMat[j] = sTmp;

				sTmp= lstGrade[j+1];
				lstGrade[j+1] = lstGrade[j];
				lstGrade[j] = sTmp;

				sTmp= lstElNumer[j+1];
				lstElNumer[j+1] = lstElNumer[j];
				lstElNumer[j] = sTmp;

				dTmp= lstWidth[j+1];
				lstWidth[j+1] = lstWidth[j];
				lstWidth[j] = dTmp;

				dTmp= lstHeight[j+1];
				lstHeight[j+1] = lstHeight[j];
				lstHeight[j] = dTmp;

				dTmp= lstLength[j+1];
				lstLength[j+1] = lstLength[j];
				lstLength[j] = dTmp;
			}
		}
	}
/* collect identical beams 
	Beam bmList[0];
	int nPcsList[0];
	int nPcs = 1;
	for (int j = 0; j < bm.length()-1; j++){
		if (bm[j].posnum() == bm[j+1].posnum())
			nPcs++;
		else{
			bmList.append(bm[j]);
			nPcsList.append(nPcs);
			nPcs = 1;
		}
	} // next j
*/

// write data
	ptIns.transformBy(-vIns[1] * (dCharSize  + 2 * dBO));
	for (int i = 0; i < lstMat.length(); i++){
		// draw box and lines
	 	 pl.transformBy(csV);
		 dp.draw(pl);
		 
		pl2.transformBy(csV);
		String sList[nIndexList.length()];
		//sList[nIndexList[0]] = bmList[i].posnum();
		sList[nIndexList[1]] = lstElNumer[i];
		//sList[nIndexList[2]] = nPcsList[i];
		sList[nIndexList[3]].formatUnit(lstLength[i],2,0);
		sList[nIndexList[4]].formatUnit(lstWidth[i],2,0);
		sList[nIndexList[5]].formatUnit(lstHeight[i],2,0);
		sList[nIndexList[6]] = lstMat[i];
		sList[nIndexList[7]] = lstGrade[i];
		//sList[nIndexList[8]] = bmList[i].name("information");

		for (int j = 0; j < nAllCols.length(); j++){
			if (nAllCols[j] > 0){
				pl2.transformBy(vIns[0] * (dAllWidth[j]  + 2 * dBO));
		 		dp.draw(pl2);
				dp.draw(sList[j], ptIns + (vIns[0] - vIns[1])* dBO, vIns[0], vIns[1], 1 , -1);
				ptIns.transformBy(vIns[0] * (dAllWidth[j]  + 2 * dBO));
			}
		} // next j
		// bring ptIns back to start
		ptIns.transformBy(-vIns[0] * dTotalWidth);	
		pl2.transformBy(-vIns[0] * dTotalWidth);	

		ptIns.transformBy(csV);
		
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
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
M_/-/^^10`>3%_P`\T_[Y%`!Y,7_/-/\`OD4`'DQ?\\T_[Y%`!Y,7_/-/^^10
M`>3%_P`\T_[Y%`!Y,7_/-/\`OD4`24`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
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
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0``
"_]D4
`

#End
