#Version 7
#BeginDescription
Version 1.2   20.04.2005   th@hsbCAD.de
    - Visualisierung durch Bodies





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	PropDouble dOffsetRidge(0,U(1000),T("Offset Ridge"));
	
// on insert (wird nur ausgeführt wenn das TSL manuell ausgeführt wird und nicht als Subfunktion aufgerufen wird)
	if (_bOnInsert){
		ERoofPlane er = getERoofPlane();		//Dachfläche auswählen
  		_Map.setEntity("er",er);		//fügt die Dachfläche in einer Map zusammen um sie ausserhalb von _bOnInsert verwenden zu können
  		return; //beendet _bOnInsert und beginnt gleich mit dem 2. Durchlauf
}

	if (_Map.hasEntity("er"))		//wenn Map einen Entity Schlüssel Namens "er" enthält
		_Entity.append(_Map.getEntity("er"));		//auslesen der Entity des gewählten RoofPlane
		
// get roofplane from entity array
	if (_Entity.length()==0) //falle Entity array leer ist
		return;				// verlassen der Subfunktion

	ERoofPlane er = (ERoofPlane)_Entity[0];		//casten des ersten eintrages des EntityArray auf ERoofPlane 
	if (!er.bIsValid()) 		//wenn casten zu ERoofPlane fehlgeschlagen hat kann das mit der bIsValid function abgefragt werden
		return;						// verlassen der Subfunktion
	
// declare standards
	CoordSys cs;
	Vector3d vx,vy,vz;
	Point3d pt0;

	cs = er.coordSys();  //Koordinatensystem der Dachfläche setzen, da jede Dachfläche ein eigenes Koordinatensystem hat
	pt0 = cs.ptOrg();		//pt0 auf den Basispunkt des Koordinatensystem der DFL setzen
	vx=cs.vecX();				//Vectoren auf des Koordinatensystem der DFL setzen
	vy=cs.vecY();
	vz=cs.vecZ();
	
// get highest point
	PLine pl = er.plEnvelope();		//Polilinie aus der Dachfläche ableiten
	pl.vis(1);		//anzeigen der Polilinie für Entwicklung
	Point3d ptEr[0];  
	ptEr = pl.vertexPoints(TRUE);		//auslesen der PolilinienPunkte
	Line line1 (pt0,-_ZW);		//erzeugen einer linie an der sortiert wird ZB: line in -Z Richtung um von unten nach oben zu sortieren
	ptEr = line1 .orderPoints(ptEr);		//sortieren des Punkte array an der linie 
	_Pt0 = ptEr[0];		//auslesen des ersten eintrages in dem PunkteArray = der Höchste Punkt der Dachfläche
	_Pt0.vis(2);		//anzeigen des Punktes für Entwicklung
	
	
// calculate start and end
	Point3d ptRefX[0];
	ptRefX = pl.intersectPoints(_Pt0 - vy * dOffsetRidge , vx);	//ermitteln der Schnittpunkte dem Startpunkt des Pfettenstranges und dem VectorX
	if (ptRefX.length() < 1)//wenn in dem Array weniger al 2 Schnittpunkte stehen
		return;		// verlassen der Subfunktion
	ptRefX[0].vis(0);//anzeigen des Punktes für Entwicklung
	ptRefX[1].vis(1);//anzeigen des Punktes für Entwicklung

//Pfetten zeichnen
	Point3d ptStartPf = ptRefX[0];


//zum testen array mit Rahmenabstände
	double dbArrRahmenabstaende[] = {4000, 4000, 4000, 4000};

	String strPfStrangTyp;							
	if (_Map.hasString("strPfStrangTyp"))//"strPfStrangTyp"
		strPfStrangTyp = _Map.getString("strPfStrangTyp");

	if (strPfStrangTyp == "Koppel")
	{
		// KoppelPfetten
		Beam 	bmKoppelPfette;

		double dbPfE_bMM;		
		if (_Map.hasDouble ("dbPfE_bMM"))//"strPfStrangTyp"
		dbPfE_bMM = _Map.getDouble("dbPfE_bMM");

		int nVersatz = 1;
		for (int i = 0; i < dbArrRahmenabstaende.length(); i++)
			 {	
				nVersatz = nVersatz * -1;
	 			//bmKoppelPfette.dbCreate(ptStartPf - vx * 500, vx, vy, vz, dbArrRahmenabstaende[i] + 1000, dbPfE_bMM, 200, 1,nVersatz,-1);
				Body bd2(ptStartPf - vx * 500, vx, vy, vz, dbArrRahmenabstaende[i] + 1000, dbPfE_bMM, 200, 1,nVersatz,-1);
				bd2.vis(1);
				ptStartPf.transformBy(vx * dbArrRahmenabstaende[i]);// verschieben = ptX = ptX + vx * U(500)
		 }
	}


	if (strPfStrangTyp == "EinfeldMitKo")
	{
		// Verbandspfetten
		Beam 	bmKoppelPfette;
		Beam 	bmKoppelHolz;

		double dbPfE_bMM;		
		if (_Map.hasDouble ("dbPfE_bMM"))//"strPfStrangTyp"
		dbPfE_bMM = _Map.getDouble("dbPfE_bMM");

		for (int i = 0; i < dbArrRahmenabstaende.length(); i++)
			 {	
				Body bd0(ptStartPf, vx, vy, vz, dbArrRahmenabstaende[i], dbPfE_bMM, 200, 1, -1, -1);
				Body bd1(ptStartPf + vx * dbArrRahmenabstaende[i], vx, vy, vz, 2000, dbPfE_bMM, 200, 0, 1, -1);
				bd0.vis(3);
				bd1.vis(2);
	 			//bmKoppelPfette.dbCreate(ptStartPf, vx, vy, vz, dbArrRahmenabstaende[i], dbPfE_bMM, 200, 1, -1, -1);
	 			//bmKoppelHolz.dbCreate(ptStartPf + vx * dbArrRahmenabstaende[i], vx, vy, vz, 2000, dbPfE_bMM, 200, 0, 1, -1);

				ptStartPf = ptStartPf + vx * dbArrRahmenabstaende[i];
		 }
	}





//dbCreate



//tsl.setMap(mapStrang);


//	reportNotice("\nTyp:" + strPfStrangTyp + " Abstand:" + 	dbAbstandZumFirstMM); //Testauxgabe zu Kontrolle


	/*				String strMaterial[0];
				int bErstePfetteOben[0];										
				int bEndfeldpfetteLinks[0];	
				int bEndfeldpfetteRechts[0];	
				int bU_Koppelholz[0];	
				int bO_Koppelholz[0];						
				
				double dbPfE_bMM[0];		
				double dbPfE_UlMM[0];	
				double dbPfM_bMM[0];	
				double dbPfM_UlMM[0];																						

				double dbKoE_bMM[0];		
				double dbKoE_lMM[0];	
				double dbKoM_bMM[0];	
				double dbKoM_lMM[0];	
				double dbGeStE_lMM[0];		
				double dbGeStM_lMM[0];	
				double dbAbstandZumFirstMM[0];	




// Automatic recorded v1.1




#End
#BeginThumbnail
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
%691__]D`
`





#End
