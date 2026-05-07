#Version 7
#BeginDescription




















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
	// Einheit auf Millimeter setzen
	U(1, "mm");
	// Variablen für die Eingabe der Werte im Dialogfeld
	PropDouble dbTorB   (0, U(2500), T("Torbreite"));
	PropDouble dbTorH   (1, U(5000), T("Torhöhe")); 
	// Holzquerschnitte
		//120/32 = Standard
		//120/47 = Blechverkleidung */
	// Variablen für die Auswahl der Elementstärke
	double nArH[] = {U(32),U(47)};
	PropDouble nHolzS (2, nArH, T("Stabbreite"),0);
	PropDouble dbHolzB (3, U(120), T("Stabdicke")); 
	// Abstand zwischen dem linken (bzw. rechten) Element und dem Pfosten für den einbau der Verschlussbuchse 
	double dbAbstPfosten = U(175);
	// Variablen für die Auswahl der Anzahl von Riegeln
	int nArBB[] = {U(1),U(3),U(5)};
	PropInt nAnzahl (4, nArBB, T("Anzahl Riegel"),2);
	int         nRiegelAnzahl = nAnzahl;	//Anzahl der Riegel nochmal setzen damit sie wirklich eine INT ist
	// Variablen für den Programmablauf
	Beam 	bm, bmSchwelle, bmRaem, bmPfostenL, bmPfostenR,
			bmTorBuchse42, bmTorBuchse52, bmTorBuchse64, bmTorBuchse75, 
			bmDiagonaleLiuReo, bmDiagonaleReuLio;
	Beam	bmUser[0],  bmArrDiagonalen[0], bmArrAllBeams[0];
	Point3d	ptTemp, ptRaem, ptSchwelle, ptPfostenL, ptDiagonaleLinksUnten, ptDiagonaleRechtsOben, ptDiagonaleRechtsUnten, 
			ptDiagonaleLinksOben, ptUserPoint, ptTempDiagonaleLinksUnten, ptTempDiagonaleRechtsUnten;
	Point3d	arrTempPointsNP[0];
	Vector3d 	vecXPoint47, vecXPoint65, vecYCross47, vecYCross65, vecXU;
	double 	dbRiegelAbstand, dbAnglePoint47, dbAnglePoint65, dbDiagonalenLaende, dbVersatzDiagonalen;

	 //Variablen für Übergabe an NagelplattenZeichnen Funktion 
	TslInst tsl; 
	String strScriptName = "NagelplattenZeichnen";  // Name des TSL's
	Vector3d vecUcsX = _XU;
	Vector3d vecUcsY = _YU;
	Beam arrBeams[0];  // Wird zu _ Beam0
	Element arrElements[0];
	Point3d arrPoints[0];// Einfügepunkt
	int arrPropInt[0];
	double arrPropDouble[0];
	String arrPropString[0];   // Nummer der Nagelplatte wird hiermit übergeben !! 
	if (_bOnInsert)
	{
	}

       showDialog(); //Dialogfeldaufruf (dialogfeld wird aus allen "Prop..." Variablen erstellt)

		//Einfügepunkt
		ptUserPoint = getPoint (T("Einfügepunkt: "));
	
		// Tor Umrandung
		// Unteres Element erzeugen
		bmSchwelle.dbCreate(ptUserPoint, _XU, _YU, _ZU, dbTorB, dbHolzB, nHolzS, 1,1,-1);
		// Oberes Element erzeugen
		ptRaem = ptUserPoint + _YU * dbTorH;
		bmRaem.dbCreate(ptRaem , _XU, _YU, _ZU, dbTorB, dbHolzB, nHolzS, 1,-1,-1);
		// Linkes Element erzeugen
		ptSchwelle = ptUserPoint + _YU * dbHolzB;
		bmPfostenL.dbCreate(ptSchwelle , _YU, _XU, _ZU, dbTorH - dbHolzB * 2, dbHolzB, nHolzS, 1,1,-1);
		// Rechtes Element erzeugen
		ptPfostenL = ptSchwelle + _XU * dbTorB;
		bmPfostenR.dbCreate(ptPfostenL , _YU, -_XU, _ZU, dbTorH - dbHolzB * 2, dbHolzB, nHolzS, 1,1,-1);
		// Riegel erzeugen
		dbRiegelAbstand = (dbTorH - dbHolzB ) / (nRiegelAnzahl +1);// errechnen des hor. abstandesder Rriegel
		//alle Beams in ein Array zusammenfügen
		bmArrAllBeams.append(bmSchwelle);
		bmArrAllBeams.append(bmRaem);
		bmArrAllBeams.append(bmPfostenR);
		bmArrAllBeams.append(bmPfostenL);
		//Nagelplatten für Torumrandung und Pfosten der Torbuchsen
		//Punkte für Nagelplatten bei Torumrandung
		arrTempPointsNP.setLength(0);
		arrTempPointsNP.append(ptSchwelle + _XU * (dbHolzB / 2));
		arrTempPointsNP.append(arrTempPointsNP[0] + _XU * (dbTorB - dbHolzB));
		arrTempPointsNP.append(arrTempPointsNP[0] + _YU * (dbTorH - 2 * dbHolzB));
		arrTempPointsNP.append(arrTempPointsNP[1] + _YU * (dbTorH - 2 * dbHolzB));
		//Punkte für Nagelplatten bei Pfosten der Torbuchsen
		ptTemp = arrTempPointsNP[0] + _XU * (dbAbstPfosten + dbHolzB);
		arrTempPointsNP.append(ptTemp + _YU * (dbRiegelAbstand - dbHolzB));
		arrTempPointsNP.append(arrTempPointsNP[4] + _XU * (dbTorB - (3 * dbHolzB + 2 * dbAbstPfosten )));
		ptTemp = arrTempPointsNP[2] + _XU * (dbAbstPfosten + dbHolzB);
		arrTempPointsNP.append(ptTemp - _YU * (dbRiegelAbstand - dbHolzB));
		arrTempPointsNP.append(arrTempPointsNP[6] + _XU * (dbTorB - (3 * dbHolzB + 2 * dbAbstPfosten )));
		//Nagelplatten zeichnen
		arrBeams.setLength(0);
		arrBeams.append(bmPfostenL);
		arrPropString.append("5");      // Auswahl der Nagelplatten
		for (int i=0; i<arrTempPointsNP.length(); i++) 
		     { 
			arrPoints.setLength(0);
			arrPoints.append(arrTempPointsNP[i]);
			tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,arrBeams, arrElements, arrPoints, arrPropInt, arrPropDouble, arrPropString );
		     }
		//Pfosten für Torbuchse LinksUnten
		ptDiagonaleLinksUnten = ptSchwelle + _XU * ( dbAbstPfosten + dbHolzB * 2);
		bmTorBuchse42.dbCreate(ptDiagonaleLinksUnten, _YU,_XU, _ZU, dbRiegelAbstand - dbHolzB, dbHolzB, nHolzS, 1,-1,-1);
		bmArrAllBeams.append(bmTorBuchse42);
		//Pfosten für Torbuchse RechtsUnten
		ptDiagonaleRechtsUnten = ptSchwelle + _XU * ( dbTorB - dbHolzB * 2 - dbAbstPfosten);
		bmTorBuchse52.dbCreate(ptDiagonaleRechtsUnten, _YU,_XU, _ZU, dbRiegelAbstand - dbHolzB, dbHolzB, nHolzS, 1,1,-1);
		bmArrAllBeams.append(bmTorBuchse52);
		//Pfosten für Torbuchse LinksOben
		ptDiagonaleLinksOben = ptDiagonaleLinksUnten + _YU * ( dbTorH - dbHolzB * 2);
		bmTorBuchse64.dbCreate(ptDiagonaleLinksOben, _YU,_XU, _ZU, dbRiegelAbstand - dbHolzB, dbHolzB, nHolzS, -1,-1,-1);
		bmArrAllBeams.append(bmTorBuchse64);
		//Pfosten für Torbuchse RechtsOben
		ptDiagonaleRechtsOben = ptDiagonaleRechtsUnten + _YU * ( dbTorH - dbHolzB * 2);
		bmTorBuchse75.dbCreate(ptDiagonaleRechtsOben, _YU,_XU, _ZU, dbRiegelAbstand - dbHolzB, dbHolzB, nHolzS, -1,1,-1);
		bmArrAllBeams.append(bmTorBuchse75);

		//Nagelplatten für Pfosten bei Torbuchse
		arrBeams.append(bmSchwelle);
		arrPropString.setLength(0);
		arrPropString.append("7");      // Auswahl der Nagelplatten
		Point3d arrPunktelisteNP[] = {ptDiagonaleLinksUnten, ptDiagonaleRechtsUnten, ptDiagonaleLinksOben, ptDiagonaleRechtsOben};
		for (int i=0; i<arrPunktelisteNP.length(); i++) 
		     { 
			arrPoints.setLength(0);
			arrPoints.append(arrPunktelisteNP[i]);
			tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,arrBeams, arrElements, arrPoints, arrPropInt, arrPropDouble, arrPropString );
		     }
		//Diagonalen von LinksUnten nach RechtsOben
		vecXPoint47 = ptDiagonaleRechtsOben - ptDiagonaleLinksUnten;
		vecXPoint47.normalize();
		vecYCross47 = vecXPoint47.crossProduct(_ZU);
		dbAnglePoint47 = _XU.angleTo(vecXPoint47);
		
		//Diagonalen von RechtsUnten nach LinksOben
		vecXPoint65 = ptDiagonaleLinksOben - ptDiagonaleRechtsUnten; 
		vecXPoint65.normalize();
		vecYCross65 = vecXPoint65.crossProduct(_ZU);
		dbAnglePoint65 = _XU.angleTo(vecXPoint65);

		//Diagonalenlänge und Versatz rechnen
		dbDiagonalenLaende = (dbRiegelAbstand - dbHolzB) / sin(dbAnglePoint47);
		dbVersatzDiagonalen = dbRiegelAbstand / sin(dbAnglePoint47);
		ptTempDiagonaleLinksUnten = ptDiagonaleLinksUnten;
		ptTempDiagonaleRechtsUnten = ptDiagonaleRechtsUnten;

		//Startpunkt auf Achse
		ptTemp = ptUserPoint + _XU * dbHolzB ;
		ptTemp = ptTemp  + _YU * (dbHolzB / 2 + dbRiegelAbstand);
		bmUser.append(bmSchwelle); // _Beam Liste
		for (int i = 0; i <= nRiegelAnzahl; i++) 
		     {
			if (i < nRiegelAnzahl)
			   {
				bm.dbCreate(ptTemp, _XU,_YU, _ZU, dbTorB - dbHolzB * 2, dbHolzB, nHolzS, 1,0,-1);
				//Nagelplatten für Riegel
				arrPropString.setLength(0);
				arrBeams.setLength(0);
				arrPoints.setLength(0);
				arrPropString.append("5");      // Auswahl der Nagelplatte
				arrBeams.append(bmSchwelle);
				arrPoints.append(ptTemp);
				tsl.dbCreate(strScriptName, _XU, _YU,arrBeams, arrElements, arrPoints, arrPropInt, arrPropDouble, arrPropString );
				arrPoints.setLength(0);
				arrPoints.append(ptTemp + _XU * (dbTorB - dbHolzB * 2));
				tsl.dbCreate(strScriptName, _XU, _YU,arrBeams, arrElements, arrPoints, arrPropInt, arrPropDouble, arrPropString );
				//Einfügepunkt auf Achse des nächsten Riegels setzen
				ptTemp = ptTemp +_YU * dbRiegelAbstand;
			   }
			   else
			   {
				bm = bmRaem;
			   }	
			//zeichnen und setzen der Diagonalen
			bmDiagonaleLiuReo.dbCreate(ptTempDiagonaleLinksUnten , vecXPoint47 , vecYCross47 , _ZU, dbDiagonalenLaende, dbHolzB, nHolzS, 1,0,-1);
			bmDiagonaleLiuReo.stretchDynamicTo(bmUser[i]);
			bmDiagonaleLiuReo.stretchDynamicTo(bm);
			bmDiagonaleReuLio.dbCreate(ptTempDiagonaleRechtsUnten , vecXPoint65, vecYCross65 , _ZU, dbDiagonalenLaende, dbHolzB, nHolzS, 1,0,-1);
			bmDiagonaleReuLio.stretchDynamicTo(bmUser[i]);
			bmDiagonaleReuLio.stretchDynamicTo(bm);
			//Schnitte an die Diagonalen hinzufügen
			if  (i == 0)
			    {
				Cut cutTmp1 (ptTempDiagonaleLinksUnten, -_XU);
				bmDiagonaleLiuReo.addTool (cutTmp1 );
				Cut cutTmp2 (ptTempDiagonaleRechtsUnten, _XU);
				bmDiagonaleReuLio.addTool (cutTmp2 );

//+++++++++++++++++++++++++

arrBeams.setLength(0);
arrPoints.setLength(0);
arrBeams.append(bmDiagonaleLiuReo);
arrPoints.append (ptTempDiagonaleLinksUnten);
tsl.dbCreate("subCutBeam", -_XU, _YU,arrBeams, arrElements, arrPoints, arrPropInt, arrPropDouble, arrPropString );	
arrBeams.setLength(0);
arrPoints.setLength(0);
arrBeams.append(bmDiagonaleReuLio);
arrPoints.append (ptTempDiagonaleRechtsUnten);
tsl.dbCreate("subCutBeam", _XU, _YU,arrBeams, arrElements, arrPoints, arrPropInt, arrPropDouble, arrPropString );	

//+++++++++++++++++++++++++

			    }
			if  (i == nRiegelAnzahl)
			    {
				Cut cutTmp1 (ptDiagonaleRechtsOben , _XU);
				bmDiagonaleLiuReo.addTool (cutTmp1 );
				Cut cutTmp2 (ptDiagonaleLinksOben, -_XU);
				bmDiagonaleReuLio.addTool (cutTmp2 );
			    }
			if  ( (i == (nRiegelAnzahl / 2)) || (i == (nRiegelAnzahl / 2+1)))
			    {
				if  (i == (nRiegelAnzahl / 2))
				    {vecXU = _XU;}
				    else
				    {vecXU = -_XU;}
				Cut cutTmp1 (bm.ptCen(), vecXU );
				bmDiagonaleLiuReo.addTool (cutTmp1);
				Cut cutTmp2 (bm.ptCen(), -vecXU );
				bmDiagonaleReuLio.addTool (cutTmp2);
			    }

			if (i < nRiegelAnzahl)
			   {
				//Punkte auf nächsten startpunkt für Diagonale schieben
				ptTempDiagonaleLinksUnten = ptTempDiagonaleLinksUnten + vecXPoint47 * dbVersatzDiagonalen;
				ptTempDiagonaleRechtsUnten = ptTempDiagonaleRechtsUnten + vecXPoint65* dbVersatzDiagonalen;

				//Nagelplatten für Diagonale
				arrPropString.setLength(0);
				arrPropString.append("24");      // Auswahl der Nagelplatten
				arrBeams.setLength(0);
				arrPoints.setLength(0);
				arrBeams.append(bmDiagonaleLiuReo);
				arrPoints.append (ptTempDiagonaleLinksUnten - vecXPoint47 * (dbHolzB / 2.0) / sin(dbAnglePoint47));
				if  (i == (nRiegelAnzahl / 2))
				    {
					arrPropString.setLength(0);
					arrPropString.append("13");      // Auswahl der Nagelplatten
					arrBeams.setLength(0);
					arrBeams.append(bmPfostenL);
					tsl.dbCreate(strScriptName, vecXPoint47, vecYCross47,arrBeams, arrElements, arrPoints, arrPropInt, arrPropDouble, arrPropString );
				    } 
				    else
				    {
					tsl.dbCreate(strScriptName, vecXPoint47, vecYCross47,arrBeams, arrElements, arrPoints, arrPropInt, arrPropDouble, arrPropString );
					arrBeams.setLength(0);
					arrPoints.setLength(0);
					arrBeams.append(bmDiagonaleReuLio);
					arrPoints.append (ptTempDiagonaleRechtsUnten - vecXPoint65 * (dbHolzB / 2.0) / sin(dbAnglePoint65));
					tsl.dbCreate(strScriptName, vecXPoint65, vecYCross65,arrBeams, arrElements, arrPoints, arrPropInt, arrPropDouble, arrPropString );	
				    }
			   }

			//Speichern der Beams
			bmArrAllBeams.append(bm);
			bmArrAllBeams.append(bmDiagonaleLiuReo);
			bmArrAllBeams.append(bmDiagonaleReuLio);
			bmUser.append(bm); // _Beam[i]
		     }//ende der Schleife nRiegelAnzahl


//eraseInstance();






#End
#BeginThumbnail










#End
