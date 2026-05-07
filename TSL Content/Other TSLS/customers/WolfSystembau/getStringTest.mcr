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
// basics and props

	U(1,"mm");

	// on insert
	if (_bOnInsert)
		{
		PrEntity ssE(T("Select a set of beams"), Beam());
  			if (ssE.go())
				_Beam = ssE.beamSet();
				_Pt0 = getPoint(T("Select point"));

	// declare standards
	Vector3d vx,vy,vz;
	vx=_Beam[0].vecX();
	vy=_Y0;
	vz=_Z0;

	vx.vis(_Pt0, 1);
	vy.vis(_Pt0, 3);
	vz.vis(_Pt0, 150);

	String sArType[]={T("Stahlriegel"), T("Holzriegel"),T("Mauerwerk"),T("Sonstiges")};
	PropString sType(4,sArType, T("Type"));
		 showDialog();
	int nIndexTyp = sArType.find(sType,0);
		// reportMessage(nIndex);
	String Riegeltyp;
	if (nIndexTyp == 0){
	Riegeltyp = "Stahlriegel";}
	if (nIndexTyp == 1){
	Riegeltyp = "Holzriegel";}
	if (nIndexTyp == 2){
	Riegeltyp = "Mauerwerk";}
	if (nIndexTyp == 3){
	Riegeltyp = "Sonstiges";}

	
	// read data from map
	String strkPathCompany = _kPathHsbCompany;
	Map mapIn;																			//Variable wird deklariert die den gesamten Inhalt der XML Datei enthält
	mapIn.readFromXmlFile(strkPathCompany + "\\PfettenVerbindungen.xml");		//einlesen der XML Datei in Variable Typ MAP

	Map mapAllPfetten, mapAllPfVerbindung;
	if (mapIn.hasMap(Riegeltyp)){													// entsprechende Pfettenverbindungsliste wird aus Map ausgelesen
		mapAllPfetten = mapIn.getMap(Riegeltyp);
		mapAllPfVerbindung= mapIn.getMap(Riegeltyp);
		}																			// auslesen aller Pfettenstränge der übergebenen Dachfläche
		else
			return; // out of infinite while


	String Verbindung0[0], Verbindung1[0], Verbindung2[0], Verbindung3[0], Verbindung4[0], Verbindung5[0], Verbindung6[0], Verbindung7[0], strTemp; 
	for (int k=0; k<=mapAllPfVerbindung.length();k++){										// schleife über alle Pfettenstränge der Dachfläche
			Map mapVerbindungen;
			if (mapAllPfVerbindung.hasMap("Verbindung" + k)){								// wenn Pfettenstrang1... vorhanden
				 mapVerbindungen = mapAllPfVerbindung.getMap("Verbindung" + k);		// auslesen des Pfettenstranges "Pfettenstrang1" "Pfettenstrang2"...

				 for (int i=0; i<=mapVerbindungen.length();i++){	
						strTemp = mapVerbindungen.getString("wert" + i);
						//if ("Verbindung" + k == "Verbindung0")//Verbindung der Pfetten
							 Verbindung0.append(strTemp); 
						//if ("Verbindung" + k == "Verbindung1")//Anschluß an Riegel
							 Verbindung1.append(strTemp); 
						//if ("Verbindung" + k == "Verbindung2")//Anschluß an Riegel
							 Verbindung2.append(strTemp); 
						//if ("Verbindung" + k == "Verbindung3")//Anschluß an Riegel
							 Verbindung3.append(strTemp); 
						//if ("Verbindung" + k == "Verbindung4")//Anschluß an Riegel
							 Verbindung4.append(strTemp); 
						//if ("Verbindung" + k == "Verbindung5")//Anschluß an Riegel
							 Verbindung5.append(strTemp); 
						//if ("Verbindung" + k == "Verbindung6")//Anschluß an Riegel
							 Verbindung6.append(strTemp); 
						//if ("Verbindung" + k == "Verbindung7")//Anschluß an Riegel
							 Verbindung7.append(strTemp); 
					}
				}
		 }


  // set Properties
  String Abfrage1, Abfrage2;
   if (0<Verbindung0.length() > 0) {Abfrage1 = "Stk.:"; Abfrage2 = "Anschluß an "+Riegeltyp;}else{Abfrage1 = " "; Abfrage2 = " ";}
		PropInt intVerbindung0		(1,0, Abfrage1);
		PropString strVerbindung0	(2,Verbindung0, Abfrage2);
   if (Verbindung1.length() > 0) {Abfrage1 = "Stk.:"; Abfrage2 = "Anschluß an "+Riegeltyp;}else{Abfrage1 = " "; Abfrage2 = " ";}
		PropInt intVerbindung1		(3,0, Abfrage1);
		PropString strVerbindung1	(4,Verbindung1, Abfrage2);		
   if (Verbindung2.length() > 0) {Abfrage1 = "Stk.:"; Abfrage2 = "Anschluß an "+Riegeltyp;}else{Abfrage1 = " "; Abfrage2 = " ";}
		PropInt intVerbindung2		(5,0, Abfrage1);
		PropString strVerbindung2	(6,Verbindung2, Abfrage2);
   if (Verbindung3.length() > 0) {Abfrage1 = "Stk.:"; Abfrage2 = "Anschluß an "+Riegeltyp;}else{Abfrage1 = " "; Abfrage2 = " ";}
		PropInt intVerbindung3		(7,0, Abfrage1);
		PropString strVerbindung3	(8,Verbindung3, Abfrage2);
   if (Verbindung4.length() > 0) {Abfrage1 = "Stk.:"; Abfrage2 = "Anschluß an "+Riegeltyp;}else{Abfrage1 = " "; Abfrage2 = " ";}
		PropInt intVerbindung4		(9,0, Abfrage1);
		PropString strVerbindung4	(10,Verbindung4,Abfrage2);
   if (Verbindung5.length() > 0) {Abfrage1 = "Stk.:"; Abfrage2 = "Anschluß an "+Riegeltyp;}else{Abfrage1 = " "; Abfrage2 = " ";}
		PropInt intVerbindung5		(11,0, Abfrage1);
		PropString strVerbindung5	(12,Verbindung5,Abfrage2);
   if (Verbindung6.length() > 0) {Abfrage1 = "Stk.:"; Abfrage2 = "Anschluß an "+Riegeltyp;}else{Abfrage1 = " "; Abfrage2 = " ";}
		PropInt intVerbindung6		(13,0, Abfrage1);
		PropString strVerbindung6	(14,Verbindung6,Abfrage2);
   if (Verbindung7.length() > 0) {Abfrage1 = "Stk.:"; Abfrage2 = "Anschluß an "+Riegeltyp;}else{Abfrage1 = " "; Abfrage2 = " ";}
		PropInt intVerbindung7		(15,0, Abfrage1);
		PropString strVerbindung7	(16,Verbindung7,Abfrage2);
		showDialog();
}
#End
#BeginThumbnail

#End
