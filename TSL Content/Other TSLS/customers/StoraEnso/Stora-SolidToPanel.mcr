#Version 8
#BeginDescription
/// Version 3.5   th@hsbCAD.de   12.07.2010
/// EURBAN Erkennung Systemachse: die Liniendarstellung der Systemachse entspricht immer der X-Achse des Panels
/// EURBAN Beschriftung: um die Texterkennung unverändert als Bauteilbezeichnung zu übernehemen bleibt die 
/// automaitische Beschriftung deaktiviert. Die Plausibilitätsprüfung obleigt in diesem Fall dem Ersteller der Quellzeichnung.
/// EURBAN Konvertierung von Voluemnkörpern in Bohrungen implementiert
/// Dabei gelten folgende Konventionen
///	Bohrungs-Solid hat eine Verschneidung mit dem Panel
///	Bohrungs-Solid hat exakt zwei Griffe
///	Der Vektor zwischen den Griffen ist parallel mit der Z-Achse des Panels
///	Mindestens ein Griff liegt auf einer Oberfläche des Panels
/// HINWEIS: diese Art der Konvertierung ist sehr rechenintensiv. Es wird empfohlen nicht zuviele Objekte in 
/// einem Arbeitsgang zu konvertieren

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 3
#MinorVersion 5
#KeyWords 
#BeginContents
/// History
/// Version 3.5   th@hsbCAD.de   12.07.2010
/// EURBAN Erkennung Systemachse: die Liniendarstellung der Systemachse entspricht immer der X-Achse des Panels
/// EURBAN Beschriftung: um die Texterkennung unverändert als Bauteilbezeichnung zu übernehemen bleibt die 
/// automaitische Beschriftung deaktiviert. Die Plausibilitätsprüfung obleigt in diesem Fall dem Ersteller der Quellzeichnung.
/// EURBAN Konvertierung von Voluemnkörpern in Bohrungen implementiert
/// Dabei gelten folgende Konventionen
///	Bohrungs-Solid hat eine Verschneidung mit dem Panel
///	Bohrungs-Solid hat exakt zwei Griffe
///	Der Vektor zwischen den Griffen ist parallel mit der Z-Achse des Panels
///	Mindestens ein Griff liegt auf einer Oberfläche des Panels
/// HINWEIS: diese Art der Konvertierung ist sehr rechenintensiv. Es wird empfohlen nicht zuviele Objekte in 
/// einem Arbeitsgang zu konvertieren
/// Version 3.4   th@hsbCAD.de   30.06.2010
/// bugFix Faserrichtung wieder deaktiviert, da nur in Einzelfällen anwendbar
/// Texterkennung läßt nun auch Texte auf der Bauteilkante zu
/// Version 3.3   th@hsbCAD.de   30.06.2010
/// bugfix Faserrichtung
/// neue Eigenschaft 'Importregel'
///   cadwork DMH
///   cadwork Eurban: Text wird unverändert übernommen, Bauteilachse entspricht immer Importachse
/// Version 3.2   th@hsbCAD.de   29.06.2010
/// Konturerweiterung bei Fälzen auf der Referenzseite
/// Schrägschnitte an Panelenden werden erkannt
/// bugfix Achsausrichtung dreieckiger Konturen
/// Version 3.1   th@hsbCAD.de   31.05.2010
/// Analyse der Referenz- und Gegenkontur eingeführt
/// Einfügeverhalten geändert
///    es erfolgt immer eine Konvertierung, deren Ergebnis nunmehr über einen Kontextbefehl bestätigt werden muss
/// Version 3.0   th@hsbCAD.de   02.05.2010
/// Konvertierung vollständig überarbeitet
/// Referenzkontur beinhaltet keine Bearbeitungen
/// Version 2.9   th@hsbCAD.de   02.05.2010
/// redundante lotrechte Blattbearbeitungen werden übersprungen
/// Version 2.8   th@hsbCAD.de   02.05.2010
/// - Achserkennung bei Mehrfachauswahl und Mehrfachüberlagerung verbessert
/// Version 2.7   th@hsbCAD.de   02.05.2010
/// - bei Parallelität zu der X-, bzw. Y-Achse des WKS wird die betreffende Achse als positive X-Achse gesetzt
/// - Vorschaumodus 'keiner' entfernt
/// Version 2.6   th@hsbCAD.de   28.04.2010
/// - wichtiger bugfix Öffnungen
/// - wichtige Verbesserung bei der Konturerkennung
/// Version 2.5   th@hsbCAD.de   28.04.2010
/// - Bohrungen und runde Öffnungen verbessert. Bohrungen werden als einzelne
///   Bohrungsinstanzen (hsbPanelDrill) generiert
/// - benötigt das TSL hsbPanelDrill im Suchpfad
/// - Ausblattungen in freie Bearbeitungsrichtung vergrößert
/// Version 2.4   th@hsbCAD.de   26.04.2010
/// - Vorschautext immer magenta
/// - bei Konvertiereungsdifferenzen > 1cm³ wird das Panel rot dargestellt
/// Version 2.3   th@hsbCAD.de   26.04.2010
/// - Texterkennung verbessert
/// Version 2.2   th@hsbCAD.de   22.04.2010
/// - Volumenreport korrigiert
/// Version 2.1   th@hsbCAD.de   22.04.2010
/// - 2D-Polylineine, 3D-Polylineinen und 3D-Flächen werden nicht mehr gelöscht, sondern in die Importgruppe verschoben
/// - die Normale des Panels wird nur beim Einfügen berechnet und anschließend als Referenz gespeichert
/// - Gruppenzuordnung zur Ebene nun auch bei deaktivierter Beschriftung
/// Version 2.0   th@hsbCAD.de   22.04.2010
/// - Erkennung Faserrichtung verbessert
/// - Darstellung Koordinatensystem deaktiviert
/// - Vorschautext für unklare Plattentypen ergänzt
/// - Konvertierung für Volumenkörper ohne weitere Importdaten verbessert
/// - Texterkennung 'VI O' und 'VI U' ergänzt
/// - neuer Kontextbefehl 'Richtung festlegen' überschreibt dauerhaft die Achsrichtung
/// - 3D Polylinien des Auswahlsatzes werden gelöscht
/// Version 1.9   th@hsbCAD.de   21.04.2010
/// - es wird ein hsbReport angezeigt, sobald das Quell- und Zielvolumen um mehr als 10mm³ voneinander abweicht.
/// - Vorschautext-Ausrichtung nach Koordinatensystem
/// - Texterkennung verbessert ('Teil ' wird ignoriert)
/// Version 1.8   th@hsbCAD.de   21.04.2010
/// - Panelstile sind alphabetisch sortiert
/// - neuer Kontextbefehl um Referenzseite und Richtung zu wechseln
/// - neuer Eigenschaften um die Referenzseite und/oder die Richtung zu wechseln
/// - neue Eigenschaft 'Oberflächenqualität' <auto>, NVI,BVI,VI legt diese Eigenschaft des Panels fest, wenn keine
///   Erkennung aus den Importdaten möglich ist
/// - Vorschaumodus wird bei unklaren Konvertierungseinstellungen automatisch eingestellt
/// Version 1.7   th@hsbCAD.de   21.04.2010
/// Ebenenüberschreibung aus Auswahlliste
/// Vorschaubeschriftung vereinheitlicht
/// Wandpanele werden immer an Z-Welt ausgerichtet
/// Version 1.6   th@hsbCAD.de   25.03.2010
/// neuen Farbschlüssel der Qualitätserkennung (NVI=7,BVI=40,VI=140) definiert
/// Version 1.5   th@hsbCAD.de   12.03.2010
/// neue Option Ebenenüberschreibung erzeugt optional neue Ebene
/// Faserrichtung ist immer X-Richtung des Panels
/// Qualitätserkennung (NVI,BVI,VI) mit Farbzuordnung
/// Vorschau mit Abmessungen, faserrichtung und Koordinaten ergänzt
/// Automatische Beschriftung möglich
/// Version 1.4   th@hsbCAD.de   03.03.2010
/// Analyse der Schnittflächen verändert, Schnitte werden nicht mehr als statische Bearbeitungen ausgeführt
/// Version 1.3   th@hsbCAD.de   03.03.2010
/// Unterstützt polygonale Öffnungen
/// Version 1.2   th@hsbCAD.de   03.03.2010
/// Auswahl der Ebene wird als Eigenschaft abgefragt
/// Prüfung der vorhandenen Eigenschaftssatzdaten
/// Version 1.1   th@hsbCAD.de   02.03.2010
/// initial

// basics and props
	U(1,"mm");
	String sArNY[] = { T("|No|"), T("|Yes|")};		
	double dEps(U(0.1));

// debug flags	
	int bReportConversionDetails=false;	
	int bDebugAbc = false;
	int bDebugCuts = true;
	int bDebugInsert=false;
	int nCColor = 30;
	
	// query all house groups	
	Group grHouses[] = Group().subGroups(FALSE); 
	Group grHouse;
	
	if (grHouses.length()==1)
		grHouse = grHouses[0];
	// try to identify projectName as house group	
	else if (grHouses.length()>1)
	{
		for(int i=0;i<grHouses.length();i++)	
			if (grHouses[i].namePart(0).makeUpper() == projectName().makeUpper())
			{
				grHouse = grHouses[i];
				break;	
			}
	}
// no valid house group detected
	if (grHouse.namePart(0)=="")
	{
		reportNotice("\n\n******** "+scriptName() + ": " + T("|No valid Object in hsbConsole|")+" ********");
		reportNotice("\n"+T("|The object name must match the project name or only one object\nmay be in the structure of the hsbConsole.|") + " " + T("|Tool will be deleted.|"));	
		reportNotice("\n**********************************************************************************************");
		eraseInstance();
		return; 				
	}
	
// import rule
	String sArImportRule[] = {"cadwork DMH", "cadwork EURBAN"};
	PropString sImportRule(8, sArImportRule, T("|Import Rule|"),0);	
	
// query all second level groups
	String sArLevel[0];
	sArLevel.append(" - "+T("|Select Level or override|") +" - ");
	Group grAllGroups[] =grHouse.subGroups(false);
	for(int i=0;i<grAllGroups.length();i++)
	{
		String s = grAllGroups[i].namePart(1);
		if (s!="" && sArLevel.find(s)<0 && s.left(1)!="Z")
			sArLevel.append(s);	
	}
	// order entries
	for(int i=0;i<sArLevel.length();i++)	
		for(int j=0;j<sArLevel.length()-1;j++)	
			if(sArLevel[j]>sArLevel[j+1])
				sArLevel.swap(j,j+1);
	

	PropString sLevel(0, sArLevel, T("|Level|"));	
	sLevel.setDescription("Sie müssen eine Ebene auswählen. Die Ebenen werden aus der bestehenden Konsolenstruktur ermittelt.");	
	
	
	String sArOverrideDMH[] = { "",
										 "01_TRE", "02_WA-KG", "03_DE-KG", "04_WA-EG", "05_DE-EG", 
										 "06_WA-OG", "07_DE-OG", "08_WA-OG2", "09_DE-OG2", "10_WA-OG3", 
										 "11_DE-OG3", "12_WA-OG4", "13_DE-OG4", "14_WA-DG", "15_DE-DG",
										 "16_DE-SPI", "17_DA-HPT", "18_WA-GAU", "19_DA-GAU", "20_WA-ATT", 
    								    "21_WA-ANB", "22_DE-ANB", "23_DA-ANB", "24_WA", "25_DE", 
										 "26_DA", "27_WA-GAR", "28_DE-GAR", "29_DA-GAR", "30_SBT", 
										 "31_REST"};
	String sPropName7 = T("|Level Override|");
	PropString sOverRide(7, sArOverrideDMH, sPropName7 );
	sOverRide.setDescription("Erzeugt eine neue Ebene und wählt diese aus.");

	String sArStyleName[0];
	if (_ThisInst.bIsValid())
		sArStyleName.append(T("|Select Style|"));		
	else
		sArStyleName.append(T("|Auto|"));	
	sArStyleName.append(SipStyle().getAllEntryNames());
	// order style names
	for(int i=1;i<sArStyleName.length();i++)	
		for(int j=1;j<sArStyleName.length()-1;j++)
			if (sArStyleName[j]>sArStyleName[j+1])
				sArStyleName.swap(j,j+1);	
	PropString sStyleName(2, sArStyleName, T("|Panel Style|"));	
	sStyleName.setDescription("Der Panel-Stil wird in der Regel automatisch ermittelt. Mittels dieser Eigenschaft kann die Verwendung eines bestimmten Stils erzwungen werden");

	int nArGradeColor[] = {7,150,106};
	String sArGrade[] = {"NVI","VI","BVI"};
	String sArGradeProperty[] = {T("|None|")};
	for(int i=0;i<sArGrade.length();i++)
		sArGradeProperty.append(sArGrade[i]);
	sArGradeProperty.append(T("|Auto|"));	
	String sPropName1 = T("|Surface Quality|");
	PropString sGrade(1, sArGradeProperty,sPropName1);	
	sGrade.setDescription("Sets the surface quality");



	
// declare the tsl props
	TslInst tslNew;
	Vector3d vUcsX = _XW;
	Vector3d vUcsY = _YW;
	GenBeam gbAr[0];
	Entity entAr[0];
	Point3d ptAr[0];
	int nArProps[0];
	double dArProps[0];
	String sArProps[0];
	Map mapTsl;
	String sScriptname = scriptName();
	
// constants
	double dMaxDrillDiam = U(160);	

// get catalog entries of Stora-Beschriftung
	String sArNumbering[0];
	sArNumbering.append(sArNY[0]);
	sArNumbering.append(TslInst().getListOfCatalogNames("Stora-Beschriftung"));
	
// on insert
	if (_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }

		PropString sDimStyle(3, _DimStyles, T("|Dimstyle|"));	

		PropString sAddNumber(5, sArNumbering, T("|Automatic Description|"));	
		sAddNumber.setDescription("Option zum Einfügen der automatischen Beschriftung");
	
		PropString sAddGravity(4, sArNY, T("|Add Center of Gravity|"));	
		sAddGravity.setDescription("Option zum Einfügen des Schwerpunktes");


		// set my properties
		setPropValuesFromCatalog(T("|_LastInserted|"));
		sLevel.set(sArLevel[0]);

		showDialog("---");
	
	// detect selected rule
		int nImportRule =sArImportRule.find(sImportRule);	
		mapTsl.setInt("ImportRule",nImportRule);

	// if an override is set, create group if required and set level
		if (sOverRide!="")
		{
			Group grNew(grHouse.namePart(0) +"\\" + sOverRide);
			if (!grNew.bExists())		
				grNew.dbCreate();
			sLevel.set(sOverRide);
			setCatalogFromPropValues(T("|_LastInserted|"));
		}
		
	// correct level selected?	
		int nLevel=sArLevel.find(sLevel);
		if(nLevel==0)
		{
			reportNotice("\n\n******** "+scriptName() + ": " + T("|Level not selected or no Levels in hsbConsole found.|")+" ********");
			reportNotice("\n"+T("|This tool requires 2nd level groups to be present.|") + " " + T("|Tool will be deleted.|"));	
			reportNotice("\n**********************************************************************************************");
			if (!_bOnDebug)
			{
				eraseInstance();
				return;
			} 	
		}
		
		PrEntity ssE(T("|Select solids and additional property objects|"), Entity());
		Entity ents[0];
		if (ssE.go())
			ents = ssE.set(); 
			
		// collect solids and lines
		Entity entLines[0], entSolids[0], entTexts[0], entDrillSolids[0];
		//Map mapMoveEnts;
		
		if (bDebugInsert) reportNotice("\n" + ents.length() + " selected");
		for(int i=0;i<ents.length();i++)
		{
			//reportNotice("\n"+ents[i].typeDxfName());
			if (ents[i].typeDxfName()=="3DSOLID")	
			{
				// try to detect drill solids
				if (ents[i].gripPoints().length()==2)
					entDrillSolids.append(ents[i]);					
				else
					entSolids.append(ents[i]);	

				//reportNotice("\n"+ents[i].typeDxfName() + " grips " + ents[i].gripPoints().length());
			}
			else if (ents[i].typeDxfName()=="LINE")	
				entLines.append(ents[i]);					
			else if (ents[i].typeDxfName()=="TEXT")	
			{
				entTexts.append(ents[i]);	
				ents[i].attachPropSet("hsbText");
			}
		}
		
		if (bDebugInsert) reportNotice("\n" + entSolids.length() + " solids\n"+ entLines.length() + " lines\n"+ entTexts.length()+ " texts");

	// show status report as solid drills reduce conversion performance
		if (entDrillSolids.length()>0)
		{
			reportNotice("\n\n******** "+scriptName() + ": " + T("|Conversion Report|")+" ********");
			reportNotice(TN("|The conversion of|") +" "  + entDrillSolids.length() + " " + T("|Solids to Drills may require some time.|") + "\n");
		}

		
	// collect all conversion tsl's being created
		TslInst tslConversion[0];	
		
		Vector3d vx,vy,vz;
		// try to find a line for each solid
		for(int i=0;i<entSolids.length();i++)
		{	
		// clear the map, entity and point array
			entAr.setLength(0);
			ptAr.setLength(0);
			mapTsl = Map();
			mapTsl.setInt("addTools",1);	
			
			Body bd = entSolids[i].realBody();
			if (bd.volume()<pow(dEps,U(10)))
			{
				reportMessage("\n******** "+scriptName() + ": " + T("|Conversion Error|")+" ********");
				reportMessage(TN("|Conversion failed as the selected body does not return a valid geometry.|")  +
					TN("|Source body will be shown in red.|"));
				entSolids[i].setColor(1);
				continue;
			}
			entAr.append(entSolids[i]);

		// find potential drill solids
			// a drill body is considered to be valid if
			//   - it has two grips
			//   - the vector between the grips is parallel to vz
			//   - one of the grips is on one of the panel surface
			Map mapDrills;
			for(int j=0;j<entDrillSolids.length();j++)
			{	
				Point3d ptGrips[] = entDrillSolids[j].gripPoints();	
				Body bdDr = entDrillSolids[j].realBody();
				if (bdDr.hasIntersection(bd) && ptGrips.length()==2)
				{	
					Vector3d vxDr,vyDr,vzDr;
					vxDr = ptGrips[1]-ptGrips[0];
					vxDr.normalize();
					// the drill is parallel to _ZW
					if (_ZW.isParallelTo(vxDr))
						vyDr=_XW;
					else
						vyDr = vxDr.crossProduct(_ZW).crossProduct(-_ZW);
					vzDr = vxDr.crossProduct(vyDr);
					
					// collect diameter from shadow
					LineSeg lsDiam = bdDr.shadowProfile(Plane(ptGrips[0],vxDr)).extentInDir(vyDr);					
					double dDiameter = Vector3d(lsDiam.ptStart()-lsDiam.ptEnd()).length();
					
					mapDrills.appendEntity("Drill", entDrillSolids[j]);
				}
			}// next j
			mapTsl.setMap("Drill[]",mapDrills);
			if (mapDrills.length()>0)
			{
				reportNotice("\n"+i+ ": "  +mapDrills.length() + " " + T("|Solids requested to be converted to drills|"));
			}


		// find line
			Body bdLines[0];
			Entity entThisLines[0];
			for(int j=0;j<entLines.length();j++)
			{
				Point3d ptGrips[0];
				ptGrips = entLines[j].gripPoints();
				if (bDebugInsert) reportNotice("\n" + ptGrips.length() + " grips");
				
			// we assume the line has 3 grip points and the 3rd one in the middle
				if (ptGrips.length()<3) continue;
	
			// build a small cylinder along the line and test for interference
				Body bdCyl(ptGrips[0],ptGrips[1],U(1));
				if (bDebugInsert) reportNotice("\ncyl before " + bdCyl.volume() + " body vol " + bd.volume());
				bdCyl.intersectWith(bd);
				if (bDebugInsert) reportNotice("\ncyl after " + bdCyl.volume());
				if (bdCyl.volume()<pow(dEps,3)) continue;
				bdLines.append(bdCyl);
				entThisLines.append(entLines[j]);
			}
			if (bDebugInsert) reportNotice("\n"+bdLines.length() + " collected");
	
		// it could be possible that multiple lines are valid for this solid: order by intersection volume and take the biggest
			for(int j=0;j<entThisLines.length();j++)
				for(int k=0;k<entThisLines.length()-1;k++)
					if (bdLines[k].volume()<bdLines[k+1].volume())
					{
						bdLines.swap(k,k+1);
						entThisLines.swap(k,k+1);	
					}
					
		// collect and map the axis line			
			if (entThisLines.length()>0)
			{	
				Point3d ptGrips[0];
				ptGrips = entThisLines[0].gripPoints();
			// we assume the line has 3 grip points and the 3rd one in the middle
				if (ptGrips.length()<3) continue;
				Vector3d vxUser = ptGrips[1]-ptGrips[0];
				vxUser.normalize();						
				mapTsl.setVector3d("vxUser",vxUser);
				ptAr.append(ptGrips[2]);
			}
			
		// no line found, take ptCen instead
			if (ptAr.length()<1)
			{
				if (bDebugInsert) reportNotice("\n" + T("|Axis could not be detected.|"));
				ptAr.append(bd.ptCen());
			}

		// validate property set hsbText
			if(entTexts.length()>0)
			{
				String sArPropSets[] = entTexts[0].availablePropSetNames();
				if (sArPropSets.find("hsbText")<0)
				{
					reportNotice("\n******** "+scriptName() + ": " + T("|Requires Property Set|")+" hsbText   ********");
					reportNotice("\n"+T("|Please add property set first.|") + " " + T("|Tool will be deleted.|"));	
					reportNotice("\n**********************************************************************************************");
					eraseInstance();
					return; 						
				}
			}
	
		// find text
			PlaneProfile ppText[0];
			Entity entText[0];
			Body bdText[0];
			for(int j=0;j<entTexts.length();j++)
			{
				Point3d ptGrips[0];
				ptGrips = entTexts[j].gripPoints();
				Map map = entTexts[j].getAttachedPropSetMap("hsbText");	
				String sTxt = map.getString("Text");
				Display dpTest(1);
				dpTest.textHeight(U(100));
				double dL = dpTest.textLengthForStyle(sTxt,sDimStyle);
		
				PLine plRec(_ZW);
				plRec.createRectangle(LineSeg(ptGrips[0]-(_XW+_YW)*dL,ptGrips[0]+(_XW+_YW)*dL),_XW,_YW);	
					
		
			// get extreme vertices of solid to find out if text is within this range
			 	Point3d ptExtreme[] = bd.extremeVertices(_ZW);
			 	if (ptGrips.length()<1 || ptExtreme.length()<1) continue;
			 	double dDistBottom = _ZW.dotProduct(ptGrips[0]-ptExtreme[0]);
			 	double dZ = bd.lengthInDirection(_ZW);
			 	PlaneProfile ppInt(plRec);
			 	ppInt.intersectWith(bd.shadowProfile(Plane(bd.ptCen(),_ZW)));
			
			// old approach
			// 	if (abs(dDistBottom<=dEps) || (dDistBottom>0 && dDistBottom<=dZ) && ppInt.area()>pow(dEps,2))
			// 	{
			// 		ppText.append(ppInt);
			// 		entText.append(entTexts[j]);
			// 		
			// 	}
			
			// new approach
			// test if a tine body of the text shape has an interference with the solid
				Vector3d vzTxt = _ZW;
				if (vzTxt.dotProduct(ptGrips[0]-bd.ptCen())<0)vzTxt*=-1;
				Body bdThisText(plRec,_ZW*U(2),0);
				bdThisText.transformBy(vzTxt*U(1));
				if (bdThisText.hasIntersection(bd))	
				{
					bdText.append(bdThisText);
					ppText.append(ppInt);
					entText.append(entTexts[j]);					
				}
			}//next text
			
		// get max overlapping of potential multiple texts
			double dMinArea, dMaxVol;
			Entity entThisText;
			for(int j=0;j<entText.length();j++)
			{
				Body bdTest =bdText[j];
				bdTest.intersectWith(bd);
				if (ppText[j].area()>dMinArea && bdTest.volume()>dMaxVol)
				{	
					entThisText = entText[j];
					dMinArea=ppText[j].area();
					dMaxVol = bdTest.volume();
				}	
			}
			
		// determine board type by color	
			String sPanelProductionType = "L";	
			int nCColor = 30;		
			if (entThisText.bIsValid())
			{
				Map mapEnt = entThisText.getAttachedPropSetMap("hsbText");
				mapTsl.setString("TEXT",mapEnt.getString("Text"));
				// for DMH import rotate C board axis
				if (entThisText.color()==nCColor && nImportRule==0)
				{
					//mapTsl.setInt("rotateByZ",true);	
					sPanelProductionType = "C";
				}
			}
			// for DMH import rotate C board axis
			else if (entSolids[i].color()==nCColor && nImportRule==0)
			{
				//mapTsl.setInt("rotateByZ",true);	
				sPanelProductionType = "C";
			}
			mapTsl.setString("PanelProductionType",sPanelProductionType);	
					
		// create tsl
			gbAr.setLength(0);
			tslNew.dbCreate(sScriptname, vUcsX,vUcsY,gbAr, entAr, ptAr, 
				nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance		
			if (tslNew.bIsValid())
				tslConversion.append(tslNew);	
		}// next i solid
		
		// loop all conversion tsl's and test for solid comparison
		/*for (int i=0;i<tslConversion.length();i++)
		{
			mapTsl = Map();
			mapTsl =	tslConversion[i].map().getMap("report");
			mapTsl.setInt("mode",1);
			entAr.setLength(0);
			ptAr.setLength(0);
			ptAr.append(tslConversion[i].ptOrg());
			
			tslNew.dbCreate(sScriptname, vUcsX,vUcsY,gbAr, entAr, ptAr, 
				nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance					
		}	*/	

		if (entDrillSolids.length()>0)
		{
			reportNotice("\n******** "+scriptName() + ": " + T("|End of|") + " " +  T("|Conversion Report|")+" ********\n");
		}


	// erase the inserter
		eraseInstance();
		return;	
	}	
// end on insert	
// ______________________________________________________________________________________________________________________________________

// append additional properties
	PropString sLabel(9, "", T("|Label|"));

// reorder
	PropString sDimStyle(3, _DimStyles, T("|Dimstyle|"));	
	PropString sAddNumber(5, sArNumbering, T("|Automatic Description|"));	
	PropString sAddGravity(4, sArNY, T("|Add Center of Gravity|"));	

	sImportRule.setReadOnly(true);
	
// on creation take properties from catalog
	if (_bOnDbCreated) 
	{
		setPropValuesFromCatalog(T("|_LastInserted|"));
	}



	
// get entities
	Entity ent;
	if (_Entity.length()<1 && _Entity[0].typeDxfName() != "3DSOLID")
	{
		eraseInstance();	
		return;			
	}
	else
		ent = _Entity[0];	
		
// convert solid to beam		
	Beam bm;
	if (_Beam.length()<1)
	{
		Body bd = _Entity[0].realBody();
	// convert without coordsys
		bm.dbCreate(bd);	
	// validate if this conversion maps a potential axis line
		int bIsParallel=true, bIsPerp = true, bHasToleranceIssue;
		if (_Map.hasVector3d("vxUser") )
		{
			bIsParallel	=_Map.getVector3d("vxUser").isParallelTo(bm.vecX());
			bIsPerp = _Map.getVector3d("vxUser").isPerpendicularTo(bm.vecX());
			// if the given axis does not coalign with the beam coordSys
			bHasToleranceIssue = abs(1-_Map.getVector3d("vxUser").dotProduct(bm.vecX()))> dEps/100;
		}
		
	// inform user about potential tolerance issue
	//	if (bHasToleranceIssue)
	//		reportMessage("\n" + _Map.getString("Text") + ": " + T("|A tolerance issue was detected, but most likely it could solved.|"));
	
	// the conversion does not match, retry
		if (!bIsParallel && !bIsPerp && !bHasToleranceIssue)
		{
			
			Vector3d vx,vy,vz;
			vx = _Map.getVector3d("vxUser");
			vy = bm.vecY();
			vz = vx.crossProduct(vy);

			double dY, dZ;
			dY = bd.lengthInDirection(vy);
			dZ = bd.lengthInDirection(vz);
			
			PlaneProfile ppBm = bd.shadowProfile(Plane(bm.ptCen(),vy));
			Point3d ptMid = ppBm.extentInDir(vx).ptMid();

		// erase the first conversion and create a conversion with coordSys
			bm.dbErase();
			bm.dbCreate(_Entity[0].realBody(),ptMid,vx,vy,vz, dY, dZ);		
		}				
		_Beam.append(bm);			
	}
	else
		bm = _Beam[0];	

	bm.setBIsDummy(true);	
		
// assign the beam to a potential dummy group
	Group gr[] = Group().subGroups(FALSE);;	
	if (gr.length()>0)
	{
		for (int i=0;i<gr.length();i++)
		{
			Group grDummies(gr[i].namePart(0)+"\\Z_Dummies");
			if (grDummies.bExists())
				grDummies.addEntity(bm,true);	
		}
	}

// event if user changes the override, create group if required and set level
	if (_kNameLastChangedProp == sPropName7 && sOverRide!="")
	{
		Group grNew(grHouse.namePart(0) +"\\" + sOverRide);
		if (!grNew.bExists())		
			grNew.dbCreate();
		sLevel.set(sOverRide);
		setExecutionLoops(2);
	}
	int nLevel=sArLevel.find(sLevel);

	
// my level group
	Group grThis = Group(grHouse.namePart(0) + "\\" + sLevel);

// assignment
	grThis.addEntity(_ThisInst,true);	
	
// validate solid	
	Body bd = ent.realBody();
	if (bd.volume()<pow(dEps,U(10)))
	{
		reportMessage("\n******** "+scriptName() + ": " + T("|Conversion Error|")+" ********");
		reportNotice(TN("|Conversion failed as the selected body does not return a valid geometry.|"));//  +
		//	TN("|Source body will be shown in red.|"));
		eraseInstance();	
		return;
	}	


// standards
	Vector3d vx,vy,vz;
	vx = bm.vecX();
	vy = bm.vecY();
	vz = bm.vecZ();

// Display
	Display dp(6);
	dp.dimStyle(sDimStyle);

// some ints
	int bAddGravity = sArNY.find(sAddGravity);
	int bAddNumber= sArNumbering.find(sAddNumber);
	if (bAddNumber>0) bAddNumber=true;
	int nImportRule =sArImportRule.find(sImportRule);	

// add triggers
	String sTrigger[] = {T("|Flip Reference Side|"),T("|Rotate X-Axis 90°|"),T("|Flip Reference Side|") + " + "+ T("|Rotate X-Axis 90°|"), T("|Set X-direction|"),"----------------------", 
							   T("|Select Import Number|"), T("|Accept Conversion|")};
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);	

// trigger 0||2: T("|Flip Reference Side|")
	if (_bOnRecalc && (_kExecuteKey==sTrigger[0] || _kExecuteKey==sTrigger[2]))
	{
		int nFlip = _Map.getInt("flipDir");
		if (nFlip==0) nFlip=1;
		nFlip*=-1;
		_Map.setInt("flipDir",nFlip);
		_Map.setInt("addTools",1);// make sure the tools will be added again
		if (_Sip.length()>0)
		{
			_Sip[0].dbErase();
			_Sip.setLength(0);
		}
	}
// trigger 1||2: Rotate X-Axis 90
	int bRotateByZ=_Map.getInt("rotateByZ");
	if (_bOnRecalc && (_kExecuteKey==sTrigger[1] || _kExecuteKey==sTrigger[2]))
	{
		if (bRotateByZ) bRotateByZ =false;
		else bRotateByZ =true;
		_Map.setInt("rotateByZ",bRotateByZ);
		_Map.setInt("addTools",1);// make sure the tools will be added again
		if (_Sip.length()>0)
		{
			_Sip[0].dbErase();
			_Sip.setLength(0);
		}		
	}
	
// trigger 3: Set X-Direction
	if (_bOnRecalc && _kExecuteKey==sTrigger[3])
	{
		// if a user direction has been set it will have priority
		Vector3d vxUser;
		PrPoint ssP("\n" + T("|Select next point in x-direction|"),_Pt0); 
		if (ssP.go()==_kOk) 
		{ // do the actual query
			Point3d ptLast = ssP.value(); // retrieve the selected point
			ptLast = ptLast - vz*vz.dotProduct(_Pt0-ptLast);
			vxUser= ptLast-_Pt0;
			if (!vxUser.bIsZeroLength())
			{
				vxUser.normalize();	
				_Map.setVector3d("vxUser",vxUser);
				_Map.setInt("addTools",1);// make sure the tools will be added again							
				if (_Sip.length()>0)
				{
					_Sip[0].dbErase();
					_Sip.setLength(0);
				}				
			}
		}
	}	
// trigger 4: Empty
	if (_bOnRecalc && _kExecuteKey==sTrigger[4])
	{
		//reportNotice("\n" + _kExecuteKey + " not implemented");
	}	
// trigger 5: Select import text
	if (_bOnRecalc && _kExecuteKey==sTrigger[5])
	{
		Entity ent = getEntity(T("|Select Text|"));
		if (ent.typeDxfName()=="TEXT")	
		{
			ent.attachPropSet("hsbText");
			Map mapEnt = ent.getAttachedPropSetMap("hsbText");
			_Map.setString("TEXT",mapEnt.getString("Text"));
			if (ent.color()==nCColor)
				_Map.setString("PanelProductionType","C");
			else
				_Map.setString("PanelProductionType","L");						
		}		
		else
		{
			reportNotice("\n" + T("|Entity must be of type TEXT and not of type|") + " " + ent.typeDxfName());	
		}
	}			
// trigger 6: accept conversion
	if ((_bOnRecalc && _kExecuteKey==sTrigger[6]) || _Map.getInt("ConversionAccepted"))
	{
	// don't prompt for the tsl's which will be remote triggered to accept conversion	
		if (!_Map.getInt("ConversionAccepted"))
		{
		// selection of other conversion tsl's	
			PrEntity ssE(T("|Select other|") + " " + scriptName() + " Tsl(s)" + " " + T("|(optional)|"), TslInst());
	  		Entity ents[0];
			if (ssE.go())
		   	ents= ssE.set();
	
		// validate sset
			for (int i=0;i<ents.length();i++)
			{
				TslInst tsl = (TslInst)ents[i];
				Map map = tsl.map();
				map.setInt("ConversionAccepted",true);
				tsl.setMap(map);
			}
		}		
		
	// add gravity if flagged
		if(bAddGravity &&_Sip.length()>0)
		{
			sScriptname = "hsbShowCenterOfGravity";
			if (bReportConversionDetails) reportNotice("\n   Adding " + sScriptname);
			entAr.setLength(0);
			entAr.append(_Sip[0]);
			tslNew.dbCreate(sScriptname, vUcsX,vUcsY,gbAr, entAr, ptAr, 
				nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance	
			tslNew.setPropValuesFromCatalog(T("|_LastInserted|"));	
			if (!tslNew.bIsValid())
			{
				reportMessage("\n"+scriptName() + ": " + T("|Warning on panel|") + " " + sLabel);
				reportMessage("\n"+T("|Display of Center of Gravity could not be created.|")+"\n******************************************************");
			}		
		}		
		
	// add number/description if flagged
		if(bAddNumber &&_Sip.length()>0)
		{
			sScriptname = "Stora-Beschriftung";
			if (bReportConversionDetails) reportNotice("\n   Adding " + sScriptname);
			entAr.setLength(0);
			gbAr.setLength(0);			
			entAr.append(_Sip[0]);
			mapTsl = Map();
			mapTsl.setInt("Mode",1);
			mapTsl.setString("CatalogEntry",sAddNumber);
			// make sure it starts with 1 if no token found
			int n = sLabel.token(0).atoi();
			if (n<=0)n=1;
			mapTsl.setInt("mainpos",n);
			mapTsl.setString("level",grThis.namePart(1));				
			mapTsl.setString("subpos",sLabel.token(1));					
			
			tslNew.dbCreate(sScriptname, vUcsX,vUcsY,gbAr, entAr, ptAr, 
				nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance		
		}	
		
	// set color of sip
		int nGrade = sArGrade.find(sGrade);
		if (_Sip.length()>0 && nGrade>-1 && nGrade<nArGradeColor.length())
			_Sip[0].setColor(nArGradeColor[nGrade]);			
		
	// conversion ended, erase the dummy and the tsl
		if (bm.bIsValid())bm.dbErase();
		eraseInstance();
		return;
	}
	
// alter vectors depending on actions or settings
// repos vecs to make sure Z is smallest direction
	if (bm.dD(vy)<bm.dD(vz))
	{
		vy = bm.vecZ();	
		vz = vx.crossProduct(vy);
	}

// panel production type recognized
	if (_Map.getString("PanelProductionType")=="C")
	{	
		Vector3d vxTmp = vy;
		if (vxTmp.isParallelTo(_ZW) && !vxTmp.isCodirectionalTo(_ZW))
			vxTmp*=-1;
		_Map.setVector3d("vxUser",vxTmp);	
			vy.vis(_Pt0,21);	
	}
// user direction has been set
	if (_Map.hasVector3d("vxUser"))
	{
		vx = _Map.getVector3d("vxUser");	
		vy = vx.crossProduct(-vz);
	}


// default vz to _ZW if not wall elements
	if (!vz.isPerpendicularTo(_ZW) && vz.dotProduct(_ZW)<0)
		vz*=-1;

// flip Z			
	if (_Map.getInt("flipDir")==-1)
	{
		vz*=-1;
		//vx*=-1;		
	}
			
	vx.vis(_Pt0,1);
	vy.vis(_Pt0,3);
	vz.vis(_Pt0,150);		

// get the bounds of the body
	double dBounds[0];
	dBounds.append(bd.lengthInDirection(vx));
	dBounds.append(bd.lengthInDirection(vy));
	dBounds.append(bd.lengthInDirection(vz));
	Point3d ptExtrZ[] = bd.extremeVertices(vz);


// extract data from a potential import text
	if(_Map.getString("TEXT").length()>0)
	{
	// the token is: <main number>;<sub number>;<Grade>	
		String sToken;
		String sText =	_Map.getString("TEXT");


	// DMH Text analysis
		if (nImportRule==0)
		{
		// delete potential substring 'Teil '
			sText.makeUpper();
			int i = sText .find("TEIL ",0);
			if (i>-1)
				sText.delete(i,5);
				
		// tokenize the importnumber
			String sTrunc = sText;
			int n = sTrunc.find("-",0);	
			
		// main number
			if (n>-1)
			{
				sToken = sTrunc.left(n).atoi();
				sTrunc.delete(0,n+2);	
				sToken=sToken+";";
			}					
			// sub number
			n = sTrunc.find("-",0);	
			if (n>-1)
			{
				String s = sTrunc.left(n);
				// remove leading zeros
				for (int i = 0; i < s.length(); i++)
				{
					if (s.left(1)=="0")
						s = s.right(s.length()-1);
					else
						break;		
				}
				sToken = sToken+s;
				sTrunc.delete(0,n+1);
				// the remaining trunc could be 'VI O', 'VI U' or similar, purge if it starts with VI
				if (sTrunc.left(2)=="VI") sTrunc ="VI";
				sTrunc.trimLeft().trimRight();
				// Grade	
				sToken=sToken+";"+sTrunc.makeUpper();
			}
		}
	// end DMH text
	// Eurban Text analysis
		if (nImportRule==1)
		{
			sToken = sText;	
		}	
		sToken.trimLeft().trimRight();
		sLabel.set(sToken);
		
	// clear the content of the text string in map to avoid repetitive data extraction	
		_Map.setString("Text","");			
	}// END extract data from a potential import text

// change the grade token of the label if the property changes
	if (_kNameLastChangedProp == sPropName1)
	{
		int i = sLabel.find(";",sLabel.find(";",0)+1);
		String s = sLabel.left(i) + ";" + sGrade;	
		sLabel.set(s);
	}

// collect all available sip style which could match the given thickness
	int nStyleName = sArStyleName.find(sStyleName);
	SipStyle sipStylesAll[]=SipStyle().getAllEntries();	
	SipStyle sipStyles[0];
	SipStyle sipStyleThis;
	
	if (nStyleName==0)
	{
		for(int i=0;i<sipStylesAll.length();i++)
		{
			if (abs(bm.dD(vz)-sipStylesAll[i].dThickness())<dEps)
			{
				sipStyles.append(sipStylesAll[i]);	
				if(_bOnDebug) reportMessage("\nadded Style " + sipStylesAll[i].entryName());	
			}
		}
	// if no valid sipStyle is found, alert user and stopp execution
		if (sipStyles.length()<1 && !_bOnDebug)
		{
			reportMessage("\n******** "+scriptName() + ": " + T("|Invalid list of panel styles|")+" ********");
			reportMessage("\n"+T("|No matching style could be detected. Please import panel styles.|") + " " + T("|Tool will be deleted.|"));	
			reportMessage("\n**********************************************************************************************");
			eraseInstance();
			return;
		}	
	// get panel style from selected production type
		String sPanelProductionType = _Map.getString("PanelProductionType");
		for(int i=0;i<sipStyles.length();i++)
		{
			String s = sipStyles[i].entryName().makeUpper();
			// trim CLT anything
			int n = s.find("CLT",0);	
			if (n>-1)
				s = s.delete(0,n+3);
			s=s.trimLeft().trimRight();	
			if (s.find(sPanelProductionType ,0)>-1)
			{
				sipStyleThis = sipStyles[i];
				if (sipStyleThis.bIsValid())
					sStyleName.set(sipStyleThis.entryName());
				if(_bOnDebug) reportMessage("\nthis Style is" + sipStyleThis.entryName());		
				break;
			}
		}
			
	}
	else
	{
		for(int i=0;i<sipStylesAll.length();i++)
			if(sipStylesAll[i].entryName().makeUpper() == sStyleName.makeUpper())
			{
				sipStyleThis = sipStylesAll[i];	
			}
	}	

// style could not be detected. stopp execution until valid style selected
	if (!sipStyleThis.bIsValid())
	{
		dp.draw(T("|Select Panel Style|"),_Pt0,vx,vy,0,0,_kDevice);	
		return;		
	}


// get tools from dummy beam
	AnalysedTool tools[] = bm.analysedTools();
	AnalysedBeamCut abc[] = AnalysedBeamCut().filterToolsOfToolType(tools);
	AnalysedCut cuts[] = AnalysedCut().filterToolsOfToolType(tools);
	int bCutAdded[cuts.length()];// flag if a cut has been added
	if (bDebugAbc)
		for(int i=0;i<abc.length();i++)
			abc[i].quader().vis(i);
	if (bDebugCuts)
		for(int i=0;i<cuts.length();i++)
		{
			String s = cuts[i].toolSubType();
			if (s==_kACPerpendicular)
			{
				cuts[i].normal().vis(cuts[i].ptOrg(),i);
				//reportNotice("\ni"+i + " skipped");
				//continue;
			}
			
		}


// the ref plane
	Plane pn(_Pt0 - vz*.5*bm.dD(vz),vz);
	
// get a shadow and pp's of every side 
	PlaneProfile ppEnvelope,ppEnvelopeOpp, ppShadow ; 
	ppEnvelope =  bd.extractContactFaceInPlane(pn,dEps);
	ppEnvelopeOpp=  bd.extractContactFaceInPlane(Plane(_Pt0 + vz*.5*bm.dD(vz),vz),dEps);
	ppShadow = ppEnvelope;
	ppShadow.unionWith(ppEnvelopeOpp);
	//ppEnvelope.transformBy(vy*bm.dD(vy)*3);
	//ppEnvelope.vis(0);
	//ppEnvelopeOpp.transformBy(vy*bm.dD(vy)*3);
	//ppEnvelopeOpp.vis(1);
	//ppShadow .transformBy(vy*bm.dD(vy)*2);
	//ppShadow.vis(3);

// get the hull
	PLine plEnvelope(vz);
	PLine plRings[]=ppEnvelope.allRings();
	int bIsOp[] = ppEnvelope.ringIsOpening();
	for(int r=0;r<plRings.length();r++)
		if (!bIsOp[r] && plEnvelope.area()<plRings[r].area())
			plEnvelope=plRings[r];	
	ppEnvelope = PlaneProfile(plEnvelope);		
	//plEnvelope.vis(4);


// get boxed hull
	// avoids multiple vertices (tolerance issue)
	LineSeg lsHull = ppEnvelope.extentInDir(vx);
	PLine plHull(vz);
	plHull.createRectangle(lsHull,vx,vy);
	PlaneProfile ppHull(plHull);
	//ppHull.vis(3);

// stretch the envelope to the extents if a codirectional perp cut is found
	// this is required on some situations where beamcuts are manipulating at the edge of a panel (like rabbets)
	//analyze segments and stretch to edge (AnalysedCuts) 
	// sample dwg: Goeller, panel 10
	{
		for(int c=0;c<cuts.length();c++)
		{
			if(cuts[c].toolSubType()!=_kACPerpendicular) continue;
			
			Point3d ptEnvelope[] = plEnvelope.vertexPoints(false);
			for(int p=0;p<ptEnvelope.length()-1;p++)
			{
				Vector3d vxSeg,vySeg;
				LineSeg ls(ptEnvelope[p],ptEnvelope[p+1]);
				vxSeg = ptEnvelope[p+1]-ptEnvelope[p];
				vxSeg.normalize();	
				vySeg = vxSeg.crossProduct(vz);
				if (!ppEnvelope.pointInProfile(ls.ptMid()+vySeg*U(1))==_kPointOutsideProfile)
					vySeg*=-1;	
				
				if (vySeg.isParallelTo(cuts[c].normal()))
				{				
					Point3d pt[] = ppEnvelope.getGripEdgeMidPoints();

				// determine which point is closest to _PtG[0]
					int nInd = -1;
					double dDistMin = 0;
					for (int q=0;q<pt.length();q++)
					{
						double dDist = Vector3d(ls.ptMid()-pt[q]).length();
						if (q==0 || dDist<dDistMin) 
						{
							dDistMin = dDist;
							nInd = q;
						}
					}
				
					if (nInd>=0 && Vector3d(pt[nInd]-ppHull.closestPointTo(pt[nInd])).length()<dEps && 
						vySeg.dotProduct(cuts[c].ptOrg()-pt[nInd])>U(1)) 
					{
						double dMove = vySeg.dotProduct(cuts[c].ptOrg()-pt[nInd]);
						Point3d ptStretch = pt[nInd] + vySeg*dMove;
						//ptStretch.vis(2);vySeg.vis(pt[nInd],3);
						ppEnvelope.moveGripEdgeMidPointAt(nInd, ptStretch -pt[nInd]);
					}
				}
			}// next p
		}// next c
		
		PLine pl[] = ppEnvelope.allRings();
		if (pl.length()>0) plEnvelope = pl[0];
		
		//plEnvelope.vis(4);
	
		// redefine the shadow
		ppShadow = ppEnvelope;
		ppShadow.unionWith(ppEnvelopeOpp);
		
		// also stretch the edge if a beamcut which is parallel to the edge and has it's free directions
		// codirectional to -vz and vySeg

		ppShadow.vis(2);
		ppShadow.transformBy(-vz*U(400));
		
		for(int c=0;c<abc.length();c++)
		{
			Vector3d vxBc=abc[c].coordSys().vecX(),vyBc=abc[c].coordSys().vecY(),vzBc=abc[c].coordSys().vecZ();	
			Quader qdr = abc[c].quader();
			
			//if(abc[c].toolSubType()!=_kACPerpendicular) continue;
			
			Point3d ptEnvelope[] = plEnvelope.vertexPoints(false);
			for(int p=0;p<ptEnvelope.length()-1;p++)
			{
				Vector3d vxSeg,vySeg;
				LineSeg ls(ptEnvelope[p],ptEnvelope[p+1]);
				vxSeg = ptEnvelope[p+1]-ptEnvelope[p];
				vxSeg.normalize();
				// ignore non parallels
				if (!vxSeg.isParallelTo(qdr.vecD(vxSeg)))continue;
		// ignore beamcuts on opposite side
		if (abc[c].bIsFreeD(qdr.vecD(vz)))continue;
				
				vySeg = vxSeg.crossProduct(vz);
				if (!ppEnvelope.pointInProfile(ls.ptMid()+vySeg*U(1))==_kPointOutsideProfile)
					vySeg*=-1;
				
				// ignore beamcuts not on edge
				if (abc[c].bIsFreeD(qdr.vecD(-vySeg)))continue;
				vySeg.vis(ls.ptMid(),p);
				qdr.vis(p);
				
				// all conditions apply: stretch to closest edge of shadow contour
				Point3d ptTo = ppShadow.closestPointTo(ls.ptMid());
				double dMove = vySeg.dotProduct(ptTo-ls.ptMid());
				ptTo.vis(2);

				Point3d pt[] = ppEnvelope.getGripEdgeMidPoints();

			// determine which point is closest to _PtG[0]
				int nInd = -1;
				double dDistMin = 0;
				for (int q=0;q<pt.length();q++)
				{
					double dDist = Vector3d(ls.ptMid()-pt[q]).length();
					if (q==0 || dDist<dDistMin) 
					{
						dDistMin = dDist;
						nInd = q;
					}
				}
			
				if (nInd>=0 && dMove>dEps) 
				{
					Point3d ptStretch = pt[nInd] + vySeg*dMove;
					ptStretch.vis(2);vySeg.vis(pt[nInd],3);
					ppEnvelope.moveGripEdgeMidPointAt(nInd, ptStretch -pt[nInd]);
				}	
			}// next p
		}// next c		

		pl = ppEnvelope.allRings();
		if (pl.length()>0) plEnvelope = pl[0];
		//plEnvelope.transformBy(vz*U(400));
		//plEnvelope.vis(4);
		//plEnvelope.transformBy(-vz*U(400));	
	// redefine the shadow
		ppShadow = ppEnvelope;
		ppShadow.unionWith(ppEnvelopeOpp);			
	}

	
// collect projected opening shapes of all abc's
	PLine plOpeningsAbc[0];
	for(int i=0;i<abc.length();i++)
	{
		PlaneProfile pp=abc[i].cuttingBody().getSlice(pn);
		//pp.vis(1);

	}	


// create the sip and set XY plane and graindirection
	Sip sip;
	if (_Sip.length()<1)
	{
		sip.dbCreate(plEnvelope,sipStyleThis.entryName(),1);
		_Sip.append(sip);
	}
	else
		sip = _Sip[0];	
	
// exit if sip is not valid
	if (!sip.bIsValid())	
	{
		reportNotice("\n" + scriptName() + ": " + T("|conversion is invalid.|")	);
		eraseInstance();
		return;		
	}
		
// realign vecs for wall like conversions
	if (vz.isPerpendicularTo(_ZW) && vx.isPerpendicularTo(_ZW) && nImportRule==0)
	{
		sip.setXAxisDirectionInXYPlane(_ZW);
	}
// set x-axis to longest panel edge	
	else if (!_Map.hasVector3d("vxUser"))
	{
		sip.setXAxisDirectionInXYPlane(vx);
		if (sip.dL()<sip.dW())
			sip.setXAxisDirectionInXYPlane(vy);				
	}
	else
		sip.setXAxisDirectionInXYPlane(vx);				
			
// rotate by z
	if(bRotateByZ)
	{
		sip.setXAxisDirectionInXYPlane(sip.vecY());		
	}

// set properties and assign
	sip.setLabel(sLabel);
	if (sArGrade.find(sGrade)>-1) 
		sip.setGrade(sGrade);
	else if (sGrade == T("|Auto|") && sLabel.token(2)!="")
	{	
		if (sArGrade.find(sLabel.token(2))>-1) 
			sip.setGrade(sLabel.token(2));			
		else
		{
			sip.setGrade(sArGrade[1]);
		}		
		sGrade.set(sip.grade());		
	}
	else
		sip.setGrade("");

// assign to 3rd level group with sip name
	Group grSip;
	// replace '/'
	String sImportNumber = sLabel.token(0).trimRight("/");
	if (sLabel.token(1)!="") sImportNumber = sImportNumber +"_" + sLabel.token(1).trimRight("/");
	if (grThis.namePart(0)!="" && grThis.namePart(1)!="")
		grSip=Group(grThis.namePart(0)+"\\" + grThis.namePart(1) + "\\" + sImportNumber);		
	if (!bAddNumber)
	{	
		if (!grSip.bExists())
			grSip.dbCreate();
		grSip.addEntity(sip,true);				
	}		
		
		

// preview data
	String sPreviewTxt[0],sPreviewKey[0];
	sPreviewKey.append("#");
	if (sLabel.length()>0)		sPreviewTxt.append(sLabel);
	else								sPreviewTxt.append("?");
	// style
	sPreviewKey.append(T("|Style|"));
	if(!sipStyleThis.bIsValid())	sPreviewTxt.append("?");
	else									sPreviewTxt.append(sipStyleThis.entryName());	
	// surface Grade
	sPreviewKey.append("OQ");	
	if(sip.grade()=="")				sPreviewTxt.append("?");
	else									sPreviewTxt.append(sip.grade());	
	// geometry
	sPreviewKey.append("XYZ");	
	sPreviewTxt.append(sip.dL() +"x" + sip.dW() +"x" +sip.dH());	


// display direction
	Vector3d vxSip=vx,vySip=vy;
	if (_Sip.length()>0 && !_Sip[0].vecX().isParallelTo(vx))
	{
		vxSip=_Sip[0].vecX();
		vySip=_Sip[0].vecX().crossProduct(-vz);
	}


// find potential drill solids
	Map mapDrills = _Map.getMap("Drill[]");

// show conversion errors
	// sample dwg: Goeller, panel 10
	if (_Sip.length()>0)
	{
		Body bdSolid = bd;			
		Body bdSip = _Sip[0].realBody();	


		// the volume comparison causes differences if solid drills are added. solid drills have a cylindrical shape
		// while the tool works with a reduced accuracy (polygonal) 
		/*
		for (int i=0;i<mapDrills.length();i++)
			if (mapDrills.hasEntity(i))
			{
				Entity entDr = mapDrills.getEntity(i);
				Body bdDr = entDr.realBody();
				Point3d ptDr[] = entDr.gripPoints();
				if (ptDr.length()!=2){continue};

				Vector3d vxDr;
				vxDr = ptDr[1]-ptDr[0];
				double dDepth = vxDr.length();
				vxDr.normalize();
				
				// the drill is parallel to _ZW
				if (!vz.isParallelTo(vxDr)){continue;}
				if (!vz.isCodirectionalTo(vxDr))vxDr*=-1;
	
				// collect diameter from extreme points
				Point3d ptExtrDr[] = bdDr.extremeVertices(vx);	
				if (ptExtrDr.length()<2){continue;}		
				double dDiameter = abs(vx.dotProduct(ptExtrDr[1]-ptExtrDr[0]));
				
				
				// create an ocatgonal drill body
				CoordSys csRot;
				csRot.setToRotation(360/16,vxDr,ptDr[0]);
				Point3d ptOct = ptDr[0]+vx*.5*dDiameter;
				PLine plOct(vxDr);
				for (int j=0;j<16;j++)
				{
					plOct.addVertex(ptOct);
					ptOct.transformBy(csRot);
				}
				plOct.close();
				plOct.vis(4);

			// redefine the drill body to an oct shape to detect modelere differences
				bdDr = Body(plOct,vxDr*dDepth,-1);// = entDr.realBody();
				bdDr .vis(3);
				bdSolid.subPart(bdDr);

			}
		*/
		double d1 = bdSolid.volume();
		double d2 = bdSip.volume();
		
		double dDiff = abs(bdSip.volume()-bdSolid.volume());
		double dEpsVol = U(20);
		if (dDiff>dEpsVol )
			dp.color(1);	
		
/* 	
		// this does not work yet	
		int bFlipRefSide = false;
		if ((dDiff > dEpsVol && !_Map.hasDouble("DifferenceVolume")) ||
			_Map.getDouble("DifferenceVolume")>dDiff)
			bFlipRefSide =true;
		
		// try again with opposite ref side for NVI
		if ((sGrade=="NVI" || sGrade=="BVI") && bFlipRefSide)
		{
			setExecutionLoops(2);
			reportMessage(TN("|Try with opposite reference side for panel|") + " " + sLabel + ", " + T("|Volume|") + " " + dDiff);
			int nFlip = _Map.getInt("flipDir");
			if (nFlip==0) nFlip=1;
			nFlip*=-1;
			_Map.setInt("flipDir",nFlip);
			_Map.setInt("addTools",true);
			_Map.setDouble("DifferenceVolume", dDiff);
			if (_Sip.length()>0)
			{
				_Sip[0].dbErase();
				_Sip.setLength(0);
			}				
		}	
*/			
	}

	
// draw preview texts
	double dFlag = 3.0 * (sPreviewTxt.length()-1)/2;
	for(int i=0;i<sPreviewTxt.length();i++)
	{
		dp.draw(sPreviewKey[i] + ": ",_Pt0,vxSip,vySip,-1.1,dFlag,_kDevice);	
		dp.draw(sPreviewTxt[i],_Pt0,vxSip,vySip,1.1,dFlag,_kDevice);	
		dFlag-=3.0;
	}	

// make sure the sip is drawn in front
	sip.setDrawOrderToFront(true);

	
// ***************************************************************************************************************************************	
// after this line only tooling operations ***********************************************************************************************	
// ***************************************************************************************************************************************


if (_Map.getInt("addTools") || _bOnDebug) // this flag is altered by some context commands to execute again
{

// append openings
	Map mapAbcPoints;
	for(int r=0;r<plRings.length();r++)
	{
	// circle approximation test	
		LineSeg ls =PlaneProfile(plRings[r]).extentInDir(vx);
		Point3d ptStart = ls.ptMid();//+vz*nDir*U(1);
		PLine plCirc(vz);
		double dRadius = abs(vx.dotProduct(ls.ptStart()-ls.ptEnd()))/2;
		plCirc.createCircle(ptStart,vz,dRadius);
		
		double a = abs(plCirc.area()-plRings[r].area());

	// it is an opening in a valid sip which is most likely NOT a circle or a circle with a diameter greater than the max diam
		if (bIsOp[r] && _Sip.length()>0 && (a>pow(U(2),2) || dRadius*2>dMaxDrillDiam))
		{
			_Sip[0].addOpening(plRings[r],false);
			mapAbcPoints.appendPoint3dArray("points",plRings[r].vertexPoints(false));
		}
	}
	
// analyze segments of opening (AnalysedBeamCuts) 
	for(int m=0;m<mapAbcPoints.length();m++)
	{
		Point3d ptArAbc[0];
		ptArAbc = mapAbcPoints.getPoint3dArray(m);

		for(int p=0;p<ptArAbc.length()-1;p++)
		{
			Vector3d vxSeg,vySeg;
			LineSeg ls(ptArAbc[p],ptArAbc[p+1]);
			vxSeg = ptArAbc[p+1]-ptArAbc[p];
			vxSeg.normalize();	
			vySeg = vxSeg.crossProduct(vz);
			if (ppEnvelope.pointInProfile(ls.ptMid()+vySeg*U(1))==_kPointOutsideProfile)
				vySeg*=-1;		
						
		// find the matching abc to this segment
			for(int i=0;i<abc.length();i++)
			{
				//abc[i].quader().vis(i);
				PlaneProfile pp=abc[i].cuttingBody().getSlice(pn);
				if (pp.area()<pow(dEps,2))
					pp = abc[i].cuttingBody().extractContactFaceInPlane(pn,dEps);
				pp.vis(i);
				plRings=pp.allRings();
				PLine plAbc;
				if(plRings.length()<1) {continue;} 
				else 
					plAbc= plRings[0];
				Point3d ptAbc[] = plAbc.vertexPoints(false);
				for(int q=0;q<ptAbc.length()-1;q++)
				{
					Vector3d vxSegTool,vySegTool;
					LineSeg lsTool(ptAbc[q],ptAbc[q+1]);
					vxSegTool = ptAbc[q+1]-ptAbc[q];
					vxSegTool .normalize();	
					vySegTool = vxSegTool.crossProduct(vz);
					if (pp.pointInProfile(lsTool.ptMid()+vySegTool*U(1))!=_kPointOutsideProfile)
						vySegTool*=-1;
						
				// compare with envelope segment
					if (vxSeg.isParallelTo(vxSegTool) && vySeg.isCodirectionalTo(vySegTool) && abs(vySeg.dotProduct(ls.ptMid()-lsTool.ptMid()))<U(1) && _Sip.length()>0)	// 		
					{
						//vySegTool.vis(lsTool.ptMid(),i);
						// the desired normal to stretch the edge to is the most aligned vec to the quader
						Vector3d vzStretch = abc[i].quader().vecD(vySegTool);
						//vzStretch.vis(lsTool.ptMid(),p);
						_Sip[0].stretchEdgeTo(lsTool.ptMid(),Plane(lsTool.ptMid(),vzStretch));
					}			
				}// next q
			}// next i	
		// END find the matching abc to this segment				
		}//next p
	}// next m		
// END analyze segments and stretch to edge	

// analyze segments and stretch to edge (AnalysedBeamCuts and AnalysedCuts) 
	Point3d ptEnvelope[] = plEnvelope.vertexPoints(false);
	for(int p=0;p<ptEnvelope.length()-1;p++)
	{
		Vector3d vxSeg,vySeg;
		LineSeg ls(ptEnvelope[p],ptEnvelope[p+1]);
		vxSeg = ptEnvelope[p+1]-ptEnvelope[p];
		vxSeg.normalize();	
		vySeg = vxSeg.crossProduct(vz);
		if (!ppEnvelope.pointInProfile(ls.ptMid()+vySeg*U(1))==_kPointOutsideProfile)
			vySeg*=-1;	
		if (p==11)
		vySeg.vis(ls.ptMid(),p);
						
	// find the matching abc to this segment
		for(int i=0;i<abc.length();i++)
		{
		// enlarge the abc cutting body if is a free direction
			// this catches tolerance issues of the getSlice
			Point3d pt = abc[i].ptOrg();
			double dX, dY, dZ;
			Vector3d vxBc=abc[i].coordSys().vecX(),vyBc=abc[i].coordSys().vecY(),vzBc=abc[i].coordSys().vecZ();			

			dX = abc[i].quader().dD(vxBc);
			dY = abc[i].quader().dD(vyBc);
			dZ = abc[i].quader().dD(vzBc);
			double dAr[] = {dX,dY,dZ};			
			Vector3d vAr[] = {vxBc,vyBc,vzBc};
			for (int j=0;j<vAr.length();j++)
			{
				int nDir=1;
				for (int k=0;k<2;k++)
				{
					if (abc[i].bIsFreeD(nDir*vAr[j]))
					{	
						pt.transformBy(nDir*vAr[j]*dAr[j]/2);
						dAr[j]*=2;
					}	
					nDir*=-1;
				}				
			}
			Body abcBody(pt,vxBc,vyBc,vzBc,dAr[0],dAr[1],dAr[2],0,0,0);
			//abcBody.vis(3);
			PlaneProfile pp=abcBody.getSlice(pn);
			if (pp.area()<pow(dEps,2))
				pp = abcBody.extractContactFaceInPlane(pn,dEps);
			pp.vis(i);
			plRings=pp.allRings();
			PLine plAbc;
			if(plRings.length()<1) {continue;} 
			else 
				plAbc= plRings[0];
			Point3d ptAbc[] = plAbc.vertexPoints(false);
			for(int q=0;q<ptAbc.length()-1;q++)
			{
				Vector3d vxSegTool,vySegTool;
				LineSeg lsTool(ptAbc[q],ptAbc[q+1]);
				vxSegTool = ptAbc[q+1]-ptAbc[q];
				vxSegTool .normalize();	
				vySegTool = vxSegTool.crossProduct(vz);
				if (!pp.pointInProfile(lsTool.ptMid()+vySegTool*U(1))!=_kPointOutsideProfile)
					vySegTool*=-1;
				if (q==1 && p==13 && vxSeg.isParallelTo(vxSegTool) && vySeg.isCodirectionalTo(vySegTool))
				{
					vySegTool.vis(lsTool.ptMid(),5);	
					//reportNotice("\nd=" +abs(vySeg.dotProduct(ls.ptMid()-lsTool.ptMid()))	);
				}
			// compare with envelope segment
				if (vxSeg.isParallelTo(vxSegTool) && vySeg.isCodirectionalTo(vySegTool) && abs(vySeg.dotProduct(ls.ptMid()-lsTool.ptMid()))<U(1) && _Sip.length()>0)	// 		
				{
					//vySegTool.vis(lsTool.ptMid(),i);
					// the desired normal to stretch the edge to is the most aligned vec to the quader
					Vector3d vzStretch = abc[i].quader().vecD(vySegTool);
					vzStretch.vis(lsTool.ptMid(),p);
					_Sip[0].stretchEdgeTo(ls.ptMid(),Plane(ls.ptMid(),vzStretch));
				}			
			}// next q
		}// next i	
	// END find the matching abc to this segment					
					
	// find the matching cut to this segment	
		for(int i=0;i<cuts.length();i++)
		{
			
			
		// ignore perp cuts or cuts which have already been added
			if(cuts[i].toolSubType()==_kACPerpendicular || bCutAdded[i])	
				continue;
		
		// test if the body points are all closed to the ref or opposite plane
			int bCutsFullEdge=true;
			Point3d ptBody[] = cuts[i].bodyPointsInPlane();
			for(int x=0;x<ptBody.length();x++)
			{
				double d1 = abs(vz.dotProduct(ptBody[x]-ppEnvelope.closestPointTo(ptBody[x])));
				if (d1>dEps)
				{
					double d2 = abs(vz.dotProduct(ptBody[x]-ppEnvelopeOpp.closestPointTo(ptBody[x])));
					ptBody[x].vis(x);	
					if (d2>dEps)
					{
						ppEnvelope.closestPointTo(ptBody[x]).vis(x);
						ppEnvelopeOpp.closestPointTo(ptBody[x]).vis(2);
						
						bCutsFullEdge=false;
					}
				}
				
			}

			
		// question compound cut
			Point3d ptEdge, ptOtherEdge;
			double dAngle, dBevel;		
			int bIsCompound = cuts[i].questionIsCompoundCut(cuts[i].normal(), ptEdge, ptOtherEdge, dAngle, dBevel);
			int bSegFound;
			Vector3d vxSegTool,vySegTool,vzSegTool;
			LineSeg lsTool(ptEdge,ptOtherEdge);
			if (bIsCompound)
			{
				vxSegTool = ptOtherEdge-ptEdge;	
			}
		// locate cut at envelope segment		
			else
			{
				vxSegTool = cuts[i].normal().crossProduct(-vz);vxSegTool .normalize();
				vySegTool = vxSegTool.crossProduct(vz);
				vzSegTool = vxSegTool.crossProduct(cuts[i].normal());
			// extracting the contact face gives a set of potential rings where the ptOrg could be in	
				PlaneProfile ppCut = bd.extractContactFaceInPlane(Plane(cuts[i].ptOrg(),cuts[i].normal()),dEps);
				ppCut.shrink(-dEps);
				plRings=ppCut.allRings();
				bIsOp = ppCut.ringIsOpening();
			// use the ring where the org is in
				PLine plCut;
				for(int r=0;r<plRings.length();r++)
					if (!bIsOp[r] && PlaneProfile(plRings[r]).pointInProfile(cuts[i].ptOrg())==_kPointInProfile)
						plCut=plRings[r];	
			// redefine the pp			
				ppCut =PlaneProfile(plCut);
			// project the midpoint of the pp to the ref plane	
				ptEdge = ppCut.extentInDir(vxSegTool).ptMid();
				Line ln(ptEdge,vzSegTool);
				int bHasInter = ln.hasIntersection(pn, ptEdge ) ;
				if (bHasInter && ppCut.pointInProfile(ptEdge)==_kPointInProfile && plCut.area()>pow(dEps,2))
				{
					//plCut.vis(i);		
					lsTool = LineSeg(ptEdge-vxSegTool*dEps,ptEdge+vxSegTool*dEps);
					bSegFound=true;
					ptOtherEdge = cuts[i].ptOrg();
				}
				if (!bSegFound)continue;
			}
			cuts[i].normal().vis(cuts[i].ptOrg(),i);
			vxSegTool .normalize();	
			vySegTool = vxSegTool.crossProduct(vz);
			//vxSegTool .vis(cuts[i].ptOrg(),i);
			//vySegTool .vis(cuts[i].ptOrg(),3);			
			
			if (!ppEnvelope.pointInProfile(lsTool.ptMid()+vySegTool*U(1))==_kPointOutsideProfile)
				vySegTool*=-1;
			
	
			// compare with envelope segment
			if (bIsCompound && vxSeg.isParallelTo(vxSegTool) && vySeg.isCodirectionalTo(vySegTool) && abs(vySeg.dotProduct(ls.ptMid()-lsTool.ptMid()))<U(1)  && _Sip.length()>0)
			{
			// get stretch distance
				Point3d pt[] = cuts[i].bodyPointsInPlane();
				pt = Line(ptEdge,-vySegTool).orderPoints(pt);
				double dY= vySegTool.dotProduct(pt[0]-lsTool.ptMid());
				Point3d ptStretchTo = ls.ptMid()+vySegTool*dY;
				ptStretchTo.vis(1);
				_Sip[0].stretchEdgeTo(ptStretchTo,Plane(ptStretchTo,vySegTool));
				_Sip[0].addToolStatic(Cut(cuts[i].ptOrg(),cuts[i].normal()),0);
				bCutAdded[i]=true;
				
			}

			else if (bSegFound && vxSeg.isParallelTo(vxSegTool) && vySeg.isCodirectionalTo(vySegTool) && abs(vySeg.dotProduct(ls.ptMid()-lsTool.ptMid()))<U(1)  && _Sip.length()>0)//
			{
				_Sip[0].stretchEdgeTo(lsTool.ptMid() ,Plane(lsTool.ptMid() ,cuts[i].normal()));	
				bCutAdded[i]=true;
				//reportMessage("... succesful at i ( "+ i + ")" );
			}
			else if (bIsCompound && cuts[i].toolSubType() == _kACSimpleAngled && 
				vxSeg.isPerpendicularTo(cuts[i].normal()) && 
				vySeg.dotProduct(cuts[i].normal())>0 &&
				bCutsFullEdge && 
				_Sip.length()>0)
			{
				_Sip[0].stretchEdgeTo(ls.ptMid() ,Plane(ls.ptMid() ,cuts[i].normal()));	
				bCutAdded[i]=true;
				// vxSegTool.vis(ls.ptMid(),20);
				// vySegTool.vis(ls.ptMid(),33);
				// vySeg.vis(ls.ptMid(),3);
				// reportNotice("...segment " + p + " cut " + i + "\n");//+  
				// 	"is compound: " + bIsCompound + "\n" + 
				// 	"seg found:" + bSegFound + "\n" + 
				// 	"vxSeg is par to vxSegTool: " + vxSeg.isParallelTo(vxSegTool)+ "\n" + 
				// 	"vySeg is co to vySegTool: " + vySeg.isCodirectionalTo(vySegTool)+ "\n" + 
				// 	"offset:" + abs(vySeg.dotProduct(ls.ptMid()-lsTool.ptMid()))+ "\n"
				// 	);	
			}	
			else if (bIsCompound && vxSeg.isPerpendicularTo(cuts[i].normal()) && vySeg.dotProduct(cuts[i].normal())>0 && _Sip.length()>0)
			{
				//reportNotice("...segment " + p + " static added");
				_Sip[0].addToolStatic(Cut(cuts[i].ptOrg(),cuts[i].normal()),0); 
				bCutAdded[i]=true;	
			}	
		}
				
	}//next p		
// END analyze segments and stretch to edge

	
// collect all non z-free beamcuts and apply them as static beamcuts
	for(int i=0;i<abc.length();i++)	
	{
		if (!abc[i].bIsFreeD(vz))
		{
			//abc[i].quader().vis(1);	
			Point3d pt = abc[i].ptOrg();
			double dX, dY, dZ;
			Vector3d vxBc=abc[i].coordSys().vecX(),vyBc=abc[i].coordSys().vecY(),vzBc=abc[i].coordSys().vecZ();
			dX = abc[i].quader().dD(vxBc);
			dY = abc[i].quader().dD(vyBc);
			dZ = abc[i].quader().dD(vzBc);

			// enlarge if free
			int nIsPerp;
			double dAr[] = {dX,dY,dZ};
			Vector3d vAr[] = {vxBc,vyBc,vzBc};
			for (int j=0;j<vAr.length();j++)
			{
				
				int nDir=1;
				for (int k=0;k<2;k++)
				{
					if (abc[i].bIsFreeD(nDir*vAr[j]))
					{	
						if (vAr[j].isParallelTo(vz))
							nIsPerp++;
						pt.transformBy(nDir*vAr[j]*dAr[j]/2);
						dAr[j]*=2;
					}	
					nDir*=-1;
				}				
			}// next j
			BeamCut bc(pt,vxBc,vyBc,vzBc,dAr[0],dAr[1],dAr[2],0,0,0);
			//bc.cuttingBody().vis(3);			
			if (_bOnDebug && _Sip.length()>0) _Sip[0].addTool(bc);
			else if(_Sip.length()>0)
			{
				_Sip[0].addToolStatic(bc);
			}			
		}		
	}	
	
	
// find some obvious conversion differences in the coordSys
	// sample dwg: Goeller, panel 10
	if (_Sip.length()>0)
	{
		Vector3d vxAr[] = {vx,vy,vz}, vyAr[] = {vy,vz,-vx};
		for (int v=0;v<vxAr.length();v++)
		{
			Vector3d vxView=vxAr[v],vyView=vyAr[v];
			Vector3d vzView = vxAr[v].crossProduct(vyAr[v]);
			PlaneProfile ppShadow = bd.shadowProfile(Plane(_Pt0,vzView));
	 		//ppShadow .vis(v);
			PlaneProfile ppThis = _Sip[0].realBody().shadowProfile(Plane(_Pt0,vzView));
			ppThis.subtractProfile(ppShadow);
			PLine plRings[]=ppThis.allRings();
			int bIsOp[] = ppThis.ringIsOpening();
			for(int r=0;r<plRings.length();r++)
			{
				if (!bIsOp[r])
				{
					// test if it is squared and does'nt vary much
					PlaneProfile ppRec(plRings[r]);
					LineSeg lsHull = ppRec.extentInDir(vxView);
					PLine plHull(vy);
					plHull.createRectangle(lsHull,vxView,vyView);
					ppRec= PlaneProfile(plHull);
					//plRings[r].vis(3);
					
					if (abs(plRings[r].area()-ppRec.area())<dEps)
					{
						
						//ppRec.vis(1);
						Point3d pt = lsHull.ptMid();
						double dX, dY, dZ;
						dX = abs(vxView.dotProduct(lsHull.ptStart()-lsHull.ptEnd()));
						dY = abs(vyView.dotProduct(lsHull.ptStart()-lsHull.ptEnd()));
						dZ = U(20000);
						//vyView.vis(pt,1);
						if (dX<=0 || dY<=0 ||dZ<=0) continue;
						BeamCut bc(pt,vxView,vyView,vzView,dX,dY,dZ,0,0,0);
						//bc.cuttingBody().vis(v);					
						if (_bOnDebug && _Sip.length()>0) _Sip[0].addTool(bc);
						else if(_Sip.length()>0)
						{
							_Sip[0].addToolStatic(bc);
						}
					}
				}
			}// next r
		}	// next v
	}
	

		
// drill conversion
if (_Sip.length()>0)
{
	Sip sip = _Sip[0];
	if (bReportConversionDetails) reportNotice("\n   Testing faces...");
	
	String sArSide[] = {T("|Reference Side|"),T("|Opposite Side|")};
	sScriptname = "hsbPanelDrill";
	entAr.setLength(0);
	entAr.append(sip);
	mapTsl = Map();

// the slice test will search circular openings on each side of the panel to insert a drill instance to the panel
// loop sides
	int nDir=-1;
	for (int p=0;p<ptExtrZ.length();p++)
	{
		PlaneProfile ppZ = bd.getSlice(Plane(ptExtrZ[p],vz*nDir));

		// collect circle alike openings
		PLine plRings[] = ppZ.allRings();
		int bIsOp[] = ppZ.ringIsOpening();
		for (int r=0;r<plRings.length();r++)
			if (bIsOp[r])
			{
				//plRings[r].vis(r);
			// test approx circle
				LineSeg ls =PlaneProfile(plRings[r]).extentInDir(vx);
				Point3d ptStart = ls.ptMid();//+vz*nDir*U(1);
				PLine plCirc(vz);
				double dRadius = abs(vx.dotProduct(ls.ptStart()-ls.ptEnd()))/2;
				plCirc.createCircle(ptStart,vz,dRadius);
				
				double a = abs(plCirc.area()-plRings[r].area());
				if (a<pow(U(2),2))
				{
				// detect depth
					Point3d ptIntDepth[0];
					Body bdCyl (ptStart ,ls.ptMid()-vz*nDir*dBounds[2],U(1));
					bdCyl.intersectWith(bd);										
					ptIntDepth= bdCyl.extremeVertices(-nDir*vz);
		
					double dDepth;
				// if it does not return intersection points it is a through	
					if (ptIntDepth.length()<1 && p>0)
					{
						if (bReportConversionDetails) reportNotice("\n      ignored through drill R=" +dRadius);
						continue;
					}
					else if (ptIntDepth.length()<2)
					{
						if (bReportConversionDetails) reportNotice("\n      through drill R=" +dRadius);
						dDepth = dBounds[2]*2;
					}
				// not a through		
					else
					{
						dDepth = abs(vz.dotProduct(ptIntDepth[0]-ptStart));
						if (bReportConversionDetails) reportNotice("\n      drill R=" +dRadius + " depth= " +dDepth);	
					}
					
				// add tsl
					ptAr.setLength(0);
					ptAr.append(ptStart);
					dArProps.setLength(0);
					dArProps.append(dRadius*2);
					dArProps.append(dDepth);
					
					sArProps.setLength(0);
					sArProps.append(sArSide[p]);
					tslNew.dbCreate(sScriptname, vUcsX,vUcsY,gbAr, entAr, ptAr, 
						nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance		
				}
			}	
		nDir*=-1;
	}	// next p side
	
// solid based drill conversion
	int nQtyConverted;
	for (int i=0;i<mapDrills.length();i++)
	{
		if (mapDrills.hasEntity(i))
		{
			Entity entDr = mapDrills.getEntity(i);
			Point3d ptDr[] = entDr.gripPoints();
			if (ptDr.length()!=2){continue;}

			Body bdDr = entDr.realBody();
			Vector3d vxDr;
			vxDr = ptDr[1]-ptDr[0];
			double dDepth = vxDr.length();
			vxDr.normalize();
			
			// the drill is parallel to _ZW
			if (!vz.isParallelTo(vxDr)){continue;}
			if (!vz.isCodirectionalTo(vxDr))vxDr*=-1;

			// collect diameter from extreme points
			Point3d ptExtrDr[] = bdDr.extremeVertices(vx);	
			if (ptExtrDr.length()<2){continue;}		
			double dDiameter = abs(vx.dotProduct(ptExtrDr[1]-ptExtrDr[0]));
	
			// validate location: one of the grips has to be on one surface
			String sThisSide = sArSide[0];
			double dDistanceToPlane = abs(vz.dotProduct(ptDr[0]-ptExtrZ[0]));
	
		// swap reference side if the offset to the plane is > 0 and the drill is not through		
			if (dDistanceToPlane>dEps && abs(dDepth-sip.dD(vz))>dEps)
			{
				ptDr.swap(0,1);
				sThisSide = sArSide[1];
			}

			//bdDr.vis(2);	
			
			
		// add tsl
			ptAr.setLength(0);
			ptAr.append(ptDr[0]);
			dArProps.setLength(0);
			dArProps.append(dDiameter);
			dArProps.append(dDepth);
			sArProps.setLength(0);
			sArProps.append(sThisSide);
			
			tslNew.dbCreate(sScriptname, vUcsX,vUcsY,gbAr, entAr, ptAr, 
				nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance	
			reportNotice(".");		
			nQtyConverted++;					
		}	
	}	

	if(mapDrills.length()>1) reportNotice("\n   "  +nQtyConverted+ " " + T("|conversions inserted.|"));		
}// end slice test	



_Map.setInt("addTools",0);

}// end add tools		
	//bm.dbErase();
	//eraseInstance();
	return;
	
	
	
		





#End
#BeginThumbnail





#End
