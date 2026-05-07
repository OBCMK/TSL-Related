#Version 8
#BeginDescription
/// Version 1.4 th@hsbCAD.de   04.02.2010
/// Gewichtsauswertung nun auch mit Dämmung
/// Skalierung auf 2 gesetzt


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 4
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses TSL definiert die Verlegerichtung von Deckenelementen und zeigt diese im Layout an.
/// </summary>

/// <insert Lang=de>
/// Es werden zwei Einfügemethoden zur Verfügung gestellt
/// 1. Modellbereich: Wählen Sie ein oder mehere Dachelemente und definieren über zwei Punkte die Verlegerichtung
/// 2. Papierbereich: Bestätigen Sie die Auswahl der Elemente mit einer Leereingabe und wählen Sie ein hsbAnsichtsfenster und
///    den Einfügepunkt
/// Beide Darstellungen können in Ihrer Lage und Skalierung unabhängig definiert werden. Die Ausrichtung wird durch das TSL im Modellbereich
/// definiert.
/// </insert>


/// <remark Lang=en>
/// Lux Haus  design copyright applies
/// </remark>

/// History
/// Version 1.3 th@hsbCAD.de   04.02.2010
/// Gewichtsauswertung nun auch mit Dämmung
/// Version 1.2 th@hsbCAD.de   22.01.2010
/// Vorbereitung Gewichtsdefinition: Das Gewicht der Balken,Platten und potentieller TSL's wird ausgewertet
/// Version 1.1 th@hsbCAD.de   13.11.2009
/// Dokumentation und Fehlerbehandlung
/// 12.11.2009 initial


// basics and prop
	U(1,"mm");
	double dEps = U(0.01);
	
	PropDouble dScale(0,2,T("|Scalefactor|") );		
	PropInt nColor(0,242,T("|Color|") );		
	PropString sDimStyle(0, _DimStyles, T("|Dimstyle|"));	
	
// on insert
	if (_bOnInsert)
	{
		
		if (insertCycleCount()>1) { eraseInstance(); return; }
		showDialog();
		
		// selection for modelspace
		PrEntity ssE(T("|Select floor elements|") + " " + T("|<Enter> to select a viewport|"), ElementRoof());
		Element el[0];
		if (ssE.go())
			_Element = ssE.elementSet(); 
		
		// selection for paperspace
		if (_Element.length()<1)
		{
			Viewport vp = getViewport(T("|Select a viewport|")); // select viewport
  			_Viewport.append(vp);		
		}	
		
	
		_Pt0 = getPoint();
		
		// get direction for modelspace insert
		if (_Element.length()>0)
		{
			PrPoint ssP(TN("|Specify Direction|"),_Pt0); 
			if (ssP.go()==_kOk) // do the actual query
				_PtG.append(ssP.value()); // retrieve the selected point
		}
		if ((_Element.length()<0 || _PtG.length()<0) && _Viewport.length()<1)
			eraseInstance();
		return;
	}// end on insert_______________________________________________________________________________________________

// assignment and mode
	int nMode;
	Element el;
	if (_Element.length()>0)
	{
		el = _Element[0];
		assignToElementFloorGroup(el,TRUE,0,'I');
		nMode=1;
	}

// standards
	Vector3d vx,vy,vz;
	CoordSys ms2ps, ps2ms;
	double myScale=dScale;

// Display and draw
	Display dp(nColor);	
	int bDrawArrow;	
	
// model mode
	if (nMode==1)
	{		
		vx = _PtG[0]-_Pt0;
		vx.normalize();
		
		// make sure the user has picked a valid point/direction
		if (vx.isParallelTo(_ZW))
		{
			vx = -_XW;
			_PtG[0] = _Pt0+vx*U(300);
		}
		vy = vx.crossProduct(-_ZW);
		vz = _ZW;

	// publish direction
		_Map.setVector3d("vx",vx);	
		bDrawArrow=true;
	}
	else
	{
	// do something for the last appended viewport only
		if (_Viewport.length()==0) return; // _Viewport array has some elements
		Viewport vp = _Viewport[_Viewport.length()-1]; // take last element of array
		_Viewport[0] = vp; // make sure the connection to the first one is lost
	
	// check if the viewport has hsb data
		if (!vp.element().bIsValid()) return;
	
		ms2ps = vp.coordSys();
		ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps
		el = vp.element();	
		setDependencyOnEntity(el);	
		
		// collect my clone from the floorgroup
		Group grEl = el.elementGroup();
		String floor = grEl.namePart(0) + "//" + grEl.namePart(1);
		Group grFloor =Group(grEl.namePart(0)+"\\"+grEl.namePart(1));
		TslInst tsls[0];
		Entity ents[] = grFloor.collectEntities(false,TslInst(),_kModelSpace);
		
		for (int t=0;t<ents.length();t++)
		{
			TslInst tsl =( TslInst)ents[t];
			if (tsl.bIsValid() && tsl.scriptName()==scriptName())
			{
				bDrawArrow=true;
				vx = tsl.map().getVector3d("vx");	
				break;
			}	
		}
		vx.transformBy(ms2ps);
		vx.normalize();
		if (vx.isParallelTo(_ZW)) vx = -_XW;
		vy = vx.crossProduct(-_ZW);
		vz = _ZW;	
		vx.vis(_Pt0,1);	
		
		myScale = dScale/ps2ms.scale();
	}

// the arrow
	double dL= U(1000)*myScale , dL2 = U(400)*myScale , dW = U(150)*myScale , dW2 = U(20)*myScale ;
	PLine pl(vz);
	Point3d pt = _Pt0+vx*dL;
	
	pl.addVertex(pt);
	pl.addVertex(pt-vx*dL2+vy*dW);	
	pl.addVertex(pt-vx*(dL2-dW*.5)+vy*dW2);
	pl.addVertex(pt-vx*dL+vy*dW2);
	pl.addVertex(pt-vx*dL-vy*dW2);
	pl.addVertex(pt-vx*(dL2-dW*.5)-vy*dW2);
	pl.addVertex(pt-vx*dL2-vy*dW);	
	pl.close();		
	
// Display and draw
	int nFlip=1;
	if (vx.dotProduct(_XW)<=0) nFlip*=-1;
	int xFlag = nFlip;
	if(bDrawArrow)
		dp.draw(PlaneProfile(pl),_kDrawFilled);
	else
	{
		myScale*=5;	
		xFlag=0;	
	}
	dp.dimStyle(sDimStyle);
	dp.textHeight(U(40)*myScale);

	dp.draw("Verlege-Richtung", _Pt0+vx*.1*dL+vy*2*dW2, vx*nFlip, vy*nFlip,xFlag,nFlip);	
	if(!bDrawArrow)
		dp.draw("nicht definiert !", _Pt0+vx*.1*dL+vy*2*dW2, vx*nFlip, vy*nFlip,xFlag,-nFlip*3);	


// stop here when in model mode
	if (nMode==1)
		return;



// collect all openings for timeManagement and weight calculation
	//OpeningRoof op[] = el.opening();


// add triggers		
	String sTrigger[] ={T("|reread weight definition|"), T("|Show detailed report|")};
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



// read stammdat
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
	}
		
	// Map	
	Map mapDB;
	mapDB.readFromXmlFile(sParPath + "\\Stammdat.xml");
	if (mapDB.length()>0)
		_Map.setMap("DB",mapDB);
		
// weight definition

// show details
	int bShowDetails;
	if (_bOnRecalc && _kExecuteKey==sTrigger[1]) 
	{
		bShowDetails=true;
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


	double dWindowWeight;


	PLine plElement;
	plElement = el.plEnvelope();
	double dAreaOpening;
	double dAreaGlas;
	double dAreaWindowFrame;
	String sPropTsl;
	
	

	
	
/*	for(int i = 0; i < op.length(); i++){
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
*/
// combine frame, isolation and window weight
	double dAreaElement = plElement.area() - dAreaOpening;
	double dVolumeElement = dAreaElement * el.zone(0).dH();
	String m;
	int f;

/*	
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
*/	
	
/*	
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
*/	

// time management export data   ----    time management export data   ----    time management export data      ----    time management export data      


/*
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
		// read stammdaten
		String sCurPath = dwgFullName();
		String sDwgName = dwgName();
		sCurPath = sCurPath.left(sCurPath.length() - sDwgName.length()-5);
		String sPath;
		
		// only if parent folder possible
		if (sCurPath.length() > 6)
		{
		// find parent
			int n;
			for (int i = 0; i < sCurPath.length(); i++)
			{
				n = sCurPath.find("\\",i);
				if (n == -1)	break;
				sPath = sCurPath.left(n);
			}
		}	
		// Map
		Map map;		
		map.readFromXmlFile(sPath + "\\Stammdat.xml");
	

	
		// build a pp of all beams
		PlaneProfile ppFrame(cs);
		for (int b=0;b<arBeam.length();b++)
		{
			PlaneProfile ppBm=arBeam[b].envelopeBody().shadowProfile(Plane(el.ptOrg(),el.vecZ()));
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
		String sInsulationMaterial = map.getString("AWDaemm");
		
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
*/


// weight: collect frame and frame tsl's
	TslInst tslFrame[0];
	Beam bm[] = el.beam();
	for (int i=0;i<bm.length();i++)
	{
		// get the connected eTools
		Entity entTools[] = bm[i].eToolsConnected();
		for (int t=0;t<entTools.length();t++)
		{
			TslInst tsl = (TslInst)entTools[t];
			if (tsl.bIsValid() && tslFrame.find(tsl)<0 && tsl.map().hasMap("TSLBOM"))
				tslFrame.append(tsl);	
		}
		
		int nZoneIndex = bm[i].myZoneIndex();
		int nArrayIndex = 6;
		if (nZoneIndex <0) 
			nArrayIndex= nZoneIndex+5;
		else if (nZoneIndex >0) 
			nArrayIndex= nZoneIndex+6;	
		m=bm[i].material().makeUpper();	
		f= sArMat.find(m);
		if (f<0 && sArUnknownMaterial.find(m)<0)	sArUnknownMaterial.append(m);	
		if(f > -1)
			dZoneWeight[nArrayIndex]+= bm[i].realBody().volume() / pow(U(1000),3) * dArDens[f];
			
		if (bShowDetails && f>-1) reportMessage("\n   Pos " + bm[i].posnum() +" "  +(bm[i].realBody().volume() / pow(U(1000),3)) +"m³   " + (bm[i].realBody().volume() / pow(U(1000),3) * dArDens[f]) + " kg " + sArMat[f]+ ", total zone " + dZoneWeight[nArrayIndex]+" kg");
	
	}

// weight: collect sheets
	Sheet sh[] = el.sheet();
	Sheet sh1[0];
	//if (bShowDetails) reportMessage("\n   Calculation of Sheet weight");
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
		
		// collect all zone 1 sheets
		if (nZoneIndex==1)
			sh1.append(sh[i]);		
	}

// weight: collect tsl data
	TslInst tslEl[0];
	//tslEl= el.tslInstAttached();
	for(int g = 0; g < tslFrame.length(); g++)	
		if(tslEl.find(tslFrame[g])<0)
			tslEl.append(tslFrame);
			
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
		
		//if (bShowDetails) 
		reportMessage("\n " +tslEl[g].scriptName()+ " " + +dTslWeight + " kg");
	}
	
// INSULATION
	// to calculate the insulation the program calculates the contact face between zone 1 and the frame. all resulting opening rings bigger
	// than 50cm² are considered to be an openings
	double dMinOpening = U(500);
	
	Body bdZone1;
	for (int i=0;i<sh1.length();i++)
		bdZone1.addPart(sh1[i].realBody());
	PlaneProfile ppZone1 = bdZone1.extractContactFaceInPlane(Plane(el.ptOrg(),-vz),U(10));		
	//ppZone1.vis(3);
	
	Body bdFrame;
	for (int i=0;i<bm.length();i++)
		bdFrame.addPart(bm[i].realBody());
	//bdFrame.vis(1);
	PlaneProfile ppFrame = bdFrame.extractContactFaceInPlane(Plane(el.ptOrg(),vz),U(220));
	//ppFrame .vis(32);
	
	PlaneProfile ppInsulation(el.plEnvelope());
	ppInsulation .subtractProfile(ppFrame );
	// eliminate minimal edge offsets
	ppInsulation.shrink(U(10));
	ppInsulation.shrink(-U(10));

	
	PlaneProfile ppOpening = ppInsulation;
	ppOpening .subtractProfile(ppZone1);
	//ppOpening .vis(5);
	

	PLine plRings[] = ppOpening.allRings();
	int bIsOp[] = ppOpening.ringIsOpening();
	for (int r=0;r<plRings.length();r++)
	{
		//PlaneProfile(plRings[r]).extentInDir(vx).vis(5);
		if(!bIsOp[r] && plRings[r].area()>pow(dMinOpening,2))
		{
			
			ppInsulation.joinRing(plRings[r],_kSubtract);
		}
	}

	/*	
	// subtract also openings from sheets if no contact to beam
	plRings = ppZone1 .allRings();
	bIsOp = ppZone1 .ringIsOpening();	
	for (int r=0;r<plRings.length();r++)
	{
		if(bIsOp[r])
		{
			PlaneProfile pp(plRings[r]);
			double a = pp.area();
			pp.subtractProfile(ppFrame);
			if (!pp.area()<a)
			{
				//pp.vis(3);
				ppInsulation.joinRing(plRings[r],_kSubtract);
			}
			
			//
		}
	}	
	*/	
	double dInsulationVolume = ppInsulation.area()*_Map.getMap("DB").getDouble("MINERALWOLLE")/ pow(U(1000),3);
	double dInsulationWeight;
	f	= sArMat.find("GLASWOLLE");
	if (f<0 && sArUnknownMaterial.find(m)<0)	sArUnknownMaterial.append(m);
	if(f > -1)
		dInsulationWeight=dInsulationVolume * dArDens[f];
	dZoneWeight[6] += dInsulationWeight;	
	
	if (bShowDetails) reportMessage("\n\n Insulation: " +dInsulationVolume + "m³ = "+ dInsulationWeight +"kg");	
	ppInsulation .vis(6);	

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
	//reportNotice("\ntotal weight of element " + el.number() + " = " + dTotalWeight);

#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0$`:P!K``#_VP!#``@&!@<&!0@'!P<)"0@*#!0-#`L+
M#!D2$P\4'1H?'AT:'!P@)"XG("(L(QP<*#<I+#`Q-#0T'R<Y/3@R/"XS-#+_
MVP!#`0D)"0P+#!@-#1@R(1PA,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R
M,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C+_P``1"`)D`Q@#`2(``A$!`Q$!_\0`
M'P```04!`0$!`0$```````````$"`P0%!@<("0H+_\0`M1```@$#`P($`P4%
M!`0```%]`0(#``01!1(A,4$&$U%A!R)Q%#*!D:$((T*QP152T?`D,V)R@@D*
M%A<8&1HE)B<H*2HT-38W.#DZ0T1%1D=(24I35%565UA96F-D969G:&EJ<W1U
M=G=X>7J#A(6&AXB)BI*3E)66EYB9FJ*CI*6FIZBIJK*SM+6VM[BYNL+#Q,7&
MQ\C)RM+3U-76U]C9VN'BX^3EYN?HZ>KQ\O/T]?;W^/GZ_\0`'P$``P$!`0$!
M`0$!`0````````$"`P0%!@<("0H+_\0`M1$``@$"!`0#!`<%!`0``0)W``$"
M`Q$$!2$Q!A)!40=A<1,B,H$(%$*1H;'!"2,S4O`58G+1"A8D-.$E\1<8&1HF
M)R@I*C4V-S@Y.D-$149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@H.$
MA8:'B(F*DI.4E9:7F)F:HJ.DI::GJ*FJLK.TM;:WN+FZPL/$Q<;'R,G*TM/4
MU=;7V-G:XN/DY>;GZ.GJ\O/T]?;W^/GZ_]H`#`,!``(1`Q$`/P#W^BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`***K->P)>):%OWS@L%`[4`6:***`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`(YI5@A>5SA$4L3["O.;;6#'XH74)G<0EFWC.<*>GX=/RKO-7N
M;>UTN=[D_NRA7&>3D=!7EH08^M>3F-=TIP:>W0]?+:"JPFFMSU\$%01T-+67
MH%]]OTB*0C#CY6&>XK4KU(R4HJ2V9Y4HN,G%[H****HD****`"BBB@`HHHH`
M****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`H
MHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****
M`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBHKB>.V@>
M:5@J(,DFDVDKL:3;LCC_`!MJ!:2+3UVE1AV.>0>>*Y<<#!J:\N3>ZC/<G/SL
M2,G.!Z5%7R>,KNK4;/KL%05&DD;'AK5;FRU!+.-!)%<2`LN.1VR/\]J]$KS?
MPY;B;6%99-DL:%X^<;CZ?D37H5K*9[9)"NTL,D5[F62E*A=L\+-(QC7LD344
M45Z)YH4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%
M%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%<OXTO6@T^.V3_EL22?8=JZBO,/$%W)>:S/N.=DA50#P`.*X<
MPJ\E+E[G?EU+GJ\W8SXQA![T^DI:^6D[NY]5%65A\$\EM.DT+E9$.017>^'=
M2^WP,-RCR^-G<5Y_5_1)98-7@:%BNXX?'=>]>AEV)E2JJ'21Y^98:-6DY]8G
MIM%(I!4$'(Q2U].?+!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`
M%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4
M444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!11
M10`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%
M`!1110`4444`%%%%`!1110!0U?44TRP>9C\Q&U!ZM7F&XR2R2,22S$DGUKIO
M&]RWVN"WZ*J;ACU)_P#K5S*C"@5\YF==SJ./1:'TN5T%"FI]7K_D.HHHKRCU
M@J6U*I>0,S;%612Q]!GFHJ*J,G&2DNA,HJ47%]3T^PG>0R1LR.(B%#*,9X]*
MNUR'A34VDE-JP#28Y..=HP!77U]C1JQK04X]3XNO1E1J.$N@4445J9!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%9FO:@--T
MF6;^,_*GU-3*2BG)[%1BYR45N<#K,S7&N732'<5D*CV`.*J4K,9':1CEG)8G
MWI*^.K3YYMGVE&')!1"BBBLC4****`+.G7!M+^*4,RG(4E3C@_TKU"(LT*%P
M`Q'.*\E(R,5WWA75#J&GM%(<SP'#9[@]#_GTKW<HKJSI/Y'@YQ0=U57HS?HH
MHKVSP@HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"N*\;S2-<6UL'7RL%BH/.??_`#ZUU&JWZZ=I\MP<;@,*#W/:O-;J]FU"Y>YG
M;<S'@=@/05Y>98B,*?LUNSU,LPTIU%4Z(A[4M%%?-GTX4444`%%%%`!6YX0O
M1:ZQ)#)(JQSI@9[L.G]:PZ8Y*E6'4&NC"U72JJ2.;%4E5I.+/7Z*RM`U+^T]
M,61@1(GR/GN0!S6K7UM.:J14X[,^0J4Y4YN$MT%%%%60%%%%`!1110`4444`
M%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4
M444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!11
M10`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%
M`!1110`4444`%%%%`!1110`4444`%%%%`&!XNN8X=#DC8_/*0%_//]*X!,;1
MCI70>+[YY]46S(PD'/U)`K`KYG,ZJG6LNA]1E=)PHW?46BBBO-/3"BBB@`HH
MHH`*:RAA[BG44TVG=":35F=+X(N<7=Q`1]^,-G/3!_\`K_I7;UY;HEP;/6;>
M7*@>8`2>``>#_.O4>HKZ7+*BE2<>WZZGR^:4W&JIOJORT%HHHKTCS0HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHKF?%.MS:>!:V_P`KNF6;
MN![?K65:M&C#GD:T*,JT^2)R^NRBYUVZE5L@/MX]ABJ--7.,DY)Y)IU?(UZG
MM*CD?84*?LZ:CV"BBBLC8****`"BBB@`HHHH`C?`=3WKU'1K@7.CVL@<N?+`
M8G^\.#^M>8%01S75>!KD[[JW>0\@,B?3.3_*O6RNKRU>7OH>1FM'FI<W;7]#
MM****^B/FPHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@!"0!DD`
M>]>:>([YK_5I2"-BGRUQSP*ZOQA(\>D)L8KNE`.#U&#7`$YD`].:\3,\0W+V
M26BU/=RO#I0]J]WH.4;5`]*=117A-W/=2MH%%%%`PHHHH`****`"BBB@`JSI
M,CVVM6<D3;2954_0G!_2JU,?[N<XQR#6M&;A-,RK04X-'K]%5;&Y$]M'N9/-
M"C>JG.*M5]F?$A1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%
M`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`
M%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4
M444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%)VH`Y
MWQG_`,@B+_KL/Y&N"C'4D]ZV_$FL2W]T\"G$$;E4`/!]ZQE4*N!7RV/K1J57
M*/I]Q]5E]&5.DHR]?O'4445P'HA1110`4444`%%%%`!1110`4E+10([GPQ>_
M:HF9X@KYV97@'`';MUKHZ\Y\/W9M;N10^QI``#]#T_SZ5Z)&<QJ<YXZU]9@:
MWM:";=WU/D<?1]C7:2LN@ZBBBNPXPHHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`*J:E.;;3+F8,%98R5)]<<5;KD_&UU)%;VT"N0DI8LOKC&*PQ-3V=*4D;X6
MG[2M&+.+#>8Y.>`:DID:E5YQ]!3Z^1J6O9'V%-/EN]PHHHJ#0****`"BBB@`
MHHHH`****`"BBB@!T,AAFCE`!*,&`/?!S7I&D3":`LDF8R`57.2`17FM=AX?
MU026P"A5D@14=,\.O0$>_:O8RBLHS=-]3QLXHN4%42VW.LHIJ-N4'&,]J=7T
M!\Z%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%
M%%%`!1110`4444`%%%%`!1110`4444`%%%%`"$@`D]!7FNO:H=3U1RO^IC^5
M!G]?QKN->NHK71[CS&VF1"B8ZDD5YHJX'3FO&S:LXQ5-=3VLHHJ4G4?0=111
M7@'T(45:M]-N[F/?%"2G9B0H/TSUJYI>@W=[/^]MY(X1GYFXW$=A[>]=%+"U
MJC7+'<YZN*HTD^:2T,R*&2=PD2%F]!6Q%X8NG0NV=H)SL'7Z9KK;+0[2S@2-
M5SM.XY[GWK2908RN<`C&1QBO;P^54X:U-7^!X6(S:I/2E[J_$\C"&-G4[@0Q
M!#=13JN:L$75;@1$%`W!`ZU3KP:\>6K)=F>_AY<U*,NZ&2?<-=#=^$[J*$3V
M<RW,1&['0X]NQKGW^X?I7J&CJRZ-9*ZE6$*`@]N*]#+J%.O&49H\[,L14H2C
M*#/,71XI&CD1D=>JL,$45W_B#P^NKQB2+8MPO`8\9'IFN67PKJJ1/(Z1HJ?W
MWY^O&:BOEU2$^6FKHTP^94YPYJC29DT5-<6DMMRX&TL5#`\''_ZZAKSYPE!\
MLE9GHPG&:YHNZ"GPR3)(!;LPD;Y0%ZGGI[TRI;6;[/=PS[=WENKX]<'-$':2
M=["FKQ:M<].LIC+;@-C>ORL/>K-9<%S!)=)-;2AHYQ\Y'(SV^AK4K[5--71\
M1)-.S"BBBF(****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHJGJ5VEG8RR,Q4[3C'6ANP)7.
M6\87B27"VRODQX)`'0\US%/GG>XF::3&]NN*CYW*JJ69C@`#DU\EBJSQ%9R7
MR/K\)16'H*+^8M:.B:;+?W\1$1,*_.2R_*V.WOS_`%K8TGPLL\,4E[$<,"64
MN00<],#%=;;6T=I`L,0`1?NCT%>CA,K::G6^[_,\[&9JK.%'[_\`(BAM<D23
M@,XZ+V7Z5:``&`,4M%>X>"%(?NGCM2T4`>57V?[0N<G_`):M_.H*OZS"D.J3
M%&Y=BS)_=.>G^?6J%?&XB/+5DO,^TPLE*C%KLA8Y1#-'(5W!&#$>H!KT_2YX
M+G3H9;<DQ,ORYZCVKS&*(3S1PYQYCA,_4XKT_3;06.G0VP_@7%>QD_-:78\?
M.>6\>Y;H]NU%%>T>&9^H:1:ZC`\<B!2Q^^HY'TK@M5T2ZTF5_D:2VS\L@&<#
MW]*]-I&4,I5@"#U!KEQ.$IUU:6_<ZL-BZF'=X[=CR,$8R.E+7;:IX8MG3S($
M*$=D```Y[=^:Y&]LWL759'1PPX9,X^G(KY[$X"K0U>J[GT>%Q]*OHM'V+V@W
M:6]Q)&[B/>`48G'S`]/U->APR++$K(X8'N#7DISCC\*](T!E;38VR3(ZAY,G
MC)&>!VKT\IKN4'2?0\O.*"C-55U-6BBBO8/&"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
MYGQ1>1;#:`;IBH"JN<G)]JZ:L&'P^_\`:$UW//N,AX4#H,YQ65:$IP<8]36A
M.,)J<NADVWAJ'*`EYY%4F0`[4SV`/6NBTO2+;3X@4B7S<<MM&:NP0);Q[$!Q
M[U+4TL-2I?!&Q5;$U:WQR"BBBMS`****`"BBB@#S;7X5CU61T;*RY?KG')']
M*S*O:XRMKMWC`PV,#H*HU\AB[>WG;N?8X._U>%^Q8TXHNHVY==P#C`]^Q_.O
M4(%V0HNXM@=3WKRJW57N8D895G4$`]LUZK`P>!".F.XQ7KY.W[.2\SQ\Y2]I
M%^1)1117L'C!1110`5FZMH]OJMHT4@"OU1P/NFM*BIE%27*]BHR<6I+<\ZF\
M,:A:L!*\&#G!#'M^%;7AQ7T^^>QN2&=D#Q,C94KWQ^-=45!Z@&L>XT1S,EQ;
MW+)+$VZ-2!M'J/H:Y*>"IT9\]/<ZZF.J5H>SJ;&S13(]_E+Y@7?CYMO3-/KM
M.(****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`***0G`S0!YQXDM
M/LNN3,%VK+\X'\ZRZOZWJ)U#5I7WDQI\L8]JH5\AC'%UI.&Q]C@E-4(J>Y);
MSM:W,<Z_>C.:].TZX-UIUO.>LB!OSKS.TM3>W4=N#C><'Z=3^E>H6T:Q6L4:
MJ%55`"CL*];)^;DEV/(SGEYXKK8FHHHKV3Q0HHHH`****`"BBB@`HHHH`***
M*`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH
M`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`
MHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"B
MBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*0C(Q2T4`>7:S:16>N7
M,,.?+4C`)R1D9JI6EXD'_%271ZD!>?P%9M?(8Q)5I)'V.#;=&+?4ZCPM8QFS
MNK\HKRIE(P1]WC)/Z_YS75V`VV,7S[N,YKB/#-Y)'=O9^:R1SJ>.P8#.?R!K
MMM/P+*,!=H`P.:]_+)1>'7+TW]3Y_-(S6(?-UV]"U1117H'G!1110`4444`%
M%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4=**1L
M;3GI0!YGKS&37KF0X&2.!TZ50J]K2^7K%P`24)RK8XQ[51KY#%W]O*_<^QP5
MO80MV-KPM#%+JS&4#"1,RDG&#P/ZFN[LPRVL8<Y8#DFO,M/65[Z)8GV.3USC
MCO\`I7IUJI6VC!8L0O4]37M91*]%JW4\3.(VK)WW1-1117JGDA1110`4444`
M%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4
M444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!11
M10`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%
M`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`5',_E
MPN^W=@$X]:DJ"\++:2E&VL%)!%`'%^)F58K*+>"P#/@=E)X_D:YZKNJW!N+]
M_E*A/D"DYQC_`.OFJ5?(XVHJE>4D?88*FZ>'C%_U?4U?#T*R:BSMG]U$S@=C
MT'/X$UZ#:H([6-5)(P,9KS72II(-2A:/=\S;6"]P?\YKTJU9V@4NFTX]:]G*
M&O8-+N>+G":KIOL34445ZIY(4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110`4444`%4]2:1;1M@&TD!^.B]\5<JGJ.]H4B0X
M\QPI^G>@#C/%:Q+JB"+;GREW$=<\]??&*PJN:NK)J]VK@@^:V`?3/%4Z^.Q,
MN>M*5K:GV>%AR48QO?0L6-PEI>QS.NY5)R#VR,9_6O3;0YM(SO#_`"CYAWKR
MV&,2SQQL2`S!21UY->G:8`--@"DD!1@FO8R>3Y)+I<\;.8KGB^MBW1117LGB
MA1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%
M%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`51O]S7%FBDKF7.X#T%7JI:B3''%,!D1R`D=R.G%`'(>,45-70JH!:(
M$D#J<FN?KH_&%S))?Q0M'M1$W(W=L_\`ZJYROD<=;ZQ.W<^PP%_JT+]@$C1,
M)%.&0[@?<5ZG8`BQAW;<[1G;TKRIAE2`<5Z;H;L^BVC-R?*7G.<\5Z632^./
MH>9G4?@EZFC1117N'A!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110`55OR%@#G^!@?I5JJFHF(6I\TG!/``ZGTH`X_
MQB<ZK"?^F(_F:YZMKQ29CK'[U=J^6OECCI_^O-8M?(XUWQ$_4^QP2MAX>@8)
M(`!)/``ZDUZ=H\+0:/:1,,,L:@\8YQ7F<3^5*DF,[&#8^E>FZ2P?2[=U?>&0
M'.:]+)DO??70\O.G+W%TU+M%%%>X>$%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%
M%%`!1110`4444`%%%%`!1110`4444`%%%%`!4%VBO:R!HPXQG;TJ>FN@D0HW
M0C!H`\PU/S/[1E,CL^<,,]@1D"JE7]<R-8G5B<J0.?I5"OCL5I6GZL^SPCO0
MAZ(:_"'%>E^'U=-`L@[;CY0(XQ@=A^5>:/\`<->J:;'Y.FV\?E^7MC`V9SCB
MO5R=?$SRLY?PHM4445[AX(4444`%%%%`!1110`4444`%%%%`!1110`4444`%
M%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`'G'B0;=;DW%?,*@M@_E^F*RJU/$E
MN8->G)?>)`&!/4>U9=?(XW_>)>I]A@?]WCZ$ENR)<PLYP@=2Q]LUZA9$FSBS
MN^[_`!=:\HD^X:]*\.3M<:#:NP`(4IQZ*<?TKTLGG;FA\SS,YA?EGVT-6BBB
MO</""BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`X+Q?$W]IQS,-A9=N!W`[U@5N^+I6?6@F"JK&.#WY/-85?
M*YB_]HD?69:O]FB36EL+RZCMR^P.<9Q7IMA;K:6,4"1K&J+C:*\SL69-0MF4
M@$2KU'O7J<;!XPP((([5Z63J/LY/K<\S.7+VD5TL.HHHKV#Q@HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`/
M/?%K,VOMO3`6-0I]16+6_P"+$`U3<6RY&,9Z#M_,U@5\GF%_K$KGUN76^K1L
M36>?MUOC&?,4<C(ZUZ?:2"2UC<+MR.E>9Z>9EOHC`,R9.![8Y_3->FVN/LT>
M`H&WHIR*]7)_X4O4\K.?XL?0FHHHKUSQPHHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`***0\`F@#S#5YC-JUR3_#(
M5'X&J=6=10IJ-QG^)RP_'FJU?&XEMUI7[L^TPJ2HQMM9&IX>N1;ZGC@>;&R`
MDXQW_IC\:]`LEC6SC$>-N*\ST]6;4;;:,D2*<>P.37IMG&T5G$CXW!><5[F4
M2;I-/9,\+.(I54UNT3T445ZQY`4444`%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%
M%%%`!1110`4444`%%%%`!1110`4444`%,E;;"[!=Q`Z=,T^F2@F)PI`..,T`
M>>^(CF]B^93B/[H_AY/!]ZR*MZI(LNI2E1P"%/N0,&JE?'XN7-7F_,^RP<>6
MA!>1+:W!M+J.<#.P\CU'<?E7INGR&6PA<YRR@\UYKI__`"$K7_KLG'XBO2['
M(LXP<9QT]*]?)[\DO4\C.K<\--2S1117LGB!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%
M%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`5%<N8[65@.BFI:@NXUD
MM9%8X&,T`>87=K)974D$AR5.<^H/(-0UJ>(#.VIEYEVAD!0=L=./QS677QN)
MCRUI1\V?:8:7/1C+R0^W!-S"%<HQ=0'_`+ISUKT^PC*6B!F5C_>'>O+#P#7I
MVE+(MC'DC9M&P=P/>O7R9Z37H>/G2=X/U+]%%%>V>&%%%%`!1110`4444`%%
M%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!5:^+BSDV#)(_
M*K-07:%[9PH!;'&3B@#A_$R,9;2;YBAA"!FX)(//\ZPJZ#Q3=M<2VL93:$C)
M_$G!_E7/U\GC[?69V/KLOO\`5H7$(R,&O2M!9_[)A1BK"-0H=3D-BO.8(FGN
M(X4QND8*,],DXKTG2(5M[(1+E50[0N<[<5WY,G>;]#S\Z:M!=30HHHKW3P0H
MHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****
M`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`
M****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`H
MHHH`*KWB![5\LP"C=\OM5BH;H(;24.2J;#DCL*`//->N9+C4!YFW*1JHQZ8S
M_6LRM37]WVZ,F-54Q+L(`&X8ZG'Y?A677R&,O[>=^[/LL';ZO"W9#HI6AE25
M#AD8,OU%>D:),MQID<H/+_,1G)&?6O,VX4G->C>&4,>@VP=@S[23STYX!^@K
MTLG;O)=#S,Y2Y8OJ;%%%%>Z>`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!4<YVP2';NPI./6I*:V0IQC..]`'G&
MN6SPW,<K-N69-P(&`.V*S*Z;Q#-;C38K4(%GCD)SUR.<X/UQ7,U\IF$%#$22
MZZGUN73<\-%OIH2V@5KV`.5"&1=VX<8SSFO2M,BC2V\Q%(9^6]S7F44+3S)"
MA`>1@JYZ9/%>G:9@:="H_A7'7/\`.O1R;X9_(\W.OBA\RY1117M'B!1110`4
M444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!11
M10`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%
M`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`
M%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4
MAP%.>E+1VQ0!P'B;RC-`ZD^80PP>FW<<'^=85;?B58Q>)M8!@&4H!T&20?U_
M2L2OD\?_`+S,^NR__=H$EM,MM=0SO]V-U8X]CFO3[)"EJ@8?,>3]:\J;&PY]
M*]*\/W+7>AVTK_?VE22<Y(.,_I7H9/->]`\[.8/W9]#4HHHKW#P@HHHH`***
M*`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH
M`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`
MHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"B
MBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`***
M#TH`\Z\20%=4>X`Q'+P!GH1P>/R/XUD5J:]-(U\T#YVQ$X)')S677R6.:^L3
MMW/K\`G]6AS=B:UM7O+A84#8)^8@=!W->EZ=;I;6,44:*H50,*<BO-+.[:PN
MX[E/X#R/4=Q7IMBKK8PB1</M&17J9/R\DK;W/*SGFYX]K%FBBBO9/%"BBB@`
MHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"B
MBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`***
M*`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH
M`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`
MIK[MAV8W=LTZD;(4[1D]A0!Y[XC:-KI-V[[2`?,)/!],?K6-6WXDDA$\5NJ`
M2IN+$<\$\#/YUB5\IF'^\R/K<N_W:/\`74:WW#]*]*\.S2W&A6LDV=Y7&3U(
M!P#^-><(GF2*FY5W$#<QP![FO3]+C$6F6\:XVJ@`P>U=V3Q=Y/H<&<M6BNI<
MHHHKW3P0HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH
M`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`
MHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"B
MBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`***
M*`"BBB@`HHHH`*1L[3CKBEHH`\WU@32WNT6<J"(>62$)!.2>N/>I[/PX\\9>
MXN5@QV"E\?7'`KT`JI!!48^E-2)(TV(H"^@%>?++:4ZCJ3N[GHQS.K"DJ<+*
MW4\WU'19[1L0G[3$P&UXQU/IBO0=.CFBT^!)SF4(`Q]ZG$2#D(OKTI];8?"4
M\.VX=3#$XN>(45/H%%%%=1RA1110`4444`%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%
M%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%
M%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%
1%%`!1110`4444`%%%%`'_]D4
`



#End
