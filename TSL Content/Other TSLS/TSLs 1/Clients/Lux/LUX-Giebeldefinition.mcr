#Version 7
#BeginDescription
Version 1.47   17.06.2008    AL
   - Farben aktualisiert
Version 1.46   14.03.2007    AL
   - Vorgabe für Sateliten "LUX-Giebel_FP1_8" Deckenkopfabschnitt von 60 auf 80 mm geä. (für FP1)
Version 1.45   08.01.2007    AL
   - Wandaufbau "Armierungsputz" und "DWD-Platte + Dämmung"
   - Farbpalette aktualisiert
Version 1.44   01.08.2006    AL
   - Index von Eigenschaft sDetailTopLeft und sDetailTopRight geä.
Version 1.43   17.12.2005    AL
   - Fusspunkt-String "4 - KBD oder 6 - Pfettend. o. Kniest." geä. --> Satelit FP_1-8 wird nicht mehr eingefügt
   - Eigenschaften für Detail oben links und rechts ergänzt
Version 1.42   08.12.2005    th@hsbCAD.de
   - Bugfix Höhe der OSB-Platte im Giebel = 2760mm
Version 1.41   25.11.2005    th@hsbCAD.de
   - festes Detail für Giebelschräge ist <Wandcode>S4
Version 1.40   04.11.2005    th@hsbCAD.de
   - Höhe der OSB-Platte im Giebel = 2760mm
Version 1.39   04.11.2005    th@hsbCAD.de
   - Bemassung seitliche Schürze erfolgt bei Holzgiebel auf dem Bemassungslayer
     der Zone 0
Version 1.38   30.06.2005    th@hsbCAD.de
   - neue Optionen Vorgabe 'Bauteile schneiden' und 'Ständer am FP löschen' i für 
     FP 1 & 8 mplementiert
Version 1.37   02.06.2005    th@hsbCAD.de
   - neue Option 'Abstand unten' ermöglicht die Definition eines plattenüberstandes bei
     allen Materialien außer Putz
Version 1.36   15.04.2005    th@hsb-systems.de
   - Bemassung Überstand links und rechts ergänzt
   - Definition der Standardplattenhöhe erfordert das Service Patch 11.2004.11.10
     Bis zur Einführung dieses Patches wird diese Funktion deaktiviert. (Ln 271-273)
Version 1.35   13.04.2005    th@hsb-systems.de
   - Standard-Plattenhöhe OSB = 2736mm
Version 1.34   07.04.2005    th@hsb-systems.de
   - keine OSB Platten bei Giebeltyp '7 - Binderdach'
Version 1.33   10.03.2005    th@hsb-systems.de
   - bugFix
Version 1.32   04.03.2005    th@hsb-systems.de
   - Griffposition beim Einfügen verbessert
   - Layerzuordnung der Aussenschale auf Zone 1
Version 1.31   04.03.2005    th@hsb-systems.de
   - Darstellung der Aussenschale als 3D Körper
Version 1.30   04.03.2005    th@hsb-systems.de
   - neue Option 'mit/ohne Sägelinie an Schwelle'
Version 1.29   03.03.2005    th@hsb-systems.de
   - Parameter für Giebelspitze ergänzt
   - Zone 1 wird bei Oberflächen ungleich Putz gelöscht
Version 1.28   03.03.2005    th@hsb-systems.de
   - Fußpunkt und Sägelinie wird für Giebelspitzen nicht ausgeführt
Version 1.27   23.02.2005    th@hsb-systems.de
   - neue Eigenschaften zur Definition der verschiedenen Außenmaterialien
   - Rückschnitte werden nicht mehr über die Details der Etage definiert,
    sondern können mit dem Detailnamen (ohne Wandcode) direkt angegeben
    werden.
Version 1.26   18.02.2005    th@hsb-systems.de
   - neue Eigenschaft 'Dämmung' zur Textausgabe im Plan
Version 1.25   17.02.2005    th@hsb-systems.de
   - die Entität wird auf dem E-Layer gezeichnet, die
     TSL-Beschreibung wird auf dem J-Layer angezeigt
Version 1.24    17.02.2005    th@hsb-systems.de
   - die Entität wird auf dem J-Layer (Wandinfo) gezeichnet
Version 1.23    01.02.2005    th@hsb-systems.de
   - Eigenschaftsindex korrigiert
Version 1.22    17.12.2004    th@hsb-systems.de
   - Balkondefinition unabhängig von Giebeldefinition
Version 1.21    16.12.2004    th@hsb-systems.de
   - Lage Balkon korrigiert
Version 1.2    19.11.2004    th@hsb-systems.de
   - Höhenversatz ergänzt
   - dynamische Kopplung mit LUX-Giebel_FP1_8, LUX-Giebelbalkon
Version 1.1    12.11.2004    th@hsb-systems.de
   - Optionen ergänzt
Version 1.0    15.10.2004    th@hsb-systems.de
   - erzeugt Giebeldefinitionen





















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 45
#KeyWords 
#BeginContents
U(1,"mm");
setExecutionLoops(2);
// parameters dependent from sTyp
	double dParam0[] = {U(400),U(0),U(0),U(0),U(700),U(0)};// overhang
	double dParam1[] = {U(220),U(0),U(0),U(0),U(220),U(0)};//height
	double dParam2[] = {U(80),U(0),U(0),U(0),U(110),U(0)};
	String sParam0[] = {T("No"),"","","",T("No"),""};
	String sParam1[] = {T("Yes"),"","","",T("No"),""};
	String sTSLSlave[] = {"LUX-Giebel_FP1_8","","","","LUX-Giebel_FP1_8",""};
	String sArNY[] = {T("No"), T("Yes")};

//props

	String sArTyp[] = {"1 - Kehlbalkendach", "3 - Pfettendach mit Kniestock", "4 - KBD oder 6 - Pfettend. o. Kniest.", "7 - Binderdach", "8 - Pfettendach", "0 - Giebelspitze"};
	PropString sTyp(0,sArTyp,T("Type of gable"));

	String sArCoat[] = {T("Putz"), T("Holz waagerecht"), T("Holz senkrecht"), T("Holz diagonal"), T("Boden / Deckel"), T("Keilspund"), T("ohne Armierungsputz"), T("DWD-Platte+Dämmung")};
	PropString sCoat(1,sArCoat,T("Coating"));
	PropDouble dCoatThick(1,U(60),T("Coating Thickness")); 

	String sArColor[] = {T("Armierungsputz"), "S1", "S2", "S3", "S4", "S weiß", "S grün", "S grau", "S blau", "pastellblau", "RAL x", 
		"LD 01 Buche hell","LD 02 Pappel","LD 03 Birke","LD 04 Walnuss","LD 05 Mahagonibraun","LD 06 weiss","LD 07 moosgrün",
		"LD 08 platingrau","LD 09 lichtgrau","LD 10 graphitgrau","LD 11 zinkgelb","LD 12 braunrot", "LD 13 fernblau", "Lärche unbehandelt","keine"};
	int nArColor[] = {255,52,42,30,16,255,82,8,5,150,210,31,32,33,22,21,255,98,253,253,253,52,32,141,32,7};


	//String sArColor[] = {T("Armierungsputz"), "S1", "S2", "S3", "S4", "S weiß", "S grün", "S grau", "S blau", "pastellblau", "RAL x"};
	//int nArColor[] = {255,52,42,30,16,255,82,8,5,150,210};
	PropString sColor(2,sArColor,T("Color"));

	PropString sDetailBottom(3,"",T("Detail") + " " + T("bottom"));
	sDetailBottom.setDescription(T("Sets the detail used at bottom") + " " + T("Detail must be named without element code"));
	PropString sDetailTop(6,"",T("Detail") + " " + T("top") );
	sDetailTop.setDescription(T("Sets the detail used at top")+ " " + T("Detail must be named without element code"));
	PropString sDetailTopLeft(8,"",T("Detail") + " " + T("oben-links") );
	sDetailTopLeft.setDescription(T("Definiert die Details oben links")+ " " + T("Detail must be named without element code"));
	PropString sDetailTopRight(9,"",T("Detail") + " " + T("oben-rechts") );
	sDetailTopRight.setDescription(T("Definiert die Details oben rechts")+ " " + T("Detail must be named without element code"));

	PropDouble dElemOffset(0,U(0),T("Element offset")); 
	PropDouble dEaveLeft(2,U(0),T("Overhang left")); 
	PropDouble dEaveRight(3,U(0),T("Overhang right")); 
	PropDouble dOffsetBot(4,U(60),T("Offset bottom")); 
	
   String sArBalcony[] = {T("keiner"), T("frei auskragend"), T("Balkon über Erker")};
	PropString sBalcony(4,sArBalcony,T("Balcony"),1);

   String sArWithOut[] = {T("without"), T("with")};
	PropString sInsulation(5,sArWithOut,T("Dämmung"),1);

	PropString sGenerateBottomSaw(7,sArWithOut,T("Sawline bottom"));

	PropInt nDistribution(0,19,T("Distribution"));
	nDistribution.setDescription(T("Sets the distribution of the element"));

	PropString sKeepLink(10,sArNY, T("Keep link"),1);
	double dSawOffset = U(50);
	double dSheetHeight_1 = U(2736);

// bOnInsert
	if(_bOnInsert){
		_Element.append(getElement());
	}	


// declare standards
	if (_Element.length() <= 0){
		eraseInstance();
		return;
	}

	Element el = _Element[0];
	if (!el.bIsValid()) return;

	CoordSys cs;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	_Pt0 = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();

// set element offset (temprarly fixed to 200mm
	_Map.setDouble("dElemOffset",dElemOffset);
	_Map.setString("sTyp",sTyp);
	_Map.setString("sCoat",sCoat);
	_Map.setString("sColor",sColor);

// error display
	Display  dpErr(12);

// check attached tsl's
	String sTSLtoCheck[] = {"LUX-Giebeldefinition", "LUX-Giebelbalkon"};
	int nFound[2];
	int nIndexTSL[2];
	TslInst tslList[] = el.tslInstAttached();
	for (int j = 0; j < sTSLtoCheck.length(); j++){
		for (int i = 0; i < tslList.length(); i++) {
			String sTSLName = tslList[i].scriptName();
			sTSLName.makeUpper();
			String sTSLNameToCheck = sTSLtoCheck[j];
			sTSLNameToCheck.makeUpper();
			if (sTSLName == sTSLNameToCheck){
				nIndexTSL[j] = i;
				nFound[j]++;
			}
		}// next j
	}// next i

	if (nFound[0] > 1){
		reportMessage("\n" + el.number() + T("already linked to ") + scriptName());
		eraseInstance();
		return;
	}	



// set construction details
	ElementWallSF elSF = (ElementWallSF) el;
	if (elSF.bIsValid()){
		/*if (sInthermoCutback == sArNY[0])
			elSF.setForceLevelDetail(4);
		else
			elSF.setForceLevelDetail(5); 	
		*/
		if (sDetailBottom != "")
			elSF.setConstrDetailBottom(el.code() + sDetailBottom);
		if (sDetailTop != "")
			elSF.setConstrDetailTop(el.code() + sDetailTop);
		if (sDetailTopLeft != "")
			elSF.setConstrDetailTopLeft(el.code() + sDetailTopLeft);
		//else
		//	elSF.setConstrDetailTopLeft(el.code() + "S4");
		if (sDetailTopRight != "")	
			elSF.setConstrDetailTopRight(el.code() + sDetailTopRight);
		//else
		//	elSF.setConstrDetailTopRight(el.code() + "S4");
	}

//el.setConstrDetailTopRight("");

//		if (sDetLT != "")
//			el.setConstrDetailTopLeft(sCode + sDetLT.left(4)); 
//		if (sDetRT != "")
//			el.setConstrDetailTopRight(sCode + sDetRT.left(4)); 	

// some ints
	int nType;
	for (int i = 0; i < sArTyp.length(); i++)
		if (sArTyp[i] == sTyp)
			nType= i;

	int nColorDP;
	int nColor;
	for (int i = 0; i < sArColor.length(); i++)
		if (sArColor[i] == sColor){
			nColorDP = nArColor[i];
			nColor = i;		
		}
	int nCoat;
	for (int i = 0; i < sArCoat.length(); i++)
		if (sArCoat[i] == sCoat)
			nCoat= i;		

	// collect parameters of selected gable type
	double dAllParam[] = {dParam0[nType], dParam1[nType], dParam2[nType]};
	String sAllParam[] = {sParam0[nType], sParam1[nType]};

	// move on insert
	double dOffsetToFloor = el.dFloorGroupHeight() - _Pt0.Z();
	if (dOffsetToFloor !=dElemOffset ){
		// move
		if (elSF.bIsValid())
			dOffsetToFloor = dElemOffset - dOffsetToFloor;
			elSF.transformBy(-vy * dOffsetToFloor);
			elSF.setWallRoofLine(TRUE);
	}

// set distribution
	// not implemeneted on SP.10 nDistribution

// set max OSB height
	ElemZone ez = el.zone(-1);
	ez.setDVar(5, U(2760));
	el.setZone(-1,ez);
	
// find extreme element length
	Point3d ptOL[] = el.plOutlineWall().vertexPoints(TRUE);
	ptOL = Line(_Pt0,vx).orderPoints(ptOL);
	Point3d ptMid;
	ptMid.setToAverage(ptOL);

	Point3d ptExtr[0];
	if (ptExtr.length() < 0) {
		dpErr.draw(el.number() + ": " + scriptName() + T("out of range"),_Pt0,_XW,_YW,0,0,_kDeviceX);
		return;
	}
	ptExtr.append(ptOL[0]);
	ptExtr.append(ptOL[ptOL.length()-1]);
	ptExtr[0].vis(0);
	ptExtr[ptExtr.length()-1].vis(1);



// declare tsl props
		String sScriptName= sTSLSlave[nType]; // name of the script
		Vector3d vecUcsX = vx;
		Vector3d vecUcsY = vy;
		Vector3d vecUcsZ = vz;
		Beam lstBeams[0];
		Element lstElements[0];
		Point3d lstPoints[0];
	
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
		lstElements.append(el);

// send slaves to dwg
		TslInst tsl;
		if (!_Map.hasInt("createTSL")){
		//send left and right
		if (sScriptName != "" && nType != 5) {
			for (int i = 0; i < 2; i++){
				lstPoints.append(ptExtr[i]);
				lstPropDouble.append(dAllParam[0]);
				lstPropDouble.append(dAllParam[1]);
				lstPropDouble.append(dAllParam[2]);

				lstPropString.append(sAllParam[0]);
				lstPropString.append(sAllParam[1]);

				tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstElements,lstPoints,
					lstPropInt, lstPropDouble,lstPropString ); // create new instance
				// store tsl in map
				_Map.setEntity("FP" + i, tsl);
				lstPoints.setLength(0);
			}
			//reset arguments
			lstPoints.setLength(0);
		} // end if sScriptName


		_Map.setInt("createTSL", FALSE);

	}//end bOnInsert send slaves to dwg


	if ((_bOnInsert  || _bOnElementConstructed) && nType!=5) {
		
		//send sawlines for type Putz on insert and on construction time, but not for giebelspitze
		if (sCoat == sArCoat[0] && sGenerateBottomSaw == sArWithOut[1]) {
			sScriptName = "LUX-Sägelinie";
			lstPropDouble.setLength(0);
			lstPoints.setLength(0);		
			lstPropString.setLength(0);
			
			lstPropInt.append(1);// Zone 1
			// no balcony
			if (sBalcony == sArBalcony[0]){
				lstPoints.append(ptExtr[0] + vx * dAllParam[0] + vy * dSawOffset );
				lstPoints.append(ptExtr[1] - vx * dAllParam[0] + vy * dSawOffset );
			tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstElements,lstPoints,
				lstPropInt, lstPropDouble,lstPropString ); // create new instance
			}
		}//end if sCoat
	}
	

// relocate tsl's based on map entry
	if (sKeepLink == sArNY[1]){
		// FP Details
		for (int i = 0; i < 2; i++){
			if (_Map.hasEntity("FP" + i)){
				Entity ent;
				ent = _Map.getEntity("FP" + i);
				tsl = (TslInst)ent;
				tsl.setPtOrg(ptExtr[i]);
			}
		}
	}	


// assigning
	assignToElementGroup(el,TRUE,0,'E');

// draw coating in plan view
	// check grips
	if (_PtG.length() <= 0){
		_PtG.append(ptExtr[0]);
		_PtG.append(ptExtr[ptExtr.length()-1]);
	}
	// relocate grips
		_PtG[0] = _PtG[0]  - vz * vz.dotProduct(_PtG[0] - _Pt0)- vy * vy.dotProduct(_PtG[0] - _Pt0);
		_PtG[1] = _PtG[1]  - vz * vz.dotProduct(_PtG[1] - _Pt0)- vy * vy.dotProduct(_PtG[0] - _Pt0);
		// on dvb insert
		if (!_Map.hasInt("bOnVBInsert")){
			_PtG[0] = ptExtr[0] - vx * dEaveLeft;
			_PtG[1] = ptExtr[ptExtr.length()-1] + vx * dEaveRight;
			_Map.setInt("bOnVBInsert",FALSE);

			// set sheeting height for zone -1
			//ElemZone ez = el.zone(-1);
			//ez.setDVar(5,dSheetHeight_1); // set double value by index
			//el.setZone(-1,ez);
		}
		if(_kNameLastChangedProp == T("Overhang left"))
			_PtG[0] = ptExtr[0] - vx * dEaveLeft;
		if(_kNameLastChangedProp == T("Overhang right"))
			_PtG[1] = ptExtr[ptExtr.length()-1] + vx * dEaveRight;
		if(_kNameLastChangedProp == "_PtG" + 0)
			dEaveLeft.set(vx.dotProduct(ptExtr[0]-_PtG[0]));
		if(_kNameLastChangedProp == "_PtG" + 1)
			dEaveRight.set(vx.dotProduct(_PtG[1] - ptExtr[ptExtr.length()-1]));


	// verteces of sheeting representation
		Point3d ptSheet[0];
		ptSheet.append(_PtG[0]);
		ptSheet.append(_PtG[0] + vz * dCoatThick);
		ptSheet.append(_PtG[1]+ vz * dCoatThick);
		ptSheet.append(_PtG[1]);


	//Display PLAN
	Display dpPlan(nColorDP);
	dpPlan.addViewDirection(vy);
	PLine plCoat(vy);

	// set dimpoints for tslDimensioning
		int nNumExtraDim;
		for (int i = 0; i < ptSheet.length(); i++){
			plCoat.addVertex(ptSheet[i]);
			if (dEaveLeft > 0 || dEaveRight > 0){// add dim if one overhang is >0
				_Map.setPoint3d("ptExtraDim" + i,ptSheet[i]);
				nNumExtraDim++;
			}
		}
		if (dEaveLeft > 0 || dEaveRight > 0){// add dim if one overhang is >0
			for (int i = 0; i < ptOL.length(); i++){
				_Map.setPoint3d("ptExtraDim" + (i + ptSheet.length()),ptOL[i]);
				nNumExtraDim;
			}
		}

	
	plCoat.close();
	dpPlan.draw(plCoat);
	//end of display PLAN

// on debug
	//if (_bOnDebug){
		Display dpD(5);
		dpD.elemZone(el,0,'Z');
		dpD.textHeight(U(40));
		dpD.draw(scriptName(), (ptExtr[0] + ptExtr[1])/2, _XW, _YW,1,1,_kDeviceX);
	//}


// no sheets in zone -1 for type Binder
	if (sTyp == sArTyp[3]){
		Sheet sh[] = el.sheet(-1);
		for (int s = 0; s < sh.length(); s++)
			sh[s].dbErase();
	}

// no sheets in zone 1 for non putz coatings
	if (nCoat != 0){
		//el.setAreaNoSheet(1,el.plEnvelope(el.zone(1).ptOrg()));
		Sheet sh[] = el.sheet(1);
		for (int s = 0; s < sh.length(); s++)
			sh[s].dbErase();

	// find top extremes of shape
	PLine plEnvl = el.plEnvelope(_Pt0);
	Point3d ptEnvl[] = plEnvl.vertexPoints(TRUE);
	Point3d ptTopExtreme[0];
	ptEnvl = Line(_Pt0,vx).orderPoints(ptEnvl);
	ptTopExtreme.append(ptEnvl[0]);
	for (int i = 0; i<2; i++){
		for (int e = 0; e<ptEnvl.length(); e++){
			if (ptTopExtreme[i].Z() < ptEnvl[e].Z() && ptTopExtreme[i].X() == ptEnvl[e].X() && ptTopExtreme[i].Y() == ptEnvl[e].Y())
				ptTopExtreme[i] = ptEnvl[e];
		}//next e
		ptTopExtreme.append(ptEnvl[ptEnvl.length()-1]);
	}//next i

	//set dimpoints for tslDimensioning
	_Map.setPoint3d("ptExtraDim" + nNumExtraDim,ptTopExtreme[0]);
	nNumExtraDim++;
	_Map.setPoint3d("ptExtraDim" + nNumExtraDim,ptTopExtreme[1]);
	nNumExtraDim++;
	

	// get vectors at extremes
	Vector3d vExtr[0];
	Point3d ptTmp;
	ptTmp = ptTopExtreme[0] + vx + vy;
	for (int i = 0; i<2; i++){
		ptTmp = plEnvl.closestPointTo(ptTmp);
		vExtr.append(Vector3d(ptTopExtreme[i])- ptTmp);
		vExtr[0].normalize();
		vExtr[i].vis(ptTopExtreme[i],i);
		ptTmp = ptTopExtreme[1] - vx + vy;
	}

	// get extension poly at eaves
		//Left
		Point3d ptExtL[0];
		Plane pnL(ptTopExtreme[0],-vx);
		ptExtL.append(ptTopExtreme[0]);
		ptExtL.append(Line(ptTopExtreme[0], vExtr[0]).intersect(pnL,dEaveLeft));
		ptExtL.append(Line(_Pt0, -vx).intersect(pnL,dEaveLeft));
		ptExtL.append(Line(_Pt0, -vx).intersect(pnL,0));
		PLine plExtL(vz);
		for (int i = 0; i < ptExtL.length(); i++)
			plExtL.addVertex(ptExtL[i]);
		plExtL.close();
		PlaneProfile ppExtL(plExtL);

	//Right
		Point3d ptExtR[0];
		Plane pnR(ptTopExtreme[1],vx);
		ptExtR.append(ptTopExtreme[1]);
		ptExtR.append(Line(ptTopExtreme[1], vExtr[1]).intersect(pnR,dEaveRight));
		ptExtR.append(Line(_Pt0, vx).intersect(pnR,dEaveRight));
		ptExtR.append(Line(_Pt0, vx).intersect(pnR,0));
		PLine plExtR(vz);
		for (int i = 0; i < ptExtR.length(); i++)
			plExtR.addVertex(ptExtR[i]);
		plExtR.close();
		PlaneProfile ppExtR(plExtR);

	// Declare Display in Model
	Display dpModel(nColorDP);
	dpModel.elemZone(el,1,'Z');

	//get balcony shape and make a SolidSubtract out of it
	Map mapBalcony;
	mapBalcony = tslList[nIndexTSL[1]].map();
	SolidSubtract sosu;
	if (mapBalcony.hasPLine("plBalcony")){
		Body bdBalcony;
		PLine plBalcony;
		plBalcony = mapBalcony.getPLine("plBalcony");
		bdBalcony = Body(plBalcony, vy * tslList[nIndexTSL[1]].propDouble(2),1);
		sosu = SolidSubtract(bdBalcony);
	}
	
	//declare 60mm bottom extension PP
	PLine plBot(vz);
	plBot.addVertex(_PtG[0]);
	plBot.addVertex(_PtG[1]);
	plBot.addVertex(_PtG[1] - vy * dOffsetBot);
	plBot.addVertex(_PtG[0] - vy * dOffsetBot);
	plBot.close();
	PlaneProfile ppBot(plBot);
	

	//get 3d shape of coating
		PlaneProfile ppCoat(plEnvl);
		Opening op[] = el.opening();
		int nPPUnite;
		nPPUnite = ppCoat.unionWith(ppExtL);
		nPPUnite = ppCoat.unionWith(ppExtR);
		nPPUnite = ppCoat.unionWith(ppBot);

 		for (int o = 0; o < op.length(); o++)
  			nPPUnite = ppCoat.subtractProfile(PlaneProfile(op[o].plShape(_Pt0)));

		PLine plAllRings[] = ppCoat.allRings();
		int nRingIsOp[] = ppCoat.ringIsOpening();
 		for (int p = 0; p < ppCoat.numRings(); p++){
			if (!nRingIsOp[p]){
				Body bd(plAllRings[0], vz * dCoatThick,1);
				// if solidsubtract is of valid size
				if (sosu.cuttingBody().volume()> U(100))
					bd.addTool(sosu);
				dpModel.draw(bd);
			}
		}
	}// end if (nCoat != 0){

// Declare element display and draw eave dimensioning
	Display dpElem(-1);
	dpElem.elemZone(el,0,'D');
	if (_PtG.length() < 3){
		_PtG.append(_PtG[0] - vy * U(200));
		_PtG.append(_PtG[1] - vy * U(200));
	}		
		
	if (dEaveLeft > 0){
		DimLine dlL(_PtG[2], vx, vy);
		Dim dimL(dlL, _PtG[0], _PtG[0] + vx * dEaveLeft);
		dpElem.draw(dimL);
	}

	if (dEaveRight > 0){	
		DimLine dlR(_PtG[2], vx, vy);
		Dim dimR(dlR, _PtG[1], _PtG[1] - vx * dEaveRight);
		dpElem.draw(dimR);	
	}
	
 /*on debug
	if (_bOnDebug){
		//Display dpDebug(-1);
		Display dpDebug(32);
		Beam bmDebug[0];
		bmDebug = el.beam();
		//dpDebug.draw(scriptName(), _Pt0, _XW, _YW,1,1,_kDeviceX);
		for (int i = 0; i < bmDebug.length(); i++)
			dpDebug.draw(bmDebug[i].realBody());

		Sheet shDebug[0];
		shDebug = el.sheet(1);
		dpDebug.color(40);
		for (int i = 0; i < shDebug.length(); i++)
			dpDebug.draw(shDebug[i].realBody());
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
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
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
K!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`#_V0%`
`





















#End
