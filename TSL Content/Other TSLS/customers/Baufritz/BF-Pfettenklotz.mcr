#Version 8
#BeginDescription
Version 3.1  18.08.2008   th@hsbCAD.de
   - Anpassung hsbCAD 2009
Version 3.0   28.06.2007   th@hsbCAD.de
   - alle generierten St‰be werden in der Farbe 32 (braun) erzeugt
   - zur Erzeugung der S‰gelinien wird nicht mehr das TSL BF-CNC-Linie,
     sondern das TSL hsbS‰gelinie verwendet
   - die Eigenschaften zur Steuerung der CNC-Werkzeugart wurden entfernt
Version 2.9   23.08.2006   th@hsbCAD.de
   - Ausrichtung korrigiert
Version 2.8   23.08.2006   th@hsbCAD.de
   - neue Option 'Abstand Zone 3'
Version 2.7   09.05.2006   th@hsbCAD.de
   - bugFix Seite
Version 2.6   09.05.2006   th@hsbCAD.de
   - neue Eigenschaften 'Freistich Zone 1,3 und 6
   - bugFix Seite
Version 2.5   09.05.2006   th@hsbCAD.de
   - Bezugspunkt CNC-Linie ge‰ndert
   - bugFix Argumenten¸bergabe an CNC-Linie
Version 2.4   13.02.2006   th@hsb-systems.de
   - bugFix Zonenindex S‰ge
   - Platte an Rahmen groﬂ
Version 2.3   13.02.2006   th@hsb-systems.de
   - neue Option Pfettenklotz: 'Groﬂer Rahmen'
   - statische S‰gelinie entfernt
   - Griff¸bertragung an BF-CNC Linie ge‰ndert
Version 2.2   02.08.2005   th@hsb-systems.de
   - PK klein: St¸tze wird an UK horizontalen Riegel gestreckt
   - PK klein: vertikale ‹berst‰nde der PK Riegel werden geschnitten
   ******************************************************************************
   - CNC Bearbeitungen werden als Satellit eingef¸gt, benˆtigt TSL
     'BF-CNC Linie'*
   ******************************************************************************
Version 2.1   04.07.2005   th@hsb-systems.de
  - PK-klein: Verhalten bei Elementeinfr‰sung verbessert
Version 2.0   11.04.2005   th@hsb-systems.de
   - Startpunkt des Pfettenklotzes modifiziert:
      > PK groﬂ = n‰chster Stab zur Elementmitte
Version 1.9   11.04.2005   th@hsb-systems.de
   - neue Option 'Pfettenklotz Firstrahmen' erzeugt am First statt einer
     PK-Verteilung eine Rahmenkonstruktion in der Spitze. Alle Maschinen-
     bearbeitungen werden wie beim Typ 'First' ausgef¸hrt

Version 1.8   21.02.2005   th@hsb-systems.de
   - neue Option 'Klotz-Verteilung' ermˆglicht die Definition einer
     horizontalen oder vertikalen Verteilung der Pfettenklˆtze
     Das letzte Bauteil wird bei Bedraf geschnitten, die Definition
     der Standardgrˆﬂen wurde entfernt und kann nun ¸ber den
     TSL-Katalog vom Benutzer selbst gespeichert werden
   - vollst‰ndige ‹berarbeitung der Bauteilgenerierung
   - Griff zur Textverschiebung erg‰nzt
   - neue Option 'horizontalen Riegel streckem' ermˆglicht optional
     die horizontalen Riegel bis zur n‰chsten Rasterst¸tze dynamisch
     zu strecken
   - Ableitung der S‰gelinie bei PK groﬂ auf neue Geometrieberechnung
     angepaﬂt

Version 1.7   31.01.2005   th@hsb-systems.de
   - PK klein: St‰nderkonstruktion wird korrekt gestreckt
   - PK groﬂ: PK kann nun vertikal oder horizontal ausgerichtet werden
   - PK groﬂ: Breite der Platte in Zone 1 so groﬂ wie PK
   - PK First:    - Pfettenklotz First nun als Verteilung mit der
     Option 'Klotzbreite f¸r PK groﬂ/First' einstellbar
Version 1.6   12.01.2005   th@hsb-systems.de
   - Lage der S‰geschnitte angepaﬂt
   - Pfettenklotz groﬂ nun als Verteilung mit der
     Option 'Klotzbreite f¸r PK groﬂ' einstellbar
Version 1.6   12.01.2005   th@hsb-systems.de
   - Tiefe der S‰geschnitte abh‰ngig von Zonenest‰rke
   - Tiefen >= 60mm werden auf 59mm begrenzt
   - variable Breite der Rahmenkonstruktion erg‰nzt
Version 1.5   17.08.2004   th@hsb-systems.de
   - Zone 6 ausschneiden Vorgabe = Nein
Version 1.4   17.08.2004   th@hsb-systems.de
   - horizontale Riegel ohne Versatz
   - Richtung der Dachfl‰chen verbessert
Version 1.3   14.06.2004   th@hsb-systems.de
   erzeugt bei "Pfettenklotz klein" eine zus‰tzliche S‰gelinie in Zone 1
Version 1.2    09.06.2004   th@hsb-systems.de
   erzeugt auf Pfettenklotz groﬂ eine Platte in Zone 1
Version 1.1    11.03.2004   th@hsb-systems.de
   bugFix: kleiner Pfettenklotz in Multiwand wird jetzt korrekt dargestellt
Version 1.0    3.3.2004   th@hsb-systems.de
  St‰be bei 'kleinem Pfettenklotz' erg‰nzt
Version 1.0    3.3.2004   th@hsb-systems.de

erzeugt Pfettenklotz















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 3
#MinorVersion 1
#KeyWords 
#BeginContents
U(1,"mm");

	String sArType[] = {T("klein"),T("groﬂ"), T("First"), T("Firstrahmen"), T("Groﬂer Rahmen")};
	PropString pSType(0,sArType,T("Pfettenklotz"));
	int nType = 0;

	String sAr1[] = { T("Ja"), T("Nein")};

	PropString s1(1, sAr1, T("Zone 6 ausschneiden"),1);
	PropString s3 (3, sAr1, T("Bauteile erzeugen"));
	//s3.setReadOnly(TRUE);
	PropDouble d0 (0, U(5), T("Luft")+ " " + T("oben") + "/" + T("seitlich"));
	PropDouble dOffsetZn3 (3, U(5), T("Abstand Zone 3"));	
	
	PropInt pN0 (0, 2, T("Anzahl St‰nder"));
	double dArFrameW[] = {U(48), U(50)};
	PropString sStretchHor(4, sAr1, T("horizontalen Riegel streckem"));
	PropDouble dFrameW (1, dArFrameW, T("Width of Frame"));
	PropDouble dKlotzW (2, U(48), T("Klotzbreite"));
	String sArHorVer[] = {T("horizontal"), T("vertical")};
	PropString sHorVer(2, sArHorVer, T("Klotz") + "-" + T("Distribution"));


	String sArNY[] = {T("No"), T("Yes")};
	PropString sOverShoot1(9,sArNY,T("Overshoot") + " " + T("Zone") + " 1",1);
	PropString sOverShoot3(10,sArNY,T("Overshoot") + " " + T("Zone") + " 3",1);
	PropString sOverShoot6(11,sArNY,T("Overshoot") + " " + T("Zone") + " 6",1);
		
	PropString sDimStyle(5,_DimStyles,T("Dimstyle"));
	PropInt nColor (1,171,T("Color"));
	
if(_bOnInsert) {
	showDialog();
	for (int i=0; i<sArType.length(); i++)
		if ( sArType[i] == pSType) nType  = i;
	_Element.append(getElement(T("Element w‰hlen")));
	_Beam.append(getBeam(T("Pfette ausw‰hlen")));
	_Map.setEntity("bmPlate", _Beam[0]);
	int nRequiredRoofPlanes = 1;
	if (nType == 2 || nType == 3) nRequiredRoofPlanes = 2;
	String sMsgTxt;
	sMsgTxt = nRequiredRoofPlanes + " " + T("Dachfl‰che(n) w‰hlen") + "," + T("<ESC> um abzubrechen");	
	while (_Entity.length() < nRequiredRoofPlanes ) {
   	PrEntity ssE(sMsgTxt,Entity());
	ssE.addAllowedClass(ERoofPlane());
    		if (ssE.go()==_kOk) {
				Entity ents[0]; 
				ents = ssE.set();
				for (int i=0; i<ents.length(); i++){
					Entity ent = (Entity)ents[i];
					if(ent.typeDxfName()== "HSBROOFPOLYLINE"){
						_Entity.append( (Entity)ents[i]);
					}
				}
			sMsgTxt = _Entity.length() + " " + T("wurde gew‰hlt") + ", " + (nRequiredRoofPlanes - _Entity.length())+ " " + T("weitere") + " " + T("Dachfl‰che(n) w‰hlen");	
    		}
    		else // no proper selection
    			break; // out of infinite while
    }
}

// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(171);	

if (_bOnDebug) s3.setReadOnly(FALSE);

if (_bOnElementConstructed)
	s3.set(sAr1[0]);

Entity entRoofplane[0];
ERoofPlane eRoof[0];

int nRoofplaneFound = FALSE;
for (int i = 0; i < _Entity.length(); i++) {
	String sEntName =_Entity[i].typeDxfName();
	if(sEntName  == "HSBROOFPOLYLINE") {
		nRoofplaneFound = TRUE;
		entRoofplane.append(_Entity[i]);

		// introducing ERoofplane, when initial version was written ERoofPlane did not exist
		Entity entCast = _Entity[i];
		eRoof.append((ERoofPlane)entCast);
		
	}
}
// collect roofplane vecs and points
	CoordSys csERoof[0];
	for (int i = 0; i < eRoof.length(); i++)
		csERoof.append(eRoof[i].coordSys());
	



//return conditions
if (_Element.length() <= 0) return;
if (_Beam.length() <= 0) return;
if (nRoofplaneFound == FALSE) return;


// use the el element reference further on
Element el; 
el = _Element[0];
CoordSys cs;
cs = el.coordSys();
Point3d p0;
Vector3d vx,vy,vz;
p0 = cs.ptOrg();
vx = cs.vecX();	vx.vis(p0,1);
vy = cs.vecY();	vy.vis(p0,3);
vz = cs.vecZ();	vz.vis(p0,150);


// declare beams 6 sheets
	Beam bmAll[0];
	bmAll = el.beam();


	Sheet sh1[0]; sh1 = el.sheet(1);
	Sheet sh3[0]; sh3 = el.sheet(3);
	Sheet sh6[0]; sh6 = el.sheet(6);

	Beam bm;
	if (_Map.hasEntity("bmPlate")){
		Entity ent;
		ent= _Map.getEntity("bmPlate");
		bm = (Beam)ent;
	}
	else
		return;


// stop if invalid
	if (!bm.bIsValid()){
		//eraseInstance();
		return;
	}


double dHH, dBB;
dHH = bm.dD(vy);
dBB = bm.dD(vx);

for (int i=0; i<sArType.length(); i++)
		if ( sArType[i] == pSType) nType  = i;

int nRequiredRoofPlanes = 1;
if (nType == 2 || nType == 3) nRequiredRoofPlanes = 2;

// check for wrong selection
	if (bm.vecX().isParallelTo(vx)){
		reportNotice("\n" + T("Ung¸ltige Auswahl, Pfette und Element sind parallel!"));
		eraseInstance();
		return;

	}
		

// set pt0 to intersection of element with beam
	Plane pn0(p0,vz);
	Line lnBm(bm.ptCen(), bm.vecX());
	_Pt0 = lnBm.intersect(pn0,0);
	_Pt0.vis(6);

//find leftrightposition of beam
	Point3d ptOutline[0];
	ptOutline = PLine (el.plOutlineWall()).vertexPoints(TRUE);
	Point3d ptMid = (ptOutline[0] + ptOutline[1])/2;
	Line ln0(ptMid, vx);
	Point3d pt0ln0 = ln0.closestPointTo(_Pt0);
	int bIsRight = 1;
	if (vx.dotProduct(pt0ln0 - ptMid) < 0) bIsRight = -1;

// find verticals sorted towards element mid
	Beam bmAllV[0], bm0;
	bmAllV = (vx * -bIsRight).filterBeamsPerpendicularSort(bmAll);
	Body bdPt0Hor(_Pt0, vx * -bIsRight, vy, vz, U(20000), U(1), U(1000),1,0,0);
	for (int i = 0; i < bmAllV.length(); i++){
		if (bmAllV[i].envelopeBody().hasIntersection(bdPt0Hor)){
			bm0 = bmAllV[i];
			if (_bOnDebug)
				bm0.envelopeBody().vis(22);
			break;
		}
	}
	
// find outmost vertical standard stud
	Beam bmV0;
	for (int i = 0; i < bmAllV.length(); i++)
		if (bmAllV[i].name() != "Pfettenklotz" &&
			vy.dotProduct(bmAllV[i].ptCen() - vy * 0.5 * bmAllV[i].dL() - _Pt0)< 0){
			bmV0 = bmAllV[i];
			break;	
		}

//find points of roofplane
	Vector3d vRoofPlane[0];
	vRoofPlane.append(eRoof[0].coordSys().vecZ());
	vRoofPlane[0].normalize();

// plane
	Plane pnRoofplane(eRoof[0].coordSys().ptOrg(),eRoof[0].coordSys().vecZ());
	Plane pnRoofplane2(eRoof[0].coordSys().ptOrg(),eRoof[0].coordSys().vecZ());		
// declare cuts		
	Cut ct1 (eRoof[0].coordSys().ptOrg(),eRoof[0].coordSys().vecZ());
	Cut ct2; 
	if (nRequiredRoofPlanes == 2){
		vRoofPlane.append(eRoof[1].coordSys().vecZ());
		ct2 =Cut (eRoof[1].coordSys().ptOrg(),eRoof[1].coordSys().vecZ());
		pnRoofplane2 = Plane (eRoof[1].coordSys().ptOrg(),eRoof[1].coordSys().vecZ());
	}

	for (int i = 0; i < vRoofPlane.length(); i++) vRoofPlane[i].vis(eRoof[i].coordSys().ptOrg(),i);



// get extremepoints of klotz
	// index 0 will always be the start of distribution
	// index 1 will always be at the max Height
	Point3d ptKlotzShape[0], ptRidge[0];
	// PK klein
	if (nType == 0) {
		ptKlotzShape.append(_Pt0 - vx * bIsRight * 0.5 * bm.dD(vx) + vy * (0.5 * bm.dD(vy) + d0));
		Line lnY(ptKlotzShape[0],vy);
		ptKlotzShape.append(lnY.intersect(pnRoofplane,0));
		lnY.transformBy(vx * bIsRight * bm.dD(vx));
		ptKlotzShape.append(lnY.intersect(pnRoofplane,0));
		ptKlotzShape.append(_Pt0 + vx * bIsRight * 0.5 * bm.dD(vx) + vy * (0.5 * bm.dD(vy) + d0));
		
	}
	else if (nType == 1 || nType == 4) {
		// get distance to wall outline
			//Point3d ptClosest;
			//ptClosest = el.plOutlineWall().closestPointTo(_Pt0);
			//ptKlotzShape.append(_Pt0 - vx * bIsRight * abs(vx.dotProduct(_Pt0 - ptClosest))+ vx * bIsRight * d0 + vy * (0.5 * bm.dD(vy) + d0));
		ptKlotzShape.append(_Pt0 - vx * bIsRight * abs(vx.dotProduct(_Pt0 - (bm0.ptCen()+ 0.5 * vx * bIsRight * bm0.dD(vx))))+ vx * bIsRight * d0 + vy * (0.5 * bm.dD(vy) + d0));
		Line lnY(ptKlotzShape[0],vy);
		ptKlotzShape.append(lnY.intersect(pnRoofplane,0));
		lnY = Line(_Pt0 + vx * bIsRight * 0.5 * bm.dD(vx) ,vy);
		ptKlotzShape.append(lnY.intersect(pnRoofplane,0));
		ptKlotzShape.append(_Pt0 + vx * bIsRight * 0.5 * bm.dD(vx) + vy * (0.5 * bm.dD(vy) + d0));
	}
	else if (nType == 2 || nType == 3) {
		Line lnX(_Pt0 + vy * (0.5 * bm.dD(vy) + d0),vx);
		ptKlotzShape.append(lnX.intersect(pnRoofplane,0));
		Line lnRoof(csERoof[0].ptOrg(),csERoof[0].vecY());
		Plane pnRoof2(csERoof[1].ptOrg(),csERoof[1].vecZ());
		ptKlotzShape.append(lnRoof.intersect(pnRoof2,0));
		ptKlotzShape.append(lnX.intersect(pnRoofplane2,0));
	}

	Point3d ptSplitType3[0];
	if (nType == 3) {	
		ptSplitType3.append(ptKlotzShape[0]);
		ptSplitType3.append(ptKlotzShape[2]);
		if (vx.dotProduct(ptSplitType3[1] - _Pt0) < vx.dotProduct(ptSplitType3[0] - _Pt0))
			ptSplitType3.swap(0,1);
		ptSplitType3[0].vis(3);
		ptSplitType3[1].vis(4);
	}
// get a pline and a pp from the verteces
	PLine plKlotzShape(vz);
	for (int i = 0; i < ptKlotzShape.length(); i++){
		ptKlotzShape[i].vis(i);
		plKlotzShape.addVertex(ptKlotzShape[i]);
	}
	plKlotzShape.close();
	PlaneProfile ppKlotzShape(plKlotzShape);

// delete tsl if calculation of points failed	
	if (ptKlotzShape.length() < 3){
		eraseInstance();
		return;
	}

// get max distribution height and width
	double dMaxDistHeight, dMaxDistWidth;
	dMaxDistHeight = abs(vy.dotProduct(ptKlotzShape[0] - ptKlotzShape[1]));
	dMaxDistWidth = abs(vx.dotProduct(ptKlotzShape[0] - ptKlotzShape[2]));

// assigning
	assignToElementGroup(el,TRUE,0,'E');

// find some interesting beams
	Beam bmRoof[0];
	Beam bmH, bmH2;
	Beam bmBottom;
	for (int i = 0; i < bmAll.length(); i++) {
		if (bmAll[i].name("beamcode").token(0) == "U") bmBottom = bmAll[i];
		if (bmAll[i].name("beamcode").token(0) == "A") bmRoof.append(bmAll[i]);
	}

	// sort roof beams along vx
	for (int i = 0; i < bmRoof.length()-1; i++)
		if (vx.dotProduct(bmRoof[i+1].ptCen() - _Pt0) < vx.dotProduct(bmRoof[i].ptCen() - _Pt0))
			bmRoof.swap(i,i+1);


//create studs
	double dBmDepth = el.zone(0).dH();
if(s3 == sAr1[0]) {
	Beam bm,bmK, bmK0;
	Sheet sh;

	Line lnMaxDist;
	double dLKlotz;

	// get max distribution and distribution vector, default horizontal
		double dMaxDist = dMaxDistHeight;
		Vector3d vxyKlotz[0];
		vxyKlotz.append(bIsRight * vx);
		vxyKlotz.append(vy);
		if (sHorVer == sArHorVer[1]){
			dMaxDist = dMaxDistWidth;
			vxyKlotz.swap(0,1);
		}
		int nNumKlotz = dMaxDist / dKlotzW+1;

	// createKlotz
		if (nType < 3){
			Point3d ptK = ptKlotzShape[0];
			if (nType == 2 || nType == 3){
				ptK.setX(_Pt0.X());
				ptK.setY(_Pt0.Y());
				if(sHorVer == sArHorVer[1]){
					vxyKlotz[0] = vx;
					ptK.transformBy(-vx * 0.5 * dMaxDist);
				}	
			}
			
			for (int i = 0; i < nNumKlotz; i++){
				ptK.vis(2);
				bmK.dbCreate(ptK, 	vxyKlotz[0], vxyKlotz[1], vz, U(400) , dKlotzW, dBmDepth , 1, 1, -1);
				_Beam.append(bmK);
				bmK.setColor(32);
				bmK.setName("Pfettenklotz");
				bmK.assignToElementGroup(el,TRUE,0,'Z');
				if (i == 0) bmK0 = bmK;
				ptK.transformBy(vxyKlotz[1] * dKlotzW);
			
			}
		}	
	// END create Klotz

	// createsheeting for PK groﬂ
	if (nType == 1 || nType == 4){
		sh.dbCreate(ppKlotzShape,el.zone(1).dH(),1);
		sh.setColor(2);
		sh.setName("Pfettenklotz");
		sh.setMaterial("XUND-E Platten");
		sh.assignToElementGroup(el,TRUE,1,'Z');
		_Sheet.append(sh);
		sh1.append(sh);
	}
	


	// beam creation for type 0______________________________________________
	if (nType == 0) {
		// get all vertical beams sorted
		Beam bmV[0],bmStretchTo[0];
		bmV = (-bIsRight*vx).filterBeamsPerpendicularSort(bmAll);
		// find next distribution stud beside construction
		Point3d ptEdge = _Pt0 - vx * bIsRight * (d0 + dBB * 0.5 + dFrameW) - vy * (dHH * 0.5);
		for (int i = 0; i < bmV.length(); i++){
			if ((-bIsRight*vx).dotProduct(bmV[i].ptCen() - ptEdge) > 0){
				bmStretchTo.append(bmV[i]);
				break;
			}
		}

		//create horizontal beam
		bmH.dbCreate(_Pt0 + vx * bIsRight * dBB * 0.5 - vy * (dHH * 0.5), 
				vx * bIsRight, vy, vz, dBB + dFrameW + d0, dFrameW, dBmDepth , -1, -1, -1);
		bmH.setColor(32);// TH 28.06.2007
		if (bmStretchTo[0].bIsValid() && sStretchHor == sAr1[0])
			bmH.stretchDynamicTo(bmStretchTo[0]);
		bmH.assignToElementGroup(el,TRUE,0,'Z');
		_Beam.append(bmH);

		//create vertical left beam
		bm.dbCreate(_Pt0 - vx * bIsRight * (d0 + dBB * 0.5) - vy * (dHH * 0.5), vy, vx, vz, U(200), dFrameW, dBmDepth , 1, 1, -1);
		bm.setColor(32);// TH 28.06.2007
		bm.setSubLabel("PK0");
		bm.stretchDynamicTo(bmH);		
		bm.assignToElementGroup(el,TRUE,0,'Z');
		_Beam.append(bm);

		// find closest top plate
		double dDistToPlate=U(200000);
		int nRoofBmIndex = 0;
		for (int i = 0; i < bmRoof.length(); i++){
			if (abs(vx.dotProduct(bmRoof[i].ptCen() - bm.ptCen())) < dDistToPlate){
				dDistToPlate = abs(vx.dotProduct(bmRoof[i].ptCen() - bm.ptCen()));
				nRoofBmIndex  = i;
			}
		}
		bm.stretchDynamicTo(bmRoof[nRoofBmIndex]);	
		
		Beam bmV1;
		bmV1 = bmV0.dbSplit(_Pt0 - vy * 0.5 * dHH,_Pt0- vy * 0.5 * dHH);
		bmV0.stretchDynamicTo(bmH);
		bmV1.dbErase();	
	}

	// beam creation for type 2 and 3______________________________________________
	if (nType == 2 || nType == 3) {
		// get all vertical beams sorted
		Beam bmV[0],bmStretchTo[0], bmFirstFrame[0], bmH3;
		bmV = vx.filterBeamsPerpendicularSort(bmAll);
		// find next distribution stud beside construction
		Point3d ptEdge = _Pt0 - vx * bIsRight * (d0 + dBB * 0.5 + dFrameW) - vy * (dHH * 0.5);
		for (int i = 0; i < bmV.length(); i++){
			if (vx.dotProduct(bmV[i].ptCen() - ptEdge) > 0){
				bmStretchTo.append(bmV[i]);
				break;
			}
		}
		// find next distribution stud other side of construction
		bmV = (-vx).filterBeamsPerpendicularSort(bmAll);
		ptEdge = _Pt0 + vx * bIsRight * (d0 + dBB * 0.5 + dFrameW) - vy * (dHH * 0.5);
		for (int i = 0; i < bmV.length(); i++){
			if ((-vx).dotProduct(bmV[i].ptCen() - ptEdge) > 0){
				bmStretchTo.append(bmV[i]);
				break;
			}
		}



		//create horizontal beam
		bmH.dbCreate(_Pt0 - vy * (dHH * 0.5), vx, vy, vz, dBB + 2 * (dFrameW + d0), dFrameW, dBmDepth , 0, -1, -1);
		bmH.setColor(32);// TH 28.06.2007
		bmH.assignToElementGroup(el,TRUE,0,'Z');
		if (sStretchHor == sAr1[0])
			for (int i = 0 ; i < bmStretchTo.length(); i++)
				bmH.stretchDynamicTo(bmStretchTo[i]);

		_Beam.append(bmH);

		//create horizontal topbeam
		bmH2.dbCreate(_Pt0 - vx * (0.5 * dBB + d0) + vy * (dHH * 0.5 + d0), vx, vy, vz, U(200), dFrameW, dBmDepth , -1, -1, -1);
		bmH2.setColor(32);// TH 28.06.2007
		bmH2.assignToElementGroup(el,TRUE,0,'Z');
		if (bmRoof.length() > 0) bmH2.stretchDynamicTo(bmRoof[0]);
		if (bmRoof.length() > 1) bmH2.stretchDynamicTo(bmRoof[1]);
		_Beam.append(bmH2);
		
		for (int i = 0 ; i < bmStretchTo.length(); i++)
			if (bmH2.envelopeBody().hasIntersection(bmStretchTo[i].envelopeBody()))
				bmStretchTo[i].stretchDynamicTo(bmH2);
		
		// create horizontal firstframe
		if (nType == 3){
			bmH3 = bmH2.dbCopy();
			bmH3.transformBy(vy * bmH3.dD(vy));
		}

		//create vertical left beam
		bm.dbCreate(_Pt0 - vx * (dBB * 0.5 + d0), vy, vx, vz, 0.5 * dHH  + d0, dFrameW, dBmDepth , 1, -1, -1);
		bm.setColor(32);// TH 28.06.2007
		bm.stretchDynamicTo(bmH);
		bm.stretchDynamicTo(bmH2);		
		bm.assignToElementGroup(el,TRUE,0,'Z');
		_Beam.append(bm);	

		//create vertical right beam
		bm.dbCreate(_Pt0 + vx * (dBB * 0.5 + d0), vy, vx, vz, 0.5 * dHH  + d0, dFrameW, dBmDepth , 1, 1, -1);
		bm.setColor(32);// TH 28.06.2007
		bm.stretchDynamicTo(bmH);
		bm.stretchDynamicTo(bmH2);	
		bm.assignToElementGroup(el,TRUE,0,'Z');
		_Beam.append(bm);	
		
		//split hor top beam
		bmH2.dbSplit(_Pt0 + vx * (0.5 * dBB + d0), _Pt0 - vx * (0.5 * dBB + d0));

		//create studs
		Point3d  pStudIns = _Pt0 - vx * (pN0 -1) * dFrameW * 0.5 - vy * (dHH * 0.5 + U(50));
		for (int i = 0; i < pN0; i++){
			bm.dbCreate(pStudIns, vy, vx, vz, U(400), dFrameW, dBmDepth , -1, 0, -1);
			bm.setColor(32);// TH 28.06.2007
			bm.stretchDynamicTo(bmH);
			bm.stretchDynamicTo(bmBottom);
			bm.assignToElementGroup(el,TRUE,0,'Z');
			_Beam.append(bm);
			pStudIns = pStudIns + vx * dFrameW;
		}

		for (int i = 0; i < bmRoof.length(); i++) 
			if (nType < 3)
				bmRoof[i].stretchDynamicTo(bmK0);
			// split roof beams for firstframe
			else{
				bmFirstFrame.append(bmRoof[i].dbSplit(ptSplitType3[i],ptSplitType3[i]));
				bmFirstFrame[i].stretchDynamicTo(bmH2);
				bmRoof[i].stretchDynamicTo(bmH3);	
				bmH3.stretchDynamicTo(bmFirstFrame[i]);			
			}
	}
	
	if (nType == 4)
	{
		Beam bmFrameBot, bmFrameTop;
		bmFrameBot.dbCreate(ptKlotzShape[0], vx * bIsRight, vy, vz, Vector3d(ptKlotzShape[0]-ptKlotzShape[3]).length(), dFrameW, dBmDepth , 1, 1, -1);
		bmFrameBot.setColor(32);// TH 28.06.2007
		
		//bm.stretchDynamicTo(bmH);
		//bm.stretchDynamicTo(bmBottom);
		bmFrameBot.assignToElementGroup(el,TRUE,0,'Z');
		_Beam.append(bmFrameBot);
		Vector3d vxFrameTop = ptKlotzShape[2]-ptKlotzShape[1];
		vxFrameTop.normalize();
		bmFrameTop.dbCreate(ptKlotzShape[1], vxFrameTop, vxFrameTop.crossProduct(vz), vz, 1.5 * Vector3d(ptKlotzShape[1]-ptKlotzShape[2]).length(), dFrameW, dBmDepth , 1, 1, -1);
		bmFrameTop.setColor(32);// TH 28.06.2007
		bmFrameTop.setSubLabel("PK groﬂ Rahmen");
		//bm.stretchDynamicTo(bmH);
		//bm.stretchDynamicTo(bmBottom);
		bmFrameTop.assignToElementGroup(el,TRUE,0,'Z');
		_Beam.append(bmFrameTop);
		
		bm.dbCreate(ptKlotzShape[0], vy,vx * bIsRight, vz, Vector3d(ptKlotzShape[0]-ptKlotzShape[1]).length(), dFrameW, dBmDepth , 1, 1, -1);
		bm.setColor(32);// TH 28.06.2007	
		bm.stretchDynamicTo(bmFrameTop);
		bm.stretchDynamicTo(bmFrameBot);
		bm.assignToElementGroup(el,TRUE,0,'Z');		
		_Beam.append(bm);
		
		bm.dbCreate(ptKlotzShape[3], vy,vx * bIsRight, vz, Vector3d(ptKlotzShape[2]-ptKlotzShape[3]).length(), dFrameW, dBmDepth , 1, -1, -1);
		bm.setColor(32);// TH 28.06.2007	
		bm.stretchDynamicTo(bmFrameTop);
		bm.stretchDynamicTo(bmFrameBot);
		bm.assignToElementGroup(el,TRUE,0,'Z');		
		_Beam.append(bm);		
	}
	s3.set(sAr1[1]);
}//ENDcreate studs

//beam tools
  Cut ct3(_Pt0 + vx * bIsRight * 0.5 * dBB, vx * bIsRight);
  Cut ct4(ptKlotzShape[1], -vx * bIsRight);
  Beam bmPK[0], bmPK0[0], bmPKGRahmen[0];
  for (int i = 0; i < _Beam.length(); i++) {
	if (_Beam[i].name() == "Pfettenklotz")
		bmPK.append(_Beam[i]);
	else if( _Beam[i].subLabel() == "PK0")
		bmPK0.append(_Beam[i]);		
	else if( _Beam[i].subLabel() == "PK groﬂ Rahmen")
		bmPKGRahmen.append(_Beam[i]);		
  }

  // sheets
  for (int i = 0; i < sh1.length(); i++) {
	if (sh1[i].name() == "Pfettenklotz") 
		sh1[i].addTool(ct1,0);
  }

  if (nType == 0) {
  		for (int i = 0; i < bmPK.length(); i++){
			//if(sHorVer == sArHorVer[1])
			if(!bmPK[i].vecX().isParallelTo(vy)){
				bmPK[i].addTool(ct3,0);
			}
			// add roofplanecut only for beams over _Pt0
			if (bmPK[i].ptCen().Z() + 0.5 * bmPK[i].dL() > _Pt0.Z()){
				bmPK[i].addTool(ct1);
			}
			//cut pk if it overlaps plate
			Point3d ptEdge = bmPK[i].ptCen() + vx * bIsRight * 0.5 * bmPK[i].dD(vx);
			if (bmPK[i].vecX().isParallelTo(vy) &&
				(vx*bIsRight).dotProduct(ptEdge- (_Pt0 + vx * bIsRight * dBB * 0.5)) > 0){
				bmPK[i].addTool(ct3,0);
			}
		}

		Beam bm0;
		bmAll = (-bIsRight *vx).filterBeamsPerpendicularSort(bmAll);//(bIsRight * vy)
		bm0 = bmAll[0];
		Cut ctBm0(_Pt0 - vy * (0.5 * dHH + dFrameW), vy);
		if (bm0.ptCen().Z() + 0.5 * bm0.dL() > _Pt0.Z())	
			bm0.addTool(ctBm0);



		// find closest top plate
		double dDistToPlate=U(200000);
		int nRoofBmIndex = 0;
		for (int i = 0; i < bmRoof.length(); i++){
			if (abs(vx.dotProduct(bmRoof[i].ptCen() - _Pt0)) < dDistToPlate){
				dDistToPlate = abs(vx.dotProduct(bmRoof[i].ptCen() - _Pt0));
				nRoofBmIndex  = i;
			}
		}
		Cut ctRoof (_Pt0 - vx * bIsRight * (0.5 * dBB + d0) , vx * bIsRight);
		if (bmRoof.length()-1 >= nRoofBmIndex)
			bmRoof[nRoofBmIndex].addTool(ctRoof,1);
	}
  else if (nType == 1) {
  	for (int i = 0; i < bmPK.length(); i++){
			bmPK[i].addTool(ct3,0);
			bmPK[i].addTool(ct1,1);
	}
  }
  else if (nType == 2) {
  	for (int i = 0; i < bmPK.length(); i++){
			bmPK[i].addTool(ct1,1);
		if (nRequiredRoofPlanes == 2) bmPK[i].addTool(ct2,1);
	}
  }
  else if (nType == 4) {
  	for (int i = 0; i < bmPKGRahmen.length(); i++){
			bmPKGRahmen[i].addTool(ct3,1);
			bmPKGRahmen[i].addTool(ct4,1);
	}
  }


//Sheet solid subtract
Body bd0 (_Pt0, vz, vx, vy, U(20000), dBB + 2 * d0, dHH + 2 * d0, 0,0,0);
Body bd3 (_Pt0, vz, vx, vy, U(20000), dBB + 2 * dOffsetZn3 , dHH + 2 * dOffsetZn3 , 0,0,0);
SolidSubtract sosu0 (bd0,_kSubtract);
SolidSubtract sosu3 (bd3,_kSubtract);
for (int i = 0; i < sh1.length(); i++) sh1[i].addTool(sosu0);
for (int i = 0; i < sh3.length(); i++) sh3[i].addTool(sosu3);
for (int i = 0; i < sh6.length(); i++) sh6[i].addTool(sosu0);

	// collect sawing depth
	double dSawDepth[0];
	for(int i = -5; i < 6; i++){
		if (i != 0) {
			double dTmpSawD = el.zone(i).dH();
			if ( dTmpSawD <= 0)
				dSawDepth.append(0);
			else if ( dTmpSawD < U(59))
				dSawDepth.append(dTmpSawD + U(1));
			else if ( dTmpSawD >= U(59))
				dSawDepth.append(U(59));
		}
	}

// declare tsl props
	String sScriptName = "hsbS‰gelinie"; // name of the script
	Vector3d vecUcsX = vx;
	Vector3d vecUcsY = vy;
	Vector3d vecUcsZ = vz;
	Beam lstBeams[0];
	Entity lstEnts[0];
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
	
// set global tsl props
	lstEnts.append(el);
	//lstPropInt.append(nColor); //	0	color
	lstPropInt.append(1); //		1	zone
	lstPropInt.append(1); //		2	tooling index
	
	//lstPropString.append(sDimStyle); //			0	dimstyle
	//lstPropString.append(sTool1); //				0	tool
	lstPropString.append(T("Left")); //			1	side
	lstPropString.append(T("Against course")); //2	turning direction
	lstPropString.append(sOverShoot1); //			3	overshoot
	//lstPropString.append(T("Yes")); //			4	vacuum
	
	lstPropDouble.append(U(10));//				0 	Depth
	lstPropDouble.append(0);//				1 	Angle
	if (bIsRight == TRUE)
			lstPropString[0] = T("Right");// side		
	TslInst tsl;		

//Zone 1 tooling
	PLine plMill1(vz);
	PLine plMill1_6(vz);
	PLine plMill2(vz);
	Line lnZ(_Pt0 + bIsRight * vx * 0.5 * dBB, vy);
	//Line lnZ2(_Pt0 + bIsRight * vx * (0.5 * dBB - dKlotzB[nType]), vy);
	Line lnZ2(ptKlotzShape[0], vy);
	if (nType ==0) {
		//plMill1.addVertex(lnZ.intersect(pnRoofplane,0));
		plMill1.addVertex(_Pt0 + bIsRight * vx * (0.5 * dBB) + vy * (0.5 * dHH + d0));
		plMill1.addVertex(_Pt0 - bIsRight * vx * (0.5 * dBB + d0) + vy * (0.5 * dHH + d0));
		plMill1.addVertex(_Pt0 - bIsRight * vx * (0.5 * dBB + d0) - vy * (0.5 * dHH + d0));
		plMill1.addVertex(_Pt0 + bIsRight * vx * 0.5 * dBB - vy * (0.5 * dHH + d0));

		plMill1_6 = plMill1;

		plMill2.addVertex(lnZ2.intersect(pnRoofplane,0));
		plMill2.addVertex(_Pt0 - bIsRight * vx * 0.5 * dBB + vy * (0.5 * dHH + d0));
		plMill2.transformBy(-bIsRight * vx * d0);
		/*ElemSaw saw2 (1, plMill2, dSawDepth[5],1, -bIsRight,_kTurnAgainstCourse, _kYes);
		saw2.setVacuum(_kYes);
		el.addTool(saw2);*/

		
		//send tool as satellite
		lstPoints.append(_Pt0);
		lstPoints.append(lnZ2.intersect(pnRoofplane,0));
		lstPoints.append(_Pt0 - bIsRight * vx * (0.5 * dBB +d0)+ vy * (0.5 * dHH + d0));
		lstPoints[0].transformBy(-bIsRight * vx * d0);
		lstPoints[1].transformBy(-bIsRight * vx * d0);			
		
		lstPropString[0] = T("Right");
		if (bIsRight == TRUE)
			lstPropString[0] = T("Left");// side	
			
		lstPropDouble[0] = dSawDepth[5];
		if(_bOnInsert|| _bOnElementConstructed || _bOnDebug)
			tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
					lstPropInt, lstPropDouble,lstPropString ); 
	}
	else if (nType ==1 || nType ==4){
		
		if (bIsRight)
			lstPropString[0] = T("Left");	
		else
			lstPropString[0] = T("Right");
		plMill1.addVertex(ptKlotzShape[2]);
		plMill1.addVertex(ptKlotzShape[3]);
		plMill1.addVertex(ptKlotzShape[0]);
		//plMill1.addVertex(_Pt0 + bIsRight * vx * (0.5 * dBB - dKlotzB[nType]) + vy * (0.5 * dHH + d0));
		//plMill1.addVertex(_Pt0 + bIsRight * vx * (0.5 * dBB - dKlotzB[nType]) + vy * (0.5 * dHH + d0));
		//plMill1.addVertex(lnZ2.intersect(pnRoofplane,0));	

		lnZ = Line(_Pt0 - bIsRight * vx * (0.5 * dBB + d0), vy);
		plMill1_6.addVertex(lnZ.intersect(pnRoofplane,0));
		plMill1_6.addVertex(_Pt0 - bIsRight * vx * (0.5 * dBB + d0) - vy * (0.5 * dHH + d0));
		plMill1_6.addVertex(_Pt0 + bIsRight * vx * (0.5 * dBB) - vy * (0.5 * dHH + d0));
		//plMill1_6.addVertex(lnZ2.intersect(pnRoofplane,0));

		plMill2.addVertex(_Pt0 - bIsRight * vx * (0.5 * dBB + d0)+ vy * (0.5 * dHH + d0));
		plMill2.addVertex(_Pt0 + bIsRight * vx * (0.5 * dBB)+ vy * (0.5 * dHH + d0));
	}
	else if (nType ==2 || nType ==3){
		Line lnX(_Pt0 + vy * (0.5 * dHH + d0), vx);
		if (bIsRight)
			lstPropString[0] = T("Right");	
		else
			lstPropString[0] = T("Left");
		plMill1.addVertex(_Pt0 - bIsRight * vx * (0.5 * dBB + d0)+ vy * (0.5 * dHH + d0));
		plMill1.addVertex(_Pt0 - bIsRight * vx * (0.5 * dBB + d0) - vy * (0.5 * dHH + d0));
		plMill1.addVertex(_Pt0 + bIsRight * vx * (0.5 * dBB + d0) - vy * (0.5 * dHH + d0));
		plMill1.addVertex(_Pt0 + bIsRight * vx * (0.5 * dBB + d0) + vy * (0.5 * dHH + d0));	

		plMill1_6.addVertex(_Pt0 - bIsRight * vx * (0.5 * dBB + d0) + vy * (0.5 * dHH + d0));
		plMill1_6.addVertex(_Pt0 - bIsRight * vx * (0.5 * dBB + d0) - vy * (0.5 * dHH + d0));
		plMill1_6.addVertex(_Pt0 + bIsRight * vx * (0.5 * dBB + d0) - vy * (0.5 * dHH + d0));
		plMill1_6.addVertex(_Pt0 + bIsRight * vx * (0.5 * dBB + d0) + vy * (0.5 * dHH + d0));

		plMill2.addVertex(lnX.intersect(pnRoofplane,0));
		plMill2.addVertex(lnX.intersect(pnRoofplane2,0));

	}

	// Zone 1 tooling
	lstPropInt[0] = 1; // zone	
	lstPoints.setLength(0);
	lstPoints.append(_Pt0);
	lstPoints.append(plMill1.vertexPoints(TRUE));
	lstPropDouble[0] = dSawDepth[5];

	if(_bOnInsert|| _bOnElementConstructed|| _bOnDebug)
		tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
				lstPropInt, lstPropDouble,lstPropString ); 
	//ElemSaw saw1(1, plMill1, dSawDepth[5],1, -bIsRight,_kTurnAgainstCourse, _kYes);
	//saw1.setVacuum(_kYes);
	//el.addTool(saw1);
	
	if (nType == 2 || nType ==3){
		lstPoints.setLength(0);
		lstPoints.append(_Pt0);
		lstPoints.append(plMill2.vertexPoints(TRUE));
		lstPropString[0] = T("Left");
		if (bIsRight == TRUE)
			lstPropString[0] = T("Right");// side			
		lstPropDouble[0] = dSawDepth[5];
		if(_bOnInsert|| _bOnElementConstructed|| _bOnDebug)
			tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
				lstPropInt, lstPropDouble,lstPropString ); 
		
		//ElemSaw saw1_2(1, plMill2, dSawDepth[5],1, -bIsRight,_kTurnAgainstCourse, _kYes);		
		//saw1_2.setVacuum(_kYes);
		//el.addTool(saw1_2);		
	}

	//Zone 3 tooling
	if (nType == 2 || nType ==3) {
		PLine plMill3(vz);
		plMill3.addVertex(_Pt0 - bIsRight * vx * (0.5 * dBB + dOffsetZn3 )+ vy * (0.5 * dHH + dOffsetZn3 ));
		plMill3.addVertex(_Pt0 - bIsRight * vx * (0.5 * dBB + dOffsetZn3 ) - vy * (0.5 * dHH + dOffsetZn3 ));
		plMill3.addVertex(_Pt0 + bIsRight * vx * (0.5 * dBB + dOffsetZn3 ) - vy * (0.5 * dHH + dOffsetZn3 ));
		plMill3.addVertex(_Pt0 + bIsRight * vx * (0.5 * dBB + dOffsetZn3 ) + vy * (0.5 * dHH + dOffsetZn3 ));		
		
		lstPropInt[0] = 3; // zone
		lstPropString[0] = T("Left");
		if (bIsRight)
			lstPropString[0] = T("Right");// side			
		lstPropString[2] = sOverShoot3;
		lstPoints.setLength(0);
		lstPoints.append(_Pt0);
		lstPoints.append(plMill3.vertexPoints(TRUE));
		lstPropDouble[0] = dSawDepth[7];
		if(_bOnInsert|| _bOnElementConstructed|| _bOnDebug)
			tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
				lstPropInt, lstPropDouble,lstPropString ); 
		//ElemSaw saw3 (3, plMill1, dSawDepth[7],1, -bIsRight,_kTurnAgainstCourse, _kNo);
		//saw3.setVacuum(_kYes);
		//el.addTool(saw3);
	}

	//Zone 6 tooling		
	//ElemSaw saw6 (6, plMill1_6, dSawDepth[4],1, -bIsRight,_kTurnAgainstCourse, _kYes);
	//ElemSaw saw6_2 (6, plMill2, dSawDepth[4],1, -bIsRight,_kTurnAgainstCourse, _kYes);
	//saw6.setVacuum(_kYes);
	if (s1 == sAr1[0]){
		lstPropInt[0] = -1; // zone
		if (nType == 0 && bIsRight == TRUE)
			lstPropString[0] = T("Left");
		else if (nType == 0 && bIsRight == FALSE)
			lstPropString[0] = T("Right");
		else if ((nType == 1 || nType == 4) && bIsRight == TRUE)
			lstPropString[0] = T("Right");	
		else
			lstPropString[0] = T("Left");
		
		
		lstPropString[2] = sOverShoot3;		
		lstPoints.setLength(0);
		lstPoints.append(_Pt0);
		lstPoints.append(plMill1_6.vertexPoints(TRUE));
		lstPropDouble[0] = dSawDepth[4];
		if(_bOnInsert|| _bOnElementConstructed|| _bOnDebug)
			tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
				lstPropInt, lstPropDouble,lstPropString );
		
		lstPoints.setLength(0);
		lstPoints.append(_Pt0);
		lstPoints.append(plMill2.vertexPoints(TRUE));
		if(_bOnInsert|| _bOnElementConstructed|| _bOnDebug)
			tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
				lstPropInt, lstPropDouble,lstPropString );		
		
		//el.addTool(saw6);
		//el.addTool(saw6_2);
	}

// display
	Display dp(3);
	if (_PtG.length() <= 0)
		_PtG.append(_Pt0 + vx * dBB + vy * U(10));
	//dp.dimStyle("HSB25");
	PLine  plKlotz(vz);
	plKlotz.addVertex(_Pt0 - vx * 0.5 * dBB - vy * 0.5 * dHH );
	plKlotz.addVertex(_Pt0 + vx * 0.5 * dBB - vy * 0.5 * dHH );
	plKlotz.addVertex(_Pt0 + vx * 0.5 * dBB + vy * 0.5 * dHH );
	plKlotz.addVertex(_Pt0 - vx * 0.5 * dBB + vy * 0.5 * dHH );
	plKlotz.addVertex(_Pt0 - vx * 0.5 * dBB - vy * 0.5 * dHH );
	plKlotz.addVertex(_Pt0 + vx * 0.5 * dBB + vy * 0.5 * dHH );
	plKlotz.addVertex(_Pt0 + vx * 0.5 * dBB - vy * 0.5 * dHH );
	plKlotz.addVertex(_Pt0 - vx * 0.5 * dBB + vy * 0.5 * dHH );
	dp.draw(plKlotz);
	dp.draw(bm.name(), _PtG[0], vx, vy, 1,1);
	dp.draw(dBB/U(10) + "/" + dHH/U(10), _PtG[0] - vy * U(20), vx, vy, 1,-1);


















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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"E0`4`%`!0`4`%`!0`4`%`
M!0`4`*!WZ#U-.P["Y`Z<_6C0-$(23UHN#=Q*0@H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@!VW'WN/YT[=QV[AG'0?C1?L%[;"$YZTA"4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`H!/09H"UQ<`=3GV%,=DMQ-W8<"BX7["4A!0`4`%`!0`4`%`!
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
B0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%``#_V10`
`


















#End
