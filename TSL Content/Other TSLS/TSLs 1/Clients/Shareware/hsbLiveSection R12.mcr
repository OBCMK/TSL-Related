#Version 8
#BeginDescription
/// Version 4.2   14.04.2010   th@hsbCAD.de
/// irrelevant entities are removed from selection set




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 4
#MinorVersion 2
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl creates a live section to a set of entities
/// </summary>

/// <insert Lang=de>
/// Select two points on the section line, select the entities to dispaly and click on the insertion point
/// </insert>

/// History
/// Version 4.2   14.04.2010   th@hsbCAD.de
/// irrelevant entities are removed from selection set
/// Version 4.1   18.03.2010   th@hsbCAD.de
/// important bugfix for multiple section entities II
/// Version 4.0   18.03.2010   th@hsbCAD.de
/// important bugfix for multiple section entities
/// Version 3.9   20.02.2009   th@hsbCAD.de
/// If the color -2 is selcted the projected reference line will not be shown in the section
/// Version 3.8   15.01.2009   kr@hsb-cad.com
/// EN   Dimension and blockreference entities added to the exclusion list for stability.
/// Version 3.7   23.04.2008   th@hsbCAD.de
/// DE   es können nun mehrere Objekte gleichzeitig dem SChnitt hinzugefügt werden
/// EN   multiple entities can be appended as one selection set
/// Version 3.6   04.12.2007   th@hsbCAD.de
/// DE   schattierte Darstellung der Positionsnummern deaktiviert, wenn Hintergrundfarbe = -1
/// EN   shaded posnums deactivated if color behind section line is set to -1
/// Version 3.5   28.06.2007   th@hsbCAD.de
/// DE bugFix die Projection verdeckter Linien von Objekten hinter der Schnittlinie 
///    wurde korrigiert
/// 
/// EN bugFix hiddenline projection of entities behinde section line
/// Version 3.4   15.05.2007   th@hsbCAD.de
///    - bugFix Meter
/// Version 3.3   06.07.2006   th@hsbCAD.de
///    - TSL Name Nagelverbindung Groß/Kleinschreibung unabhängig
/// Version 3.2   05.05.2006   th@hsbCAD.de
/// -   Nagelverbindung nicht richtungsabhängig
/// Version 3.1   04.05.2006   th@hsbCAD.de
/// DE - es ist nun möglich auch nachträglich beliebige Objekte dem Schnitt hinzuzufügen
///    - Kontextmenü 'Benutzerdefiniert -> Objekt hinzufügen'
/// EN - it's now possible to add an entity to the section after insert
///    - select context entry 'Custom -> Add Entity'
/// Version 3.0   08.04.2006   th@hsbCAD.de
///    - Nagelverbindung wird erkannt
/// Version 2.9   24.02.2006   th@hsbCAD.de
///    - Standardfarbe für hsbDachflächen-Fenster = 254
/// Version 2.8   17.02.2006   th@hsbCAD.de
///    - Datenexport hsbKamin ergänzt
/// Version 2.7   16.02.2006   th@hsbCAD.de
///    - Standardfarbe für ADT-Wände = 254
/// Version 2.6   16.02.2006   th@hsbCAD.de
///    - Farberkennung für TSL's mit der Eigenschaft 'Farbe' ergänzt
/// Version 2.5   08.02.2006   th@hsbCAD.de
///    - Schnittdarstellung wird auch bei längeren Bauteilen auf Schnittlinienlänge begrenzt
/// Version 2.4   07.02.2006   th@hsbCAD.de
///    - Erweiterung Bemassungs-Interface
/// Version 2.3   07.02.2006   th@hsbCAD.de
/// Version 2.2   03.02.2006   th@hsbCAD.de
/// Version 2.1   02.02.2006   th@hsbCAD.de
/// DE
///    - neue Option 'verdeckte Objekte bemassen'
///      diese Option veröffentlicht auch Bemassungspunkte die nicht unmittelbar
///      auf der Projektion der Schnittlinie liegen. Hinweis: bei großen Schnitttiefen
///      und einem umfangreichen Auswahsatz kann dies zu einer längeren Berechungs-
///      zeit führen.
/// EN
///    - new option 'Add dimension of hidden objects'
///      dimpoints of hidden objects will be published, can cause
///      longer calculation time on large selectionsets
/// Version 2.0   12.01.2006   th@hsbCAD.de
/// DE
///    - Bauteilname wird für Satelliten-TSL's veröffentlicht
/// EN
///    - timber name published for slave tsl's
/// Version 1.9   03.11.2005   th@hsbCAD.de
/// DE
///    - Dachneigungssymbol richtet sich nach Dachneigung aus
///    - bugFix Indizes
/// EN
///    - Roofsymbol aligns with roof
///    - bugFixes
///    EN
/// Version 1.8   31.10.2005   th@hsbCAD.de
/// DE
///    - Brüstungs/Sturzhöhe wird relativ zur nächsten gültigen OK RFB angezeigt
///    - neue Option 'Dachneigung anzeigen'
///    - Option 'Positionsnummern zeigen' nur gültig für Stäbe
/// EN
///    - 'Sill/Header Elevation' is now shown relative to next valid floor height
///    - option to show height of horizontal beams modified
///    - new option 'Show Roof Angle' will show the angle and/or roof pitch
///    - option 'PosNum' enables visibility of posnum (beams only)
/// Version 1.7   31.10.2005   th@hsbCAD.de
/// DE
///    - hsbRaster wird unterstützt. Neue option 'Raster zeigen'
/// EN
///    - the hsbGrid will be supported. Grid display will be in the section drawing ,
///      if selected in the selection set. New option 'show Grid'
/// Version 1.6   31.10.2005   th@hsbCAD.de
/// DE
///    - bugFix: Darstellung Höhe UK Decke
///    - neue Option 'Referenzhöhe Pfettenbeschriftung' für neue Option 'Pfettenhöhe anzeigen'
///    - neue Option 'Pfettenhöhe anzeigen' zeigt OK Pfette an, wenn der Stab senkrecht zur
///      Schnittlinie verläuft     
///    - neue Option 'UK/OK Brüstung/Sturz darstellen'  
/// EN
///    - bugFix: Height of Ceilingline
///    - new option 'Roof Reference Height' defines Z-Reference for display of new option
///      'Show Plate Elevation'
///    - new option ' Show Elevation Sill/Header' will display the elevation to the
///      next lower baseline relative to top/bottom face of beams with beamtype sill/header
///    - new option ' Show Elevation Plate' will display the elevation to the
///      next roof baseline relative to top face of beams if the beamaxis is 
///      perpendicular to the section line
/// Version 1.5   26.10.2005   th@hsbCAD.de
/// DE
///    - neue Optionen 'OK RFB, OK FFB, UK Decke' für bis zu 3 Geschosse
///    - neue Option 'Höhe horizontale Stäbe anzeigen'
/// EN
///    - new options to display the height of floor, finished floor and ceiling height
///    - new option to show height of horizontal beams
/// Version 1.4   25.10.2005   th@hsbCAD.de
/// DE
///    - Positionsnummern werden auf Überlagerungen geprüft (10 Iterationen)
/// EN
///    - collision check of posnums (10 iterations)
/// Version 1.3   24.10.2005   th@hsbCAD.de
/// EN
///    - new option 'PosNum' enables visibility of posnum (beams, sheets, elements only)
/// D
///    - neue Option 'Positionsnummer' ermöglicht die Darstellung der Positionsnummer im
///      Schnitt
/// Version 1.2   18.07.2005   th@hsbCAD.de
/// EN
///    - drawing order enhanced
/// DE
///    - Zeichnungsreihenfolge verbessert
/// Version 1.1   11.07.2005   th@hsbCAD.de
/// EN
///    - section now possible with any object which has a volume body
///    - display of hidden lines enhanced
///    - hidden lines use linetype 'HIDDEN'
///    - default of hiddenline projection is off (color -1)
/// DE
///    - Schnitte durch beliebige Objekte m
// basics and props
	U(1,"mm");
	double dEps = U(.1);
	//setExecutionLoops(2);
	PropDouble dSectionHeight(0,U(10000),T("Section Height"));
	PropDouble dSectionHeightBelow(17,U(10000),T("Section Height below Section Line"));
	PropDouble dSectionDepth(2,U(1000),T("Section Depth"));
	String sArNY[] = {T("No"), T("Yes")};
	String sArView[] = {T("Left"), T("Right")};
	PropString sView(3, sArView, T("View Direction"));
	PropString sShowSectionVolume(1, sArNY, T("Show Section Body"));

	PropString sCollectDimBack(7, sArNY, T("Add dimension of hidden objects"));
	int nCollectDimBack = sArNY.find(sCollectDimBack);

	
	String sArShowPosNum[] = {T("Do not show"), T("Show PosNum"), T("Show PosNum and Text")};
	PropString sShowPosNum(5, sArShowPosNum, T("Show PosNum"),1);
	int nShowPosNum = sArShowPosNum.find(sShowPosNum);

	PropString sSillHeaderElevation(13, sArNY, T("Show Sill/Header Elevation"),1);
	int nSillHeaderElevation = sArNY.find(sSillHeaderElevation);

	PropString sPlateElevation(14, sArNY, T("Show Plate Elevation"),1);
	int nPlateElevation = sArNY.find(sPlateElevation);

	PropString sGrid(15, sArNY, T("Show Grid"));
	int nGrid = sArNY.find(sGrid);

	String sArRoofAngle[] = {T("Do not show"), T("Roof Angle"), T("Roof Pitch"), T("Both") };
	PropString sRoofAngle(16, sArRoofAngle, T("Show Angle"),2);
	int nRoofAngle = sArRoofAngle.find(sRoofAngle);

					
	String sArShowHeightHorizontals[] = {T("Do not show"), T("Perpendicular to Section Line"),T("Parallel to Section Line"), T("Both")};
	PropString sShowHeightHorizontals(6, sArShowHeightHorizontals, T("Show Section Height of Horizontal Beams"),2);
	int nShowHeightHorizontals = sArShowHeightHorizontals.find(sShowHeightHorizontals);
	
	PropString sViewNr(4, "A", T("View Number"));
	PropDouble dScale(1,1,T("Scale of Symbol"));

	//	
	PropDouble dBL1(3, 0, T("Floor Height") + " 1");	
	PropDouble dFL1(4, 0, T("Floor Finished Height") + " 1");
	PropDouble dCL1(5, 0, T("Ceiling Height") + " 1");
	PropDouble dBL2(6, 0, T("Floor Height") + " 2");	
	PropDouble dFL2(7, 0, T("Floor Finished Height") + " 2");
	PropDouble dCL2(8, 0, T("Ceiling Height") + " 2");
	PropDouble dBL3(9, 0, T("Floor Height") + " 3");	
	PropDouble dFL3(10, 0, T("Floor Finished Height") + " 3");
	PropDouble dCL3(11, 0, T("Ceiling Height") + " 3");
	
	PropDouble dRL(12, 0, T("Roof Reference Height"));
	double dAllBL[] = {dBL1, dBL2, dBL3};
	double dAllFL[] = {dFL1, dFL2, dFL3};
	double dAllCL[] = {dCL1, dCL2, dCL3};
	PropInt nColorFloorLines (3,2,T("Color") + " " + T("Floorlines"));
	
					
	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));		
	//PropString sLineType(2,"gestrichelt",T("Linetype")+ " " +  T("Hidden Lines"));
	PropInt nColor (0,145,T("Color"));
	PropInt nColorEdges (2,253,T("Color")+ " " +  T("behind Section") + " " + T("(-1 = invisible)"));	
	PropInt nColorHiddenEdges (1,-1,T("Color") + " " +  T("Hidden Lines") + " " + T("(-1 = invisible)"));
	

	int nShowDpTxt = nShowPosNum + nSillHeaderElevation + nPlateElevation + nShowHeightHorizontals  ;
			
// on insert (wird nur ausgef?rt wenn das TSL manuell ausgef?rt wird und nicht als Subfunktion aufgerufen wird)
	if (_bOnInsert){
		showDialog();
		
	// get section line
		_PtG.append(getPoint(T("Select first point of section line")));
		Point3d ptLast = _PtG[0];
		while (_PtG.length() < 2) {
			PrPoint ssP2("\n" + T("Select second point of section line"),ptLast);
			if (ssP2.go()==_kOk) { // do the actual query
		      ptLast = ssP2.value(); // retrieve the selected point
		      _PtG.append(ptLast); // append the selected points to the list of grippoints _PtG
		  	}
	  		else  // no proper selection
	     		break; // out of infinite while
		}
	//get sset	
	String sExcludeList[] = {"HSBEELEMENTSAW", "HSB_ESURFACEDRILL","TEXT", "LWPOLYLINE", "CIRCLE", "AEC_DIMENSION_GROUP", "DIMENSION", "INSERT"};
		PrEntity sset(T("Select Entities"), Entity());
  		if (sset.go()){
			Entity ents[0];
    		ents = sset.set();
			for (int i = 0; i < ents.length(); i++)
			{
				TslInst tsl = (TslInst)ents[i];
				if (((tsl.bIsValid() && tsl.scriptName() == scriptName()) || ents[i].realBody().volume() < pow(dEps,3)) && 
					!(ents[i].bIsKindOf(ERoofPlane()) || ents[i].bIsKindOf(Grid())))
					continue;	
				//reportNotice("\n" + sExcludeList.find(ents[i].typeDxfName()));
				if (sExcludeList.find(ents[i].typeDxfName()) < 0)
				{
					_Entity.append(ents[i]);
				}
			}
		}		

		_Pt0.setToAverage(_PtG);
		_PtG.append(getPoint(T("Select insertion point of section")));
		
		// view direction
		Vector3d vx, vy;
		vx = _PtG[1] - _PtG[0];
		vx.normalize();
		vy = _ZW.crossProduct(vx);	
		if (sView == sArView[1])
			vy = -vy;
		
		_PtG.append(_PtG[0] + vy * dSectionDepth);

		return;
	}

// restrict color index
/*	if (nColor > 255 || nColor < -1) nColor.set(145);
	if (nColorHiddenEdges > 255 || nColorHiddenEdges < -1) nColorHiddenEdges.set(251);
	if (nColorEdges > 255 || nColorEdges < -1) nColorEdges.set(253);
	if (nColorFloorLines > 255 || nColorFloorLines < -1) nColorFloorLines .set(2);	
*/	
	
// restrict depth
	if (dSectionDepth == 0) dSectionDepth.set(U(1000));

// reposition grips
	if(_PtG.length() < 4){
		eraseInstance();
		return;	
	}
	_PtG[1] = _PtG[1] - _ZW * _ZW.dotProduct(_PtG[1] - _PtG[0]);
	_PtG[3] = _PtG[3] - _ZW * _ZW.dotProduct(_PtG[3] - _PtG[0]);
	double dSectionLength = Vector3d(_PtG[1] - _PtG[0]).length();


// add triggers
	String sTrigger[] = {T("Add Entities")};
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);

// trigger
	//trigger 0
	if (_bOnRecalc && _kExecuteKey==sTrigger[0]) {
		PrEntity ssE(T("|Select Entities|"));
		Entity ents[0];
		if (ssE.go())
			ents =  ssE.set();
		
		for (int i=0;i<ents.length();i++)
		{
		// exclude live section tsl's or non volume ents
			TslInst tsl = (TslInst)ents[i];
			if (((tsl.bIsValid() && tsl.scriptName() == scriptName()) || ents[i].realBody().volume() < pow(dEps,3)) && 
				!(ents[i].bIsKindOf(ERoofPlane()) || ents[i].bIsKindOf(Grid())))
				continue;	
		// append others
			_Entity.append(ents[i]);
		}	
	}

	
// Display
	Display dp(nColor);
	dp.dimStyle(sDimStyle);
	//dp.addViewDirection(_ZW);
	//dp.draw(scriptName(), _Pt0, _XW, _YW,0,0,_kDeviceX);
	
// section pline
	PLine pl0;
	pl0.addVertex(_PtG[0]);
	pl0.addVertex(_PtG[1]);
	Display dpPlan(1);
	//dpPlan.addViewDirection(vy);
	dpPlan.lineType("Strichpunkt");
	dpPlan.draw(pl0);	

// view direction
	Vector3d vx, vy, vz;
	vx = _PtG[1] - _PtG[0];
	vx.normalize();
	vy = _ZW.crossProduct(vx);	
	vz = _ZW;	
	vy.vis(_Pt0,2);
	
// set transformation
	CoordSys csTrans;
	Vector3d vxTrans, vyTrans, vzTrans;
	vxTrans = _XW;
	vyTrans = _YW;
	vzTrans = _ZW;
	csTrans.setToAlignCoordSys(_PtG[0], vx, vy, vz, _PtG[2], vxTrans , -vzTrans , vyTrans );	
	if (sView == sArView[1]){
		vy = -vy;
		csTrans.setToAlignCoordSys(_PtG[1], vx, vy, vz, _PtG[2], -vxTrans , -vzTrans , vyTrans );
	}
	
	_Pt0 = (_PtG[0] + _PtG[1])/2;
	
// sectiondepth changed by grip
	if (_kNameLastChangedProp == "_PtG3"){
		double dNewDepth = vy.dotProduct(_PtG[3] - _PtG[0]);
		if (dNewDepth < 0){
			vy = -vy;
			if (sView == sArView[0])
				sView.set(sArView[1]);
			else
				sView.set(sArView[0]);
			dNewDepth = -dNewDepth;
		}
		else if(dNewDepth == 0) // make sure there is always a depth
			dNewDepth = U(1000); 
		dSectionDepth.set(dNewDepth);
	}
	
// sectiondepth changed by value
	else if (_kNameLastChangedProp == T("Section Depth")){
		double dNewDepth = dSectionDepth;
		if (dNewDepth < 0){
			if (sView == sArView[0])
				sView.set(sArView[1]);
			else
				sView.set(sArView[0]);
			vy = -vy;	
			dSectionDepth.set(-dNewDepth);
		}
		_PtG[3] = _PtG[0] + vy * dSectionDepth;		
	}	
			
	PLine plView;
	double dSymbol = dScale * U(300);
	plView.addVertex(_PtG[1] - (vx + vy) * dSymbol);
	plView.addVertex(_PtG[1]);
	plView.addVertex(_PtG[1] + (vx - vy) * dSymbol);	
	plView.addVertex(_PtG[1] - (vx + vy) * dSymbol);			
	plView.close();
	PlaneProfile ppView(plView);
	PLine plCirc;
	plCirc.createCircle(_PtG[1] - vy * dSymbol  , _ZW, dSymbol * 0.7 );	
	ppView.subtractProfile(PlaneProfile(plCirc));
	dpPlan.draw(plCirc);
	dpPlan.draw(ppView,_kDrawFilled);
	dpPlan.textHeight(dSymbol/2);
	dpPlan.draw(sViewNr, _PtG[1] - vy * dSymbol, vx, vy, 0,0);
	
	CoordSys csView;
	csView.setToTranslation(- vx * dSectionLength);
	ppView.transformBy(csView);
	plCirc.transformBy(csView);
	dpPlan.draw(ppView,_kDrawFilled);	
	dpPlan.draw(plCirc);	
	dpPlan.draw(sViewNr, _PtG[0] - vy * dSymbol, vx, vy, 0,0);		


 

//store in arrays
	// append also beams and sheets which have being added by hsb_linktools
	for (int i = 0; i < _Beam.length(); i++){
		Entity entBm = _Beam[i];
		if (_Entity.find(entBm ,0) == 0)
			_Entity.append((Entity)_Beam[i]);
	}
	for (int i = 0; i < _Sheet.length(); i++){
		Entity entSh = _Sheet[i];	
		if (_Entity.find(entSh ,0) == 0)			
			_Entity.append((Entity)_Sheet[i]);
	}
	
// set dependency and collect grid and eroofplanes
	ERoofPlane er[0];
	Grid gr[0];
	for (int i = _Entity.length()-1; i >=0; i--){
		Entity ent= _Entity[i]; 
		Grid grTry = (Grid)ent;
		if (grTry.bIsValid())
			gr.append(grTry);
		ERoofPlane erTry = (ERoofPlane)ent;
		if (erTry.bIsValid())
			er.append(erTry);		
		
		// remove all non solids and section tsl's, except grids and roofplanes
		if ((ent.bIsKindOf(TslInst())|| ent.realBody().volume() < pow(dEps,3)) && !(erTry.bIsValid() || grTry.bIsValid() ))
		{
			TslInst tsl = (TslInst)ent;
			if ((tsl.bIsValid() && tsl.scriptName() == scriptName()) || ent.realBody().volume() < pow(dEps,3))
			{
				reportNotice("\n" + T("|Entity|") + " "  + _Entity[i].typeDxfName() + " " + T("|is of an invalid type or irrelevant for section display. It is removed from selection set|"));
				_Entity.removeAt(i);
				continue;		
			}
		}
		setDependencyOnEntity(_Entity[i]);

	}


//ROOF
	Point3d ptErSymbol;
	if(nRoofAngle >0){
		for (int e = 0; e < er.length(); e++){
			
			if (er[e].coordSys().vecX().isPerpendicularTo(vx))
			{
				
				
				// project plEnvelope to XY-World Plane
				PLine plEr = er[e].plEnvelope();
				plEr.projectPointsToPlane(Plane(_Pt0, _ZW), _ZW);
				plEr.vis(3);
				Point3d ptInts[0];
				ptInts = plEr.intersectPoints(_Pt0, vx);
				int bErIsValid = FALSE;
				for (int p = 0; p < ptInts.length(); p++){
					double dDist0 = vx.dotProduct(ptInts[p]-_PtG[0]);
					double dDist1 = vx.dotProduct(ptInts[p]-_PtG[1]);	
					if (dDist0 >= 0 && dDist1 <= 0){
						bErIsValid = TRUE;
						break;
						
					}
				}// next p
				
				if (bErIsValid && nRoofAngle!= 0){
					dp.color(er[e].color());
					//get pitch
					double dAngle = er[e].coordSys().vecY().angleTo(_ZW);
					String sAngle;
					sAngle.formatUnit((90 -dAngle),2,1);
					sAngle = sAngle  + "°";
					double dPitch = U(10)/tan(dAngle);	
					String sPitch;
					sPitch.formatUnit(dPitch,2);
					//calculate location of symbol display
					Point3d ptEr = _Pt0;
					ptEr = ptEr.projectPoint(Plane(er[e].coordSys().ptOrg(), er[e].coordSys().vecZ()),0);
					
					ptInts = er[e].plEnvelope().intersectPoints(ptEr,er[e].coordSys().vecY() );
					
					PLine plDpRoof(_ZW);
					for (int p = 0; p < ptInts.length(); p++)
						plDpRoof.addVertex(ptInts[p]);
					plDpRoof.transformBy(csTrans);
					dp.draw(plDpRoof);
					
					
					ptEr.setToAverage(ptInts);
					ptEr = ptEr + er[e].coordSys().vecZ() * U(300);
					ptEr.transformBy(csTrans);
					ptEr.vis(1);
					
					// store last symbol point for roof dim location
					ptErSymbol = ptEr;
					
					int nFlipSymbolDir = 1;
					if (er[e].coordSys().vecY().dotProduct(vx) < 0)
						nFlipSymbolDir = -nFlipSymbolDir;
					PLine plErSym(_ZW);
					double dDpFactor = dp.textLengthForStyle("O" ,sDimStyle);
					plErSym.addVertex(ptEr - nFlipSymbolDir  * _XW * U(5) * dDpFactor );
					plErSym.addVertex(ptEr + nFlipSymbolDir  * _XW * U(5) * dDpFactor );
					plErSym.addVertex(ptEr + dDpFactor * (nFlipSymbolDir  * _XW * U(5)  + _YW * dPitch));
					plErSym.close();
					dp.draw(plErSym);
					
					// show pitch
					if (nRoofAngle == 2 || nRoofAngle == 3){
						dp.draw("10", ptEr, _XW, _YW, 0, -1.5);
						dp.draw(sPitch, ptEr + dDpFactor * (nFlipSymbolDir * _XW * U(5)  + 0.5 * _YW * dPitch), _XW, _YW, nFlipSymbolDir  * 1.5, 0);					
					}
					
					// show angle
					if (nRoofAngle == 1 || nRoofAngle == 3){
				
						PLine plAngle(_ZW);
						Point3d ptAngle = ptEr - nFlipSymbolDir  * _XW  * dDpFactor;
						CoordSys csRot;					
						csRot.setToRotation(-2 , _ZW, ptEr  - _XW * U(5) * dDpFactor);
						ptAngle.transformBy(csRot);										
						plAngle.addVertex(ptAngle );
						csRot.setToRotation(90 - dAngle + 4, _ZW, ptEr  - _XW * U(5) * dDpFactor);
						ptAngle.transformBy(csRot);
						plAngle.addVertex(ptAngle, nFlipSymbolDir *(tan(90 - dAngle)/4) );
						dp.draw(plAngle);
						dp.draw(sAngle, ptAngle, _XW, _YW, -nFlipSymbolDir, 1);
					}
				}
			}// end if
		}// next e
	dp.color(nColor);
	}//END show roofangle

//GRID do for all grids	
	if (nGrid ){
		for (int i = 0; i < gr.length(); i++){
			Point3d ptGr[0];
			ptGr = gr[i].intersectPoints(Line(_Pt0,vx),vx);
			
			if (_PtG.length() < 5 + gr.length())
				_PtG.append(_PtG[2] - _YW * U(500) * (i+1));	
			
			// relocate
			_PtG[4+i] = _PtG[4+i] - _XW * _XW.dotProduct(_PtG[4+i]-_PtG[2]);
			_PtG[4+i] = _PtG[4+i] - _ZW * _ZW.dotProduct(_PtG[4+i]-_PtG[2]);		
			
			// loop over all grid intersections...
			for (int p = 0; p < ptGr.length(); p++){
				double dDist0 = vx.dotProduct(ptGr[p]-_PtG[0]);
				double dDist1 = vx.dotProduct(ptGr[p]-_PtG[1]);		
				//... but use only the ones within range of the section	
				if (dDist0 >= 0 && dDist1 <= 0){
					Point3d ptGrTrans = ptGr[p];
					ptGrTrans.transformBy(csTrans);
					ptGrTrans =  ptGrTrans  - _YW * _YW.dotProduct(ptGrTrans - _PtG[4+i]); 
					String sGridTxt = gr[i].coordinate(ptGr[p], vx);
					dp.draw(sGridTxt , ptGrTrans, _XW, _YW, 0, 0);
					PLine plGridCircle;
					
					// draw circle around grid desc
					double dCircDiam = dp.textLengthForStyle(sGridTxt ,sDimStyle);
					if (dp.textHeightForStyle(sGridTxt ,sDimStyle) > dCircDiam)
						dCircDiam = dp.textHeightForStyle(sGridTxt ,sDimStyle);
					plGridCircle.createCircle(ptGrTrans, _ZW, dCircDiam );
					dp.draw(plGridCircle);
					
					// draw ref line
					PLine plRef(ptGrTrans +  _YW * dCircDiam, ptGrTrans + 3 * _YW * dCircDiam);
					dp.draw(plRef);
					
					
				}// end if valid point
			}// next p
		}// next grid	
	}// END show grid
	

//ELEMENT  do for selected elements
	for (int i = 0; i < _Element.length(); i++){
		Element el = _Element[i];
		if (_bOnElementConstructed){
			GenBeam gb[] = el.genBeam();
			for (int j = 0; j < gb.length(); j++)
				_Entity.append((Entity)gb[j]);
		}
		PLine plOl = el.plOutlineWall();
		plOl.transformBy(vz * vz.dotProduct(_PtG[0] - el.coordSys().ptOrg()));
		plOl.vis(1);
		//ptElX.append(plOl.intersectPoints(_PtG[0], vx));
		//ptElY.append(el.plEnvelope().intersectPoints(_PtG[0], vz));
		Opening op[0];
		op = el.opening();

		for (int o = 0; o < op.length(); o++){	
			Entity entOp = (Entity)op[o];
			if (_Entity.find(entOp ,0) == 0)
				_Entity.append(entOp);	
		}
	}



//intersection of beams and sheets

	//draw projected section line
	pl0.transformBy(csTrans);
	if (nColor>-2)
		dp.draw(pl0);
	else
		dp.color(1);	
	dp.draw(sViewNr + "-" + sViewNr, _PtG[2], _XW,_YW, 0, -3);
	
	dp.color(nColorFloorLines);
	dpPlan.lineType("DASHEDX2");
	Point3d ptTxt = _PtG[2];
	for (int i = 0; i < dAllBL.length();i++)	
		if (dAllBL[i]!=0 || dAllFL[i] !=0 || dAllCL[i] !=0){
			pl0.transformBy(dAllBL[i] * _YW);
			dp.draw(pl0);
			pl0.transformBy((dAllFL[i]) * _YW);
			dp.draw(pl0);
			pl0.transformBy((dAllCL[i] - dAllFL[i]) * _YW);
			dp.draw(pl0);
			pl0.transformBy(-(dAllCL[i]+dAllBL[i]) * _YW);
			
			ptTxt.transformBy(dAllBL[i] * _YW);
			dp.draw(T("BL") + (i+1) + " " + dAllBL[i], ptTxt , _XW,_YW, 1, 1.1);
			ptTxt.transformBy(dAllFL[i] * _YW);
			dp.draw(T("FL") + (i+1) + " " + dAllFL[i], ptTxt , _XW,_YW, 1, 1.1);
			ptTxt.transformBy((dAllCL[i] - dAllFL[i]) * _YW);
			dp.draw(T("CL") + (i+1) + " " + dAllCL[i], ptTxt , _XW,_YW, 1, 1.1);	
			ptTxt.transformBy(-(dAllCL[i]+dAllBL[i]) * _YW);					
		}
	
	Body bdSectionFace(_Pt0 - vz * dSectionHeightBelow, vx, vy, vz,dSectionLength , U(.1), dSectionHeight + dSectionHeightBelow, 0,1,1);//
	bdSectionFace.transformBy(vx * U(10000));
	bdSectionFace.vis(6);
	bdSectionFace.transformBy(-vx * U(10000));
	_Pt0.vis(3);
	Body bdSectionBack(_Pt0 - vz * dSectionHeightBelow, vx, vy, vz,dSectionLength , dSectionDepth, dSectionHeight + dSectionHeightBelow, 0,1,1);
	bdSectionBack.vis(2);
	if (sShowSectionVolume == sArNY[1])
		dpPlan.draw(bdSectionBack);
	

	Body bdBack, bdFront;
	
	
	Point3d ptX[0], ptY[0];
	String sTypeOfPtX[0],sTypeOfPtY[0];
	int nMapCnt = 0;
	_Map = Map();
	
	
// store eroofplane in map
	int nNumValidErp =0;
	for (int e = 0; e < er.length(); e++)
	{
		if (er[e].coordSys().vecX().isPerpendicularTo(vx))
		{
			_Map.setEntity("erp"+nNumValidErp, er[e]);
			nNumValidErp++;
		}
	}	
	
// store coordsys in map
	_Map.setPoint3d("ptSymbolRoof", ptErSymbol);
	_Map.setPoint3d("ptTo", _PtG[2]);
	_Map.setVector3d("vx", vx);	
	_Map.setVector3d("vy", vy);
	_Map.setVector3d("vz", vz);
	_Map.setPoint3d("ptFrom", _PtG[0]);	
	_Map.setDouble("SectionLength", dSectionLength);	
	if (sView == sArView[1])
	{
		_Map.setPoint3d("ptFrom", _PtG[1]);	
		_Map.setPoint3d("ptFrom2", _PtG[0]);			
		_Map.setVector3d("vx", -vx);	
	}


				
					

// collect data
	PlaneProfile ppAllSections[0];
	Entity entCollection[0];
	Beam bmSect[0];
	String sEntType[0];
	int nTypeIndex[0];

	int nOrientation[0];//0=not perpendicular to ZW or not beam, 1=perp to section, 2 = parallel to section, 4=roof
	int nSectionColor[0];
	for (int i = 0; i < _Entity.length(); i++){
		Entity ent = _Entity[i];
		Body bdF;
		String sMyType = ent.typeDxfName();
		
		if (ent.bIsKindOf(GenBeam())){
			GenBeam gb = (GenBeam)ent;
			bdF = gb.realBody();
		}
		else{// entity is not of type genbeam
			if (ent.bIsKindOf(TslInst()))
			{
				TslInst tsl = (TslInst)ent;
				ent.setColor(tsl.propInt(T("Color")));
				String sThisScriptName = tsl.scriptName();
				sThisScriptName.makeUpper();
				if (sThisScriptName == "LUX-NAGELVERBINDUNG")
				{
					
					Map subMap;
					subMap = tsl.map();
					Point3d ptTsl = tsl.ptOrg();
					ptTsl.transformBy(csTrans);
					// set the transformed origin of tsl
					subMap.setPoint3d("Pt0Sect",ptTsl );
					// set the vectors of the section as map in tsl
					subMap.setVector3d("vxSect",vx );
					subMap.setVector3d("vySect",vy );
					subMap.setVector3d("vzSect",vz );					
					tsl.setMap(subMap);
					if (_bOnDebug) reportNotice("\nsetting map");
				}
								
				
				// get center point layout display of tsl (needs special tsl)
				if (tsl.map().hasPoint3d("ptLayoutCen"))
				{
					Point3d ptLayoutCen = tsl.map().getPoint3d("ptLayoutCen");
					ptLayoutCen.transformBy(csTrans);
					Map subMap;
					subMap.setPoint3d("ptLayoutCen", ptLayoutCen);
					
					// do if hsbChimney found
					if (tsl.scriptName() == "hsbKamin" || tsl.scriptName() == "hsbChimney")
					{
						subMap.setDouble("totalHeight", tsl.map().getDouble("totalHeight"));
						subMap.setDouble("headHeight", tsl.map().getDouble("headHeight"));
						subMap.setInt("headHeight", tsl.map().getInt("hasHead"));						
						if (tsl.map().getVector3d("vx").isParallelTo(vx))
						{
							subMap.setDouble("width", tsl.map().getDouble("width"));
							subMap.setDouble("depth", tsl.map().getDouble("depth"));
							subMap.setDouble("widthHead", tsl.map().getDouble("widthHead"));
							subMap.setDouble("depthHead", tsl.map().getDouble("depthHead"));
						}
						else
						{
							subMap.setDouble("width", tsl.map().getDouble("depth"));
							subMap.setDouble("depth", tsl.map().getDouble("width"));
							subMap.setDouble("widthHead", tsl.map().getDouble("depthHead"));
							subMap.setDouble("depthHead", tsl.map().getDouble("widthHead"));
						}															
					}
					_Map.setMap("hsbChimney",subMap);
				}
				
			}
			// change color for adt walls and hsb roofplane window
			else if (sMyType  == "AEC_WALL" || sMyType  == "HSB_DXF_DBSROOFPLANEWINDOW")
				ent.setColor(254);

			
			bdF = _Entity[i].realBody();
			double dGGG = bdF.volume();
		}
		bdF.transformBy(vy * U(10000));
				bdF.vis(3);
		bdF.transformBy(-vy * U(10000));
						
		if (bdF.volume() > U(2)*U(2)*U(2)){
			Body bdB = bdF;
			if (bdF.hasIntersection(bdSectionFace)){
				bdF.intersectWith(bdSectionFace);
				PlaneProfile ppSection;
				nSectionColor.append(_Entity[i].color());
				String sObjType = _Entity[i].typeName();
				sEntType.append(sObjType);				
				//ppSection = bdSection[i].getSlice(Plane(_Pt0,vy));
					double dGGG = bdF.volume();
				bdF.addTool(Cut(_Pt0, -vy));
				double dGGdG = bdF.volume();
				ppSection = bdF.extractContactFaceInPlane(Plane(_Pt0, vy), U(1));		
				ppSection.transformBy(csTrans);							
				ppAllSections.append(ppSection);
				nTypeIndex.append(-1);
				
				// get outer ring and store it's coordinates
				PLine plRings[] = ppSection.allRings();
				PLine plOuter;
				double dRingArea;
				for (int l = 0; l < plRings.length(); l++)
					if (plRings[l].area() > dRingArea)
					{
						dRingArea = plRings[l].area();
						plOuter = plRings[l];	
					}
				if (plOuter.area() > U(10))
					_Map.setPLine("plOuter"+ (nSectionColor.length()-1), plOuter);
				
				
				
				
				
				//query posnum and height

				Entity ent = _Entity[i];
				Beam bmEnt = (Beam)ent;
				Sheet shEnt = (Sheet)ent;
				Element elEnt = (Element)ent;
					
				//beam
				if (bmEnt.bIsValid()){
					bmSect.append(bmEnt);
					nTypeIndex[ppAllSections.length()-1] = bmSect.length()-1;
				}// end beam

				//sheet
				else if (shEnt.bIsValid()){
					;
				}// end sheet		
					
				//element		
				else if (elEnt.bIsValid()){
					;
				}// end element
					
				// others
				else{
					;	
				}// end others
					
				// add Entity to map and to entity collection
				_Map.setEntity("ent" + (nSectionColor.length()-1), _Entity[i]);	
				entCollection.append(_Entity[i]);
				
				// collect dim points
				Point3d ptDim[0];
				LineSeg lsX = ppSection.extentInDir(vx);
				LineSeg lsY = ppSection.extentInDir(vy);		
				ptDim.append(lsX.ptStart());
				ptDim.append(lsX.ptEnd());		
				ptDim.append(lsY.ptStart());
				ptDim.append(lsY.ptEnd());	
				String sDir = "X";	
				for (int j=0;j<4;j++){
					_Map.setPoint3d("pt" + nMapCnt,ptDim[j]);
					_Map.setString("Type" + nMapCnt, sObjType);
					_Map.setString("Dir" + nMapCnt, sDir);			
					_Map.setInt("Color" + nMapCnt, _Entity[i].color());	
					if (bmEnt.bIsValid())
						_Map.setString("Name" + nMapCnt, bmEnt.name());
					nMapCnt++;
				if (j==1)
					sDir = "Y";
				}	
				bdFront.combine(bdF);	
			}
			if (bdB.hasIntersection(bdSectionBack)){
				bdB.intersectWith(bdSectionBack);
				bdBack.combine(bdB);	//bdB
				
				// add dim points if flagged and entity not in collection
				if (nCollectDimBack && entCollection.find(_Entity[i])< 0)
				{
					PlaneProfile ppSection;
					nSectionColor.append(_Entity[i].color());
				
					// add Entity to map
					_Map.setEntity("ent" + (nSectionColor.length()-1), _Entity[i]);				
				
					String sObjType = _Entity[i].typeName();
					sEntType.append(sObjType);	
				
					bdB.transformBy(vx * U(1000));
					bdB.vis(4);
					double dBdF = bdF.volume();
					bdB.transformBy(-vx * U(1000));
				
					ppSection = bdB.extractContactFaceInPlane(Plane(_Pt0, vy), dSectionDepth);		
					ppSection.transformBy(csTrans);							
					ppAllSections.append(ppSection);
					nTypeIndex.append(-1);
					
					// get outer ring and store it's coordinates
					PLine plRings[] = ppSection.allRings();
					PLine plOuter;
					double dRingArea;
					for (int l = 0; l < plRings.length(); l++)
						if (plRings[l].area() > dRingArea)
						{
							dRingArea = plRings[l].area();
							plOuter = plRings[l];	
						}
					if (plOuter.area() > U(10))
						_Map.setPLine("plOuter"+ (nSectionColor.length()-1), plOuter);
				
				
					
					
					Entity ent = _Entity[i];	
					Beam bmEnt = (Beam)ent;	
					//beam
					if (bmEnt.bIsValid()){
						bmSect.append(bmEnt);
						nTypeIndex[ppAllSections.length()-1] = bmSect.length()-1;
					}// end beam	
				
					// collect dim points
					Point3d ptDim[0];
					LineSeg lsX = ppSection.extentInDir(vx);
					LineSeg lsY = ppSection.extentInDir(vy);		
					lsX.vis(1);
					lsY.vis(1);
					ptDim.append(lsX.ptStart());
					ptDim.append(lsX.ptEnd());		
					ptDim.append(lsY.ptStart());
					ptDim.append(lsY.ptEnd());	
					String sDir = "X";	
					for (int j=0;j<4;j++){
						_Map.setPoint3d("pt" + nMapCnt,ptDim[j]);
						_Map.setString("Type" + nMapCnt, sObjType);
						_Map.setString("Dir" + nMapCnt, sDir);			
						_Map.setInt("Color" + nMapCnt, _Entity[i].color());	
						if (bmEnt.bIsValid())
							_Map.setString("Name" + nMapCnt, bmEnt.name());
						nMapCnt++;
					if (j==1)
						sDir = "Y";
					}										
					;	
				}				
			}	
		}

	}
	
//	bdBack.transformBy(-vx * U(5000));
//	bdBack.vis(3);
//	bdBack.transformBy(vx * U(5000));	
	

	int bShowHiddenEdges = true;
	int bShowOnlyHiddenEdges = true;
	int bShowApproxEdges = false;
	
	CoordSys csProj(_Pt0,vx,vz,-vy);
	//csProj.vis(2);	
	// project points onto XY plane
	Plane plProject(Point3d(0,0,-1), _ZW);	
	
	// hidden lines	
	if (nColorHiddenEdges > -1){
		LineSeg segsh[] = bdBack.hideDisplay(csProj, bShowHiddenEdges, 
				bShowOnlyHiddenEdges, bShowApproxEdges);
		segsh = csTrans.transformLineSegs(segsh);
		segsh = plProject.projectLineSegs(segsh);
		dp.color(nColorHiddenEdges);
		dp.lineType("HIDDEN");
		dp.draw(segsh);
	}	
	
	dp.lineType("CONTINUOUS");
	
	//edge lines
	if (nColorEdges > -1){
		bShowHiddenEdges = FALSE; // normal
		bShowOnlyHiddenEdges = false; // normal
		LineSeg segsv[] = bdBack.hideDisplay(csProj, bShowHiddenEdges, 
			bShowOnlyHiddenEdges, bShowApproxEdges);
		segsv = csTrans.transformLineSegs(segsv);
		segsv = plProject.projectLineSegs(segsv);
		dp.color(nColorEdges);
		dp.draw(segsv);
	}
	
	
	
	
	//draw sections
	PlaneProfile ppAllPosNum;
	for (int i = 0; i < ppAllSections.length(); i++){
		
		// draw section
		dp.color(nSectionColor[i]);
		dp.draw(ppAllSections[i]);		
		
		
		// declare display text
		String sDpTxt;	
			
		// query specials of beams	
		if (sEntType[i] == "Hsb_BeamEnt"){
			int n = nTypeIndex[i];
			String sTypeName = bmSect[n].name("type");
			
			
			// show posnum
			if (nShowPosNum > 0){
				sDpTxt = bmSect[n].posnum();
				// show also text
				if (nShowPosNum == 2)
					sDpTxt = bmSect[n].name("posnumandtext");	
			}//end posnum
			
			
			// show sill/header elevation
			if (nSillHeaderElevation){ 
				// get sill height
				if (sTypeName  == T("Sill") || sTypeName == "Sill" && bmSect[n].vecX().isParallelTo(vx)){
					//get top height of sill
					double dTopSill = bmSect[n].ptCen().Z() + 0.5 * bmSect[n].dD(_ZW);
					String sTopSill;
					// find highest baseline
					for (int b = 2; b >= 0; b--)
						if (dAllBL[b] <= dTopSill && (dAllBL[b] != 0 || b == 0)){
							sTopSill.formatUnit(dTopSill - dAllBL[b],2);
							if (dTopSill - dAllBL[b] > 0)
								sTopSill = "+" + sTopSill;
							break;
						}
					if (sDpTxt.length() > 0)	
						sDpTxt = sDpTxt +" " + sTopSill;	
					else	
						sDpTxt = sTopSill;
				}// END sill
				// get sill height
				if (sTypeName  == T("Header") || sTypeName == "Header" && bmSect[n].vecX().isParallelTo(vx)){
					//get top height of sill
					double dBotHeader = bmSect[n].ptCen().Z() - 0.5 * bmSect[n].dD(_ZW);
					String sBotHeader ;
					// find highest baseline
					for (int b = 2; b >= 0; b--)
						if (dAllBL[b] <= dBotHeader && (dAllBL[b] != 0 || b == 0)){
							sBotHeader.formatUnit(dBotHeader - dAllBL[b],2);
							if (dBotHeader - dAllBL[b] > 0)
								sBotHeader= "+" + sBotHeader;
							break;		
						}
						
					if (sDpTxt.length() > 0)	
						sDpTxt = sDpTxt +" " + sBotHeader;	
					else	
						sDpTxt = sBotHeader;
				}// END header
			}// END show sill/header elevation
			
			// show plate elevation
			if(nPlateElevation){
				Entity ents[] = bmSect[n].eToolsConnected();
				// find among the etools the ERoofPlane
				ERoofPlane erBm;
				for (int e=0; e<ents.length(); e++) {
  					if (ents[e].bIsKindOf(ERoofPlane())) {
    					erBm = (ERoofPlane) ents[e];
    					break; // out of this for loop
  					}
				}
				if (erBm.bIsValid() && bmSect[n].vecX().isPerpendicularTo(vx)){
					double dPlateHeight = bmSect[n].ptCen().Z() +  0.5 * bmSect[n].dD(_ZW);
					String sPlateHeight;
					sPlateHeight.formatUnit(dPlateHeight - dRL,2);
					if (dPlateHeight - dRL > 0)
						sPlateHeight= "+" + sPlateHeight;		
					
					if (sDpTxt.length() > 0)	
						sDpTxt = sDpTxt +" " + sPlateHeight;	
					else	
						sDpTxt = sPlateHeight;					
				}
			}// END plate elevation
			
			//show beam section height
			if (nShowHeightHorizontals>0 && bmSect[n].vecX().isPerpendicularTo(_ZW)){
				int bBmIsValid = FALSE;
				if (sTypeName  != T("Header") && sTypeName != "Header" && 
					 sTypeName  != T("Sill") && sTypeName != "Sill"){
					if (nShowHeightHorizontals == 1 && bmSect[n].vecX().isPerpendicularTo(vx))//perp
						bBmIsValid = TRUE;
					else if (nShowHeightHorizontals == 2 && bmSect[n].vecX().isParallelTo(vx))//parallel
						bBmIsValid = TRUE;
					else if (nShowHeightHorizontals == 3)//both
						bBmIsValid = TRUE;
				}
				if (bBmIsValid){
					double dBmHeight = bmSect[n].dD(_ZW);
					String sBmHeight;
					sBmHeight.formatUnit(dBmHeight ,2);
					if (sDpTxt.length() > 0)	
						sDpTxt = sDpTxt +" " + sBmHeight;	
					else	
						sDpTxt = sBmHeight;						
				}// END valid beam
			} // END Show horizontal Beam Height
		}// END Hsb_BeamEnt	
		

		
		if (nShowDpTxt > 0){ 
			// set color for posnum mask
			dp.color(254);
			if (nSectionColor[i] == 254)
				dp.color(51);
			Point3d ptPosNum = LineSeg(ppAllSections[i].extentInDir(_YW)).ptMid();
			double dTxtLengthStyle =  dp.textLengthForStyle(sDpTxt ,sDimStyle);
			double dTxtHeightStyle =  dp.textHeightForStyle(sDpTxt ,sDimStyle);	
			// createposnum mask
			PLine plPosNum;
			plPosNum.addVertex(ptPosNum - 0.5 *(_XW * dTxtLengthStyle +  _YW * dTxtHeightStyle)); 	
			plPosNum.addVertex(ptPosNum - 0.5 *(_XW * dTxtLengthStyle -  _YW * dTxtHeightStyle));
			plPosNum.addVertex(ptPosNum + 0.5 *(_XW * dTxtLengthStyle +  _YW * dTxtHeightStyle));
			plPosNum.addVertex(ptPosNum + 0.5 *(_XW * dTxtLengthStyle -  _YW * dTxtHeightStyle));	
			plPosNum.close();	


			// ensure posnums do not intersect
			int m,d;
			d = 1;
			PlaneProfile pp0 = PlaneProfile(plPosNum);
			pp0.intersectWith(ppAllPosNum);
			while (m < 10 && pp0.area() > U(10)){		
				ptPosNum.transformBy(_YW * d * dTxtHeightStyle * 1.1);	
				plPosNum.transformBy(_YW * d * dTxtHeightStyle * 1.1);
				m++;
				if (d<0)
					d = -m-1;
				else
					d = m+1;
				
				pp0 = PlaneProfile(plPosNum);
				pp0.intersectWith(ppAllPosNum);
			}
			
			// create masking box around posnum and draw it
			PlaneProfile ppPosNum(plPosNum);
			ppPosNum.shrink(-.1 * dTxtHeightStyle);						
			ppAllPosNum.joinRing(plPosNum,false);	
			if (nColorEdges != -1)
				dp.draw(ppPosNum, _kDrawFilled);
			dp.color(nSectionColor[i]);
			dp.draw(sDpTxt , ptPosNum, _XW, _YW, 0,0);
		}
	}// end draw sections


_PtG[0].vis(0);
_PtG[1].vis(1);




























#End
#BeginThumbnail
M_]C_X``02D9)1@`!``$`8`!@``#__@`?3$5!1"!496-H;F]L;V=I97,@26YC
M+B!6,2XP,0#_VP"$``("`@("`@("`@("`@("`P4#`P,#`P8$!00%"`<("`<'
M!P<("@P*"`D,"0<'"P\+#`T-#@X."`H/$`\.$`P.#@T!`@("`P(#!@,#!@T)
M!PD-#0T-#0T-#0T-#0T-#0T-#0T-#0T-#0T-#0T-#0T-#0T-#0T-#0T-#0T-
M#0T-#0T-#?_$`:(```$%`0$!`0$!```````````!`@,$!08'"`D*"P$``P$!
M`0$!`0$!`0````````$"`P0%!@<("0H+$``"`0,#`@0#!04$!````7T!`@,`
M!!$%$B$Q008346$'(G$4,H&1H0@C0K'!%5+1\"0S8G*""0H6%Q@9&B4F)R@I
M*C0U-C<X.3I#1$5&1TA)2E-455976%E:8V1E9F=H:6IS='5V=WAY>H.$A8:'
MB(F*DI.4E9:7F)F:HJ.DI::GJ*FJLK.TM;:WN+FZPL/$Q<;'R,G*TM/4U=;7
MV-G:X>+CY.7FY^CIZO'R\_3U]O?X^?H1``(!`@0$`P0'!00$``$"=P`!`@,1
M!`4A,08205$'87$3(C*!"!1"D:&QP0DC,U+P%6)RT0H6)#3A)?$7&!D:)B<H
M*2HU-C<X.3I#1$5&1TA)2E-455976%E:8V1E9F=H:6IS='5V=WAY>H*#A(6&
MAXB)BI*3E)66EYB9FJ*CI*6FIZBIJK*SM+6VM[BYNL+#Q,7&Q\C)RM+3U-76
MU]C9VN+CY.7FY^CIZO+S]/7V]_CY^O_``!$(`;`"I@,!$0`"$0$#$0'_V@`,
M`P$``A$#$0`_`/W\H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@#YP_:'_:8\%?L\Z/8RZQ$_B#Q3K#`Z=X?M;A8II(0V'FD<AO*C&&`)
M!W,-H'#%?G>(.),-P]33J>]-[16]N_DOS?SM^S>#_@GG/B]BYPPC]EAZ?QU9
M)N*E;2*5US2>ETFN6.K>L5+N/!/Q"U3XA^&-)\8>#['P5K/A_68?-MKB+Q)<
M#'9D=3991U.593@J0017;@LPGCZ,<1AU%Q>WO/\`^1W/E^)N$,-P=F57*,WG
M6IUJ;LTZ,/DT_;V<6M4UHUJCT;3)=6E@=M8LM.L+D2$)'97KW:%,#!+/%&0<
MYXVGH.><#T:3FU^\23\G?]$?&XV&%IS2P<Y2C;>45%W]%.>FVM_EW+V75H[)
M7TZRTZZU#Y=T%Q>O!$/[V)%B<G';Y.?:B;FH^XE?UM^-G^08:&%E6Y<1.48:
MZJ*D_+W7.*]?>T\S#^V>._\`H7/"7_A1W'_R'6'/B?Y(_P#@3_\`D3U/JV1_
M]!%7_P`$P_\`EYT5N]^UK`]U;6D%ZVWSH8KEI(TY^;:Y12V!DC*C)XXZUT1<
MN5<RU_KR_0\>K&A&K*-*3<.C:2;[77,TM?[SMOKL5-4FUV'R/[$TW2;_`';O
M.^W:E)9[.FW;LAEW9YSG;C`ZYXFJZL;>S2?J[?HSHP%+`U.;ZY4E#:W+!3OW
MO><+=+;W\K:ZU:GGA0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M!E:WJ#Z5I=U?1HKO`%VJW3E@O]:`+.GW#W>GV-U(%62YMXY6"C`!*@G'MS0!
M<H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`\C^*WQ%UKP?IDFE^`O"5]\0?B5J,(_LK0[4!8H0Q*+<WLQ*I;VX
M96&692Y5E4\.R>3FN8U,'#DPM-SJO:*Z><GT7KOLNK7Z%P#P=@N(L2L3GN+C
MA,!!^_5EN[)-PI12;G4LUI%/D34I+6,9?F-??L)?M'_%CQ#JGCCXI^-_"&G:
M[KC&:X,]U+>W"OP$C"1((DC5<A0CD*%`"XY'YG/@;-\UJRQ.-J14GYMOTT5K
M>CT/[?POTJ?#O@#+Z62<+X*K.C2T5HQA&VMW>4N=R;U;E%-MMMW.O^#_`,(O
MVK_V2M>EU"QT#3OBA\.-3D1O$.B^&]3\]\<+Y]M#.L4GGJ,#Y5(<#:W`#IV9
M1E&><)U>:,54I/XE%W^:3L[KR6O7NOG?$3Q"\+/I`8%8>M7E@L=!/V52M#E7
M?DG*#G'V;_O23B]8ZMQE^HGA7Q5H?C30[/Q#X=O/MFG7>Y?FC:*6&5&*R0S1
ML`T4J.&1XV`964@@$5^G87%4L9256D[I_AW371K9I['\,9]D.-X9QL\OS"'+
M4C;JFFFKQE&2NI1DFI1E%M2333:9T5=!XX4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`',>,CCPWJ7!./+X'_`%T6@#3T,DZ+HYVE
M2;*$[3C(^0<<4`:E`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`8&O:FEE:/%%-MO)OE0*>5'<^W%`&?X9U.6?S[6ZG>65?WD9<Y)'0C
M/Y?G0!U]`!0`4`%`'F/C?XC6OA_7/#G@'0VM-0^(_C3S#I.G29:.UMT5FFOK
MH*05@C"M@94ROMC0@DLGF8W,8X:I#"TM:L]EV2WD_)?B]%W7W'#'!M7-L%B,
M]QJ<,#A[<\UHY2;2C2IWNG4DVKNS5.-ZDDTE&7:Z+HEIHL,IC5)]2OV6;4M0
M:-5FO9PH4R2$=3@`!>B*%10%50.VC0C06F[W?5ON_P"M%HM#YG,LSJYC-*6E
M.&D(7]V$;WY8_-W;WE)N4FY-M[-;'FA0!Y+XYE@^&5AX@^)V@Z%]IC@V7_BZ
MPL(@)=0M(U*R7**"`;J&/YMQYECB\ILXB:+R<<UED9XRE'SFEU2Z_P")+[TK
M/HU^@<+0GQM7P_#6.K\K=XX>4GI3G)W5-O5JE4EI;:G.7M([U(U.^\->)=!\
M8:#I7B?PQJMIK6@:U`MS97MLVY)4/Z@@@@J0"I!!`((KOPV)I8RE&M1E>+V:
M/D\ZR3'<-XZKEF94G3K4WRRB]&G_`)/=-:----IIFY6YY84`%`!0`4`%`!0!
MA27E_>S75GIJ?8T@)C-_-'YB%APPC0$;B#D9)&"IX8=0#-/AB5CNDO+9W/5C
M'<KG\!.!^E`"?\(LW_/S:_\`?-U_\D4`'_"+-_S\VO\`WS=?_)%`!_PBS?\`
M/S:_]\W7_P`D4`'_``BS?\_-K_WS=?\`R10`?\(LW_/S:_\`?-U_\D4`'_"+
M-_S\VO\`WS=?_)%`!_PBS?\`/S:_]\W7_P`D4`'_``BS?\_-K_WS=?\`R10`
M?\(LW_/S:_\`?-U_\D4`5K3P^UU$TOG6L>V:6'&+H_<D9,_Z_OMS^-`!:>'V
MNHFE\ZUCVS2PXQ='[DC)G_7]]N?QH`L_\(LW_/S:_P#?-U_\D4`'_"+-_P`_
M-K_WS=?_`"10`?\`"+-_S\VO_?-U_P#)%`'F7CBTN-&\1^`X$M;W6(=1FO4E
ML[".5R^V#<"R/<#<`1GAACWZ5YV88EX5TG&+=Y6LK7^&3Z^AWX'#K$*I%R2M
M&]W_`(HKH3?#ZRN-;O\`XBM+'=Z8FF^)(K.*SOTF5X$_LRPDP%2X(529"V-S
M'YB<C(57@,0\0ZDG%JTMGNO=CV_S%C:"PZIQ33TW6WQ,]'_X19O^?FU_[YNO
M_DBO0.$/^$6;_GYM?^^;K_Y(H`/^$6;_`)^;7_OFZ_\`DB@`_P"$6;_GYM?^
M^;K_`.2*`*4]CI.DWEM;ZQ<1+'=PRR1NDUS#@H4!',K9SO\`;I0!)N\%?\_W
M_D]/_P#%4`&[P5_S_?\`D]/_`/%4`&[P5_S_`'_D]/\`_%4`&[P5_P`_W_D]
M/_\`%4`&[P5_S_?^3T__`,50`;O!7_/]_P"3T_\`\50`;O!7_/\`?^3T_P#\
M50`;O!7_`#_?^3T__P`50`;O!7_/]_Y/3_\`Q5`$D=WX9M#YFGZR+.8=VF>9
M6]`P?/'T(/N*`-;2?$>GZK<2V44B+>P(7:-6W*R@@%D.`2N2!R!UZ4`;]`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`&!JVNP:=N@C'FW>W(7LOU/\`2@#!T;1Y[RX&H7V1&&\P`]7;KSZ"
M@"7Q!:26%W!JMKA5R%8?W6`X/TP/TH`Z^SN4O+:"YCX290P'IZB@"S0`4`>`
M_M!_&]?@KX1:^TOP]J?B_P`9ZJKQ:+I%G:2SIO`YFN&C!V0KD<9#.?E7'S,G
M@Y_G?]BT.:G!SF]DDW\W;HOQV7=?K7A#X7OQ+S94,5B(X?"T[.I4E*,7;^6"
MD]9OYJ*]Z72,OBC]A&R\=^-?C'\7OBW\34U:7Q0NDVUEYNJ6\ENY%U,S#R8V
M4*L:K9;`%P%&%`P3CXO@:&)QN85\=C+\]DM=-WT79<MO+8_IGZ5.)R/AGA#*
M>%.&G%8?VDY6@U)?NXI>])-MR;J\SO=R=VW=*_ZJU^I'\&'F'C*/0'\6>%E\
M1:-_;=B-)U0QP?V/)JFV3S;'#>5'&Y7C<-V,#.,\\^9C%2=>"JQNK2Z<W6/1
M)GW'#<L?3RK%/+JWLI^TI7?M%2TY:VG-*44];:7Z7MH5-(?PL/%VDV/@W1?^
M$=O8()KO55;09M(6XL2I0(%DC3S6\\P,"H.P(X++Y@62*+H*O&.'CRM7;]UQ
MNOFE?6WIKJKZ]&81S3^R:M;.*WM8-QC3_>QJ\M2Z;=XRERKV?.FFUS-Q:C+D
M;AZO)''+&\4J))%(I1T=00P/!!!ZBO5:35F?`PG*G)2B[-'X@?`OXI_$W]F+
MXH>+O!DOA/Q?XD^$\7B.]TZ_T^VL9KK[,T4[P_:K1]NTN!&`PR%D"X."%9?Q
M3(\TQG#.-J8=TY2H\S323=K.UUY_G]S/]/\`Q2X$X:\;^&<)G$,52HYDZ-.<
M)2E&/,I04_9U%>ZB[Z/>#=U=.47^V.D:MI^NZ7I^LZ5/]JTW5($N;:78T99&
M&1E6`93ZJP!!R"`1BOVBC5A7@JD'H]C_`#*S#`5\JQ-3!XJ/+4@W%JZ=FM-U
M=-=FFTUJFT:-:'&%`!0`4`13SPVL3SW$J00Q_>9C@#L/UH`YO4)+N]TS5KL2
MSV=G#;2/:J@V-,-A.Y\C(&>@^4]<YXH`Z6***WBC@@CC@A@4)'&BA510,``#
M@`#M0!)0`4`%`!0`4`%`!0`4`%`!0!F:3_QZR_\`7[=_^CY*`#2?^/67_K]N
M_P#T?)0!IT`%`!0!YOXH_P"1_P#A?_UUU/\`])37#B_XM'_$_P#TB1V87^'6
M_P`*_P#2HB^!_P#D9OC'_P!C?;_^F32J,)_%K?XE_P"D1#$_PZ/^'_VZ1Z/7
M<<84`%`!0!@:E86U_JFGPW2RM$MI<-M29XP2'@(SM(S@@'F@"Y_9-K_SUU/_
M`,&5Q_\`%T`']DVO_/74_P#P97'_`,70`?V3:_\`/74__!E<?_%T`']DVO\`
MSUU/_P`&5Q_\70`?V3:_\]=3_P#!E<?_`!=`!_9-K_SUU/\`\&5Q_P#%T`']
MDVO_`#UU/_P97'_Q=`!_9-K_`,]=3_\`!E<?_%T`']DVO_/74_\`P97'_P`7
M0!&NB6$;R2(;]))B#(RZA<`L0,#)W\\<4`4-5TFU6WMY%EU%9(KVV\MS?3L4
M)E120&8C.&(_$T`:,=Q<64ABU"97MV.(;DIM_"0CY03V.`#P!S0!JT`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M'-ZYK;:>4MK54DNFY.>=@[<>M`%/3-`^T%;[5&DFGD.\QMQ]-W^%`'7@!0%4
M!0O``&,4`13P17,30S('C;@J:`.9T>=].OIM$F.45RUNS<$@C/\`GWS0!UE`
M!0`4`5S##%<_:8[1#<W*K!+.BJ&\M-[(&/!*@LV!S@N>.2:FR3NEJ;*I.5/V
M4I>ZKM+6UW9.RVNTE=Z74=]$BQ5&)QFN#4[/Q+H6L66A:CK=K:Z9?V4R6<ML
MCQO)):.A(FEC!!$$G0GMZUQU^>%:-2,6TDUI;JX]VNQ])E;PU?+J^#K5XTY.
M=.2YE-IJ,:J?P1GK[ZW2&J=5UW6="N9O#^J>'K;0IIKN2:]FM7:X+0O$(56"
M63Y3YOF$L0`84`!SE$N>O4BW!Q4==;:Z6MHWWO\`)?*FL+E6#KTH8B-6511B
ME%32C:2ES-SA'7W>5)7TE)W5K2[*1C'&[K&\K(I(C3`+$=AD@9^I`KL;LM#Y
MN$5*2BW;S[?==C(+>"U0Q6T$-O&TCRE(D"`N[%W;`[EF9B>Y))ZT1BH:15BJ
MM6=9\U23;LEKKHE9+T222[)6)J9F%`!0`4`4;R_CLP(U1KF\D4F&UB(WR$#W
MP`./O'`'K0!7M;&X:X-YJ<EO/,CEK6-(_EM@1@A6/WFP2-V%.#C%`#]:_P"0
M-JW_`%Y3?^@&@#3H`*`"@`H`*`"@`H`*`"@`H`*`,S2?^/67_K]N_P#T?)0`
M:3_QZR_]?MW_`.CY*`-.@`H`*`/-_%'_`"/_`,+_`/KKJ?\`Z2FN'%_Q:/\`
MB?\`Z1([,+_#K?X5_P"E1%\#_P#(S?&/_L;[?_TR:51A/XM;_$O_`$B(8G^'
M1_P_^W2/1Z[CC"@`H`*`,R7_`)#-A_UY7/\`Z'!0!IT`%`!0`4`%`!0`4`%`
M!0`4`9FK?\>L7_7[:?\`H^.@#29592K`,K#!!&010!D);W&F/+]EC%Q82,'$
M"MM:WP.1&.A!_N\8QWSP`:%M=07<8EMY`ZGJ""K*?1E/*D=""`0>#0!8H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`,K4K
MJ5$-I8_/?SC"`?\`+,=V;T`H`Q7TY-+TRZN;EQ)J$P_UN22#V`/X4`8>E:;J
MMQ"9["X^SHKE?]:R9(QS@=:`.DMQXFMR/.$%V@XP752/T%`&Y!/.P`GM)8&'
M4Y4C]"30!G:Q9?:H?M5KM-]9_-$RGG(.<?SXH`T[.ZBO+>.>(Y5U!(]#CD&@
M"S0`4`,D4O&Z+(\+,I4.@!*GU&01D>X(I-:614)*$DVKVZ?\-9G/6FO+;7,.
MC^('M[#67;RX'`,=O?\`HT!8GYC@YA)+H0?O+MD?GA7Y6J=727X/T_RW7FK-
M^QB,J=6F\7@$Y4EJUO*'E-+HND[*,E;X9<T(])72>*5[N\M+"VFO+ZZM[*SM
MUWRSSR+'&@]68X`'UJ9SC37-)V2-L/AZN+J*C0BY2>R2NWZ):F1IVH7>KW(N
M[5'M=!B4B)YH626]?IN56`*0KS@D;I#R-J*#-E3J2JOFCI'\_P#@?GZ;^AC,
M)2RZG[&J[UGND[J"[-K1S?5)V@M'>;:I[];GDA0`4`%`&-=ZC<FZ.G:9;+-<
MA&\RXE)\FW;`*[P.22#G`QG'44`6++3+>RDFN,O/=W+;YII#DD]/E'11CC`Q
MTYR>:`-&@#*UUECT36'8A42QG8GT`0T`5F\4>'XU9VU6U5$!8DD\`4`+_P`)
M+H/_`$%+;\S0`?\`"2Z#_P!!2V_,T`'_``DN@_\`04MOS-`!_P`)+H/_`$%+
M;\S0`?\`"2Z#_P!!2V_,T`'_``DN@_\`04MOS-`!_P`)+H/_`$%+;\S0`?\`
M"2Z#_P!!2V_,T`'_``DN@_\`04MOS-`"?\)1X?#!/[5M0S`L!D]!C/\`,4`3
M:#/#<Z>9[>1989+NZ9'7H1Y\E`$ND_\`'K+_`-?MW_Z/DH`TZ`"@`H`\W\4?
M\C_\+_\`KKJ?_I*:X<7_`!:/^)_^D2.S"_PZW^%?^E1%\#_\C-\8_P#L;[?_
M`-,FE483^+6_Q+_TB(8G^'1_P_\`MTCT>NXXPH`*`"@#G]2U"RT_5]->]N8[
M9'M+E5+\9.^"@!R^*/#[C*ZK:L%)7J>H.#^HH`7_`(270?\`H*6WYF@`_P"$
MET'_`*"EM^9H`/\`A)=!_P"@I;?F:`#_`(270?\`H*6WYF@`_P"$ET'_`*"E
MM^9H`/\`A)=!_P"@I;?F:`#_`(270?\`H*6WYF@`_P"$ET'_`*"EM^9H`:_B
MGP]$%WZM:J&8*,D\D]!0!4O]?T>YBMK>WU"WEFDOK1412<D^?'0!U5`!0!DS
M:>T,TM]II6*[D.Z2.1CY4V!C!Z[,\?,HXZX;D$`DL-3BO9+FW\N2WN[,KYL+
MXR`<[6&.QVL/^`F@#2H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`K1VL<,TLRE]TV-P)XX__`%T`<WXMEVVUI`.#)*7_```Q
M_P"S4`:N@P^1I5HO=U,A_$Y'Z8H`V*`&/PC8XP*`.,\)9W7?S$CT]^*`-RWM
M_P"S;YPI)M=08[1_<DY./H>?R'K0!M4`%`!0!7N[.TOK::ROK6WO+.==DL$\
M:R1N/1E/!'UJ9PC-<LE=&V'Q%7!U%6H2<9+9IV:]&M4,M["RL[6"QLK:&QLK
M7;Y,%JOD(@!R``F`!GMT/(/!I1IQA%1BK)=M"JN+K8BK*O6DY2>[EJW?35N^
MOGNMT,N=+TV]N;*\O-.L;N\TQF>SGF@222W)QN,;$90G`SC'042I0FU*23:V
M\BJ&.Q.%ISHT:DHQG\23:4K;72T=K]2]5G*%`!0`4`%`%>UM+>RA6WM8A%&I
M+'DDLQZLS'EF)Y+'))Y)S0!8H`*`,S6O^0-JW_7E-_Z`:`#6O^0-JW_7E-_Z
M`:`-.@`H`*`"@`H`*`"@`H`*`,R7_D,V'_7E<_\`H<%`!I/_`!ZR_P#7[=_^
MCY*`#2?^/67_`*_;O_T?)0!IT`%`!0!YOXH_Y'_X7_\`774__24UPXO^+1_Q
M/_TB1V87^'6_PK_TJ(O@?_D9OC'_`-C?;_\`IDTJC"?Q:W^)?^D1#$_PZ/\`
MA_\`;I'H]=QQA0`4`%`&9+_R&;#_`*\KG_T."@`TG_CUE_Z_;O\`]'R4`:=`
M!0`4`%`!0`4`%`!0!A:]_JM,_P"PG:_^C!0!:U;_`(]8O^OVT_\`1\=`&G0`
M4`%`%.\LH[L(VYX+B#/DSQG#H2,''J#W!R.!Z"@#/L[Z>TD%AK#JLX<1VUR0
M%6Z&%YXX5\G!'&3T&,4`;E`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`'!>+7)N[6(<[(=P'U/_V-`'<6\0@@AA7@0QJ@_`8H
M`Y)M2O7\116J3,MNDA0QCH0,YS^5`'8.,J10!R7A),6]S)T/FE<_@M`'4SPB
M:,IG:RD,C#JK#H:`"!W:,>8-LBG:P_K0!-0`4`%`!0`4`%`!0!5N+RWM-BRR
M`22Y$40Y=R.RCOU'YB@`MS=L6DN!%"C<I"%RZ?[S9P3[`8'3)QD@%J@`H`*`
M"@#,UK_D#:M_UY3?^@&@`UK_`)`VK?\`7E-_Z`:`-.@`H`*`"@`H`*`"@`H`
M*`,R7_D,V'_7E<_^AP4`&D_\>LO_`%^W?_H^2@`TG_CUE_Z_;O\`]'R4`:=`
M!0`4`>;^*/\`D?\`X7_]==3_`/24UPXO^+1_Q/\`](D=F%_AUO\`"O\`TJ(O
M@?\`Y&;XQ_\`8WV__IDTJC"?Q:W^)?\`I$0Q/\.C_A_]ND>CUW'&%`!0`4`9
MDO\`R&;#_KRN?_0X*`#2?^/67_K]N_\`T?)0!IT`%`!0`4`%`!0`4`%`&%KW
M^JTS_L)VO_HP4`6M6_X]8O\`K]M/_1\=`&G0`4`%`!0!'+%%/%)!-''-#,I2
M2-U#*RD8((/!!':@#&M8KO1P\<LTE_IBG]TQ&9;9?1LDEUZ\CD<#;CD`&S%+
M%-&LL,D<L3C*NC!E(]B*`)*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@#C=0@-QXEMH\;D2)2P]LG_&@#LJ`.'T^"5_$]R[(0L#RN
M2>P.0O\`.@#N*`.9\*+MTV0_WIV/Z+_A0!TU`!@#MB@`H`*`"@`H`*`"@"C<
MW3Q21VMM$);J8%AN.$11_$QZX],#DX''4`"P6>QS<7,BW5TP`W[`JH!G`1>=
MHR3W)YY/`P`7:`"@`H`*`"@#,UK_`)`VK?\`7E-_Z`:`#6O^0-JW_7E-_P"@
M&@#3H`*`"@`H`*`"@`H`*`"@#,E_Y#-A_P!>5S_Z'!0`:3_QZR_]?MW_`.CY
M*`#2?^/67_K]N_\`T?)0!IT`%`!0!YOXH_Y'_P"%_P#UUU/_`-)37#B_XM'_
M`!/_`-(D=F%_AUO\*_\`2HB^!_\`D9OC'_V-]O\`^F32J,)_%K?XE_Z1$,3_
M``Z/^'_VZ1Z/7<<84`%`!0!F2_\`(9L/^O*Y_P#0X*`#2?\`CUE_Z_;O_P!'
MR4`:=`!0`4`%`!0`4`%`!0!A:]_JM,_["=K_`.C!0!:U;_CUB_Z_;3_T?'0!
MIT`%`!0`4`%`"$`@@@$'@@T`9AM9;(R3:?M,;'?):M]UCW*'JIP!QRIQC`R6
MH`MVETEW")422(@E6CD`#(PZ@XSS0!9H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`QD@_XGTTW9;)`/Q8__`!-`&S0!"MO$D\EPJXEE
M4*Q]0.E`$U`&'X>B,&G>4>"DTBG\&Q_2@#<H`*`"@`H`*`"@`H`RGN;B\D$%
M@6B@4_O;O9P,<;8]PPQ]\%>".M`%VWM+>S5A;Q!"YR[$EF<^K,>6/N30!8H`
M*`"@`H`*`"@#,UK_`)`VK?\`7E-_Z`:`#6O^0-JW_7E-_P"@&@#3H`*`"@`H
M`*`"@`H`*`"@#,E_Y#-A_P!>5S_Z'!0`:3_QZR_]?MW_`.CY*`#2?^/67_K]
MN_\`T?)0!IT`%`!0!YOXH_Y'_P"%_P#UUU/_`-)37#B_XM'_`!/_`-(D=F%_
MAUO\*_\`2HB^!_\`D9OC'_V-]O\`^F32J,)_%K?XE_Z1$,3_``Z/^'_VZ1Z/
M7<<84`%`!0!F2_\`(9L/^O*Y_P#0X*`#2?\`CUE_Z_;O_P!'R4`:=`!0`4`%
M`!0`4`%`!0!A:]_JM,_["=K_`.C!0!:U;_CUB_Z_;3_T?'0!IT`%`!0`4`%`
M!0`4`4;BR61S/;R/:7>,>;'@;\=`X((8?49&3@C-`#;6\+LMK=#R;Y`0Z[&5
M'Q_$A/!!'.`21G!Y!H`T*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`B$2B<S#AF01GCL"2/YF@"6@`H`*`(((1`LBJ,!I&D_,Y/\`.@">
M@`H`*`"@`H`AGN(;6/S9GV(#@8!))]`!R3]*`.7UIKRZ73GWRVFGR7]O$\#+
MM>X0N`=W/"D<%".0<$#I0!UJJJ*%4!548``P`*`%H`*`"@`H`*`"@`H`S-:_
MY`VK?]>4W_H!H`-:_P"0-JW_`%Y3?^@&@#3H`*`"@`H`*`"@`H`*`"@#,E_Y
M#-A_UY7/_H<%`!I/_'K+_P!?MW_Z/DH`-)_X]9?^OV[_`/1\E`&G0`4`%`'F
M_BC_`)'_`.%__774_P#TE-<.+_BT?\3_`/2)'9A?X=;_``K_`-*B+X'_`.1F
M^,?_`&-]O_Z9-*HPG\6M_B7_`*1$,3_#H_X?_;I'H]=QQA0`4`%`&9+_`,AF
MP_Z\KG_T."@`TG_CUE_Z_;O_`-'R4`:=`!0`4`%`!0`4`%`!0!A:]_JM,_["
M=K_Z,%`%K5O^/6+_`*_;3_T?'0!IT`%`!0`4`%`!0`4`%`&3KL:OHVIDY5XK
M662-QPT;A2593_"P/((Y!H`6.XN;("/4V\Y"?ENHX\)GT91DK]>G;.<`@&HK
M*RAE(96&00<@B@!:`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`*MW="TC5A&\TLKB.*).KMR<?@`2?8&@"&*SD>5+F
M^>*::$$1)&I5(P>O!)W$^I]!@#DD`I:]_JM,_P"PG:_^C!0!NT`%`!0`4`%`
M!0`4`%`&9K7_`"!M6_Z\IO\`T`T`&M?\@;5O^O*;_P!`-`&G0`4`%`!0`4`%
M`!0`4`%`&9+_`,AFP_Z\KG_T."@`TG_CUE_Z_;O_`-'R4`&D_P#'K+_U^W?_
M`*/DH`TZ`"@`H`\W\4?\C_\`"_\`ZZZG_P"DIKAQ?\6C_B?_`*1([,+_``ZW
M^%?^E1%\#_\`(S?&/_L;[?\`],FE483^+6_Q+_TB(8G^'1_P_P#MTCT>NXXP
MH`*`"@#,E_Y#-A_UY7/_`*'!0`:3_P`>LO\`U^W?_H^2@#3H`*`"@`H`*`"@
M`H`*`,+7O]5IG_83M?\`T8*`+6K?\>L7_7[:?^CXZ`-.@`H`*`"@`H`*`"@`
MH`S-:_Y`VK?]>4W_`*`:`-%T616C=0R,,$&@#+,=QIBG[+$UU9*2WV<9,B$\
MG82>1WP>A[XP``:44L<T4<T3!XI5#HPZ%2,@T`24`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`&;=7LRR&UL8#<7(^5V_Y9
MPDC@N>,X!!*@YQCU%`$UO8P6SF;!FNF7:]Q(`9&'ID``#@<``<"@"Y0!A:]_
MJM,_["=K_P"C!0!NT`%`!0`4`%`!0`4`%`&9K7_(&U;_`*\IO_0#0`:U_P`@
M;5O^O*;_`-`-`&G0`4`%`!0`4`%`!0`4`%`&9+_R&;#_`*\KG_T."@`TG_CU
ME_Z_;O\`]'R4`&D_\>LO_7[=_P#H^2@#3H`*`"@#S?Q1_P`C_P#"_P#ZZZG_
M`.DIKAQ?\6C_`(G_`.D2.S"_PZW^%?\`I41?`_\`R,WQC_[&^W_],FE483^+
M6_Q+_P!(B&)_AT?\/_MTCT>NXXPH`*`"@#,E_P"0S8?]>5S_`.AP4`&D_P#'
MK+_U^W?_`*/DH`TZ`"@`H`*`"@`H`*`"@#"U[_5:9_V$[7_T8*`+6K?\>L7_
M`%^VG_H^.@#3H`*`"@`H`*`"@`H`*`,S6O\`D#:M_P!>4W_H!H`TZ`"@#,FL
MVMS)=:>"LV[S'@4@)/SE@0>C'G!R.>3D9R`6+6[CN@P"R0S18WQ2(49<]#@@
M9!P>1QP?0T`6Z`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@!KND2/)(ZQQQJ69F.`H'4D]A0!EN\VH@1VIDM;0'+SLN#(/[J#.<=RQ
MQV`!R<`&C!!%:Q)!"BQQQ]`!CW)^I.2?K0!+0`4`86O?ZK3/^PG:_P#HP4`;
MM`!0`4`%`!0`4`%`!0!F:U_R!M6_Z\IO_0#0`:U_R!M6_P"O*;_T`T`:=`!0
M`4`%`!0`4`%`!0`4`9DO_(9L/^O*Y_\`0X*`#2?^/67_`*_;O_T?)0`:3_QZ
MR_\`7[=_^CY*`-.@`H`*`/-_%'_(_P#PO_ZZZG_Z2FN'%_Q:/^)_^D2.S"_P
MZW^%?^E1%\#_`/(S?&/_`+&^W_\`3)I5&$_BUO\`$O\`TB(8G^'1_P`/_MTC
MT>NXXPH`*`"@#,E_Y#-A_P!>5S_Z'!0`:3_QZR_]?MW_`.CY*`-.@`H`*`"@
M`H`*`"@`H`PM>_U6F?\`83M?_1@H`M:M_P`>L7_7[:?^CXZ`-.@`H`*`"@`H
M`*`"@`H`S-:_Y`VK?]>4W_H!H`TZ`"@`H`I7EF+I4:-_(N8,^5,%R4SU';@X
MY&>PH`BBO?(:.UU!EAN"1&DIPJ3GH"OH3Q\IY!.!D8)`-*@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`(;B>.UB:64[44=!U)]!0!16&YO
M@CW?[BU)#K:CECCE1(<<'H2HX[9(SD`TP`H"J`H7H`,8H`6@`H`*`,+7O]5I
MG_83M?\`T8*`-V@`H`*`"@`H`*`"@`H`S-:_Y`VK?]>4W_H!H`-:_P"0-JW_
M`%Y3?^@&@#3H`*`"@`H`*`"@`H`*`"@#,E_Y#-A_UY7/_H<%`!I/_'K+_P!?
MMW_Z/DH`-)_X]9?^OV[_`/1\E`&G0`4`%`'F_BC_`)'_`.%__774_P#TE-<.
M+_BT?\3_`/2)'9A?X=;_``K_`-*B+X'_`.1F^,?_`&-]O_Z9-*HPG\6M_B7_
M`*1$,3_#H_X?_;I'H]=QQA0`4`%`&9+_`,AFP_Z\KG_T."@`TG_CUE_Z_;O_
M`-'R4`:=`!0`4`%`!0`4`%`!0!A:]_JM,_["=K_Z,%`%K5O^/6+_`*_;3_T?
M'0!IT`%`!0`4`%`!0`4`%`&9K7_(&U;_`*\IO_0#0!IT`%`!0`4`0SV\-S&T
M4\:NC`KZ$9]".0?<4`4#/=6!076+JT+!!<#`=2>A=0`N.V1WQQSP`:M`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`%*[N_LX$4$?VF]<9CMU8!B
M.['/11ZG`Z#J0*`([>SW%+J^59[P<KN4$0?[*>GN>I[D@#`!HT`%`!0`4`%`
M&%KW^JTS_L)VO_HP4`;M`!0`4`%`!0`4`%`!0!F:U_R!M6_Z\IO_`$`T`&M?
M\@;5O^O*;_T`T`:=`!0`4`%`!0`4`%`!0`4`9DO_`"&;#_KRN?\`T."@`TG_
M`(]9?^OV[_\`1\E`!I/_`!ZR_P#7[=_^CY*`-.@`H`*`/-_%'_(__"__`*ZZ
MG_Z2FN'%_P`6C_B?_I$CLPO\.M_A7_I41?`__(S?&/\`[&^W_P#3)I5&$_BU
MO\2_](B&)_AT?\/_`+=(]'KN.,*`"@`H`S)?^0S8?]>5S_Z'!0`:3_QZR_\`
M7[=_^CY*`-.@`H`*`"@`H`*`"@`H`PM>_P!5IG_83M?_`$8*`+6K?\>L7_7[
M:?\`H^.@#3H`*`"@`H`*`"@`H`*`,S6O^0-JW_7E-_Z`:`-.@`H`*`"@`H`1
ME5E*L`RL,$$9!%`&2\$NF[7T^&26USA[16`"?[29Z?[HX]!DG(!HP7$-S&)(
M)`Z9VGL5(Z@@\J1W!Y'>@":@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@#
M,>]:YWP::/,?E3<%3Y4?8D'&'(/\([@@D<X`+%G9162,D32N6.6DE<N[?5CR
M:`+=`!0`4`%`!0`4`86O?ZK3/^PG:_\`HP4`;M`!0`4`%`!0`4`%`!0!F:U_
MR!M6_P"O*;_T`T`&M?\`(&U;_KRF_P#0#0!IT`%`!0`4`%`!0`4`%`!0!F2_
M\AFP_P"O*Y_]#@H`-)_X]9?^OV[_`/1\E`!I/_'K+_U^W?\`Z/DH`TZ`"@`H
M`\W\4?\`(_\`PO\`^NNI_P#I*:X<7_%H_P")_P#I$CLPO\.M_A7_`*5$7P/_
M`,C-\8_^QOM__3)I5&$_BUO\2_\`2(AB?X='_#_[=(]'KN.,*`"@`H`S)?\`
MD,V'_7E<_P#H<%`!I/\`QZR_]?MW_P"CY*`-.@`H`*`"@`H`*`"@`H`PM>_U
M6F?]A.U_]&"@"UJW_'K%_P!?MI_Z/CH`TZ`"@`H`*`"@`H`*`"@#,UK_`)`V
MK?\`7E-_Z`:`-.@`H`*`"@`H`*`"@#.N;*0S+=V<IAN4P&0DB.8#LP'?L&P<
M>AH`D@OH99!;OFWNP.8)!M8XZE<_?'N,B@"[0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`UF6-6=B%1`6)]`*`,I))=43=;S?9M/;A9$`+S#VR,*OOR3G^''(!IQ
M11P1I%$H2-!A5':@"2@`H`*`"@`H`*`"@#"U[_5:9_V$[7_T8*`-V@`H`*`"
M@`H`*`"@`H`S-:_Y`VK?]>4W_H!H`-:_Y`VK?]>4W_H!H`TZ`"@`H`*`"@`H
M`*`"@`H`S)?^0S8?]>5S_P"AP4`&D_\`'K+_`-?MW_Z/DH`-)_X]9?\`K]N_
M_1\E`&G0`4`%`'F_BC_D?_A?_P!==3_])37#B_XM'_$__2)'9A?X=;_"O_2H
MB^!_^1F^,?\`V-]O_P"F32J,)_%K?XE_Z1$,3_#H_P"'_P!ND>CUW'&%`!0`
M4`9DO_(9L/\`KRN?_0X*`#2?^/67_K]N_P#T?)0!IT`%`!0`4`%`!0`4`%`&
M%KW^JTS_`+"=K_Z,%`%K5O\`CUB_Z_;3_P!'QT`:=`!0`4`%`!0`4`%`!0!F
M:U_R!M6_Z\IO_0#0!IT`%`!0`4`%`!0`4`%`%6YM([D+DM%+&<QRIC>A]L@C
M\""*`((KN:&>.SOA"LTV?)DBR%EP,D;3]TX&<9/'>@#1H`*`"@`H`*`"@`H`
M*`"@`H`@N9TM+:XN9,^7;1M*V/0#)_E0!QJ7_B*ZU#4XQ9:G;Q6KQK'%#/9_
M+E`3DN"3SSUKEHXVCB*M2A3=Y0:4EKI=77KH^AI.C.G&,Y+1[?+0987-_=^)
MI=(U5;HVUOIJ7J07+0MES*5#'R@%8#;P#G!&?2NHS.\H`*`"@`H`*`"@`H`*
M`"@#"U[_`%6F?]A.U_\`1@H`W:`"@`H`*`"@`H`*`"@#,UK_`)`VK?\`7E-_
MZ`:`#6O^0-JW_7E-_P"@&@#3H`*`"@`H`*`"@`H`*`"@#,E_Y#-A_P!>5S_Z
M'!0`:3_QZR_]?MW_`.CY*`#2?^/67_K]N_\`T?)0!IT`%`!0!YOXH_Y'_P"%
M_P#UUU/_`-)37#B_XM'_`!/_`-(D=F%_AUO\*_\`2HB^!_\`D9OC'_V-]O\`
M^F32J,)_%K?XE_Z1$,3_``Z/^'_VZ1Z/7<<84`%`!0!F2_\`(9L/^O*Y_P#0
MX*`#2?\`CUE_Z_;O_P!'R4`:=`!0`4`%`!0`4`%`!0!A:]_JM,_["=K_`.C!
M0!:U;_CUB_Z_;3_T?'0!IT`%`!0`4`%`!0`4`%`&9K7_`"!M6_Z\IO\`T`T`
M:=`!0`4`%`!0`4`%`!0`4`130Q7$;0S1K)$V,JPR.#D?B"`:`//]-O\`7+FX
MURW@_M2XM]+U.6SB:*:V&U0JL`QE!9C\W7/3'O0!HZ=K&KPWE];W]A>/;PW,
M$"RRS6^8_,"@9$>,_,W85RT<;1Q%6I0IN\H-*2UTNKKUT?0TG1G3C&<EH]OE
MH=I749A0`4`%`!0`4`%`!0!F:U_R!M6_Z\IO_0#0!AMH&A:OJ^LRZMHNDZI)
M!)$L;W=G'.4'E+P"P.!7Q^682AB,VQ[JP3M*&Z3_`.7<3V:V)K8?"T%2FUI+
M9M?:9F:7I6F:1X\O+;2=.L-+MGT"&5HK2W2!"YGD!8A0!G``S["OJZ-"EAH\
MM**BO)6/+JUJE=\U23;\W<]"K4R"@`H`*`"@`H`*`"@`H`PM>_U6F?\`83M?
M_1@H`W:`"@`H`*`"@`H`*`"@#,UK_D#:M_UY3?\`H!H`-:_Y`VK?]>4W_H!H
M`TZ`"@`H`*`"@`H`*`"@`H`S)?\`D,V'_7E<_P#H<%`!I/\`QZR_]?MW_P"C
MY*`#2?\`CUE_Z_;O_P!'R4`:=`!0`4`>;^*/^1_^%_\`UUU/_P!)37#B_P"+
M1_Q/_P!(D=F%_AUO\*_]*B+X'_Y&;XQ_]C?;_P#IDTJC"?Q:W^)?^D1#$_PZ
M/^'_`-ND>CUW'&%`!0`4`9DO_(9L/^O*Y_\`0X*`#2?^/67_`*_;O_T?)0!I
MT`%`!0`4`%`!0`4`%`&%KW^JTS_L)VO_`*,%`%K5O^/6+_K]M/\`T?'0!IT`
M%`!0`4`%`!0`4`%`&9K7_(&U;_KRF_\`0#0!IT`%`!0`4`%`!0`4`%`!0`4`
M>9Z!X=\/ZM>^+[G5="T;4[B/7YHEEN[*.9U01Q$*"P)`R2<>YKFK8/#XA\U6
M";\TF=%+%5\.N6E-I>3:-:&QLM-_M2RTZSM;"S@U*P\N"VB6*-,O$3A5``R2
M3]2:^=R*E"AF>/A3224H:+3_`)=Q.W'U)U</0E-W=GO_`(F=M7U9Y04`%`!0
M`4`%`!0`4`9FM?\`(&U;_KRF_P#0#0!#8?\`(4U[_KM#_P"BEKY?)O\`D:YA
M_BI_^FXGI8O_`'6AZ2_]*9BQ_P#)0[K_`+%V'_THEKZ@\T[.@`H`*`"@`H`*
M`"@`H`*`,+7O]5IG_83M?_1@H`W:`"@`H`*`"@`H`*`"@#,UK_D#:M_UY3?^
M@&@`UK_D#:M_UY3?^@&@#3H`*`"@`H`*`"@`H`*`"@#,E_Y#-A_UY7/_`*'!
M0`:3_P`>LO\`U^W?_H^2@`TG_CUE_P"OV[_]'R4`:=`!0`4`>;^*/^1_^%__
M`%UU/_TE-<.+_BT?\3_](D=F%_AUO\*_]*B+X'_Y&;XQ_P#8WV__`*9-*HPG
M\6M_B7_I$0Q/\.C_`(?_`&Z1Z/7<<84`%`!0!F2_\AFP_P"O*Y_]#@H`-)_X
M]9?^OV[_`/1\E`&G0`4`%`!0`4`%`!0`4`86O?ZK3/\`L)VO_HP4`6M6_P"/
M6+_K]M/_`$?'0!IT`%`!0`4`%`!0`4`%`&9K7_(&U;_KRF_]`-`&G0`4`%`!
M0`4`%`!0`4`%`!0!QG@__7^,O^QBG_\`14-`$\__`!]:Q_V$M/\`_0H:^7R;
M_D:YA_BI_P#IN)Z6+_W6AZ2_]*9UE?4'FA0`4`%`!0`4`%`!0!F:U_R!M6_Z
M\IO_`$`T`0V'_(4U[_KM#_Z*6OE\F_Y&N8?XJ?\`Z;B>EB_]UH>DO_2F8L?_
M`"4.Z_[%V'_THEKZ@\T[.@`H`*`"@`H`*`"@`H`*`,+7O]5IG_83M?\`T8*`
M-V@`H`*`"@`H`*`"@`H`S-:_Y`VK?]>4W_H!H`-:_P"0-JW_`%Y3?^@&@#3H
M`*`"@`H`*`"@`H`*`"@#,E_Y#-A_UY7/_H<%`!I/_'K+_P!?MW_Z/DH`-)_X
M]9?^OV[_`/1\E`&G0`4`%`'F_BC_`)'_`.%__774_P#TE-<.+_BT?\3_`/2)
M'9A?X=;_``K_`-*B+X'_`.1F^,?_`&-]O_Z9-*HPG\6M_B7_`*1$,3_#H_X?
M_;I'H]=QQA0`4`%`&9+_`,AFP_Z\KG_T."@`TG_CUE_Z_;O_`-'R4`:=`!0`
M4`%`!0`4`%`!0!A:]_JM,_["=K_Z,%`%K5O^/6+_`*_;3_T?'0!IT`%`!0`4
M`%`!0`4`%`&9K7_(&U;_`*\IO_0#0!IT`%`!0`4`%`!0`4`%`!0`4`<9X/\`
M]?XR_P"QBG_]%0T`3S_\?6L?]A+3_P#T*&OE\F_Y&N8?XJ?_`*;B>EB_]UH>
MDO\`TIG65]0>:%`!0`4`%`!0`4`%`&9K7_(&U;_KRF_]`-`$-A_R%->_Z[0_
M^BEKY?)O^1KF'^*G_P"FXGI8O_=:'I+_`-*9BQ_\E#NO^Q=A_P#2B6OJ#S3L
MZ`"@`H`*`"@`H`*`"@`H`PM>_P!5IG_83M?_`$8*`-V@`H`*`"@`H`*`"@`H
M`S-:_P"0-JW_`%Y3?^@&@`UK_D#:M_UY3?\`H!H`TZ`"@`H`*`"@`H`*`"@`
MH`S)?^0S8?\`7E<_^AP4`&D_\>LO_7[=_P#H^2@`TG_CUE_Z_;O_`-'R4`:=
M`!0`4`>;^*/^1_\`A?\`]==3_P#24UPXO^+1_P`3_P#2)'9A?X=;_"O_`$J(
MO@?_`)&;XQ_]C?;_`/IDTJC"?Q:W^)?^D1#$_P`.C_A_]ND>CUW'&%`!0`4`
M9DO_`"&;#_KRN?\`T."@`TG_`(]9?^OV[_\`1\E`&G0`4`%`!0`4`%`!0`4`
M86O?ZK3/^PG:_P#HP4`6M6_X]8O^OVT_]'QT`:=`!0`4`%`!0`4`%`!0!F:U
M_P`@;5O^O*;_`-`-`&G0`4`%`!0`4`%`!0`4`%`!0!QG@_\`U_C+_L8I_P#T
M5#0!//\`\?6L?]A+3_\`T*&OE\F_Y&N8?XJ?_IN)Z6+_`-UH>DO_`$IG65]0
M>:%`!0`4`%`!0`4`%`&9K7_(&U;_`*\IO_0#0!AMIMY>ZOK+6NOZMHZQR1!D
MM([5@Y\I>3YT3G/T(KX_+*,ZN;8_EJ./O0VY?^?<>Z9[-:K"EA:"E!/26]_Y
MGV:,S2[.XLO'EY%<ZI?ZN[:!"XFNTA5U'GR#:!$B+CC/(SR>>F/JZ-.5&-I2
M<O6WZ)'EU9QF[QBH^E_U;/0JU,@H`*`"@`H`*`"@`H`*`,+7O]5IG_83M?\`
MT8*`-V@`H`*`"@`H`*`"@`H`R]<!.BZP`Q4FRF`(QD?(?6@#.UFQNETC53_;
M.I,%LYCM*6^#\AXXCH`TOL%U_P!!K4_^_=O_`/&Z`#[!=?\`0:U/_OW;_P#Q
MN@`^P77_`$&M3_[]V_\`\;H`/L%U_P!!K4_^_=O_`/&Z`#[!=?\`0:U/_OW;
M_P#QN@`^P77_`$&M3_[]V_\`\;H`/L%U_P!!K4_^_=O_`/&Z`#[!=?\`0:U/
M_OW;_P#QN@`^P77_`$&M3_[]V_\`\;H`S);"Z_MFP_XG6I_\>5S_`,L[?^_!
M_P!,Z`+^B(T=BZ-+),RWET"[A0Q_?R==H`_(4`2:3_QZR_\`7[=_^CY*`-.@
M`H`*`/*_&UK/=^-_AA#;ZC>:7(9]2(GM5B9P!:GC$J.N#]*\W,(2G.C&,G'W
MMU;^2?=-'H8&:IPJN44_=V=_YH]FA_PZMY;37?B];SWUUJ,L?B^#=<7"QK(^
M=&TLC(C55XSCA1P!U/-/`0=.=:,I-^]N[?R1[)+\!8V2G&DXJWN[*_\`-+NV
MSU&O1.`*`"@`H`Q+V"2;5].$5W<6A6SN23"L9)^>#@[U:@"II%A="UE_XG6I
M_P#'[=_\L[?_`)[R?],Z`-/[!=?]!K4_^_=O_P#&Z`#[!=?]!K4_^_=O_P#&
MZ`#[!=?]!K4_^_=O_P#&Z`#[!=?]!K4_^_=O_P#&Z`#[!=?]!K4_^_=O_P#&
MZ`#[!=?]!K4_^_=O_P#&Z`#[!=?]!K4_^_=O_P#&Z`#[!=?]!K4_^_=O_P#&
MZ`,37+&Y6+3LZQJ+9U*V`!2WX^<<\1T`7-2L[B."W=M5OYE6]M"8W2`*?W\?
M!VQ@_D:`.BH`*`"@`H`*`"@`H`*`,S6O^0-JW_7E-_Z`:`-.@`H`*`"@`H`*
M`"@`H`*`"@#S/0-,O;V]\7RVWB+6='C77YD,-I%:,A/EQ'<?-A=L\@<''`XZ
MYYJU"=1WC4<?)<OZQ9T4JT*2M*FGZ\WZ-&M#;RVG]J6\]]=:C+'J5ANN+A8U
MD?+Q$9$:JO&<<*.`.IYKYW(H.GF>/C*3?O0U=O\`GW'LDOP.W'R4\/0E%6T>
MBO\`S/NV_P`3MJ^K/*"@`H`*`"@`H`*`"@!KHDB/%(BO&ZE61AD$'J"/2@#,
M&A:(I8C1]*4M]XBTC&?KQ4QIQ@W**LWOYC;=K=A@\.^'UG:Y&A:.MRR")I19
M1AR@)(4G&<`L3CW/K5")?[%T;_H$Z9_X"I_A0`?V+HW_`$"=,_\``5/\*`#^
MQ=&_Z!.F?^`J?X4`']BZ-_T"=,_\!4_PH`/[%T;_`*!.F?\`@*G^%`!_8NC?
M]`G3/_`5/\*`#^Q=&_Z!.F?^`J?X4`']BZ-_T"=,_P#`5/\`"@`_L71O^@3I
MG_@*G^%`#6T+1&QNT;2FVD,,VD9P1T/2@!W]BZ-_T"=,_P#`5/\`"@`_L71O
M^@3IG_@*G^%`!_8NC?\`0)TS_P`!4_PH`/[%T;_H$Z9_X"I_A0`?V+HW_0)T
MS_P%3_"@`_L71O\`H$Z9_P"`J?X4`']BZ-_T"=,_\!4_PH`/[%T;_H$Z9_X"
MI_A0!1U*Q\/:?I][>W6D:48+6!Y74VL?S`*21T[XH`Y'R]1LQ%?ZWX:\+Q:)
M.\<<L$=DOGVRNP3,C%BK`$@G`Z?0T`=Y_8NC?]`G3/\`P%3_``H`/[%T;_H$
MZ9_X"I_A0`?V+HW_`$"=,_\``5/\*`#^Q=&_Z!.F?^`J?X4`']BZ-_T"=,_\
M!4_PH`/[%T;_`*!.F?\`@*G^%`"'1M%4$G2=+4+R2;6,8_2@#AY8]1O9;NYT
M+P[X8&E6,TD`-S9!Y+HHQ5C&58``,K#D<\8H`ZW3['0=0LK:]@TG3/+N$#`?
M9HSM/<=.H.1^%`%O^P]%W!O['TO<H(!^R1Y`[]O84`"Z'HJ#"Z/I:C).!:1C
MD\GM0`+H>BH,+H^EJ,DX%I&.3R>U`"_V+HW_`$"=,_\``5/\*`#^Q=&_Z!.F
M?^`J?X4`']BZ-_T"=,_\!4_PH`Y7Q?9Z/HNDG7+?P[X>GU"PG@@@>XL$;RUF
MGCBDP1@C*MV/4#.<8I-(:;6B.FC\/:!"TSQ:'I$3W#B25ELXU+L%"@L0.3M5
M1D]E`[4));`V]B3^Q=&_Z!.F?^`J?X4Q!_8NC?\`0)TS_P`!4_PH`/[%T;_H
M$Z9_X"I_A0`?V+HW_0)TS_P%3_"@!/[#T7<&_L?2]R@@'[)'D#OV]A0`+H>B
MH,+H^EJ,DX%I&.3R>U`&'K<6F6"P6VGZ#I5[JMVX2"W-O&..<L<XX`!SS0!2
MTFV>&^72O$>B>&Q<SQF6UN+*R$<4NW[RA6+-N`Y^E`'5?V+HW_0)TS_P%3_"
M@`_L71O^@3IG_@*G^%`!_8NC?]`G3/\`P%3_``H`/[%T;_H$Z9_X"I_A0`?V
M+HW_`$"=,_\``5/\*`#^Q=&_Z!.F?^`J?X4`9^IV/AW3K.6[NM(THQP#<JFU
MC^9QRH''7/2@#E4COK1[>]UWPUX9AT6XD16CCLU$UID_*TK%BI`./NCN/2@#
MNO[%T;_H$Z9_X"I_A0`?V+HW_0)TS_P%3_"@`_L71O\`H$Z9_P"`J?X4`']B
MZ-_T"=,_\!4_PH`/[%T;_H$Z9_X"I_A0`?V+HW_0)TS_`,!4_P`*`#^Q=&_Z
M!.F?^`J?X4`']BZ-_P!`G3/_``%3_"@!&T/164JVCZ6RL,$&TC((_*@!?[%T
M;_H$Z9_X"I_A0`?V+HW_`$"=,_\``5/\*`#^Q=&_Z!.F?^`J?X4`']BZ-_T"
M=,_\!4_PH`/[%T;_`*!.F?\`@*G^%`!_8NC?]`G3/_`5/\*`#^Q=&_Z!.F?^
M`J?X4`']BZ-_T"=,_P#`5/\`"@`_L71O^@3IG_@*G^%`!_8NC?\`0)TS_P`!
M4_PH`BB\.^'X#,T.A:/"UP_FRE+*-2[X`W-@<G"@9/8#TH`E31-&BD$L>D:9
M'*KK('6UC!#+@J<XZC`P>V*F-.,&Y15F]_,;;M;L:=4(*`"@`H`*`"@`H`*`
M"@"E/J.GVC^5<W]E;2#G9+.J'\B:`(?[:T;_`*"VF?\`@4G^-`!_;6C?]!;3
M/_`I/\:`#^VM&_Z"VF?^!2?XT`']M:-_T%M,_P#`I/\`&@`_MK1O^@MIG_@4
MG^-`!_;6C?\`06TS_P`"D_QH`/[:T;_H+:9_X%)_C0`?VUHW_06TS_P*3_&@
M`_MK1O\`H+:9_P"!2?XT`']M:-_T%M,_\"D_QH`/[:T;_H+:9_X%)_C0`?VU
MHW_06TS_`,"D_P`:`#^VM&_Z"VF?^!2?XT`']M:-_P!!;3/_``*3_&@`_MK1
MO^@MIG_@4G^-`!_;6C?]!;3/_`I/\:`#^VM&_P"@MIG_`(%)_C0`?VUHW_06
MTS_P*3_&@`_MK1O^@MIG_@4G^-`&=JUSH.K:;>Z=+J^F(MW"\2R"YC+1,5(#
MKSPPSD$>E`'(-X@?69F\+ZG<:';"W$4E[?Q:@KI.JE&(C7:,%N`<D;<MC=@9
M`/0/[:T;_H+:9_X%)_C0`?VUHW_06TS_`,"D_P`:`#^VM&_Z"VF?^!2?XT`'
M]M:-_P!!;3/_``*3_&@`_MK1O^@MIG_@4G^-`!_;6C?]!;3/_`I/\:`$;6=%
M92K:KI;*PP0;F,@C\Z`.`FU]_#CG1K"[T2[MM5NIFT^Z^W*HLO,?<5DCP<JK
M2?+@\J,87:,@'8Z7=Z%I>GVMA%K.FNMLN"QN4&YB22<9XY)XH`O_`-M:-_T%
MM,_\"D_QH`/[:T;_`*"VF?\`@4G^-`!_;6C?]!;3/_`I/\:`#^VM&_Z"VF?^
M!2?XT`']M:-_T%M,_P#`I/\`&@`_MK1O^@MIG_@4G^-`'%?$+5=+F\*7<<.I
M6$LAO+$A4N$8X%W"3P#Z`F@#M?[:T;_H+:9_X%)_C0`?VUHW_06TS_P*3_&@
M`_MK1O\`H+:9_P"!2?XT`']M:-_T%M,_\"D_QH`/[:T;_H+:9_X%)_C0`?VU
MHW_06TS_`,"D_P`:`#^VM&_Z"VF?^!2?XT`8&L3Z?<36>IZ9K&BKJFG-F-+B
M\58Y$.0Z$C)7()^;#8]#0!E:#K]IXCDT[Q-?7FDZ9:1V[&PL_MJO*"^0SRDA
M=IP`-@W=,Y[4`=I_;6C?]!;3/_`I/\:`#^VM&_Z"VF?^!2?XT`']M:-_T%M,
M_P#`I/\`&@`_MK1O^@MIG_@4G^-`!_;6C?\`06TS_P`"D_QH`/[:T;_H+:9_
MX%)_C0!FZM/H.K6,MC-K.G1A^4<72':PZ'&><'M0!R*:])X@EN?#VHWF@6D&
MD30IJ5XE^&^U_()`(5*J`#E23N^4@J`W6@#T#^VM&_Z"VF?^!2?XT`']M:-_
MT%M,_P#`I/\`&@`_MK1O^@MIG_@4G^-`!_;6C?\`06TS_P`"D_QH`/[:T;_H
M+:9_X%)_C0`?VUHW_06TS_P*3_&@`_MK1O\`H+:9_P"!2?XT`']M:-_T%M,_
M\"D_QH`/[:T;_H+:9_X%)_C0`?VUHW_06TS_`,"D_P`:`#^VM&_Z"VF?^!2?
MXT`']M:-_P!!;3/_``*3_&@`_MK1O^@MIG_@4G^-`!_;6C?]!;3/_`I/\:`#
M^VM&_P"@MIG_`(%)_C0`?VUHW_06TS_P*3_&@`_MK1O^@MIG_@4G^-`!_;6C
M?]!;3/\`P*3_`!H`/[:T;_H+:9_X%)_C0`?VUHW_`$%M,_\``I/\:`+D%S;7
M2>9:W$%Q'TW1.''YB@">@`H`*`"@`H`*`"@`H`J7]PUE8WETJAFM('E"G@$J
MI./TH`\VOO$.F:'K6KP>(-?\/6,\KQ-$MS8.VY?+7E1YG`KCQ./P^":C6FE<
MZL/@:^*3=&+=B+0M3L-?\4WKZ%K&@:E$-*B6?RM/8QJRROM^4R<-^\;D'D8S
MT%=N$K8/&8:5;#R3FI).U]K-KK;>_2_=['+B:.+P>(C1K1:@TVMM[I/I?:W6
MWEN=Y_9EY_STT+_P5M_\=I`']F7G_/30O_!6W_QV@`_LR\_YZ:%_X*V_^.T`
M']F7G_/30O\`P5M_\=H`/[,O/^>FA?\`@K;_`..T`']F7G_/30O_``5M_P#'
M:`#^S+S_`)Z:%_X*V_\`CM`!_9EY_P`]-"_\%;?_`!V@"M/:WD$ME%G0F^V3
M&'/]F,-N(W?/^LY^YC\:`+/]F7G_`#TT+_P5M_\`':`#^S+S_GIH7_@K;_X[
M0`?V9>?\]-"_\%;?_':`#^S+S_GIH7_@K;_X[0`?V9>?\]-"_P#!6W_QV@`_
MLR\_YZ:%_P""MO\`X[0`?V9>?\]-"_\`!6W_`,=H`/[,O/\`GIH7_@K;_P".
MT`']F7G_`#TT+_P5M_\`':`*U[:WEE9W=WG0I/LD+S;/[,8;MH)QGS..E`%@
M:5=!BX.@ASP6_LHY_P#1M`"_V9>?\]-"_P#!6W_QV@`_LR\_YZ:%_P""MO\`
MX[0`?V9>?\]-"_\`!6W_`,=H`/[,O/\`GIH7_@K;_P".T`']F7G_`#TT+_P5
MM_\`':`#^S+S_GIH7_@K;_X[0`?V9>?\]-"_\%;?_':`$.E73%2QT%BO*DZ4
M3C_R+0!7GM;R"6RBSH3?;)C#G^S&&W$;OG_6<_<Q^-`%G^S+S_GIH7_@K;_X
M[0`?V9>?\]-"_P#!6W_QV@`_LR\_YZ:%_P""MO\`X[0`?V9>?\]-"_\`!6W_
M`,=H`/[,O/\`GIH7_@K;_P".T`']F7G_`#TT+_P5M_\`':`/*_$&N66@_$33
M[#7]6\/V%D_AR:>!9].(B:0W,0;Y0^2V$7!)P,'`Y)KRL9C:."Q-/VTK)QE^
M#@>GA,'6Q>'G[&-[./Y2-'X;7<OB#3/$%W9WVC7EA!XCU&"UE;3RX*"4M\I#
M@[=S-@')`XS@#&N65H8BA[2F[IRG_P"E,RS&C+#UO9S5FE'_`-)1Z'_9EY_S
MTT+_`,%;?_':]`X2CJ4-YI]H]UC0YMKQIL_LUE^\ZKU\P]-V:`+W]F7G_/30
MO_!6W_QV@`_LR\_YZ:%_X*V_^.T`']F7G_/30O\`P5M_\=H`K):WC7D]IG0A
MY$,<V_\`LQN=Q<8QYG;9^M`%G^S+S_GIH7_@K;_X[0`BZ5=1J$0Z"B+P%72B
M`/\`R+0`O]F7G_/30O\`P5M_\=H`/[,O/^>FA?\`@K;_`..T`']F7G_/30O_
M``5M_P#':`#^S+S_`)Z:%_X*V_\`CM`!_9EY_P`]-"_\%;?_`!V@`_LR\_YZ
M:%_X*V_^.T`']F7G_/30O_!6W_QV@"I-9W5M/:(HT$M?SF)F&ED$8C=LG]YS
M]S'XT`6_[,O/^>FA?^"MO_CM`!_9EY_STT+_`,%;?_':`#^S+S_GIH7_`(*V
M_P#CM`!_9EY_STT+_P`%;?\`QV@`_LR\_P">FA?^"MO_`([0`?V9>?\`/30O
M_!6W_P`=H`/[,O/^>FA?^"MO_CM`!_9EY_STT+_P5M_\=H`/[,O/^>FA?^"M
MO_CM`$<]C>00S2[M#;R4+X_LQAG`S_SUH`BLK6\O+.TN\Z%']JA2;9_9C';N
M`.,^9SUH`L_V9>?\]-"_\%;?_':`#^S+S_GIH7_@K;_X[0`?V9>?\]-"_P#!
M6W_QV@`_LR\_YZ:%_P""MO\`X[0`?V9>?\]-"_\`!6W_`,=H`/[,O/\`GIH7
M_@K;_P".T`']F7G_`#TT+_P5M_\`':`#^S+S_GIH7_@K;_X[0!YQ;^(=%T*^
MUZWUOQ!X<L+V?4I)1%<Z>Q^152)2H#X5<1=/4$]31FM?!95.G&<E%RBI/?6^
ME]6^W2R\KW#+*.+S&$Y0BY*,G%;:6UMHEWZW?F;^@:LUV^HZGI>HZ5?Z7/?6
ML*M!:.BL&*1ML^?Y<$GL>165"O3Q$%4I.Z9K6HSPTW3J*S1Z+6ID%`!0`4`%
M`!0`4`%`&9K7_(&U;_KRF_\`0#0!SXU_0M'UK78M6UK2=+DFEA:-+N\C@+`1
M+R`Q&17/6Q=##-*K-1]6D;TL+6KJ]*#=NR;,K2-3T[6/B)JMWI%]::I9P>'+
M2&2XM)5GC60W%P0A=21NP,XSG'-+!XBE7E6=*:?\/9I[>U_S0\50JT(TE4BU
M\>Z:W]G_`),](KI.<*`"@`H`*`"@`H`*`,R__P"/K1?^OUO_`$1-0!IT`%`!
M0`4`%`!0`4`%`!0!F:U_R!M6_P"O*;_T`T`:=`!0`4`%`!0`4`%`!0`4`9E_
M_P`?6B_]?K?^B)J`-.@`H`*`"@`H`*`/-V_Y*[#_`-B?)_Z5I7#4_P!\I_X9
M?G`[(?[I/_%'\IA\-_\`5^-_^QPU+_T-:,O_`(3_`,4__2Y!COXB_P`,/_24
M>D5W'&87B3_D$3?]=K?_`-')0!NT`%`!0!F1?\AF_P#^O*V_]#GH`TZ`"@`H
M`*`"@`H`*`"@`H`S+_\`X^M%_P"OUO\`T1-0!IT`%`!0`4`%`!0`4`%`!0!5
MO?\`CSN_^N+_`,C0!6T7_D#:3_UY0_\`H`H`TZ`"@`H`*`"@`H`*`"@#S_2O
M$GA[2+KQ%8ZMKNCZ5>)J\SF"\O([=]K*C*VUR#@@@@]#73F^8X2G*E"56*:A
M&ZYE=;Z/71G/E6`Q4HU)1I2LYNWNO7TTU)[>^LM1?6+S3KRUO[.;4]/\N>VE
M66-L/$#AE)!P01]0:XZ56%:*G3::[K4ZZE.=&7)-6:Z/0[FK("@`H`*`"@`H
M`*`"@#,UK_D#:M_UY3?^@&@"KIO_`"%_$7_7:#_T2M`&[0`4`%`!0`4`%`!0
M`4`%`&9?_P#'UHO_`%^M_P"B)J`-.@`H`*`"@`H`*`"@`H`*`,S6O^0-JW_7
ME-_Z`:`-.@`H`*`"@`H`*`"@`H`*`,R__P"/K1?^OUO_`$1-0!IT`%`!0`4`
M%`!0!YNW_)78?^Q/D_\`2M*X:G^^4_\`#+\X'9#_`'2?^*/Y3#X;_P"K\;_]
MCAJ7_H:T9?\`PG_BG_Z7(,=_$7^&'_I*/2*[CC,+Q)_R")O^NUO_`.CDH`W:
M`"@`H`S(O^0S?_\`7E;?^AST`:=`!0`4`%`!0`4`%`!0`4`9E_\`\?6B_P#7
MZW_HB:@#3H`*`"@`H`*`"@`H`*`"@"K>_P#'G=_]<7_D:`*VB_\`(&TG_KRA
M_P#0!0!IT`%`!0`4`%`!0`4`%`!0!Q\O_'YKO_83T[^<-`'84`%`!0`4`%`!
M0`4`%`&9K7_(&U;_`*\IO_0#0!5TW_D+^(O^NT'_`*)6@#=H`*`"@`H`*`"@
M`H`*`"@#,O\`_CZT7_K];_T1-0!IT`%`!0`4`%`!0`4`%`!0!F:U_P`@;5O^
MO*;_`-`-`&G0`4`%`!0`4`%`!0`4`%`&9?\`_'UHO_7ZW_HB:@#3H`*`"@`H
M`*`"@#S=O^2NP_\`8GR?^E:5PU/]\I_X9?G`[(?[I/\`Q1_*8?#?_5^-_P#L
M<-2_]#6C+_X3_P`4_P#TN08[^(O\,/\`TE'I%=QQF%XD_P"01-_UVM__`$<E
M`&[0`4`%`&9%_P`AF_\`^O*V_P#0YZ`-.@`H`*`"@`H`*`"@`H`*`,R__P"/
MK1?^OUO_`$1-0!IT`%`!0`4`%`!0`4`%`!0!5O?^/.[_`.N+_P`C0!6T7_D#
M:3_UY0_^@"@#3H`*`"@`H`*`"@`H`*`"@#CY?^/S7?\`L)Z=_.&@#L*`"@`H
M`*`"@`H`*`"@#,UK_D#:M_UY3?\`H!H`S]&MK:TU3Q%%:V\%M&)X?DB0(/\`
M5+V%:5*LZKYIMM^9%.E"BN6"LO+0Z.LRPH`*`"@`H`*`"@`H`*`,R_\`^/K1
M?^OUO_1$U`&G0`4`%`!0`4`%`!0`4`%`&9K7_(&U;_KRF_\`0#0!FZSHVD)I
M&JLNE::K+9S$$6R`@[#[4`:7]BZ-_P!`G3/_``%3_"@`_L71O^@3IG_@*G^%
M`!_8NC?]`G3/_`5/\*`#^Q=&_P"@3IG_`("I_A0`?V+HW_0)TS_P%3_"@`_L
M71O^@3IG_@*G^%`!_8NC?]`G3/\`P%3_``H`/[%T;_H$Z9_X"I_A0!@Z;86-
MK:^$9K:RM+>9P@:2.%48@VTA.2!ZB@#L:`"@`H`*`"@`H`\W;_DKL/\`V)\G
M_I6E<-3_`'RG_AE^<#LA_ND_\4?RF'PW_P!7XW_['#4O_0UHR_\`A/\`Q3_]
M+D&._B+_``P_])1Z17<<9A>)/^01-_UVM_\`T<E`&[0`4`%`&9%_R&;_`/Z\
MK;_T.>@#3H`*`"@`H`*`"@`H`*`"@#,O_P#CZT7_`*_6_P#1$U`&G0`4`%`!
M0`4`%`!0`4`%`%6]_P"/.[_ZXO\`R-`%;1?^0-I/_7E#_P"@"@#3H`*`"@`H
M`*`"@`H`*`"@#AY[.S?4]:N7M+9KF/4].VRM$I=>8>AZBM8UZD(>SC)I=KZ&
M;HTW+G<5==;:G<5D:!0`4`%`!0`4`%`!0!F:U_R!M6_Z\IO_`$`T`5=-_P"0
MOXB_Z[0?^B5H`W:`"@`H`*`"@`H`*`"@`H`S+_\`X^M%_P"OUO\`T1-0!IT`
M%`!0`4`%`!0`4`%`!0!F:U_R!M6_Z\IO_0#0`:U_R!M6_P"O*;_T`T`:=`!0
M`4`%`!0`4`%`!0!S-I_QX>#O^V?_`*2R4`=-0`4`%`!0`4`%`'F[?\E=A_[$
M^3_TK2N&I_OE/_#+\X'9#_=)_P"*/Y3#X;_ZOQO_`-CAJ7_H:T9?_"?^*?\`
MZ7(,=_$7^&'_`*2CTBNXXS"\2?\`((F_Z[6__HY*`-V@`H`*`,R+_D,W_P#U
MY6W_`*'/0!IT`%`!0`4`%`!0`4`%`!0!F7__`!]:+_U^M_Z(FH`TZ`"@`H`*
M`"@`H`*`"@`H`JWO_'G=_P#7%_Y&@"MHO_(&TG_KRA_]`%`&G0`4`%`!0`4`
M%`!0`4`%`''R_P#'YKO_`&$]._G#0!V%`!0`4`%`!0`4`%`!0!F:U_R!M6_Z
M\IO_`$`T`5=-_P"0OXB_Z[0?^B5H`W:`"@`H`*`"@`H`*`"@`H`S+_\`X^M%
M_P"OUO\`T1-0!IT`%`!0`4`%`!0`4`%`!0!F:U_R!M6_Z\IO_0#0`:U_R!M6
M_P"O*;_T`T`:=`!0`4`%`!0`4`%`!0!S-I_QX>#O^V?_`*2R4`=-0`4`%`!0
M`4`%`'F[?\E=A_[$^3_TK2N&I_OE/_#+\X'9#_=)_P"*/Y3#X;_ZOQO_`-CA
MJ7_H:T9?_"?^*?\`Z7(,=_$7^&'_`*2CTBNXXS"\2?\`((F_Z[6__HY*`-V@
M`H`*`,R+_D,W_P#UY6W_`*'/0!IT`%`!0`4`%`!0`4`%`!0!F7__`!]:+_U^
MM_Z(FH`TZ`"@`H`*`"@`H`*`"@`H`JWO_'G=_P#7%_Y&@"MHO_(&TG_KRA_]
M`%`&G0`4`%`!0`4`%`!0`4`%`''R_P#'YKO_`&$]._G#0!V%`!0`4`%`!0`4
M`%`!0!F:U_R!M6_Z\IO_`$`T`5=-_P"0OXB_Z[0?^B5H`W:`"@`H`*`"@`H`
M*`"@`H`S+_\`X^M%_P"OUO\`T1-0!IT`%`!0`4`%`!0`4`%`!0!F:U_R!M6_
MZ\IO_0#0`:U_R!M6_P"O*;_T`T`:=`!0`4`%`!0`4`%`!0!S-I_QX>#O^V?_
M`*2R4`=-0`4`%`!0`4`%`'F[?\E=A_[$^3_TK2N&I_OE/_#+\X'9#_=)_P"*
M/Y3#X;_ZOQO_`-CAJ7_H:T9?_"?^*?\`Z7(,=_$7^&'_`*2CTBNXXS"\2?\`
M((F_Z[6__HY*`-V@`H`*`,R+_D,W_P#UY6W_`*'/0!IT`%`!0`4`%`!0`4`%
M`!0!F7__`!]:+_U^M_Z(FH`TZ`"@`H`*`"@`H`*`"@`H`JWO_'G=_P#7%_Y&
M@"MHO_(&TG_KRA_]`%`&G0`4`%`!0`4`%`!0`4`%`''R_P#'YKO_`&$]._G#
M0!V%`!0`4`%`!0`4`%`!0!F:U_R!M6_Z\IO_`$`T`5=-_P"0OXB_Z[0?^B5H
M`W:`"@`H`*`"@`H`*`"@`H`S+_\`X^M%_P"OUO\`T1-0!IT`%`!0`4`%`!0`
M4`%`!0!F:U_R!M6_Z\IO_0#0`:U_R!M6_P"O*;_T`T`:=`!0`4`%`!0`4`%`
M!0!S-I_QX>#O^V?_`*2R4`=-0`4`%`!0`4`%`'F[?\E=A_[$^3_TK2N&I_OE
M/_#+\X'9#_=)_P"*/Y3#X;_ZOQO_`-CAJ7_H:T9?_"?^*?\`Z7(,=_$7^&'_
M`*2CTBNXXS"\2?\`((F_Z[6__HY*`-V@`H`*`,R+_D,W_P#UY6W_`*'/0!IT
M`%`!0`4`%`!0`4`%`!0!F7__`!]:+_U^M_Z(FH`TZ`"@`H`*`"@`H`*`"@`H
M`JWO_'G=_P#7%_Y&@"MHO_(&TG_KRA_]`%`&G0`4`%`!0`4`%`!0`4`%`''R
M_P#'YKO_`&$]._G#0!V%`!0`4`%`!0`4`%`!0!F:U_R!M6_Z\IO_`$`T`5=-
M_P"0OXB_Z[0?^B5H`W:`"@`H`*`"@`H`*`"@`H`S+_\`X^M%_P"OUO\`T1-0
M!IT`%`!0`4`%`!0`4`%`!0!F:U_R!M6_Z\IO_0#0`:U_R!M6_P"O*;_T`T`:
M=`!0`4`%`!0`4`%`!0!S-I_QX>#O^V?_`*2R4`=-0`4`%`!0`4`%`'F[?\E=
MA_[$^3_TK2N&I_OE/_#+\X'9#_=)_P"*/Y3#X;_ZOQO_`-CAJ7_H:T9?_"?^
M*?\`Z7(,=_$7^&'_`*2CTBNXXS"\2?\`((F_Z[6__HY*`-V@`H`*`,R+_D,W
M_P#UY6W_`*'/0!IT`%`!0`4`%`!0`4`%`!0!F7__`!]:+_U^M_Z(FH`TZ`"@
M`H`*`"@`H`*`"@`H`JWO_'G=_P#7%_Y&@"MHO_(&TG_KRA_]`%`&G0`4`%`!
M0`4`%`!0`4`%`''R_P#'YKO_`&$]._G#0!V%`!0`4`%`!0`4`%`!0!F:U_R!
MM6_Z\IO_`$`T`5=-_P"0OXB_Z[0?^B5H`W:`"@`H`*`"@`H`*`"@`H`S+_\`
MX^M%_P"OUO\`T1-0!IT`%`!0`4`%`!0`4`%`!0!F:U_R!M6_Z\IO_0#0`:U_
MR!M6_P"O*;_T`T`:=`!0`4`%`!0`4`%`!0!S-I_QX>#O^V?_`*2R4`=-0`4`
M%`!0`4`%`'F[?\E=A_[$^3_TK2N&I_OE/_#+\X'9#_=)_P"*/Y3#X;_ZOQO_
M`-CAJ7_H:T9?_"?^*?\`Z7(,=_$7^&'_`*2CTBNXXS"\2?\`((F_Z[6__HY*
M`-V@`H`*`,R+_D,W_P#UY6W_`*'/0!IT`%`!0`4`%`!0`4`%`!0!F7__`!]:
M+_U^M_Z(FH`TZ`"@`H`*`"@`H`*`"@`H`JWO_'G=_P#7%_Y&@"MHO_(&TG_K
MRA_]`%`&G0`4`%`!0`4`%`!0`4`%`''R_P#'YKO_`&$]._G#0!V%`!0`4`%`
M!0`4`%`!0!F:U_R!M6_Z\IO_`$`T`5=-_P"0OXB_Z[0?^B5H`W:`"@`H`*`"
M@`H`*`"@`H`S+_\`X^M%_P"OUO\`T1-0!IT`%`!0`4`%`!0`4`%`!0!F:U_R
M!M6_Z\IO_0#0`:U_R!M6_P"O*;_T`T`:=`!0`4`%`!0`4`%`!0!S-I_QX>#O
M^V?_`*2R4`=-0`4`%`!0`4`%`'F[?\E=A_[$^3_TK2N&I_OE/_#+\X'9#_=)
M_P"*/Y3#X;_ZOQO_`-CAJ7_H:T9?_"?^*?\`Z7(,=_$7^&'_`*2CTBNXXS"\
M2?\`((F_Z[6__HY*`-V@`H`*`,R+_D,W_P#UY6W_`*'/0!IT`%`!0`4`%`!0
M`4`%`!0!F7__`!]:+_U^M_Z(FH`TZ`"@`H`*`"@`H`*`"@`H`JWO_'G=_P#7
M%_Y&@"MHO_(&TG_KRA_]`%`&G0`4`%`!0`4`%`!0`4`%`''R_P#'YKO_`&$]
M._G#0!V%`!0`4`%`!0`4`%`!0!F:U_R!M6_Z\IO_`$`T`5=-_P"0OXB_Z[0?
M^B5H`W:`"@`H`*`"@`H`*`"@`H`S+_\`X^M%_P"OUO\`T1-0!IT`%`!0`4`%
M`!0`4`%`!0!F:U_R!M6_Z\IO_0#0`:U_R!M6_P"O*;_T`T`:=`!0`4`%`!0`
M4`%`!0!S-I_QX>#O^V?_`*2R4`=-0`4`%`!0`4`%`'F[?\E=A_[$^3_TK2N&
MI_OE/_#+\X'9#_=)_P"*/Y3#X;_ZOQO_`-CAJ7_H:T9?_"?^*?\`Z7(,=_$7
M^&'_`*2CTBNXXS"\2?\`((F_Z[6__HY*`-V@`H`*`,R+_D,W_P#UY6W_`*'/
M0!IT`%`!0`4`%`!0`4`%`!0!F7__`!]:+_U^M_Z(FH`TZ`"@`H`*`"@`H`*`
M"@`H`JWO_'G=_P#7%_Y&@"MHO_(&TG_KRA_]`%`&G0`4`%`!0`4`%`!0`4`%
M`''R_P#'YKO_`&$]._G#0!V%`!0`4`%`!0`4`%`!0!F:U_R!M6_Z\IO_`$`T
M`<S;^*/#-CJ^N_;?$6A6?G2PM'Y]_%'N`B4$C+<\UGBJU/`R4,3)0?:6GYFF
M&I3QD>;#IR2[:_D=%IOB#0-8EE@TC6](U2:W4/+'9WD<[(I.`6"DX!(//M2H
M5Z>)BY49*26]G>WW!6HU,,U&K%Q;VNK&O6IF%`!0`4`%`!0`4`%`&9?_`/'U
MHO\`U^M_Z(FH`TZ`"@`H`*`"@`H`*`"@`H`S-:_Y`VK?]>4W_H!H`SM7U?29
M-)U2*+5-.>1[2541;E"22AP`,]:`-'^VM&_Z"VF?^!2?XT`']M:-_P!!;3/_
M``*3_&@`_MK1O^@MIG_@4G^-`!_;6C?]!;3/_`I/\:`#^VM&_P"@MIG_`(%)
M_C0`?VUHW_06TS_P*3_&@`_MK1O^@MIG_@4G^-`!_;6C?]!;3/\`P*3_`!H`
MPM/O;.:W\)6T-W;2W$.S?$DJLRXMI`<@'(P>*`.PH`*`"@`H`*`"@#S=O^2N
MP_\`8GR?^E:5PU/]\I_X9?G`[(?[I/\`Q1_*8?#?_5^-_P#L<-2_]#6C+_X3
M_P`4_P#TN08[^(O\,/\`TE'I%=QQF%XD_P"01-_UVM__`$<E`&[0`4`%`&9%
M_P`AF_\`^O*V_P#0YZ`-.@`H`*`"@`H`*`"@`H`*`,R__P"/K1?^OUO_`$1-
M0!IT`%`!0`4`%`!0`4`%`!0!5O?^/.[_`.N+_P`C0!6T7_D#:3_UY0_^@"@#
M3H`*`"@`H`*`"@`H`*`.>N?%WA2RN)[.[\3^'K2[M6V303:C#&\;8!PREL@X
M(X/K7/6Q=#"RY*LU%]FTGKMN;T<+6Q$>>E!M=TF]CGH=:T:]NM6>QU;3+M+G
M4]/$+0722"3#1`[2#SR"./2NJC%XBE[:DKP[K5??L<]62P]3V-3279Z/[MST
M*I&%`!0`4`%`!0`4`%`&9K7_`"!M6_Z\IO\`T`T`<I<6'B.[US6VT3Q#::+$
MDD(D2;2Q=EV\I<$$R+CZ<UQXFEB*C7L:BC_V[?\`5'5AZM"FFJL'+YV_1D&B
M:9JMCXSNI]9U>#6+VXT5(UEBLA:*L:S,0NW>V3EV.<]QZ5Z&$P-2A@YXBK/F
ME*45M;2*DUU?\S.+%8R%;%PH4H<L8Q;WOK)Q79?RH]%K,L*`"@`H`*`"@`H`
M*`,R_P#^/K1?^OUO_1$U`&G0`4`%`!0`4`%`!0`4`%`&9K7_`"!M6_Z\IO\`
MT`T`:=`!0`4`%`!0`4`%`!0`4`9E_P#\?6B_]?K?^B)J`-.@`H`*`"@`H`*`
M/-V_Y*[#_P!B?)_Z5I7#4_WRG_AE^<#LA_ND_P#%'\IA\-_]7XW_`.QPU+_T
M-:,O_A/_`!3_`/2Y!COXB_PP_P#24>D5W'&87B3_`)!$W_7:W_\`1R4`;M`!
M0`4`9D7_`"&;_P#Z\K;_`-#GH`TZ`"@`H`*`"@`H`*`"@`H`S+__`(^M%_Z_
M6_\`1$U`&G0`4`%`!0`4`%`!0`4`%`%6]_X\[O\`ZXO_`"-`%;1?^0-I/_7E
M#_Z`*`-.@`H`*`"@`H`*`"@`H`\KTS1O$LE]XGN=#\36>CVUUK4SR03:2+LF
M0*BE@WF+@;57C';WI9ME]>E6C5P]514XQ;3C?514=[KI%%99CJ$Z3IUJ=W"4
MDGS6TYG+L^K9K6$&H6HU:'5+^+4[Y-3L/-N8[;[.K_/$1A-S;<#`ZG.,]ZSH
M1J0@HU97?>UOPU+K2A*;=.-EVO?\3OJU,@H`*`"@`H`*`"@`H`S-:_Y`VK?]
M>4W_`*`:`*NF_P#(7\1?]=H/_1*T`5O^9Q_[@W_M:O5_YEG_`&__`.VGF?\`
M,P_[<_\`;CIJ\H],*`"@`H`*`"@`H`*`,R__`./K1?\`K];_`-$34`:=`!0`
M4`%`!0`4`%`!0`4`9FM?\@;5O^O*;_T`T`:=`!0`4`%`!0`4`%`!0`4`9E__
M`,?6B_\`7ZW_`*(FH`TZ`"@`H`*`"@`H`\W;_DKL/_8GR?\`I6E<-3_?*?\`
MAE^<#LA_ND_\4?RF'PW_`-7XW_['#4O_`$-:,O\`X3_Q3_\`2Y!COXB_PP_]
M)1Z17<<9A>)/^01-_P!=K?\`]')0!NT`%`!0!F1?\AF__P"O*V_]#GH`TZ`"
M@`H`*`"@`H`*`"@`H`S+_P#X^M%_Z_6_]$34`:=`!0`4`%`!0`4`%`!0`4`5
M;W_CSN_^N+_R-`%;1?\`D#:3_P!>4/\`Z`*`-.@`H`*`"@`H`*`"@`H`YGPU
M_P`Q_P#[#-Q_[+7JYK_RY_P1_4\S+?\`E[_CE^A5E_X_-=_[">G?SAKRCTSL
M*`"@`H`*`"@`H`*`"@#,UK_D#:M_UY3?^@&@"KIO_(7\1?\`7:#_`-$K0!6_
MYG'_`+@W_M:O5_YEG_;_`/[:>9_S,/\`MS_VXZ:O*/3"@`H`*`"@`H`*`"@#
M,O\`_CZT7_K];_T1-0!IT`%`!0`4`%`!0`4`%`!0!F:U_P`@;5O^O*;_`-`-
M`&G0`4`%`!0`4`%`!0`4`%`&9?\`_'UHO_7ZW_HB:@#3H`*`"@`H`*`"@#S=
MO^2NP_\`8GR?^E:5PU/]\I_X9?G`[(?[I/\`Q1_*8?#?_5^-_P#L<-2_]#6C
M+_X3_P`4_P#TN08[^(O\,/\`TE'I%=QQF%XD_P"01-_UVM__`$<E`&[0`4`%
M`&9%_P`AF_\`^O*V_P#0YZ`-.@`H`*`"@`H`*`"@`H`*`,R__P"/K1?^OUO_
M`$1-0!IT`%`!0`4`%`!0`4`%`!0!5O?^/.[_`.N+_P`C0!6T7_D#:3_UY0_^
M@"@#3H`*`"@`H`*`"@`H`*`.9\-?\Q__`+#-Q_[+7JYK_P`N?\$?U/,RW_E[
M_CE^A5E_X_-=_P"PGIW\X:\H],["@`H`*`"@`H`*`"@`H`S-:_Y`VK?]>4W_
M`*`:`*NF_P#(7\1?]=H/_1*T`5O^9Q_[@W_M:O5_YEG_`&__`.VGF?\`,P_[
M<_\`;CIJ\H],*`"@`H`*`"@`H`*`,R__`./K1?\`K];_`-$34`:=`!0`4`%`
M!0`4`%`!0`4`9FM?\@;5O^O*;_T`T`:=`!0`4`%`!0`4`%`!0`4`9E__`,?6
MB_\`7ZW_`*(FH`TZ`"@`H`*`"@`H`\W;_DKL/_8GR?\`I6E<-3_?*?\`AE^<
M#LA_ND_\4?RF'PW_`-7XW_['#4O_`$-:,O\`X3_Q3_\`2Y!COXB_PP_])1Z1
M7<<9A>)/^01-_P!=K?\`]')0!NT`%`!0!F1?\AF__P"O*V_]#GH`TZ`"@`H`
M*`"@`H`*`"@`H`S+_P#X^M%_Z_6_]$34`:=`!0`4`%`!0`4`%`!0`4`5;W_C
MSN_^N+_R-`%;1?\`D#:3_P!>4/\`Z`*`-.@`H`*`"@`H`*`"@`H`YGPU_P`Q
M_P#[#-Q_[+7JYK_RY_P1_4\S+?\`E[_CE^A5E_X_-=_[">G?SAKRCTSL*`"@
M`H`*`"@`H`*`"@#,UK_D#:M_UY3?^@&@"KIO_(7\1?\`7:#_`-$K0!6_YG'_
M`+@W_M:O5_YEG_;_`/[:>9_S,/\`MS_VXZ:O*/3"@`H`*`"@`H`*`"@#,O\`
M_CZT7_K];_T1-0!IT`%`!0`4`%`!0`4`%`!0!F:U_P`@;5O^O*;_`-`-`&G0
M`4`%`!0`4`%`!0`4`%`&9?\`_'UHO_7ZW_HB:@#3H`*`"@`H`*`"@#S=O^2N
MP_\`8GR?^E:5PU/]\I_X9?G`[(?[I/\`Q1_*8?#?_5^-_P#L<-2_]#6C+_X3
M_P`4_P#TN08[^(O\,/\`TE'I%=QQF%XD_P"01-_UVM__`$<E`&[0`4`%`&9%
M_P`AF_\`^O*V_P#0YZ`-.@`H`*`"@`H`*`"@`H`*`,R__P"/K1?^OUO_`$1-
M0!IT`%`!0`4`%`!0`4`%`!0!5O?^/.[_`.N+_P`C0!6T7_D#:3_UY0_^@"@#
M3H`*`"@`H`*`"@`H`*`.9\-?\Q__`+#-Q_[+7JYK_P`N?\$?U/,RW_E[_CE^
MA5E_X_-=_P"PGIW\X:\H],["@`H`*`"@`H`*`"@`H`S-:_Y`VK?]>4W_`*`:
M`*NF_P#(7\1?]=H/_1*T`5O^9Q_[@W_M:O5_YEG_`&__`.VGF?\`,P_[<_\`
M;CIJ\H],*`"@`H`*`"@`H`*`,R__`./K1?\`K];_`-$34`:=`!0`4`%`!0`4
M`%`!0`4`9FM?\@;5O^O*;_T`T`:=`!0`4`%`!0`4`%`!0`4`9E__`,?6B_\`
M7ZW_`*(FH`TZ`"@`H`*`"@`H`\W;_DKL/_8GR?\`I6E<-3_?*?\`AE^<#LA_
MND_\4?RF'PW_`-7XW_['#4O_`$-:,O\`X3_Q3_\`2Y!COXB_PP_])1Z17<<9
MA>)/^01-_P!=K?\`]')0!NT`%`!0!F1?\AF__P"O*V_]#GH`TZ`"@`H`*`"@
M`H`*`"@`H`S+_P#X^M%_Z_6_]$34`:=`!0`4`%`!0`4`%`!0`4`5;W_CSN_^
MN+_R-`%;1?\`D#:3_P!>4/\`Z`*`-.@`H`*`"@`H`*`"@`H`YGPU_P`Q_P#[
M#-Q_[+7JYK_RY_P1_4\S+?\`E[_CE^A5E_X_-=_[">G?SAKRCTSL*`"@`H`*
M`"@`H`*`"@#,UK_D#:M_UY3?^@&@"KIO_(7\1?\`7:#_`-$K0!6_YG'_`+@W
M_M:O5_YEG_;_`/[:>9_S,/\`MS_VXZ:O*/3"@`H`*`"@`H`*`"@#,O\`_CZT
M7_K];_T1-0!IT`%`!0`4`%`!0`4`%`!0!F:U_P`@;5O^O*;_`-`-`&G0`4`%
M`!0`4`%`!0`4`%`&9?\`_'UHO_7ZW_HB:@#3H`*`"@`H`*`"@#S=O^2NP_\`
M8GR?^E:5PU/]\I_X9?G`[(?[I/\`Q1_*8?#?_5^-_P#L<-2_]#6C+_X3_P`4
M_P#TN08[^(O\,/\`TE'I%=QQF%XD_P"01-_UVM__`$<E`&[0`4`%`&9%_P`A
MF_\`^O*V_P#0YZ`-.@`H`*`"@`H`*`"@`H`*`,R__P"/K1?^OUO_`$1-0!IT
M`%`!0`4`%`!0`4`%`!0!5O?^/.[_`.N+_P`C0!6T7_D#:3_UY0_^@"@#3H`*
M`"@`H`*`"@`H`*`.9\-?\Q__`+#-Q_[+7JYK_P`N?\$?U/,RW_E[_CE^A5E_
MX_-=_P"PGIW\X:\H],["@`H`*`"@`H`*`"@`H`S-:_Y`VK?]>4W_`*`:`.?$
M.NR:UKITC4=)L8UEA\Q;O3I+HL?*7!!6:/`]L&N>M&NVO922]4W^4D;TI48K
M][%OT:7Z,;IT>IQ>*V75;RPO;C^R25>TLWM4">:,`JTDA)SGG(ZCCC)]BC&I
M'*[56F_:=%;[/JSRJKIO,?W2:7)U=_M>B.UKSSN"@`H`*`"@`H`*`"@#,O\`
M_CZT7_K];_T1-0!IT`%`!0`4`%`!0`4`%`!0!F:U_P`@;5O^O*;_`-`-`&G0
M`4`%`!0`4`%`!0`4`%`&9?\`_'UHO_7ZW_HB:@#3H`*`"@`H`*`"@#R;4XM7
MD^+5J-(OM.L9%\(R>8UW8O=!A]K3``66/!]\FO+Q4:KQ=/V4DO=GNK]8=FCT
M<,Z4<+4]JF_>CL[=)^3+7PM6Z2S\9+>S03W2^+M2\R2"$PHQWCD(68J/;<:T
MRM2C0:F[OFGMI]N72[_,C,7'VRY%9<L//[*]/R/3Z]`X3"\2?\@B;_KM;_\`
MHY*`-V@`H`*`,R+_`)#-_P#]>5M_Z'/0!IT`%`!0`4`%`!0`4`%`!0!F7_\`
MQ]:+_P!?K?\`HB:@#3H`*`"@`H`*`"@`H`*`"@"K>_\`'G=_]<7_`)&@"MHO
M_(&TG_KRA_\`0!0!IT`%`!0`4`%`!0`4`%`'`:5!X@DFUUM)U/1K&V&K7`:.
M[TR2Z<OD9(99XP!C'&#T//.!VYW'$-T?9227LX[Q;[_WD<F3RH1555(MOGEL
MTNW]UDUNE[&^L)J%Q:W5XNIZ?YDMM;M!&?GBQA&=R.,#[QYR>.@\^DIQBE4:
M;\E;\+O\SNJ.#E^[5EYN_P"-E^1W-60%`!0`4`%`',?\(CI7_/WXG_\`"DU'
M_P"/5I[5^7W(Q^KQ[O[W_F'_``B.E?\`/WXG_P#"DU'_`./4>U?E]R#ZO'N_
MO?\`F'_"(Z5_S]^)_P#PI-1_^/4>U?E]R#ZO'N_O?^8U_!VCR(\4EQXEDC=2
MK(WB/42&!Z@CSN11[1[:?<@5"*ZO[W_F:*:%I\4DTL9U%9+@AI&&HW&6(&!G
MY_0"LS8;_P`(_IOVG[9_Q,?M7E>3YG]HW&=F<X^_TS6GM9^S]E?W;WMYD>RC
MS^TMK:WR)_[)M?\`GKJ?_@RN/_BZS+#^R;7_`)ZZG_X,KC_XN@`_LFU_YZZG
M_P"#*X_^+H`/[)M?^>NI_P#@RN/_`(N@`_LFU_YZZG_X,KC_`.+H`/[)M?\`
MGKJ?_@RN/_BZ`#^R;7_GKJ?_`(,KC_XN@`_LFU_YZZG_`.#*X_\`BZ`(WT2Q
M=HF=]29H&WQDZC<?*V"N?O\`HQ'XT`2?V3:_\]=3_P#!E<?_`!=`!_9-K_SU
MU/\`\&5Q_P#%T`']DVO_`#UU/_P97'_Q=`!_9-K_`,]=3_\`!E<?_%T`']DV
MO_/74_\`P97'_P`70`?V3:_\]=3_`/!E<?\`Q=`!_9-K_P`]=3_\&5Q_\70`
M?V3:_P#/74__``97'_Q=`!_9-K_SUU/_`,&5Q_\`%T`1RZ)8S120ROJ3Q2J4
M=3J-Q@J1@C[]`$G]DVO_`#UU/_P97'_Q=`!_9-K_`,]=3_\`!E<?_%T`']DV
MO_/74_\`P97'_P`70`?V3:_\]=3_`/!E<?\`Q=`!_9-K_P`]=3_\&5Q_\70`
M?V3:_P#/74__``97'_Q=`!_9-K_SUU/_`,&5Q_\`%T`']DVO_/74_P#P97'_
M`,70`?V3:_\`/74__!E<?_%T`1OHEB[1,[ZDS0-OC)U&X^5L%<_?]&(_&@"3
M^R;7_GKJ?_@RN/\`XN@`_LFU_P">NI_^#*X_^+H`/[)M?^>NI_\`@RN/_BZ`
M#^R;7_GKJ?\`X,KC_P"+H`/[)M?^>NI_^#*X_P#BZ`#^R;7_`)ZZG_X,KC_X
MN@"E_P`(OH_]I#5_+O\`^TEMC9BX_M&YW"$L&V??Z;@#4.$>93MJM/OM_DBE
M.48N"V?Z?\.%CX7T?31="QCO[47MR]Y.$U&Y&^9SEW/S]31"$:2Y8JV[^]W?
MXA.<IN\OZMHB[_9-K_SUU/\`\&5Q_P#%U9)%/H6GW,9AG.HR1DABIU&XQD$$
M?Q^H%`$O]DVO_/74_P#P97'_`,70`?V3:_\`/74__!E<?_%T`']DVO\`SUU/
M_P`&5Q_\70!&-$L5E>8/J0E=51F_M&XR5!)`^_VW'\Z`)/[)M?\`GKJ?_@RN
M/_BZ`#^R;7_GKJ?_`(,KC_XN@`_LFU_YZZG_`.#*X_\`BZ`#^R;7_GKJ?_@R
MN/\`XN@`_LFU_P">NI_^#*X_^+H`/[)M?^>NI_\`@RN/_BZ`#^R;7_GKJ?\`
MX,KC_P"+H`/[)M?^>NI_^#*X_P#BZ`#^R;7_`)ZZG_X,KC_XN@"-]$L7:)G?
M4F:!M\9.HW'RM@KG[_HQ'XT`2?V3:_\`/74__!E<?_%T`']DVO\`SUU/_P`&
M5Q_\70`?V3:_\]=3_P#!E<?_`!=`!_9-K_SUU/\`\&5Q_P#%T`']DVO_`#UU
M/_P97'_Q=`!_9-K_`,]=3_\`!E<?_%T`']DVO_/74_\`P97'_P`70`?V3:_\
M]=3_`/!E<?\`Q=`!_9-K_P`]=3_\&5Q_\70`UM&LW5HVDU)D8%2/[2N.1_WW
M0`V+1+&"*.&)]2CBA4(BC4;C"J!@#[]`$G]DVO\`SUU/_P`&5Q_\70`?V3:_
M\]=3_P#!E<?_`!=`!_9-K_SUU/\`\&5Q_P#%T`']DVO_`#UU/_P97'_Q=`!_
M9-K_`,]=3_\`!E<?_%T`']DVO_/74_\`P97'_P`70`?V3:_\]=3_`/!E<?\`
MQ=`!_9-K_P`]=3_\&5Q_\70!!!X?TVU\[[/_`&C%Y\K32;=1N/F<]2?GZ\5I
M4JSJVYW>RLO1$4Z4:5^16N[_`#(I/#6E2BX#?VF#=LKRLNJ72L67&TY$F01@
M8(]*A/E*:NK%?_A$=*_Y^_$__A2:C_\`'JOVK\ON1E]7CW?WO_,/^$1TK_G[
M\3_^%)J/_P`>H]J_+[D'U>/=_>_\P_X1'2O^?OQ/_P"%)J/_`,>H]J_+[D'U
M>/=_>_\`,/\`A$=*_P"?OQ/_`.%)J/\`\>H]J_+[D'U>/=_>_P#,/^$1TK_G
M[\3_`/A2:C_\>H]J_+[D'U>/=_>_\SIZS-@H`*`"@`H`*`"@`H`*`"@`H`*`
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
E`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@#__V0``
`


























#End
