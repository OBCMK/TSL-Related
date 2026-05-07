#Version 7
#BeginDescription
Version 1.3   06.05.2008   th@hsbCAD.de
   - automatische Beschriftung der Öffnung
Version 1.2   06.09.2007   th@hsbCAD.de
   - bugfix Beschreibung
   - neue Namenskonvention
Version 1.1   03.08.2006   th@hsbCAD.de
   - hsbCAD Layoutvermassung wird unterstützt
Version 1.0   10.08.2005   th@hsbCAD.de
   - abgeleitet von LUX-GT Version 1.2
   - erzeugt rechteckige oder runde Bearbeitungen auf der gewählten Elementseite
   - die Zone der Bearbeitung wird als Vorgabe auf die äußerste Zone gesetzt,
     kann jedoch über die Eigenschaften nachträglich geändert werden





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
// basics and props
	U(1,"mm");
	
	int nArZn[] = {1,2,3,4,5};
	PropInt nZone(0,nArZn,T("Zone"),0);
	
	double dStandardWidth = U(237);
	PropDouble dWidth(0,dStandardWidth , T("Width") + " (1/-1)");
	double dStandardHeight = U(137);	
	PropDouble dHeight(1,dStandardHeight , T("Height") + " (1/-1)");	



	//Shape
	String sArShape[] = {T("Rectangular"), T("Round") + " " + T("as Mill"), T("Round") + " " + T("as Drill")};
	PropString sShape(9, sArShape, T("Shape"));
	int nShape = sArShape.find(sShape);


	//location
	String sArSide[] = {T("Opposite Iconside"), T("Iconside")};
	PropString sSide(8,sArSide,T("Side"));
	int nArOnIcon[] = {-1,1};
	int nOnIcon= nArOnIcon[sArSide.find(sSide,0)];
	
	String sArHorAlign[] = {T("Left"),T("Middle"),T("Right")};
	int arNHorAlign[] = {-1,0,1};
	PropString sHorAlign(1,sArHorAlign,T("Horizontal alignment"),1);
	int nHorAlign = arNHorAlign[sArHorAlign.find(sHorAlign,0)];

	String sArVerAlign[] = {T("Bottom"),T("Middle"),T("Top")};
	int arNVerAlign[] = {-1,0,1};
	PropString sVerAlign(2,sArVerAlign,T("Vertical alignment"),1);
	int nVerAlign = arNVerAlign[sArVerAlign.find(sVerAlign,0)];

	PropDouble dRotation(2,0,T("Rotation angle"));
	
	

	//varying width other zones
	PropDouble dMillWidth2(5,0, T("Width Milling") + " " + T("Zone") + " (2/-2)");
	PropDouble dMillWidth3(6,0, T("Width Milling") + " " + T("Zone") + " (3/-3)");
	PropDouble dMillWidth4(7,0, T("Width Milling") + " " + T("Zone") + " (4/-4)");
	PropDouble dMillWidth5(8,0, T("Width Milling") + " " + T("Zone") + " (5/-5)");
	double dAllMillWidth[] = {0, dMillWidth2,dMillWidth3,dMillWidth4,dMillWidth5};

	//Rabbet
	String sArNY[] = {T("No"), T("Yes")};
	PropString sRabbet(0,sArNY ,T("With")+" "+T("Rabbet") + " (1/-1)",1);		
	PropDouble dMillingWidth(3,U(10),T("Width Rabbet"));
	PropDouble dMillingDepth(4,U(8),T("Depth Rabbet"));	


	//CNC
	String sArTurn[]= {T("Against course"),T("With course")};
	int nArTurn[]={_kTurnAgainstCourse, _kTurnWithCourse};
	PropString sTurn(3,sArTurn,T("Turning direction"));
	int nTurn = nArTurn[sArTurn.find(sTurn,0)];

	int nArOShoot[]={_kNoOverShoot, _kOverShoot};
	PropString sOShoot(4,sArNY ,T("Overshoot") + " (1/-1)",0);
	int nOShoot = nArOShoot[sArNY.find(sOShoot,0)];

	int nArVacuum[]={_kNo, _kYes};
	PropString sVacuum(5,sArNY,T("Vacuum"),1);
	int nVacuum = nArVacuum[sArNY.find(sVacuum,1)];

	PropString sCompleteMill(6,sArNY,T("complete milling")+ " (1/-1)",0);
	double dCompleteMillOffset = U(0);
	if (sCompleteMill == sArNY[0])
		dCompleteMillOffset = U(30);

		
	PropInt nTI1(1,0,T("Tooling index") + " 1");
	PropInt nTI2(2,0,T("Tooling index") + " 2");
	PropInt nTI3(3,0,T("Tooling index") + " 3");
	PropInt nTI4(4,0,T("Tooling index") + " 4");
	PropInt nTI5(5,0,T("Tooling index") + " 5");

	
	PropString sDesc(10, "", T("Description"));	
	int nAllToolingIndex	[] = {nTI1, nTI2, nTI3, nTI4, nTI5};	

	PropString sDimStyle(7,_DimStyles,T("Dimstyle"));
	PropInt nColor (6,171,T("Color"));

// bOnInsert
	if(_bOnInsert){
		_Element.append(getElement());
		_Pt0 = getPoint(T("select insertion point"));
		nZone.setReadOnly(TRUE);
		showDialog();
		nZone.setReadOnly(FALSE);
		// preset zone to outmost of selected side
		int nIsOnIcon= nArOnIcon[sArSide.find(sSide,0)];
		for (int i = 1; i < 6; i++)
			if (_Element[0].zone(nIsOnIcon * i)	.dH() > 0)
				nZone.set(i);		
		return;
	}

// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(171);

// set height for round type
	if (nShape > 0)
		dHeight.set(dWidth);

// setReadOnly for non rabbet
	if (sRabbet == sArNY[0]){
		dMillingWidth.setReadOnly(TRUE);
		dMillingDepth.setReadOnly(TRUE);
	}
	else{
		dMillingWidth.setReadOnly(FALSE);
		dMillingDepth.setReadOnly(FALSE);
	}
	
// erase Conditions
	if (dWidth == 0 || dHeight == 0)
		eraseInstance();	
	
// declare standards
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
	
	int nZn = nZone * nOnIcon;
	
//relocate __Pt0
	_Pt0 = _Pt0 - vz * vz.dotProduct(_Pt0 - el.zone(nZn).ptOrg() );
	CoordSys csTrans;
	csTrans.setToTranslation(vx * 0.5 * dWidth * nHorAlign + vy * 0.5 * dHeight * nVerAlign);
	CoordSys csRot;
	csRot.setToRotation( dRotation, vz ,_Pt0);

// publish dimpoints
	Point3d ptDim0, ptDim1;
	ptDim0 = _Pt0 - 0.5 * (vx * dWidth + vy * dHeight);
	ptDim1 = _Pt0 + 0.5 * (vx * dWidth + vy * dHeight);
	ptDim0.transformBy(csRot);
	ptDim0.transformBy(csTrans);
	ptDim1.transformBy(csRot);
	ptDim1.transformBy(csTrans);
	ptDim0.vis(1);
	ptDim1.vis(1);
	if (nShape == 0)
	{
		_Map.setPoint3d("ptExtraDim0", ptDim0);	
		_Map.setPoint3d("ptExtraDim1", ptDim1);	
	}
	else// remove points
	{
		_Map.removeAt(_Map.indexAt("ptExtraDim0"), TRUE);
		_Map.removeAt(_Map.indexAt("ptExtraDim1"), TRUE);					
	}
	

// collect sheets
	Sheet sh[] = el.sheet();


	
//create elemTools
	//noNail
	for (int i = 0; i < 5; i++){	
		if (el.zone((i+1)*nOnIcon).dH()>0){
			PLine pl(vz * nOnIcon);
			double dMyWidth, dMyHeight;
			dMyWidth = 0.5 * dWidth + dAllMillWidth[i];
			dMyHeight= 0.5 * dHeight + dAllMillWidth[i];	
			if(nShape == 1)
				dMyHeight = dMyWidth;
			if (i==0){
				dMyWidth = dMyWidth +  dMillingWidth;	
				dMyHeight = dMyHeight +  dMillingWidth;	
			}	
			pl.addVertex(_Pt0 - vx * dMyWidth  - vy * dMyHeight);
			pl.addVertex(_Pt0 - vx * dMyWidth  + vy * dMyHeight);
			pl.addVertex(_Pt0 + vx * dMyWidth  + vy * dMyHeight);
			pl.addVertex(_Pt0 + vx * dMyWidth  - vy * dMyHeight);					
			pl.close();

			pl.transformBy(csRot);
			pl.transformBy(csTrans);
			el.addTool(ElemNoNail((i+1)*nOnIcon, pl));
			
		}
	}
		
	//Mill
	double dTotalDepth;
	for (int i = nZn * nOnIcon; i > 0; i--){
		double dZnDepth = el.zone(i*nOnIcon).dH();
		dTotalDepth = dTotalDepth + dZnDepth;
		if (dZnDepth>0 && (dAllMillWidth[i-1]>dMillingWidth || i==1)){
		
			// set overshoot for zone 1 from property
			int nMyOShoot = _kNoOverShoot;
			if (i==1)
				nMyOShoot  = nOShoot;
					
			PLine plMill(vz * nOnIcon);
			double dMyWidth, dMyHeight;
			dMyWidth = 0.5 * dWidth + dAllMillWidth[i-1];
			dMyHeight= 0.5 * dHeight + dAllMillWidth[i-1];
				
			if (nShape == 0){ // rectangular
				if (i ==1)				
					plMill.addVertex(_Pt0 - vx * dMyWidth  - vy * (dMyHeight - dCompleteMillOffset));			
				else
					plMill.addVertex(_Pt0 - vx * dMyWidth  - vy * dMyHeight);
				plMill.addVertex(_Pt0 - vx * dMyWidth  + vy * dMyHeight);
				plMill.addVertex(_Pt0 + vx * dMyWidth  + vy * dMyHeight);
				plMill.addVertex(_Pt0 + vx * dMyWidth  - vy * dMyHeight);
				if (i ==1)				
					plMill.addVertex(_Pt0 - vx * (dMyWidth  - dCompleteMillOffset) - vy * dMyHeight);			
				else
					plMill.addVertex(_Pt0 - vx * dMyWidth  - vy * dMyHeight);
			
				
				
				plMill.transformBy(csRot);				
				plMill.transformBy(csTrans);
				
				// create beamcut for visualization
				Point3d ptBc = _Pt0 + nOnIcon * vz * (el.zone(nZn).dH() + U(1));
				ptBc.vis(1);
				BeamCut bc(ptBc, vx, vy, vz * nOnIcon,  2 * dMyWidth, dHeight+ 2 * dAllMillWidth[i-1],dTotalDepth + U(1),0 ,0,-1);
				bc.transformBy(csRot);	
				bc.transformBy(csTrans);
				bc.addMeToGenBeamsIntersect(sh);
							
			}
			
			if (nShape == 1 || nShape == 2){ // round
				plMill.createCircle(_Pt0, vz * nOnIcon, dMyWidth);
				plMill.transformBy(csRot);				
				plMill.transformBy(csTrans);
			
				// create drill for visualization
				Point3d ptBc = _Pt0 + nOnIcon * vz * (el.zone(nZn).dH() + U(1));
				Drill dr(ptBc, ptBc - vz * nOnIcon * (dTotalDepth + U(2)), dMyWidth);
				//MetalPart mK(ptBc, ptBc - vz * nOnIcon * (dTotalDepth + U(2)), 0.5 * dWidth + dAllMillWidth[i-1]);
				dr.transformBy(csRot);	
				dr.transformBy(csTrans);
				dr.addMeToGenBeamsIntersect(sh);
			}
			
			if (nShape == 0 || nShape == 1){
				ElemMill elMill(nZn, plMill, dTotalDepth , nAllToolingIndex[i-1], nOnIcon, nTurn, nMyOShoot);
				elMill.setVacuum(nVacuum);
				el.addTool(elMill);	
			}
			else if (nShape == 2){
				Point3d ptDr = _Pt0 + nOnIcon * vz * (el.zone(nZn).dH());
				ptDr.vis(2);
				ptDr.transformBy(csTrans);
				ElemDrill elDrill(nZn, ptDr, -nOnIcon * vz, dTotalDepth , 2 * dMyWidth, nAllToolingIndex[i-1]);
				elDrill.setVacuum(nVacuum);
				el.addTool(elDrill);	
			}
			
		}
	}
	
	//mill rabbet
	if (sRabbet == sArNY[1] && (dMillingWidth > 0 && dMillingDepth > 0)){
		PLine plRabbet(vz * nOnIcon);
		if (nShape == 0){ // rectangular
			plRabbet.addVertex(_Pt0 - vx * (0.5 * dWidth + dMillingWidth) - vy * (0.5 * dHeight + dMillingWidth));
			plRabbet.addVertex(_Pt0 - vx * (0.5 * dWidth + dMillingWidth) + vy * (0.5 * dHeight + dMillingWidth));
			plRabbet.addVertex(_Pt0 + vx * (0.5 * dWidth + dMillingWidth) + vy * (0.5 * dHeight + dMillingWidth));
			plRabbet.addVertex(_Pt0 + vx * (0.5 * dWidth + dMillingWidth) - vy * (0.5 * dHeight + dMillingWidth));	
			plRabbet.addVertex(_Pt0 - vx * (0.5 * dWidth + dMillingWidth) - vy * (0.5 * dHeight + dMillingWidth));					
			plRabbet.transformBy(csRot);	
			plRabbet.transformBy(csTrans);
			
			
			// create beamcut for visualization
			Point3d ptBc = _Pt0  + nOnIcon * vz * (el.zone(nZn).dH() + U(1));
			BeamCut bc(ptBc, vx, vy, vz * nOnIcon, dWidth + 2 * dMillingWidth, dHeight + 2 * dMillingWidth, dTotalDepth + dMillingDepth - el.zone(nOnIcon).dH() + U(1),0 ,0,-1);
			bc.transformBy(csRot);	
			bc.transformBy(csTrans);
			bc.addMeToGenBeamsIntersect(sh);	
		}
		else if (nShape == 1 || nShape == 2){ // round
			plRabbet.createCircle(_Pt0, vz * nOnIcon, 0.5 * dWidth + dMillingWidth);		
			plRabbet.transformBy(csRot);	
			plRabbet.transformBy(csTrans);
						
			//create drill for vis	
			Point3d ptBc = _Pt0 + nOnIcon * vz * el.zone(nZn).dH();	
			Drill dr(ptBc, ptBc - vz * nOnIcon * (dTotalDepth + dMillingDepth - el.zone(nOnIcon).dH()), 0.5 * dWidth + dMillingWidth);
			dr.transformBy(csRot);	
			dr.transformBy(csTrans);
			dr.addMeToGenBeamsIntersect(sh);	
		}	
		
		if (nShape == 0 || nShape == 1){
			ElemMill elMillRabbet(nZn, plRabbet, dTotalDepth + dMillingDepth - el.zone(nOnIcon).dH() , nAllToolingIndex[0], nOnIcon, nTurn, nOShoot);
			elMillRabbet.setVacuum(nVacuum);
			el.addTool(elMillRabbet);
		}
		else if (nShape == 2){
			Point3d ptDr = _Pt0 + nOnIcon * vz * el.zone(nZn).dH();
			ptDr.transformBy(csTrans);
			ElemDrill elDrill(nZn, ptDr, -nOnIcon * vz, dTotalDepth + dMillingDepth - el.zone(nOnIcon).dH(), dWidth + 2*dMillingWidth, nAllToolingIndex[0]);
			elDrill.setVacuum(nVacuum);
			el.addTool(elDrill);	
		}		
			
			
			
	}

// assigning
	assignToElementGroup(el,TRUE,0,'E');

// deleting
	if (sh.length() == 0)
		eraseInstance();

// size text
	String sSizeTxt;
	if (nShape == 0)
	{
		String sTmp;
		sTmp.formatUnit(dWidth, sDimStyle);
		sSizeTxt = sTmp;
		sTmp.formatUnit(dHeight, sDimStyle);
		sSizeTxt = sSizeTxt + "/" + sTmp;			
	}
	else
	{
		sSizeTxt .formatUnit(dWidth, sDimStyle);
		sSizeTxt = "Ø" + sSizeTxt ;	
	}
				
//Display
	Display dp(92);//green
	Point3d ptTxt = _Pt0;
	ptTxt.transformBy(csTrans);
	ptTxt.transformBy(el.zone(nOnIcon*nZn).dH()*el.zone(nOnIcon*nZn).vecZ());
	dp.elemZone(el,0,'Z');
	dp.dimStyle(sDimStyle);
	//dp.textHeight(U(60));
	dp.addViewDirection(vz * nOnIcon);
	if (nOnIcon < 0) dp.color(4);
	if (sDesc == "")
		dp.draw(sSizeTxt ,ptTxt,vx,vy,0,0);	
	else
	{
		dp.draw(sDesc,ptTxt,vx,vy,0,1.5);
		dp.draw(sSizeTxt ,ptTxt,vx,vy,0,-1.5);			
	}








#End
#BeginThumbnail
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
-`H`*`"@`H`*`"@#_V0``
`

#End
