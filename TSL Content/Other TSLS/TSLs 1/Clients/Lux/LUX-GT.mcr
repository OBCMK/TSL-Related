#Version 8
#BeginDescription
/// Version 1.22   30.03.2010   th@hsbCAD.de
/// Putz Ebene eingeführt: Zonenwahl in Putzebene nicht möglich
/// neuer Kontextbefehl 'Seite wechseln'
/// Der Wechsel der Seite wechselt auf die höchste zulässige Zone der gewählten Seite




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 22
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses TSL erzeugt eine Deckenelementverschraubung
/// </summary>

/// <remark Lang=en>
/// Lux Haus  design copyright applies
/// </remark>


/// History
/// Version 1.22   30.03.2010   th@hsbCAD.de
/// Putz Ebene eingeführt: Zonenwahl in Putzebene nicht möglich
/// neuer Kontextbefehl 'Seite wechseln'
/// Der Wechsel der Seite wechselt auf die höchste zulässige Zone der gewählten Seite
/// Version 1.21   12.03.2010    AL
///    - Vorgaben für lange GT geä.
/// Version 1.20   05.05.2008    th@hsbCAD.de
///    - Eigenschaften können über dritte TSL's beim Einfügen über einen Katalognamen gesetzt werden
/// Version 1.19   05.10.2007   th@hsbCAD.de
///    - Steg über Eck definiert
/// Version 1.18   13.10.2006   AL
///    - Vorgabe Offset-Breite GKB-Fräsung von 51 auf 52 mm geändert , (Z.19)
/// Version 1.17   02.08.2006   AL
///    - showDialog auf Vorgabe gestellt! Z.82
/// Version 1.16   26.07.2006   th@hsbCAD.de
///    - neue Option 'Virtuelle Plattenverlängerung' 
///      Diese Option vergrößert virtuell die GKB-Platte nach unten,
///      um den Fräsbereich auf die tatsächlich aufgelegten Platten anzupassen.
/// Version 1.15   24.06.2006   AL
///    - Neue Eigenschaft "Frästiefe" hinzugefügt; bei Tiefe = 0 wird Plattendicke gefräst. Sonst die eingegebene Tiefe!
/// Version 1.14   19.05.2006   th@hsbCAD.de
///    - Anzahl Fräspunkte reduziert
/// Version 1.13   20.04.2006   AL
///    - Vorgabe Abstand "dCompleteMillOffset" auf U(50) vergrößert. Z.54
/// Version 1.12   14.02.2006   AL
///    - Visualisierung Falz berichtigt
/// Version 1.11   13.01.2006   th@hsbCAD.de
///    - Visualisierung Falz ergänzt
/// Version 1.10   30.11.2005   AL
///    - Fräsbreite für GKB von 50 auf 51 mm geä.
/// Version 1.9   24.11.2005   th@hsbCAD.de
///    - Fräsgröße Zone 2/-2 korrigiert
/// Version 1.8   09.11.2005   AL
///    - Toolindex des Fingerfräsers von 1 auf 3 geä. --> GKB
/// Version 1.7   28.10.2005   th@hsbCAD.de
///    - bugFix
/// Version 1.6   28.10.2005   th@hsbCAD.de
///    - automatische Erkennung des gültigen Fräsbereichs ist nun abhängig von
///      der jeweiligen Zone
/// Version 1.6   27.10.2005   th@hsbCAD.de
///    - automatische Erkennung des gültigen Fräsbereichs
/// Version 1.5   17.10.2005   AL
///    - Vorgabe "dMillWidth2" von 0 auf 50 mm geä.
///    - Toolindex 2 von 0 auf 2 geä.
/// Version 1.4   13.10.2005   th@hsbCAD.de
///    - Indizierung PropStrings geändert
/// Version 1.3   01.09.2005   th@hsbCAD.de
///    - Lage Falz korrigiert
///    - Master/Slave Relation ermöglicht
/// Version 1.2   29.07.2005   th@hsbCAD.de
///    - Sperrflächen nur für vorhandene  Zonen
/// Version 1.1   29.07.2005   th@hsbCAD.de
///    - Vorgabewerte geändert
///    - Stegfräsung in Zone (1/-1) erweitert
///    - Werkzeugradiuskorrektur
///    - Tiefentoleranz entfernt
/// Version 1.0   29.07.2005   th@hsbCAD.de
///    - erzeugt eine Grifftasche auf der gewählten Elementseite
///    - die Zone der Bearbeitung wird als Vorgabe auf die äußerste Zone gesetzt,
///      kann jedoch über die Eigenschaften nachträglich geändert werden

// basics and props
	U(1,"mm");
	double dStandardWidth = U(287);
	PropDouble dWidth(0,dStandardWidth , T("Width") + " (1/-1)");
	double dStandardHeight = U(137);	
	PropDouble dHeight(1,dStandardHeight , T("Height") + " (1/-1)");	
	PropDouble dRotation(2,0,T("Rotation angle"));
	PropDouble dMillingWidth(3,U(10),T("Width Rabbet"));
	PropDouble dMillingDepth(4,U(8),T("Tiefe Falz"));	
	
	String sArNY[] = {T("No"), T("Yes")};
	PropString sRabbet(0,sArNY ,T("With")+" "+T("Rabbet") + " (1/-1)",1);
	// Depth of milling
	PropDouble dMillingDepthV(9,U(0),T("Frästiefe (0 = Plattendicke)"));

	double dMillingWidthF = dMillingWidth;
	if (sRabbet == "Nein")	dMillingWidthF = 0;

	PropDouble dMillWidth2(5,52, T("Width Milling") + " " + T("Zone") + " (2/-2)");
	PropDouble dMillWidth3(6,0, T("Width Milling") + " " + T("Zone") + " (3/-3)");
	PropDouble dMillWidth4(7,0, T("Width Milling") + " " + T("Zone") + " (4/-4)");
	PropDouble dMillWidth5(8,0, T("Width Milling") + " " + T("Zone") + " (5/-5)");
	double dAllMillWidth[] = {0, dMillWidth2,dMillWidth3,dMillWidth4,dMillWidth5};

	String sArSide[] = {T("Opposite Iconside"), T("Iconside")};
	PropString sSide(3,sArSide,T("Side"));
	int nArOnIcon[] = {-1,1};
	int nOnIcon= nArOnIcon[sArSide.find(sSide,0)];

	int nArZn[] = {1,2,3,4,5};
	PropInt nZone(0,nArZn,T("Zone"),0);
	
	String sArHorAlign[] = {T("Left"),T("Middle"),T("Right")};
	int arNHorAlign[] = {-1,0,1};
	PropString sHorAlign(1,sArHorAlign,T("Horizontal alignment"),1);
	int nHorAlign = arNHorAlign[sArHorAlign.find(sHorAlign,0)];

	String sArVerAlign[] = {T("Bottom"),T("Middle"),T("Top")};
	int arNVerAlign[] = {-1,0,1};
	PropString sVerAlign(2,sArVerAlign,T("Vertical alignment"),1);
	int nVerAlign = arNVerAlign[sArVerAlign.find(sVerAlign,0)];											

	PropDouble dVirtExt(10, 0, T("Vituelle Plattenverlängerung"));
	dVirtExt.setDescription("Diese Option vergrößert virtuell die GKB-Platte nach unten, " + 
		"um den Fräsbereich auf die tatsächlich aufgelegten Platten anzupassen.");

	String sArTurn[]= {T("Against course"),T("With course")};
	int nArTurn[]={_kTurnAgainstCourse, _kTurnWithCourse};
	PropString sTurn(7,sArTurn,T("Turning direction"));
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
		dCompleteMillOffset = U(35);


		
	PropInt nTI1(1,3,T("Tooling index") + " 1");
	PropInt nTI2(2,2,T("Tooling index") + " 2");
	PropInt nTI3(3,0,T("Tooling index") + " 3");
	PropInt nTI4(4,0,T("Tooling index") + " 4");
	PropInt nTI5(5,0,T("Tooling index") + " 5");
	
	int nAllToolingIndex	[] = {nTI1, nTI2, nTI3, nTI4, nTI5};	

	//PropString sDimStyle(7,_DimStyles,T("Dimstyle"));
	//PropInt nColor (6,171,T("Color"));

	// set plaster namme
	String sPlaster = "PUTZ";

// bOnInsert
	if(_bOnInsert){
		_Element.append(getElement());
		_Pt0 = getPoint(T("select insertion point"));
		nZone.setReadOnly(TRUE);
		//showDialog();
		showDialog(T("|_Default|")); 
		nZone.setReadOnly(FALSE);
		// preset zone to outmost of selected side
		int nIsOnIcon= nArOnIcon[sArSide.find(sSide,0)];
		for (int i = 1; i < 6; i++)
		{
			ElemZone ez = _Element[0].zone(nIsOnIcon * i);
			if (ez.dH() > 0 && ez.material().makeUpper()!=sPlaster)
				nZone.set(i);		
		}

		// write props to map
		_Map.setString("sSide", sSide);
		_Map.setString("sTurn", sTurn);
		_Map.setString("sOShoot", sOShoot);
		_Map.setString("sVacuum", sVacuum);
		_Map.setString("sRabbet", sRabbet);
		_Map.setString("sCompleteMill", sCompleteMill);
		_Map.setDouble("dHeight", dHeight);
		_Map.setDouble("dWidth", dWidth);
		_Map.setDouble("dMillingDepth", dMillingDepth);
		_Map.setDouble("dMillingWidth", dMillingWidth);
		_Map.setInt("nZone", nZone);
		return;
	}



// copy from here...
// *** extra code for map based catalog control ***
// set properties from map on creation
	if (_bOnDbCreated && _Map.hasString("catalogEntry"))
		setPropValuesFromCatalog(_Map.getString("catalogEntry"));
// ... to here

	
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


// detect plaster zone, first found is valid. 0 means no plaster detected
	int nPlasterZone;
	for (int i=5;i>-6;i--)
		if (el.zone(i).material().makeUpper()==sPlaster)
		{
			nPlasterZone=i;
			break;	
		}


// add triggers
	String sTrigger[] = {T("|Flip Side|")};
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);	

// trigger 0 flip side
	if ((_bOnRecalc && _kExecuteKey==sTrigger[0]))
	{
		if (nOnIcon==1)
			sSide.set(sArSide[0]);
		else
			sSide.set(sArSide[1]);		
		_Map.setString("sSide", sSide);
		nOnIcon= nArOnIcon[sArSide.find(sSide,0)];
	}


// these map entries are needed for master/slave relation to change linked props
	// Side
		if (_kNameLastChangedProp == T("Side"))	
		{
			_Map.setString("sSide", sSide);
			// set zone to outmost zone, validity will be tested with plaster zone later
			for (int i=1;i<6;i++)
				if (el.zone(i*nOnIcon).dH()>0)
				{
					nZone.set(i);	
					_Map.setInt("nZone", nZone);	
				}		
		}
		if (_Map.hasString("sSide"))									sSide.set(_Map.getString("sSide"));
	// Turn
		if (_kNameLastChangedProp == T("Turning direction"))		_Map.setString("sTurn", sTurn);
		if (_Map.hasString("sTurn"))									sTurn.set(_Map.getString("sTurn"));
	// Overshoot
		if (_kNameLastChangedProp == T("Overshoot") + " (1/-1)")_Map.setString("sOShoot", sOShoot);
		if (_Map.hasString("sOShoot"))								sOShoot.set(_Map.getString("sOShoot"));
	// Vacuum
		if (_kNameLastChangedProp == T("Vacuum"))					_Map.setString("sVacuum", sVacuum);
		if (_Map.hasString("sVacuum"))								sVacuum.set(_Map.getString("sVacuum"));
	// Rabbet
		if (_kNameLastChangedProp == T("sRabbet"))					_Map.setString("sRabbet", sRabbet);
		if (_Map.hasString("sRabbet"))								sRabbet.set(_Map.getString("sRabbet"));
	// Overshoot
		if (_kNameLastChangedProp == T("complete milling")+ " (1/-1)")_Map.setString("sCompleteMill", sCompleteMill);
		if (_Map.hasString("sCompleteMill"))							sCompleteMill.set(_Map.getString("sCompleteMill"));
	// Height
		if (_kNameLastChangedProp == T("Height") + " (1/-1)")	_Map.setDouble("dHeight", dHeight);
		if (_Map.hasDouble("dHeight"))									dHeight.set(_Map.getDouble("dHeight"));
	// Width
		if (_kNameLastChangedProp == T("Width") + " (1/-1)")		_Map.setDouble("dWidth", dWidth);
		if (_Map.hasDouble("dWidth"))										dWidth.set(_Map.getDouble("dWidth"));		
	// Milling Depth
		if (_kNameLastChangedProp == T("Depth Rabbet"))				_Map.setDouble("dMillingDepth", dMillingDepth);
		if (_Map.hasDouble("dMillingDepth"))							dMillingDepth.set(_Map.getDouble("dMillingDepth"));	
	// Milling Height
		if (_kNameLastChangedProp == T("Width Rabbet"))				_Map.setDouble("dMillingWidth", dMillingWidth);
		if (_Map.hasDouble("dMillingWidth"))							dMillingWidth.set(_Map.getDouble("dMillingWidth"));
	// Zone
		if (_kNameLastChangedProp == T("Zone"))						_Map.setInt("nZone", nZone);
		if (_Map.hasInt("nZone"))										nZone.set(_Map.getInt("nZone"));

	// test plaster and force zone
		// plaster zone may not be 0, it must be on selected side, the zone must be greater 1 and 
		// plaster zone must be greater than selected zone
		if (nPlasterZone!=0 && nPlasterZone/(nOnIcon*nZone)>0 && nZone>1 && abs(nPlasterZone)>=nZone)
		{
			nZone.set(abs(nPlasterZone)-1);	
			_Map.setInt("nZone", nZone);
		}
	int nZn = nZone * nOnIcon;
	
//relocate __Pt0
	_Pt0 = _Pt0 - vz * vz.dotProduct(_Pt0 - el.zone(nZn).ptOrg() );
	CoordSys csTrans;
	csTrans.setToTranslation(vx * 0.5 * dWidth * nHorAlign + vy * 0.5 * dHeight * nVerAlign);
	CoordSys csRot;
	csRot.setToRotation( dRotation, vz ,_Pt0);


//some ints
	int nRabbet = sArNY.find(sRabbet,0);
	
// collect sheets
	Sheet sh[] = el.sheet();


// get the outline of outer zone 
	int nOuterZone;
	for (int i = 1 ; i < 6; i++){	
		if (el.zone(nOnIcon * i).dH()> 0)
			nOuterZone = nOnIcon * i;
	}
	
// collect ppGlobals
	PlaneProfile ppGlobal[5];
	for (int i = 1 ; i < 6; i++){	
		Sheet shZn[0];
		shZn = el.sheet(nOnIcon * i);
		for(int s = 0; s < shZn.length(); s++){
			// only add sheets of ez
			ElemZone ez = el.zone(nOnIcon * i);
			if (shZn[s].material() == ez.material()){
				PlaneProfile ppSh = shZn[s].profShape();	
				ppSh.shrink(-U(5));
				if (ppGlobal[i-1].area() < U(100))
					ppGlobal[i-1]= ppSh;
				else
					ppGlobal[i-1].unionWith(ppSh);
			}
		}// next s
		ppGlobal[i-1].shrink(U(5));		
		
		if (nOnIcon * 2 == -2)
		{
			PlaneProfile ppVirt = ppGlobal[i-1];
			ppVirt.transformBy(-vy * dVirtExt);
			ppGlobal[i-1].unionWith(ppVirt);
			ppGlobal[i-1].vis(6);
			
		}
	}// next i	
	
	// get biggest ring
	PLine plGlobal[0], plZone[5];
	for (int z = 0 ; z < 5; z++){	
		plGlobal = ppGlobal[z].allRings();
		for(int i = 0; i < plGlobal.length(); i++)
			if (plGlobal[i].area() > plZone[z].area())
				plZone[z] = plGlobal[i];
		if (plZone[z].area() < U(1))
			plZone[z] = el.plEnvelope();	
	}
		
//create elemTools
	//noNail
	for (int i = 0; i < 5; i++){	
		if (el.zone((i+1)*nOnIcon).dH()>0){
			PLine pl(vz * nOnIcon);
			double dMyWidth, dMyHeight;
			dMyWidth = 0.5 * dWidth + dAllMillWidth[i];
			dMyHeight= 0.5 * dHeight + dAllMillWidth[i];	
			/*if (i==0){
				dMyWidth = dMyWidth +  dMillingWidth;	
				dMyHeight = dMyHeight +  dMillingWidth;	
			}		*/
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
		if (i ==1 && dMillingDepthV > 0)// wenn Zone 1/-1 und Frästiefe > 0 dann 		
			dZnDepth = dMillingDepthV;		
		dTotalDepth = dTotalDepth + dZnDepth;
		if (dZnDepth>0 && (dAllMillWidth[i-1]>dMillingWidth || i==1)){
			PLine plMill(vz * nOnIcon);
			double dMyWidth, dMyHeight;
			dMyWidth = 0.5 * dWidth + dAllMillWidth[i-1];
			dMyHeight= 0.5 * dHeight + dAllMillWidth[i-1];
			if (nRabbet && i == 1){
				dMyWidth = dMyWidth  - 	dMillingWidth;
				dMyHeight= dMyHeight - 	dMillingWidth;					
			}
				
			if (i ==1)			
				plMill.addVertex(_Pt0 - vx * dMyWidth  - vy * (dMyHeight - dCompleteMillOffset));	
			else
				plMill.addVertex(_Pt0 - vx * dMyWidth  - vy * dMyHeight);
			plMill.addVertex(_Pt0 - vx * dMyWidth  + vy * dMyHeight);
			plMill.addVertex(_Pt0 + vx * dMyWidth  + vy * dMyHeight);
			plMill.addVertex(_Pt0 + vx * dMyWidth  - vy * dMyHeight);
			//if (i ==1)				
			//	plMill.addVertex(_Pt0 - vx * (dMyWidth  - dCompleteMillOffset) - vy * dMyHeight);			
			//else
				plMill.addVertex(_Pt0 - vx * dMyWidth  - vy * dMyHeight);
			plMill.transformBy(csRot);				
			plMill.transformBy(csTrans);

			// set overshoot for zone 1 from property
			int nMyOShoot = _kNoOverShoot;
			if (i==1)
				nMyOShoot  = nOShoot;
				
				
		// calculate valid tooling area
			PlaneProfile ppMill(plMill);
			//PlaneProfile ppGkb = ppGlobal;
			ppMill.intersectWith(ppGlobal[i-1]);
			//ppMill.vis(i+3);				
				
		// get biggest ring
			PLine plPPMill[0];
			plPPMill = ppMill.allRings();
			double dMillArea;
			for(int i = 0; i < plPPMill.length(); i++)
				if (plPPMill[i].area() > dMillArea){
					plMill= plPPMill[i];
					dMillArea = plMill.area();
				}
			//plMill.vis(i+3);
			
		// find starting segment
			Point3d ptMill[] = plMill.vertexPoints(FALSE);	
			LineSeg lsMill[0];
			int nStartSeg;// will be 0 if milling area is not intersecting
			for(int p = 0; p < ptMill.length()-1; p++){
				if (ppGlobal[i-1].pointInProfile(ptMill[p]) == _kPointOnRing &&
					 ppGlobal[i-1].pointInProfile((ptMill[p]+ptMill[p+1])/2) == _kPointInProfile)
				nStartSeg = p;	
			}
			
			// reset pline
			plMill = PLine();
			
			int bMillAsPeninsula= false;
			if ( i == 1)
				bMillAsPeninsula = TRUE;// bMillAsPeninsula will keep a bridge to the main sheet
				
 
		// loop
			for(int p = 0; p < ptMill.length()-1; p++){
				int n,m;
				n = (p + nStartSeg) % (ptMill.length()-1);
				m = (p + nStartSeg + 1) % (ptMill.length()-1);
				ptMill[n].vis(n);
				int nOnRing0, nOnRing1;
				nOnRing0 = ppGlobal[i-1].pointInProfile(ptMill[n]);
				nOnRing1 = ppGlobal[i-1].pointInProfile(ptMill[m]);	
				
				if ((nOnRing0 == _kPointOnRing || nOnRing0 == _kPointInProfile) && nOnRing1 == _kPointInProfile){
					if (bMillAsPeninsula && p == 0) {
						Vector3d vxMill = ptMill[m]-ptMill[n];
						vxMill.normalize();
						Point3d ptN = ptMill[n] + vxMill * dCompleteMillOffset;
						ptN.vis(1);
						plMill.addVertex(ptN);
					}
					else
					{
						plMill.addVertex(	ptMill[n]);
						ptMill[n].vis(3);
					}


					if (bMillAsPeninsula && p == ptMill.length()-2)
					{
						Vector3d vxMill = ptMill[m]-ptMill[n];
						vxMill.normalize();
						Point3d ptM = ptMill[m] - vxMill * dCompleteMillOffset;
						ptM.vis(1);
						plMill.addVertex(ptM);
					}					
					else
					{
						plMill.addVertex(	ptMill[m]);	
						ptMill[m].vis(2);
					}
				}				
				else if(nOnRing0 == _kPointInProfile&& nOnRing1 == _kPointInProfile)
					plMill.addVertex(	ptMill[m]);	

	
				else if(nOnRing0 == _kPointInProfile&& nOnRing1 == _kPointOnRing )
					plMill.addVertex(	ptMill[m]);

				


			}
			plMill.vis(i);
			plMill.setNormal(vz * nOnIcon);
				
			ElemMill elMill(nZn, plMill, dTotalDepth , nAllToolingIndex[i-1], _kLeft, nTurn, nMyOShoot);
			elMill.setVacuum(nVacuum);

			el.addTool(elMill);
			
			// create beamcut for visualization
			Point3d ptBc = _Pt0 + nOnIcon * vz * (el.zone(nZn).dH() + U(1));
//			ptBc.vis(1);

//orig			BeamCut bc(ptBc, vx, vy, vz * nOnIcon, dWidth + 2 * (dAllMillWidth[i-1] )-2*dMillingWidth, dHeight+ 2 * (dAllMillWidth[i-1] )-2*dMillingWidth,dTotalDepth + U(1),0 ,0,-1);// - dMillingWidth
			BeamCut bc(ptBc, vx, vy, vz * nOnIcon, dWidth + 2 * (dAllMillWidth[i-1] )-2*dMillingWidthF, dHeight+ 2 * (dAllMillWidth[i-1] )-2*dMillingWidthF,dTotalDepth + U(1),0 ,0,-1);// - dMillingWidth
			bc.transformBy(csRot);	
			bc.transformBy(csTrans);			
			bc.addMeToGenBeamsIntersect(sh); //außen 
		}
	}
	
	//mill rabbet
// orig	if (nRabbet && (dMillingWidth > 0 && dMillingDepth > 0)){
	if (nRabbet && (sRabbet == "Ja" && dMillingDepth > 0)){
		PLine plRabbet(vz * nOnIcon);

		plRabbet.addVertex(_Pt0 - vx * (0.5 * dWidth) - vy * (0.5 * dHeight));
		plRabbet.addVertex(_Pt0 - vx * (0.5 * dWidth) + vy * (0.5 * dHeight));
		plRabbet.addVertex(_Pt0 + vx * (0.5 * dWidth) + vy * (0.5 * dHeight));
		plRabbet.addVertex(_Pt0 + vx * (0.5 * dWidth) - vy * (0.5 * dHeight));	
		plRabbet.addVertex(_Pt0 - vx * (0.5 * dWidth) - vy * (0.5 * dHeight));					
		plRabbet.transformBy(csRot);	
		plRabbet.transformBy(csTrans);
		


		PLine plMill = plRabbet;
		// calculate valid tooling area
			PlaneProfile ppMill(plMill);
			//PlaneProfile ppGkb = ppGlobal[0];
			ppMill.intersectWith(ppGlobal[0]);
			//ppMill.vis(i+3);				
				
		// get biggest ring
			PLine plPPMill[0];
			plPPMill = ppMill.allRings();
			double dMillArea;
			for(int i = 0; i < plPPMill.length(); i++)
				if (plPPMill[i].area() > dMillArea){
					plMill= plPPMill[i];
					dMillArea = plMill.area();
				}
			//plMill.vis(i+3);		
		
		// find starting segment
			Point3d ptMill[] = plMill.vertexPoints(FALSE);	
			LineSeg lsMill[0];
			int nStartSeg;// will be 0 if milling area is not intersecting
			for(int p = 0; p < ptMill.length()-1; p++){
				if (ppGlobal[0].pointInProfile(ptMill[p]) == _kPointOnRing &&
					 ppGlobal[0].pointInProfile((ptMill[p]+ptMill[p+1])/2) == _kPointInProfile)
				nStartSeg = p;	
			}
			
			// reset pline
			plMill = PLine();
			
			int bMillAsPeninsula= FALSE;
			//if ( i == 1)
			//	bMillAsPeninsula = TRUE;// bMillAsPeninsula will keep a bridge to the main sheet
				
 
		// loop
			for(int p = 0; p < ptMill.length()-1; p++){
				int n,m;
				n = (p + nStartSeg) % (ptMill.length()-1);
				m = (p + nStartSeg + 1) % (ptMill.length()-1);
				
				int nOnRing0, nOnRing1;
				nOnRing0 = ppGlobal[0].pointInProfile(ptMill[n]);
				nOnRing1 = ppGlobal[0].pointInProfile(ptMill[m]);	
				
				if ((nOnRing0 == _kPointOnRing || nOnRing0 == _kPointInProfile)  && nOnRing1 == _kPointInProfile){
					if (bMillAsPeninsula && p == 0) {
						Vector3d vxMill = ptMill[m]-ptMill[n];
						vxMill.normalize();
						plMill.addVertex(	ptMill[n] + vxMill * dCompleteMillOffset);
					}
					else
						plMill.addVertex(	ptMill[n]);
					plMill.addVertex(	ptMill[m]);	
				}				
				else if(nOnRing0 == _kPointInProfile&& nOnRing1 == _kPointInProfile)
					plMill.addVertex(	ptMill[m]);	
	
				else if(nOnRing0 == _kPointInProfile&& nOnRing1 == _kPointOnRing )
					plMill.addVertex(	ptMill[m]);
				

			}
			//plMill.vis(1);		
		plRabbet = plMill;
		plRabbet.setNormal(vz * nOnIcon);
		
		ppGlobal[0].vis(5);
		ElemMill elMillRabbet(nZn, plRabbet, dTotalDepth + dMillingDepth - el.zone(nOnIcon).dH() , nAllToolingIndex[0], _kLeft, nTurn, nOShoot);
		elMillRabbet.setVacuum(nVacuum);
		el.addTool(elMillRabbet);
		
		// create beamcut for visualization
		Point3d ptBc = _Pt0 + nOnIcon * vz * (el.zone(nZn).dH() + U(1));
		BeamCut bc(ptBc, vx, vy, vz * nOnIcon, dWidth, dHeight, dTotalDepth + dMillingDepth - el.zone(nOnIcon).dH() + U(1),0 ,0,-1);
		bc.transformBy(csRot);	
		bc.transformBy(csTrans);	
		bc.addMeToGenBeamsIntersect(sh);	//innen
	}

// assigning
	assignToElementGroup(el,TRUE,0,'E');
		
//Display
	Display dp(92);//green
	Point3d ptTxt = _Pt0;
	ptTxt.transformBy(csTrans);
	dp.elemZone(el,0,'Z');
	dp.textHeight(U(60));
	if (nOnIcon < 0) dp.color(4);
	if (dWidth == dStandardWidth && dHeight == dStandardHeight) 
		dp.draw("GT",ptTxt,vx,vy,0,0);
	else
		dp.draw("ÖF",ptTxt,vx,vy,0,0);
	






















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
M%5OO-]30!$_W*R6YFB&J*"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`-6K*"@`H`*`"@`H`*`"@`H
M`JM]YOJ:`(G^Y62W,T0U104`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!JU904`%`!0`4`%`!0`4`%
M`%5OO-]30!$_W*R6YFB&J*"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`-6K*"@`H`*`"@`H`*`"@`
MH`JM]YOJ:`(G^Y62W,T0U104`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!JU904`%`!0`4`%`!0`4`
M%`%5OO-]30!$_P!RLEN9HAJB@H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@#5JR@H`*`"@`H`*`"@`
MH`*`*K?>;ZF@")_N5DMS-$-44%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`:M64%`!0`4`%`!0`4`
M%`!0!5;[S?4T`1/]RLEN9HAJB@H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`)"!Y>.X`;\_\BIZ_P!?UW&1U0@H
M`*`-6K*"@`H`*`"@`H`*`"@`H`JM]YOJ:`(G^Y62W,T0U104`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`*HW,!TSW
MH>@#@V9<G@'CZ9X_2E;08T\'!IB$H`*`-6K*"@`H`*`"@`H`*`"@`H`JM]YO
MJ:`(G^Y62W,T0U104`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`/C4D,0"<#''O_\`6S2;&@\M_P"Z1]11="L$GWLY
M'(R<'O0M@8RF`4`:M64%`!0`4`%`!0`4`%`!0!5;[S?4T`1/]RLEN9HAJB@H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`'G_5+]3_2EU_KS`93`*`"@#5JR@H`*`"@`H`*`"@`H`*`*K?>;ZF@"
M)_N5DMS-$-44%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`\_ZI?J?Z4NO]>8#*8!0`4`:M64%`!0`4`%`!0`4`
M%`!0!5;[S?4T`12?<K);F:W(:HH*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@"0H?*'L3QGZ5-]1D=4(*`"@#5J
MR@H`*`"@`H`*`"@`H`*`*K?>;ZF@")_N5DMS-$-44%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`+0`X_(<`?,.I_P`_
MS_*EN`X(YC7:#U)R/PI75]1AY;L#E#N`SGU_^O\`YZT<R06(R"#@C!]ZH0E`
M&K5E!0`4`%`!0`4`%`!0`4`56^\WU-`$3_<K);F:(:HH*`"@`H`*`"@`H`*`
M"@`H`*`"@!\:!V"[B"?:DW;4:#"?WF_[Y_\`KT[/^O\`A@L&$_O,?P_^O19A
M8"4_NM_WU_\`6HL_Z7_!"P`H?X6_[Z_^M19_TO\`@A8/D_NM_P!]?_6HL_Z7
M_!"PA*`C"G/N?_U4^5]QV%W+_<7]?\:.7S_+_(`W+_<7]?\`&CE\_P`O\@$#
MC_GFN?Q_QHY?-_A_D%A=_HJC\,_SS1R@!<^B_P#?(_PHY5_38!O/3"_]\C_"
MCE7]-@&\^B_]\C_"CE7]-@(KL!@,1CTXI\J`7S')^^WYT<J[`.1WW`[F(')&
M>N*F45;8!OF/_?;\ZKE78`8ED!)S\Q_I26C^[]0)K4\XQQR1^E9U/Z_$$1W'
M^N;\/Y4X;">Y%5"-6K*"@`H`*`"@`H`*`"@`H`JM]YOJ:`(G^Y62W,T0U104
M`%`!0`4`%`!0`4`%`!0`4`%`$MO_`*Y?Q_E4SV&MR,UJ,=&><_[)_D:4MON_
M,!H]:8"=#]:`%/%`"8_.@!10`4`)TY]>M`"T`!_G0`@_6@!:`$/'-`"CB@!R
M_<;'7C\O\XI/=?U_74!GM3`?_P`LE^I_I2Z_=^H$L()3(^\I)'Z?SZ5G/?\`
MKS`9<?ZYOP_E1#83W(JH1JU904`%`!0`4`%`!0`4`%`%5OO-]30!$_W*R6YF
MB&J*"@`H`*`"@`H`*`"@`H`*`"@`H`EM_P#7+^/\JF>PUN1UJ,6/[_L0?Y&E
M+;[OS`2F`'D4`(.>:`%H`3H<T`+[T`*$9API(]A2;2W`-K#.5/'7BBZ`7RWZ
ME&_*CF7<`\MR>%/'6ES(!3%(!]P],T<\>X`(9/[IZXHYX]P$6)\[<$<9&:'-
M`/$3`')'((`/&?3]:ES3&-$!(X9"W7&:?/;HQ"NI6-<]R2/TIIIMV_K<"2`D
M``=23^'2LZF_]>8$4_$S<YZ?RIQV$]R.J$:M64%`!0`4`%`!0`4`%`!0!5;[
MS?4T`1/]RLEN9HAJB@H`*`"@`H`*`"@`H`*`"@`H`*`);?\`UR_C_*IGL-;C
M4`8@$9!8`G/3_P#75R?Y,9::*-%9@O(![UBI-NPRN)>/]7'^5:\GFQ"&7/`1
M![[:.7S?W@)O(/1?^^1_A5<J_IL!PFD`P#@?05/)%A<3S7/&1CIT%/D7]7`3
MS7/?![X&*.5`'F/_`'V_.GRKL`!Y&/RLQQV!-#BEN@'?OO\`II^M3[GE^`"$
M2D<AS]<TUR]+?@`B1.QQM/'0'BFY)?U?\@'BWD)Y&*3E_5@$9'`^4;0.OS#]
M:%;K^3`?'&SC>2`0>&!S_P#KJ922T7]?>,DCC*R%ALVGT]*SE*ZL[W`CN@%V
M^Y)JZ;O?Y`QUNI122,-S_2IF[L6Q#.<RD^N/Y54=B61U0&K5E!0`4`%`!0`4
M`%`!0`4`56^\WU-`$3_<K);F:(:HH*`"@`H`*`"@`H`*`"@`H`*`"@"6W_UR
M_C_*IGL-;B1X\L\XY!Y'UJWO]_Z#+K<*3R>.@KF11`R1Y7<!EQP1G'_U^N,]
M^/PUC=[?U_D(E6VB&/E)QZFM;MK_`("_RN('1%<9C!#<``=__K_D,4<J_IL!
MBJ"OEX3SNYP./?M^'_ZZ.5?TV!+Y,8&%4*<8R.HI[[W^]@-+D*K'&0=K#H/\
M]_\`=R:7*NP"D$_N@QW$9+>@S_D#T'THY5V`5^&!/W3\I'UZ?X?CSTH22V`;
M&656C_B3@9].Q_SW%#=@`KN_=#.WJQSU]OQZGV^M)/0!&W&/<.9(SS[_`/ZQ
MS]<>E.W<!^X,!L/WAG/H/7_#_P#74I:Z`1$`LKK_`*I>N._)Y/T///N:I,`S
MLDD0]&Y'U[_X_G6;5VG_`%NQCXO]4G^Z*SJ?&_5_F"(;A\A6`'?:?Z_Y[<U=
M-;@PMS^[/X_THGO]WZDO_,BF_P!8?H/Y54=A$=,#5JR@H`*`"@`H`*`"@`H`
M*`*K?>;ZF@")_N5DMS-$-44%`!0`4`%`!0`4`%`!0`4`%`!0!+;_`.N7\?Y5
M,]AK<0_+$%]2#^//].:I?%?^N@RZ3C^@]:YRAJHI0Q-_$"<>GT^G&*VIN[?R
M$QZ-\IW'E>"?Z_CU]JT6]A#'P1N?(Y&P=\]OQSZ]NN.:8"+N7]XQYSA_Z?0#
M]1R:`)B0!DG`%`$#':RR%?\`6?+M(]>F?Z_UQR`/A&P%&.6'.?7/?^GX4F[`
M/?&Q@W0\&DFV!7=F&'.1*IY7J`N/J./?^\,>E-*P%A,;1@EACKUS4)Z_?^8Q
MK?*X8=^"/4<_R_EGVJN9?TF(BZ2-$L@!;'U`]!V^GIDFA-I;?E_F!.H"@`#@
M#`I7UV_+_,"`KA3&#\P.5XZ?YZ'_`.O47]Z_KU]1BPD-$JA@P`P>/T_S_6IG
M?F;V!#;K;\NXD=>@S3IWUL#&08#K@DJ2>HQSBG,749<?Z]OP_E3AL)[D54(U
M:LH*`"@`H`*`"@`H`*`"@"JWWF^IH`B?[E9+<S1#5%!0`4`%`!0`4`%`!0`4
M`%`!0`4`2V_^N7\:F>PUN!PX;G`+#!/8<U6WW/\`098ARR@L,%>`#VX_G_3Z
MFL9;C)"I89'4'(_S].*NEU!C&(<ASN"``,.Q^H]NY^H-:]1#TR[;S]W^`?U_
M'^7U-,`8!6R1E6X8?Y_(_AZ4`,5LY#GY8N<]<^Y^G?W';%`#U7?EGS\PP%/8
M?_7[_EVI-@(2W49W)U']X?Y_48Z4)`*6&/,SD#I@=3_G@?7OFIZO^NB&-`*D
M2MD$_>&>`/\`ZW^-/F[_`),0X,%;;T`&1]/Y<5,;ZZ=1C7()^;!+<(I'MW'\
M_0?C5W?;\O\`,0@3AE!_>`[\Y[_X=L>E2GI:WY?Y@2*^Z,/@CU'IZT-OM_6P
M$+D@EOF+YZ`9P,>F?Z]<>U9O5Z_UKZ?TAA"HC"@$[7&>?7']?TQ1.[;OT?Z@
MAMW_``?C3I=09'$-P50<').?3IS53T=_(749*,/C&,`<?A1'83&4Q&K5E!0`
M4`%`!0`4`%`!0`4`56^\WU-`$3_<K);F:(:HH*`"@`H`*`"@`H`*`"@`H`*`
M"@"6W_UR_C4SV&MP)YW'!0D$^_7_`.O5>7JOZ_`HMX(DR.AZ_P"?\]JPZ#%)
M/`7OW]/\_P#U^U:4NHF,V@,J+_JSG\_3]"3_`/7K7K_7]=A#XLC*,<E>A]1V
M_P`/PI@$GS?NQ_$.3Z#_`!/;\?3%`$1ZJ>#Y7!`[^_H,8S]1CMF@5_ZLR<,&
MZ9(ZYH:N+F[?U]Y%*<DG!P!A_I_^K\?3KFEMN._D)&5,N/F"J"4ST/;\AQCV
M-"W?]=!LGY]!^=.R%=_T_P#@%:490GY0(\X]_;Z=01_^JI2LVOF.]R2'Y_WI
M.<\*/0?X^OY50#G!!#CJ.OT[_P"/X8J=F`S*HS/_``,<@8ZGV_+CU/X4WNOZ
M_K<!8P=S,PPS'D>GM6$W^OYC0*/W0"M_#P<4I/WG?OM\P(+ELA>.1D$>_P#G
M]*TIJU_D#%MOX?J?Y"E4_P`A=41W'^O;\/Y4X;">Y%5"-6K*"@`H`*`"@`H`
M*`"@`H`JM]YOJ:`(G^Y62W,T0U104`%`!0`4`%`!0`4`%`!0`4`%`$MO_KE_
M'^53/8:W!06AP`20>WIS5/25_P"N@RV?FB.5SD?=_I6&S*&J7"[`3YA[D?K_
M`/6]>O>M8-:_(1(4!CVCCN#Z'KGWY_.M$(8[D*)`N77@IW]Q_7Z#T-,`ZCRU
M8Y8;BX]/\\#T'TH`<X"8<#`48('I_P#6_EF@!H)C8H.2?NCT'_UL_E@4Q=?N
M_47&3Y8S@<LV>_7'X]3[?6D,0A@-H(+*<KZGV_+C/T-"5A;O^OZ_I#O,\Q5\
ML\L,_0?X_P!?QH&1$AAE`2B$8Q_$>_U]O4T">CN2`[9<`Y209'L?_K]?SH&.
M8[CM!X_B/I_]?^GIQ0!&465L,6XY7G'X\=<=O8C-0D]T`BR$@[AANX]#BH<;
MO^NK&+"?W"D\8'>IJ+WWZ@B"Y_A8C&2?Z?Y_2KI]?D#'VPR![$_TI5-_Z\Q=
M2*X_U[?A_*G#83W(JH1JU904`%`!0`4`%`!0`4`%`%5OO-]30!$_W*R6YFB&
MJ*"@`H`*`"@`H`*`"@`H`*`"@`H`EMP1.N?\\5,_A&MP@)&/7>!_.JG^C_0H
MN,<#W/3%<Z&1[B%$HR`#\XSGV/Y?X^M;4UJQ,G)`&2<`5J(A+%&60K]_Y0.X
M/;/]?P'.*`'1#R\QGD]0<8S_`/J_08H`D)"C)Z4`5B'50`F9!C8..!W_``[?
M7GTIBZ_=^I/%M\M=AROKZTAB2<;6'W@>!Z^H_P`^F3P*`(0Q+!%;F3!9E'3@
MG'MGMWZDT`6,!4P.BCC\*:%+8B?KY9ZDY0]<'_ZW\N.:FUMAC1^\39@C/WR3
MWSC''^<8'&1@MW&ATA=F`4?,N>AQGH?UZ?\`ZJ"K)*_]=2NS'(96^^2.>?Q_
M_7[5/E_6[![_`"_R)(W<A!T4`#..O./\_P#ZZB:3;?\`7<=OP$N_X?QHI=2&
M+:?=_$_THJ;_`->8EN0SD&9B.1Q_*G'83W(ZH1JU904`%`!0`4`%`!0`4`%`
M%5OO-]30!$_W*R6YFB&J*"@`H`*`"@`H`*`"@`H`*`"@`H`GB(,Z8_NX_2H?
MPL:W&1\8;.!N7/ZU<OT8RVH+'<?^`C_/?^GXU@]-"AVXJP_NGC\>W^?7%:4N
MHF1(0&9&/R1?,/<?_8_SQZ5L(E5-^YGS\PQM/8?XGO\`_6H`3YF3U=#^9_\`
MKC\L^U`!N##S#G:O*^_^>@'^(H`3##]X<[ASCV[C_/4\TQ=?N_45/E<@'*O\
MR_U_/J/QI#$9SM\P#<3Q&/PZ_P">@].:`&B+&Z,M\Q.\-COW_P`^^*`)0VZ/
M.,''(]#WIH4MF1RA^&"YES\H]!W_`/K^Y`]#2&(%5-N,M&W#9YY]3QUSP?P]
M*`V)7"*O*@@=!CUH'=E<Q[6*87+]3_=SG/Z=/Q-8MZW[?U_P_P`AC854QCC#
M#`(!ZY(P>OI^M$[J37K^!49.UOZV%N@!MQGOU.:=/J2V1*<*",CDY(]./\^P
MJI;D,)P!,P'`X_E4QV![D=4(U:LH*`"@`H`*`"@`H`*`"@"JWWF^IH`B?[E9
M+<S1#5%!0`4`%`!0`4`%`!0`4`%`!0`4`2V_^N7\?Y5,]AK<(5WMM(RN>?R-
M5-VU_KH46D)!*GJ.GT[?X?AFL'W&.8%OD`Z]_3_Z_I^?:M*743(OF=,J.83C
M&/O8_#TZ>_T%;"+"D,H8=",B@"*7&X_W<8<^W^3SZ#\*`$3!E!((7)*<\$]S
M^/./;)Z8H`E_B/TI:O877[OU()!\K*&`5<D>W'3ITY_([<47[C)(CYH\QE(/
M3:>U43:[=_ZT'.N5^7`(Y'U_SU]J16Q#]Y_,PWEMU&.X[X]NGUQQT--"EL31
MJ1EV^\W49Z>U(8TJ-Q1AE'YQ[]_\?S-`#(Y"VXL0S*=JCU]_Q'Y#)Z9H`4I\
MI/'F?>)]_P##M]*YW>_S:&(B_NXVX`"C.?3K^A_K3F_>?J_S&B.\_@]>:=+J
M)C(Q^[Q[G^E5+?\`KS(D-G&)2,DXQR?I2CL-[D=4(U:LH*`"@`H`*`"@`H`*
M`"@"JWWF^IH`B?[E9+<S1#5%!0`4`%`!0`4`%`!0`4`%`!0`4`20G;,I]\4I
M;#6X^W(4C_>`_0T35_N?Z%(L/Q\W5@#@>OM^E8KL,7&5VJQ&[G</3/\`]?BM
M(.S$Q6`3YQP``"/;^F/Y5K=_U_7]>0AFXQ/Y:@8;E!CIZ_X_I0G<!2H;]T,[
M>K'/7V_'O[?6F`HW$,F?F7&">_IG\L'_`.O4[L`WEN%X=A^6.#^1_/Z<U8NO
MW?J-*>9PF0L9R,_Q-_/COZYI#%5E#ALX$G&#V/\`CV^HI1VMV%UN/8ECL4X/
M4GT'_P!?].OI3&1`*25'$9X7'KZC_/;/>DW86[)(F+)AOO*<-]?_`*_6F,24
M>9E<@!1DL>W^>_M]:`(P2<7++@CY2/0=STZY_2@!S]7_``K/JOF,$($"ENFW
MG\JSG\;MW?Y@MBO-NX5^HZ?3C]>N:TA;=`Q8_P#5CZG^E*6_]>9$AMQ_KV_#
M^5$-AO<BJA&K5E!0`4`%`!0`4`%`!0`4`56^\WU-`$+_`.KYK+J9]2*J*"@`
MH`*`"@`H`*`"@`H`*`"@`H`?'_K4^HI2V!#X!N(Q_>!_G3F[?<_T++3MM`Z<
M^IQVS7.E<8D6V/;&3EB"<^O^>WM6U-W;8F2,0%.[I6HB)&*D!E)E.!C/0>O\
M\^_L12:`DBVB,!<X]^N>_P"M/<!)#M`D].WJ#V_E2CM<"(G#!=V#+U8'IZ8^
MHX!]L]:$[A8L*`JA1T`P*8#&&P'`)+'C'8_T]:6S#<9'E\J1@Y.__)ZY'UP.
M/2J%8E90PQTZ=*GK]WZC(6DV;6.`Q^5O0>_TR?R/THM;8!X4,`G5%ZY[G_/7
MW_$4)W`4@*YR,J_!^O\`]?I^7K3`AZ,T`R/?V_Q'3]?:LGO?U_48L)WJA!(5
M1CZG'\A_/Z5-16D_7]00R\_@/UITNH,;$,QY]"?Z4Y;_`->9$ADY!F8CD<?R
MHCL-[D=4(U:LH*`"@`H`*`"@`H`*`"@"JWWF^IH`BD^Y62W,UN0U104`%`!0
M`4`%`!0`4`%`!0`4`%`#X_\`6I]12EL"'0N(^3T!'Y<_RIS5_N_R++8&<EP.
M>WH/2L'Y#!T++\IPP.0?\_E6E+J)B"0.OF\[1]T=R?\`'L!_/BMA!L*GS2#O
M/4>@]!].OO\`C2MY@*"J-Q@*YZCU_P#KC^7O4I:6O^0Q"_RA\%L_<7U///MG
M]!^5-*Z_X+$"(!F,XR>00/3`S]1^73WI))_C^8#XVW+S]X'!^O\`GI1:V_YL
M!C98`]&;[H[J/7_$=.@^IRJX"9"8<^NU\GISU_SC@Y[57*NP$I(4$G@4DDGI
MY?J!`00Q/&Z3`<'G`Z?_`%O<\]`:>X$L;$ED;JIZ^H['_'WI@++CRR.YX`[Y
M_P`_EUHV`KLIQT;?R6Q^1Q_[+]/:L6]?Z_KU&2Q?ZI/]T5$_B=N[&B*[_@_&
MKI=1,AC)V[!P,G)]N/\`/TJI+6Y$@G`$S`<#C^5*.PWN1U0C5JR@H`*`"@`H
M`*`"@`H`*`*K?>;ZF@")_N5DMS-$-44%`!0`4`%`!0`4`%`!0`4`%`!0`^(9
ME7'J*4M@0Y,'!52<,,#/4_E3=^O9_P!;EEP$,,CI7.QC9`3R%R,'/TXR![GM
M]/>M*:W$Q$`,N[:0I)V\]3CK^(S^6>];6\_R_P`A$WXT6??\O\@(6V'='G"J
M,MD9_+Z=?;@5*5]?Z_`!T)+J&88;H1Z?UYZ_E0EK;]6`YP2N5^\IR/\`/OTI
MQT7W_F!&^Q7,I/RYPWU'0^^.G_ZJ>X$J9QEA@GMZ?Y_6E'N`UP`QS]QQM;Z]
M!_@?PJ@&1N-N'^9EX!Q][T(SZ\^W4YQ2M=@2!,J0_)8?-_GT_P`]:8$9^7YS
M]^,8;_:'^?UR/>DW8!V_Y?,V[B?N`=3G_.?I1;N!&P\MLY)W9W?4]/\`#_\`
M56=KOY_U_F,="`L2XXR,@5%3XGZ@B*\_@]>:JEU!C8DW1\#)!)'OT_GTIS=G
M_7F*UQDY#2DCH<$?E1'1">Y'5"-6K*"@`H`*`"@`H`*`"@`H`JM]YOJ:`(G^
MY62W,T0U104`%`!0`4`%`!0`4`%`!0`4`%`$MO@R@$=0>]3/8:W"+M_OK_6J
ME^C_`$&6N5<@<!N1]?\`//YUANOZ_K^D4*P\SY/X?XL']/Q_E]:TI=1,0IG=
M%G`(RI]/_P!1P?QQVK80N\E=HXD.0?;'4_X>N12;LK@,;]Z<+G$1R,_Q$?7\
ML^I]J2LEJ`[Y0XE4\.`#_0_T_'VH;7<![Y(V@XSU/I_]?T_SF4TMV,B'EERN
M,(,D#MZ'\/\`Z_M57O\`UKKM]XA\;[5VNPRIVY]?3_/K0I+IZ[=`$>5&^7>N
MT@YY'Y?C_GUJM>S^Y_Y`0^9^\21BI(.WJ.GK_7TQQ1_7;\P)_M$6/O?I2U[?
ME_F!')+&3NSD#AASS_CT/MR?Q6K:T\]U_GY@1Q3*A.>V0O)X&?I_D8JK/^FO
M\P'-<(V[*MR,?YYJ/9ONM[]?\AW".5615`.]1QGIG'M4SA9MWW?Z^@(9.2RH
MQ[Y_#V_Q]Z*>C?R!C[7I^?\`2IJ;_P!>8EN1SKNF;;R?3%.+LA/<AJQ&K5E!
M0`4`%`!0`4`%`!0`4`56^\WU-`$3_<K);F:(:HH*`"@`H`*`"@`H`*`"@`H`
M*`"@"6W_`-<OX_RJ9[#6X1=O]]?ZU4OT?Z#+4K;5..I!Q[<5A%79162=MH!8
M@COU_/\`Q_2MG!"N#&1\!@&[@X'\_P"=.-H[:??_`%Z"&F5EX5V.>I)/'T_^
MO3Y4]6D`#S6'&\C\:/=78`VR^C_K1>/E_P`-L`WRY">4;W..M/G5K7_$+#A%
M(?X#2YX]P$,3CDC`Z<G%',@#83W7'^\/\:?,OZ3`41D]60?5J3EY/[@`1=1Y
MD?'^U2Y_)_<`K(`JC>N,DY&?\*$[N]F,;L7O(/R/^%.[[?D(<$C_`.>O_CII
M7EV_$!\159,B7(QTP?\`/%3*[6WY#&RO&Y'WASZ?_7]J<8RC_7_``EM\8X)/
M7J/I45+WU_K<""8[IB5YSC'Y54=$2]Q'QCG!;N1_G_/O30C2K0H*`"@`H`*`
M"@`H`*`"@"JWWF^IH`B?[E9+<S1#5%!0`4`%`!0`4`%`!0`4`%`!0`4`2V_^
MN7\?Y5,]AK<8KE1D?RS6C28QWFR<DMUZ\4N1``F=3PV,^W^?\XHY(L`::0\[
MC^'%"A%=`$WO_?;\Z?*NP`)'_OMGZT<J[`(S,>I)^IH22V`;TYI@+0`'T%`"
M#CB@!:`$/ZT`/',7T/\`/_(I=0&TP$[X_&@!Z\*Q_"D]T`T\TP)[?YD((XYS
M^E8SW_KS`;<-B5@./4T06@GN0U8C5JR@H`*`"@`H`*`"@`H`*`*K?>;ZF@")
M_N5DMS-$-44%`!0`4`%`!0`4`%`!0`4`%`!0!+;IND&#C'-3-Z#6Y%WSVK48
MM``>G-`"#WZT`+0`AXYH`4>M`!0`G3C\J`%'ZT`!]:`#-``/UH`5."5/0C_/
MZTF`,"O!'TH3N`@4G@<GK0W8!S$;0`<XYS0NX#33`EA^1,]CD']/Z_YXK*>K
M_KS!B7'^O;\/Y40V$]R*J$:M64%`!0`4`%`!0`4`%`!0!5;[S?4T`1/]RLEN
M9HAJB@H`*`"@`H`*`"@`H`*`"@`H`*`)K9B)@/48_K4S6@UN1@%N`,UKL,%5
MC_"21UXI70"^6Y/W&_*CF7<!"CCDJV._%',NX#C$XY*X'N:7/$!-ASU7_OH?
MXT<R_I,`"'U7_OH?XT<R_I,!?+/]Y/\`OH4<Z\_N`;L&<^8OZ_X4<WE^7^8"
M[5_OK^O^%'-Y?E_F`NU<?ZP?D?\`"ES/L*XT!,G+'CI@?_7IW87%^3^\W_?/
M_P!>E=_T_P#@!<,1_P!YOR_^O1=A<4,B]BP]^/\`&EJPN!=",;"!_O?_`%J-
M0N("@/W6_P"^O_K4[O\`I?\`!"X;D'1/S/\`^JC7N%Q1+A2H1<'Z_P"-)QN[
MA<:[%V+'J?2A*RL(;3`U:LH*`"@`H`*`"@`H`*`"@"JWWF^IH`B?[E9+<S1#
M5%!0`4`%`!0`4`%`!0`4`%`!0`4`.#LHP&(^AHLF`OF/_?;\Z7*@N-)+')))
M]Z=K`)0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!JU904`%`!0
M`4`%`!0`4`%`%5OO-]30!$_W*R6YFB&J*"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`-6K*"@`H`*
M`"@`H`*`"@`H`JM]YOJ:`(G^Y62W,T0U104`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!JU904`%`!
M0`4`%`!0`4`%`%5OO-]30!$_W*R6YFB&J*"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`-6K*"@`H`
M*`"@`H`*`"@`H`JM]YOJ:`(G^Y62W,T0U104`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!JU904`%`
M!0`4`%`!0`4`%`%5OO-]30!$_P!RLEN9HAJB@H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@#5JR@H`
M*`"@`H`*`"@`H`*`*K?>;ZF@")_N5DMS-$-44%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`:M64%`
M!0`4`%`!0`4`%`!0!5;[S?4T`1/]RLEN9HAJB@H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@#5JR@H
M`*`"@`H`*`"@`H`*`*K?>;ZF@")_N5DMS-$-44%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`:M64%
M`!0`4`%`!0`4`%`!0!5;[S?4T`1/]RLEN9HAJB@H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@#5JR@
MH`*`"@`H`*`"@`H`*`*K?>;ZF@")_N5DMS-$-44%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`:M64
M%`!0`4`%`!0`4`%`!0!5;[S?4T`1/]RLEN9HAJB@H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@#5JR
M@H`*`"@`H`*`"@`H`*`*K?>;ZF@")_N5DMS-$-44%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`:M6
M4%`!0`4`%`!0`4`%`!0!5;[S?4T`1/\`<K);F:(:HH*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`U
M:LH*`"@`H`*`"@`H`*`"@"JWWF^IH`B?[E9+<S1#5%!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`&
MK5E!0`4`%`!0`4`%`!0`4`56^\WU-`$3_<K);F:(:HH*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
MU:LH*`"@`H`*`"@`H`*`"@"JWWF^IH`B?[E9+<S1#5%!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
#`/_9
`






















#End
