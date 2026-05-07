#Version 8
#BeginDescription
TSL-Master: benötigt die TSLs BF-Ausfräsung Füllholz, BF-Wandauflager-Bohrung und
BF-HoffmannSchwalbe, BF Hoffmann II in der Zeichnung
/// Version 3.0  14.05.2010   th@hsbCAD.de
///    - Hoffmann III wird nun für Option D verwendet
///    - Parameter für Hoffmann III ergänzt, Parameter für Hoffmann II entfernt
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 3
#MinorVersion 0
#KeyWords 
#BeginContents

/// History
/// Version 3.0  14.05.2010   th@hsbCAD.de
///    - Hoffmann III wird nun für Option D verwendet
///    - Parameter für Hoffmann III ergänzt, Parameter für Hoffmann II entfernt
/// Version 2.9  19.02.2007   th@hsbCAD.de
///    - Bauteile werden beim erneuten Berechnen nicht doppelt erzeugt
/// Version 2.8  31.07.2006   th@hsbCAD.de
///    - die optionale Auswahl von 'Balken mit freier Verbindung' steht nun auch beim
///      Einfügen des TSL's zur Verfügung
/// Version 2.7  25.07.2006   th@hsbCAD.de
///    - neue Kontextbefehle: 
///       (1) Balken mit freier Verbindung wählen
///       (2) Balken mit freier Verbindung entfernen
///    - Kontextbefehl (1) erlaubt die Auswahl von Bauteilen, welche nicht die
///      optional eingestellte Wandauflager-Bohrung bei der Berechnung des
///      Elementes erhalten, sondern die vom Benutzer frei eingefügte Bearbeitung
///      beibehalten
///    - Kontextbefehl (2) ermöglicht es bereits gewählte Bauteile durch (1) wieder
///      zu entfernen.
///    - gewählte Bauteile werden mit einem Kreuz in der Farbe 18 visualisiert. 
///     Diese Farbe sollte in der Plotstifttabelle als nicht zu plottende Farbe festgelegt werden
/// 
/// 
/// Version 2.6  09.05.2006   th@hsbCAD.de
///    - Vorgabe HoffmannSchwalbeII Konus = 0
/// Version 2.6  21.04.2006   th@hsbCAD.de
///    - neue Eigenschaft 'Einfügeversatz' verschiebt die Lage der Bauteile relativ
///      zur Y-Achse des Elementes um den angegebenen Wert
///    - 'Gummiband' bei der Punkteauswahl ergänzt
///    - neuer Verbindungstype 'BF-Hoffmann II & Bohrung' ergänzt
/// Version 2.5  29.03.2006   th@hsbCAD.de
///    - neuer Verbindungstype 'BF-Hoffmann II' ergänzt
/// Version 2.4  31.01.2006   th@hsbCAD.de
///    - Seite des HoffmannVerbinders korrigiert
/// Version 2.3  13.01.2006   th@hsbCAD.de
///    - Breite auf 8.7mm geändert
/// Version 2.2  12.10.2005   th@hsbCAD.de
///    - neue Optionen für eine Verlängerung des Balkens um eine horizontale
///      Ausblattung von der Oberkante des Bauteils (nur Wandauflager-Bohrung)
/// Version 2.1   11.10.2005 th@hsbCAD.de
///    - unterstützt nun auch die kombinierte Bearbeitung Bohrung / HoffmannSchwalbe
/// Version 2.0   11.10.2005 th@hsbCAD.de
///    - wahlweise mit Hoffmann-Schwalbenverbinder
/// Version 1.9   06.09.2005 th@hsbCAD.de
///    - neue Option 'Extra Werkzeugbreite' verbreitert die Ausfräsung entgegen der Elementrichtung
/// Version 1.8   02.08.2005 th@hsbCAD.de
///    - neue Option 'Modus' steuert die Art der Einfräsung
///      für den Typ 2 ist für die Fräsbreite das negative Ausblattungsmaß anzugeben, z.B.
///      50er Balken, 30er Zapfen = -20mm
///    - neue Option 'Fuge' steuert das Fugenmaß am Zapfen/Ausblattungsgrund
/// Version 1.7   07.03.2005   th@hsb-systems.de
///    - Bauteilberechnung auch beim Einfügen in die Zeichnung
/// Version 1.6   01.03.2005   th@hsb-systems.de
///    - Hinweis bei Konstruktionserstellung unterdrückt
///    - Neuerstellung nur beim Einfügen und bei der
///      Konstruktionsberechnug
/// Version 1.5   01.02.2005   th@hsb-systems.de
///    - Füllhölzer werden nicht mehr doppelt erzeugt
/// Version 1.4   20.01.2005   th@hsb-systems.de
///    - Ausrichtung der Ausfräsungen korrigiert
/// Version 1.3   12.01.2005   th@hsb-systems.de
///    - TSL verbleibt in der Zeichnung
///    - bei Neuberchnung des Elements werden auch die
///      Füllhölzer und deren Verbindungen neu berechnet
///    - Visualisierung des TSL's durch einen sehr kleinen
///      Kreis am Einfügepunkt
/// Version 1.2   11.01.2005   th@hsb-systems.de
///    - die Anzahl der Bohrungen des Satteliten BF-Wandauflager-Bohrung
///      wird nicht mehr abhängig von der Balkenbreite gesteuert, sondern
///     kann vom Benutzer definiert werden
/// Version 1.1   11.01.2005   th@hsb-systems.de
///    - Es werden nur Stäbe berücksichtigt, welche im Schnittbereich
///      der Einfügepunkte liegen
///    - die Füllhölzer werden dem Element zugeordnet
/// Version 1.0   23.12.2004   th@hsb-systems.de
///    - fügt Füllhölzer zwischen allen senkrechten Stäben des Elements, sowie
///      optional gewählten Stäben ein
///    - erzeugt optionale Verbindungen
/// 


U(1,"mm");

// props
	String sArNY[] = {T("No"), T("Yes")};
	String sArAlign[] = {T("Y-Direction"), T("Middle"), T("negative") + " " + T("Y-Direction")};
	PropString sAlign(0,sArAlign, T("Alignment"));

	PropDouble dWidth(1,U(50), T("Width"));
	PropDouble dHeight(2,U(190), T("Height"));
	PropString sMat(1,T("NH"), T("Material"));
	PropString sGrade(2,"", T("Grade"));

	String sArCon[] = {"Wandauflager & Bohrung", "BF-Ausfräsung Füllholz    (A)", "BF-Wandauflager-Bohrung    (B)", 
						    "BF-HoffmannSchwalbe & Bohrung", "BF-HoffmannSchwalbe   (C)", "BF-Hoffmann III   (D)", "BF-Hoffmann III & Bohrung"};
	PropString sCon(3,sArCon, T("Connections"));

	//BF-Ausfräsung Füllholz
	PropDouble dMillSide(3, U(4), T("Depth Mill at Side") + " (A)");
	PropDouble dMillWidth(4, U(100),  "         " + T("Extra Width of Side Mill") + " (A)");
	PropDouble dExtraToolWidth(10, U(0),  "         " + T("Extra Tool Width of Side Mill") + " (A)");
	PropDouble dGap(9, U(0),  "         " + T("Gap") + " (A)");
	String sArMode[] = {T("Type") + " 1", T("Type") + " 2"};
	PropString sMode(4, sArMode, "         " + T("Mode") + " (A)");
	

	//BF-Wandauflager-Bohrung
	PropDouble dLaenge(5,U(50),T("Absatz Länge")+ " (B)");
	PropDouble dTiefe(6,U(30),"         " + T("Absatz Tiefe")+ " (B)");
	PropDouble dOffset(8,U(0),"         " + T("Offset") + " " + T("Absatz Tiefe")+ " (B)");
	//ohrwaschel props
	PropDouble dLengthEdge(14,U(5),"         " + "Länge Abstandsfräsung"+ " (B)");
	PropDouble dDepthEdge(15,U(80),"         " + "Tiefe Abstandsfräsung"+ " (B)");	
	
	PropDouble dDepth(7,U(80),"         " + T("Depth of elementdrill")+ " (B)");
	PropInt nZoneIndex(0,1,"         " + T("Zone of elementdrill")+ " (B)");
	PropInt nToolingIndex(1,1,"         " + T("Toolingindex")+ " (B)");
	int nArNumDrill[] = {1,2};
	PropInt nNumDrill(2,1,"         " + T("Number of Drills"));

	//BF-HoffmannSchwalbe
	//PropDouble dXWidth(11, U(8.7),T("Width Hoffmann")+ " (C)");//dDoveW(0, U(8),T("Dovetail Width
	double dXWidth = U(8.7);
	PropDouble dXOff(12, U(0),"         " + T("Offset from Center")+ " (C, D)");;//dXOff(4, U(0),T("Offset from Center"));
	PropDouble dOffBottom(13, U(20),"         " + T("Offset from Bottom")+ " (C, D)");//dOffBottom(3, U(20),T("Offset from Bottom"));
	PropDouble dZDepth(16, U(14),"         " + T("Depth Hoffmann")+ " (C, D)");//1 dDoveD "Dovetail Depth"
 //dDoveA(2, U(2),T("Dovetail Angle"));
	PropDouble dOffsetBetween(17, U(25), "         " + T("Offset Between")+ " (D)");
	String sPropD4 = "         " +  T("|Contact Face sanded|") + " (D)" ;
	PropDouble dSanding(11, U(0), sPropD4 );
		
	PropString prToolIn0 (5, sArNY, "         " + T("Add tool to first beam")+ " (D)", 0);
	
	PropInt iQuantity (3, 2, "         " + T("Quantity of Doves")+ " (D)");

	PropDouble dMinDist(0,U(130), T("min. Distance"));
	PropDouble dInsertOffset(18,U(0), "Einfügeversatz");
	setExecutionLoops(1);
// bOnInsert
	if(_bOnInsert){
		showDialog();

		int bFound;
		PrEntity ssE("\n" + T("Select an element") ,Element());
		while(!bFound){
			if (ssE.go()) { // let the prompt class do its job, only one run
			    Entity ents[0]; // the PrEntity will return a list of entities, and not elements
			    // copy the list of selected entities to a local array: for performance and readability
			    ents = ssE.set(); 
			    // turn the selected set into an array of elements
			    for (int i=0; i<ents.length(); i++) {
					if (ents[i].typeDxfName() == "HSBCADDBELEMENT"){
				Element el = (Element)ents[i]; // cast the entity to a element    
				_Element.append(el);
						bFound = TRUE;
			      }
				}
			}
		}

		_Pt0 = getPoint(T("select insertion point"));
		while (1) {
			PrPoint ssP("\n" + T("Next point") + " " + T("(Defines Direction)"),_Pt0); 
			if (ssP.go()==_kOk) // do the actual query
				_PtG.append(ssP.value()); // retrieve the selected point
			break;	
		}


	  PrEntity ssB(T("select additional beams (optional for non-perpendicular beams)"), Beam());
	  if (ssB.go()) {
	    Beam ssBeams[] = ssB.beamSet();
	    _Beam.append(ssBeams);
	  }

	  PrEntity ssX(T("Balken mit freier Verbindung wählen") + " " + T("(optional)"), Beam());
	  if (ssX.go()) {
	    Beam ssBeams[] = ssX.beamSet();
		for (int i = 0; i < ssBeams.length(); i++)
			_Map.setEntity("bmExclude"+i, ssBeams[i]);
	  }	

		if (_PtG.length() < 1)
		{
			eraseInstance();
			return;				
		}
		_Pt0.transformBy(_Element[0].vecY() * dInsertOffset);
		_PtG[0].transformBy(_Element[0].vecY() * dInsertOffset);
	}	


// declare standards
	if (_Element.length() < 1)
	{
		eraseInstance();
		return;
	}

	Element el = _Element[0];
	if (!el.bIsValid()) return;

	CoordSys cs;
	Point3d p0;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	p0 = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();

// add triggers
	String sTrigger[0];
	sTrigger.append(T("Balken mit freier Verbindung wählen"));
	sTrigger.append(T("Balken mit freier Verbindung entfernen"));
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);

// exclude beams
	Beam bmExclude[0];
	for (int i = 0; i < _Map.length(); i++)	
		if (_Map.hasEntity("bmExclude"+i))
		{
			Entity ent = _Map.getEntity("bmExclude"+i); 	
			bmExclude.append((Beam)ent);
		}
			
// check trigger
	if (_bOnRecalc && _kExecuteKey==sTrigger[0]) 
	{
		PrEntity ssE(T("Select a set of beams"), Beam());
  		if (ssE.go()) 
		{
    		Beam ssBeams[] = ssE.beamSet();
			for (int i = 0; i < ssBeams.length(); i++)
				// add beam if notin array
				if (bmExclude.find(ssBeams[i]) < 0)
				{
					// add to map and to array
					_Map.setEntity("bmExclude"+bmExclude.length(), ssBeams[i]);
					bmExclude.append(ssBeams[i]);	
				}
		}// 	endif go
	}
	else if (_bOnRecalc && _kExecuteKey==sTrigger[1]) 
	{
		PrEntity ssE(T("Select a set of beams"), Beam());
  		if (ssE.go()) 
		{
    		Beam ssBeams[] = ssE.beamSet();
			for (int i = 0; i < ssBeams.length(); i++)
			{
				// add beam if notin array
				//reportNotice("\nfounbd beams " + ssBeams.length());
				int n = bmExclude.find(ssBeams[i]);
				if (n > -1)
				{
					//reportNotice("\nremoiving " + n);
					bmExclude.removeAt(n);
					// remove from map and array
					for (int m = 0; m < _Map.length(); m++)	
						if (_Map.hasEntity("bmExclude"+m))
						{
							Entity ent = _Map.getEntity("bmExclude"+m); 	
							n = ssBeams.find((Beam)ent);
							if(n>-1){
								_Map.removeAt("bmExclude"+m,FALSE);
								//reportNotice("\nremoiving bmExclude" + m);
							}
						}
						
				}
			}//next i
		}// 	endif go
	}	
// display excludebeams
		


// some ints
	int nAlign;
	if (sAlign == sArAlign[0])
		nAlign = 1;
	else if (sAlign == sArAlign[2])
		nAlign = -1;
	
	int nCon = sArCon.find(sCon);;

// bring points to one plane
	_Pt0 = _Pt0 - vz * vz.dotProduct(_Pt0 - p0);
	_PtG[0] = _PtG[0] - vz * vz.dotProduct(_PtG[0] -p0);

// on recalc
	if (_bOnElementConstructed)
		_Map.setInt("bHasConstruction",FALSE);

// Direction Vector of blockings
	Vector3d vxDir, vyDir, vzDir;
	vxDir = _PtG[0] - _Pt0;
	vxDir.normalize();
	vyDir = vxDir.crossProduct(nAlign * vz);
	vzDir = vxDir.crossProduct(vyDir);
	vxDir.vis(_Pt0,2);
	vyDir.vis(_Pt0,2);
	vzDir.vis(_Pt0,2);


// declare beams to fill with blockings
	Beam bmAll[0];
	bmAll = el.beam();
	bmAll = vx.filterBeamsPerpendicularSort(bmAll);

	Beam bm[0];
	int bBmOfEl[0];
	for (int i = 0; i < _Beam.length(); i++){
		bm.append(_Beam[i]);
		bBmOfEl.append(FALSE);
		for (int j = 0; j < bmAll.length(); j++)
			if 	(bmAll[j] == bm[i])
				bBmOfEl[i] = TRUE;
	}


	

	Body bdX(_Pt0, vxDir, vyDir, vzDir, U(20000), U(20), U(1000),0,0,0);
	//bdX.vis(2);
	for (int j = 0; j < bmAll.length(); j++){
		// check if beam intersects at insertion
		if (bmAll[j].envelopeBody().hasIntersection(bdX)){
			bm.append(bmAll[j]);
			bBmOfEl.append(TRUE);
		}
	}

// define insertion plane and collectintersection points
	Plane pn0(_Pt0, vyDir);
	Point3d pX[0];
	for (int i = 0; i < bm.length(); i++) {
		bm[i].ptCen().vis(2);
		// avoid trouble with not valid beams
		if (!bm[i].vecX().isParallelTo(vxDir)){
			pX.append(Line(bm[i].ptCen(),bm[i].vecX()).intersect(pn0,0));
		}
	}

// transform to 0-Plane
	for (int i = 0; i < pX.length(); i++){ 
		pX[i].transformBy(-vz * vz.dotProduct(pX[i] - p0));
	}

// now sort them
	Beam bmTmp;
	Point3d pTmp;
	int bTmp;
	for (int i=0; i<bm.length(); i++) {
		for (int j=0; j<bm.length()-1; j++) {
			double dDist0 = vx.dotProduct(_Pt0 - pX[j]);
			double dDist1 = vx.dotProduct(_Pt0 - pX[j+1]);
			if (dDist0  < dDist1 ) {
				bmTmp = bm[j+1];
				pTmp=pX[j+1];
				bTmp= bBmOfEl[j+1];
				bm[j+1] = bm[j];
				pX[j+1]=pX[j];
				bBmOfEl[j+1] = bBmOfEl[j];
				bm[j] = bmTmp;
				pX[j]=pTmp;
				bBmOfEl[j]= bTmp;
			}
  	 	}
	}

// exclude beams which are to narrow
	Beam bmX[0];

	// set TSL Props
	Vector3d vecUcsX = vx;
	Vector3d vecUcsY = -vy;
	Beam lstBeams[0];
	Element lstElements[0];
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];

	lstElements.append(el);

	int bHasConstruction;
	if (_Map.hasInt("bHasConstruction"))
		bHasConstruction = _Map.getInt("bHasConstruction");

if ((_bOnElementConstructed || _bOnInsert) && !bHasConstruction) {
	//reportNotice("\nconstruct now element " + el.number() + "...loop" + _kExecutionLoopCount);
	for (int i = 0; i < bm.length()-1; i++){
		double dDist = vx.dotProduct(pX[i+1] - pX[i]) - 0.5 * (bm[i].dD(vx) + bm[i+1].dD(vx));
		if (dDist > dMinDist && dMinDist > 0){
			Beam bm0;

			// generate Beams
			String sWidth, sHeight;
			sWidth.formatUnit(dWidth/U(10),2,0);
			sHeight.formatUnit(dHeight/U(10),2,0);
			bm0.dbCreate((pX[i] + pX[i+1])/2, vxDir, vyDir, vzDir, dMinDist, dWidth, dHeight, 0, nAlign, -1);
			bm0.setMaterial(sMat);
			bm0.setGrade(sGrade);
			bm0.setName(sMat + " " + sWidth + "/" + sHeight);
			bm0.setColor(32);
			bm0.stretchDynamicTo(bm[i]);
			bm0.stretchDynamicTo(bm[i+1]);
			bm0.assignToElementGroup(el,TRUE,0,'Z');	
			bmX.append(bm0);
			

  			TslInst tsl;
			lstBeams.setLength(0);				
			lstPropDouble.setLength(0);
			lstPropInt.setLength(0);
			lstPoints.setLength(0);

			
			
			
			// create BF-Wandauflager-Bohrung
			if ((nCon == 0 || nCon == 2 || nCon == 3 || nCon == 6) ){
				vecUcsY = -vy;
				lstBeams.append(bm[i]);
				// check if beam is in excludelist
				int nExludeIndex = bmExclude.find(lstBeams[0]);
				lstBeams.append(bm0);
				lstPropDouble.append(dLaenge);
				lstPropDouble.append(dTiefe);
				lstPropDouble.append(dDepth);
				lstPropDouble.append(dOffset);
				lstPropDouble.append(dLengthEdge);
				lstPropDouble.append(dDepthEdge);								
				lstPropInt.append(nZoneIndex);
				lstPropInt.append(nToolingIndex);
				lstPropInt.append(nNumDrill);
				
				if (bBmOfEl[i] == TRUE && nExludeIndex  < 0)
					tsl.dbCreate("BF-Wandauflager-Bohrung", vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, 
		      			lstPropInt, lstPropDouble, lstPropString ); // create new instance	
		
				lstBeams[0] = bm[i+1];
				nExludeIndex = bmExclude.find(lstBeams[0]);
				if (bBmOfEl[i+1] == TRUE && nExludeIndex  < 0)
					tsl.dbCreate("BF-Wandauflager-Bohrung", vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, 
		      			lstPropInt, lstPropDouble, lstPropString ); // create new instance	
			}

			lstBeams.setLength(0);				
			lstPropDouble.setLength(0);
			lstPropInt.setLength(0);

			// create BF-Ausfräsung Füllholz
			if (nCon == 0 || nCon == 1){
				vecUcsY = -vy;
				lstBeams.append(bm0);
				lstBeams.append(bm[i]);
				lstPoints.append((pX[i] - vyDir * U(200)));
				lstPropDouble.append(dMillSide);
				lstPropDouble.append(dMillWidth);
				lstPropDouble.append(dGap);
				lstPropDouble.append(dExtraToolWidth);
				lstPropString.append(sMode);
								
				tsl.dbCreate("BF-Ausfräsung Füllholz", vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, 
		      		lstPropInt, lstPropDouble, lstPropString ); // create new instance	
				lstBeams[1] = bm[i+1];
				lstPoints[0] = pX[i+1] - vyDir * U(200);
				tsl.dbCreate("BF-Ausfräsung Füllholz", vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, 
		      		lstPropInt, lstPropDouble, lstPropString ); // create new instance	
			}
			
			lstBeams.setLength(0);				
			lstPropDouble.setLength(0);
			lstPropInt.setLength(0);
						
			// create BF-HoffmannSchwalbe
			if (nCon == 3 || nCon == 4 ){
				vecUcsY = vy;
				lstBeams.append(bm0);
				lstBeams.append(bm[i]);
				lstPoints.append((pX[i] - vyDir * U(200)));
				lstPropDouble.append(dXWidth);
				lstPropDouble.append(dXOff);
				lstPropDouble.append(dOffBottom);
				lstPropDouble.append(dZDepth);
								
				tsl.dbCreate("BF-HoffmannSchwalbe", vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, 
		      		lstPropInt, lstPropDouble, lstPropString ); // create new instance	
				lstBeams[1] = bm[i+1];
				lstPoints[0] = pX[i+1] - vyDir * U(200);
				tsl.dbCreate("BF-HoffmannSchwalbe", vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, 
		      		lstPropInt, lstPropDouble, lstPropString ); // create new instance	
			}	
			
			lstBeams.setLength(0);				
			lstPropDouble.setLength(0);
			lstPropString.setLength(0);
			lstPropInt.setLength(0);
								
			// create BF-Hoffmann III
			if (nCon == 5 || nCon == 6){
				vecUcsY = vx;
				vecUcsY = vy;
				lstBeams.append(bm0);
				lstBeams.append(bm[i]);
				
				lstPropString.append( T("|T-Connection|"));
				lstPropString.append(prToolIn0);
				
//				lstPropDouble.append(dXWidth);
				lstPropDouble.append(dZDepth)	;			
//				lstPropDouble.append(0);
				lstPropDouble.append(dOffBottom);					
				lstPropDouble.append(dXOff);
				lstPropDouble.append(dOffsetBetween);
				lstPropDouble.append(dSanding);
								
				lstPropInt.append(iQuantity);				
								
				lstPoints.append((pX[i] - vyDir * U(200)));

								
				tsl.dbCreate("BF-Hoffmann III", vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, 
		      		lstPropInt, lstPropDouble, lstPropString ); // create new instance	
				lstBeams[1] = bm[i+1];
				lstPoints[0] = pX[i+1] - vyDir * U(200);
				tsl.dbCreate("BF-Hoffmann III", vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, 
		      		lstPropInt, lstPropDouble, lstPropString ); // create new instance	
			}
		}
	}
	_Map.setInt("bHasConstruction",TRUE);
}

	for (int i = 0; i < bm.length(); i++){ 
		if (bmExclude.find(bm[i])>-1)
		{
			Display dpExcl(18);
			double dCrossSize = U(4);
			PLine plExcl(pX[i] - (vxDir + vyDir) * dCrossSize ,pX[i] + (vxDir + vyDir) * dCrossSize );
			dpExcl.draw(plExcl);
			plExcl = PLine(pX[i] - (vxDir - vyDir) * dCrossSize ,pX[i] + (vxDir - vyDir) * dCrossSize );	
			dpExcl.draw(plExcl);
		}
		pX[i].vis(i);
	}

//display master
	Display dpC(2);
	dpC.textHeight(U(0.1));
	PLine plCirc(vz);
	plCirc.createCircle(_Pt0,vz, U(1));
	dpC.draw(plCirc);
	dpC.draw(scriptName(), _Pt0, _XW, _YW, 0,0,_kDeviceX);
	dpC.draw(el.number(), _Pt0, _XW, _YW, 0,-3,_kDeviceX);	
	
//kill  me
	//eraseInstance();

/* on debug
	if (_bOnDebug){
		//Display dpDebug(-1);
		Display dpDebug(32);
		//dpDebug.draw(scriptName(), _Pt0, _XW, _YW,1,1,_kDeviceX);
		for (int i = 0; i < bm.length(); i++)
			dpDebug.draw(bm[i].realBody());

		dpDebug.color(1);
		for (int i = 0; i < bmX.length(); i++)
			dpDebug.draw(bmX[i].realBody());

		Sheet shDebug[0];
		shDebug = el.sheet(1);
		dpDebug.color(40);
		for (int i = 0; i < shDebug.length(); i++)
			dpDebug.draw(shDebug[i].realBody());
	}
*/






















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
1!>!BI3OJRQE4`R3J*I$L_]D=
`





















#End
