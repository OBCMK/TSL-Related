#Version 8
#BeginDescription
version  value="5.1" date="16may18" author="thorsten.huck@hsbcad.com"
bugfix irrelevant entities
new context command to remove entities from the section, properties categorized 

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 5
#MinorVersion 1
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl creates a live section to a set of entities
/// </summary>

/// <insert Lang=de>
/// Select two points on the section line, select the entities to dispaly and click on the insertion point
/// </insert>

/// History
///<version  value="5.1" date="16may18" author="thorsten.huck@hsbcad.com"> bugfix irrelevant entities </version>
///<version  value="5.0" date="15jul15" author="thorsten.huck@hsbcad.com"> new context command to remove entities from the section, properties categorized </version>
///<version  value="4.9" date="11aug14" author="th@hsbCAD.de"> bugfix plate height unit </version>
/// Version 4.8   23.11.2011   th@hsbCAD.de
/// bugfix 'add entities'
/// Version 4.7   15.09.2011   th@hsbCAD.de
/// bugfix invalid objects
/// Version 4.6   02.09.2011   th@hsbCAD.de
/// bugfix message invalid objects
/// Version 4.5   17.01.2011   th@hsbCAD.de
/// bugfix
/// Version 4.4   14.01.2011   th@hsbCAD.de
/// bugfix non volume entities removal: if an AEC Wall, Window, Door or Opening does not have a volume
/// in a certain display it will not be removed anymore
/// Version 4.3   14.10.2010   th@hsbCAD.de
/// bugfix background body not shown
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
	
	String sCategorySection = T("|Section|");
	PropDouble dSectionHeight(0,U(10000),T("|Height|"));
	dSectionHeight.setCategory(sCategorySection);
	
	PropDouble dSectionHeightBelow(17,U(10000),T("|Height below Section Line|"));
	dSectionHeightBelow.setCategory(sCategorySection);
		
	PropDouble dSectionDepth(2,U(1000),T("|Section Depth|"));
	dSectionDepth.setCategory(sCategorySection);
	
	String sArNY[] = {T("|No|"), T("|Yes|")};
	String sArView[] = {T("|Left|"), T("|Right|")};
	PropString sView(3, sArView, T("|View Direction|"));
	sView.setCategory(sCategorySection);
	
// Display
	String sCategoryDisplay = T("|Display|");	
	PropString sShowSectionVolume(1, sArNY, T("|Show Section Body|"));
	sShowSectionVolume.setCategory(sCategoryDisplay);
	
	PropString sCollectDimBack(7, sArNY, T("|Add dimension of hidden objects|"));
	sCollectDimBack.setCategory(sCategoryDisplay);
	int nCollectDimBack = sArNY.find(sCollectDimBack);

	String sArShowPosNum[] = {T("|Do not show|"), T("|Show PosNum|"), T("|Show PosNum and Text|")};
	PropString sShowPosNum(5, sArShowPosNum, T("|Show PosNum|"),1);
	sShowPosNum.setCategory(sCategoryDisplay);
	int nShowPosNum = sArShowPosNum.find(sShowPosNum);

	PropString sSillHeaderElevation(13, sArNY, T("|Show Sill/Header Elevation|"),1);
	sSillHeaderElevation.setCategory(sCategoryDisplay);
	int nSillHeaderElevation = sArNY.find(sSillHeaderElevation);

	PropString sPlateElevation(14, sArNY, T("|Show Plate Elevation|"),1);
	sPlateElevation.setCategory(sCategoryDisplay);	
	int nPlateElevation = sArNY.find(sPlateElevation);

	PropString sGrid(15, sArNY, T("|Show Grid|"));
	sGrid.setCategory(sCategoryDisplay);	
	int nGrid = sArNY.find(sGrid);

	String sArRoofAngle[] = {T("|Do not show|"), T("|Roof Angle|"), T("|Roof Pitch|"), T("|Both|") };
	PropString sRoofAngle(16, sArRoofAngle, T("|Roof Info|"),2);
	sRoofAngle.setCategory(sCategoryDisplay);	
	int nRoofAngle = sArRoofAngle.find(sRoofAngle);

					
	String sArShowHeightHorizontals[] = {T("|Do not show|"), T("|Perpendicular to Section Line|"),T("|Parallel to Section Line|"), T("|Both|")};
	PropString sShowHeightHorizontals(6, sArShowHeightHorizontals, T("|Show Section Height of Horizontal Beams|"),2);
	sShowHeightHorizontals.setCategory(sCategoryDisplay);		
	int nShowHeightHorizontals = sArShowHeightHorizontals.find(sShowHeightHorizontals);

	PropString sDimStyle(0,_DimStyles,T("|Dimstyle|"));	
	sDimStyle.setCategory(sCategoryDisplay);		
	//PropString sLineType(2,"gestrichelt",T("Linetype")+ " " +  T("Hidden Lines"));
	
	PropString sViewNr(4, "A", T("|View Number|"));
	sViewNr.setCategory(sCategoryDisplay);	
	PropDouble dScale(1,1,T("|Scale of Symbol|"));
	dScale.setCategory(sCategoryDisplay);	
	
// Colors
	String sCategoryColor = T("|Colors|");	

	PropInt nColor (0,145,T("|Color|"));
	nColor .setCategory(sCategoryColor );	
	
	PropInt nColorEdges (2,253,T("|Color|")+ " " +  T("|behind Section|") + " " + T("|(-1 = invisible)|"));	
	nColorEdges .setCategory(sCategoryColor );	
	
	PropInt nColorHiddenEdges (1,-1,T("|Color|") + " " +  T("|Hidden Lines|") + " " + T("|(-1 = invisible)|"));
	nColorHiddenEdges.setCategory(sCategoryColor );	

	PropInt nColorFloorLines (3,2,T("|Color|") + " " + T("|Floorlines|"));
	nColorFloorLines.setCategory(sCategoryColor );
	
	int nShowDpTxt = nShowPosNum + nSillHeaderElevation + nPlateElevation + nShowHeightHorizontals  ;

// reference heights
	String sCategoryReferences = T("|References|");	
	PropDouble dBL1(3, 0, T("Floor Height") + " 1");	
	dBL1.setCategory(sCategoryReferences );	
	PropDouble dFL1(4, 0, T("Floor Finished Height") + " 1");
	dFL1.setCategory(sCategoryReferences );	
	PropDouble dCL1(5, 0, T("Ceiling Height") + " 1");
	dCL1.setCategory(sCategoryReferences );
	PropDouble dBL2(6, 0, T("Floor Height") + " 2");	
	dBL2.setCategory(sCategoryReferences );
	PropDouble dFL2(7, 0, T("Floor Finished Height") + " 2");
	dFL2.setCategory(sCategoryReferences );
	PropDouble dCL2(8, 0, T("Ceiling Height") + " 2");
	dCL2.setCategory(sCategoryReferences );
	PropDouble dBL3(9, 0, T("Floor Height") + " 3");	
	dBL3.setCategory(sCategoryReferences );
	PropDouble dFL3(10, 0, T("Floor Finished Height") + " 3");
	dFL3.setCategory(sCategoryReferences );
	PropDouble dCL3(11, 0, T("Ceiling Height") + " 3");
	dCL3.setCategory(sCategoryReferences );
	
	PropDouble dRoofRefHeight(12, 0, T("Roof Reference Height"));
	dRoofRefHeight.setCategory(sCategoryReferences );
	double dAllBL[] = {dBL1, dBL2, dBL3};
	double dAllFL[] = {dFL1, dFL2, dFL3};
	double dAllCL[] = {dCL1, dCL2, dCL3};

	
					
		
// on insert (wird nur ausgef?rt wenn das TSL manuell ausgef?rt wird und nicht als Subfunktion aufgerufen wird)
	if (_bOnInsert){
		
		if (insertCycleCount()>1) { eraseInstance(); return; }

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
	String sTrigger[] = {T("|Add Entities|")};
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
		
			// volume test
			double dd = ents[i].realBody().volume();
			int bHasVolume = ents[i].realBody().volume() > pow(dEps,3);
			// walls, etc are ignored as they might have a volume in another display 
			if (!bHasVolume)
			{
				String sEntType = ents[i].typeDxfName();
				String sArEntType[] = {"AEC_OPENING", "AEC_WALL", "AEC_WINDOW", "AEC_DOOR"};
				if (sArEntType.find(sEntType)>-1)
					bHasVolume	=true;
			}
		
			TslInst tsl = (TslInst)ents[i];
			if (((tsl.bIsValid() && tsl.scriptName() == scriptName()) || !bHasVolume ) && 
				!(ents[i].bIsKindOf(ERoofPlane()) || ents[i].bIsKindOf(Grid())))
			{
				reportMessage("\n" + ents[i].typeDxfName() + " " + T("|rejected|"));
				continue;	
			}
		// append others
			_Entity.append(ents[i]);
		}	
	}

// remove trigger
	String sTriggerRemove = T("|Remove Entities|");
	addRecalcTrigger(_kContext, sTriggerRemove);
	if (_bOnRecalc && _kExecuteKey==sTriggerRemove)
	{
		PrEntity ssE(T("|Select Entities|"));
		Entity ents[0];
		if (ssE.go())
			ents =  ssE.set();		

		int nSelected = ents.length(), nRemoved;
		for (int i=0;i<ents.length();i++)
		{
			Entity ent = ents[i];
			int n = _Entity.find(ent);
			if (n>-1)
			{
				_Entity.removeAt(n);	
				nRemoved++;	
			}
		}
		
	// report
		if (nRemoved>0)
			reportMessage("\n" + nRemoved + " " + T("|of|") + " " + nSelected + " " + T("|removed|"));
		setExecutionLoops(2);
		return;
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
		TslInst tsl = (TslInst)ent;
		// remove all non solids and section tsl's, except grids and roofplanes
		// volume test
		int bHasVolume = ent.realBody().volume() > pow(dEps,3);
		// walls, etc are ignored as they might have a volume in another display 
		if (!bHasVolume)
		{
			String sEntType = ent.typeDxfName();
			String sArEntType[] = {"AEC_OPENING", "AEC_WALL", "AEC_WINDOW", "AEC_DOOR"};
			if (sArEntType.find(sEntType)>-1)
				bHasVolume	=true;
		}
		
	// ignore sections
		if (tsl.bIsValid() && tsl.scriptName() == scriptName())
		{ 
			_Entity.removeAt(i);
			continue;			
		}
	// ignore non solids
		else if (!bHasVolume && !(erTry.bIsValid() || grTry.bIsValid() ))
		{ 
			String sTypeInfo = tsl.bIsValid() ?tsl.scriptName(): _Entity[i].typeDxfName();
			reportNotice("\n" + T("|Entity|") + " "  + sTypeInfo + " " + T("|is of an invalid type or irrelevant for section display. It is removed from selection set|"));
			_Entity.removeAt(i);
			continue;			
		}
//		
//		if ((ent.bIsKindOf(TslInst())|| bHasVolume) && !(erTry.bIsValid() || grTry.bIsValid() ))
//		{
//			TslInst tsl = (TslInst)ent;
//			if ((tsl.bIsValid() && tsl.scriptName() == scriptName()) || !bHasVolume)
//			{
//				reportNotice("\n" + T("|Entity|") + " "  + _Entity[i].typeDxfName() + " " + T("|is of an invalid type or irrelevant for section display. It is removed from selection set|"));
//				_Entity.removeAt(i);
//				continue;		
//			}
//		}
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
	bdSectionBack.vis(5);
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
		bdF.transformBy(vy * U(1000));
				bdF.vis(i);
		bdF.transformBy(-vy * U(1000));
						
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
			Body bdBCopy = bdB;
			
			bdBCopy .vis(1);
			if (bdB.hasIntersection(bdSectionBack)){
				Body bdTestFullyInside = bdB;//Version 4.3   14.10.2010   th@hsbCAD.de
				bdTestFullyInside.subPart(bdSectionBack);
				if (bdTestFullyInside.volume()<pow(dEps,3))
					bdBack.combine(bdB);
				else
					bdB.intersectWith(bdSectionBack);	
				
				if (bdBack.volume()<pow(dEps,3))
					bdBack = bdB;	
				else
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
	
	bdBack.transformBy(-vx * U(5000));
	bdBack.vis(4);
	bdBack.transformBy(vx * U(5000));	
	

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
					sPlateHeight.formatUnit(dPlateHeight - dRoofRefHeight,_kLength);
					if (dPlateHeight - dRoofRefHeight > 0)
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
					sBmHeight.formatUnit(dBmHeight ,1);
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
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
1M[*"!B"T<84D=.!5BB@#_]G]
`


#End
#BeginMapX

#End