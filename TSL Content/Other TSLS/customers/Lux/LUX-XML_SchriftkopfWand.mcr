#Version 8
#BeginDescription
/// Version 2.5   16.06.2010   th@hsbCAD.de
/// Aktualisierung der WandMarkierung wird erzwungen




























#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 2
#MinorVersion 5
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses TSL erzeugt einen Schriftkopf mit den Stammdaten
/// </summary >

/// <remark Lang=en>
/// Lux Haus  design copyright applies
/// </remark>

/// History
/// Version 2.5   16.06.2010   th@hsbCAD.de
/// Aktualisierung der WandMarkierung wird erzwungen
/// Version 2.4   07.05.2010   th@hsbCAD.de
/// WBZ Beschriftung wieder Teil der Markierung
/// Version 2.3   06.05.2010   th@hsbCAD.de
/// Zeitmanagement, Gewichtsberechnung und WBZ Beschriftung ist nun Teil von LUX-XML Schriftkopfwand
/// neue Kontextbefehle
///    - Gewichtsdefinition neu einlesen: erforderlich, wenn sich die Gewichtsdefinition geändert hat (Vorlage!)
///    - Detailreport zeigen: listet die Teilpositionen zur Gewichtsdefinition im Textfenster
///    - Wandmarkierung einfügen: die Wandmarkierung wird nur einmal für jedes Element erzeugt, mit
////     diesem Befehl kann die Markierung aus dem Layout eingefügt werden
/// Version 2.2   29.03.2010   th@hsbCAD.de
/// Es werden keine Markierungen für Deckenelemente ergänzt
/// Version 2.1   22.09.2009   AL
///  - Wand-Bezeichnung QS + GW für Gaubenseitenwände hinzu
/// Version 2.0   18.08.2009   th@hsbCAD.de
///  - Gewichsausgabe integriert
/// Version 1.9   01.04.2009   AL
///  - Aktualisiert
/// Version 1.8   14.07.2008   AL
///  - Text "AW-Dämmung" wird auch bei GZ, GS, KN und KS angezeigt!
/// Version 1.7   21.04.2008   AL
///  - AW-Dämmung optimiert
/// Version 1.6   25.03.2008   AL
///  - AW-Dämmung ergänzt
/// Version 1.5   26.03.2007   AL
///  - Wandstärke wird nicht mehr von der Hülle abgeleitet, sondern von den Einzelen Zonen-Dicken. Diese werden addiert. Z.279
/// Version 1.4   21.02.2007   AL
///    - Daten ergänzt/geä.
/// Version 1.3   25.01.2007   AL
///    - bugfix MW
/// Version 1.2   15.01.2007   AL
///    - Daten ergänzt/geä.
/// Version 1.1   29.08.2006   th@hsbCAD.de
///    - Kniestock spezifische Daten ergänzt
/// Version 1.0   18.05.2006   th@hsbCAD.de
///    - basiert auf LUX-Stammdaten 3.0
///    - Daten werden aus XML Datei des Stammverzeichnisses gelesen und aktualisiert
///    - Umlaute sind zulässig
///    - WBZ-Beschriftung integriert

	Unit(1,"mm"); // script uses mm
	double dEps = U(.1);
	
	String sScaleAr[] = {"1:10","1:25", "1:50", "1:100", "1:200", "1:500"};
	PropString sPath (1, "", T("Path"));
	PropString sScale(0,sScaleAr,"Scale",2);
	
	// check for linked TSL's
	String sTSLtoCheck[] = {"LUX-WandMarkierung"};
	int bForceModelSpace[] = {TRUE, FALSE};
	int nFound[1];// !! index must correspond with number of tsl-names in sTSLtoCheck !!
	
	String sInfoOverwrite[7];
	String sArOutsideWalls[] = {"A", "B", "C", "D", "E", "F",  "G", "H"};

// on insert
	if (_bOnInsert) {
	  showDialog();
	  //reportMessage("\n" + T("After inserting you can change the OPM value to set the direction, and the zone.");
	   _Pt0 = getPoint(); // select point
	  Viewport vp = getViewport(T("Ansichtsfenster wählen")); // select viewport
	  _Viewport.append(vp);
	
	  return;
	}
// end insert	

// set the diameter of the 3 circles, shown during dragging
	setMarbleDiameter(U(4));
	//reportNotice("\n" + scriptName() + " start " + getTickCount());

// do something for the last appended viewport only
	if (_Viewport.length()==0) return; // _Viewport array has some elements
	Viewport vp = _Viewport[_Viewport.length()-1]; // take last element of array
	_Viewport[0] = vp; // make sure the connection to the first one is lost

// check if the viewport has hsb data
	if (!vp.element().bIsValid()) return;

	CoordSys ms2ps = vp.coordSys();
	CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps
	Element el = vp.element();
	CoordSys cs  = el.coordSys();
	int nZoneIndex = vp.activeZoneIndex();


// check for element type
	int bIsMultiWall = false;
	if (el.typeDxfName() == "HSB_DBMULTIELEMENT")
		bIsMultiWall = true;
		

// get path
	String sCurPath = dwgFullName();
	String sDwgName = dwgName();
	sCurPath = sCurPath.left(sCurPath.length() - sDwgName.length()-5);
	String sParPath;
		
// only if parent folder possible
	if (sCurPath.length() > 6)
	{
	// find parent
		int n;
		for (int i = 0; i < sCurPath.length(); i++)
		{
			n = sCurPath.find("\\",i);
			if (n == -1)
				break;
			sParPath = sCurPath.left(n);
		}
		sPath.set(sParPath);
	}
		
	// Map
	Map mapAutoinsert = _Map.getMap("autoInsert");	
	_Map.readFromXmlFile(sPath + "\\Stammdat.xml");
	_Map.setMap("autoInsert",mapAutoinsert);


// flag floors
	int bIsAW, bIsIW, bIsEG, bIsOG, bIsDG,bIsGZ,bIsGS,bIsKS,bIsKN,bIsQS,bIsGW;
	int bInsta, bLoad;
	String sWandNummer = el.number();
	sWandNummer.makeUpper();
	if (sWandNummer.find("EG_AW",0) > -1){
		bIsAW = TRUE;
		bIsEG = TRUE;
	}
	else if (sWandNummer.find("EG_IW",0) > -1){
		bIsIW = TRUE;
		bIsEG = TRUE;
	}
	else if (sWandNummer.find("OG_AW",0) > -1){
		bIsAW = TRUE;
		bIsOG = TRUE;
	}
	else if (sWandNummer.find("OG_IW",0) > -1){
		bIsIW = TRUE;
		bIsOG = TRUE;
	}
	else if (sWandNummer.find("DG_AW",0) > -1){
		bIsAW = TRUE;
		bIsDG = TRUE;
	}
	else if (sWandNummer.find("DG_IW",0) > -1){
		bIsIW = TRUE;
		bIsDG = TRUE;
	}
	else if (sWandNummer.find("DG_GZ",0) > -1){
		bIsGZ = TRUE;
		bIsDG = TRUE;
	}
	else if (sWandNummer.find("DG_GS",0) > -1){
		bIsGS = TRUE;
		bIsDG = TRUE;
	}
	else if (sWandNummer.find("DG_KS",0) > -1){
		bIsKS = TRUE;
		bIsDG = TRUE;
	}
	else if (sWandNummer.find("DG_KN",0) > -1){
		bIsKN = TRUE;
		bIsDG = TRUE;
	}
	else if (sWandNummer.find("DG_GW",0) > -1){
		bIsGW = TRUE;
		bIsDG = TRUE;
	}
	else if (sWandNummer.find("DG_QS",0) > -1){
		bIsQS = TRUE;
		bIsDG = TRUE;
	}

// add triggers		
	String sTrigger[] ={T("|reread weight definition|"), T("|Show detailed report|"), "Wandmarkierung einfügen"};
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);
		
// check trigger 0: read the weight definition 
	if (_bOnDbCreated || (_bOnRecalc && _kExecuteKey==sTrigger[0]) || !_Map.hasMap("weight")) 
	{
		String sPath = _kPathHsbCompany + "\\tsl\\Gewicht.xml";
		Map mapWeight;
		mapWeight.readFromXmlFile(sPath);
		_Map.setMap("weight",mapWeight);
	}


// show details
	int bShowDetails;
	if (_bOnRecalc && _kExecuteKey==sTrigger[1]) 
	{
		bShowDetails=true;
	}

// collect element objects
	Beam bm[] = el.beam();
	Sheet sh[] = el.sheet();;
	Opening op[] = el.opening();;
	TslInst tslEl[0];
	tslEl= el.tslInstAttached();

// insert wandmarkierung
	if (_bOnRecalc && _kExecuteKey==sTrigger[2]) 
	{
		Map mapAutoinsert = _Map.getMap("autoInsert");
		mapAutoinsert.setInt(dwgName()+el.handle(),false);
		_Map.setMap("autoInsert",mapAutoinsert);
	}	
// get the material/density relation
	double dZoneWeight[11];
	double dZoneVolume[11];
	String sArUnknownMaterial[0];
	String sArMat[0]; 
	double dArDens[0];
	Map mapWeight = _Map.getMap("weight");
	
	if (bShowDetails) reportMessage("\nDetailed Weight Report for Element " + el.number() + "\n   List of defined Materials");
	for(int i = 0; i <= mapWeight .length(); i++)
	{
		String sThisMat = mapWeight.keyAt(i).makeUpper();
		if(mapWeight.hasDouble(i) && sArMat.find(sThisMat)<0)
		{
			dArDens.append(mapWeight .getDouble(i));	
			sArMat.append(sThisMat);
			if (bShowDetails) reportMessage("\n   "+sThisMat + ": " + mapWeight .getDouble(i) + " kg");
		}
	}
	if (bShowDetails) reportMessage("\n");

	String m;
	int f;


// list of all beams of the element
	if (bShowDetails) reportMessage("\n   Calculation of Beam weight");
	for (int i = 0; i < bm.length(); i ++) {
		String CodeNM = bm[i].name("beamcode").token(0);
		// append weight of beams
		String m = bm[i].material().makeUpper();
		
		// ignore dummies
		if (bm[i].bIsDummy()) continue;
		
		// override undefined materials and any extrusion profile
		if (m=="")m=T("|not defined|");
		if (bm[i].extrProfile()!=_kExtrProfRound && bm[i].extrProfile()!=_kExtrProfRectangular)
		{
			m="STAHL";
			bm[i].realBody().vis(2);
		}
		int f = sArMat.find(m);
		if (f<0 && sArUnknownMaterial.find(m)<0)	sArUnknownMaterial.append(m);
		else if (f>-1)
		{
			double dVol = bm[i].realBody().volume();
			dZoneWeight[6]+=bm[i].realBody().volume() / pow(U(1000),3) * dArDens[f];
			
			if (bShowDetails) reportMessage("\n   Pos " + bm[i].posnum() + " " + bm[i].realBody().volume() / pow(U(1000),3) + "m³   " + (bm[i].realBody().volume() / pow(U(1000),3) * dArDens[f])+ " kg  Material: " + sArMat[f]);
		} 
		dZoneVolume[6] +=bm[i].realBody().volume();
	}
	if (bShowDetails) reportMessage("\n\n   Sum of " +bm.length() + " Beams   Volume: " + dZoneVolume[6]/ pow(U(1000),3)+ "m³   " + dZoneWeight[6] + " kg");
	
// weight: collect sheets
	if (bShowDetails) reportMessage("\n   Calculation of Sheet weight");
	for (int i=0;i<sh.length();i++)
	{
		int nZoneIndex = sh[i].myZoneIndex();
		int nArrayIndex = 6;
		if (nZoneIndex <0) 
			nArrayIndex= nZoneIndex+5;
		else if (nZoneIndex >0) 
			nArrayIndex= nZoneIndex+6;	
		m=sh[i].material().makeUpper();	
		f= sArMat.find(m);
		if (f<0 && sArUnknownMaterial.find(m)<0)	sArUnknownMaterial.append(m);	
		if(f > -1)
			dZoneWeight[nArrayIndex]+= sh[i].realBody().volume() / pow(U(1000),3) * dArDens[f];
			
		if (bShowDetails) reportMessage("\n\n   Pos " + sh[i].posnum() +" "  +(sh[i].realBody().volume() / pow(U(1000),3)) +"m³   " + (sh[i].realBody().volume() / pow(U(1000),3) * dArDens[f]) + " kg " + sArMat[f]+ ", total zone " + dZoneWeight[nArrayIndex]+" kg");
				
	}

// weight: collect tsl data
	for(int g = 0; g < tslEl.length(); g++)
	{
		Map mapTsl = tslEl[g].map();
		if (!mapTsl.hasMap("TSLBOM")) continue;
		Map mapBom = mapTsl.getMap("TSLBOM");
			
		// weight calculation isolation
		double dTslWeight;	
		m=mapBom.getString("Mat").makeUpper();	
		f	= sArMat.find(m);
		if (f<0 && sArUnknownMaterial.find(m)<0)	sArUnknownMaterial.append(m);
		if(f > -1)
			dTslWeight= tslEl[g].realBody().volume() / pow(U(1000),3) * dArDens[f];
		dZoneWeight[6] += dTslWeight;
		
		if (bShowDetails) reportMessage("\n\n " +tslEl[g].scriptName()+ " " + +dTslWeight + " kg");
	}


// weight definition
	double dWindowWeight;

	// preset some parameters for weight calculation
	double dWidthWindowFrame = U(120);
	double dThicknessGlass = U(20);
	double dThicknessFrame = U(68);
	String sWindowFrameMat = "S10_NH";
	String sGlassMat = "Glas";
	
	PLine plElement;
	plElement = el.plEnvelope();
	double dAreaOpening;
	double dAreaGlas;
	double dAreaWindowFrame;
	String sPropTsl;
	
	for(int i = 0; i < op.length(); i++){
		PLine plOpening;
		plOpening = op[i].plShape(); 
		dAreaOpening = plOpening.area() + dAreaOpening;
		
		TslInst tslOp[0];
		tslOp = op[i].tslInstAttached();
		for(int g = 0; g < tslOp.length(); g++){
			if (tslOp[g].scriptName() == "LOP"){
				sPropTsl = tslOp[g].propString(0);
				if (sPropTsl == T("Fenster") || sPropTsl == T("Terrassentür") || sPropTsl == T("Hauseingang")){
					PLine plTslOp = op[i].plShape();
					PlaneProfile pp (plTslOp);
					pp.shrink(dWidthWindowFrame);
					PLine plTslWin[] = pp.allRings();
					if (plTslWin.length()<1)continue;
					dAreaGlas = plTslWin[0].area() + dAreaGlas;
					dAreaWindowFrame = plTslOp.area() - plTslWin[0].area();
				}
			}
		}
		
		// frame and glas calculation for normal opening
		if (tslOp.length() < 1){
			PLine plOp;
			plOp = op[i].plShape();
			PlaneProfile pp (plOp);
			pp.shrink(dWidthWindowFrame );
			PLine plWin[] = pp.allRings();
			if (plWin.length()<1)continue;
			dAreaGlas = plWin[0].area() + dAreaGlas;
			dAreaWindowFrame = plOp.area() - plWin[0].area();
		}
	}


// combine frame, isolation and window weight
	double dAreaElement = plElement.area() - dAreaOpening;
	double dVolumeElement = dAreaElement * el.zone(0).dH();

	
	// glass
	double dVolumeWindow = dThicknessGlass * dAreaGlas;
	double dGlassWeight;
	m = sGlassMat.makeUpper();		
	f= sArMat.find(m);
	if (f<0 && sArUnknownMaterial.find(m)<0)	sArUnknownMaterial.append(m);
	if(f > -1)
		dGlassWeight = dVolumeWindow / pow(U(1000),3) * dArDens[f];
	dZoneWeight[6] += dGlassWeight ;
	if (bShowDetails) reportMessage("\n\n   Glass   Volume: " +(dVolumeWindow/ pow(U(1000),3))+"m³   " + dGlassWeight + " kg, total " + dZoneWeight[6]+" kg");
	
	
	
	// window frame
	double dVolumeFrame = dThicknessFrame * dAreaWindowFrame;
	double dWindowFrameWeight;
	m = sWindowFrameMat.makeUpper();		
	f= sArMat.find(m);	
	if (f<0 && sArUnknownMaterial.find(m)<0)	sArUnknownMaterial.append(m);
	if(f > -1)
		dWindowFrameWeight= dVolumeFrame / pow(U(1000),3) * dArDens[f];
	dZoneWeight[6] += dWindowFrameWeight;
	if (bShowDetails) reportMessage("\n\n   Windowframe  Volume: " +(dVolumeFrame/ pow(U(1000),3)) +"m³   " + dWindowFrameWeight+ " kg, total " + dZoneWeight[6]+" kg");



	
// time management export data   ----    time management export data   ----    time management export data      ----    time management export data      

	// INSULATION
	String sCode = el.code().makeUpper();	
	String sArCode[0],sArInsideWalls[] = {"I","J","K","L"};
	sArCode.append(sArOutsideWalls);
	sArCode.append(sArInsideWalls);	
	double dArThickness[] = {U(160),U(120),U(0),U(0),U(0),U(240),U(0),U(0),U(60),U(60),U(60),U(60)};
	
	int nCode = sArCode.find(sCode);
	// execute only for walls which obtain insulation
	if (nCode>-1 && nCode<dArThickness.length() && dArThickness[nCode] > 0)
	{
		// build a pp of all beams
		PlaneProfile ppFrame(cs);
		for (int b=0;b<bm.length();b++)
		{
			PlaneProfile ppBm=bm[b].envelopeBody().shadowProfile(Plane(el.ptOrg(),el.vecZ()));
			if (ppFrame.area()<pow(dEps,2))
				ppFrame = ppBm;
			else
				ppFrame.unionWith(ppBm);
		}
		
		// calculate those rings as insulation field which do not intersect with any opening
		PLine plAllRings[] = ppFrame.allRings();
		int bIsOp[]=ppFrame.ringIsOpening();
		int bIsFrameOp[bIsOp.length()];
		PlaneProfile ppInsul(cs);
		
		for (int r=0;r<plAllRings.length();r++)
		{
			if (bIsOp[r])
			{
				PlaneProfile pp(plAllRings[r]);		
				for (int o=0;o<op.length();o++)
				{
					PlaneProfile ppOp(op[o].plShape());
					PlaneProfile ppOpBefore = ppOp;
					ppOp.subtractProfile(pp);
					
					double d1,d2;
					d1 = ppOp.area();
					d2 = ppOpBefore.area();
					if (abs(ppOp.area() -ppOpBefore.area())>dEps )
						bIsFrameOp[r] = true;
				}// next o		
			}
		}// next r
		
		for (int r=0;r<plAllRings.length();r++)
		{
			if (!bIsFrameOp[r] && bIsOp[r])
				ppInsul.joinRing(plAllRings[r],_kAdd);	
		}
	
		// query insulation material from stammdat.xml
		String sInsulationMaterial = _Map.getString("AWDaemm");
		
		double dInsulationArea = ppInsul.area();
		int nQtyFields = ppInsul.allRings().length();	
		double dInsulationThickness=dArThickness[nCode];
		
		// for these wall types output two layers of insulation
		if (sCode == "K" || sCode == "L")	dInsulationArea *=2;	

		// weight calculation isolation
		double dIsolationWeight;	
		m=sInsulationMaterial .makeUpper();	
		f	= sArMat.find(m);
		if (f<0 && sArUnknownMaterial.find(m)<0)	sArUnknownMaterial.append(m);
		if(f > -1)
			dIsolationWeight = dInsulationArea * dInsulationThickness / pow(U(1000),3) * dArDens[f];
		dZoneWeight[6] += dIsolationWeight ;
		if (bShowDetails) reportMessage("\n\n   Isolation  Volume: " +(dInsulationArea * dInsulationThickness / pow(U(1000),3)) +"m³   " + dIsolationWeight + " kg Material: " + m+ ", total " + dZoneWeight[6]+" kg");
	


		Map mapItem;
		mapItem.setInt("Quantity",nQtyFields);
		mapItem.setDouble("Area",dInsulationArea ,_kArea);
		mapItem.setString("Material",sInsulationMaterial);	
		mapItem.setDouble("Thickness",dInsulationThickness);	
		ElemItem item(0,"Insulation",_Pt0,el.vecX(),mapItem );
		item.setShow(_kNo);	
		el.addTool(item);
		exportWithElementDxa(el);
	}// END execute only for walls which obtain insulation



	double dTotalWeight;
	for (int i=0;i<dZoneWeight.length();i++)
	{
		double d = dZoneWeight[i];
		dTotalWeight+=d;
	}
	if (bShowDetails) reportMessage("\n\n TOTAL: " +dTotalWeight);


// write weight to element map
	String sWeight;
	sWeight.formatUnit(dTotalWeight,2,0);
	el.setInformation(sWeight+" kg");

	
// report missing materials
	if (sArUnknownMaterial.length()>0)
	{
		el.setInformation("?" + sWeight+" kg ?");
		
		reportMessage("\n*************************************************************************\n" + 
						"Element " + el.number() + " beinhaltet Bauteile mit undefinierter Materialzuordnung." + 
						"\nDas angegebene Gewicht kann vom tatsächlichen Gewicht signifikant abweichen!")	;
		for (int i=0;i<sArUnknownMaterial.length();i++)				
			reportMessage("\n   " + sArUnknownMaterial[i]);	
	}	


// display
	Display dp(0); 
	dp.dimStyle("hsbLayout50"); // dimstyle was adjusted for display in paper space, sets textHeight

	double dxOff = U(60);
	double dxOff_A = U(80);
	double dxOff1 = U(245);
	double dxOff2 = U(321);
	double dyOff = U(6);
	double dyOff1 = U(30);
	dp.textHeight(U(3));
	dp.color(0);


// set strings from map
	String sBV = _Map.getString("BAUHERR");
	String sKV = _Map.getString("KAUFVER");


// prepare write wbz info
	String sTxt;
	String sForbiddenChars[] = {"ä", "ü", "ö", "ß", "Ä", "Ü", "Ö"};
	String sReplaceChars[] = {"ae", "ue", "oe", "ss", "Ae", "Ue", "Oe"};
	sTxt = sBV.left(3);
	
	// replace forbidden characters
	int n;
	for (int j = 0; j < sForbiddenChars.length(); j++)
	{
		for (int i = 0; i < sTxt.length(); i++)
		{
			n = sTxt.find(sForbiddenChars[j],i);
			if (n == -1)
				break;
			sTxt = sTxt.left(n) + sReplaceChars[j] + sTxt.right(sTxt.length()-n-1);
		}	// next j
	}// next i
	sTxt = sTxt.left(3);
	sTxt = sKV.left(5) + "_" + sTxt + "_" + el.number().left(8) + "_";
	
	// write wbz info
	for(int i = 0; i < bm.length(); i++)
		bm[i].setLabel(sTxt + bm[i].posnum());		

	
// declare table array
	String sTableKey[0];
	String sTableValue[0];

// actions depending on attached tsl's
	for (int i = 0; i < tslEl.length(); i++) {
		String sTSLName = tslEl[i].scriptName();
		sTSLName.makeUpper();

	// flag list of tsl's to check if aleady attached to element
		int nCnt;
		for (int j = 0; j < sTSLtoCheck.length(); j++){
			String sTSLNameToCheck = sTSLtoCheck[j];
			sTSLNameToCheck.makeUpper();
			if (sTSLName == sTSLNameToCheck){
				if (j==0 && bIsMultiWall){ // wandmarkierung
					Map map;
					map = tslEl[i].map();
					if (!map.hasInt("bMWMarking"))
						tslEl[i].dbErase();
					else{//15.12.2006
						nFound[nCnt] = TRUE;
						nCnt++;
						// trigger execution
						tslEl[i].transformBy(Vector3d(0,0,0));		
					}	
				}	
				else{
					nFound[nCnt] = TRUE;
					mapAutoinsert.setInt(dwgName()+el.handle(),true);
					_Map.setMap("autoInsert",mapAutoinsert);
					// trigger execution
					tslEl[i].transformBy(Vector3d(0,0,0));	
					nCnt++;
				}
			}
		}// next j


	// draw additional information to header 
		if (sTSLName == "LUX_INSTA") {
			sWandNummer = sWandNummer + " INSTA";
			dp.draw(T("Batterien") + ":       " + tslEl[i].propString(1),_Pt0 + _XW * dxOff2  + _YW * (U(27)+ dyOff1),_XW,_YW,1,1);	
			bInsta=TRUE;
		}

	// draw additional information to header 
		if (sTSLName == "LUX-GIEBELDEFINITION") {;
			sTableKey.append(T("FP"));
			sTableValue.append(tslEl[i].propString(0));

			if (tslEl[i].propString(0) != "0 - Giebelspitze"){
			// do not append this entry for giebelspitze
				sTableKey.append(T("Giebel steht auf"));
					double dElemOffsetZ = tslEl[i].propDouble(0);
					if (dElemOffsetZ  == 0)
						sTableValue.append("Deckenspanplatte");
					else if (dElemOffsetZ  == U(19))
						sTableValue.append("Deckenbalken");
					else if (dElemOffsetZ  >= U(239))
						sTableValue.append("Aussenwand");//"Aussenwand");
			}
			sTableKey.append(T("Farbe"));
			sTableValue.append(tslEl[i].propString(2));
			sTableKey.append(T("Wandaufbau"));
			sTableValue.append(tslEl[i].propString(1));
			sTableKey.append(T("Ansicht"));
			sTableValue.append(T("von außen"));
			sTableKey.append(T("Giebel"));
			sTableValue.append(tslEl[i].propString(5) + " " + T("Dämmung"));
		}
			else if (sTSLName == "LUX-KNIESTOCK") {
			sTableKey.append("Farbe Pfettenkopf");
			sTableValue.append(_Map.getString("sColPlate"));
			//sTableValue.append(tslEl[i].propString(1));	
			sTableKey.append("Pfettenköpfe");
			sTableValue.append(_Map.getString("sPfettenKopf"));
			//sTableValue.append(tslEl[i].propString(2));			
			sTableKey.append("Farbe Kniestock");
			sTableValue.append(_Map.getString("KniestockColor"));
			sTableKey.append("Ausführung");
			sTableValue.append(tslEl[i].propString(0));
			sTableKey.append("Ansicht von außen");
			sTableValue.append("");
			sTableKey.append("Kniestock");
			sTableValue.append(_Map.getString("KNIEDAEMM") + " Dämmung");			
			
		}
		
	// overwrite framethickness if added to LUX-ELEMENTINFO
		else if (sTSLName == "LUX-ELEMENTINFO") {
			sInfoOverwrite[0] = tslEl[i].map().getDouble("d0")/10;//convert to cm
			for (int j = 1; j < 7; j++) 
				sInfoOverwrite[j] = tslEl[i].map().getString("s" + (j-1));
		}
	}// next i


Line lnZ(el.coordSys().ptOrg(), _ZW);
PLine plelzo= el.plEnvelope(el.coordSys().ptOrg());
Point3d pTmp[] = plelzo.intersectPoints(lnZ);
pTmp = lnZ.orderPoints(pTmp);

Point3d pX = _Pt0;
sTxt = "";
dp.draw(dwgFullName(),pX  + _XW * U(30) + _YW * U(1) ,_XW,_YW,1,1);

if (el.code() == "I" || el.code() == "K")
	bLoad = TRUE;
if(bLoad)
	dp.draw("Achtung Tragwand",_Pt0 + _XW * U(170) + _YW * dyOff1,_XW,_YW,1,1);

pX = _Pt0 + _YW * dyOff1;
pX = pX + _XW * dxOff1;
dp.draw("Rahmenstärke",pX,_XW,_YW,1,1);
sTxt = el.zone(0).dH()/10 + " cm";
if (sInfoOverwrite[0] !="") sTxt = sInfoOverwrite[0] + " cm";
dp.draw(sTxt,pX + _XW * (dxOff),_XW,_YW,-1,1);



// Wandstärke anhand der Zonen berechnen
double WDicke = U(0);
for (int j = -5; j < 5; j++) 
	WDicke = WDicke + el.zone(j).dH();

// Wandstärke in cm ausgeben
pX = pX - dyOff * _YW;
dp.draw("Wandstärke",pX,_XW,_YW,1,1);
//dp.draw((el.dPosZOutlineFront() - el.dPosZOutlineBack())/10 + " cm",pX + _XW * (dxOff),_XW,_YW,-1,1);
dp.draw((WDicke)/10 + " cm",pX + _XW * (dxOff),_XW,_YW,-1,1);


// text for gkb elements
if (el.zone(-2).dH() > 0){
	pX = pX - dyOff * _YW;
	dp.draw("Wandelement mit GKB",pX,_XW,_YW,1,1);
}

if (bIsAW || bIsGZ || bIsGS || bIsKN || bIsKS || bIsQS || bIsGW){
	pX = pX - dyOff * _YW;
	dp.draw("Gefachdämmung: " + _Map.getString("AWDaemm").left(14),pX,_XW,_YW,1,1);
}

// write weight
	pX = pX - dyOff * _YW;
	dp.draw("Gewicht:",pX,_XW,_YW,1,1);
	dp.draw(el.information(),pX + _XW * (dxOff),_XW,_YW,-1,1);

//pX = pX - dyOff * _YW;
//dp.draw("Wandhöhe",pX,_XW,_YW,1,1);
//dp.draw((pTmp[1].Z() - pTmp[0].Z())/10  + " cm",pX + _XW * (dxOff),_XW,_YW,-1,1);


		 
if (bIsIW && bIsEG || sInfoOverwrite[3] !=""){
	pX = pX - dyOff * _YW;
	sTxt = _Map.getString("SCHWEISSBAHN");
	if (sInfoOverwrite[3] !="") sTxt = sInfoOverwrite[3];
	if (sTxt != ""){
		dp.draw("Schweißbahn",pX,_XW,_YW,1,1);
		dp.draw(sTxt,pX + _XW * (dxOff),_XW,_YW,-1,1);
	}
}


			 
pX = _Pt0 + _XW * dxOff2 + _YW * dyOff1;
dp.draw("BV:",pX,_XW,_YW,1,1);
sTxt ="";
sTxt = _Map.getString("BAUHERR");
dp.draw(sTxt,pX + _XW * (dxOff),_XW,_YW,-1,1);
pX = pX - dyOff * _YW;
dp.draw("KV:",pX,_XW,_YW,1,1);

//String sWBZPrefixBauherr = sTxt.left(3);
//sWBZPrefixBauherr.makeUpper();

sTxt ="";
sTxt = _Map.getString("KAUFVER");
dp.draw(sTxt,pX + _XW * (dxOff),_XW,_YW,-1,1);
pX = pX - dyOff * _YW;
dp.draw("Wand-Nr.:",pX,_XW,_YW,1,1);	
dp.draw(sWandNummer,pX + _XW * (dxOff),_XW,_YW,-1,1);

// WBZ PREFIX GENERATION MOVED TO LUX-WANDMARKIERUNG
// wbz file prefix
//	Map mapItem;
//	mapItem.setString("NAME",sTxt + "_" + sWBZPrefixBauherr);
//	ElemItem item(0,"WBZPREFIX",pX, _XW, mapItem);
//	item.setShow(FALSE);
//	el.addTool(item);

pX = pX + U(25) * _YW;

if (bIsAW){
//	sTxt = "";
//	sTxt = _Map.getString("ECK_FASCH");
//	if (sTxt == "Ja"){
//		dp.draw("Eckfaschen:",pX,_XW,_YW,1,1);	
//		dp.draw(sTxt,pX + _XW * (dxOff),_XW,_YW,-1,1);
//   	pX = pX + dyOff * _YW; 
//	}
//	sTxt = "";
//	sTxt = _Map.getString("FEN_FASCH");
//	if (sTxt == "Ja"){
//		dp.draw("Fensterfaschen:",pX,_XW,_YW,1,1);	
//		dp.draw(sTxt,pX + _XW * (dxOff),_XW,_YW,-1,1);
//   	pX = pX + dyOff * _YW; 
//	}
//	sTxt = "";
//	sTxt = _Map.getString("GURTWICKKA");
//	if (sTxt != ""){
//		dp.draw("Gurtwickler:",pX,_XW,_YW,1,1);	
//		dp.draw(sTxt,pX + _XW * (dxOff),_XW,_YW,-1,1);
//   	pX = pX + dyOff * _YW; 
//	}


	sTxt = "";
	sTxt = _Map.getString("Dichtband");
	if (sInfoOverwrite[1] !="") sTxt = sInfoOverwrite[1];
	if (sTxt != ""){
		dp.draw("Dichtband oben:",pX,_XW,_YW,1,1);	
		dp.draw(sTxt,pX + _XW * (dxOff),_XW,_YW,-1,1); 
   	pX = pX + dyOff * _YW; 
	}
	sTxt = "";
}

	sTxt = "";
	if (bIsEG > 0) sTxt = _Map.getDouble("FUSSBODENAB");
	if (bIsOG) sTxt = _Map.getDouble("FUSSBODENAB_OG");
	if (bIsDG) sTxt = _Map.getDouble("FUSSBODENAB_DG");


// write fba to description
//	Wall wall0;
//	wall0 = (Wall)el;
//	wall0.setDescription("FBA=" + sTxt + ";");
	

if (bIsIW & bInsta) {
	if (sTxt != ""){
		dp.draw("FBA:",pX,_XW,_YW,1,1);	
		dp.draw(sTxt + " mm",pX + _XW * (dxOff),_XW,_YW,-1,1);
   	pX = pX + dyOff * _YW; 
	}
}
sTxt = "";
if (bInsta) {
	sTxt = _Map.getString("SANI");
	if (sInfoOverwrite[2] !="") sTxt = sInfoOverwrite[2];
	if (sTxt != ""){
		dp.draw("Leitungen:",pX,_XW,_YW,1,1);	
		dp.draw(sTxt,pX + _XW * (dxOff),_XW,_YW,-1,1);
   	pX = pX + dyOff * _YW; 
	}
	sTxt = "";
}
// write extra info 3- 7
for (int i = 4 ; i < 7; i++) {
	sTxt = "";
	if (sInfoOverwrite[i] !=""){
	   sTxt = sInfoOverwrite[i];
		//dp.draw("Info " + (i-3) +":",pX,_XW,_YW,1,1);	Text "Info:" ausgeblendet
		dp.draw(sTxt,pX + _XW * (dxOff),_XW,_YW,-1,1);
   	pX = pX + dyOff * _YW; 
	}
}	

dp.textHeight(2);
pX = _Pt0 + _XW * dxOff2 + _YW * U(7);
dp.draw("Datum:",pX,_XW,_YW,1,1);
dp.draw(_Map.getString("Datum"),pX + _XW * U(15),_XW,_YW,1,1);
pX = pX - _YW * U(4);
dp.draw("Masstab:",pX,_XW,_YW,1,1);
dp.draw(sScale,pX + _XW * U(15),_XW,_YW,1,1);

pX = pX + _XW * U(38) + _YW * U(4);
dp.draw("geä.:",pX,_XW,_YW,1,1);
//dp.draw(_Map.getString("Datum"),pX + _XW * U(15),_XW,_YW,1,1);
pX = pX - _YW * U(4);
sTxt = _Map.getString("NAME3");
dp.draw("gez:",pX,_XW,_YW,1,1);
dp.draw(sTxt,pX + _XW * U(15),_XW,_YW,1,1);


// write table
	//erster einfügepunkt bezogen von _Pt0
	double dTableXOffset = dxOff2;//U(320);
	double dTableYOffset = U(57);
	Point3d ptIns=_Pt0 + _XW * dTableXOffset + _YW * dTableYOffset;

	//verschiebung zwischen einträgen
	double dKeyValueXOffset = U(80);
	double dKeyValueYOffset = U(6);

	dp.textHeight(U(3));
	for (int i = 0; i < sTableKey.length();i++){
		dp.draw(sTableKey[i], ptIns, _XW,_YW, 1,1);
		dp.draw(sTableValue[i], ptIns + _XW * dKeyValueXOffset, _XW,_YW, -1,1);
		ptIns.transformBy(_YW * dKeyValueYOffset);	
	}



	
	
	
// loop all linked tsls
	for (int j = 0; j < sTSLtoCheck.length(); j++)
	{
		if (nFound[j] == FALSE && !_Map.getMap("autoInsert").getInt(dwgName()+el.handle())){
		// declare tsl props
			String strScriptName = sTSLtoCheck[j]; // name of the script
			
			// continue for roof elements: do not add marking
			if (el.bIsKindOf(ElementRoof()) && j==0)continue;
			
			Vector3d vecUcsX = el.coordSys().vecX();
			Vector3d vecUcsY = el.coordSys().vecY();
			Beam lstBeams[0];
			Element lstElements[0];
			Point3d lstPoints[0];
	
			int lstPropInt[0];
			double lstPropDouble[0];
			String lstPropString[0];

			lstElements.append(el);
			lstPropString.append(_Map.getString("BAUHERR"));
			lstPropString.append(_Map.getString("KAUFVER"));
			
			TslInst tslAutoInsert;
			Map map;//15.12.2006


			if (j== 0 && bIsMultiWall){

				map.setInt("bMWMarking", TRUE);
			}			
			tslAutoInsert.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements,lstPoints,
						lstPropInt, lstPropDouble,lstPropString,bForceModelSpace[j],map); // create new instance


		}
		
	}// next j
	//reportNotice("\n" + scriptName() + " end " + getTickCount());
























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
M"`!W`(X#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"[0`4`%`!0!CUJ(4#)Q0`N
MWW%`";3Z4`&#Z&@`P1VH`2@`H`*`"@#8K(84`%`!0`4`%`!0`4`8]:B'#Y>3
MU["@!/X:3`04(!:8!N/;I2`,9Y'Y4TP$H`*`"@#8K(84`%`!0`4`%`!0`4`9
M(X7(Y/\`*M1"4`':DP$Z4;`&:0!3N`?2@!WWO8_SH3`;3`*`-BLAA0`4`%`!
M0`4`%`!0!D*<'VK40,,=.0>AH`.E)L`5=QZ\TD`X[0<$'\Z=P`[`V"IQ]:+@
M!V@X*G\Z+@)\K'`&#]:&`'KANOK1<!",4P->LAA0`4`%`!0`4`%`!0!CUJ(<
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
`
















#End
