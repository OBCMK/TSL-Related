#Version 8
#BeginDescription
/// Version 1.25   29.05.2009   th@hsbCAD.de
///   - Rücksprung Nagelreihen oberhalb Öffnungen





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 25
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses TSL erzeugt Nagelreihen auf der gewählten Zone
/// </summary>

/// <remark Lang=en>
/// Lux Haus  design copyright applies
/// </remark>

/// History
/// Version 1.25   29.05.2009   th@hsbCAD.de
///   - Rücksprung Nagelreihen oberhalb Öffnungen
/// Version 1.24   23.04.2009   th@hsbCAD.de
///   - unterbrochene Sägelinien an Schrägen korrigiert
/// Version 1.23   16.02.2009   th@hsbCAD.de
///   - Sägelinien an UK Element korrigiert
/// Version 1.22   29.01.2009   th@hsbCAD.de
///   - ungeklammerte Plattenstreifen werden nun für alle Wandformen erkannt
/// Version 1.21   23.01.2009   th@hsbCAD.de
///    - für Giebelwände wird im Bereich von Anschlußwänden auf eventuell ungeklammerte Plattenstreifen geprüft
///      und diese werden ungeachtet der gewählten Parameter mindestens einmal mittig vertikal geklammert
/// Version 1.20   12.04.2007   AL
///    - Bei AWH wurde der Abstand auf 70 mm vergrößert. Z.77
/// Version 1.19   24.01.2007   AL
///    - TSL "Lux-E-Schacht" wird erkannt.
/// Version 1.18   01.08.2006   th@hsbCAD.de
///    - Sägelinien an Giebelwänden werden nur erzeugt, wenn der Startpunkt
///      der Sägelinie innerhalb der um 20mm nach innen versetzten Elementkontur
///      liegt
/// Version 1.17   01.08.2006   th@hsbCAD.de
///    - Giebelwände erhalten in der gewählten Zone am linken bzw. rechten Wandende eine vertikale Sägelinie, 
///      wenn keine Montageplatte auf dieser Seite vorgesehen ist.
/// Version 1.16   19.05.2006   th@hsbCAD.de
///    - Toleranzwert für schräge Sägelinien ergänzt
/// Version 1.15   16.05.2006   AL
///    - Nagelabstand "Vertikal" auf 100 mm geä.
/// Version 1.14   10.05.2006   AL
///    - neue Eigenschaft "Vertikaler Abstand" hinzu   Z. 17 + 100
/// Version 1.13   05.05.2006   th@hsbCAD.de
///    - bugFix
/// Version 1.12   05.05.2006   th@hsbCAD.de
///    - Wandanschluß mit LUX-Wandverschraubung90° wird erkannt
///    - Toleranzwerte ergänzt
/// Version 1.11   04.05.2006   th@hsbCAD.de
///    - Sägelinien an Schrägen werden auf die Länge der Kante erzeugt
///    - neue Eigenschaften um Rücksprünge an Schrägen und oberer Kante zu definieren
///    - der Plattenrücksprung oben wird nur bei Giebelwänden keine Auswirkung
///    - der Plattenrücksprung schräg hat Auswirkung bei allen schrägen  Plattenkanten
/// Version 1.10   19.04.2006   AL
///    - vorhandene Sägelinien wird nur in Zone -2 gelöscht!
/// Version 1.9   30.03.2006   AL
///    - vorhandene Sägelinien "TSL LUX-Sägelinie" werden, wenn vorhanden, gelöscht und nach dem Klammern wieder eingefügt!
/// Version 1.8   16.12.2005   th@hsbCAD.de
///    - bugFix Haustür
///    - bugFix Seite Sägelinie
/// Version 1.7   15.12.2005   th@hsbCAD.de
///    - neue Optionen 'CNC Operationen erzeugen' generiert wahlweise
///      Nagelreihen und/oder horizontale Sägelinien innerhalb des
///      gewählten Grenzbereiches
/// Version 1.6   09.12.2005   th@hsbCAD.de
///    - Wandanschluß mit DGT wird erkannt
/// Version 1.5   24.11.2005   AL
///    - für AWH wurde Abstand der NR auf 50 mm geä.
/// Version 1.4   11.11.2005   th@hsbCAD.de
///    - AWH wird erkannt und umrandend genagelt
///    - Wandanschluß mit WandverschraubungT wird erkannt
/// Version 1.4   04.11.2005   AL
///    - Index-Vorgabe von 20 auf 30 geä.
/// Version 1.3   03.11.2005   th@hsbCAD.de
///    - neue Option 'Filter Material ' erzeugt nur Nagelreihen auf Platten mit dem
///     gleichen Material. Wird diese Angabe frei gelassen, so werden alle Platten
///     der gewählten Zone genagelt.
/// Version 1.2   26.10.2005   AL
///    - Vorgaben geändert
/// Version 1.1   26.10.2005   th@hsbCAD.de
///    - Indexkorrektur
/// Version 1.0   06.10.2005   th@hsbCAD.de
///    - erzeugt Nagelreihen auf der gewählten Zone
///    - die Nagelreihen werden abhängig von der Plattenkontur erzeugt, eine Prüfung ob




// basics and props
	U(1,"mm");
	double dEps=U(0.01);
	int nDebugMaster = false;
	
 	int nArZone[]={-5,-4,-3,-2,-1,1,2,3,4,5};
	String sArNY[] = {T("No"), T("Yes")};
	
	PropInt nZoneA(0,nArZone,T("Zone"),3);
	
	PropString sMatFilter(0,"GKB", T("Filter Material"));
	
	PropInt nToolIndex(4,30,T("Tooling index"));	
	PropDouble dDistA(0,U(125),T("Nailing distance"));	
	PropDouble dShrinkDistSheet(1,U(20), T("Distance to Edge") + " " + T("Sheet"));		
	PropDouble dShrinkDistSheetTop(5,U(150), T("Distance to Edge") + " " + T("Sheet")+ " " + T("Top"));	
	PropDouble dShrinkDistSheetSloped(6,U(150), T("Distance to Edge") + " " + T("Sheet")+ " " + T("Sloped"));
	PropDouble dShrinkDistSheetVertical(7,U(100), T("Distance to Edge") + " " + T("Sheet")+ " " + T("Vertical"));

	
	PropDouble dNailModule(2,U(410), T("Horizontal Distance Between Naillines"));	
	
	String sArCreateCNC[] = {T("All"),T("Naillines"), T("Sawline")};
	PropString sCreateCNC(1,sArCreateCNC, T("Create CNC Operations"));	
	int nCreateCNC = sArCreateCNC.find(sCreateCNC);
	
	PropDouble dLowMargin(3, 0, T("Lower Saw Margin"));
	PropDouble dUpMargin(4, U(400), T("Upper Saw Margin"));
		
// bOnInsert
	if (_bOnInsert) {


  		// request the user for input properties
  		showDialog();

		//get element
		PrEntity ssEl("Select element(s)", Element());
  		if (ssEl.go())
    		_Element = ssEl.elementSet();
		return;
	}// end bOnInsert
	

// all elements
	for (int e = 0; e< _Element.length(); e++){
		// declare standards
		Element el = _Element[e];
		if (!el.bIsValid()) continue;

		CoordSys cs;
		Point3d ptOrg;
		Vector3d vx,vy,vz;

		cs = el.coordSys();
		ptOrg = cs.ptOrg();
		_Pt0 = ptOrg;
		vx=cs.vecX();
		vy=cs.vecY();
		vz=cs.vecZ();
	
		vx.vis(ptOrg, 1);
		vy.vis(ptOrg, 3);
		vz.vis(ptOrg, 150);	
		
		int bIsGable = FALSE;			
		
		// collect all openings
		Opening op[0];
		op = el.opening();
		PlaneProfile ppOp[0];
		PlaneProfile ppMinOp[0];
		
		for (int o = 0; o< op.length(); o++){
			TslInst tsl[0];
			tsl = op[o].tslInstAttached();
			for (int t = 0; t< tsl.length(); t++){
				if (tsl[t].scriptName() == "LOP" && tsl[t].propString(0) == "Aussenwasserhahn"){
					PlaneProfile ppSub = PlaneProfile(op[o].plShape());
					ppSub.shrink(-U(70));
					ppOp.append(ppSub );
				}// end if
			}// next t
		}// next o
	
		// collect all T-Connection Openings
		TslInst tsl[0];
		tsl = el.tslInstAttached();
		for (int t = 0; t< tsl.length(); t++){
			String sMyScript = tsl[t].scriptName();
				if (tsl[t].scriptName() == "WandverschraubungT" || tsl[t].scriptName() == "LUX-DGT"  || tsl[t].scriptName() == "LUX-Wandverschraubung90°" || tsl[t].scriptName() == "Lux-E-Schacht"){
				int bOk = FALSE;
				Map mapT = tsl[t].map();				
				
				if (sMyScript == "LUX-Wandverschraubung90°" && abs(vz.dotProduct(mapT.getVector3d("vNN"))) < U(0.01))
					bOk = TRUE;
				else if (sMyScript == "WandverschraubungT" && mapT.getVector3d("vNN").isParallelTo(vz))
					bOk = TRUE;
				else if (sMyScript == "LUX-DGT" && mapT.getVector3d("vNN").isParallelTo(vz))
					bOk = TRUE;		
				else if (sMyScript == "Lux-E-Schacht" && mapT.getVector3d("vES").isParallelTo(vz))
					bOk = TRUE;		
								

				if (mapT.hasPLine("plNN") && bOk){		// Verticaler Abstand
					PlaneProfile ppSub = PlaneProfile(mapT.getPLine("plNN"));
					ppMinOp.append(ppSub );
					ppSub.shrink(-dShrinkDistSheetVertical + dShrinkDistSheet);
					ppOp.append(ppSub );
//					ppSub.vis(5);
				}

				if (mapT.hasPLine("plES") && bOk){		// Verticaler Abstand E-Schacht
					PlaneProfile ppSub = PlaneProfile(mapT.getPLine("plES"));
					ppMinOp.append(ppSub );
					ppSub.shrink(- U(50));
					ppOp.append(ppSub );
					
//					ppSub.vis(5);
				}

			}// end if
			else if (tsl[t].scriptName() == "LUX-Giebeldefinition")
				bIsGable = TRUE;

			// vorhandene Sägelinien werden gelöscht
			else if (tsl[t].scriptName() == "LUX-Sägelinie" && tsl[t].propInt(0) == -2){ //wenn Sägelinie auf Zone -2 liegt
				//int test = tsl[t].propInt(0); // returns the value of the PropInt with OPM name strName
				//reportNotice("\n" + tsl[t].scriptName()+ ": wird gelöscht" + test);
				//	reportNotice("\n" + tsl[t].scriptName()+ ": wird gelöscht");
				tsl[t].dbErase(); //tsl-instanz wird gelöscht
			}
		}// next t
	
	// collect sheets of zone
		Sheet sh[] = _Element[e].sheet(nZoneA);	
	
	
	// get top height of sheet
		double dMaxHeight = 0;
		
		for (int s = 0; s < sh.length(); s++){	
			Point3d ptSh[]=sh[s].plEnvelope().vertexPoints(TRUE);
			for (int p = 0; p < ptSh.length(); p++)
				if (vy.dotProduct(ptSh[p]-ptOrg) > dMaxHeight)
					dMaxHeight = vy.dotProduct(ptSh[p]-ptOrg); 
		}
		dMaxHeight = dMaxHeight - dShrinkDistSheet;
	

	
	
//	CNC All or Naillines------------------------------------------------------------------	CNC All or Naillines
	LineSeg lsAllNail[0];
	if (nCreateCNC <= 1){
		// remove all nailing lines of nZone with color nColorIndex
		NailLine nlOld[] = el.nailLine(nZoneA);
		for (int n=0; n<nlOld.length(); n++) {
			NailLine nl = nlOld[n];
			int nCol = nl.color();
			 
			if (nl.color()==nToolIndex)
				nl.dbErase();
		}

		for (int s = 0; s < sh.length(); s++)
		{
			String sFilterMaterial = sMatFilter;
			sFilterMaterial.makeUpper();
			String shMat = sh[s].material() ;
			shMat.makeUpper();
			if (sMatFilter == "" ||shMat == sFilterMaterial){
				PlaneProfile pp = sh[s].profShape();
				PlaneProfile ppSaw = pp;
				// subtract openings
				for (int o = 0; o< ppOp.length(); o++){				
					PlaneProfile ppSub = ppOp[o];				
					// extract contact of enlarged opening
					ppSub.intersectWith(pp);										
					pp.subtractProfile(ppSub);				
				}


				pp.shrink(dShrinkDistSheet);				
				ppSaw.shrink(dShrinkDistSheet);
				pp.vis(2);


				
				// analyse planeprofile for subtraction of top and sloped edge
				PLine plPP[0];
				plPP = pp.allRings();
				int nIsOp[0];
				nIsOp = pp.ringIsOpening();
				//loop over non openings
				for (int l = 0; l < plPP.length(); l++){
					if (!nIsOp[l]){
						Point3d pt[] = plPP[l].vertexPoints(FALSE);
						for (int p = 0; p < pt.length()-1; p++)
						{
							double dDistX = abs(vx.dotProduct(pt[p+1]-pt[p]));
							double dDistY = abs(vy.dotProduct(pt[p+1]-pt[p]));
							
						// sloped
							if (dDistX>U(0.1) && dDistY>U(0.1)){
								Point3d ptPPMid = (pt[p]+pt[p+1])/2;
								Vector3d vxPP = pt[p+1] - pt[p];	vxPP.normalize();	//vxPP.vis(ptPPMid,1);
								Vector3d vyPP = vxPP.crossProduct(vz);	//vyPP.vis(ptPPMid,3);
								PLine plSub(vz);
								plSub.addVertex(ptPPMid - vxPP * U(10000));
								plSub.addVertex(ptPPMid + vxPP * U(10000));
								plSub.addVertex(ptPPMid + vxPP * U(10000) + vyPP * dShrinkDistSheetSloped * 2);
								plSub.addVertex(ptPPMid - vxPP * U(10000) + vyPP * dShrinkDistSheetSloped * 2);
								plSub.close();
								plSub.transformBy(-vyPP * (dShrinkDistSheetSloped -dShrinkDistSheet));
								pp.subtractProfile(PlaneProfile(plSub));		
								ppMinOp.append(PlaneProfile(plSub));													
								//ptPPMid.vis(p);
								
							}//endif dDistX/dDisty

						// top
							if (dDistX>U(0.1) && dDistY<U(0.1) && 
								vy.dotProduct(pt[p]-ptOrg) >= dMaxHeight-U(0.1)){
								Point3d ptPPMid = (pt[p]+pt[p+1])/2;
								Vector3d vxPP = pt[p+1] - pt[p];	vxPP.normalize();	
								Vector3d vyPP = vxPP.crossProduct(vz);
								vxPP.vis(ptPPMid,1);
								vyPP.vis(ptPPMid,3);
								
								if (vy.isParallelTo(vyPP) && !bIsGable)//if (vy.dotProduct(vyPP)>0 && !bIsGable)
								{
									;
									PLine plSub(vz);
									plSub.addVertex(ptPPMid - vxPP * U(10000));
									plSub.addVertex(ptPPMid + vxPP * U(10000));
									plSub.addVertex(ptPPMid + vxPP * U(10000) + vy * dShrinkDistSheetTop * 2);
									plSub.addVertex(ptPPMid - vxPP * U(10000) + vy * dShrinkDistSheetTop * 2);
									plSub.close();
									plSub.transformBy(-vy * (dShrinkDistSheetTop -dShrinkDistSheet));
									pp.subtractProfile(PlaneProfile(plSub));	
									ppMinOp.append(PlaneProfile(plSub));
								}														
								ptPPMid.vis(p);
								
							}//endif dDistX/dDisty							
						}// next p				
					}// end if no opening
				}// next l
				
				plPP = pp.allRings();
				
				
				for(int l = 0; l < plPP.length(); l++){
					
					// get max distribution width
					LineSeg ls = pp.extentInDir(vx);
					double dMax = abs(vx.dotProduct(ls.ptStart()-ls.ptEnd()));
					double dVerticalNaillines = dMax / dNailModule;
					int nVerticalNaillines = dVerticalNaillines + 0.999;
			
					Point3d pt = ls.ptStart();
					plPP[l].vis(6);
					for (int n = 0; n < nVerticalNaillines-1; n++){
						pt.transformBy(vx * dMax/nVerticalNaillines);
						//pt.vis(n);
						Point3d ptInt[] = plPP[l].intersectPoints(pt,vy);
						if (ptInt.length() > 1){
							LineSeg lsV(ptInt[0], ptInt[1]);
							lsV.vis(4);
							lsAllNail.append(lsV);
							// make ElemNail tool to be used in the construction of a nailing line
							ElemNail enl(nZoneA, ptInt[0], ptInt[1], dDistA, nToolIndex);
			
							// add the nailing line to the database
							if (!nDebugMaster ){
								NailLine nl; 
								nl.dbCreate(el, enl);
								nl.setColor(nToolIndex); // set color of Nailing line
							}
						}
					}// next n
				
					// make ElemNail tool to be used in the construction of a nailing line
					ElemNail enlOutline(nZoneA, plPP[l], dDistA, nToolIndex);	
//plPP[l].vis(6);				
					// append the outline segments to the collection
					Point3d ptSeg[] = plPP[l].vertexPoints(false);
					for (int n=0;n<ptSeg.length()-1;n++)
						lsAllNail.append(LineSeg(ptSeg[n],ptSeg[n+1]));
					
					
					
					// add the nailing line to the database
					if (!nDebugMaster ){
						NailLine nlOL; nlOL.dbCreate(el, enlOutline);
						nlOL.setColor(nToolIndex); // set color of Nailing line
					}
					//ls.vis(s);
				}// endif ring found
			}// end if valid material
		}//next s
		
		
			
	}// endif all/naillines -------------------------------------------------------------------- endif all/naillines
	
	
// declare global sheet PP
	PlaneProfile ppGlobal, ppGlobalBrutto;		
	
	
	// CNC type  All / Sawline ----------------------------------------------------------------- CNC type  All / Sawline
	if(nCreateCNC == 0 || nCreateCNC == 2){// saw
		// declare tsl props for satellite
		Vector3d vecUcsX = _XW;
		Vector3d vecUcsY = _YW;
		Beam lstBeams[0];
		Element lstElements[1];
		Point3d lstPoints[0];
	
		int lstPropInt[0];
		double lstPropDouble[1];
		String lstPropString[0];
		TslInst tsl;
		lstElements[0] = el;
		
		PlaneProfile pp;
		for (int s = 0; s < sh.length(); s++){
					
		//modify ppGlobalBrutto = all sheets incl. montage
			if(ppGlobalBrutto.area() < U(10))
				ppGlobalBrutto= sh[s].profShape();
			else
				ppGlobalBrutto.unionWith(sh[s].profShape());
			
			
			String sFilterMaterial = sMatFilter;
			sFilterMaterial.makeUpper();
			String shMat = sh[s].material() ;
			shMat.makeUpper();
			if (sMatFilter == "" ||shMat == sFilterMaterial){
				PlaneProfile ppSh = sh[s].profShape();
				if(ppGlobal.area() < U(10)*U(10))
					ppGlobal = ppSh;
				else
					ppGlobal.unionWith(ppSh);
				
				ppSh.shrink(-U(5));
				if (pp.area() < U(1)*U(1))
					pp = ppSh;
				else
					pp.unionWith(ppSh);
					
					
					
					
			}// end if valid mat
		
		}//next s
		pp.shrink(U(5));
		pp.vis(3);
		
		//get rings
		PLine pl[] = pp.allRings();
		int nIsOp[0];
		nIsOp = pp.ringIsOpening();
		
		
		
		//loop over non openings
		for (int i = 0; i < pl.length(); i++){
			if (!nIsOp[i])
			{
				// make sure the pline does not hjave multiple grips on it's segments
				PLine plThis = pl[i];
				Point3d ptThis[] = plThis.vertexPoints(FALSE);
				
				LineSeg ls[0];
				for (int p = 0; p < ptThis.length()-1; p++)
				{
					if (ls.length()<1)
						ls.append(LineSeg(ptThis[p+1],ptThis[p]));
					else
					{
						Vector3d vxLs, vyLs;
						vxLs =ls[ls.length()-1].ptEnd()-ls[ls.length()-1].ptStart() ; vxLs.normalize();
						vyLs = vxLs.crossProduct(vz);	
						double d=abs(vyLs.dotProduct(ptThis[p+1]-ls[ls.length()-1].ptStart()));
						if (d<dEps)
						{
							ls[ls.length()-1] = LineSeg(	ls[ls.length()-1].ptStart() ,ptThis[p+1]);
							//ls[ls.length()-1].ptStart().vis(1);	
						}
						else
						{
							ls.append(LineSeg(ptThis[p],ptThis[p+1]));
							//ls[ls.length()-1].ptStart().vis(2);	
						}
					}		
				}

			// redefine plThis;
				plThis = PLine();				
				for (int p = 0; p < ls.length(); p++)
				{
					plThis.addVertex(ls[p].ptStart());
					if (p==ls.length()-1)
						plThis.addVertex(ls[p].ptEnd());	

				}
				plThis.close();
					
				int nColor = 1;
				Point3d pt[] = plThis.vertexPoints(FALSE);
				Point3d ptSorted[0];
				ptSorted = pt;
				ptSorted = Line(ptOrg,vy).orderPoints(ptSorted);
				
				
				PLine plSaw;
				
				for (int p = 0; p < pt.length()-1; p++)
				{
					double dDist0 = vy.dotProduct(pt[p]-ptOrg);
					double dDist1 = vy.dotProduct(pt[p+1]-ptOrg);
					double dDistX = abs(vx.dotProduct(pt[p+1]-pt[p]));
					double dDistY = abs(vy.dotProduct(pt[p+1]-pt[p]));
					LineSeg ls;	
					
					pt[p].vis(2);
					
					if ((dDist0 > dLowMargin && dDist0 < dUpMargin) && 
						(dDist1 > dLowMargin && dDist1 < dUpMargin) &&
						
						!vy.isParallelTo(pt[p]-pt[p+1]) )
					{
						ls = LineSeg(pt[p], pt[p+1]);
						ls.vis(6);
						nColor++;
					
						lstPropDouble.setLength(0);
						lstPoints.setLength(0);		
						lstPropString.setLength(0);
			
						lstPropInt.append(nZoneA);
						lstPropInt.append(1);		// tooling index
						lstPropInt.append(_kRight);		
						lstPropInt.append(_kOverShoot);
						lstPropDouble.append(el.zone(nZoneA).dH());
						lstPropString.append(T("No"));	
						
						lstPoints.append(ls.ptStart());
						lstPoints.append(ls.ptEnd());															
						if (!nDebugMaster){
							tsl.dbCreate("LUX-Sägelinie", vecUcsX,vecUcsY,lstBeams, lstElements,lstPoints,
								lstPropInt, lstPropDouble,lstPropString ); // create new instance	
						}	
					}
					else if (vy.dotProduct(pt[p] - ptSorted[0]) > 0 &&
						dDistX > U(1) && dDistY > U(1)  &&
						
						!vy.isParallelTo(pt[p]-pt[p+1])) {
						ls = LineSeg(pt[p], pt[p+1]);
//						ls.vis(2);
						nColor++;
					
						lstPropDouble.setLength(0);
						lstPoints.setLength(0);		
						lstPropString.setLength(0);
			
						lstPropInt.append(nZoneA);
						lstPropInt.append(1);		// tooling index
						lstPropInt.append(_kRight);		
						lstPropInt.append(_kOverShoot);
						lstPropDouble.append(el.zone(nZoneA).dH());
						lstPropString.append(T("No"));	
						
						lstPoints.append(ls.ptStart());
						lstPoints.append(ls.ptEnd());															
						if (!nDebugMaster){
							tsl.dbCreate("LUX-Sägelinie", vecUcsX,vecUcsY,lstBeams, lstElements,lstPoints,
								lstPropInt, lstPropDouble,lstPropString ); // create new instance	
						}	
					}
					
					
					
				}	
			}//endif is opening	
		}//next i
		
		// createsawline at end if gable wall
		if (bIsGable)
		{
			PlaneProfile ppEnvelope(el.plEnvelope());
			ppEnvelope.shrink(U(20));
			//ppEnvelope.vis(4);
			//ppGlobal.vis(1);		ppGlobalBrutto.vis(3);
			LineSeg lsNetto = ppGlobal.extentInDir(vx);		
			LineSeg lsBrutto = ppGlobalBrutto.extentInDir(vx);		//lsBrutto.vis(3);

		// check if extreme point of brutto is within netto range
		// bigger means it has a montage sheet
			double dStartNetto, dStartBrutto, dEndBrutto, dEndNetto;
			dStartNetto = abs(vx.dotProduct(lsNetto.ptMid()-lsNetto.ptStart()));
			dStartBrutto = abs(vx.dotProduct(lsNetto.ptMid()-lsBrutto.ptStart()));
			dEndNetto = abs(vx.dotProduct(lsNetto.ptMid()-lsNetto.ptEnd()));
			dEndBrutto = abs(vx.dotProduct(lsNetto.ptMid()-lsBrutto.ptEnd()));	
		
			// create saw at left end
			int nStartIsIn = ppEnvelope.pointInProfile(lsNetto.ptStart());
			if (dStartNetto  > dStartBrutto- U(1) && nStartIsIn == 1)
				{
				Point3d pt = lsNetto.ptStart();
				PLine plSaw(vz);
				plSaw.addVertex(pt-vx * U(1) - vy*U(10000));
				plSaw.addVertex(pt-vx * U(1) + vy*U(10000));
				plSaw.addVertex(pt+vx * U(1) + vy*U(10000));
				plSaw.addVertex(pt+vx * U(1) - vy*U(10000));
				plSaw.close();
				PlaneProfile ppSaw(plSaw);
				ppSaw.intersectWith(ppGlobal);
				LineSeg lsSaw = ppSaw.extentInDir(vy);				lsSaw.vis(6);	
			
				Point3d ptSaw[0];
				ptSaw.append(lsSaw.ptStart());
				ptSaw.append(lsSaw.ptEnd());	
				//make sure points are vertical sorted		
				if (vy.dotProduct(ptSaw[1]-ptSaw[0])<0)
					ptSaw.swap(0,1);
			
				// reset props
				lstPropDouble.setLength(0);
				lstPoints.setLength(0);		
				lstPropString.setLength(0);
				lstPoints.setLength(0);
			
				lstPropInt.append(nZoneA);
				lstPropInt.append(1);		// tooling index
				lstPropInt.append(_kRight);		
				lstPropInt.append(_kOverShoot);
				lstPropDouble.append(el.zone(nZoneA).dH());
				lstPropString.append(T("No"));	
						
				lstPoints.append(ptSaw[0]);	//ptSaw[0].vis(0);
				lstPoints.append(ptSaw[1]);	//ptSaw[1].vis(1);														
				if (!nDebugMaster)
					tsl.dbCreate("LUX-Sägelinie", vecUcsX,vecUcsY,lstBeams, lstElements,lstPoints,
						lstPropInt, lstPropDouble,lstPropString ); // create new instance	
			}// endif saw on left end
		
		
		// create saw at right end	
			int nEndIsIn = ppEnvelope.pointInProfile(lsNetto.ptEnd());	
			if (dEndNetto > dEndBrutto- U(1) && nEndIsIn == 1)
			{
				Point3d pt = lsNetto.ptEnd();
				PLine plSaw(vz);
				plSaw.addVertex(pt-vx * U(1) - vy*U(10000));
				plSaw.addVertex(pt-vx * U(1) + vy*U(10000));
				plSaw.addVertex(pt+vx * U(1) + vy*U(10000));
				plSaw.addVertex(pt+vx * U(1) - vy*U(10000));
				plSaw.close();
				PlaneProfile ppSaw(plSaw);
				ppSaw.intersectWith(ppGlobal);
				LineSeg lsSaw = ppSaw.extentInDir(vy);		lsSaw.vis(6);	
			
				Point3d ptSaw[0];
				ptSaw.append(lsSaw.ptStart());
				ptSaw.append(lsSaw.ptEnd());	
				//make sure points are vertical sorted			
				if (vy.dotProduct(ptSaw[1]-ptSaw[0])<0)
					ptSaw.swap(0,1);

				// reset props			
				lstPropDouble.setLength(0);
				lstPoints.setLength(0);		
				lstPropString.setLength(0);
				lstPoints.setLength(0);
			
				lstPropInt.append(nZoneA);
				lstPropInt.append(1);		// tooling index
				lstPropInt.append(_kLeft);		
				lstPropInt.append(_kOverShoot);
				lstPropDouble.append(el.zone(nZoneA).dH());
				lstPropString.append(T("No"));	
						
				lstPoints.append(ptSaw[0]);	//ptSaw[0].vis(0);
				lstPoints.append(ptSaw[1]);	//ptSaw[1].vis(1);														
				if (!nDebugMaster)
					tsl.dbCreate("LUX-Sägelinie", vecUcsX,vecUcsY,lstBeams, lstElements,lstPoints,
						lstPropInt, lstPropDouble,lstPropString ); // create new instance	
			}// endif saw on right end
			


		}//end is gable
		
	// check if small sheets will have naillines applied
	{
		// check if every ring of a a valid sheet has at least one nailline			
		PlaneProfile ppCheck4Nail = pp;//GlobalBrutto;
		for (int o=0;o<ppMinOp.length();o++)
			ppCheck4Nail.subtractProfile(ppMinOp[o]);	
		
		
		// loop sheets	
		for (int s=0;s<sh.length();s++)
		{
			PlaneProfile ppSh = sh[s].profShape();	
			ppSh.intersectWith(ppCheck4Nail);
			
			
			PLine pl[] = ppSh.allRings();
			int bIsOp[] = ppSh.ringIsOpening();
			// loop rings which should contain a nailline
			for (int x=0;x<pl.length();x++)
			{
				int bFound;
				if (!bIsOp[x])
				{
					//ppSh.vis(2);
					for (int l=0;l<lsAllNail.length();l++)
					{
						if (PlaneProfile (pl[x]).pointInProfile(lsAllNail[l].ptMid())!=_kPointOutsideProfile)
						{
	//						lsAllNail[l].vis(1);
							bFound=true;
							break;
						}
					}// next l
				}	
				
				// if no nail segment was found in this ring we like to add one
				if (!bFound)
				{
					PlaneProfile ppX(pl[x]);
					LineSeg lsX = ppX.extentInDir(vy);
					Point3d ptX[0];
					ptX = pl[x].intersectPoints(Line(lsX.ptMid(),vy));
					
					Point3d pt1,pt2;
					pt1 = lsX.ptStart();
					pt2 = lsX.ptEnd();
			
					// test minmal width 15mm: any strip smaller than this will be ignored
					if (abs(vx.dotProduct(pt1-pt2)) >=U(15) && 
						ptX.length()>1 &&
						vy.dotProduct(ptX[1]-ptX[0])>dShrinkDistSheet)
					{
						ptX[0].transformBy(vy * dShrinkDistSheet);
						//ptX[0].vis(2);	
						//ptX[1].vis(2);		
						
						// make ElemNail tool to be used in the construction of a nailing line
						ElemNail enl(nZoneA, ptX[0], ptX[1], dDistA, nToolIndex);
		
						// add the nailing line to the database
						if (!nDebugMaster ){
							NailLine nl; 
							nl.dbCreate(el, enl);
							nl.setColor(nToolIndex); // set color of Nailing line
						}					
					}
				}		
			}// next x
		}	
		//ppCheck4Nail.vis(211);		
		
	}// END check if small sheets will have naillines applied
		
		
		
		
		
		
		
	}// endif CNC type  All / Sawline ------------------------------------------------------ CNC type  All / Sawline
	
	}//next e element

	if (!nDebugMaster )
		eraseInstance();





#End
#BeginThumbnail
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
>`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`?__9
`

















#End
