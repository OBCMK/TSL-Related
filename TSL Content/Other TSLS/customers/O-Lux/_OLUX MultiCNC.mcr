#Version 7
#BeginDescription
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
#MinorVersion 0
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

	
	PropString sDesc(11, "", T("Description"));	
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
				
//Display
	Display dp(92);//green
	Point3d ptTxt = _Pt0;
	ptTxt.transformBy(csTrans);
	dp.elemZone(el,0,'Z');
	dp.textHeight(U(60));
	dp.addViewDirection(-vz * nOnIcon);
	if (nOnIcon < 0) dp.color(4);
	dp.draw(sDesc,ptTxt,vx,vy,0,0);





#End
#BeginThumbnail

#End
