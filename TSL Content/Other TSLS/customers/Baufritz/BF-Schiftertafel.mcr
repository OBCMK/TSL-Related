#Version 7
#BeginDescription
Version 1.8  06.11.2007   th@hsbCAD.de
   - Lage der Markierungs-Sägelininen robuster


Version 1.7  31.07.2006   th@hsbCAD.de
   - Ausrichtung Markierungssäge korrigiert
   - Fehlermeldung bei ungültiger Bauteilauswahl unterdrückt
   - TSL wird bei ungültiger Bauteilauswahl gelöscht

Version 1.6  25.07.2006   th@hsbCAD.de
   - Ausrichtung Markierungssäge gewechselt
Version 1.5  25.07.2006   th@hsbCAD.de
   - bugFix Ausrichtung
Version 1.4  25.07.2006   th@hsbCAD.de
   - zum Kehlsparren parallel verlaufende Sägelinien der Zone -1 werden beim Einfügen
    des TSL's durch das TSL 'hsbSägelinie' mit einer entsprechenden Lagekorrektur

    ersetzt.
   - Sägelinien mit einer Länge < 20mm werden gelöscht
Version 1.3  05.07.2005   th@hsbCAD.de
   - Ausrichtung Markierseite korrigiert
Version 1.2   06.04.2005   th@hsbCAD.de
    - Seite der Markierungssäge wählbar
    - der horizontale Abstand zum Traufpunkt (A)  wird lotrecht
      projiziert
Version 1.1   04.04.2005   th@hsbCAD.de
   - markierende Sägelinien in Zone 4 ergänzt
   - Nagelreihen auf Schiftern des Elementes
   - zum Editieren nicht definierter Parameter 
     der Maschinenbearbeitungen kann das TSL aufgelöst
     werden und mit den bekannten Basisbefehlen editiert werden
Version 1.0   04.04.2005   th@hsbCAD.de
   - erzeugt Sägelinie und Nagelreihen an Schifterelementen
   - löscht gewählte Sägelinie aus Detailgenerierung
   - benötigt die Auswahl von Sägelinie, Sparren, Kehlsparren und
     die Eingabe des Traufpunktes
   - Die Lage der Sägelinie leitet sich aus der Lage der ursprünglichen Sägelinie,
     dem horizontalen Abstand zum Traufpunkt (A) und dem definierten Abstand
     zum Kehlsparren (B) ab
    - Die Nagelreihen des Sparrens werden durch die Parameter (C) und (D) gesteuert,
      die Lage ist  zudem abhängig vom realtiven Abstand zum Schnittpunkt zwischen
      Kehl- und Normalsparren (E). Lassen es die eingestellten Werte zu, so werden
      zwei Nagelreihen erzeugt - bei schmäleren Querschnitten wird nur eine Nagelreihe
      generiert.
    - Die Nagelreihe des Kehlsparrens kann seitlich durch den Parameter (F) verschoben
      werden.









#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 8
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------
*  Copyright (C) 2006 by
*  Thorsten Huck
*  hsb SYSTEMS gmbh
*  Germany
*
*  The program may be used and/or copied only with the written
*  permission from hsb SYSTEMS gmbh, or in accordance with
*  the terms and conditions stipulated in the agreement/contract
*  under which the program has been supplied.
*
*  All rights reserved.
*
*
* REVISION HISTORY
* ----------------
*
* Revised:  060731
* Change:  1.7
*
*/
// basics and props
	U(1,"mm");
	setExecutionLoops(2);

	//int nArZn[] = {-5,-4,-3,-2,-1,1,2,3,4,5};
	//PropInt nZn(0,nArZn, T("Zone"),5);


	PropDouble dDistToEdge(0,U(500),T("Distance to Traufpunkt") + (" (A)"));
	PropDouble dDistToValley(1,U(20),T("Distance Saw to Valley Rafter") + (" (B)"));


	PropDouble dNailOffsetL(2,U(40),T("Nailing Offset Length") + (" (C)"));
	PropDouble dNailOffsetW(3,U(20),T("Nailing Offset Side") + (" (D)"));
	PropDouble dNailOffsetLValley(4,U(200),T("Nailing Offset to Valley Zone -1") + (" (E)"));
	PropDouble dNailOffsetValley(5,U(20),T("Nailing Offset Side Valley  Zone -1") + (" (F)"));

	dNailOffsetL.setDescription(T("Describes Nailing Offset to Edge of Beam in Length"));
	dNailOffsetW.setDescription(T("Describes Nailing Offset to Edge of Beam in Width"));
	dNailOffsetLValley.setDescription(T("Describes Nailing Offset on Rafter relative to Intersection with Valley"));
	dNailOffsetValley.setDescription(T("Describes Nailing Offset on Valley relative to Edge of Valley"));
	PropInt nToolingIndexNail(0,11,T("Tooling Index") + " " + T("Nailing") + " " + T("Zone") + " -1");
	PropDouble dNailingDistance(6,U(68),T("Nailing Offset") + " " + T("Zone") + " -1");

	PropDouble dNailOffsetZone1(8,U(500),T("Distance to Valley Zone 1"));
	PropInt nToolingIndexNail1(3,11,T("Tooling Index") + " " + T("Nailing") + " " + T("Zone") + " 1");
	PropDouble dNailingDistance1(9,U(250),T("Nailing Offset") + " " + T("Zone") + " 1");

	PropInt nToolingIndexMarkSaw(2,13,T("Tooling Index") + " " + T("Marking Saw"));
	PropDouble dDepthMarkSaw(7,U(8),T("Depth Marking Saw"));
	String sArSideMarking[] = {T("Bottom"), T("Top")};
	PropString sSideMarking(1,sArSideMarking,T("Side Marking"),1);

	PropInt nColor (1,171,T("Color"));
	String sArNY[] = {T("No"), T("Yes")};
	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));


// bOnInsert
	if(_bOnInsert){
		_Beam.append(getBeam(T("Select rafter")));
		_Beam.append(getBeam(T("Select valley rafter")));
		// sawline
		PrEntity ssE("\n" + T("Select sawline from detail"));
		if (ssE.go()) { 		
   			Entity ents[0];
		   ents = ssE.set(); 
		   for (int i=0; i<ents.length(); i++) {
				String sTypeName = ents[i].typeName();
				sTypeName.makeUpper();
				if ("HSB_EELEMENTSAW" == sTypeName){
					_Entity.append(ents[i]);
					continue;
				}
			}
		}
		// Traufpunkt
		_Pt0 = getPoint(T("Select Traufpunkt"));

		showDialog();
		return;
	}	

// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(171);

	int nSideMark = -1;
	if (sSideMarking == sArSideMarking[1])
		nSideMark = 1;

// collect grippoints of sawline
	Point3d ptSaw[0];
	for (int i = 0; i < _Entity.length(); i++) {
		Entity ent = _Entity[i];
		String sTypeDXFName = ent.typeDxfName();
		sTypeDXFName.makeUpper();
		if (sTypeDXFName == "HSBEELEMENTSAW" && !_Map.hasPoint3d("ptSaw0")){
			ptSaw = ent.gripPoints();
			for (int p = 0; p < ptSaw.length(); p++) 	
				_Map.setPoint3d("ptSaw"+p,ptSaw[p]);
			ent.dbErase();
		}
	}

// collect Points from Map
	for (int i = 0; i < _Map.length(); i++){
		if (_Map.hasPoint3d("ptSaw" + i)){
			ptSaw.append(_Map.getPoint3d("ptSaw" + i));
			ptSaw[ptSaw.length()-1].vis(i);
		}
	}

// declare standards
	if (_Beam.length() < 0)
	{
		eraseInstance();
		return;
	}	
	Element el = _Beam[0].element();
	if (!el.bIsValid())
	{
		eraseInstance();
		return;
	}		

// stop execution if not 2 points found
	if (ptSaw.length() < 2 || !el.bIsValid()){
		Display dpErr(1);
		dpErr.draw(scriptName(), _Pt0, _XW, _YW, 0,0,_kDeviceX);
		return;
	}

// Beams
	Beam bm0 = _Beam[0];
	Beam bm1 = _Beam[1];

// ptSaw[0] is always at Ridge
	if (ptSaw[1].Z() > ptSaw[0].Z())
		ptSaw.swap(0,1);

// define vec of saw and nail
	Vector3d vx,vy,vz;
	vx = ptSaw[1] - ptSaw[0];
	vx.normalize();
	vy =_ZW.crossProduct(vx);
	vy.normalize();
	Vector3d vxHor =vy.crossProduct(_ZW);
	vz = vx.crossProduct(vy);

// check side of valley rafter
	double dVR = vy.dotProduct(bm1.ptCen() - bm0.ptCen());
	int nSide = _kRight;
	if (dVR < 0){
		vy = -vy;
		nSide = _kLeft;
	}

// vis vectors
	vx.vis(_Pt0,1);
	vxHor.vis(_Pt0,2);
	vy.vis(_Pt0,3);
	vz.vis(_Pt0,150);

	Point3d ptOrg = el.ptOrg();
	
// find offset to outer rafter edge
	double dBmW = bm0.dD(vy);
	double dOffsetToRafterEdge = 0.5 * dBmW  + vy.dotProduct(ptSaw[0]- bm0.ptCen()) ;

// move ptSaw[0] + [1]
	ptSaw[0].transformBy(-vy * dOffsetToRafterEdge);
	ptSaw[1].transformBy(-vy * dOffsetToRafterEdge);



// define plane and move ptSaw[1] to offseted point
	Plane pn(_Pt0 - vxHor * dDistToEdge, vxHor);
	ptSaw[1] = Line(ptSaw[0], vx).intersect(pn,0);



// add vertex
	ptSaw.append(ptSaw[1]  + vy * dBmW);



// find intersection of valley rafter and rafter
	Line lnValley(bm1.ptCen()- bm1.vecD(vx) * 0.5 * bm1.dD(vx), bm1.vecX());// 
	Plane pnRafter(bm0.ptCen(), vy);
	Point3d ptValley = lnValley.intersect(pnRafter, 0.5 * bm0.dD(vy));
	Vector3d vxValley = Line (bm1.ptCen(), bm1.vecX()).intersect(pnRafter, 0.5 * bm0.dD(vy)) - bm1.ptCen();
	vxValley.normalize();
	vxValley.vis(ptValley,2);	

	Plane pnRafterBottom(bm0.ptCen(), vz);
	ptValley = Line(ptValley,_ZW).intersect(pnRafterBottom, -0.5 * bm0.dD(vz) - el.zone(-1).dH());
	ptValley.vis(6);
	ptSaw.append(ptValley + vx * dDistToValley);

// Points for nailing on rafter
	Point3d ptNail[0];
	double dOffsetSaw0ToValley = vx.dotProduct( ptValley - ptSaw[0]) ;
	ptNail.append(ptSaw[0] + vx * (dOffsetSaw0ToValley - dNailOffsetLValley) + vy * dNailOffsetW);

	ptNail.append(ptSaw[1] - vx * dNailOffsetL + vy * dNailOffsetW);

// get vectors of valley
	Vector3d vyValley, vzValley, vxValleyHor;
	vzValley = bm1.vecD(_ZW);
	vzValley.normalize();
	vyValley =vzValley.crossProduct(vxValley);
	vyValley.normalize();
	vyValley.vis(ptValley,3);
	vxValleyHor =vyValley.crossProduct(_ZW);
	vxValleyHor.vis(ptValley,1);
	vzValley.vis(ptValley,150);

// get y-vector from valley projected to elem cs
	Vector3d vyValleyElem;
	vyValleyElem = vz.crossProduct(vxValley);
	vyValleyElem.vis(ptValley,3);

// plane at side of valley but alligned with element
	Plane pnVallElem(bm1.ptCen() - vyValley * 0.5 * bm1.dD(vyValley), vyValleyElem);

// collect extreme dim points on valley
	Point3d ptDimValley[0];
	ptDimValley = bm1.realBody().extremeVertices(vxValleyHor);
	for (int i = 0; i < ptDimValley.length(); i++)
		ptDimValley[i].vis(i);

// Points for nailing on valleyrafter
	Point3d ptNailValley[0];

// Points for nailing the valley
	ptNailValley.append(ptValley - vxValley * dNailOffsetL + bm1.vecD(vx) * dNailOffsetValley); 
	ptNailValley.append(Line(ptDimValley[0], _ZW).intersect(Plane(ptValley, vzValley),0) + vxValley * dNailOffsetL);

	for (int i = 0; i < ptNailValley.length(); i++){
		ptNailValley[i].transformBy(bm1.vecD(vx) * dNailOffsetValley);
		ptNailValley[i].vis(1);
	}


// add saw line
	PLine plSaw(vz);
	for (int i = 0; i < ptSaw.length(); i++)
		plSaw.addVertex(ptSaw[i]);

	ElemSaw saw(-1,plSaw,el.zone(-1).dH(),1, nSide, _kTurnAgainstCourse,_kOverShoot);
	el.addTool(saw);

// add nail line
	ElemNail nail(-1, ptNail[0], ptNail[1],  dNailingDistance, nToolingIndexNail);
	el.addTool(nail);	
	if (dBmW > 2 * dNailOffsetW){
		nail.transformBy(vy * (dBmW - 2 * dNailOffsetW));
		el.addTool(nail);	
	}

	for (int i = 0; i < ptNail.length(); i++)
		ptNail[i].vis(2);

// add nail line on valley
	ElemNail nailValley(-1, ptNailValley[0], ptNailValley[1],  dNailingDistance, nToolingIndexNail);
	el.addTool(nailValley);	

// collect all roof laths and create marking cut on counterlaths
	Sheet sh5[] = el.sheet(5);
	for (int i = 0; i < sh5 .length(); i++){
		Body bdSh = sh5[i].envelopeBody();
		Point3d pt[] = bdSh.extremeVertices(vx);
		double dX, dY;
		if (pt.length() > 0)
			dX = abs(vx.dotProduct(pt[0] -pt[1]));
		pt = bdSh.extremeVertices(vy);
		if (pt.length() > 0)
			dY = abs(vy.dotProduct(pt[0] -pt[1]));

		if (dX > 0 && dY > 0)
		{
			Point3d ptSaw5_0 = sh5[i].ptCen() + vy * 0.5 * dY - vx * 0.5 * dX * nSideMark;
			Point3d ptSaw5_1 = sh5[i].ptCen() - vy * 0.5 * dY - vx * 0.5 *dX * nSideMark;
			ElemSaw saw5(4,ptSaw5_0,ptSaw5_1,vz,U(12),1, nSide * nSideMark, _kTurnAgainstCourse,_kOverShoot);	
			el.addTool(saw5);
		}
	}



// collect all schifter beams
	Beam bm[] = el.beam();
	Sheet sh1[] = el.sheet(1);
	Sheet sh_1[] = el.sheet(-1);
  	CoordSys csBeam = el.zone(1).coordSys();
	// get the coordSys of the back of the zone to nail
	CoordSys csSheet = el.zone(1).coordSys();
	CoordSys csSheet_1 = el.zone(-1).coordSys();
	Beam bmSchift[0];
	for (int i = 0; i < bm.length(); i++){
		if (bm[i].vecX().isParallelTo(vx) && bm[i] != bm1)
			bmSchift.append(bm[i]);
	}

// calculate the nailing lines

	Plane planeBeam(csBeam.ptOrg(),csBeam.vecZ());
	double dTolDistPlaneBeam = U(3);
	double dShrinkDistBeam = U(10);
	Plane planeSheet(csSheet.ptOrg(),csSheet.vecZ());
	Plane planeSheet_1(csSheet_1.ptOrg(),csSheet_1.vecZ());
	double dTolDistPlaneSheet = U(3);
	double dShrinkDistSheet = U(10);
	int bAllowSheetsToMerge = TRUE;
	double dShrinkDistNailLine = U(5);

// calculate the nailing lines zone-1 
  	LineSeg arSeg_1[] = NailLine().calculateAllowedNailLineSegments(
		bmSchift,Plane(el.zone(-1).ptOrg(),el.zone(-1).vecZ()), U(3), dShrinkDistBeam,
		sh_1, planeSheet_1, dTolDistPlaneSheet, dShrinkDistSheet,
	   bAllowSheetsToMerge, dShrinkDistNailLine );
	// now add nailing lines
	for (int n=0; n<arSeg_1.length(); n++) {
		Point3d ptStart = arSeg_1[n].ptStart();
		Point3d ptEnd = arSeg_1[n].ptEnd();
		if (abs(vy.dotProduct(ptNail[0] -ptEnd)) < 0.5 * dBmW){
			double dMoveEnd = vx.dotProduct(ptEnd - ptNail[0]);
			ptEnd.transformBy(-vx * dMoveEnd);
			ptEnd.vis(2);
		}
		ElemNail elemNail_1(-1, ptStart, ptEnd, dNailingDistance, nToolingIndexNail);
		el.addTool(elemNail_1);
	} 
// calculate the nailing lines zone1 	
	Plane pnRafterTop(bm0.ptCen() + vz * 0.5 * bm0.dD(vz), vz);	
  	LineSeg arSeg[] = NailLine().calculateAllowedNailLineSegments(
		bmSchift,pnRafterTop, U(3), dShrinkDistBeam,
		sh1, planeSheet, dTolDistPlaneSheet, dShrinkDistSheet,
	   bAllowSheetsToMerge, dShrinkDistNailLine );

//calculate offset
	double dAngle = vx.angleTo(vxValley);
	double dOffsetAligned = dNailOffsetZone1/cos(dAngle);
  
	// now add nailing lines
	for (int n=0; n<arSeg.length(); n++) {

		Point3d ptStart = arSeg[n].ptStart();
		Point3d ptEnd = arSeg[n].ptEnd();
		double dSegL = vx.dotProduct(ptEnd - ptStart);
	   if (dSegL > dNailingDistance1/2){
			double dEndDist = vyValleyElem.dotProduct(ptEnd -ptValley);
			if (dEndDist  < dNailOffsetZone1){
				// find intersection with valley
				Point3d ptInt = Line(ptStart, vx).intersect(pnVallElem,0);
				ptInt.vis(6);
				double dTransform = dOffsetAligned - vyValleyElem.dotProduct(ptInt- ptEnd)/cos(dAngle);
				ptEnd.transformBy(-vx * dTransform);
			}
				if (vx.dotProduct(ptEnd - ptStart) > dNailingDistance1/2){
					ptStart.vis(n);	
					ptEnd.vis(n);	
	   				ElemNail elemNail1(1, ptStart, ptEnd, dNailingDistance1, nToolingIndexNail1);
					el.addTool(elemNail1);
				}
			
	  	}
	}


//collect sawlines along valley
	Group gr = el.elementGroup();
	Entity ents[0];
	ents = gr.collectEntities(FALSE, ToolEnt(), _kModelSpace);
	for (int e = 0; e < ents.length(); e++)
	{
		if (ents[e].typeDxfName() == "HSBEELEMENTSAW")
		{
			Point3d ptGrips[]=ents[e].gripPoints();
			if (ptGrips.length() > 1)
			{
				Vector3d vxSaw = ptGrips[0]-ptGrips[1];
				PLine plSaa(ptGrips[0],ptGrips[1] );
				
				// determine zone by location of grips
				double dZoneOffset = vz.dotProduct( ptGrips[0] - ptOrg);
				int nSgn = 1;
				int nMyZn;
				if (dZoneOffset < 0)
					nSgn = -1;
				for (int z = 1; z < 6; z++)
				{
					if (el.zone(nSgn*z).dH()>0)
					{
						double dThisZoneOffset = vz.dotProduct(el.zone(nSgn*z).ptOrg() -ptOrg) + el.zone(nSgn*z).dH()*nSgn;
						if (dZoneOffset >= dThisZoneOffset-U(0.5) && dZoneOffset <= dThisZoneOffset+U(0.5))
							nMyZn = z*nSgn;
					}	
					
				}	
				
				// delete very short sawlines
				if (vxSaw.length() < U(20))	
					ents[e].dbErase();	
					
				if (vxSaw.isParallelTo(bm1.vecX()) && nMyZn == -1 && _bOnDbCreated)//
				{


					// set TSL Props
					TslInst tsl;
					Vector3d vecUcsX = vx;
					Vector3d vecUcsY = vy;
					Beam lstBeams[0];
					Element lstElements[0];
					Point3d lstPoints[0];
					int lstPropInt[0];
					double lstPropDouble[0];
					String lstPropString[0];



					double dDist2Valley0 = Vector3d(ptGrips[0] - ptValley).length();
					double dDist2Valley1 = Vector3d(ptGrips[1] - ptValley).length();

					lstPropString.append(T("Left"));
					lstPropString.append(T("Against course"));
					lstPropString.append(T("No"));

					if (dDist2Valley0 > dDist2Valley1){
						ptGrips.swap(0,1);
						lstPropString[0] = T("Right");
					}
										
					lstPoints.append((ptGrips[0]-ptGrips[1])/2);
					lstPoints.append(Line(ptGrips[0],bm1.vecX()).intersect(Plane(ptValley, bm0.vecY()),0));
					lstPoints.append(ptGrips[1]);
					
					lstElements.append(el);
					
					lstPropInt.append(-1);
					lstPropInt.append(0);

					lstPropDouble.append(el.zone(-1).dH() + U(0.5));
					lstPropDouble.append(0);
										
										

					// create tsl sawline
					tsl.dbCreate("hsbSägelinie", vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, 
		      			lstPropInt, lstPropDouble, lstPropString ); // create new instance	

					// delete source sawline
					ents[e].dbErase();	
				}
			}
			
			/*for (int i=0; i<ptGrips.length(); i++)
			{
				for (int j=0; j<nZonesToErase.length(); j++)
				{
					if (abs(csEl.vecZ().dotProduct(ptGrips[i] - elRoof.zone(nZonesToErase[j]).ptOrg())) < elRoof.zone(nZonesToErase[j]).dH())
						;//ents[e].dbErase();
				}//next j
				
				
			}//next i
			*/
			
				
		}// endif typeDxf
	}//next e

// assigning
	assignToElementGroup(el,true,0,'E');

//Display
	//Display dpModel(nColor);
	//dpModel.dimStyle(sDimStyle);
	//dpModel.draw(scriptName(), _Pt0, vx, vy, 0,0,_kDeviceX);


/*	if (_bOnDebug){
		Display dpDebug(-1);
		Beam bmDebug[0];
		bmDebug = el.beam();
		Sheet shDebug[0];
		shDebug = el.sheet(-1);

		dpDebug.color(40);
		for (int i = 0; i < shDebug .length(); i++){
			Body bdDebug = shDebug [i].realBody();
			dpDebug.draw(bdDebug);
		}
		
		for (int i = 0; i < bmDebug.length(); i++) {
			Body bdDebug = bmDebug[i].realBody();
			if ((bmDebug[i] == bm0) || (bmDebug[i] == bm1))
				dpDebug.color(81);
			else
				dpDebug.color(32);
			dpDebug.draw(bdDebug);
		}
	}
	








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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"[0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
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
`







#End
