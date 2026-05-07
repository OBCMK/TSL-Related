#Version 8
#BeginDescription
Wandelt Staebe inklusive Bearbeitungen in Sips um.

Version 0.36  09.09.2009   Christian.Kriegl@gmail.com     kleine Verbesserungen&Fehler bei TeilNummern korrigiert
Version 0.35  08.09.2009   Christian.Kriegl@gmail.com     Version von Pichlmayer (Z-Achsenkontrolle)
Version 0.30  17.07.2009   Christian.Kriegl@gmail.com
Version 0.20  04.05.2009   Christian.Kriegl@gmail.com
Version 0.10  01.09.2008   Christian.Kriegl@gmail.com
Version 0.00  01.09.2008   Christian.Kriegl@gmail.com











#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
//eraseInstance();
Unit ( 1, "mm");
Display dpBlack(0);
String sPath = dwgFullName();
String sFileName = dwgName();
String sCutPath = sPath.left(int(sPath.length()) - int (sFileName.length()+U(4)));

String sarNY[] = { "Nein", "Ja" };
String sarYN[] = { "Ja", "Nein" };

String sarFirma[] = { "DMH", "MAK-Name1", "MAK-Name2"};
PropString psFirma ( 10, sarFirma, "Name der Firma waehlen");

PropString psSipBeschriften ( 15, sarYN, "Beschriften des erstellten Paneels?");

PropString psSipDummiesErzeugen ( 19, sarYN, "Dummies erzeugen?");

String strDMHSeperator ="-";
int nDMHAnzahlWoerter = U(6);

String strGlobalGruppenNummer;
String strGlobalGruppenName;
String strGlobalVariablesInUse;
//String strLaengsOrQuer;

Beam bmarBeams[0]; 
Entity entarSolids[0];
Entity entarFoundText[0];
int nToWeBeBoVe = 100; 											// Tolleranzwert fuer den Vergleich zwischen Body und Beam bei der Umwandlung



psFirma.setReadOnly(TRUE);
psSipBeschriften.setReadOnly(TRUE);
psSipDummiesErzeugen.setReadOnly(TRUE);

setExecutionLoops(0);
if ( _bOnInsert)
{
	PrEntity ssE("\nZu verwendende Objekte waehlen:", Entity());
	if (ssE.go())
	{
		Entity ents[0];
		ents = ssE.set();
		if ( ents.length() == 0)
			eraseInstance();
		for (int i = 0; i < ents.length(); i++ ) 
		{
			if ( ents[i].typeDxfName() == "HSB_BEAMENT")
				_Beam.append( (Beam)ents[i] );
			if ( ents[i].typeDxfName() == "3DSOLID" || ents[i].typeDxfName() == "TEXT" )
				_Entity.append(ents[i]);
		}
	}
}
bmarBeams.append(_Beam);
for ( int i = 0; i < _Entity.length(); i++)
{
	if ( _Entity[i].typeDxfName() == "3DSOLID" )
		entarSolids.append(_Entity[i]);
	if ( _Entity[i].typeDxfName() == "TEXT" )
		entarFoundText.append(_Entity[i]);
}

int nAnzahlBeams, nAnzahlSolids, nAnzahlText;
nAnzahlBeams = bmarBeams.length();
nAnzahlSolids = entarSolids.length();
nAnzahlText = entarFoundText.length();
//reportMessage("\n\nEs wurden "+nAnzahlSolids+" Volumenkoerper, "+nAnzahlBeams+" Staebe und " + nAnzahlText + " Text gewaehlt!");
//																								Sipstyles in ein Map mit den einzelnen Eigenschaften schreiben
String strarAllSipStyles[] = SipStyle().getAllEntryNames();
if (strarAllSipStyles.length() < 2)
{
	reportError("\n\n\nMakro in der Vorlagezeichnung mit SipStyles ausfuehren");
	eraseInstance();
}
Map mapAllSipStyles;
int nZaehlerSipStyles;
for ( int i = 0; i < strarAllSipStyles.length(); i++)
{
	Map mapSipNow;
	String strSipNowName = strarAllSipStyles[i];
	String strSipGrain = "Laengs";
	if ( strSipNowName.left(1) == "_")
	{
		strSipNowName = strSipNowName.right(strSipNowName.length()-1);
		strSipGrain = "Quer";
	}
	mapSipNow.setString("SipStyleName", strarAllSipStyles[i]);
	mapSipNow.setString("SipName", strSipNowName);
	mapSipNow.setString("SipGrain", strSipGrain);
	mapSipNow.setInt("Schichten", SipStyle(""+strarAllSipStyles[i]).numSipComponents());
	mapSipNow.setDouble("Staerke", SipStyle(""+strarAllSipStyles[i]).dThickness());
	mapAllSipStyles.setMap(nZaehlerSipStyles, mapSipNow);
	nZaehlerSipStyles++;
}
mapAllSipStyles.setInt("AnzahlSipStyles", nZaehlerSipStyles);
mapAllSipStyles.writeToXmlFile(sCutPath + "MapOfAllSipStyles.xml");

//																								Umwandeln in Beam, analysieren, weitergeben, Sip erzeugen
if ( nAnzahlSolids > 0 )
{
	for ( int i = 0; i < nAnzahlSolids; i++ )
	{     
		Beam bm2convert;
		Beam bmarDummies[0];
		Body bd2convert = entarSolids[i].realBody();
		bm2convert.dbCreate( bd2convert );
		double dVolumeBody = bd2convert.volume();
		double dVolumeBeam = bm2convert.realBody().volume();

/*		if (  dVolumeBeam > (dVolumeBody + nToWeBeBoVe) || dVolumeBeam < (dVolumeBody - nToWeBeBoVe)) 		// Vergleich des Volumens nach dem Convert
		{
			reportNotice("\n\nAchtung!\nBody konnte nicht fehlerfrei konvertiert werden! Body wird rot gefaerbt!");
			reportNotice("\nVolumen Body: "+ dVolumeBody + " Volumen Beam: "+dVolumeBody+".");
			entarSolids[i].setColor(1);
		}
*/
//		Quader qdrBeam = bm2convert.quader(TRUE);
//Vectoren und max Laenge, Breite und Hohe ausrechnen
		Vector3d vecXBm = bm2convert.vecX();
			vecXBm.normalize();
		Vector3d vecYBm = bm2convert.vecY();
			vecYBm.normalize();
		Vector3d vecZBm = bm2convert.vecZ();
			vecZBm.normalize();
		Point3d ptCenBm = bm2convert.ptCen();
		double dBmLength = bm2convert.solidLength();
		double dBmWidth = bm2convert.solidWidth();
		double dBmHeight = bm2convert.solidHeight();
		String strQuerOderLaengs;
		if ( dBmHeight > dBmWidth )											// gleichdrehen der Y und Z Achsen da diese bei mehreren Versuchen unterschiedlich kommen
		{
			double dZW = dBmHeight;
			dBmHeight = dBmWidth;
			dBmWidth = dZW;
			Vector3d vecZW = vecYBm;
			vecYBm = vecZBm;
			vecZBm = vecZW;
		}
/*		if ( dBmLength < dBmWidth )
		{
			double dZW = dBmLength;
			dBmLength = dBmWidth;
			dBmWidth = dZW;
			Vector3d vecZW = vecXBm;
			vecXBm = vecYBm;
			vecYBm = vecZW;
		}
*/
																			// drehen der X, Y und Z Vektoren damit diese nie negativ zum WKS sind.
		// gehoert noch geschrieben
		double dXAusrichtung = sign(vecXBm.Z());
//		reportMessage("\nAusrichtung X: " + dXAusrichtung);		
		double dYAusrichtung = sign(vecYBm.Z());
//		reportMessage("\nAusrichtung Y: " + dYAusrichtung);
		if ( dXAusrichtung == U(-1) )
			vecXBm = vecXBm * -1;
		if ( dYAusrichtung == U(-1) )
			vecYBm = vecYBm * -1;
		if ( vecZBm.dotProduct(_ZW) < 1)
		{
//			reportMessage("\nVector Z: " + vecZBm.dotProduct(_ZW));			
			vecZBm = vecZBm*-1;
		}
		Point3d ptNullBm = ptCenBm - vecXBm*(dBmLength/2) - vecYBm*(dBmWidth/2) - vecZBm*(dBmHeight/2);   // Punkt im Eck des Beams
//		ptNullBm.vis(1);
//		vecXBm.vis(ptNullBm,2);	
//		vecYBm.vis(ptNullBm,2);	
//		vecZBm.vis(ptNullBm,2);	
		PLine plTSL(vecZBm), plTSL2(vecYBm), plTSL3(vecXBm); int nA=U(20);										// momentane Hilfe als Griffpunkt fürs TSL spaeter eraseInstance
			plTSL.addVertex(ptNullBm-vecXBm*nA-vecYBm*nA);		plTSL.addVertex(ptNullBm-vecXBm*nA+vecYBm*nA);		plTSL.addVertex(ptNullBm+vecXBm*nA+vecYBm*nA);		plTSL.addVertex(ptNullBm+vecXBm*nA-vecYBm*nA);	plTSL.close();
			plTSL2.addVertex(ptNullBm-vecXBm*nA-vecZBm*nA);		plTSL2.addVertex(ptNullBm-vecXBm*nA+vecZBm*nA);		plTSL2.addVertex(ptNullBm+vecXBm*nA+vecZBm*nA);		plTSL2.addVertex(ptNullBm+vecXBm*nA-vecZBm*nA);	plTSL2.close();
			plTSL3.addVertex(ptNullBm-vecYBm*nA-vecZBm*nA);		plTSL3.addVertex(ptNullBm-vecYBm*nA+vecZBm*nA);		plTSL3.addVertex(ptNullBm+vecYBm*nA+vecZBm*nA);	plTSL3.addVertex(ptNullBm+vecYBm*nA-vecZBm*nA);	plTSL3.close();
		dpBlack.draw(plTSL);	dpBlack.draw(plTSL2);	dpBlack.draw(plTSL3);
//																							Umriss des Bauteiles finden
		Plane plLineSeg(ptNullBm, vecZBm);
		PlaneProfile ppBody = bd2convert.shadowProfile(plLineSeg);
//		ppBody.vis(10);
		vecZBm.normalize();
//		if ( ( vecZBm.dotProduct( _ZW) ) > 1 )
//			vecZBm = vecZBm*-1;
		PLine plUmriss ( vecZBm );
		PLine plarOpenings[0];
		PLine plarAllRings[] = ppBody.allRings();
		int nAnzahlRings = plarAllRings.length();
//		reportMessage("\nAnzahl der Polylinien: " + nAnzahlRings);
		double dBigestAreaPLine;
		for ( int j=0; j < nAnzahlRings; j++)
		{
			double dAreaPLineNow = plarAllRings[j].area();
			if ( j == 0)
			{
				plUmriss = plarAllRings[j];
				plUmriss.setNormal(vecZBm);
				dBigestAreaPLine = dAreaPLineNow;
			}	
			else
			{
				if ( dBigestAreaPLine < dAreaPLineNow )
				{
					plarOpenings.append(plUmriss);
					plUmriss = plarAllRings[j];
					dBigestAreaPLine = dAreaPLineNow;
				}
				else
					plarOpenings.append(plarAllRings[j]);
			}
		}
//		plUmriss.vis(12);
//		for ( int j = 0; j < plarOpenings.length(); j++)
//			plarOpenings[j].vis(5);
//																	Text im Body finden
//   --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
		String strTextSipTyp, strTextSipStyleManagerTyp;
		String strSipNummer, strSipTeilNummer, strSipGruppe, strSipQuali, strTextSipGrain, strSipTimberTyp, strSipFestigkeit, strSipSan;
		String strSipGruppenNummer;
		int nAnzahlGueltigerTextInSip;
		int nSipNummer, nSipTeilNummer, nSipGruppenNummer;
		for( int j = 0; j < nAnzahlText; j++)
		{
//			reportMessage("\nAnzahl Text: " + nAnzahlText);
			Body bdEnvelopeConvert = bm2convert.envelopeBody();
//			Body bdNow;
			Point3d ptarText[] = entarFoundText[j].gripPoints();
			Vector3d vecXTextBd = vecXBm;
			if ( psFirma == "DMH")
			{
				Vector3d vecXNow (ptarText[1] - ptarText[0]);
				vecXTextBd = vecXNow;
				vecXTextBd.normalize();
//				ptarText[0].vis(0);	ptarText[1].vis(0);
			}
			Body bdText (ptarText[0], vecXTextBd*10, vecYBm*1, vecZBm*1);
//			bdText.vis(4);
			String strarTextNow[0];
			if ( bdEnvelopeConvert.hasIntersection(bdText) == TRUE || nAnzahlText == 1 )
			{
				String strTextNow = entarFoundText[j].getAutoPropertyMap().getString("Text") ;
//				reportMessage("\n\nstrTextNow: " +strTextNow+ "\n");
				String strTextNowNew, strSeperator;
				int nSeperatorCounter, nFoundAnzahlWoerter;
//				reportMessage("\nText mit Kontakt: "+strTextNow);
				if ( psFirma == "DMH")	strSeperator = strDMHSeperator;
				for ( int k=0; k < strTextNow.length(); k++)
				{
					String	strNow = (strTextNow.left(k+1)).right(1);
				 	if (  strNow == strSeperator )
					{
						strTextNowNew = strTextNowNew+""+ strNow;
						nSeperatorCounter++;
					}
					else															// Hier werden die Umlaute rausgefiltert und ersetzt ( Etiketendrucker verweigert sonst )
					{	if ( strNow == "ä" || strNow == "Ä" )						strTextNowNew = strTextNowNew+"ae";
						else 	if ( strNow == "ö" || strNow == "Ö" )				strTextNowNew = strTextNowNew+"oe";
								else 	if ( strNow == "ü" || strNow == "Ü" )		strTextNowNew = strTextNowNew+"ue";
										else 	if ( strNow == "ß" )					strTextNowNew = strTextNowNew+"ss";
												else 								strTextNowNew = strTextNowNew+""+ strNow;
					}
				}
				
//				reportMessage("\n\n strTextNowNew: " + strTextNowNew);
				int nHaveToWords;
				if ( psFirma == "DMH" )
					nHaveToWords = nDMHAnzahlWoerter;
				nFoundAnzahlWoerter = nSeperatorCounter+1;
				if ( nFoundAnzahlWoerter ==  nHaveToWords )
					nAnzahlGueltigerTextInSip++;
//				reportMessage("\nAnzahl Woerter: " +nFoundAnzahlWoerter);
				for ( int k=0; k < nFoundAnzahlWoerter; k++)
					strarTextNow.append(strTextNowNew.token(k, strSeperator));
//				for ( int k=0; k < strarTextNow.length(); k++)
//					reportMessage("\nText: " + strarTextNow[k]);
//				reportMessage("\nAnzahl Woerter im Array: " + strarTextNow.length());
			}
//			reportMessage("\nAnzahl gueltiger Text: " + nAnzahlGueltigerTextInSip);
			if ( nAnzahlGueltigerTextInSip != 1 && j == nAnzahlText-1 )
			{
				//reportNotice("\nAchtung!\n\nEs wurde kein korrekter Text oder mehrere Texte gefunden, Ergebnis nicht eindeutig, bitte kontrollieren!\nSAT-Element wird blau gefärbt!");
				//entarSolids[i].setColor(5);
				if ( psFirma == "DMH" && strarTextNow.length() == 2)
				{
//					reportMessage("\nText1: " + strarTextNow[0] +"Text2: " + strarTextNow[1]);
					String strarLoQ[] = { "Laengs", "Quer", "gezeichnet" };
					String sarElementType[]= {	
													"Auswaehlen" , "Wand EG" , "Wand OG", "Wand DG", "Decke EG", 
													"Decke OG" , "Decke DG" , "Dach" ,  "Wand KG", "Decke KG" , "Decke OG2",
													"Treppe" , "Sonderbauteil", "Restplatte", "Sonderbezeichnung"	
												};
												

					strSipNummer = strarTextNow[0];
					strSipTeilNummer = strarTextNow[1];
//					reportMessage("\nTeilNummer: " + strSipTeilNummer );
					PropString psSipGruppe (22, sarElementType, T("GruppenNamen"));	
//					PropString psGraindirection ( 25, strarLoQ, "Laengs oder Quer");
//					PropString psTextSipTyp
//					PropString psSipQuali
//					PropString psFestigkeit
//					PropString psSan
					PropString psSipGruppenNummer (21, 00, "Nummer vor Bauteilbezeichnung");
					PropString psBtBezSonder(23, "", "Bezeichnung eingeben");
					if ( psBtBezSonder != "" )
						psSipGruppe.set(psBtBezSonder);
					showDialogOnce();

					strTextSipTyp = "leer";
					strSipGruppe = psSipGruppe;
					strSipGruppenNummer = psSipGruppenNummer;
					if ( psBtBezSonder != "" )
						strSipGruppe = psBtBezSonder;
//					strLaengsOrQuer = psGraindirection;
					strGlobalGruppenNummer = strSipGruppenNummer;
					strGlobalGruppenName = strSipGruppe;
					strGlobalVariablesInUse = "Ja";				
//					reportMessage("\nSipNummer: " +strSipNummer );
				}
				if ( strGlobalVariablesInUse == "Ja")
				{
					strSipGruppe =strGlobalGruppenName;
					strSipGruppenNummer=strGlobalGruppenNummer;
//					reportMessage("\nGruppenName: " + strSipGruppe);
//					reportMessage("\nGruppenNummer: " + strSipGruppenNummer);
				}
//				psSipGruppe.setReadOnly(TRUE);
//				psGruppenNummer.setReadOnly(TRUE);
//				psBtBezSonder.setReadOnly(TRUE);
			}
			if ( psFirma == "DMH" && strarTextNow.length() > 3 )
			{	

//				reportMessage("\nDurchlauf Text: " +strarTextNow.length());
//				for (int l=0; l < strarTextNow.length(); l++)
//					reportMessage("\nText: "+strarTextNow[l]);
				
				if (strarTextNow.length() < 3)
				{
					reportMessage("\nText zu kurz");
					eraseInstance();
				}
				strTextSipTyp = strarTextNow[4];
//				reportMessage("\nText: "+strTextSipTyp);
				strSipNummer = strarTextNow[0];
				strSipTeilNummer = strarTextNow[1];
				if ( strarTextNow[3].left(2).right(1) == " " )
					strSipGruppe = strarTextNow[3].right(strarTextNow[3].length()-2);
				if ( strarTextNow[3].left(3).right(1) == " " )
					strSipGruppe = strarTextNow[3].right(strarTextNow[3].length()-3);
				if ( strarTextNow[3].left(4).right(1) == " " )
					strSipGruppe = strarTextNow[3].right(strarTextNow[3].length()-4);
//				reportMessage("\nGruppenName: " +strSipGruppe);
//				reportMessage("\ndrittes Wort: "+ strarTextNow[3]);
				strSipQuali = strarTextNow[2];
				strTextSipGrain = strarTextNow[5].left(5).right(1);
				strSipTimberTyp = strarTextNow[5].left(8).right(2);
				strSipFestigkeit = strarTextNow[5].left(12).right(3);
				strSipSan = strarTextNow[5].right(3);
				int nEin, nZehn, nHdt, nTsd;
//				String strSipGruppenNummer;
				strSipGruppenNummer = strarTextNow[3].left(3); 
	
				if ( strSipGruppenNummer.right(1) == " " )
					strSipGruppenNummer = strarTextNow[3].left(2);
//				if ( strSipNummer.length() > 4 || strSipTeilNummer.length() > 4 ) 
//					reportNotice("\n\nAchtung! Beschriftung hat mehr als 4 Stellen und wird deshalb nicht richtig uebernommen!!");
					
			}
			String strStringNow;
//			reportMessage("\nStringSipNummer: " +strSipNummer);
			for ( int l = 1; l < 4; l++)															// Aus dem String die Zahlen extrahieren
			{
				if ( l == 1)	strStringNow = strSipNummer;
				if ( l == 2 )	strStringNow = strSipTeilNummer;
				if ( l == 3 ) 	strStringNow = strSipGruppenNummer;
//				reportMessage("\nStringNow: " +strStringNow + " Anzahl: " + strStringNow.length());
				int nEin, nZehn, nHdt, nTsd;
				for ( int k = 1; k < strStringNow.length()+1; k++)
				{
					if ( strStringNow.right(k).left(1) == "1" ) 
					{
						if ( k == 1) nEin = U(1);
						else	if ( k == 2 )  nZehn = U(1);
								else	if ( k == 3 ) 	nHdt = U(1);
										else	if ( k == 4) nTsd = U(1);
					}
					else 	if ( strStringNow.right(k).left(1) == "2" )
							{
								if ( k == 1) 	nEin = U(2);
								else	if ( k == 2 ) 	nZehn = U(2);
										else	if ( k == 3 ) 	nHdt = U(2);
											else	if ( k == 4) 	nTsd = U(2);
							}
							else 	if ( strStringNow.right(k).left(1) == "3" )
									{
										if ( k == 1) nEin = U(3);
										else 	if ( k == 2 ) 	nZehn = U(3);
												else 	if ( k == 3 ) 	nHdt = U(3);
														else	if ( k == 4) nTsd = U(3);
									}
									else 	if ( strStringNow.right(k).left(1) == "4" )
			 								{								
												if ( k == 1) 	nEin = U(4);
												else	if ( k == 2 ) 	nZehn = U(4);
														else 	if ( k == 3 ) 	nHdt = U(4);
																else	if ( k == 4) nTsd = U(4);
											}
											else 	if ( strStringNow.right(k).left(1) == "5" ) 
													{
														if ( k == 1) nEin = U(5);
														else 	if ( k == 2 ) nZehn = U(5);
																else 	if ( k == 3 ) 	nHdt = U(5);
																		else	if ( k == 4 ) 	nTsd = U(5);
													}
													else 	if ( strStringNow.right(k).left(1) == "6" )
															{
																if ( k == 1) nEin = U(6);
																else 	if ( k == 2 )	nZehn = U(6);
																		else 	if ( k == 3 ) 	nHdt = U(6);
																				else	if ( k == 4 ) 	nTsd = U(6);
															}
															else 	if ( strStringNow.right(k).left(1) == "7" )
																	{
																		if ( k == 1) nEin = U(7);
																		else 	if ( k == 2 ) nZehn = U(7);
																				else 	if ( k == 3 ) nHdt = U(7);
																						else	if ( k == 4 ) 	nTsd = U(7);
																	}
																	else 	if ( strStringNow.right(k).left(1) == "8" )
																			{
																				if ( k == 1 ) 	nEin = U(8);
																				else	if ( k == 2 ) nZehn = U(8);
																						else	if ( k == 3 ) 	nHdt = U(8);
																								else	if ( k == 4 ) 	nTsd = U(8);
																			}
																			else 	if ( strStringNow.right(k).left(1) == "9" )
																					{
																						if (k == 1 ) nEin = U(9);
																						else 	if ( k == 2 ) nZehn = U(9);
																								else 	if ( k == 3 ) nHdt = U(9);
																										else	if ( k == 4 ) nTsd = U(9);
																					}
																					else	if ( strStringNow.right(k).left(1) == "0" )
																							{
																								if ( k == 1 ) nEin = U(0);
																								else 	if ( k == 2 ) nZehn = U(0);
																										else 	if ( k == 3 ) nHdt = U(0);
																												else	if ( k == 4) nTsd = U(0);
																							}
//				}
//					reportMessage("\nnEin = "+nEin+" nZehn = " +nZehn + " nHdt = " + nHdt + " nTsd = " +nTsd);
					if ( l == 1)	nSipNummer = nEin + nZehn*10 + nHdt*100 + nTsd*1000;
					else 	if ( l == 2 )	nSipTeilNummer = nEin + nZehn*10 + nHdt*100 + nTsd*1000;
							else 	if ( l == 3 ) nSipGruppenNummer = nEin + nZehn*10 + nHdt*100 + nTsd*1000;
				}
//				reportMessage("\nSipNummer: "+ nSipNummer +" SipTeilNummer: "+ nSipTeilNummer +" SipGruppenNummer: " + nSipGruppenNummer);
			}
		}
//																							Paneeltyp finden
//   --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
		String strSipNowStyleName, strSipNowName, strSipNowGrainType;
		String strarAlleInFrageKommendenStyles[0];
		int nAnzSipNowSchichten, nAnzSipStylesFound;
		
		for (int j = 0; j < mapAllSipStyles.getInt("AnzahlSipStyles"); j++)
		{
			double dMapStaerke = round((mapAllSipStyles.getMap(j) ).getDouble("Staerke"));   			// die Staerke aus dem Map der Sipstyles
			int nBmHeight = round(dBmHeight);																// die Hoehe des momentanen Beams
			if ( dMapStaerke == nBmHeight)
			{
				strSipNowName = ( mapAllSipStyles.getMap(j) ).getString("SipName");
//				reportMessage("\nName: " + strSipNowName);
				nAnzSipStylesFound++;
				if ( psFirma == "DMH")
				{
					String strSipNowNameNew;
//					int nFindSpace = strSipNowName.find( " " , 0 );
					int nFindZero = strSipNowName.find( "0" , 0 );
					if ( /*nFindSpace > 0 &&*/ nFindZero > 0 && dMapStaerke < 100 )
					{
						for ( int u = 0; u < strSipNowName.length(); u++)
						{
//							if ( String( strSipNowName.getAt(u) ) != " " )
								if ( u == 3 && String( strSipNowName.getAt(u) ) == "0" || u == 4 && String( strSipNowName.getAt(u) ) == "0")
								{	continue;}
								else
									strSipNowNameNew = strSipNowNameNew + "" + strSipNowName.getAt(u);
						}
						strSipNowName = strSipNowNameNew;
					}
//					reportMessage("\nStyle: " + strSipNowName);
				}
				if ( strTextSipTyp.left(9).right(1) == "C" )
				{
					strTextSipTyp = "_" + strTextSipTyp;
				}
				strarAlleInFrageKommendenStyles.append( strSipNowName );
//				reportMessage("\n\nAus Text: " + strTextSipTyp);
//				reportMessage("\nSipNowName: " + strSipNowName);
				if ( strSipNowName == strTextSipTyp )
				{
//					reportMessage("\nTyp gefunden!");
//					if ( mapAllSipStyles.getMap(j).getString("SipGrain") == "Quer")
//						strSipNowStyleName  
					strSipNowStyleName = strSipNowStyleName + ""+ ( mapAllSipStyles.getMap(j) ).getString("SipStyleName");
//					strSipNowGrainType = ( mapAllSipStyles.getMap(j) ).getString("SipGrain");
//					nAnzSipNowSchichten = ( mapAllSipStyles.getMap(j) ).getInt("Schichten");
					nAnzSipStylesFound = 1;
				}

			}
			
		}
		if ( nAnzSipStylesFound != 1 )
		{
			if ( nAnzSipStylesFound == 0 )
			{
				reportMessage("\nSipStyle konnte weder anhand der Staerke der Volumenkoerper noch anhand des Textes erkannt werden!\nVolumenKoerper wird ausgelassen!");
				continue;
			}
			if ( nAnzSipStylesFound > 1 )
			{
				PropString psSipGruppe (30, strarAlleInFrageKommendenStyles, T("Paneeltyp waehlen!"));					
				showDialogOnce();				
				strSipNowStyleName = psSipGruppe;
				if ( strSipNowStyleName.length() == U(10))
				{	
					String strSipNewStyleName;
					strSipNewStyleName = strSipNowStyleName.left(4);
					strSipNewStyleName = strSipNewStyleName + "0" + strSipNowStyleName.right(6);
//				reportMessage("\nNameNow2: " + strSipNewStyleName);
					strSipNowStyleName = strSipNewStyleName;		
				}
//				reportMessage("\nstrSipNowStyleName: " +strSipNowStyleName);
			}
		}
		if ( strTextSipTyp == "leer" && nAnzSipStylesFound == 1 ||  nAnzSipStylesFound == 1)
		{
			strSipNowStyleName = strSipNowName; //strSipNowStyleName + ""+ ( mapAllSipStyles.getMap(j) ).getString("SipStyleName");
			reportMessage("\nAchtung! SipStyle wurde nur anhand der Staerke des Volumenkoerpers bestimmt! "+ strSipNowName);
		}
//		reportMessage("\nWort: " +strSipNowStyleName);
		if ( strSipNowStyleName.left(9).right(1) == "C" )
		{
			strSipNowStyleName = "_" + strSipNowStyleName;
			strQuerOderLaengs = "Quer";
//			reportMessage("\nQuer");
		}
		if ( strSipNowStyleName.left(1) == "_" )
		{
			strQuerOderLaengs = "Quer";
//			reportMessage("\nQuer");
		}
//																	Drehen der Sips in das WKS
/*		double dWinkelBodyX = vecXBm.angleTo(_XW);
		double dWinkelBodyY = vecYBm.angleTo(_YW);
		double dWinkelBodyZ = vecZBm.angleTo(_ZW);
		reportMessage("\nWinkel Achse X: " + dWinkelBodyX + " Y: " +dWinkelBodyY+" Z: " + dWinkelBodyZ);
		entarSolids[i].transformBy(_XW*dWinkelBodyX);
*/
		
//																				Sip erzeugen
//   --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
		Sip sipNow;
		reportMessage("\nStyleName: " +strSipNowStyleName + "  -  " + strSipNowStyleName.left(9).right(1)+"-");
		sipNow.dbCreate( plUmriss, strSipNowStyleName,1);
		for ( int j = 0; j < plarOpenings.length(); j++)					//	Oeffnungen hinzufuegen
			sipNow.addOpening(plarOpenings[j], 1);
		if ( strQuerOderLaengs == "Quer" )
			sipNow.setXAxisDirectionInXYPlane(_ZW);//vecYBm);
		else
		 	sipNow.setXAxisDirectionInXYPlane(vecXBm);	
		
//		if ( bm2convert.dD(vecXBm) < bm2convert.dD(vecYBm) )//&& bm2convert.dD(vecYBm) > 2950)
//			sipNow.setXAxisDirectionInXYPlane(vecXBm);
//																				Werkzeuge einarbeiten
//   --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
		AnalysedTool atarAll[] = bm2convert.analysedTools(1);
		for ( int j = 0; j < atarAll.length(); j++)
		{
			AnalysedTool atNow = atarAll[j];
			String strAnToType = atNow.toolType();
			Quader qAnToNow = atNow.genBeamQuader();
			Body bdToolNow (qAnToNow);
			Body bdSipNow = sipNow.realBody();
//			reportMessage("\nToolType: " + strAnToType);
//			bdToolNow.vis(1);
//			bdSipNow.vis(5);
			if ( strAnToType == "AnalysedBeamCut")
			{
				AnalysedBeamCut abcNow = (AnalysedBeamCut)atNow;
				Body bdBCNow = abcNow.cuttingBody();
				if ( bdSipNow.intersectWith(bdBCNow) == TRUE )
				{
					Quader qBCNow = abcNow.quader();
					BeamCut bcNow ( qBCNow.ptOrg(), qBCNow.vecX(), qBCNow.vecY(), qBCNow.vecZ(), qBCNow.dD(qBCNow.vecX()), qBCNow.dD(qBCNow.vecY()), qBCNow.dD(qBCNow.vecZ()) );
//					bcNow.cuttingBody().vis(4);
					sipNow.addToolStatic(bcNow);
					if ( psSipDummiesErzeugen == "Ja")
					{
						Beam bmDummyNow;
						bmDummyNow.dbCreate( qBCNow.ptOrg(), qBCNow.vecX(), qBCNow.vecY(), qBCNow.vecZ(), qBCNow.dD(qBCNow.vecX()), qBCNow.dD(qBCNow.vecY()), qBCNow.dD(qBCNow.vecZ()) );
						bmDummyNow.name("Dummy");
						bmDummyNow.setBIsDummy(TRUE);
						bmarDummies.append(bmDummyNow);
					}
				}
			}
			if ( strAnToType == "AnalysedCut" )
			{
				AnalysedCut acNow =  (AnalysedCut)atNow;
				Vector3d vecACNow = acNow.normal();
				Point3d ptACNow = acNow.ptOrg();
				Plane pEdgeNew ( ptACNow, vecACNow);
				Point3d ptarPointsAC[] = acNow.bodyPointsInPlane();
//				for (int g = 0; g < ptarPointsAC.length(); g++)
//					ptarPointsAC[g].vis(0);

				
				PLine plOnEdge1 ( ptarPointsAC[0], ptarPointsAC[1]);
				PLine plOnEdge2 ( ptarPointsAC[1], ptarPointsAC[2]);
				PLine plOnEdge = plOnEdge1;
				if ( plOnEdge1.length() < plOnEdge2.length() )
					plOnEdge = plOnEdge2;
					
				Point3d ptMidOnEdge = plOnEdge.ptMid();
				vecACNow.vis(ptMidOnEdge, 1);
//				plEdgeNew.vis(2);
				sipNow.stretchEdgeTo(ptMidOnEdge, pEdgeNew);
			}
		}
		double dVolumeSip = sipNow.realBody().volume();
		if (  dVolumeSip > (dVolumeBody + nToWeBeBoVe) || dVolumeSip < (dVolumeBody - nToWeBeBoVe)) 		// Vergleich des Volumens nach dem Convert
		{
			reportNotice("\n\nAchtung!\nBody konnte nicht fehlerfrei konvertiert werden! Body wird rot gefaerbt!");
			reportNotice("\nVolumen Sip: "+ dVolumeSip/1000000000 + " Volumen SAT: "+dVolumeBody/1000000000+".");
			entarSolids[i].setColor(1);
		}		
//																				UEBERGABE DER DATEN AN DAS BESCHRIFTUNGSMAKRO!
		if ( psSipBeschriften == "Ja")
		{
//			reportMessage("\nHallo Text!");
			String 		sScripNameSlaveNow = "Stora-Elementbeschriftung";
			Vector3d 	vecUcsX = vecXBm;
			Vector3d 	vecUcsY = vecYBm;
			Beam 		lstBeam[0];
						for ( int u=0; u < bmarDummies.length(); u++)
							lstBeam.append(bmarDummies[u]);
			Element 	lstElements[0];
			Point3d 	ptGR[0];
//						ptGR.append( );
			int 			lstPropInt[0];
						lstPropInt.append( nSipGruppenNummer );		// nPreNummer
						lstPropInt.append( nSipNummer );				// nLaufendeNummer
						lstPropInt.append( nSipTeilNummer );			// nTeilNummer
			double 	lstPropDouble[0];
//						lstPropDouble.append( );
			String		lstPropString[0];
						lstPropString.append( psSipBeschriften );    		// 
						lstPropString.append( strSipGruppe );			// sBauteilbezeichnung
//						lstPropString.append( );
			Entity 		entSlave[0];
						entSlave.append( sipNow );
			TslInst 	tslSlave;
						tslSlave.dbCreate( sScripNameSlaveNow, vecUcsX, vecUcsY, lstBeam, entSlave, ptGR, lstPropInt, lstPropDouble, lstPropString );
		}
		Point3d ptarPTGP[] = sipNow.gripPoints();
//		for ( int i = 0; i < ptarPTGP.length(); i++)
//			ptarPTGP[ptarPTGP.length()-2].vis(0);
//			ptarPTGP[ptarPTGP.length()-1].vis(0);
//		sipNow.dbErase();
		bm2convert.dbErase();
	}
}
reportMessage("\n");
eraseInstance();







#End
#BeginThumbnail








#End
