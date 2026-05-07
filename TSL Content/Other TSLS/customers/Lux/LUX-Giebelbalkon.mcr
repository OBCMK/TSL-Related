#Version 8
#BeginDescription
/// Version 1.18   09.04.09   th@hsbCAD.de
///    - Datenexport Zeitvorgabe Länge (Breite) Balkon über Erker ergänzt


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 18
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses TSL erzeugt Heizkörper und Bearbeitungen in der Wand
/// </summary>

/// <remark Lang=en>
/// Lux Haus  design copyright applies
/// </remark>

/// History
/// Version 1.18   09.04.09   th@hsbCAD.de
///    - Datenexport Zeitvorgabe Breite Balkon über Erker ergänzt
// Version 1.17   10.12.08   AL
///    - Sperrfläche bei Balkon über Erker und Text vergrößert
/// Version 1.16   05.12.08   th@hsbCAD.de
///    - zweifache Aufdopplung bei Wandtyp F
/// Version 1.15   05.12.08   th@hsbCAD.de
///    - Datenexport Zeitvorgabe für Balkon über Erker
/// Version 1.14   26.08.2008   th@hsbCAD.de
///    - Balkonhöhe 0 erzeugt nur Aufdopplungen
/// Version 1.13   29.11.2007   th@hsbCAD.de
///    - Randabstand seitliche Sägelinien auf 200mm erhöht (Balkons über Erker)
///    - zusätzliche Sperrfläche oberhalb des Balkons über Erker
/// Version 1.12   18.08.2006   th@hsbCAD.de
///    - Abhängigkeit LOP erweitert
///    - zusätzliche Schwellhölzer bei 'Balkon über Erker' werden nur
///      bei Terassentüren geteilt
/// Version 1.11   29.07.2005   AL
///    - dem oberen Untergurt bei Balkon über Erker wurde der Stabcode "U" zugeordnet --> Markierungen sind nun vorhanden
/// Version 1.10   13.04.2005   th@hsbCAD.de
///    - Vorbereitung für Untergurthöhe variabel bei Balkon über Erker / äußere Zonen ausschneiden
/// Version 1.9   11.04.2005   AL
///    - Text für Balkon frei auskragend geä.
/// Version 1.8   11.03.2005   th@hsb-systems.de
///    - Bemassung der Balkonhöhe ergänzt
/// Version 1.7   11.03.2005   th@hsb-systems.de
///    - Vorgabewert X-Abstand Sägelinie an Balkon 50mm
/// Version 1.6   11.03.2005   th@hsb-systems.de
///    - Vorgabewert 'Y-Offset Inthermo' abhängig vom Balkontyp
/// Version 1.5   10.03.2005   th@hsb-systems.de
///    - zusätzliche horizontale Hölzer bei 'Balkon über Erker'
///    - neue Option 'Offset X/Y Inthermo' definiert den Rückschnitt
///      der Inthermplatten leinks, rechts und oberhalb der Balkonöffnung
/// Version 1.4   06.03.2005   AL
///    - Material für Balkonuntergurt geä. --> S10-NH
///    - Bemassungspunkte für Balkonbemassung ergänzt
/// Version 1.3   03.03.2005   th@hsb-systems.de
///    - subsidarische Eigenschaften (Giebeltyp, Oberfläche) werden
///      aus der zugehörigen Giebeldefinition ausgelesen,
///    - Erzeugung der Sägelinie angepaßt
///      bei 'Balkon über Erker' werden die Sägelinien links und rechts
///     des Balkons erzeugt
///    - Plandarstellung Text geändert
/// Version 1.2   03.03.2005   th@hsb-systems.de
///    - bugFix Lage
/// Version 1.1   06.11.2004   th@hsb-systems.de
///    - erzeugt Sägelinien
/// Version 1.0   28.10.2004   th@hsb-systems.de


U(1,"mm");
	setExecutionLoops(2);
	double dParam0[] = {U(400),U(0),U(0),U(0),U(700),U(0)};// overhang
	double dParam1[] = {U(220),U(0),U(0),U(0),U(220),U(0)};//height
	double dParam2[] = {U(60),U(0),U(0),U(0),U(110),U(0)};


// props
	String sArTyp[] = {"1 - Kehlbalkendach", "3 - Pfettendach mit Kniestock", "6 - Pfettendach ohne Kniestock", "7 - Binderdach", "8 - Pfettendach", "0 - Giebelspitze"};

   String sArBalcony[] = {T("keiner"), T("frei auskragend"), T("Balkon über Erker")};
	PropString sBalcony(0,sArBalcony,T("Balcony"),1);

   String sArShape[] = {T("rechteckig"), T("dreieckig")};
	PropString sShape(1,sArShape,T("Shape"));

	String sArNY[] = {T("No"), T("Yes")};
	PropString sCutOnlySheet(2,sArNY,T("cut only outer zone"));

	String sArCoat[] = {T("Putz"), T("Holz waagerecht"), T("Holz senkrecht"), T("Holz diagonal"), T("Boden / Deckel"), T("Stulp")};
	//PropString sCoat(3,sArCoat,T("Coating"));

	PropDouble dBalcWidth(0,U(3000),T("Width of balcony"));
	PropDouble dBalcDepth(1,U(1200),T("Depth of balcony"));
	PropDouble dBalcHeight(2,U(200),T("Height of balcony"));
	
	PropDouble dInthermDeltaX(3,U(50),T("X-Offset") + " " + T("Inthermo"));
	PropDouble dInthermDeltaY(4,U(130),T("Y-Offset") + " " + T("Inthermo"));	

// bOnInsert
	if(_bOnInsert){
		_Element.append(getElement());
		_Pt0 = getPoint(T("select insertion point"));
		return;
	}	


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

	double dElD = el.dPosZOutlineFront() - el.dPosZOutlineBack();

// error display
	Display  dpErr(12);



// some ints
	int nBalcony = sArBalcony.find(sBalcony,0);
	int nShape;
	for (int i = 0; i < sArShape.length(); i++)
		if (sArShape[i] == sShape)
			nShape= i;	

	int bCutOnlySheet = TRUE;
	if (sArNY[0] == sCutOnlySheet)
			bCutOnlySheet = FALSE;	

	int nType, nCoat; //collect from attached giebeldefinition

// relocate pt0
	if (!_Map.hasInt("bOnVBInsert")){
		Point3d ptMid;
		_Pt0.setToAverage(el.plOutlineWall().vertexPoints(TRUE));
		if (nBalcony == 1)
			dInthermDeltaY.set(U(50));
		_Map.setInt("bOnVBInsert",FALSE);
	}
	_Pt0 = Line(p0, vx).closestPointTo(_Pt0);
	_Pt0 = el.plOutlineWall().closestPointTo(_Pt0);		
	
// horizontal Split locations, defined by LOP
	Point3d ptSplitLOP[0];

// call properties from attached tsl's
	TslInst tslList[] = el.tslInstAttached();
	for (int i = 0; i < tslList.length(); i++) {
		String sTSLName = tslList[i].scriptName();
		sTSLName.makeUpper();

		// draw additional information to header 
		if (sTSLName == "LUX-GIEBELDEFINITION"){
			for (int p = 0; p < sArTyp.length(); p++)
				if (sArTyp[p] == tslList[i].propString(0))
					nType = p;
			for (int p = 0; p < sArCoat.length(); p++)
				if (sArCoat[p] == tslList[i].propString(1))
					nCoat = p;
		}
		// retrieve split locations from LOP
		else if (sTSLName == "LOP"){
			tslList[i].setPtOrg(tslList[i].ptOrg());
			Map mapLOP;
			mapLOP = tslList[i].map();
			if (tslList[i].propString(0) == T("Terrassentür"))
			{
				if (mapLOP.hasPoint3d("ptOpL"))
					ptSplitLOP.append(mapLOP.getPoint3d("ptOpL"));
				if (mapLOP.hasPoint3d("ptOpR"))
					ptSplitLOP.append(mapLOP.getPoint3d("ptOpR"));
			}
		}
		ptSplitLOP= Line(_Pt0,vx).orderPoints(ptSplitLOP);	
	}
	
	// collect parameters of selected gable type
	double dAllParam[] = {dParam0[nType], dParam1[nType], dParam2[nType]};


// remove if set to no balcony
	if (nBalcony == 0){
		eraseInstance();
		return;
	}

// draw poly of balocony and collectsome pts ann vecs
	PLine pl(vy);
	Vector3d vzBalc[0];
	Point3d ptBalcInt[0];
	Plane  pnEl(p0, vz);

	ptBalcInt.append(_Pt0 - vx * 0.5 * dBalcWidth);//[0]
	ptBalcInt.append(_Pt0 + vx * 0.5 * dBalcWidth);//[1]

	if ( sShape == sArShape[0]){
		pl.addVertex(_Pt0 - vx * 0.5 * dBalcWidth - vz * dElD);
		pl.addVertex(_Pt0 + vx * 0.5 * dBalcWidth - vz * dElD);
		pl.addVertex(_Pt0 + vx * 0.5 * dBalcWidth + vz * dBalcDepth);
		pl.addVertex(_Pt0 - vx * 0.5 * dBalcWidth + vz * dBalcDepth);

		vzBalc.append(vz);
		ptBalcInt.append(_Pt0 - vx * 0.5 * dBalcWidth - vz * dElD);//[2]
		ptBalcInt.append(_Pt0 - vx * 0.5 * dBalcWidth - vz * (el.dPosZOutlineFront() + el.zone(0).dH()));//[3]
		vzBalc.append(vz);
		ptBalcInt.append(_Pt0 + vx * 0.5 * dBalcWidth - vz * dElD);//[4]
		ptBalcInt.append(_Pt0 + vx * 0.5 * dBalcWidth - vz * (el.dPosZOutlineFront() + el.zone(0).dH()));//[5]
		ptBalcInt.append(ptBalcInt[3]);//[6]
		ptBalcInt.append(ptBalcInt[5]);//[7]
	}
	else if ( sShape == sArShape[1]){
		Vector3d vzTmp;
		vzTmp= (_Pt0 + vz * dBalcWidth) -(_Pt0 - vx * 0.5 * dBalcWidth);
		vzTmp = vzTmp* (dElD + dBalcDepth) / dBalcDepth;

		// point on inner surface
		ptBalcInt.append(_Pt0 - vx * vx.dotProduct(vzTmp) - vz * dElD);//[2]
		pl.addVertex(ptBalcInt[2]);
		vzTmp.normalize();
		vzBalc.append(vzTmp);

		//point on inner side of zone 0
		vzTmp= (_Pt0 + vz * dBalcWidth) -(_Pt0 - vx * 0.5 * dBalcWidth);
		vzTmp = vzTmp* (el.dPosZOutlineFront() + dBalcDepth + el.zone(0).dH()) / dBalcDepth;
		ptBalcInt.append(_Pt0 - vx * vx.dotProduct(vzTmp) - vz * (el.dPosZOutlineFront() + el.zone(0).dH()));//[3]


		vzTmp = (_Pt0 - vx * 0.5 * dBalcWidth) - (_Pt0 + vz * dBalcWidth);
		vzTmp = vzTmp* (dElD + dBalcDepth) / dBalcDepth;

		// point on inner surface
		ptBalcInt.append(_Pt0 - vx * vx.dotProduct(vzTmp) - vz * dElD );//[4]
		pl.addVertex(ptBalcInt[4]);
		vzTmp.normalize();
		vzBalc.append(vzTmp);

		//point on inner side of zone 0
		vzTmp = (_Pt0 - vx * 0.5 * dBalcWidth) - (_Pt0 + vz * dBalcWidth);
		vzTmp = vzTmp* (el.dPosZOutlineFront() + dBalcDepth + el.zone(0).dH()) / dBalcDepth;
		ptBalcInt.append(_Pt0 - vx * vx.dotProduct(vzTmp) - vz * (el.dPosZOutlineFront() + el.zone(0).dH()));//[5]

		//point on inner side of zone 1 left
		vzTmp= (_Pt0 + vz * dBalcWidth) -(_Pt0 - vx * 0.5 * dBalcWidth);
		vzTmp = vzTmp* (dBalcDepth + el.zone(1).dH()) / dBalcDepth;
		ptBalcInt.append(_Pt0 - vx * vx.dotProduct(vzTmp) - vz * el.zone(1).dH());//[6]

		//point on inner side of zone 1 right
		vzTmp= (_Pt0 + vz * dBalcWidth) -(_Pt0 + vx * 0.5 * dBalcWidth);
		vzTmp = vzTmp* (dBalcDepth + el.zone(1).dH()) / dBalcDepth;
		ptBalcInt.append(_Pt0 - vx * vx.dotProduct(vzTmp) - vz * el.zone(1).dH());//[7]

		pl.addVertex(_Pt0 + vz * dBalcDepth);	
	}
	pl.close();
	_Map.setPLine("plBalcony",pl);

	for (int i = 0; i < ptBalcInt.length(); i++)
		ptBalcInt[i].vis(i);

		//ptBalcInt[6].vis(1);
		//ptBalcInt[7].vis(2);
// display
	Display dp(7), dpPlan(7), dpElement(93);
	dp.addHideDirection(vz);
	dpElement.addViewDirection(vz);		
	dp.draw(pl);
	
	if (_PtG.length() <= 0) 
		_PtG.append(_Pt0 + vz * dElD);
	dpPlan.addViewDirection(vy);
	dpPlan.draw(sBalcony, _PtG[0], -vx, vz, 0,1,_kDevice);


	if (_PtG.length() <= 1) 
			_PtG.append(_Pt0 + vz * 0.1 * dBalcDepth + vy * 0.5 * dBalcHeight);
	
// draw balcony extratext
	dpElement.textHeight(100); 


	if (nBalcony == 1)  // frei auskragend		
		dpElement.draw(T("Blech einb. oder Inthermorückspung!"), _PtG[1], vx, vy, 0,1);
	else if (nBalcony == 2)  // über Erker
		dpElement.draw(T("Folie einbauen"), _PtG[1], vx, vy, 0,1);

// add grip and draw dimline
	if (_PtG.length() <= 2) 
			_PtG.append(ptBalcInt[0] + vx * U(300));
	_PtG[2] = _PtG[2] - vz * vz.dotProduct(_Pt0 - _PtG[2]);	
	DimLine dl(_PtG[2], vy, -vx);
	Dim dim(dl,_PtG[2], _PtG[2]+ vy * dBalcHeight); 
	dpElement.draw(dim);


// collect beams and sheets
	Beam bm[0];
	bm = el.beam();

	Beam bmHor[0];
	bmHor = vy.filterBeamsPerpendicularSort(bm);

	Beam bmVer[0];
	bmVer = vx.filterBeamsPerpendicularSort(bm);

	Sheet sh1[0],sh_1[0],sh2[0],sh_2[0];
	sh1 = el.sheet(1);
	//sh2 = el.sheet(2);
	sh_1 = el.sheet(-1);
	//sh_2 = el.sheet(-2);
	
// find extreme element length
	Point3d ptOL[] = el.plOutlineWall().vertexPoints(TRUE);
	ptOL = Line(_Pt0,vx).orderPoints(ptOL);
	Point3d ptMid;
	ptMid.setToAverage(ptOL);

	Point3d ptExtr[0];
	if (ptExtr.length() < 0) {
		dpErr.draw(el.number() + ": " + scriptName() + T("out of range"),_Pt0,_XW,_YW,0,0,_kDeviceX);
		return;
	}
	ptExtr.append(ptOL[0]);
	ptExtr.append(ptOL[ptOL.length()-1]);
	ptExtr[0].vis(0);
	ptExtr[ptExtr.length()-1].vis(1);


// split bottom plate
	if (_bOnInsert || _bOnElementConstructed){
		Beam bmMid,bmStretchTo;
		if(bCutOnlySheet){
			;	
		}
		else{
			double dMiniStudW = U(100);
		// split the bottom plate
			Point3d ptSplit[2];
			ptSplit[0] = ptBalcInt[3];
			ptSplit[1] = ptBalcInt[5];
			ptSplit = Line(p0,vx).orderPoints(ptSplit);
				
			
			Beam bmSplit;
			double dMidW = bmHor[0].dD(vy);
			double dMidL = Vector3d(ptSplit[0] - ptSplit[1]).length() + dMiniStudW *2;
			if (dBalcHeight>dMidW)
			{
				bmSplit = bmHor[0].dbSplit(ptSplit[1], ptSplit[0]);
				bmSplit.assignToElementGroup(el,TRUE,0,'Z');
				_Beam.append(bmSplit);
						
			// create middle piece	
				bmMid.dbCreate(ptSplit[0] - vx * dMiniStudW , vx, vy, vz, dMidL , dMidW , bmHor[0].dD(vz), 1, 1, 1);
				bmMid.assignToElementGroup(el,TRUE,0,'Z');
				//bmMid.transformBy(-vz * abs(vz.dotProduct(ptSplit[0]-p0)));
				bmMid.setMaterial("S10_NH");
				bmMid.setBeamCode("U");
				bmMid.setColor(20);
				bmStretchTo = bmMid;
				_Beam.append(bmMid);
				bmMid.transformBy(vy * dBalcHeight);
				_Map.setEntity("bmBalconyBot",bmMid);
				
			// copy this beam if wall type F	
				if (el.code()=="F")
				{
					bmMid.transformBy(vy*bmMid.dD(vy));
					Beam bmCopy;
					bmCopy = bmMid.dbCopy()	;
					bmCopy .transformBy(-vy * bmCopy.dD(vy));
					_Beam.append(bmCopy);	
				}		
			}
		
		// create upper middle pieces for "über Erker"
			Beam bmMidUpper,bmMidUpperCopy;
			if(sBalcony == sArBalcony[2]){
				bmMidUpper.dbCreate(ptSplit[0] - vx * dMiniStudW , vx, vy, vz, dMidL , dMidW , bmHor[0].dD(vz), 1, 1, 1);
				bmMidUpper.assignToElementGroup(el,TRUE,0,'Z');
				bmMidUpper.setMaterial("S10_NH");
				bmMidUpper.setBeamCode("U");
				bmMidUpper.setColor(20);
				bmStretchTo = bmMidUpper;
				_Beam.append(bmMidUpper);
				bmMidUpper.transformBy(vy * (dBalcHeight + dMidW));
			// copy this beam if wall type F	
				if (el.code()=="F")
				{
					bmMidUpper.transformBy(vy*bmMidUpper.dD(vy));
					Beam bmCopy;
					bmCopy= bmMidUpper.dbCopy()	;
					bmCopy.transformBy(-vy * bmCopy.dD(vy));
					_Beam.append(bmCopy);
					bmMidUpperCopy = bmCopy;	
				}						
			}
		
		// create mini studs
			if (dBalcHeight>dMidW)		
			{
				Beam bmMini;
				bmMini.dbCreate(ptSplit[0], vy, vx, vz, U(10), dMiniStudW, bmHor[0].dD(vz), 1, -1, 1);
				bmMini.assignToElementGroup(el,TRUE,0,'Z');
				bmMini.stretchDynamicTo(bmMid);
				bmMini.stretchDynamicTo(bmHor[0]);
				//bmMini.transformBy(-vz * abs(vz.dotProduct(ptSplit[0]-p0)));
				bmMini.setMaterial("S10_NH");
				bmMini.setColor(20);
				_Beam.append(bmMini);			
	
				bmMini.dbCreate(ptSplit[1], vy, vx, vz, U(10), U(100), bmHor[0].dD(vz), 1, 1, 1);
				bmMini.assignToElementGroup(el,TRUE,0,'Z');
				bmMini.stretchDynamicTo(bmMid);
				bmMini.stretchDynamicTo(bmSplit);
				//bmMini.transformBy(-vz * abs(vz.dotProduct(ptSplit[0]-p0)));
				bmMini.setMaterial("S10_NH");
				bmMini.setColor(20);
				_Beam.append(bmMini);	
			}

		// stretch second approach
			Body bdStretchTo= bmStretchTo.envelopeBody();
			for (int i = 0; i< bmVer.length();i++)
				if (bdStretchTo.hasIntersection(bmVer[i].envelopeBody()))
					bmVer[i].stretchDynamicTo(bmStretchTo);

		// split mid upper on "über Erker"
			if(sBalcony == sArBalcony[2]){
				Beam bmMidUpperSplit;
				for (int i = 0; i <ptSplitLOP.length()-1 ;i++)
				{
					bmMidUpper= bmMidUpper.dbSplit(ptSplitLOP[i+1],ptSplitLOP[i]);
					if (bmMidUpperCopy.bIsValid())
						bmMidUpperCopy= bmMidUpperCopy.dbSplit(ptSplitLOP[i+1],ptSplitLOP[i]);	
					i++;
				}
			}


		//send sawlines for type Putz
			if (nCoat == 0) {	
			// declare tsl props
				if (_bOnDebug)
					reportNotice("\nsending sawline now...");
				String sScriptName= "LUX-Sägelinie"; // name of the script
				Vector3d vecUcsX = vx;
				Vector3d vecUcsY = vy;
				Vector3d vecUcsZ = vz;
				Beam lstBeams[0];
				Element lstElements[0];
				Point3d lstPoints[0];
	
				int lstPropInt[0];
				double lstPropDouble[0];
				String lstPropString[0];

			lstElements.append(el);

				double dSawOffsetX = U(40);	
				double dSawOffsetY = U(40);
				if (sBalcony == sArBalcony[2])// sawline offset for 'über Erker'
					dSawOffsetX = U(350);
							
				lstPropInt.append(1);// Zone 1
			// not no balcony
				if (sBalcony != sArBalcony[0]){
					lstPoints.append(ptExtr[0] + vx * dAllParam[0] + vy * dSawOffsetY );
					lstPoints.append(ptBalcInt[6] - vx * dSawOffsetX  + vy * dSawOffsetY );
					if (sBalcony == sArBalcony[1]){// only for frei auskragend
						lstPoints.append(ptBalcInt[6] - vx * dSawOffsetX  + vy * (dSawOffsetY + dBalcHeight));
						lstPoints.append(ptBalcInt[7] + vx * dSawOffsetX  + vy * (dSawOffsetY + dBalcHeight));
						lstPoints.append(ptBalcInt[7] + vx * dSawOffsetX  + vy * (dSawOffsetY));
						lstPoints.append(ptExtr[1] - vx * dAllParam[0] + vy * dSawOffsetY );
					}
					for (int i = 0; i < lstPoints.length(); i++)
						lstPoints[i] = lstPoints[i] - vz.dotProduct(lstPoints[i] - p0) * vz;
				}
				TslInst tsl;
				tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstElements,lstPoints,
					lstPropInt, lstPropDouble,lstPropString ); // create new instance

				if (sBalcony == sArBalcony[2]){// second sawline for 'über Erker'
						lstPoints.setLength(0);
						lstPoints.append(ptBalcInt[7] + vx * dSawOffsetX  + vy * (dSawOffsetY));
						lstPoints.append(ptExtr[1] - vx * dAllParam[0] + vy * dSawOffsetY );
						tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstElements,lstPoints,
							lstPropInt, lstPropDouble,lstPropString ); // create new instance	
				}

				if (_bOnDebug)
					reportNotice("send");
			}//end if sCoat
		}// end if !CutSheet
	}// end boninsert

// create NoNail on balcony over erker
	if (sBalcony == sArBalcony[2])// nonail for 'über Erker'
	{
		PLine plNN(vz);
		plNN.addVertex(ptBalcInt[6] - vx*U(100));
		plNN.addVertex(ptBalcInt[7] + vx*U(100));
		plNN.addVertex(ptBalcInt[7] + vx*U(100) + vy*U(300));
		plNN.addVertex(ptBalcInt[6] - vx*U(100) + vy*U(300));
		plNN.close();
		plNN.transformBy(vy*dBalcHeight);
		//plNN.vis(6);	
		ElemNoNail elNN(1,plNN);
		el.addTool(elNN);
	}


// create a body to subtract balcony shape from sheets
	Body bdShape;
	SolidSubtract sosu;
	if (dBalcHeight>0)
	{
		bdShape = Body(pl, vy * dBalcHeight, 1);
		bdShape.transformBy(-vz * U(.1));
		sosu = SolidSubtract(bdShape, _kSubtract);

		PlaneProfile ppPl(pl);
		ppPl.shrink(-dInthermDeltaX);
		PLine pl2[] = ppPl.allRings();	
		Body bdShape2(pl2[0], vy * (dBalcHeight + dInthermDeltaY), 1);
		SolidSubtract  sosu2(bdShape2, _kSubtract);	
	
		if (nCoat == 0)
			for (int i = 0; i < sh1.length(); i++)
				sh1[i].addTool(sosu2);
		else{
			for (int i = 0; i < sh1.length(); i++)
				sh1[i].addTool(sosu);
			dInthermDeltaX.setReadOnly(TRUE);
			dInthermDeltaY.setReadOnly(TRUE);		
		}
	}

	if(!bCutOnlySheet)
		for (int i = 0; i < sh_1.length(); i++)
			sh_1[i].addTool(sosu);
	
	/* future options more zones		
	for (int i = 0; i < sh2.length(); i++)
		sh2[i].addTool(sosu);			
	for (int i = 0; i < sh_2.length(); i++)
		sh_2[i].addTool(sosu);	
	*/			


// assigning
	assignToElementGroup(el,TRUE,0,'E');


//Datenexport Zeitvorgabe
	if (nBalcony==2) 
	{
		//assignToElementGroup(el,TRUE,0,'E');
		Map mapItem;
		mapItem.setInt("Quantity",1);
		mapItem.setDouble("Length",dBalcWidth);		
		
		ElemItem item(0,"BalconyOverBay",_Pt0,el.vecX(),mapItem);
		item.setShow(_kNo);
		el.addTool(item);
		exportWithElementDxa(el);
	}
/*
// on debug
	if (_bOnDebug){
		//Display dpDebug(-1);
		Display dpDebug(32);
		//dpDebug.draw(scriptName(), _Pt0, _XW, _YW,1,1,_kDeviceX);
		for (int i = 0; i < bm.length(); i++)
			dpDebug.draw(bm[i].realBody());

		Sheet shDebug[0];
		shDebug = el.sheet(1);
		dpDebug.color(40);
		for (int i = 0; i < shDebug.length(); i++)
			dpDebug.draw(shDebug[i].realBody());
	}
*/

// add TSL-Filter dimensioning
	_Map.setPoint3d("pLayoutDimL", ptBalcInt[0]);
	_Map.setPoint3d("pLayoutDimR", ptBalcInt[1]);
	_Map.setPoint3d("pLayoutDimO", ptBalcInt[2]);
	_Map.setPoint3d("pLayoutDimU", ptBalcInt[3] + vy * dBalcHeight);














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
M!0`4`%`!0`4`(2!U(%`##-&.K"E=#LQ5E1NC"BZ"S'TQ!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0!'+*(QZGL*3=AI7*;,6)).2:@L3%(!,4P'*SK]UB*+@
M2+<R#K@T[L5B1;I3]Y2/I3YA6)%FC;HP_&G="LQ_7I3$+0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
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
K%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`#_V04`
`
















#End
