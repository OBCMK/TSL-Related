#Version 8
#BeginDescription
/// Version 1.62  28.09.2009   th@hsbCAD.de
/// Korrektur für Wandtyp L und M. Beschränkung auf Obergurte Breite 50mm
/// kollidierende Rasterständer der Normalverteilung werden gelöscht









#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 62
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses Tsl erzeugt innerhalb der gewählten Wand Stützen unterhalb des Unterzuges.
/// </summary>

/// <insert>
/// To insert this tsl select an element and a plate
/// </insert>

/// History
/// Version 1.62  28.09.2009   th@hsbCAD.de
/// Korrektur für Wandtyp L und M. Beschränkung auf Obergurte Breite 50mm
/// kollidierende Rasterständer der Normalverteilung werden gelöscht
/// Version 1.61  31.03.2008   th@hsbCAD.de
///    - folgende Wandtypen werden als Innenwand erkannt:
///      D E F G L M N O T U V
/// Version 1.60  28.06.2007   th@hsbCAD.de
/// - alle generierten Stäbe werden in der Farbe 32 (braun) erzeugt
/// Version 1.59  12.03.2007   th@hsbCAD.de
///    - Rückschnitte bei geneigten Bauteilen reaktiviert
/// Version 1.58  02.03.2007   th@hsbCAD.de
///    - bei vollständig durchdringendem UZ keine Bearbeitung am Rähm
/// Version 1.57  28.02.2007   th@hsbCAD.de
///    - Rückschnitt nur bei geneigten Bauteilen
///    - Ausblattung um 0.1 mm versetzt um Berührungsbearbeitungen 
///      zu vermeiden
/// Version 1.56  28.02.2007   th@hsbCAD.de
///    - Ausblattung bei teilweiser Übewrlagerung ergänzt
///    - Gieblspitze: schräge Rahmenhölzer werden an Pfette gestreckt
/// Version 1.55  31.01.2007   th@hsbCAD.de
///    - Innenwandtypen L, M, U, V ergänzt
///    - Wandtypen ohne Zone 1,3, oder 6 werden unterstützt
///    - überlagert sich der Obergurt der Wand vollständig mit
///      dem Unterzug, so wird keine Bearbeitung im 
///      Unterzug ergänzt
/// Version 1.54  23.08.2006   th@hsbCAD.de
///    - Ausrichtung Sägelinie Zone -1 gewechselt
///    - Bemassungspunkte korrigiert
/// Version 1.53  22.08.2006   th@hsbCAD.de
///    - Ausrichtung Sägelinie gewechselt
///    - Erkennung Randbauteile bei 'Auflager strecken' verbessert
/// Version 1.52  08.05.2006   th@hsbCAD.de
///    - bugFix Verbindungsbauteile
/// Version 1.51  13.02.2006   th@hsbCAD.de
///    - bugFix Zwischenwände Dachgeschoß
/// Version 1.50  13.02.2006   th@hsbCAD.de
///    - neue Option 'Sägelinien statisch'  
///    - wird diese option deaktiviert, so wird die dynamische Verbindung zu den
///      Sägelinien aufgehoben und es werden seperate Sägelinien eingefügt
///    - wird diese Option deaktiviert, so wird das TSL 'hsbSägelinie' in der Zeichnung
///      benötigt
/// Version 1.49  11.10.2005   th@hsbCAD.de
///    - Lage Bemassungspunkte weiter korrigiert
/// Version 1.48  05.09.2005   th@hsbCAD.de
///    - Lage Bemassungspunkte korrigiert
/// Version 1.47  01.08.2005   th@hsbCAD.de
///    - UZ-Darstellung an neue Parameter gekoppelt
///    - Berechnung von Ausschnitten verbessert
/// Version 1.46  01.08.2005   th@hsbCAD.de
///    - neue Option 'Sägelinien überschneiden'
///    - neue Option 'Luft Plattenzonen'
/// Version 1.45  24.05.2005   th@hsbCAD.de
///    - Mittelpunktsvermassung entfernt
/// Version 1.44  08.03.2005   th@hsb-systems.de
///    - die Streckfläche für vertikale kleine Stützen wird aus dem
///      höchsten horizontalen Bauteil ermittelt, welches die gleiche
///      Tiefe wie das Rahmenwerk hat
///    - IW werden erkannt
///    - Ständertife wird aus Ständerebene abgeleitet
///    - vordefinierte Auswahl der Ständerbreiten
///    - Tiefe der Sägeliine leitet sich aus der jeweiligen Zone
///      ab
///    - gesonderte Bemassung über LayoutBemassung, 
///      Option tslFilter möglich
/// Version 1.43  19.10.2004   th-hsb-systems.de
///    - Sägelinien an Mittelpfetten nur seitlich
///    - Ausrichtung Sägelinien verbessert
/// Version 1.42  18.10.2004   th-hsb-systems.de
///    - bugFix
/// Version 1.41  18.10.2004   th-hsb-systems.de
///    - Auswechselung an Firstpfette verbessert
///    - Auswechselung an Mittelpfette möglich. Die Bauteilerkennung erfolgt
///      über den Bauteilnamen "MIPF", kann jedoch manuell auf Bauteile mit
///      beliebigen angewandt werden.
/// Version 1.40  22.08.2004   th-hsb-systems.de
///    - Bezeichnung über Name des Bauteils
/// Version 1.39  17.08.2004   th-hsb-systems.de
///    - Sägelinien fällt immer nach innen
///    - Unterschnitt
///    - Sägenindex
///    - Hundeggerexport und Ausfräsung für Außenwände
///    - Zuordnung der horizontalen Auswechslung zur Elementgruppe
/// Version 1.38  14.06.2004   th-hsb-systems.de
///    Symboldarstellung verbessert
/// Version 1.37  14.06.2004   th-hsb-systems.de
///   Eigenschaft "bei Bedarf Rähm teilen" ergänzt
///   Eigenschaft "vertikaler Abstand Auswechselung" ergänzt
///   Darstellung der Symbole von Icon- und Gegenseite
/// Version 1.36  14.06.2004   th-hsb-systems.de
///    Anwendung nun auch bei Zwischenwänden möglich
///    bei vollständiger Durchdringung UZ/Rähm wird das Rähm geteilt
///    Sägeschnitte der Zonen -1 bis -5 erfolgt nach der definierten Kontur
///    aus Zone 1
/// Version 1.35  09.06.2004   th-hsb-systems.de
///    Bauteile erzeugen ist Vorgabe beim Einfügen
/// Version 1.34  09.06.2004   th-hsb-systems.de
///    Option zur Erzeugung eines Rahmens ergänzt
/// Version 1.33   14.04.2004   th-hsb-systems.de
///    'Luft' korrigiert
/// Version 1.32   14.04.2004   th-hsb-systems.de
///    Die Angabe der Eigenschaft 'Luft' bezieht sich nur auf alle Seiten, der UZ wird nicht aus dem
///    Tragriegel ausgeklinkt.
///    Die Symbolik wird auf dem Infolayer der Zone 10 gezeichnet - die entsprechenden Sublayer des
///    Layouts müssen aktiviert sein.
/// Version 1.31   14.04.2004   th-hsb-systems.de
///    Die Angabe der Eigenschaft 'Luft' bezieht sich nur auf die beiden Seiten und die OK des UZ
/// Version 1.3   3.3.2004   th-hsb-systems.de
///    Sägelinien in Abhängigkeit der Zonen definiert
///    sawinglines dependent from zone
/// Version 1.2  18.02.04  Author TH
///    map for layout dim added
/// Version 1.1   18.02.04  Author TH
///    visualization modified, group assignment changed
/// Version 1.0   01.12.03  Author TH
/// 
/// 
/// Die Plattenzonen 1 und 3 werden ausgeschnitten, sowie mit Sägelininen versehen.

// basics and props
	U(1,"mm");
	//setExecutionLoops(2);
	//general string arrays
	String sArNY[] = {T("No"), T("Yes")};

	PropDouble dWidth (1,U(60), T("Breite"));
	PropDouble d2 (2,U(5), T("Luft Ständer"));
	PropDouble dGapSheet (5,U(5), T("Luft Plattenzonen"));
	PropInt n0 (0,2, T("Anzahl") + " " + T("Ständer"));
	//PropDouble d0 (0,U(100), T("Tiefe"));

	PropString sGenerateBm(7,sArNY,T("Bauteile erzeugen"),1);
	PropString sGenerateFrame(0,sArNY,T("generate frame"),1);

	double dArFrameWidth[] = {U(48), U(50)};
	PropDouble dFrameWidth (3, dArFrameWidth, T("Width of frame"));
	PropDouble dFrameOffset (4,U(), T("vertical offset frame"));
	PropString sStretchFrame(1,sArNY,T("stretch horizontal beam"),1);
	PropString sFrameAtBottom(2,sArNY,T("as mid plate"),0);
	PropString sSplitBeam(3,sArNY,T("split top plate if needed"),0);

	int nArOShoot[]={_kNoOverShoot, _kOverShoot};
	PropString sOShoot(4,sArNY ,T("Overshoot Sawlines"),1);
	int nOShoot = nArOShoot[sArNY.find(sOShoot,1)];

	PropString sLinkSaw(5,sArNY ,T("Sawlines static"),1);
	int bLinkSaw = sArNY.find(sLinkSaw);	
	PropInt nColor (1,32,T("Color"));

	String sInteriorElements[] = {"D", "E", "F", "G", "L", "M", "N", "O", "T", "U", "V"};

// on insert
	if (_bOnInsert) {
		String sMsgTxt;
		sMsgTxt =  + "," + T("<ENTER> um fortzufahren");
		_Element.append(getElement(T("Element wählen")));

		// declare standards on insert
		Element el = _Element[0];
		Vector3d vx, vy, vz;
		CoordSys cs = el.coordSys();
		Point3d pt0 = cs.ptOrg();
		vx=cs.vecX();
		vz=cs.vecZ();


		//get UZ selected by user
		Beam bm;
      	bm = getBeam(T("Unterzug wählen"));
		_Map.setEntity("bmUZ", bm);
		//preset option dependent from UZ's name
		if (bm.name("name") == "MIPF") sFrameAtBottom.set(sArNY[1]);

		showDialog();

		Plane pnEl (pt0 , vz);
		Line lnUZ (bm.ptCen(), bm.vecX());
		Point3d  pX = lnUZ.intersect(pnEl,0);
	
     	_PtG.append(pX - _ZW * bm.dD(_ZW) + vx * n0 * dWidth);
     	_PtG.append(pX + _ZW * bm.dD(_ZW));
     	_PtG.append(pX + vz * U(300));
		_PtG[2].setZ(pt0.Z());
	   return;
	}
// end on insert


// set readonlys
	if (_Map.hasInt("LinkSaw1") || bLinkSaw == FALSE)
	{
		sOShoot.setReadOnly(TRUE);	
		dGapSheet.setReadOnly(TRUE);			
	}


// check if TSL is attached to element, if not, do nothing
	if (_Element.length()==0) return; // 0 is a valid index now
	if (nColor > 255 || nColor < 0) nColor.set(32);

// declare standards
	Element el = _Element[0];
	if (!el.bIsValid()) return;

	CoordSys cs;
	Point3d pt0;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	pt0 = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();

	double dH0 = el.zone(0).dH();
	
// for wall types M and L allow fixed width of 50
	if (el.code()=="M" || el.code()=="L")
		dH0 = U(50);

	int nIsInterior = FALSE;
	for (int i = 0; i < sInteriorElements.length(); i++)
		if (sInteriorElements[i] == el.code())
			nIsInterior = TRUE;

//  collect beams from map
	Entity ent;
	Beam bmUZ;
	if (_Map.hasEntity("bmUZ")){
		ent = _Map.getEntity("bmUZ");	
		bmUZ = (Beam)ent;´
	}

	
// stop execution and kill me if no UZ found
	if(!bmUZ.bIsValid()){
		reportMessage("\n" + T("No intersecting beam found at element") + " " + el.number());
		eraseInstance();
		return;
	}	
	//bmUZ.realBody().vis(6);
	double dStudH = el.dBeamWidth();
	//double dStudD = el.dBeamHeight();

	Plane pnEl (pt0, vz);
	Line lnUZ (bmUZ.ptCen(), bmUZ.vecX());
	Point3d  pX = lnUZ.intersect(pnEl,0);
	Vector3d vxUZ = pX - bmUZ.ptCen();
	vxUZ.normalize();
	vxUZ.vis(bmUZ.ptCen(),77);
	pX.setZ(pt0.Z());
	_Pt0 = pX;
	pX.vis(7);
pt0.vis(1);
	Beam bm[0];
	bm = el.beam();
	Sheet sh[0], sh1[0], sh3[0], sh6[0];
	sh = el.sheet();
	sh1 = el.sheet(1);
	sh3 = el.sheet(3);
	sh6 = el.sheet(-1);

	//for (int i = 0; i< bm.length(); i++) _Beam.append(bm[i]);

	//define saw side
	int nSawSide = _kRight;
	if (sFrameAtBottom == sArNY[1])
		nSawSide = _kLeft;

//find all verical and horizontal beams and sort it from ptOrg
	Beam bmV[0], bmH[0], bmTemp;
	bmV = vx.filterBeamsPerpendicularSort(bm);
	bmH = (-vy).filterBeamsPerpendicularSort(bm);

	//filter and sort all horizontal beams
	Beam bmHBot[0], bmHTop[0];	
	
	for (int i = 0; i < bmH.length() ; i++)
		if (bmH[i].dD(vz) == dH0){
			bmHTop.append(bmH[i]);
			//bmH[i].setColor(32);
			break;
		}
	if(_bOnDebug)
		for (int i = 0; i < bmHTop.length() ; i++)
			bmHTop[i].setColor(32);

	bmH = vy.filterBeamsPerpendicularSort(bm);
	for (int i = 0; i < bmH.length() ; i++)
		if (bmH[i].dD(vz) == dH0){
			bmHBot.append(bmH[i]);
			break;
		}
	if(_bOnDebug)
		for (int i = 0; i < bmHBot.length() ; i++)
			bmHBot[i].setColor(32);


// if top plate could 

	

//do only if frame is found
	Point3d pZFrame[0];
	int nBmTopIndex;
	
	// do twice for left and right
	for (int j = 0; j <= 1 ; j++)	{
		if (bmHBot.length()>0 && bmHTop.length() > 0){
			//get Z-height at bottom of framework		
			pZFrame.append(bmHBot[0].ptCen() - 0.5 * vy * bmHBot[0].dD(vy));

			//get Z-height at top of framework
			//for this filter all topbeams over ptBaseZ
			Point3d ptBaseZ;
			if (j == 0) ptBaseZ = pX - vx * (d2+ 0.5 * bmUZ.dD(vx));
			if (j == 1) ptBaseZ = pX + vx * (d2+ 0.5 * bmUZ.dD(vx));
			Body bdIns (ptBaseZ, vy, vz, vx, U(20000), U(500),U(1),1,0,0);
			//bdIns.vis(3);
			for (int i = 0; i <bmHTop.length(); i++){
			
				Body bdTop = bmHTop[i].realBody();//envelopeBody();
				//CoordSys cs;
				//cs.setToAlignCoordSys(bmHTop[i].ptCen(),bmHTop[i].vecX(),bmHTop[i].vecY(),bmHTop[i].vecZ(),bmHTop[i].ptCen(),bmHTop[i].vecX() * 1.01,bmHTop[i].vecY(),bmHTop[i].vecZ());
				//bdTop.transformBy(cs);
					if(bdTop.hasIntersection(bdIns)){
						//bdTop.vis(i);
						//bmHTop[i].setColor(32);
						//it is a horizontal beam 
						if (bmHTop[i].coordSys().vecX().isPerpendicularTo(_ZW)){
							Line lnvy(ptBaseZ ,vy);
							Plane pnBmTop(bmHTop[i].ptCen(), _ZW);
							pZFrame.append(lnvy.intersect(pnBmTop,0.5 * bmHTop[i].dD(vy)));
						}
						//it is not a horizontal beam 
						else{
							//x-vector of beam pointing always up
							Vector3d vxbm = bmHTop[i].coordSys().vecX();
							if (bm[i].ptCen().Z() > Point3d(bm[i].ptCen() + vxbm * U(1)).Z())
								vxbm = -vxbm;
							Vector3d vzbm = vz.crossProduct(vxbm);
							Line lnvy(pX,vy);
							Plane pnBmTop(bmHTop[i].ptCen(), vzbm);
							pZFrame.append(lnvy.intersect(pnBmTop,bmHTop[i].dD(vzbm)));
						}
						nBmTopIndex = i;
					}
					//;
			}
		}
		//for (int i = 0; i < pZFrame.length(); i++) pZFrame[i].vis(6);
	}

// check if there is vertical intersection
	int bHasVerticalIntersection = FALSE;
	if (pZFrame.length() >= 2){
		if (pZFrame[1].Z() >= bmUZ.ptCen().Z() + bmUZ.dD(vy) * 0.5) 
			bHasVerticalIntersection =TRUE;
		pZFrame[1].vis(6);
		}
	if (pZFrame.length() >= 4){
		if (pZFrame[3].Z() >= bmUZ.ptCen().Z() + bmUZ.dD(vy) * 0.5) 
			bHasVerticalIntersection =TRUE;
		pZFrame[3].vis(6);
		}

// check if there is vertical intersection
	int bHasHorizontalIntersection = FALSE;
	Point3d pX2 = pX - vz * el.zone(0).dH();
	pX2.vis(12);
	Point3d pA, pE;
	pA =bmUZ.ptCen() + vxUZ * 0.5 * bmUZ.solidLength();
	pE =bmUZ.ptCen() - vxUZ * 0.5 * bmUZ.solidLength();
	pA.vis(1);
	pE.vis(8);
	double dDistAX = vxUZ.dotProduct(pA - pX);
	double dDistEX = vxUZ.dotProduct(pE - pX);
	double dDistAX2 = vxUZ.dotProduct(pA - pX2);
	double dDistEX2 = vxUZ.dotProduct(pE - pX2);
	if (dDistAX >=0 && dDistEX2 <= 0) bHasHorizontalIntersection = TRUE;



//array if zone needs to be sawed/milled
int bArMillZone[0];
for (int i = 0; i <= 10; i++) bArMillZone.append(FALSE);
for (int i = 1; i <= 10; i++){
	int nZoneIndex = i;
	if ( i > 5) nZoneIndex = 5 - nZoneIndex;
	if (vxUZ.dotProduct(pA - el.zone(nZoneIndex).ptOrg()) >= 0) bArMillZone[i] = TRUE;
}


// tooling for topbeam
	BeamCut bc0;
	if (nIsInterior){
		bc0 = BeamCut (bmUZ.ptCen() - _ZW * (0.5 * bmUZ.dD(_ZW)), bmUZ.vecX(), bmUZ.vecY(), bmUZ.vecZ(), bmUZ.solidLength(),bmUZ.dD(bmUZ.vecY())+d2*2, bmUZ.dD(_ZW),0,0,1);
		bc0.excludeMachineForCNC(_kHundegger);
	}
	else
		bc0 = BeamCut (bmUZ.ptCen() - _ZW * (0.5 * bmUZ.dD(_ZW)), bmUZ.vecX(), bmUZ.vecY(), bmUZ.vecZ(), bmUZ.solidLength(),bmUZ.dD(bmUZ.vecY())+d2*2, 3*bmUZ.dD(_ZW),0,0,1);
	
	// transformif MIPF
	if (sFrameAtBottom == sArNY[1])
		bc0.transformBy(-vy * 2 * bmUZ.dD(vy));	


// check if uz intersects element fully
	PlaneProfile ppOL(el.plOutlineWall());
	int bFullIntersect = false;
	if (ppOL.pointInProfile(pA) == _kPointOutsideProfile && ppOL.pointInProfile(pE) == _kPointOutsideProfile)
		bFullIntersect = true;
	
	
	// check if top beam is located within UZ
	double dDistTop, dDistBot;
	dDistTop = vy.dotProduct((bmUZ.ptCen() + 0.5 * vy * bmUZ.dD(vy)) - (bmHTop[0].ptCen() + 0.5 * vy * bmHTop[0].dD(vy)));
	dDistBot= vy.dotProduct((bmUZ.ptCen() - 0.5 * vy * bmUZ.dD(vy)) - (bmHTop[0].ptCen() - 0.5 * vy * bmHTop[0].dD(vy)));
	if (dDistTop < 0 && dDistBot>0 || dDistTop > 0 && dDistBot<0 && !bFullIntersect)
	{
		bc0.cuttingBody().vis(4);
		bc0.transformBy(-vxUZ * U(.1));
		bc0.addMeToGenBeamsIntersect(bm);
	}

// display toolings for sheetings
	Body bd1 (bmUZ.ptCen() - _ZW * (0.5 * bmUZ.dD(_ZW) + dGapSheet), -bmUZ.vecX(), bmUZ.vecY(), bmUZ.vecZ(), bmUZ.solidLength(),bmUZ.dD(bmUZ.vecY())+dGapSheet*2, U(5000),0,0,1);
	if (sFrameAtBottom == sArNY[1])
		bd1.transformBy(-vy *(U(5000)- bmUZ.dD(vy) - 2 *dGapSheet));	
	SolidSubtract  sosu(bd1);
	for (int i = 0; i< sh.length(); i++){	
		sh[i].addTool(sosu);
	}

Point3d pMill1[0], pMill6[0], pMill3[0];
Line lnZ(pX, _ZW);
PLine plelzo= el.plEnvelope(pX);
Point3d pTmp[0];// = plelzo.intersectPoints(lnZ);

CoordSys csMirr;
csMirr.setToMirroring(Line(bmUZ.ptCen(), vy));

// declare tsl props
	TslInst tsl;

	Vector3d vecUcsX = vx;
	Vector3d vecUcsY = vy;

	Entity lstEnts[0];
	Beam lstBeams[0];
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];

	lstPoints.append(pt0);								// element org
	lstEnts.append(el);									// element
	
	lstPropInt.append(1);								//Zone index
	lstPropInt.append(1);								//Tooling index
		
	lstPropString.append(T("Left"));				//Side
	lstPropString.append(T("Against course"));	//Turning direction
	lstPropString.append(sOShoot);					//Overshoot
	
	lstPropDouble.append(U(10));						//Depth
	lstPropDouble.append(0);							//Angle
	
	
	
//Zone 1 and Sawline 1
	for (int i = 0; i< sh1.length(); i++) {
		Body bdSh1 = sh1[i].envelopeBody();
		pTmp.append( bdSh1.extremeVertices(vy));
	}
	if ( pTmp.length() > 0) 
	{
		pTmp = lnZ.orderPoints(pTmp);
		int nMaxP = pTmp.length()-1;
		// transform if MIPF
		if (sFrameAtBottom == sArNY[1])
			nMaxP = 0;
		pTmp[nMaxP]=lnZ.closestPointTo(pTmp[nMaxP]);


		pMill1.append(pTmp[nMaxP] + vx * (bmUZ.dW()/2 + dGapSheet));
		pMill1.append(pTmp[nMaxP] + vx * (bmUZ.dW()/2 + dGapSheet));
		pMill1.append(pTmp[nMaxP] - vx * (bmUZ.dW()/2 + dGapSheet));
		pMill1.append(pTmp[nMaxP] - vx * (bmUZ.dW()/2 + dGapSheet));
		if (sFrameAtBottom == sArNY[1]){
			pMill1[1].setZ(bmUZ.ptCen().Z() + (0.5 * bmUZ.dD(vy) + dGapSheet ));
			pMill1[2].setZ(bmUZ.ptCen().Z() + (0.5 * bmUZ.dD(vy) + dGapSheet ));
		}
		else{
			pMill1[1].setZ(bmUZ.ptCen().Z() - (0.5 * bmUZ.dD(vy) + dGapSheet ));
			pMill1[2].setZ(bmUZ.ptCen().Z() - (0.5 * bmUZ.dD(vy) + dGapSheet ));
		}
		//for (int i = 0; i<4;i++) pMill1[i].vis(i);
	
	
		if(bLinkSaw || _bOnDebug)
		{
			PLine plSaw1(vz);
			plSaw1.addVertex(pMill1[0]);
			plSaw1.addVertex(pMill1[1]);
			if (sFrameAtBottom == sArNY[0]){
				plSaw1.addVertex(pMill1[2]);
				plSaw1.addVertex(pMill1[3]);
			}	

			ElemSaw  saw1(1,plSaw1,el.zone(1).dH(),1,nSawSide , _kTurnAgainstCourse, nOShoot);
			if (bArMillZone[1] == TRUE) {
				el.addTool(saw1);
				if (sFrameAtBottom == sArNY[1]){
					saw1.transformBy(csMirr);
					el.addTool(saw1);
				}	
			}
		}// end if bLinkSaw==true
			else if(!_Map.hasInt("LinkSaw1") && bArMillZone[1] == TRUE)// do not link
			{
			_Map.setInt("LinkSaw1", FALSE);
			lstPoints.append(pMill1[0]);
			lstPoints.append(pMill1[1]);
			lstPropString[0] =  T("Right");	// T("Left");	TH 22.08.2006
			if (sFrameAtBottom == sArNY[0]){
				lstPoints.append(pMill1[2]);
				lstPoints.append(pMill1[3]);							
			}	
			lstPropInt[0] = 1;	//zone
			lstPropDouble[0] = el.zone(1).dH();
			tsl.dbCreate("hsbSägelinie", vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
					lstPropInt, lstPropDouble,lstPropString );	
					
			if (sFrameAtBottom == sArNY[1])
			{
				lstPropString[0] = T("Right");//T("Left");
				for(int p = 1; p < lstPoints.length();p++)
					lstPoints[p].transformBy(csMirr);
				tsl.dbCreate("hsbSägelinie", vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
						lstPropInt, lstPropDouble,lstPropString );
			}						
		}
	}
	// END Saw1

//Zone -1 and Sawline -1
	pTmp.setLength(0);
	for (int i = 0; i< sh6.length(); i++) {
		Body bdSh6 = sh6[i].envelopeBody();
		pTmp.append( bdSh6.extremeVertices(vy));
	}
	if ( pTmp.length() > 0)
	{
		pTmp = lnZ.orderPoints(pTmp);
		int nMaxP = pTmp.length()-1;
		// transformif MIPF
		if (sFrameAtBottom == sArNY[1])
			nMaxP = 0;
		pTmp[nMaxP]=lnZ.closestPointTo(pTmp[nMaxP]);

		pMill6.append(pTmp[nMaxP] + vx * (bmUZ.dW()/2 + dGapSheet));
		pMill6.append(pTmp[nMaxP] + vx * (bmUZ.dW()/2 + dGapSheet));
		pMill6.append(pTmp[nMaxP] - vx * (bmUZ.dW()/2 + dGapSheet));
		pMill6.append(pTmp[nMaxP] - vx * (bmUZ.dW()/2 + dGapSheet));
		if (sFrameAtBottom == sArNY[1]){
			pMill6[1].setZ(bmUZ.ptCen().Z() + (0.5 * bmUZ.dD(vy) + dGapSheet ));
			pMill6[2].setZ(bmUZ.ptCen().Z() + (0.5 * bmUZ.dD(vy) + dGapSheet ));
		}
		else{
			pMill6[1].setZ(bmUZ.ptCen().Z() - (0.5 * bmUZ.dD(vy) + dGapSheet ));
			pMill6[2].setZ(bmUZ.ptCen().Z() - (0.5 * bmUZ.dD(vy) + dGapSheet ));
		}
		//for (int i = 0; i<4;i++) pMill6[i].vis(i);
		
		if(bLinkSaw || _bOnDebug)
		{	
			PLine plSaw6(vz);
			plSaw6.addVertex(pMill6[0]);
			plSaw6.addVertex(pMill6[1]);
			if (sFrameAtBottom == sArNY[0]){
				plSaw6.addVertex(pMill6[2]);
				plSaw6.addVertex(pMill6[3]);
			}
	
			ElemSaw  saw6(-1,plSaw6,el.zone(-1).dH(),1,nSawSide, _kTurnAgainstCourse,nOShoot);
				if (bArMillZone[6] == TRUE){
			el.addTool(saw6);
				if (sFrameAtBottom == sArNY[1]){
						saw6.transformBy(csMirr);
					el.addTool(saw6);
				}	
			}	
		}// end if bLinkSaw==true
		else if(!_Map.hasInt("LinkSaw6") && bArMillZone[6] == TRUE)// do not link
		{
			_Map.setInt("LinkSaw6", FALSE);
			lstPoints.setLength(0);
			lstPoints.append(pt0);		
			lstPoints.append(pMill6[0]);
		lstPoints.append(pMill6[1]);
			lstPropString[0] = T("Right");//T("Left");	
			if (sFrameAtBottom == sArNY[0]){
				lstPoints.append(pMill6[2]);
				lstPoints.append(pMill6[3]);			
				}	
			lstPropInt[0] = -1;	//zone
			lstPropDouble[0] = el.zone(-1).dH();	
			tsl.dbCreate("hsbSägelinie", vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
						lstPropInt, lstPropDouble,lstPropString );
						
			if (sFrameAtBottom == sArNY[1])
			{
				lstPropString[0] = T("Right");//T("Left");
				for(int p = 1; p < lstPoints.length();p++)
					lstPoints[p].transformBy(csMirr);
				tsl.dbCreate("hsbSägelinie", vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
						lstPropInt, lstPropDouble,lstPropString );
				}							
		}
	}
		
// END Saw6


//Zone 3 and Sawline 3
	pTmp.setLength(0);
	for (int i = 0; i< sh3.length(); i++) {
		Body bdSh3 = sh3[i].envelopeBody();
		pTmp.append( bdSh3.extremeVertices(vy));
	}

	if ( pTmp.length() > 0){
		pTmp = lnZ.orderPoints(pTmp);
		int nMaxP = pTmp.length()-1;
		// transformif MIPF
		if (sFrameAtBottom == sArNY[1])
			nMaxP = 0;
		pTmp[nMaxP]=lnZ.closestPointTo(pTmp[nMaxP]);

		pMill3.append(pTmp[nMaxP] + vx * (bmUZ.dW()/2 + dGapSheet));
		pMill3.append(pTmp[nMaxP] + vx * (bmUZ.dW()/2 + dGapSheet));
		pMill3.append(pTmp[nMaxP] - vx * (bmUZ.dW()/2 + dGapSheet));
		pMill3.append(pTmp[nMaxP] - vx * (bmUZ.dW()/2 + dGapSheet));
		if (sFrameAtBottom == sArNY[1]){
			pMill3[1].setZ(bmUZ.ptCen().Z() + (0.5 * bmUZ.dD(vy) +dGapSheet ));
			pMill3[2].setZ(bmUZ.ptCen().Z() + (0.5 * bmUZ.dD(vy) +dGapSheet ));
		}
		else{
			pMill3[1].setZ(bmUZ.ptCen().Z() - (0.5 * bmUZ.dD(vy) + dGapSheet ));
			pMill3[2].setZ(bmUZ.ptCen().Z() - (0.5 * bmUZ.dD(vy) + dGapSheet ));
		}	

		//for (int i = 0; i<4;i++) pMill1[i].vis(i);
		
		if(bLinkSaw)
		{				
			PLine plSaw3(vz);
			plSaw3.addVertex(pMill3[0]);
			plSaw3.addVertex(pMill3[1]);
			if (sFrameAtBottom == sArNY[0]){
				plSaw3.addVertex(pMill3[2]);
				plSaw3.addVertex(pMill3[3]);
			}
			ElemSaw  saw3(3,plSaw3,el.zone(3).dH(),1,nSawSide , _kTurnAgainstCourse, nOShoot);
			if (bArMillZone[3] == TRUE) {
				el.addTool(saw3);
				if (sFrameAtBottom == sArNY[1]){
					saw3.transformBy(csMirr);
					el.addTool(saw3);
				}	
			}
		}// end if bLinkSaw==true
		else if(!_Map.hasInt("LinkSaw3") && bArMillZone[3] == TRUE)// do not link
		{
			_Map.setInt("LinkSaw3", FALSE);
			lstPoints.setLength(0);
			lstPoints.append(pt0);		
			lstPoints.append(pMill3[0]);
			lstPoints.append(pMill3[1]);
			lstPropString[0] = T("Right");	// T("Left");	TH 22.08.2006
			if (sFrameAtBottom == sArNY[0]){
				lstPoints.append(pMill3[2]);
				lstPoints.append(pMill3[3]);			
			}	
			lstPropInt[0] = 3;	//zone
			lstPropDouble[0] = el.zone(3).dH();		
			tsl.dbCreate("hsbSägelinie", vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
					lstPropInt, lstPropDouble,lstPropString );	
					
			if (sFrameAtBottom == sArNY[1])
			{
				lstPropString[0] = T("Right");//T("Left");
				for(int p = 1; p < lstPoints.length();p++)
					lstPoints[p].transformBy(csMirr);
				tsl.dbCreate("hsbSägelinie", vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
						lstPropInt, lstPropDouble,lstPropString );
			}								
		}		
	}
// END Saw3

pX.vis(11);



// find left and right top beam
	Beam bmTopL, bmTopR;
	Point3d ptRefLR = bmUZ.ptCen() - vx * 0.5 * (bmUZ.dD(vx) + 2*d2);
	ptRefLR.transformBy(vxUZ * vxUZ.dotProduct(pX - ptRefLR));
	
	double dMaxZ = U(100000);//pt0.Z();
	for(int k = 0; k < 2; k++)
	{
		Body bdInt(ptRefLR, vy, vx,vz, U(10000),U(1), U(1000),1,0,0);
//		bdInt.vis(k);
		for(int i = 0; i < bm.length(); i++)
		{
			Body bdBm = bm[i].realBody();
			if (bdBm.intersectWith(bdInt) && !bm[i].vecX().isParallelTo(vy))	
				if (bdBm.ptCen().Z()<dMaxZ)
				{
					dMaxZ = bdBm.ptCen().Z();
					if(k==0)
						bmTopL = bm[i];	
					else
						bmTopR = bm[i];
				}
		}// next i
		if ((_bOnDbCreated || _bOnDebug) && k == 0 && !bmTopL.vecX().isPerpendicularTo(vy))
		{
			bmTopL.addToolStatic(Cut(ptRefLR,vx),1);
			//reportNotice("\n" + "...adding static tool on left beam");
		}
		if ((_bOnDbCreated || _bOnDebug) && k == 1 && !bmTopR.vecX().isPerpendicularTo(vy))
		{
			bmTopR.addToolStatic(Cut(ptRefLR, -vx),1)	;			
			//reportNotice("\n" + "...adding static tool on right beam");
		}		
		ptRefLR.vis(k);
		ptRefLR = ptRefLR + vx * (bmUZ.dD(vx) + 2*d2);	
		

		
		dMaxZ = U(100000);//pt0.Z();
	}//next k
//	bmTopL.realBody().vis(5);
//	bmTopR.realBody().vis(5);
	
	
	


//START CREATION
//bBeamInserted.set(  0);
//sGenerateBm .set(sArNY[1]);

//START create beams_____________________________________________________________________
if (sGenerateBm == sArNY[1]) {// || _bOnDebug
	sGenerateBm .set(sArNY[0]);//beams will be inserted

	//find stretch to beams
	Point3d pIns = pX;
	
	pIns.setZ(bmUZ.ptCen().Z() - 0.5 * bmUZ.dD(vy) );
	pIns.vis(3);
	// transform if MIPF
	if (sFrameAtBottom == sArNY[1])
		pIns.transformBy(vy * ( bmUZ.dD(vy) + dFrameWidth + d2));


	Body bdHor(pIns - vy * dFrameOffset, vx,vy,vz ,U(20000) ,dFrameWidth,dH0 ,0, -1,-1);	
//	bdHor.vis(1);
	// collect intersections with horizontal body
		int nBeamIndex[0];
		double dDistToIns[0];
		double dHalfWidth = (bmUZ.dD(vx) + 2 * (d2+dFrameWidth ))/2;


		for (int i = 0; i < bm.length();i++){
			Body bdEnv = bm[i].envelopeBody();
			if (bdEnv.hasIntersection(bdHor) && !bm[i].vecX().isParallelTo(vx)){
				bdEnv.intersectWith(bdHor);
				if (bdEnv.volume()> U(100))
				{
					nBeamIndex.append(i);
					dDistToIns.append(abs(vx.dotProduct(bdEnv.ptCen() - pIns)));
				}
//				bdEnv.vis(6);
				
			}// end if body intersect	
		}// next i

	// sort array
	for (int i = 0; i < nBeamIndex.length();i++){
		for (int j = 0; j < nBeamIndex.length()-1;j++){		
			if(dDistToIns[j] > dDistToIns[j+1]) {
				dDistToIns.swap(j,j+1);
				nBeamIndex.swap(j,j+1);
			}
		}// next j
	}// next i


	// test if indexed beams are within the width range of the UZ
	Map mapDeleteBeams;
	if (nBeamIndex.length()>1)
	{
		if (nBeamIndex[0]>nBeamIndex[1])nBeamIndex.swap(0,1);
		if(nBeamIndex[0]>1)
		{
			Point3d pt = bm[nBeamIndex[0]].ptCen();
			if(abs(vx.dotProduct(pt-pIns))<dHalfWidth+.5*bm[nBeamIndex[0]].dD(vx))	
			{
				mapDeleteBeams.setEntity(nBeamIndex[0],bm[nBeamIndex[0]]);
				nBeamIndex[0]--;	
			}
		}
		if (nBeamIndex[1]<bm.length())
		{
			Point3d pt = bm[nBeamIndex[1]].ptCen();
			if(abs(vx.dotProduct(pt-pIns))<dHalfWidth+.5*bm[nBeamIndex[1]].dD(vx))
			{
				mapDeleteBeams.setEntity(nBeamIndex[1],bm[nBeamIndex[1]]);
				nBeamIndex[1]++;
			}	
		}		
	}


	Point3d pBm = pX;
	Beam bmFrame, bmHorFrame;
	if (sGenerateFrame == sArNY[1]){
		pBm.setZ(bmUZ.ptCen().Z() - 0.5 * bmUZ.dD(vy) );
		if (sFrameAtBottom == sArNY[1])
			pBm.transformBy(vy * ( bmUZ.dD(vy) + dFrameWidth + d2));


		bmHorFrame.dbCreate(pBm - vy * dFrameOffset, vx,vy,vz ,bmUZ.dD(vx) + 2 * (d2+dFrameWidth ) ,dFrameWidth,dH0 ,0, -1,-1);	
		bmHorFrame.setColor(nColor );
		bmHorFrame.assignToElementGroup(el, TRUE, 0 , 'Z');
		if(sStretchFrame== sArNY[1] && sFrameAtBottom == sArNY[0]){
			if(nBeamIndex.length() > 0) bmHorFrame.stretchDynamicTo(bm[nBeamIndex[0]]);//bmV[nIndexL]);
			if(nBeamIndex.length() > 1) bmHorFrame.stretchDynamicTo(bm[nBeamIndex[1]]);//08.05.06 TH: bm[nBeamIndex[nBeamIndex.length()-1]]    //bmV[nIndexR]);
		//bm[nBeamIndex[0]].envelopeBody().vis(5);
		//bm[nBeamIndex[1]].envelopeBody().vis(6);
		}
		_Beam.append(bmHorFrame);

		// studs of frame left and right
		//find stretchDynamicToto beams
		Beam bmStretchToTop = bmTopL;
		Point3d  pVertRef = pBm - vx * ((bmUZ.dD(vx)+ dFrameWidth )/2 + d2 );
		for (int j = 0; j < 2; j++){
			bmFrame.dbCreate(pVertRef, vy,vx,vz ,U(20) ,dFrameWidth ,dH0, 1, 0,-1);	
			bmFrame.setColor(nColor);
			bmFrame.assignToElementGroup(el, TRUE, 0 , 'Z');
			bmFrame.stretchDynamicTo(bmStretchToTop);//bmHTop[0]); 13.02.2006
			if (sFrameAtBottom == sArNY[0])
				bmFrame.stretchDynamicTo(bmHorFrame);
			else{
				bmFrame.stretchDynamicTo(bmHBot[0]);
				bmHorFrame.stretchDynamicTo(bmFrame);						
			}
			_Beam.append(bmFrame);
			bmStretchToTop = bmTopR;
			pVertRef = pBm + vx * ((bmUZ.dD(vx) + dFrameWidth)/2 + d2 );
		}
	}
	
	pBm = pX - (n0 -1) / 2 * dWidth * vx;

	// createvertical studs if not a MIPF
	if (sFrameAtBottom == sArNY[0]){
		for (int i = 1; i <= n0;i++) {
			Beam bm;
			bm.dbCreate(pBm, vy,vx,vz ,U(300),dWidth,dH0,1, 0,-1);
			bm.stretchDynamicTo(bmHBot[0]);
			bm.stretchDynamicTo(bmHorFrame);
			bm.setColor(32);//nColor
			bm.setSubLabel("AW-UZ Stütze");
			bm.assignToElementGroup(el, TRUE, 0 , 'Z');
			_Beam.append(bm);
			pBm = pBm + dWidth * vx;
		}
	}

	if ( bHasHorizontalIntersection && bHasVerticalIntersection &&
		  sSplitBeam == sArNY[1]) {
		if (_bOnDebug) reportNotice("\n" + "... splitting bmHTop, Line 740");
		bmHTop[nBmTopIndex].dbSplit(pZFrame[3], pZFrame[1]);
	}

	// delete potential intersecting beams
	for (int m=0;m<mapDeleteBeams.length();m++)
	{
		Entity ent = mapDeleteBeams.getEntity(m);
		if (ent.bIsValid()) ent.dbErase();
	}
	mapDeleteBeams = Map();

}
//End creation





	assignToElementGroup(el,TRUE,0,'E');

// display
	Display  dpElement(3),dpElementMirr(3);

	dpElement.textHeight(U(70)); 			dpElementMirr.textHeight(U(70));
	dpElement.addViewDirection(vz);	dpElementMirr.addViewDirection(-vz);
	dpElement.elemZone(el,-5,'I');		dpElementMirr.elemZone(el,-5,'I');
	//dpElement.draw(T("Ständer vernageln"), _PtG[0], vy,-vx,-1,0);
	dpElement.draw(bmUZ.name("name") + bmUZ.dW()/10 + "/" + bmUZ.dH()/10, _PtG[1], vx,vy,0,0);
	dpElementMirr.draw(bmUZ.name("name") + bmUZ.dW()/10 + "/" + bmUZ.dH()/10, _PtG[1], -vx,vy,0,0);

	PLine plUZ(vz);
//	Point3d pUZ = pMill1[1] + vy * d2 - vx * d2;
	Point3d pPlUZ = pX - vy * vy.dotProduct(pX - bmUZ.ptCen()) - 0.5  * vy * bmUZ.dD(vy)+ 0.5  * vx * bmUZ.dD(vx);//pA - vxUZ*vxUZ.dotProduct(pA - el.ptOrg()+ vy * (0.5 * bmUZ.dD(vy)+dGapSheet) - vx * (0.5 * bmUZ.dD(vx)+dGapSheet));//pMill1[1] + vy * dGapSheet - vx * dGapSheet;
pPlUZ.vis(2);
	plUZ.addVertex(pPlUZ );
	plUZ.addVertex(pPlUZ - vx * bmUZ.dD(vx));
	plUZ.addVertex(pPlUZ - vx * bmUZ.dD(vx) + vy * bmUZ.dD(vy) );
	plUZ.addVertex(pPlUZ + vy * bmUZ.dD(vy) );
	plUZ.addVertex(pPlUZ );
	plUZ.addVertex(pPlUZ - vx * bmUZ.dD(vx) + vy * bmUZ.dD(vy) );
	plUZ.addVertex(pPlUZ + vy * bmUZ.dD(vy) );
	plUZ.addVertex(pPlUZ - vx * bmUZ.dD(vx));
	
	if (sFrameAtBottom == sArNY[1])
		plUZ.transformBy(-vy * (bmUZ.dD(vy) + 2 * dGapSheet));
	dpElement.draw(plUZ);
	dpElementMirr.draw(plUZ);

	Display  dpPlan(3);
	dpPlan.textHeight(U(70));
	dpPlan.addHideDirection(vz);
	dpPlan.draw(bmUZ.name("name") + bmUZ.dH() + "/" + bmUZ.dW(), _PtG[2], _XW,_YW,0,0);

//pUZ.vis(1);

// add TSL-Filter dimensioning
	Point3d pLayoutMid =pX - vy * vy.dotProduct(pX - bmUZ.ptCen());
	pLayoutMid .vis(3);
	_Map.setPoint3d("pLayoutDimL", pLayoutMid - 0.5 * vx * bmUZ.dD(vx));
	//_Map.setPoint3d("pLayoutDimM", pLayoutMid);
	_Map.setPoint3d("pLayoutDimR", pLayoutMid + 0.5 * vx * bmUZ.dD(vx));
	_Map.setPoint3d("pLayoutDimO", pLayoutMid + 0.5 * vy * bmUZ.dD(vy));
	_Map.setPoint3d("pLayoutDimU", pLayoutMid - 0.5 * vy * bmUZ.dD(vy));

	_Entity.append(bmUZ);
	setDependencyOnEntity(_Entity[0]);





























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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"K4FH4`%`!0`4`(5]*=R''
ML-IDA0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`H!8X`)^E`#JDU"@`H`*`"@`H`",TQ
M-7&D8ID-6$H$%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`2K!(W;'UJ7)(?*R9;9!][+5#FRN5$P`
M`P!@>U244:U`*`"@`H`*`"@`H`*`$*^E.Y#CV&TR0H`*`"@`H`*`"@`H`*`"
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
53_5'ZUG/<N.Q/4%!0!2K0@*``/_9
`


























#End
