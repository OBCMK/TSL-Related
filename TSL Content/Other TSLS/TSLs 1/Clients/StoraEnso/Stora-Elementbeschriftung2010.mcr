#Version 8
#BeginDescription
/// Version 2.25   th@hsbCAD.de   27.01.2010
/// neue Bauteilbezeichnungen
/// neue Füllzeichen nach Bauteilname wählbar

Version 2.24       21.10.2009         CK          Fehler in Beschriftungsuebergabe von Sat2Sip behoben
Version 2.23       15.09.2009         CK          Fehler mit Treppe behoben
Version 2.22       09.06.2009         CK          Beschriftung Restplatte eingefuegt
Version 2.21       09.06.2009         CK          Kontrollmeldung verbessert (bei Ueberpruefung mit Text)
Version 2.20       09.06.2009         CK          Sonderzeichen werden erkannt und korrigiert oder gemeldet
Version 2.06       09.06.2009         CK          Fehler bei Teilnummern korrigiert.
Version 2.05       08.06.2009         CK          Fehler bei Sonderbezeichnung korrigiert
Version 2.00       12.05.2009         CK          Kann nun als Slave ausgefuehrt werden (notwendig fuer Sat-Uebernahme)
Version 1.68       01.04.2009         CK          Abstand zwischen Name und Nummer waehlbar
Version 1.65       12.12.2008         CK          Fehler beim Vergleich zwischen Text und Paneeltyp entfernt
Version 1.62       18.11.2008         CK          Fehler bei Teilnummern entfernt
Version 1.60       14.11.2008         CK          Es ist nun moeglich ohne die automatische Nummerierung zu beschriften
Version 1.55       12.11.2008         CK          Laenge der Beschriftung wird mit 18 Zeichen begrenzt.
Version 1.51       11.11.2008         CK          werden alle Dummies aus einer Gruppe in eine andere zugeordnet und die alte Gruppe ist danach leer, wird diese geloescht.
Version 1.50       10.11.2008         CK          Bohrungen werden auf den Layer des Paneels zugewiesen
Version 1.45       12.08.2008         CK          Fehler mit Sonderbezeichnungen behoben
Version 1.40       12.08.2008         CK          Fehler mit Teilnummern und Gruppen behoben
Version 1.32       06.08.2008         CK          Bohrungen werden auch zu der Panelgruppe hinzugefügt
Version 1.30       06.08.2008         CK          Vergleich des Plattentypes mit dem Text der mit in der Auswahl enthalten sein muss
Version 1.21       06.08.2008         CK          Macros werden, wenn sie mit in der Auswahl sind, auf die gleiche Gruppe mit den Panelen geworfen
Version 1.20       06.08.2008         CK          Dummies werden, wenn sie mit in der Auswahl sind, auf eine eigene Gruppe geworfen
Version 1.15       06.08.2008         CK          Option zum Weiterfuehren der Bemaszung nach Abbruch eingefuehrt
Version 1.10       06.08.2008         CK          Fehler bei Sondernamen beseitigt
Version 1.02       04.08.2008         CK          Treppe hinzugefügt
Version 1.01       24.07.2008         CK          Dach und Sonderbauteil hinzugefügt
Version 1.0         02.07.2008         CK          Fertigstellung des Makros

Beschriftung fuer Panele
Anfangsvariablen waehlen (Gruppennummer/Gruppenname/Startnummer/ggf Teilnummer)
Wird keine Teilnummer gewaehlt, wird dann ein Panel gewaehlt wird eine ganze Wandnummer vergeben, werden zwei Panele gewaehlt, wird beim ersten ein _1 angehaengt, beim zweiten  _2 ...
Wird eine Teilnummer gewaehlt, dann wird diese eroeht, ohne dass die Hauptnummer erhoeht wird.

03.04.08
























#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 2
#MinorVersion 25
#KeyWords 
#BeginContents
/// History
/// Version 2.25   th@hsbCAD.de   27.01.2010
/// neue Bauteilbezeichnungen
/// neue Füllzeichen nach Bauteilname wählbar
/// Trennzeichen zur Teilnummer geändert (.)
/// Teilnummer muss größer 0 sein, wenn sie generiert werden soll !!


//eraseInstance();
U(1,"mm");
//   ----------------------------------------------------------------------------------Anfang Standardabfragen HSB.ini und Projektpfad---------------------------------------------------------------------------------------------------
String sProjektName = 	projectName();
String sWPSNummer = 	projectNumber();
String sTechName = 		projectUser();
String sTelDW = 			projectRevision();
String sLiefertermin = 	projectCity();
String sAuftraggeber =  	projectStreet();
String sHatPPSNr =  		projectComment();

if (  sProjektName == 	"Projektname eintragen") 			{	reportNotice("\n\nAchtung!\nProjektname eintragen und Makro neu ausfuehren!");		eraseInstance();}
if ( sWPSNummer ==	"WPS-Nummer eintragen") 		{	reportNotice("\n\nAchtung!\nWPS-Nummer eintragen und Makro neu ausfuehren!");	eraseInstance();}
if ( sTechName == 	"Benutzer eintragen") 			{	reportNotice("\n\nAchtung!\nBenutzer eintragen und Makro neu ausfuehren!");		eraseInstance();}
if ( sLiefertermin == 	"Liefertermin eintragen") 			{	reportNotice("\n\nAchtung!\nLiefertermin eintragen und Makro neu ausfuehren!");		eraseInstance();}
if ( sAuftraggeber == 	"Auftraggeber") 					{	reportNotice("\n\nAchtung!\nAuftraggeber eintragen und Makro neu ausfuehren!");		eraseInstance();}
if ( sHatPPSNr == 		"hatPPS-Nummer eintragen") 		{	reportNotice("\n\nAchtung!\nHatPPS-Nummer eintragen und Makro neu ausfuehren!");	eraseInstance();}

String sPath = 			dwgFullName();
String sFileName =	dwgName();
String sCutPath = 		sPath.left(int(sPath.length()) - int (sFileName.length()+U(4)));
//   ---------------------------------------------------------------------------------------Ende Standardabfragen HSB.ini und Projektpfad---------------------------------------------------------------------------------------------------
String sarNY[] = { "Nein", "Ja" };
String sarYN[] = { "Ja", "Nein" };

String strarSonderZeichen[] =					{	"ö", "Ö", "ä", "Ä", "ü", "Ü", "ß", "@", "?", "<", ">", "&", "§", "!", "=", "(", ")", "{", "}", "[", "]", "µ", "#"	};

String sarElementTypeForGroup[] = 			{	
			"keine_Auswahl_getroffen",
			"TRE", "WA-KG", "DE-KG", "WA-EG", "DE-EG", "WA-OG", "DE-OG", "WA-OG2", "DE-OG2", "WA-OG3", 
			"DE-OG3", "WA-OG4", "DE-OG4", "WA-DG", "DE-DG", "DE-SPI", "DA-HPT", "WA-GAU", "DA-GAU", "WA-ATT", 
			"WA-ANB", "DE-ANB", "DA-ANB", "WA", 	"DE", "DA", "WA-GAR", "DE-GAR", "DA-GAR", "SBT", "REST", 
			"Sonderbezeichnung"	
//													"keine_Auswahl_getroffen", "WA-EG", "WA-OG", "WA-DG", "DE-EG", 
//													"DE-OG", "DE-DG" , "DA" , "WA-KG", "DE-KG" , "DE-OG2",
//													 "Sonderbauteil", "Restplatten", "TRE", "Sonderbezeichnung"				
												};
								
												
												
String sarElementType[]= 					{
			"Auswaehlen",
			"TRE", "WA-KG", "DE-KG", "WA-EG", "DE-EG", "WA-OG", "DE-OG", "WA-OG2", "DE-OG2", "WA-OG3", 
			"DE-OG3", "WA-OG4", "DE-OG4", "WA-DG", "DE-DG", "DE-SPI", "DA-HPT", "WA-GAU", "DA-GAU", "WA-ATT", 
			"WA-ANB", "DE-ANB", "DA-ANB", "WA", 	"DE", "DA", "WA-GAR", "DE-GAR", "DA-GAR", "SBT", "REST", 
			"Sonderbezeichnung"			
//													"Auswaehlen" , "WA-EG" , "WA-OG", "WA-DG", "DE-EG", 
//													"DE-OG" , "DE-DG" , "DA" ,  "WA-KG", "DE-KG" , "DE-OG2",  
//													"Sonderbauteil",  "Restplatte", "TRE", "Sonderbezeichnung"
													
												};
/*
String sarElementTypeTransSat2Sip[] =		{	
	
	//															WA-DG					WA-EG						WA-OG            DE-EG		DE-OG
													"Test", sarElementType[3], sarElementType[1], sarElementType[2], sarElementType[4], sarElementType[5], 
													sarElementType[13], sarElementType[07], sarElementType[04], sarElementType[05], sarElementType[10],
													sarElementType[09], sarElementType[08]


												};
String sarElementTypeSat2Sip[] = 			{	
													"Test", "WA-DG", "WA-EG", "WA-OG", "DE-ueber EG", "DE-ueber OG", 
													"TRE", "DA", "DE-EG", "DE-OG", "DE-OG2", "DE-KG", "WA-KG"

												};
*/
String sarArt[] = { "Polylinien/Volumenkoerper"/*, "ADT-Waende", "Dachpanele"*/ };
String sErstellungsart;
String sBauteilbezeichnung;
String sADTUebernahme;
String sTeilNummerInUse;
String sNameFull;
String sPreNummer;
String sLaufendeNummer;
String sTeilNummer;
String sLabel;
String sBez;
String sVerglMitText;

int nPreNummer;
int nLaufendeNummer;
int nTeilNummer;
int nGruppenNamenNummer;

Sip sipAll[0];
Beam bmAll[0];
TslInst tslAll[0];
Entity entText[0];
Entity entPlines[0];
Entity entTSL[0];
Entity entHSBTools[0];
String sDesPreNummer		("Bezeichnung die vor der Bauteilbezeichnung stehen soll -> Gruppennummerierung!\n BSPL: XX_Wand_EG_01 hier wird XX eingetragen.");
String sDesBTBez			("Gruppenbezeichnung, Auswahl von eigener Bezeichnung mittels Option -> Sonderbezeichnung <- möglich");
String sDesLaufendeNummer	("Diese Nummer wird auf zwei Stellen formatiert 1 = 01... und stellt die eigentliche Nummerierung dar und wird somit immer plus 1 erweitert, außer bei Teilnummer wird ein wert != 0 eingetragen, dann wird dieser erhöht!");
String sDesTeilNummer		("Dieses Feld wird nur berücksichtigt wenn hier ein anderer Wert als 0 -Null- eingetragen wird, und wird dann erhöht.");
String sDesBtBezSonder		("Hier die eigene Gruppenbezeichnung eingeben!");

String strSlave = _ThisInst.propString(0);

if (_bOnInsert || _bOnDbCreated )
{
	PropString psErstArt (11, sarArt, "Erstellungsart der Panele");
	PropString psGruNuInLabel (12, sarYN, "Gruppennr im Bauteilnamen verwenden?");
	psGruNuInLabel.setDescription("Hier kann die Verwendung der Nummer vor der Gruppe in den Bauteilnamen mit uebernommen werden ( ---> Ja )");
	PropString psVerglMitText (13, sarYN, "Typ mit Text vergleichen");
	psVerglMitText.setDescription("Wenn ein Text mit dem Panel markiert wurde, dann wird dieser hier mit dem Plattentyp verglichen!");
	PropString psAutoNumber (14, sarYN, "Nummern automatisch erhoehen?");
	psAutoNumber.setDescription("Wenn hier auf Nein gestellt wird, dann kehrt das Makro nach jeder Ausführung in das Menue zurueck und es kann haendisch die naechste Zahl eingegeben werden.");

	String sArSeparatorDescription[] ={"mit Bindestrich (-)","ohne Leerzeichen","mit Leerzeichen"};
	String sArSeparator[] ={"-",""," "};
	PropString psLeerZeichen (15, sArSeparatorDescription, "Füllzeichen nach Bauteilname");
	if (_bOnInsert )
		showDialogOnce(T("|_Default|")); 
	if ( strSlave == "Ja")
		sErstellungsart = "Master2Slave";
	else
		sErstellungsart = psErstArt;
	if ( sErstellungsart == "Polylinien/Volumenkoerper" )
	{
		psErstArt.setReadOnly(TRUE);
		psGruNuInLabel.setReadOnly(TRUE);
		psVerglMitText.setReadOnly(TRUE);
		psAutoNumber.setReadOnly(TRUE);
		psLeerZeichen.setReadOnly(TRUE);
		PropInt pnPreNummer(11, 00, "Nummer vor Bauteilbezeichnung");
		pnPreNummer.setDescription(sDesPreNummer);
		PropString psBTBez(20, sarElementType, T("Bauteilbezeichnung"));	
		psBTBez.setDescription(sDesBTBez);
		PropInt pnLaufendeNummer(12, 0, T("fortlaufende Nummer"));
		pnLaufendeNummer.setDescription(sDesLaufendeNummer);
		PropInt pnTeilNummer(13, 0, T("Teilnummer"));
		pnTeilNummer.setDescription(sDesTeilNummer);
		PropString psBtBezSonder(21, "", "Bezeichnung eingeben");
		psBtBezSonder.setReadOnly(TRUE);
		showDialogOnce();
		psBTBez.setReadOnly(TRUE);
		pnPreNummer.setReadOnly(TRUE);
		pnLaufendeNummer.setReadOnly(TRUE);
		pnTeilNummer.setReadOnly(TRUE);	
		
		sBauteilbezeichnung = psBTBez;
		nLaufendeNummer = pnLaufendeNummer;
		nTeilNummer = pnTeilNummer;
		nPreNummer = pnPreNummer;
		if ( nTeilNummer  != U(0) )
			sTeilNummerInUse = "Ja";
		else
			sTeilNummerInUse = "nein";
		if (sBauteilbezeichnung == "Sonderbezeichnung")
		{
			sBez = "Ja";
			psBtBezSonder.setReadOnly(FALSE);
			psBtBezSonder.setDescription(""+sDesBtBezSonder+"\n" + nPreNummer + "_XXXXXXXX_" 
			+ nLaufendeNummer + "_" + nTeilNummer + "  -> hier wird das XXXXXXX eingetragen" );
			showDialogOnce();
			psBtBezSonder.setReadOnly(TRUE);
			sBauteilbezeichnung = psBtBezSonder;
		}
/*		for ( int e = 0; e < sarElementType.length(); e++ )
			reportMessage("\nElement: " +sarElementType[e]);
		for ( int e = 0; e < sarElementTypeForGroup.length(); e++ )
			reportMessage("\nElement: " +sarElementTypeForGroup[e]);
*/			
	}
	if ( sErstellungsart == "Master2Slave" )
	{
		nPreNummer = _ThisInst.propInt(0);
		sBauteilbezeichnung = _ThisInst.propString(1);
		nLaufendeNummer = _ThisInst.propInt(1);
		nTeilNummer = _ThisInst.propInt(2);
		psVerglMitText.set("Nein");
		sipAll.append((Sip)_Entity[0]);
		for (int k=0; k < _Beam.length(); k++)
			bmAll.append(_Beam[k]);
	}
/*	if ( sErstellungsart == "ADT-Waende" )
	{
		psErstArt.setReadOnly(TRUE);
		PropString psADTUebernahme (15, sarNY, "ADT-Namen uebernehmen");
		showDialogOnce();
		sADTUebernahme = psADTUebernahme;
		if ( psADTUebernahme == "Nein" )
		{
			psADTUebernahme.setReadOnly(TRUE);
			PropInt pnPreNummer(11, 00, "Nummer vor Bauteilbezeichnung");
			pnPreNummer.setDescription(sDesPreNummer);
			PropString psBTBez(16, sarElementType, T("Bauteilbezeichnung"));	
			psBTBez.setDescription(sDesBTBez);
			PropInt pnLaufendeNummer(12, 1, T("fortlaufende Nummer"));
			pnLaufendeNummer.setDescription(sDesLaufendeNummer);
			PropInt pnTeilNummer(13, 0, T("Teilnummer"));
			pnTeilNummer.setDescription(sDesTeilNummer);
			showDialogOnce();
			sBauteilbezeichnung = psBTBez;
			nLaufendeNummer = pnLaufendeNummer;
			nTeilNummer = pnTeilNummer;
			nPreNummer = pnPreNummer;
			if (sBauteilbezeichnung == "Sonderbezeichnung")
			{
				psBTBez.setReadOnly(TRUE);
				PropString psBtBezSonder(16 " ", "Bezeichnung eingeben");
				psBtBezSonder.setDescription("" + sDesBtBezSonder + "\n" + nPreNummer + "_XXXXXXXX_" + nLaufendeNummer + "_" + nTeilNummer + "  -> hier wird das XXXXXXX eingetragen");
				showDialogOnce();
				sBauteilbezeichnung = psBtBezSonder;
			}
		}		
	}
*/	
//																		Kontrolle auf Sonderzeichen!
	String strTextNowNew;
	for ( int i = 0; i < sBauteilbezeichnung.length(); i++)
	{
		String strNow = sBauteilbezeichnung.left(i+1).right(1);
		if ( strarSonderZeichen.find( strNow ) > 0 ) //reportMessage("\nGEFUNDEN!");
		{
			if ( strNow == "ä" || strNow == "Ä" )						strTextNowNew = strTextNowNew+"ae";
			else 	if ( strNow == "ö" || strNow == "Ö" )				strTextNowNew = strTextNowNew+"oe";
					else 	if ( strNow == "ü" || strNow == "Ü" )		strTextNowNew = strTextNowNew+"ue";
							else 	if ( strNow == "ß" )					strTextNowNew = strTextNowNew+"ss";
									else
									{
										reportNotice("\n\n\nAchtung! Sonderzeichen verwendet! In der Bezeichnung " 
										+ sBauteilbezeichnung + " ist ein " + strNow + " enthalten!\n\nMakro ohne dieses Sonderzeichen neu ausfuehren!!!!");
										eraseInstance();
									}
		}
		else
			strTextNowNew = strTextNowNew + "" + strNow;		
//		if ( i == sBauteilbezeichnung.length()-1)
//			sBauteilbezeichnung = strTextNowNew;
	}
	sBauteilbezeichnung = strTextNowNew;
	if ( sBez == "Ja" )
	{
		nGruppenNamenNummer = sarElementType.find( "Sonderbezeichnung" );
		sarElementType[nGruppenNamenNummer] =  ( sBauteilbezeichnung );
		sarElementTypeForGroup[nGruppenNamenNummer] =  ( sBauteilbezeichnung );
	}

	sVerglMitText = psVerglMitText;
	if ( nPreNummer == 0 && nLaufendeNummer == 0 && sBauteilbezeichnung == "Auswaehlen" && sErstellungsart != "Master2Slave" )
	{
		Map mapWerteVorher;
		mapWerteVorher.readFromXmlFile( sCutPath + "" + sFileName + ".mcrxml");
		sErstellungsart = mapWerteVorher.getString( "Erstellungsart" );
		sVerglMitText = mapWerteVorher.getString( "KontrolleName" );
		if ( mapWerteVorher.length() == U(0) )
		{
			reportMessage("\nKeine Werte auswaehlt, Makro wird geloescht!");
			eraseInstance();
		}	
		nPreNummer = mapWerteVorher.getInt( "GruppenNummer" );
		sBauteilbezeichnung = mapWerteVorher.getString( "Bauteilbezeichnung" );
		if ( mapWerteVorher.getString("Sonderbezeichnung")  == "Ja" )
		{
			nGruppenNamenNummer = sarElementType.find( "Sonderbezeichnung" );

			sarElementType[nGruppenNamenNummer] =  ( sBauteilbezeichnung );
			sarElementTypeForGroup[nGruppenNamenNummer] =  ( sBauteilbezeichnung );
			sBez = "Ja";
		}
		sTeilNummerInUse = mapWerteVorher.getString( "TeilNummerInUse" );
		nLaufendeNummer = mapWerteVorher.getInt( "LaufendeNummer" );
		if ( sTeilNummerInUse == "Ja")
			nTeilNummer = mapWerteVorher.getInt( "TeilNummer" );
		if ( psAutoNumber == "Nein")
		{
			PropInt pnPreNummer(31,  nPreNummer, "Nummer vor Bauteilbezeichnung");
			PropString psBTBez(35,sBauteilbezeichnung, T("Bauteilbezeichnung") );	
			PropInt pnLaufendeNummer(32, nLaufendeNummer, T("fortlaufende Nummer") );
			PropInt pnTeilNummer(33, nTeilNummer, T("Teilnummer"));
			PropString psBtBezSonder(36, sBauteilbezeichnung, "Bezeichnung eingeben");
			psBTBez.setReadOnly(TRUE);
			pnPreNummer.setReadOnly(TRUE);
			pnLaufendeNummer.setReadOnly(FALSE);
			pnTeilNummer.setReadOnly(FALSE);
			psBtBezSonder.setReadOnly(TRUE);
			showDialog();
			nTeilNummer = pnTeilNummer;
			nLaufendeNummer = pnLaufendeNummer;
		}
		else
			if ( sTeilNummerInUse == "Ja")
				nTeilNummer++;
			else
				nLaufendeNummer++;
	}
	sPreNummer = "" + nPreNummer; 					if ( sPreNummer.length() == 1 ) 		sPreNummer = "0" + nPreNummer;
	sLaufendeNummer = "" + nLaufendeNummer; 		if ( sLaufendeNummer.length() == 1 ) 	sLaufendeNummer = "0" + nLaufendeNummer;
	sTeilNummer = "" + nTeilNummer;					if ( sTeilNummer.length() == 1 )		sTeilNummer = "0" + nTeilNummer;
	nGruppenNamenNummer = sarElementType.find( sBauteilbezeichnung );



//	String sArSeparatorDescription[] ={"mit Bindestrich (-)","ohne Leerzeichen","mit Leerzeichen"};
//	String sArSeparator[] 	
	int nSeparator = sArSeparatorDescription.find(psLeerZeichen,0);
	
	if (nTeilNummer != 0)
		sNameFull = sPreNummer + "_" + sBauteilbezeichnung + sArSeparator[nSeparator] + sLaufendeNummer + "." + sTeilNummer;
	else
		sNameFull = sPreNummer + "_" + sBauteilbezeichnung + sArSeparator[nSeparator] + sLaufendeNummer;	
	/* TH Version 2.23
	if (psLeerZeichen == "Ja")
		if (nTeilNummer != 0)
			sNameFull = "" + sPreNummer + "_" + sBauteilbezeichnung + " " + sLaufendeNummer + "_" + sTeilNummer;
		else
			sNameFull = "" + sPreNummer + "_" + sBauteilbezeichnung + " " + sLaufendeNummer;
	else
		if (nTeilNummer != 0)
			sNameFull = "" + sPreNummer + "_" + sBauteilbezeichnung + "" + sLaufendeNummer + "_" + sTeilNummer;
		else
			sNameFull = "" + sPreNummer + "_" + sBauteilbezeichnung + "" + sLaufendeNummer;

	*/
	sLabel =  sNameFull.right(sNameFull.length()-(sPreNummer.length()+1));
	//reportNotice("\nLabel : " + sLabel + "  NameFull "+sNameFull );

//			---------------------------------------------------------------------------------------------- Anfang -------- Auswahl Elemente ----------------------------------------------------------------------------------------------------
//																														Auswahl bei Erstellungsart Dachpanele
/*	if (  sErstellungsart == "Dachpanele" )
	{
		reportNotice("\nDieser Punkt ist noch nicht ausgearbeitet, bei Bedarf bitte ändern!");
		eraseInstance();		
	}
//																														Auswahl bei Erstellungsart ADTWaende mit Uebername
	if ( 	sErstellungsart == "ADT-Waende" && sADTUebernahme == "Ja" ) 
	{
		PrEntity ssE("Objekte wählen", Entity());  	
		Entity ents[0];
		if (ssE.go())	
			ents = ssE.set();  		
		_Entity.append(ents);
	}
//																														Auswahl bei Erstellungsart Polylinien/Volumenkörper
*/	if (  sErstellungsart == "Polylinien/Volumenkoerper" )
	{
		String strNameNow;
		if ( psGruNuInLabel == "Ja" )
			strNameNow = sNameFull;
		else 
			strNameNow = sLabel;
		PrEntity ssE("\Panel fuer Name: ->" + strNameNow + "<- wählen: " , Entity());
		if ( ssE.go() )
		{
			Entity ents[0];
			ents = ssE.set();
			for (int i = 0; i < ents.length(); i++ ) 
			{
				if ( ents[i].typeDxfName() == T("HSB_PANEL"))
					sipAll.append((Sip)ents[i]);
				if ( ents[i].typeDxfName() == "HSB_BEAMENT")	
					bmAll.append((Beam)ents[i]);
				if ( ents[i].typeDxfName() == "HSB_EOTSL")	
					tslAll.append((TslInst)ents[i]);
				if ( ents[i].typeDxfName() == "TEXT")
					entText.append( ents[i] );
				if ( ents[i].typeDxfName() == T("LWPOLYLINE"))
					entPlines.append( ents[i] );
				if ( ents[i].typeDxfName() ==  T("HSB_EFREE_DRILL"))
					entHSBTools.append( ents[i] );
				if ( ents[i].typeDxfName() ==  T("HATCH"))
					entPlines.append( ents[i] );
			}
//			if ( ents.length() == 0 )
//				eraseInstance();
			if ( sipAll.length() == 0 )
			{
				reportMessage("\nKein Panel gewaehlt, Makro wird geloescht!");
				eraseInstance();
			}
		}
	}
	if (  _Entity.length() < 1 && sipAll.length() < 1 )
		eraseInstance();
//---------------------------------------------------------------------------------------------- Ende -------- Auswahl Elemente ----------------------------------------------------------------------------------------------------
	if ( sErstellungsart == "Polylinien/Volumenkoerper" || sErstellungsart == "Master2Slave" )
	{
		for ( int a = 0; a < sipAll.length(); a++)
		{	
//		reportMessage ("\n Anzahl SIP: " + sipAll.length());
			Sip sipNow = sipAll[a];
			if ( sipAll.length() != 1 && a == 0)
				nTeilNummer = 1;
			sPreNummer = "" + nPreNummer; 					if ( sPreNummer.length() == 1 ) 		sPreNummer = "0" + nPreNummer;
			sLaufendeNummer = "" + nLaufendeNummer; 		if ( sLaufendeNummer.length() == 1 ) 	sLaufendeNummer = "0" + nLaufendeNummer;
			sTeilNummer = "" + nTeilNummer;					if ( sTeilNummer.length() == 1 )		sTeilNummer = "0" + nTeilNummer;
//			reportMessage("sBauteilbezeichnung:" + sBauteilbezeichnung + "<-");
			if ( sarElementType.find( sBauteilbezeichnung ) == TRUE )
			{
				nGruppenNamenNummer = sarElementType.find( sBauteilbezeichnung );
//				reportMessage("\nNummer des Namen im If Fall: " + nGruppenNamenNummer);
			}
			else
			{
//				reportMessage("\nBauteilBezeichnung:_"+ sBauteilbezeichnung+"_");
//					int nStelleImArray = sarElementTypeSat2Sip.find( sBauteilbezeichnung );
//					reportMessage("\nStelle im Array: " +nStelleImArray);
		// TH		if ( sarElementTypeTransSat2Sip.find( sBauteilbezeichnung ) >= 0)
				if ( sarElementType.find( sBauteilbezeichnung ) >= 0)
				{
//					reportMessage("\nNummer des Namen im Else Fall:" + nGruppenNamenNummer+"<-");
		// TH			int nStelleImArray = sarElementTypeTransSat2Sip.find( sBauteilbezeichnung );
//					reportMessage("\nStelle im Array: " +nStelleImArray);
		// TH			sBauteilbezeichnung = sarElementTypeTransSat2Sip[nStelleImArray];
					nGruppenNamenNummer = sarElementType.find( sBauteilbezeichnung );
//					reportMessage("  Nummer: " +nGruppenNamenNummer);
				}
				else
				{
					if ( sErstellungsart == "Master2Slave" && sBez != "Ja")
					{
						reportMessage("\n\nAchtung! Name des Bauteiles >"+ sBauteilbezeichnung +"< konnte keiner Gruppe zugeordnet werden!!");
						eraseInstance();
					}				
				}
			}
/*
			if (psLeerZeichen == "Ja")		
				if ( nTeilNummer != 0)
					sNameFull = "" + sPreNummer + "_" + sBauteilbezeichnung + " " + sLaufendeNummer + "_" + sTeilNummer;
				else
					sNameFull = "" + sPreNummer + "_" + sBauteilbezeichnung + " " + sLaufendeNummer;
			else
				if ( nTeilNummer != 0)
					sNameFull = "" + sPreNummer + "_" + sBauteilbezeichnung + "" + sLaufendeNummer + "_" + sTeilNummer;
				else
					sNameFull = "" + sPreNummer + "_" + sBauteilbezeichnung + "" + sLaufendeNummer;
					
*/					
			sLabel =  sNameFull.right(sNameFull.length()-(sPreNummer.length()+1));
//			reportMessage("\nLabelNow: " + sLabel);
			if ( sLabel.length() > (12+6) )																// Hier wird die maximale Anzahl von Zeichen kontroniert
			{
				reportNotice("\nAchtung! Die maximale Zeichenanzahl von 18 Zeichen wurde ueberschritten!\nBezeichnung kuerzen und Makro neu ausfuehren!");
				eraseInstance();
			}
// ---------------------------------------------------------------------------------------------------------------------------------------------Gruppennamen bestimmen----------------------------------------------------------------------
			Group grAllGroups[] = Group().allExistingGroups();
			Group grProGroup;
			String sNameGeplGruppe;
			if ( nTeilNummer !=  0 )
				sNameGeplGruppe = "" + sProjektName + "\\" + sPreNummer + "_" +  sarElementTypeForGroup[nGruppenNamenNummer] + "\\" + sBauteilbezeichnung + " " + sLaufendeNummer + "_" + sTeilNummer;
			else 
				sNameGeplGruppe = "" + sProjektName + "\\" + sPreNummer + "_" +  sarElementTypeForGroup[nGruppenNamenNummer] + "\\" + sBauteilbezeichnung + " " + sLaufendeNummer;
			Group grGeplGru;
			grGeplGru.setName( sNameGeplGruppe );
//			reportMessage("\ngeplante Gruppe: " +sNameGeplGruppe);
//																						Pruefung ob Gruppe bereits vorhanden
			for (int i = 0; i < grAllGroups.length(); i++)
			{
				if ( grAllGroups[i].name() == sNameGeplGruppe )
				{
					Entity entOutOfGroup[] = grAllGroups[i].collectEntities( TRUE, Sip(), _kAllSpaces);    // Entity statt Sip
					Group grExtender;
					int nZaehler = 0;
					int u = 0;
					while ( u == 0 )
					{
						nZaehler++;
						String sZaehler;
						if ( nZaehler < 10 )
							sZaehler = "0" + nZaehler;
						else
							sZaehler = "" + nZaehler;
						String sGrExtender = "" + sProjektName + "\\" + sPreNummer + "_" + sarElementTypeForGroup[nGruppenNamenNummer] + "\\" + "NoGroup_" + sZaehler;
						grExtender.setName( sGrExtender );
						int nUrspGruppeVorh = grExtender.bExists();
						if ( nUrspGruppeVorh == 0 )
							u = 1;
					}
					for( int t = 0; t < entOutOfGroup.length(); t++)
					{	
						String sNewLabel = "NoLabel_"+nZaehler;
						reportMessage("\nPanel mit Bezeichnung " + ((Sip)entOutOfGroup[t]).label() + " wurde zu " +sNewLabel);
						((Sip)entOutOfGroup[t]).setLabel(sNewLabel);
						grExtender.addEntity(entOutOfGroup[t], TRUE);
					}
					grExtender.dbCreate();
				}
			}
			Group grOldGroup[] = sipNow.groups();
			int nGrOldGroup = grOldGroup.length();
			if ( nGrOldGroup > 0 )
			{
				Group grGrToRename = grOldGroup[0] ;
				if ( nGrOldGroup > 1 )
				{
					String sGroupNameOld;
					for ( int h = 0; h < nGrOldGroup; h++ )
					{
						if ( grOldGroup[h].collectEntities(0, Sip(), 0).length() == 1)
							grGrToRename = grOldGroup[h];
					 	String sGroupNowName = grOldGroup[h];
						if ( h != (nGrOldGroup -1) )
							sGroupNameOld = sGroupNameOld + ", " + sGroupNowName;
						else
							sGroupNameOld = sGroupNameOld + " und " + sGroupNowName;
					}
					reportNotice ("\nAchtung! Element " + sLabel + " ist mehr als einer Gruppe zugeordnet!" + "\nGruppe " + sGroupNameOld + " kontrolieren und ggf löschen!!!");
				}
				else
					grGrToRename.dbRename(grGeplGru);
			}
			else
				grGeplGru.dbCreate();
//															Zuweisen der Elemente auf die Gruppen
			grGeplGru.addEntity(sipNow, TRUE);
			if ( psGruNuInLabel == "Ja")
				sipNow.setLabel(  sPreNummer + " " + sLabel );
			else
				sipNow.setLabel( sLabel );
			if ( nTeilNummer != U(0) && sipAll.length() != 1)
				nTeilNummer = nTeilNummer + 1;
			if ( entTSL.length() > 0 )								// wenn Macros vorhanden sind werden diese zu der Gruppe des Panels zugewiesen
				for (int g = 0; g < entTSL.length(); g++)
					grGeplGru.addEntity(entTSL[g], TRUE);
			if ( entHSBTools.length() > 0 )	
				for (int g = 0; g < entHSBTools.length(); g++)
					grGeplGru.addEntity(entHSBTools[g], TRUE);
			if ( bmAll.length() > 0 )									// wenn Beams in der Auswahl sind werden diese in die Gruppe 00_Dummies zugewiesen
			{
				Group grBeams = "" + sProjektName + "\\" + "Z_Dummies" + "\\" + sPreNummer + "_" +  sarElementTypeForGroup[nGruppenNamenNummer] ;
				if ( grBeams.bExists() == U(0))
					grBeams.dbCreate();
				for (int g = 0; g < bmAll.length(); g++)
				{
					Group grBeamsOld[] = bmAll[g].groups();
					grBeams.addEntity(bmAll[g], TRUE);
					for (int z = 0; z < grBeamsOld.length(); z++)
						if ( grBeamsOld[z].collectEntities(1, Entity(), 0).length() == 0)
							grBeamsOld[z].dbErase();
				}
			}
			if ( entPlines.length() > 0 ||  entText.length() > 0 || entHSBTools.length() > 0 )
			{
				Group grUrsprung;
				if ( nTeilNummer != 0 ) 
					grUrsprung.setName("" + sProjektName + "\\" + "Z_Ursprungszeichnung" + "\\"+ sPreNummer + "_" +  sarElementTypeForGroup[nGruppenNamenNummer] + "\\" +  sBauteilbezeichnung + " " + sLaufendeNummer + "_" + sTeilNummer);
				else
					grUrsprung.setName("" + sProjektName + "\\" + "Z_Ursprungszeichnung" + "\\"+ sPreNummer + "_" +  sarElementTypeForGroup[nGruppenNamenNummer] + "\\" +  sBauteilbezeichnung + " " + sLaufendeNummer);
				for (int g = 0; g < entPlines.length(); g++)
					grUrsprung.addEntity(entPlines[g], TRUE);
				for (int g = 0; g < entText.length(); g++)
					grUrsprung.addEntity(entText[g], TRUE);	
				for (int g = 0; g < entHSBTools.length(); g++)
					grUrsprung.addEntity(entHSBTools[g], TRUE);
			}
			if ( sVerglMitText == "Ja" && entText.length() > 0 )
			{
				reportNotice("\nKontrolle von Position: " + sLabel );
				int nFound;
				String sSipNowStyle = sipNow.style();
				String sSipNowStyleNew;
				if ( sSipNowStyle.left(1) == "_" )
					sSipNowStyle = sSipNowStyle.right(sSipNowStyle.length()-1);
				sSipNowStyle = sSipNowStyle.makeUpper();
				int nFindSpace = sSipNowStyle.find( " " , 0 );
				if ( nFindSpace > 0 )
					for ( int u = 0; u < sSipNowStyle.length(); u++)
						if ( String( sSipNowStyle.getAt(u) ) != " " )
							if ( u == 3 && String( sSipNowStyle.getAt(u) ) == "0" || u == 4 && String( sSipNowStyle.getAt(u) ) == "0")
							{	continue;}
							else
								sSipNowStyleNew = sSipNowStyleNew + "" + sSipNowStyle.getAt(u);
				for ( int g = 0; g < entText.length(); g++)
				{
					String sTextNow = entText[g].getAutoPropertyMap().getString("Text");
					if ( 	sTextNow.left(3) == "CLT" )
					{
						String sTextNew;
						sTextNow = sTextNow.makeUpper();
						for ( int u = 0; u < sTextNow.length(); u++)
							if ( String(sTextNow.getAt(u)) != " " )
								sTextNew = sTextNew + "" + sTextNow.getAt(u);
						if ( sTextNew == sSipNowStyleNew )
							nFound = 1;
					}
				}
				if ( nFound == 0 )
				{	
					reportNotice(" --> nicht erfolgreich!!! Paneel wird rot gefaerbt");
					sipNow.setColor(1);
				}
				else 
					reportNotice(" --> erfolgreich!");
			}
		}
		if ( sErstellungsart != "Master2Slave" )
		{
			Map mapMomWerte;
			mapMomWerte.setString( "Label" , sLabel );
			mapMomWerte.setString( "Erstellungsart" , sErstellungsart );
			mapMomWerte.setString( "Bauteilbezeichnung" , sBauteilbezeichnung );
			mapMomWerte.setString( "TeilNummerInUse" , sTeilNummerInUse );
			mapMomWerte.setString( "Sonderbezeichnung", sBez );
			mapMomWerte.setString( "KontrolleName", sVerglMitText);
			mapMomWerte.setInt( "LaufendeNummer" , nLaufendeNummer );
			mapMomWerte.setInt( "TeilNummer" , nTeilNummer );
			mapMomWerte.setInt( "GruppenNummer" , nPreNummer );
			mapMomWerte.writeToXmlFile(sCutPath + "" + sFileName + ".mcrxml");
		}
	}
	return;
}
eraseInstance();


























#End
#BeginThumbnail




















#End
