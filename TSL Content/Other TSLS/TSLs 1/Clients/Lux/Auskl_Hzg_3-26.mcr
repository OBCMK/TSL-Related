#Version 8
#BeginDescription
/// Version 2.2   30.03.2010   th@hsbCAD.de
/// Putz Ebene eingeführt: Bearbeitungen in Putzebene nicht möglich
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 2
#MinorVersion 2
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses TSL erzeugt die Ausklinkung(en) der Heizleitung im Element
/// </summary>

/// <remark Lang=en>
/// Lux Haus  design copyright applies
/// </remark>

/// History
/// Version 2.2   30.03.2010   th@hsbCAD.de
/// Putz Ebene eingeführt: Bearbeitungen in Putzebene nicht möglich
/// Version 2.1    02.07.2009    th@hsbCAD.de
///    bugfix Einfügen
/// 	die Platten-Bearbeitung wird immer auf die äußerste Zone referenziert
///    neue Eigenschaft 'Tiefe Platte' kontrolliert die Tife der Plattenbearbeitung. Standard = 24mm
/// Version 2.0    28.05.2009    th@hsbCAD.de
/// 	- Bearbeitung im Stab verbessert
/// Version 1.9   04.01.09   AL
///    - Index ElemMill von 1 auf 3 geä. Zeile 195 --> Maschinenoptimierung
/// Version 1.8   05.12.08   th@hsbCAD.de
///    - Datenexport Zeitvorgabe
/// Version 1.7    26.10.2006    AL
///    - Anzahl der Zeilen in den Eigenschaften auf 4 erhöht, um "kleine Pfeile" zu verhindern
/// Version 1.6    24.11.2005    th@hsbCAD.de
///    - Fehlermeldung bei Neuberchnung des Elements unterbunden
/// Version 1.5    19.05.2005    AL
///    - Höhe und Breite wird in Beschriftung übernommen.
/// Version 1.4    17.02.2005    th@hsb-systems.de
///    - Objektwahl und Referenzobjekte der Bemassung vollständig
///      überarbeitet (Stabcode unabhängig)
/// Version 1.3    06.08.2004    AL
///   - " _Beam = el[0].beam(); " in Zeile 95 ergänzt!
/// Version 1.3    25.06.2004    th@hsb-systems.de
///    Bemassung zeigen ja/nein
/// Version 1.2    25.06.2004    th@hsb-systems.de
///    Option links /  beide / rechts
/// Version 1.1    25.06.2004    th@hsb-systems.de
///    Bemassungstext rechts
/// Version 1.0    24.06.2004    th@hsb-systems.de
///    erzeugt Ausklinkung(en) der Heizleitung im Element

	U(1,"mm");
	
	PropDouble dWidth (0, U(260), T("Width"));
	PropDouble dDepth (1, U(240), T("Depth"));
	PropDouble dDepthSheets(3, U(24), T("|Depth|") + " " + T("|Sheet|"));
	PropDouble dHeight (2, U(30), T("Height"));
	
	String arSNY[]={T("No"),T("Yes")};
	String arSType[]={T("Left"),T("Both"), T("Right")};
	String arSide[]={T("Icon"),T("Opposite Icon")};
	PropString sType(0,arSType,T("Type"));
	PropString sBem(1,arSNY,T("Dimension"),1);
	PropString sSide(2,arSide,T("Side"),1);
	PropString sTxt(3,"Ausklinkung" ,T("Description"));
	String arTxt = sTxt;

	// set plaster namme
	String sPlaster = "PUTZ";

// on insert			
	if(_bOnInsert) {
	   _Element.append(getElement("\n" + T("Select element")));
		Element el = _Element[0];
		if (!el.bIsValid()) return;
	
		CoordSys cs;
		Point3d p0;
		Vector3d vx,vy,vz;
	
		cs = el.coordSys();
		p0 = cs.ptOrg();
		vx=cs.vecX();
		vy=cs.vecY();
		vz=cs.vecZ();
	
		Beam bm[] = el.beam();
		if (bm.length()<1)
		{
			reportNotice("\n" + scriptName() + " kann nur eingesetzt werden, wenn das betreffende Element Balken beinhaltet.");
			eraseInstance();
			return;	
		}
	
		// preset element width
		dDepth.set(el.dPosZOutlineFront() - el.dPosZOutlineBack());
		showDialog();  
	
		DimLine dlElement(p0,vx,vy);
		Point3d ptTmp[0];
		ptTmp = dlElement.collectDimPoints(bm,_kLeftAndRight);
		ptTmp=Line(p0,vx).orderPoints(ptTmp);
	
		//append grips left and right	
	   	_PtG.append(ptTmp[0] + vx * 0.5 * dWidth);
		_PtG.append(ptTmp[ptTmp.length()-1]-  vx * 0.5 * dWidth);
	
		_PtG.append(_PtG[1] + vx * (dWidth + U(300)) - vy * U(800));
		return;
	}
//end on insert________________________________________________________________________________




// declare standards
	if (_Element.length()<0)
	{
		eraseInstance();
		return;	
	}
	Element el = _Element[0];
	if (!el.bIsValid()) return;

	CoordSys cs;
	Point3d p0;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	p0 = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();

	int nFlipSide = 1;
	if ( sSide == arSide[1]) nFlipSide = -1;

// detect plaster zone, first found is valid. 0 means no plaster detected
	int nPlasterZone;
	for (int i=5;i>-6;i--)
		if (el.zone(i).material().makeUpper()==sPlaster)
		{
			nPlasterZone=i;
			break;	
		}



// set fixed pt0
	_Pt0 = p0;

//declare display
	Display dp(160);
	dp.dimStyle("INSTA");
	dp.addViewDirection(vz);
	Display dp2(160);
	dp2.addViewDirection(vy);

// collect outmost zone
	int nZn=1;
	for (int i = 1; i < 6; i++)
		if (el.zone(i*nFlipSide).dH()>0 && el.zone(i*nFlipSide).material().makeUpper()!=sPlaster)
			nZn = i*nFlipSide;
			
// relocate grips to outer surface at outline
	Line lnX(el.zone(nZn).ptOrg()  + vz * nFlipSide * el.zone(nZn).dH(), vx);
	_PtG[0] = lnX.closestPointTo(_PtG[0]);
	_PtG[1] = lnX.closestPointTo(_PtG[1]);

// collect gb
	GenBeam gb[] = el.genBeam();
	Beam bm[0];
	for (int i=0;i<gb.length();i++)
		if (gb[i].bIsKindOf(Beam()))
			bm.append((Beam)gb[i]);

		
//declare Dimension
	DimLine dlElement(_PtG[2],vx,vy);
	Point3d ptTmp[0];
	ptTmp = dlElement.collectDimPoints(bm,_kLeftAndRight);
	ptTmp=Line(p0,vx).orderPoints(ptTmp);
	Dim dim1;
	if (ptTmp.length() > 0)
		dim1 = Dim(dlElement,ptTmp[0], ptTmp[ptTmp.length()-1] );



// points for milling
	for (int i = 0; i < 2; i++) {
		if ( (i == 0 && (sType == arSType[0] || sType == arSType[1])) ||
			  (i == 1 && (sType == arSType[1] || sType == arSType[2]))){ 
			Point3d pBc[0];
			pBc.append(_PtG[i] - vx * 0.5 * dWidth );
			pBc.append(_PtG[i] - vx * 0.5 * dWidth + vy * dHeight);
			pBc.append(_PtG[i] + vx * 0.5 * dWidth + vy * dHeight);	
			pBc.append(_PtG[i] + vx * 0.5 * dWidth );
			for (int j = 0; j < 4; j++) pBc[j].vis(j);

		// polyline element view
			PLine plBc(vz);
			for (int j = 0; j < 4; j++) plBc.addVertex(pBc[j]);
			plBc.addVertex(pBc[1]);
			plBc.addVertex(pBc[2]);
			plBc.close();
			dp.draw(plBc);

		// polyline plan view
			PLine plPlan(vy);
			plPlan.addVertex(pBc[0]);
			plPlan.addVertex(pBc[0] - vz * nFlipSide * dDepth);
			plPlan.addVertex(pBc[3] - vz * nFlipSide * dDepth);
			plPlan.addVertex(pBc[3]);
			plPlan.addVertex(pBc[0]);
			plPlan.addVertex(pBc[3] - vz * nFlipSide * dDepth);
			plPlan.addVertex(pBc[3]);
			plPlan.addVertex(pBc[0] - vz * nFlipSide * dDepth);
			plPlan.close();
			dp2.draw(plPlan);

		//beam tooling
			_PtG[i].vis(i);
			//transformation and depth extension used for correction of sheeting inaccuracy
			BeamCut bc0 (_PtG[i] , vx, vz * nFlipSide, vy, dWidth, dDepth + U(0.002), 2*dHeight, 0, -1, 0);
			bc0.transformBy(vz * nFlipSide * U(0.001));
			//bc0.cuttingBody().vis(2);
			bc0.addMeToGenBeamsIntersect(gb);
			
		//polyline for elemtooling
			PLine plMill(vz);
			plMill.addVertex(pBc[0]);
			plMill.addVertex(pBc[1]);
			plMill.addVertex(pBc[2]);
			plMill.addVertex(pBc[3]);

		// elemtooling
			int nSide =1;
			for (int k = 0; k<2; k++)// icon/opposite side
			{
				int nZn=1*nSide;
				// get out most zone
				for (int j = 1; j < 6; j++)
					if (el.zone(j*nSide).dH()>0 && el.zone(j*nSide).material().makeUpper()!=sPlaster)
						nZn=j*nSide;

				double dDistToZone = abs(vz.dotProduct(_PtG[i] - el.zone(nZn).ptOrg()));
				if (dDepthSheets> 0 && dDepth >= dDistToZone) {
					ElemMill elemMill(nZn,plMill, dDepthSheets, 3, _kRight, _kTurnAgainstCourse, _kOverShoot);
					elemMill.setVacuum(_kYes);
					el.addTool(elemMill);
				}						
						
				nSide*=-1;
			}

		//elemtooling
			/*for (int j = -5; j <= 5; j++)
			{
				double dDistToZone = abs(vz.dotProduct(_PtG[i] - el.zone(j).ptOrg()));
				// do tooling for sheeting zones if toolintersects and zone exists
				if (j !=0) dZoneDepth  = el.zone(j).dH();
				if (dDepthSheets> 0 && dDepth >= dDistToZone) {
					ElemMill elemMill(j, plMill, dDepthSheets, 3, _kRight, _kTurnAgainstCourse, _kOverShoot);
					elemMill.setVacuum(_kYes);
					el.addTool(elemMill);
				}
			}*/


		// add points to dim and display
			if (sBem == arSNY[1]){
				dim1.append(pBc[0]);
				dim1.append(pBc[2]);

			}		

		}
	}


// display draw
	dp.color(92);
	if (sBem == arSNY[1]){
		dp.draw(dim1);
//		dp.draw(sTxt, _PtG[2], vx, vy,1,0);
		dp.draw(arTxt + " " + dHeight/10 + "/" + dWidth/10 + " cm", _PtG[2], vx, vy,1,0);

	}

//Datenexport Zeitvorgabe
	if (el.bIsValid()) 
	{
		assignToElementGroup(el,TRUE,0,'E');
		Map mapItem;
		mapItem.setInt("Quantity",1);
		ElemItem item(0,"Untergurtaussparung Heizleitung",_Pt0,el.vecX(),mapItem);
		item.setShow(_kNo);
		el.addTool(item);
		exportWithElementDxa(el);
	}






#End
#BeginThumbnail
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
*X1O_`(JAC1__V6,`
`


#End
