#Version 8
#BeginDescription
/// Version 1.29   30.03.10   th@hsbCAD.de
/// Putz Ebene eingeführt: Bearbeitungen in Putzebene nicht möglich






















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 29
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses TSL erzeugt die Konstruktion für Kabelschächte oder Unterverteiler
/// </summary>

/// <remark Lang=en>
/// Lux Haus  design copyright applies
/// </remark>

/// History

/// Version 1.29   30.03.10   th@hsbCAD.de
/// Putz Ebene eingeführt: Bearbeitungen in Putzebene nicht möglich
/// Version 1.28   04.12.08   th@hsbCAD.de
///    - Datenexport Zeitvorgabe
/// Version 1.27   27.09.07   AL
///    - Fräsungs-Tiefe der mittleren GT von 55 auf 60 mm geä. Z.203
/// Version 1.26   15.02.07   AL
///    - Sperrfläche für Zone -2 (GKB) aktiviert. Z.500
/// Version 1.25   06.02.07   AL
///    - Abrolllisten "String" auf 4 erweitert!
/// Version 1.24   01.02.07   AL
///    - Fräsungs-Tiefe der mittleren GT auf 55 geä. und Eigenschaft "Komplett fräsen ergänzt. Z.203
/// Version 1.23   24.01.07   AL
///    - linke und rechte Sägung in Fräsung geä. Z.477
///    - Im Bereich Kabelschacht werden keine NR erzeugt. Z.494
///    - Bei oberer und unterer GT Eigenschaft "Width Milling Zone 2/-2" von 0 auf 52 geä. Z.209
/// Version 1.22   11.08.06   AL
///    - Fehler bei Verteilerkasten mit der oberen und unteren GT behoben.
///      Zeile 202 und 222
/// Version 1.21   01.08.06   th@hsbCAD.de
///    - Kontur veröffentlicht
/// Version 1.20   Datum: 12.12.05   AL
///    - Option UV-Breite ergänzt
///    - Toolindex Fräslinie für Kabelschacht = 2 
///    - Pplyinie bei geg. gestrichelt 
///    - GT werden bei Kabelschacht in GKB nicht gefräst, da Platte li + re gesägt wird
/// Version 1.19   Datum: 08.12.05   th@hsbCAD.de
///    - Korrektur Einfügepunkt GT bei UV
/// Version 1.18   Datum: 24.11.05   th@hsbCAD.de
///    - Fehlermeldung bei Neuberchnung des Elements unterbunden
/// Version 1.17   Datum: 02.11.05   AL
///    - bei der mittleren GT bei UV wird GKB nicht 50 mm größer gefräst
///    - UV jetzte auch a.D.S möglich --> lstPropString.append(sSide) ergänzt
/// Version 1.16   Datum: 14.10.05   th@hsbCAD.de
///    - UV erhält Grifftaschen mit 50mm Falz in GKB
/// Version 1.15   Datum: 13.10.05   th@hsbCAD.de
///    - GKB werden unterstützt
///    - erzeugt Sägelnien am Kabelschacht, wenn GKB vorhanden
///    - verwendet LUX-GT statt LUX-Grifftasche
/// Version 1.14   Datum: 21.09.05   AL
///    - Vorgabemaße geä.
/// Version 1.13   Datum: 17.02.05   th@hsb-systems.de
///    - CNC Bearbeitung im Obergurt/Untergurt kommt nicht mehr doppelt
/// Version 1.12   Datum: 23.09.04   th@hsb-systems.de
///    - Ausfräsung wird an llen schneidenen Stäben ausgeführt
/// Version 1.11   Datum: 13.08.04   AL
///    - UV-Vorgabemaße geä. in 305 / 525
/// Version 1.10   Datum: 12.08.04   th@hsb-systems.de
///    - Ausfräsung und Umrandung korrigiert
/// Version 1.10   Datum: 29.07.04   AL + TH
///    - Stiele li+re werden nciht mehr eingezeichnet Zeile 147 + 187
///    - Grifftasche unten wird unterkante Wand bündig gezeichnet
/// Version 1.09   Datum: 28.07.04   th@hsb-systems.de
///    - Routinen zur Bauteilerkennung verändert
///    - neue Option 'explizit strecken gegen Stab'
///    - Ausklinkung integriert
/// Version 1.08   Datum: 16.06.04   AL
///   In Zeile 322 (nZone > 5) in (nZone < 0) geä. -- Text "geg."
/// Version 1.07   Datum: 08.06.04   th@hsb-systems.de
///    Bemassung bezieht sich auf geänderte Einfügepunkte
/// Version 1.06   Datum: 03.06.04   th@hsb-systems.de
///    Seite der Grifftasche (adS/geg) wird korrekt übernommen
///    Einfügepunkt nun linke Ecke des Bereichs
///    es wird nun das TSL LUX-Grifftasche und nicht mehr LUX-Grifftasche_noDialog angewendet,
///    d.h. LUX-Grifftasche_noDialog kann gelöscht werden
///    deutsche Übersetzung ergänzt
/// Version 1.05   Datum: 26.03.04   th@hsb-systems.de
///    Auswahl Seite als Klartext ads / geg
///    Kabelschacht ist Standardvorgabe
///    Anzahl GT bei Kabelschacht von 4 auf 3 reduziert
/// Version 1.04    15.03.2004   th@hsb-systems.de
///     renamed Lux-Kabelschacht to Lux-E-Schacht
///     Eigenschaft 'Typ' ergänzt  //  porperty 'Type' added
///     Symbol und Bemassung ergänzt   // display and dims added
/// Version 1.03    02-03-2004   as@hsb-cad.com  


// basics and props
	U(1,"mm");
	PropDouble dWidth(0,U(315),T("Breite Kabelschacht"));
	PropDouble dHeight(1,U(1300),T("Höhe UV ab Uk Wand"));
	PropDouble dWidthGT(2,U(315),T("Öffnungsbreite UV"));
	PropDouble dHeightGT(3,U(565),T("Öffnungshöhe UV"));
	String sArType[] = {T("UV"), T("Kabelschacht"),T(""),T("")};
	PropString sType(0,sArType,T("Typ"),1);


	//String sArZone[] = {"ads", "geg"};
	String sArSide[] = {T("Opposite Iconside"),T("Iconside")};
	PropString sSide(1,sArSide,T("Side"),0);
	int nArOnIcon[] = {-1, 1};
	int nOnIcon= nArOnIcon[sArSide.find(sSide,0)];

	String sArNY[] = {T("No"), T("Yes")};
	PropString sSelectStretch(2,sArNY,T("select stretch beam explicitly"),0);
	int nZone = 1;

	// set plaster namme
	String sPlaster = "PUTZ";
	
	setExecutionLoops(2);
	
// on insert
	if(_bOnInsert){
  		_Element.append(getElement(T("Select element")));
  		_PtG.append(getPoint(T("Select reference point")));
  		_Pt0 = getPoint(T("Select insertion point"));

  		Element el = _Element[0];
  		Vector3d vx = el.vecX();
  		Vector3d vy = el.vecY();
  		Vector3d vz = el.vecZ();
		Point3d p0 = el.coordSys().ptOrg();

  		/*double dProjZ = vz.dotProduct(el.ptOrg() - _Pt0 );
  		double dProjY = vy.dotProduct(el.ptOrg() - _Pt0 );
  		_PtG[0] = _PtG[0] + dProjY * vy + dProjZ*vz;
  		_Pt0 = _Pt0 + dProjY*vy + dProjZ * vz;*/
  
  		showDialog();

		//nOnIcon= sArSide.find(sSide,0);
		//relocate _Pt0
		_Pt0 = _Pt0 - vz * vz.dotProduct(_Pt0 - p0);
		_Pt0 = _Pt0 - vy * vy.dotProduct(_Pt0 - p0);
		
		if (nOnIcon == -1)
			_Pt0 = _Pt0 - vz * el.zone(0).dH();
		for (int i = 0; i < _PtG.length();i++)
			_PtG[i] = _PtG[i] - vz * vz.dotProduct(_PtG[i] - _Pt0);

		
		if (sSelectStretch == sArNY[1])
			_Beam.append(getBeam("\n" + T("select beam to stretch to"))); 



		// get the outline of outer zone 
		int nOuterZone;
		for (int i = 1 ; i < 6; i++){	
			if (el.zone(nOnIcon * i).dH()> 0 && el.zone(nOnIcon * i).material().makeUpper()!=sPlaster)
				nOuterZone = nOnIcon * i;
		}



  		// ***
  		// Find upper and lower beam.
  		// ***
  		Beam arBms[] = el.beam();

	// find railing beams left and right
		Beam bmRailL[0], bmRailR[0];
		Point3d pRef[0];
		pRef.append(_Pt0 - vx * 0.5 * el.dBeamWidth());
		pRef.append(_Pt0 + vx * (0.5 * el.dBeamWidth() + dWidth));
		pRef[0].vis(3);
		pRef[1].vis(8);
	
		for (int j = 0; j < 2; j++) {
			Body bdTopInter ( pRef[j] , vy, vz, vx, U(10000), U(1000), U(60),0,0,0);
			//if(_bOnDebug)bdTopInter.vis(j+2);	
			for (int i = 0 ; i< arBms.length(); i++)			
				//find intersection with temp body
				if (bdTopInter.hasIntersection(arBms[i].envelopeBody()) && !arBms[i].vecX().isParallelTo(vy)){
						if (j == 0) bmRailL.append(arBms[i]);
						if (j == 1) bmRailR.append(arBms[i]);
				}
	
		}//END j
	
	// find the top beam	
		Beam bmTopL, bmTopR;
		for (int i = 0 ; i< bmRailL.length(); i++)
			if (bmRailL[i].ptCen().Z() > bmTopL.ptCen().Z())
				bmTopL = bmRailL[i];
		for (int i = 0 ; i< bmRailR.length(); i++)
			if (bmRailR[i].ptCen().Z() > bmTopR.ptCen().Z())
				bmTopR = bmRailR[i];
	
	// find the bot beam	
		Beam bmBotL, bmBotR;
		//initialize with first beam of array
		bmBotL = bmRailL[0];
		bmBotR = bmRailR[0];
		for (int i = 0 ; i< bmRailL.length(); i++)
			if (bmRailL[i].ptCen().Z() < bmBotL.ptCen().Z())
				bmBotL = bmRailL[i];
		for (int i = 0 ; i< bmRailR.length(); i++)
			if (bmRailR[i].ptCen().Z() < bmBotR.ptCen().Z())
				bmBotR = bmRailR[i];
	
	// overwrite if explicitly stretching is required
		if (sSelectStretch == sArNY[1]){
			bmBotL = _Beam[0];
			bmBotR = _Beam[0];
		}
	
	// AS method to filter horizontal beams
	  Beam arHorBms[0];
	  for(int i = 0;i<arBms.length();i++){
	    if(arBms[i].vecX().isPerpendicularTo(vy)) arHorBms.append(arBms[i]);
	  }

	
	
	
	  // ***
	  // End find upper and lower beam.
	  // ***
	  // Create beams.
	  // ***
	  Beam bmLeft;
	  //Point3d ptIns = _Pt0  + 0.5*dMax*vy;//+ el.dBeamHeight()*vx
	  Point3d ptIns = _Pt0;
	  ptIns.setZ((bmTopL.ptCen().Z() + bmBotL.ptCen().Z())/2);
	//  bmLeft.dbCreate(ptIns , vy, vz, vx, dHeightGT, el.dBeamWidth(), el.dBeamHeight(), 0, -1, -1);
	  bmLeft.assignToElementGroup(el,TRUE);
	  bmLeft.setColor(20);
	

	  bmLeft.stretchDynamicTo(bmTopL);
	  bmLeft.stretchDynamicTo(bmBotL);
	
	  Beam bmRight;
	  ptIns.setZ((bmTopL.ptCen().Z() + bmBotL.ptCen().Z())/2);
	  ptIns = ptIns + dWidth*vx;
	
	//  bmRight.dbCreate(ptIns, vy, vz, vx, dHeightGT, el.dBeamWidth(), el.dBeamHeight(), 0, -1, 1);
	  bmRight.assignToElementGroup(el,TRUE);
	  bmRight.setColor(20);

	  bmRight.stretchDynamicTo(bmTopR);
	  bmRight.stretchDynamicTo(bmBotR);
	
	  // ***
	  // End create beams.
	  // ***
	
	  String strScriptName = "LUX-GT"; // name of the script
	  Vector3d vecUcsX = vx;
	  Vector3d vecUcsY = vy;
	  Beam lstBeams[0];
	  Element lstElements[0];
	  Point3d lstPoints[0];
	
	  int lstPropInt[0];
	  double lstPropDouble[0];
	  String lstPropString[0];
	
	  lstPropDouble.append(dWidth); //Width GT
	  lstPropDouble.append(dHeightGT); //Height GT
	  lstPropInt.append(abs(nOuterZone));
	
	
	  lstElements.append(el); // will become _Element0
	
	
	// START Unterverteiler
	  if (sType == sArType[0]){
	
		// mittlere GT --> Öffnung für Verteilerkasten
			lstPropString.append(T("No")); //Without rabbit (Falz).
			lstPropString.append(T("Middle"));//(1) hor. Ausrichtung
			lstPropString.append(T("Top"));//(2) vert. Ausrichtung
			lstPropString.append(sSide);//(3) Seite
			lstPropString.append(T("No"));//(4) Freistich
			lstPropString.append(T("Yes"));//(5) Absaugung
			lstPropString.append(T("Yes"));//(6) Komplett fräsen

			lstPoints.append(_Pt0  + dHeight*vy + dWidth/2*vx); // will become _Pt0    + el.dBeamHeight()*vx
			
			lstPropDouble.setLength(0);
			lstPropDouble.append(dWidthGT);		// GT Width	
			lstPropDouble.append(dHeightGT);	// GT Height
			lstPropDouble.append(U(0));		// Rotation
			lstPropDouble.append(U(10));		// Rabbet width	
			lstPropDouble.append(U(8));		// Rabeet depth
			lstPropDouble.append(U(0));		//Width Milling Zone 2/-2		
			lstPropDouble.append(U(0));		//Width Milling Zone 3/-3			
			lstPropDouble.append(U(0));		//Width Milling Zone 4/-4			
			lstPropDouble.append(U(0));		//Width Milling Zone 5/-5		
			lstPropDouble.append(U(60));		//"Frästiefe (0 = Plattendicke)"					

		// obere und untere GT
			TslInst tslMidGT;
			tslMidGT.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, 
			lstPropInt, lstPropDouble, lstPropString ); // create new instance
			
			//lstPropDouble.setLength(0); 
			lstPoints.setLength(0);
			lstPropDouble.append(U(237));		// GT Width	
			lstPropDouble.append(U(137));		// GT Height
			lstPropDouble.append(U(0));		// Rotation
			lstPropDouble.append(U(10));		// Rabbet width	
			lstPropDouble.append(U(8));		// Rabeet depth
			lstPropDouble.append(U(52));		//Width Milling Zone 2/-2			
	  }	
		// END Unterverteiler

	  else
			lstPropDouble.setLength(0);			

			lstPropString.setLength(0);
			lstPropString.append(T("Yes"));
			lstPropString.append(T("Middle"));
			lstPropString.append(T("Bottom"));
			lstPropString.append(sSide);
			
			//lstPoints.setLength(0);
			lstPropDouble.setLength(0);
			lstPropDouble.append(U(237));		// GT Width	
			lstPropDouble.append(U(137));		// GT Height
			lstPropDouble.append(U(0));		// Rotation
			lstPropDouble.append(U(10));		// Rabbet width	
			lstPropDouble.append(U(8));		// Rabeet depth
			lstPropDouble.append(U(52));		//Width Milling Zone 2/-2		
	

			double dEl;
			if (bmTopL.ptCen().Z() > bmTopR.ptCen().Z())
				dEl = vy.dotProduct(
				( bmTopL.ptCen()+0.5*bmTopL.dW()*vy )  - _Pt0 );
			else
				dEl = vy.dotProduct(
				( bmTopR.ptCen()+0.5*bmTopR.dW()*vy )  - _Pt0 );
			lstPoints.append(_Pt0 + (0.5*dWidth)*vx + dEl*vy);
	
	
			Point3d ptTopGT = lstPoints[0] - vy * U(137) * 0.5;//Standardsize of GT
			
			TslInst tslTopGT;
			tslTopGT.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements,lstPoints,
			lstPropInt, lstPropDouble,lstPropString ); // create new instance
				
			lstPropString.setLength(0);
			lstPropString.append(T("Yes"));
			lstPropString.append(T("Middle"));
			lstPropString.append(T("Top"));
			lstPropString.append(sSide);

			lstPoints.setLength(0);
			

			if (bmBotL.ptCen().Z() < bmBotR.ptCen().Z())
				dEl = vy.dotProduct(
				( bmBotL.ptCen()-0.5*bmBotL.dW()*vy )  - _Pt0 );
			else
				dEl = vy.dotProduct(
				( bmBotR.ptCen()-0.5*bmBotR.dW()*vy )  - _Pt0 );
			lstPoints.append(_Pt0 + (0.5*dWidth)*vx + dEl*vy);
	
	
	
			TslInst tslBottomGT;
			tslBottomGT.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements,lstPoints,
			lstPropInt, lstPropDouble,lstPropString ); // create new instance
	
			Point3d ptBottomGT = lstPoints[0] + vy * U(137) * 0.5;//Standardsize of GT
	  
	
	// START Kabelschacht
	  if (sType == sArType[1]){		
			TslInst tslGT;
			lstPropString.setLength(0);
			lstPropDouble.setLength(0);
	    		lstPropString.append(T("Yes"));
			lstPropString.append(T("Middle"));
			lstPropString.append(T("Middle"));
			lstPropString.append(sSide);

			lstPoints.setLength(0); // setzt 
			lstPropDouble.append(U(237));		// GT Width	
			lstPropDouble.append(U(137));		// GT Height
			lstPropDouble.append(U(0));		// Rotation
			lstPropDouble.append(U(10));		// Rabbet width	
			lstPropDouble.append(U(8));		// Rabeet depth
			lstPropDouble.append(U(0));		//Width Milling Zone 2/-2		

			double dGTDist = (ptTopGT.Z()-ptBottomGT.Z())/3;
			for (int i = 1; i < 3; i++) {
				lstPoints.append(ptBottomGT + vy * i * dGTDist);
				tslGT.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements,lstPoints,
			lstPropInt, lstPropDouble,lstPropString ); // create new instance
				lstPoints.setLength(0);
			}
	   }
	//END Kabelschacht
	return;
	
	}//END bOnInsert





//if(_Element.length() == 0)eraseInstance(); return;
//if(_PtG.length() == 0)eraseInstance(); return;


	Element el = _Element[0];
	Vector3d vx = el.coordSys().vecX();
	Vector3d vy = el.coordSys().vecY();
	Vector3d vz = el.coordSys().vecZ();
	Point3d ptRefer = _PtG[0]; ptRefer.vis(2);
	Point3d ptInsert = _Pt0;  ptInsert.vis(9);
	Point3d p0 = el.coordSys().ptOrg();

	//relocate _Pt0
	_Pt0 = _Pt0 - vz * vz.dotProduct(_Pt0 - p0);
	if (nOnIcon == -1)
		_Pt0 = _Pt0 - vz * el.zone(0).dH();
	for (int i = 0; i < _PtG.length();i++)
		_PtG[i] = _PtG[i] - vz * vz.dotProduct(_PtG[i] - _Pt0);

	Beam arBms[0];
	arBms = el.beam();

// find railing beams left and right
	Beam bmRailL[0], bmRailR[0];
	Point3d pRef[0];
	pRef.append(_Pt0 - vx * 0.5 * el.dBeamWidth());
	pRef.append(_Pt0 + vx * (0.5 * el.dBeamWidth() + dWidth));
	pRef[0].vis(3);
	pRef[1].vis(8);

	for (int j = 0; j < 2; j++) {
		Body bdTopInter ( pRef[j] , vy, vz, vx, U(10000), U(1000), U(60),0,0,0);
		//if(_bOnDebug)bdTopInter.vis(j+2);	
		for (int i = 0 ; i< arBms.length(); i++)			
			//find intersection with temp body
			if (bdTopInter.hasIntersection(arBms[i].envelopeBody()) && !arBms[i].vecX().isParallelTo(vy)){
					if (j == 0) bmRailL.append(arBms[i]);
					if (j == 1) bmRailR.append(arBms[i]);
			}

	}//END j

// find the top beam	
	Beam bmTopL, bmTopR;
	for (int i = 0 ; i< bmRailL.length(); i++)
		if (bmRailL[i].ptCen().Z() > bmTopL.ptCen().Z())
			bmTopL = bmRailL[i];
	for (int i = 0 ; i< bmRailR.length(); i++)
		if (bmRailR[i].ptCen().Z() > bmTopR.ptCen().Z())
			bmTopR = bmRailR[i];

// find the bot beam	
	Beam bmBotL, bmBotR;
	
// railing beams found
	if (bmRailL.length()>0 && bmRailR.length()>0){
		//initialize with first beam of array
		bmBotL = bmRailL[0];
		bmBotR = bmRailR[0];
		for (int i = 0 ; i< bmRailL.length(); i++)
			if (bmRailL[i].ptCen().Z() < bmBotL.ptCen().Z())
				bmBotL = bmRailL[i];
		for (int i = 0 ; i< bmRailR.length(); i++)
			if (bmRailR[i].ptCen().Z() < bmBotR.ptCen().Z())
				bmBotR = bmRailR[i];

	// overwrite if explicitly stretching is required
		if (sSelectStretch == sArNY[1]){
			bmBotL = _Beam[0];
			bmBotR = _Beam[0];
		}

	// determine a common bot and top beam

		Beam bmBottom, bmTop;
		if (bmBotL.ptCen().Z() < bmBotR.ptCen().Z()) bmBottom = bmBotL;
		else bmBottom = bmBotR;

		if (bmTopL.ptCen().Z() < bmTopR.ptCen().Z()) bmTop = bmTopL;
		else bmTop = bmTopR;




		double dOffset = 0;
		if (nZone < 0) dOffset = el.zone(0).dH();//el.dPosZOutlineFront() - el.dPosZOutlineBack();
		Plane pnTop(bmTop.ptCen(), bmTop.vecD(_ZW));
		Plane pnBottom(bmBottom.ptCen(), bmBottom.vecD(_ZW));
		Line lnLeft(ptInsert  - vz * dOffset, _ZW);//+ el.dBeamHeight() * vx
		Line lnRight(ptInsert + vx * (dWidth)- vz * dOffset, _ZW);//el.dBeamHeight()+ 



	//set display
		Display dpElement(6);
		dpElement.dimStyle("Elektro");
		if (nOnIcon < 0) dpElement.lineType("Gestrichelt");
	

	//collect points for box
		Point3d pOL[0];
		pOL.append(lnLeft.intersect(pnBottom, - 0.5 * bmBottom.dD(_ZW)));
		pOL.append(lnRight.intersect(pnBottom, - 0.5 * bmBottom.dD(_ZW)));
		pOL.append(lnRight.intersect(pnTop, 0.5 * bmTop.dD(_ZW)));
		pOL.append(lnLeft.intersect(pnTop, 0.5 * bmTop.dD(_ZW)));

	for (int i = 0; i < pOL.length();i++) pOL[i].vis(i);


	//draw box
		PLine plOutline(vz);
		for (int i = 0; i < 4; i++) 
			plOutline.addVertex(pOL[i]);
		plOutline.close();
		dpElement.draw(plOutline);
		
	// publish shape
		_Map.setPLine("eschacht",plOutline);		

	// do milling
		double dBcLength = abs(vy.dotProduct((pOL[0] + pOL[1])/2 - (pOL[2] + pOL[3])/2)) + U(400);
		Point3d pBcIns;
		pBcIns.setToAverage(pOL);
		BeamCut bc0(pBcIns, vy,vx,vz,dBcLength,dWidth,U(60),0,0,0);
		int nBeams = bc0.addMeToGenBeamsIntersect(arBms);


	// draw dim at grip
		if (_PtG.length() <= 1) _PtG.append(lnLeft.intersect(pnTop, 0.5 * bmTop.dD(_ZW)) + U(600) * _ZW);
		_PtG[1].setX(ptRefer.X());
		_PtG[1].setY(ptRefer.Y());
		Point3d pDimHor[0];
		pDimHor.append(ptRefer );
		pDimHor.append(ptInsert );
		pDimHor.append(ptInsert + vx * (dWidth));
		DimLine dlHor (_PtG[1],vx,vy);
		Dim dimHor (dlHor, pDimHor, "<>", "<>", 1,_kDimPerp);
		dpElement.draw(dimHor);
	
	// draw desc at midgrip
		String sTxt = sType + " a.d.S.";
		if (nOnIcon < 0) sTxt = sType + " geg.";
		Point3d pTxt = (lnLeft.intersect(pnBottom, - 0.5 * bmBottom.dD(_ZW)) +
						 lnLeft.intersect(pnTop, 0.5 * bmTop.dD(_ZW)))/2;
		if (_PtG.length() <= 2) _PtG.append(pTxt - U(200) * vx);
		dpElement.draw(sTxt, _PtG[2] + U(300) * vx, vy, -vx, 0,-1);
	
	// draw vertical dim if UV
		Point3d pDimVer[0];
		pDimVer.append(ptRefer);
		pDimVer.append(p0 + dHeight * vy);
		pDimVer.append(p0 + (dHeight + dHeightGT) * vy);
		DimLine dlVer (_PtG[2],vy,-vx);
		Dim dimVer (dlVer, pDimVer, "<>", "<>", 1,_kDimPerp);
		dimVer.setReadDirection(-vx);
		if (sType == sArType[0]) dpElement.draw(dimVer);
	
	
	// GKB
		// find outer zone
		int nOuterZone;
		for (int i = 1 ; i < 6; i++){	
			if (el.zone(nOnIcon * i).dH()> 0 && el.zone(nOnIcon * i).material().makeUpper()!=sPlaster)
				nOuterZone = nOnIcon * i;
		}
		
		// create sawlines for kabelschacht
		if (abs(nOuterZone) > abs(nOnIcon) && sType == sArType[1]){
		//	ElemSaw sawL(nOuterZone, pOL[0], pOL[3],  el.coordSys().vecZ() * nZone,  el.zone(nOuterZone).dH(), 2, _kLeft, _kTurnAgainstCourse, _kOverShoot);
			ElemMill sawL(nOuterZone, pOL[0], pOL[3],  el.coordSys().vecZ() * nZone,  el.zone(nOuterZone).dH(), 2, _kLeft, _kTurnAgainstCourse, _kNoOverShoot);
			el.addTool(sawL);
		//	ElemSaw sawR(nOuterZone, pOL[1], pOL[2],  el.coordSys().vecZ() * nZone,  el.zone(nOuterZone).dH(), 2, _kRight, _kTurnAgainstCourse, _kOverShoot);
			ElemMill sawR(nOuterZone, pOL[1], pOL[2],  el.coordSys().vecZ() * nZone,  el.zone(nOuterZone).dH(), 2, _kRight, _kTurnAgainstCourse, _kNoOverShoot);
			el.addTool(sawR);		
			
			
			if (el.zone(-2).dH() > 0){
			PLine plES(-vz);
			plES.addVertex(pOL[0]);
			plES.addVertex(pOL[1]);
			plES.addVertex(pOL[2]);
			plES.addVertex(pOL[3]);
			plES.close();
			el.addTool(	ElemNoNail(-2,plES));	
			//publish nonail area to map (needed for LUX-Nageln auf Platten)
			_Map.setPLine("plES", plES);
			_Map.setVector3d("vES", el.coordSys().vecZ());	
		
			}
		}
			 
	}// railing beams found		
		
		
//Datenexport Zeitvorgabe
	if (el.bIsValid()) 
	{
		assignToElementGroup(el,TRUE,0,'E');
		Map mapItem;
		mapItem.setInt("Quantity",1);
		ElemItem item(0,sType,_Pt0,el.vecX(),mapItem);
		item.setShow(_kNo);
		el.addTool(item);
		exportWithElementDxa(el);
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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"E0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`"@$]!F@!PB8]>*GF17*QXA'<DTN8?*0U9`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`#A&Q[?G2NAV8\0^I_*IYA\H\1J.V?K2NRK(=2&%`!
M0!5K4R"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@!0I;H*5[#L/$1/4XI<P^4>(E'7)I<S'RH>`
M!T`%2,*!A0`4`%`!0`F0.]`BM6IF%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`*!GI0`X1L>V/K2YD.S'B$=
MS^53S%<H\(HZ`4KL=D+2&%`!0`4`%`!0(3<*=@N(6-%A7$`9N@)^E&B`=Y1_
MB(%+F$5JU)"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`'!&/04KH=F/$)[G\J7,/E'"-1VS]:GF8[(>!CI2&%`PH`*`
M"@`H`0L!185Q-WH*=@N)DF@5QPC<\XQ]:.9"%$8'WF_*E<+B@*,87\Z6HKBY
M.,=O:BP"4`5*V$%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`H!/09HN`\1,>N!4\R*Y6.$2CKDTN9CY1X4#H`*FX["T#"@`H`*`"
M@`R!0(;N%.P7$W&BPKBA6;H":+I`*(_[S`?K3=^WZ!9C@J#L3]:F[%<7=Z`#
MZ"E80G7K0`4`%`!0`4`5*V$%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`\1L>V/K2YD.S'"'U/Y5/,/E'A%';\Z5V59#J0PH`*`"@`H`*`$
MW"BPKB;C3L*XA)-,!,4TFPL.5<YSV':AZ=?Z_+\0)6`1B`!4)I_U_E_F%T(2
M3U-/F:VT]!78E"V?I^J!=0J1!0`4`%`!0`4`%`%2MA!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`X*S=!2NAV'"$]R!2YA\H\1*/?ZU/,Q\J'@`=!BD,
M*!A0`4`%`!0`FX46%<0MZ4[!<0L3185Q.M-*^P"XIV[CL''O1I_7],-`S1?L
M%Q*&[B'Q?Q?3^HJ)"9++_K#4QV$,I@%4MGZ?JAKJ%2(*`"@`H`*`"@`H`J5L
M(*`"@`H`*`"@`H`*`"@`H`*`"@`H`4`GH,T`.$3'T%3S(?*QXA'<DTN8KE'A
M5'0"INQV%H&%`!0`4`%`!D"@0TL*=@N)N-%A7`!FZ`FC1`.$9[D"BXKBA5'J
M:5V%P?&WH!0@&=JTZ?/_`"*Z"5(@H`*`"@!\7\7T_J*F0F2R_P"L-3'80RF`
M52V?I^J&NH5(@H`*`"@`H`*`"@"I6P@H`*`"@`H`*`"@`H`*`"@!PC8]OSI7
M0[,>(?4_E4\P^4>(U';/UI795D.I#"@`H`*`"@`H`3<*+"N)N]J=A7$R33`4
M1L>O'UI70AP1>Y)^E*["XN%'11^/-+45PSF@`H`*`$;[IIH$,[5?3[_T+Z"4
MA!0`H4FE<?*QP3U-%RN0<H`#8]/ZU+%))(?+_K#2CL9C*8!5+9^GZH:ZA4B"
M@`H`*`"@`H`*`*E;""@`H`*`"@`H`*`)%B+`'/%2Y6*4;CQ$HZY-+F8^5#P`
M.@`J1A0,*`"@`H`*`$R/6BPA-WM3L%Q-QHL*X!6/.#]:+H!P3U./I1<5Q0JC
MMGZTKL+CLG&!P/:D(2@`H`*`"@`H`*`$;[IIH$,`R*M[??\`H5T%P*FXAP![
M#BD-;BX]32+<T+CIQ^=!+FP_'MVH);;!FW,3TH2L(2@`JEL_3]4-=0J1!0`4
M`%`!0`4`%`%2MA!0`4`%`!0`H!)P!DT`/6%V[8^M2Y)#L3*I10I[5#=]2UL+
M2&&*`#%,!"<=:!";A3L%QI8T6%<!ENF31L`H0]\#ZT7$*$`/<_I2N%QW`Z`"
MD(.O6@`H`*`"@`H`*`"@`H`*`"@!",C'2F`JH,8Y/TIMZ+U?Z%=!V,>@_6H)
M$)'N?K3`,GMQ]*+`)0`4`%`!0`52V?I^J&NH5(@H`*`"@`H`*`"@"I6P@H`*
M`"@`H`D@_P!<OUJ9;#6Y=Q6!9&_WC5(8E,`H`*`&LC,20,X'---(EB;!W/Y4
M7%<4!1T'YT78KBYXQVI`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`I)/4U7V
M5ZO]!]/Z\A*D04`%`!0`4`%`!0`52V?I^J&NH5(@H`*`"@`H`*`"@"I6P@H`
M*`"@`H`DA_UR_6IEL-;EZL"R)_O&J6PQ*8!0`4`.CZ/]/\:3Z$R&4R0H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*K[/S?Z#Z?UY!4B"@`H`*`"@`H`*
M`"J6S]/U0UU"I$%`!0`4`%`!0`4`5*V$%`!0`4`%`$D/^N7ZU,MAK<O5@61-
M]\U2V&AM,`H`6@!T?23Z?XU+Z$R&51(4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%5]GYO\`0?3^O(*D04`%`!0`4`%`!0`52V?I^J&NH5(@H`*`"@`H
M`*`"@"I6P@H`*`"@`H`DA_UR_6IEL-;EZL"R)_OFJ6PQ*8"4`%`#X^DGT_QI
M/H2QE,D*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"J^S\W^@^G]>05(@
MH`*`"@`H`*`"@`JEL_3]4-=0J1!0`4`%`!0`4`%`%2MA!0`4`%`!0!)#_KE^
MM3+8:W+U8%D3??:J6PT)3`*`"@!T?23Z?XU+Z$R&51(4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%5]GYO\`0?3^O(*D04`%`!0`4`%`!0`52V?I^J&N
MH5(@H`*`"@`H`*`"@"I6P@H`*`"@`H`DA_UR_6IEL-;EZL"R)OOM5+8:$I@%
M`!0`Z/I)]/\`&I?0F0RJ)"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`J
MOL_-_H/I_7D%2(*`"@`H`*`"@`H`*I;/T_5#74*D04`%`!0`4`%`!0!4K804
M`%`!0`4`20_ZY?K4RV&MR]6!9$WWS5+8:$I@%`!0`Z/I)]/\:E]"9#*HD*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"J^S\W^@^G]>05(@H`*`"@`H`*
M`"@`JEL_3]4-=0J1!0`4`%`!0`4`%`%2MA!0`4`%`!0!)#_KE^M3+8:W+U8%
MD3??:J6PT)3`*`"@!T?23Z?XU+Z$R&51(4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%5]GYO]!]/Z\@J1!0`4`%`!0`4`%`!5+9^GZH:ZA4B"@`H`*`"
M@`H`*`*E;""@`H`*`"@"2'_7+]:F6PUN7JP+(F^^U4MAH2F`4`%`#H^DGT_Q
MJ7T)D,JB0H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*K[/S?Z#Z?UY!4
MB"@`H`*`"@`H`*`"J6S]/U0UU"I$%`!0`4`%`!0`4`5*V$%`!0`4`%`$D/\`
MKE^M3+8:W+U8%D3??-4MAH2F`4`%`#H^DGT_QJ7T)D,JB0H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*K[/S?Z#Z?UY!4B"@`H`*`"@`H`*`"J6S]/U0
MUU"I$%`!0`4`%`!0`4`5*V$%`!0`4`%`$D/^N7ZU,MAK<O5@61-]]JI;#0E,
M`H`*`'1])/I_C4OH3(95$A0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`5
M7V?F_P!!]/Z\@J1!0`4`%`!0`4`%`!5+9^GZH:ZA4B"@`H`*`"@`H`*`*E;"
M"@`H`*`"@"2'_7+]:F6PUN7JP+(F^^:I;#0E,`H`*`'1])/I_C4OH3(95$A0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`57V?F_T'T_KR"I$%`!0`4`%`
M!0`4`%4MGZ?JAKJ%2(*`"@`H`*`"@`H`J5L(*`"@`H`*`)(?]<OUJ9;#6Y>K
M`LB;[[52V&A*8!0`4`.CZ2?3_&I?0F0RJ)"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`JOL_-_H/I_7D%2(*`"@`H`*`"@`H`*I;/T_5#74*D04`%`!0
M`4`%`!0!4K804`%`!0`4`20_ZY?K4RV&MR]6!9$WWS5+8:$I@%`!0`Z/I)]/
M\:E]"9#*HD*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"J^S\W^@^G]>0
M5(@H`*`"@`H`*`"@`JEL_3]4-=0J1!0`4`%`!0`4`%`%2MA!0`4`%`!0!)#_
M`*Y?K4RV&MR]6!9$WWVJEL-"4P"@`H`='TD^G^-2^A,AE42%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!5?9^;_0?3^O(*D04`%`!0`4`%`!0`52V?I^
MJ&NH5(@H`*`"@`H`*`"@"I6P@H`*`"@`H`DA_P!<OUJ9;#6Y>K`LB;[YJEL-
M"4P"@`H`='TD^G^-2^A,AE42%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!5?9^;_`$'T_KR"I$%`!0`4`%`!0`4`%4MGZ?JAKJ%2(*`"@`H`*`"@`H`J
M5L(*`"@`H`*`)(?]<OUJ9;#6Y>K`LB;[YJEL-"4P"@`H`='TD^G^-2^A,AE4
M2%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!5?9^;_0?3^O(*D04`%`!0
M`4`%`!0`52V?I^J&NH5(@H`*`"@`H`*`"@"I6P@H`*`"@`H`DA_UR_6IEL-;
MEZL"R)OOM5+8:$I@%`!0`Z/I)]/\:E]"9#*HD*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"J^S\W^@^G]>05(@H`*`"@`H`*`"@`JH]?ZZH:Z_UU"DU9
MV!JS"D(*`"@`H`*`"@"I6P@H`*`"@`H`DA_UR_6IEL-;EZL"R)OOFJ6PT)3`
M*`"@!T?23Z?XU+Z$R&51(4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%5
M]GYO]!]/Z\@J1!0`4`%`!0`4`%`!5+9^GZH:ZA0HMA9A4B"FT-A2$%`!0`4`
M5*V$%`!0`4`%`$D/^N7ZU,MAK<O5@61-]]JI;#0E,`H`*`'1])/I_C4OH3(9
M5$A0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`57V?F_T'T_KR"I$%`!0`
M4`%`!0`4`%7%7NOZW0UK_7F%2W=@]PIR[_U_5P84?9^;_0.G]>05(@H`*`"@
M"I6P@H`*`"@`H`DA_P!<OUJ9;#6Y>K`LB;[YJEL-"4P"@`H`='TD^G^-2^A,
MAE42%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!5?9^;_`$'T_KR"I$%`
M!0`4`%`!0`4`%7!VU_K=%1T_KS05+5B7H%/1K484FP84A!0`4`%`%2MA!0`4
M`%`!0!)#_KE^M3+8:W+U8%D3??:J6PT)3`*`"@!T?23Z?XU+Z$R&51(4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%5]GYO\`0?3^O(*D04`%`!0`4`%`
M!0`52V?I^J&NH4A!2`*`"@`H`*`"@"I6P@H`*`"@`H`DA_UR_6IEL-;EZL"R
M)OOFJ6PT)3`*`"@!T?23Z?XU+Z$R&51(4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%5]GYO]!]/Z\@J1!0`4`%`!0`4`%`!51Z_UU0UU_KJ%)N[T![A2
M$%`!0`4`%`!0!4K804`%`!0`4`20_P"N7ZU,MAK<O5@61-]]JI;#0E,`H`*`
M'1])/I_C4OH3(95$A0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`57V?F_
MT'T_KR"I$%`!0`4`%`!0`4`%5'K_`%U0UU_KJ%'*ENPM;<*>EKI?>/3H%2VV
M*]PI""@`H`*`*E;""@`H`*`"@"2'_7+]:F6PUN7JP+(F^^:I;#0E,`H`*`'1
M])/I_C4OH3(95$A0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`57V?F_T'
MT_KR"I$%`!0`4%J#"@)1LAT@PY%);$#:8!5P\_ZU14?Z^]!4O?4EA3V7]>8^
M@5(@H`*`"@`H`J5L(*`"@`H`*`)(?]<OUJ9;#6Y>K`LB;[YJEL-"4P"@`H`=
M'TD^G^-2^A,AE42%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!QZU3^'Y
MO]!]/Z\A,TA!F@J*U%I&P4`%!$]A\O\`K#2CL9#*8!5+9^GZH:ZA1?N%PI-W
M$%(`H`*`"@`H`J5L(*`"@`H`*`)(?]<OUJ9;#6Y>K`LB;[[52V&A*8!0`4`.
MCZ2?3_&I?0F0RJ)"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`$;[IIH$-7I
M5/;[_P!"N@M2(4=:"H[BTC4*`"@B>PZ7_6&E'8R&TP"JCU_KJAKK_74*35A/
M0*0!0`4`%`!0`4`5*V$%`!0`4`%`$D/^N7ZU,MAK<O5@61-]\U2V&A*8!0`4
M`.CZ2?3_`!J7T)D,JB0H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!&^Z::!
M#5Z53V^_]"N@M2(4=:"H[BTC4*`"@B>P^7_6&E'8R&4P"J6S]/U0UU"DE<04
MW%K<;36X5(@H`*`"@`H`J5L(*`"@`H`*`)(?]<OUJ9;#6Y>K`LB;[YJEL-"4
MP"@`H`='TD^G^-2^A,AE42%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`(WW
M330(:O2J>WW_`*%=!:D0HZT%1W%I&H4";2``GH*#.4DQTO\`K#2CL0-I@%7'
M7^O-%1_K[PI.5_0384?9^?\`F'0*D04`%`!0`4`5*V$%`!0`4`%`$D/^N7ZU
M,MAK<O5@61-]\U2V&A*8!0`4`.CZ2?3_`!J7T)D,JB0H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@!&^Z::!#5Z53V^_]"GL.Q4B'!#QGCZTK@G8/E`Y.?I1
MJ#;89'91^-%A`6)ZFBP"4`%`!5Q=KO\`K=#6G]>84N7M^:"W8*&^@,*D04`%
M`!0`4`5*V$%`!0`4`%`$D/\`KE^M3+8:W+U8%D3??-4MAH2F`4`%`#H^DGT_
MQJ7T)D,JB0H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`X[T`+D#H/SI_9^;
M_0?3^O(-Q^GTI6$)0`4`%`!0`4`%`!5+9^GZH:ZA4B"@`H`*`"@`H`*`*E;"
M"@`H`*`"@"2'_7+]:F6PUN7JP+(F^^:I;#0E,`H`*`'1])/I_C4OH3(95$A0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`57V?F_T'T_KR"I$%`!0`4`%`
M!0`4`%4MGZ?JAKJ%2(*`"@`H`*`"@`H`J5L(*`"@`H`*`)(?]<OUJ9;#6Y>K
M`LB;[YJEL-"4P"@`H`='TD^G^-2^A,AE42%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!5?9^;_0?3^O(*D04`%`!0`4`%`!0`52V?I^J&NH5(@H`*`"@
M`H`*`"@"I6P@H`*`"@`H`DA_UR_6IEL-;EZL"R)OOFJ6PT)3`*`"@!T?23Z?
MXU+Z$R&51(4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%5]GYO]!]/Z\@
MJ1!0`4`%`!0`4`%`!5+9^GZH:ZA4B"G;2X!2`*`"@`H`*`*E;""@`H`*`"@"
M2'_7+]:F6PUN7JP+(F^^:I;#0E,`H`*`'1])/I_C4OH3(95$A0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`57V?F_T'T_KR"I$%`!0`4`%`!0`4`%7%VN
M_P"MT-:?UYA2LN_^8:!3NK:?C\QW5@J6VQ7N%(04`%`!0!4K804`%`!0`4`2
M0_ZY?K4RV&MR]6!9$WWS5+8:$I@%`!0`Z/I)]/\`&I?0F0RJ)"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`JOL_-_H/I_7D%2(*`"@`H`*`"@`H`*I;/
MT_5#74*23>PK7"AJP[6"D(*`"@`H`*`*E;""@`H`*`"@"2'_`%R_6IEL-;EZ
ML"R)OOFJ6PT)3`*`"@!T?23Z?XU+Z$R&51(4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%5]GYO\`0?3^O(*D04`%`!0`4`%`!0`54>O]=4-=?ZZA2;;"
M[84_L_/_`##H%2(*`"@`H`*`*E;""@`H`*`"@"2'_7+]:F6PUN7JP+(F^^:I
M;#0E,`H`*`'1])/I_C4OH3(95$A0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`57V?F_T'T_KR"I$%`!0`4`%`!0`4`%5'K_75#77^NH4675A9!3;73^OZ
M]1W05+=Q7"D(*`"@`H`J5L(*`"@`H`*`)(?]<OUJ9;#6Y>K`LA;[[5:V&@H`
M*`"@!T?23Z?XU+Z$R&51(4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%5
K]GYO]!]/Z\@J1!0`4`%`!0`4`%`!5+9^GZH:ZA4B"@`H`*`"@`H`*`#_V0%5
`



























#End
