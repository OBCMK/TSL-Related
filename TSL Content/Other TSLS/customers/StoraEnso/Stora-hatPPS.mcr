#Version 8
#BeginDescription
speichert die Projektdaten eines Projektes in das Submap des Elementes.
speichert den Handle des Obkjektes und den Namen des PBA-Produktes in das Submap.
Gleichzeitig wird der PBA Typ in das Materialfeld geschrieben.

Im Auswahlfeld die Eigenschaften der Elemente waehlen, Elemente auswaehlen und bestaetigen.
Achtung! Bei unterschiedlichen Eigenschaften das Makro erneut ausfuehren!
Version 3.00   christian.kriegl@storaenso.com   20.10.2009  Sicht- und Verladeseiten werden definiert!
Version 2.10   christian.kriegl@storaenso.com   03.12.2008  Kontrolle der Laenge/Breite/Hoehe (alles sollte groesser als 5mm sein) 
Version 2.06   christian.kriegl@storaenso.com   01.12.2008   Abfrage ob die Paneele schon beschriftet sind
Version 2.05   christian.kriegl@storaenso.com   14.10.2008   Leerzeichen am Anfang des Namens wird geloescht
Version 2.03   christian.kriegl@storaenso.com   08.09.2008   Gewicht von 550kg/m2 auf 450kg/m2 umgestellt
Version 2.02   christian.kriegl@storaenso.com   08.09.2008   Diverse kleine Verbesserungen.
Version 2.01   christian.kriegl@storaenso.com   08.09.2008   Feld geschliffen auf JA gestellt, Bemassungsstil entfernt
Version 2.00   christian.kriegl@storaenso.com   28.08.2008   unnoetige Daten werden nicht mehr ins Submap geschrieben
Version 1.98   christian.kriegl@storaenso.com   25.07.2008   Projektname wird ohne - ins Bemerkunsfeld geschrieben.
Version 1.97   christian.kriegl@storaenso.com   17.06.2008   SIPS mit beiseitiger Sicht werden als BVI in die Submap geschrieben.
Version 1.96   christian.kriegl@storaenso.com   04.06.2008   Kürzel des Projektes wird vor den Elementnamen geschrieben, erste drei Buchstaben werden vorgeschlagen.
Version 1.95   christian.kriegl@storaenso.com   09.04.2008   Moeglichkeit von BVI vorhanden, PPS bekommt nur VI geschrieben, in Material steht aber BVI für Excel und Nesting notwendig
Version 1.9   christian.kriegl@storaenso.com   28.03.2008   Aenderung von S10 auc C24 & BVH-Name wird in die Comments geschrieben 
Version 1.81   christian.kriegl@storaenso.com   22.01.2008   Label wird nicht automatisch aus L1 & SL zusammengefasst, nur wenn im Sublabel etwas drin steht. 
Version 1.8   christian.kriegl@storaenso.com   22.01.2008   Label wird in den Namen geschrieben um auf der PBA lesbar zu sein. Sublabel wird ins Label integriert und auf "" gestellt.
Version 1.7   christian.kriegl@storaenso.com   21.01.2008   Gewicht wird in das Submap geschrieben
Version 1.6   christian.kriegl@storaenso.com   16.01.2008   Quadratmeter wird ins Sublabel2 geschrieben
Version 1.5   christian.kriegl@storaenso.com   08.01.2008   Anpassungen
Version 1.4   christian.kriegl@storaenso.com   08.01.2008   Type angepasst fuer PBA
Version 1.3   christian.kriegl@storaenso.com   08.01.2008   Andere Werte zum Sub.Map hinzugefuegt.
Version 1.1   christian.kriegl@storaenso.com   19.12.2007   das Handle vom Ursprungssip wird mit uebergeben
Version 1.0   th@hsbCAD.de   04.12.2007

























#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 2
#MinorVersion 6
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	String sArNY[] = { T("No"), T("Yes")};
	String sarJN[] = { "Ja" , "Nein" };
	String sarANJvis[] = { "Auswählen" , "Nein" , "Ja", "Ja-beidseitig" };
	String sarNJ[] = { "Nein" , "Ja" };
	String sarANJ[] = { "Auswählen" , "Nein" , "Ja" };
	String sarTimberTypeOutput[] = { "WW", "WW", "LA", "KI", "DF" };
	String sarTimberType[]= { "Fichte" , "Tanne", "Lärche", "Kiefer", "Douglasie" };
	String sarQualityType[]= { "C24" , "C16", "S10", "S07" };
	String sarQualitySide[] = { "NVI", "VI" };
	String sarLoadingSide[] = {  "Egal", "Referenzseite", "Gegenseite" };
	PropString psVisible(0, sarANJvis, "Sichtqualität");
	PropString psTimberType(1, sarTimberType, "Holzart");
	psTimberType.setDescription("Bei Fichte und Tanne sind 450kg pro Netto-m³ , bei Lärche und Kiefer sind 500kg pro Netto-m³ hinterlegt");
	PropString psTimberQuality(2, sarQualityType, "Festigkeitsklasse");
	PropString psSand(3, sarJN, "Oberfläche geschliffen");
	String sProjektName = projectName();
//	PropString psCustomPrefix(5, "", "Prefix");
	
	PropString psTrennlinie(10, "-----------------------------", "----------------------------------------------------------------------------");
	psTrennlinie.setReadOnly(TRUE);
	PropString psOpposite (20, sarQualitySide, "Gegenseite" );
	PropString psReference (21, sarQualitySide, "Referenzseite" );
	PropString psLoadingside ( 25, sarLoadingSide, "Seite bei Verladung unten" );
	
	int nKgProM3;
// on insert
	if (_bOnInsert)
	{
		showDialog(T("|_Default|")); 
		if ( psVisible == "Ja-beidseitig" && psReference == "NVI" || psVisible == "Ja-beidseitig" && psOpposite == "NVI" )
		{
			reportMessage("\nBeide Seiten auf Sichtqualitaet geaendert!");
			psReference.set("VI");
			psOpposite.set("VI");
		}
		if ( psVisible == "Ja" && psReference == "NVI" && psOpposite == "NVI" )
		{
			reportNotice("\nAchtung! Eine Seite als Sichtseite auswaehlen!!");
			eraseInstance();
		}	
		if ( psVisible == "Auswählen" )
		{
			reportNotice("\nRICHTIGE AUSWAHL TREFFEN!\nMakro wird geloescht, neu ausfuehren!\nDie Sichtqualitaet wurde nicht gewaehlt!");
			eraseInstance();
		}
		PrEntity ssE("Panele auswaehlen", Sip());
		Entity ents[0];
		if (ssE.go())
			ents= ssE.set();
		int nCnt;
//																		********** Start Gewichtsbestimmung ************
	if ( psTimberType == "Fichte" || psTimberType == "Tanne")
		nKgProM3 = U(450);
	else
		if ( psTimberType == "Lärche" || psTimberType == "Kiefer" )
			nKgProM3 = U(480);
		else
			nKgProM3 = U(500);	
//																		********** Ende Gewichtsbestimmung ************
		for (int i = 0; i < ents.length(); i++)
		{
			GenBeam gb= (GenBeam) ents[i];
			Sip sipNow = (Sip) ents[i];
//			if (gb.bIsValid());
			// continue;
			// read submap
			Map mapSub = gb.subMap("hatPPS");
			String sHandleNow = ents[i].handle();
//			CoordSys csSip = ents[i].coordSys();
			Point3d ptSip = sipNow.ptCen();
			Vector3d vXS = sipNow.vecX();
			Vector3d vYS = sipNow.vecY();
			Vector3d vZS = sipNow.vecZ();
//			vXS.vis(ptSip);vYS.vis(ptSip);vZS.vis(ptSip);
			String sLabel = sipNow.label();
			if ( sLabel == "" || sLabel == " " || sLabel == "  ")
			{
				reportNotice("\n\n\nAchtung!\n\nZuerst die Paneele beschriften, dann erst das hat-PPS-Makro einsetzen!!!");
				eraseInstance();
			}
			int nSipNowNumber = sipNow.posnum();
			Body bdSipNow = ents[i].realBody();			
			double dLaenge = bdSipNow.lengthInDirection(vYS);
			double dBreite = bdSipNow.lengthInDirection(vXS);
			double dHoehe = bdSipNow.lengthInDirection(vZS);
			double dVolumeNetto = bdSipNow.volume();
			if ( dLaenge < 5 || dBreite < 5 || dHoehe < 5 )
			{
				reportNotice("\n\n\nAchtung!!!\nBauteil  " + sLabel + "  mit der HSB-Output-Nummer:  " + nSipNowNumber 
				+ "  hat etweder eine Laenge, Breite oder Hoehe die kleiner als 5mm ist!\nLaenge: " + dLaenge + " Breite: " + dBreite + " Hoehe: " + dHoehe 
				+ "\nPaneel kontrollieren, richtig stellen und dann Makro neu ausfuehren!");
				eraseInstance();
			}
			double dAreaNetto = dVolumeNetto / dHoehe;	
			double dVolumeBrutto = dLaenge*dBreite*dHoehe;
			double dAreaBrutto = dLaenge*dBreite;	
//	Bezeichnung des Sips bestimmen ( Zuerst mit Label und Sublabel, und dann mit der ElementNummer [ bei ADT Waenden ])       // Nicht mehr notwendig!!!!!
			int d = 1;
			while ( d != 10 )
				if ( sLabel.left(1) == " " )
					sLabel = sLabel.right(sLabel.length()-1);
				else
					d = 10;
			sipNow.setLabel(sLabel);
//*************************************************************************  Name wird in die Comments geschrieben **********************************************************
			String sProjektName =  sProjektName; 
			String sProNaLine = "" + sProjektName;
			sipNow.setInformation( sProNaLine );
// 			Style des Sips bestimmen (Anhand des HSB-Styles und der Auswahl des Benutzers)
			String sHSBStyle = sipNow.style();
			if ( sHSBStyle.left(1) == "_")
				sHSBStyle= sHSBStyle.right(sHSBStyle.length()-1);
//************************************************************************ Anfang Block zum Finden des PBA Produktes ********************************************************
			String sPBA1, sPBA2, sPBA3, sPBA4, sPBA5, sPBA6, sPBA7;
			sPBA1 = sHSBStyle.left(3);
			sPBA2 = (sHSBStyle.right( sHSBStyle.length()-4) ).left(3);
			if (sPBA2.left(1) == "0") 	sPBA2 = sPBA2.right(2);
			if ( psVisible == "Ja" )		sPBA3 = "VI";
			if ( psVisible == "Nein" )	sPBA3 = "NVI";
			if ( psVisible == "Ja-beidseitig" )	sPBA3 = "BVI";
			sPBA4 = (sHSBStyle.right(sHSBStyle.length()-8)).makeUpper();
			int nVergl = sarTimberType.find(psTimberType);
			sPBA5 = sarTimberTypeOutput[nVergl];
			sPBA6 = psTimberQuality;
			if ( psSand == "Ja" )		sPBA7 = "SAN";
			if ( psSand == "Nein" )		sPBA7 = "NSAN";
			String sStyle = "" + sPBA1+ " " + sPBA2 + " " + sPBA3 + " " + sPBA4 + " " + sPBA5 + " " + sPBA6 + " " + sPBA7;
			sipNow.setMaterial( sStyle );
			sipNow.setSubLabel2( dAreaNetto / 1000000 );										// schreibt die Nettofläche ins Sublabel2 für die Excellisten
			double dGewicht = dVolumeNetto * nKgProM3 / 1000000000;
//************************************************************************ Ende Block zum Finden des PBA Produktes *********************************************************

//************************************************************************ Anfang Umbenennen des Namens in das Label  *********************************************************
			String sSipName = sipNow.name();
			String sSipArt;
			sSipArt = "";									// hier könnte eine Abfrage gesetzt werden um auf der PBA unterscheiden zu können welche Art von Teil das ist.
			String sNewSipName = sSipArt + "" + sLabel;
			sipNow.setName(sNewSipName) ;
//************************************************************************ Ende Umbenennen des Namens in das Label  *********************************************************

			// write submap
//			mapSub.setString("projectCity",projectCity());
			mapSub.setString("projectComment",projectComment());
			mapSub.setString("projectName",projectName());					// eigentlich nicht notwendig aber zum Wiederfinden besser
			mapSub.setString("HSB-OutputNummer", nSipNowNumber);		// eigentlich auch nicht notwendig aber zum Wiederfinden noch besser
//			mapSub.setString("projectNumber",projectNumber());
//			mapSub.setString("projectRevision",projectRevision());
//			mapSub.setString("projectStreet",projectStreet());
//			mapSub.setString("projectUser",projectUser());
			mapSub.setString("handle",sHandleNow);
			mapSub.setString("HandleUrsprung",sHandleNow);
			mapSub.setDouble("NETAREA", dAreaNetto);
			mapSub.setDouble("VOLUME", dVolumeNetto);
//			mapSub.setDouble("BRUAREA", dAreaBrutto);
//			mapSub.setDouble("BVOLUME", dVolumeBrutto);
			mapSub.setDouble("Laenge", dLaenge);
			mapSub.setDouble("Breite", dBreite);
//			mapSub.setDouble("Hoehe", dHoehe);
			mapSub.setDouble("Gewicht", dGewicht);
			mapSub.setString("label", sLabel );
			mapSub.setString("style", sStyle);
			gb.setSubMap("hatPPS", mapSub);
			nCnt++;
			
			Map mapSubProperties = gb.subMap( "SipProperties" );
			mapSubProperties.setString( "ProjektName", projectName() );
			mapSubProperties.setString( "SurfaceReference", psReference );
			mapSubProperties.setString( "SurfaceOpposite", psOpposite );
			mapSubProperties.setString( "LoadingSide", psLoadingside );
			gb.setSubMap("SipProperties", mapSubProperties);
						
		}
		reportNotice("\n\n*****************************************************************" + 
		"\n" + T("|The following project data was used to create the hatPPSsubmap of|") + " " + nCnt + " " + T("|Sips|") + "\n" + 
		"\n   " + T("|Project Number|") + ": " + projectNumber() +
		"\n   " + T("|Project Name|") + ": " + projectName() + 	
		"\n   " + T("|Project Comment|") +  ": " + projectComment() + 	
		"\n   " + T("|Project Street|") + ": " + projectStreet() + 	
		"\n   " + T("|Project City|") + ": " + projectCity() + 
		"\n   " + T("|Project Revision|") + ": " + projectRevision() + 
		"\n   " + T("|Project User|") + ": " + projectUser() +
		"\n*****************************************************************"+
		"\n--------------------------------------------------------------------------------------------------"+
		"\n  Bei den Elementen wurde Sichtqualitaet gewaehlt: " + psVisible +
		"\n  Referenzseite wird in " + psReference + " ausgefuehrt"+
		"\n  Gegenseite wird in " + psOpposite + " ausgefuehrt" +
		"\n  Bei Verladung unten: " + psLoadingside +

		" ");
		eraseInstance();
		return;
	}	
//end on insert________________________________________________________________________________
























#End
#BeginThumbnail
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
BL4B,EX\\[(;?(-OD?N-0`4`%`!0`4`%`!0`4`%`!0!__V0``
`
























#End
