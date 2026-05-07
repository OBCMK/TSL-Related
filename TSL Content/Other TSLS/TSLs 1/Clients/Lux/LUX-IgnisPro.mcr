#Version 8
#BeginDescription
/// Version 1.7   30.03.2010   th@hsbCAD.de
/// Putz Ebene eingeführt: Bearbeitungen in Putzebene nicht möglich





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 7
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses TSL fügt die ein IgnisPro ein
/// </summary>

/// <remark Lang=de>
/// Kollidierende Bauteile werden rot gefärbt und erfordern einen Benutzereingriff
/// </remark>

/// <remark Lang=en>
/// Lux Haus  design copyright applies
/// </remark>

/// History
/// Version 1.7   30.03.2010   th@hsbCAD.de
/// Putz Ebene eingeführt: Bearbeitungen in Putzebene nicht möglich
/// Version 1.6   th@hsbCAD.de   10.09.2009
/// Bemassungspunkte veröffentlicht
/// Version 1.5   th@hsbCAD.de   30.07.2009
/// Sägelinien mit Überschnitt
/// Version 1.4   th@hsbCAD.de   17.07.2009
/// - bugfix Aussparung zusätzliche Stiele unter Öffnung
/// Version 1.3   th@hsbCAD.de   17.07.2009
/// - Korrektur Darstellungsdurchmesser
/// - neuer Typ 'Aussparung' ermöglicht die Eingabe einer freien Aussparung. Bei diesem Typ bezieht sich die
///   Anschlußhöhe auf die Brüstungshöhe
/// - dynamisches Verhalten bei nachträglichem Ändern der Anschlußhöhe (nur verfügbar, wenn die Instanz mit mindestens
///   dieser Version eingefügt oder das Element neu berrechnet wurde)
/// - neue Eigenschaften "Textüberschreibung 1/2" überschreibt den Vorgabetext der 1. und 2. Zeile
/// - neue Eigenschaft des Fräslinienversatzes in der Zone -2 (GKB)
/// Version 1.2   th@hsbCAD.de   03.07.2009
/// Fräslininen bei optionaler GKB Zone ergänzt, Plan-Darstellung ergänzt, Bearbeitungstiefen + 1mm
/// Version 1.1   th@hsbCAD.de   29.05.2009
/// Zeitmanagement ergänzt
/// Bearbeitungen auf die jeweils äußerste Zone in der Gesamtstärke der betreffenden Elementseite
/// 24.04.2009 initial

// basics and props
	U(1,"mm");
	double dEps = U(.001);

	String sProp0 = "Anschlußhöhe RFB";
	PropDouble dCenterHeight(0,0, sProp0);

	String sProfList[] = { "Kein","S10_NH", "BS11_NH", "KERTO_S", "HEA 100", 
		"HEA 120","HEA 140", "HEA 160", "HEB 100", "HEB 120", 
		"HEB 140", "HEB 160", "IPE 100", "IPE 120", "IPE 140", 
		"IPE 160","IPE 180","IPE 200", "IPE 220", "IPE 240", 
		"IPE 270", "I 140", "I 160", "I 180", "I 200",  
		"HEM 100","HEM 120", "HEM 140"};	

	String sArType[] = {"IgnisPro"+" 80","IgnisPro"+" 130","IgnisPro"+" 150","IgnisPro"+" 180","Aussparung"};
	PropString sType(2, sArType, T("|Type|"));
	double dArDiam[] = {U(80),U(130),U(150),U(180),0};
		
	double dArDiamOutside[] = {U(130),U(180),U(200),U(230)};

	PropDouble dWidth(2,U(575), T("|Width|"));	
	PropDouble dHeight(3,U(710), T("|Height|"));

	double dArA[] = {U(470),U(470),U(470),U(470),0};
	double dArB[] = {U(456),U(608),U(619),U(638),0};
	double dArC[] = {U(250),U(300),U(320),U(350),0};			
	double dArD[] = {U(130),U(180),U(200),U(230),0};	

	PropInt nQty60L(1,1,"60er Stiel links");
	PropInt nQty100L(2,2,"80/100er Stiel links");
	PropInt nQty60R(3,1,"60erStiel rechts");
	PropInt nQty100R(4,1,"80/100erStiel rechts");
	
	PropString sHeader(1, sProfList, T("|Header|"));	
	PropDouble dHeaderWidth(4,0, T("|Width|") +" " + T("|Header|"));	
	PropDouble dHeaderHeight(5,0, T("|Height|")+" " + T("|Header|"));
	
	PropDouble dOffsetGKB(1,U(80), T("|Offset Zone|") +" GKB");
	
	PropString sExtraTxt1(3, "", T("|Text Override|") + " 1");		
	PropString sExtraTxt2(4, "", T("|Text Override|") + " 2");	
	PropInt nColor(0, 56, T("|Color|"));
	PropString sDimStyle(0, _DimStyles, T("|Dimstyle|"));		
		
// fixed varias
	// set plaster namme
	String sPlaster = "PUTZ";
			
		
// on insert
	if (_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }	

		_Element.append(getElement());
		_Pt0 = getPoint();	

		if (_kExecuteKey == "")
		{
			dHeaderWidth.set(_Element[0].dBeamWidth());
			showDialog();				
		}
		// set properties from catalog		
		else	
			setPropValuesFromCatalog(_kExecuteKey);
		
		double dRefHeight = dCenterHeight;
		int nType = sArType.find(sType);
		if (nType ==4)dRefHeight +=.5*dHeight;
		
		if (dRefHeight <=0)
		{
			reportNotice("Ungültige Anschlußhöhe.");
			eraseInstance();
		}
		return;
	}	
//end on insert________________________________________________________________________________
		
// get the the linked element
	if (_Element.length()<1) { eraseInstance(); return; }
	Element el = _Element[0];
	Point3d ptOrg = el.ptOrg();
	Vector3d vx,vy,vz,vxOp;
	vx = el.vecX();
	vy = el.vecY();
	vz = el.vecZ();		
	assignToElementGroup(el,true,0,'E');

// detect plaster zone, first found is valid. 0 means no plaster detected
	int nPlasterZone;
	for (int i=5;i>-6;i--)
		if (el.zone(i).material().makeUpper()==sPlaster)
		{
			nPlasterZone=i;
			break;	
		}
	
// ints
	int bCreated = _Map.getInt("created");
	
	int bCreateBeams;
	int nHeader = sProfList.find(sHeader,0);
	int nType = sArType.find(sType);
	
	double dDiameter = dArDiam[nType];
	int nDiam=dArDiam.find(dDiameter);

	double dRefHeight = dCenterHeight;
	if (nType ==4)dRefHeight +=.5*dHeight;
			
// snap _Pt0 to frame
	_Pt0 = _Pt0-vz*vz.dotProduct(_Pt0-ptOrg);	
	_Pt0 = _Pt0-vy*vy.dotProduct(_Pt0-ptOrg);
	
// add grip for plan display
	if (_PtG.length()<1)
		_PtG.append(_Pt0 +vz * (el.dPosZOutlineBack()-U(100)));		
		
// Display
	Display dp(nColor), dpPlan(nColor),dpElement(nColor);
	dp.dimStyle(sDimStyle);
	dpPlan.dimStyle(sDimStyle);
	dpPlan.addHideDirection(vz);	
	dpElement.dimStyle(sDimStyle);
	dpElement.addViewDirection(vz);
	
// width of trimmers and override for walltype F
	double dWidthTrimSmall = U(60);
	double dWidthTrimBig = U(100);
	if (el.code()=="F")
		dWidthTrimBig = U(80);

// some interesting points
	Point3d ptL,  ptR, ptLL, ptRR, ptLLL, ptRRR, ptMid;
	ptL = _Pt0-vx*.5*dWidth;	
	ptR = _Pt0+vx*.5*dWidth;	
	ptLL = ptL-vx*nQty60L*dWidthTrimSmall;
	ptRR = ptR+vx*nQty60R*dWidthTrimSmall;	
	ptLLL = ptLL-vx*nQty100L*dWidthTrimBig;
	ptRRR = ptRR+vx*nQty100R*dWidthTrimBig;
	ptMid = (ptLLL+ptRRR)/2;
	ptMid.vis(3);
	
	Point3d ptCorner[0];
	ptCorner.append(_Pt0 -vx*.5*dWidth+ vy*(dRefHeight-.5*dHeight));
	ptCorner.append(_Pt0 +vx*.5*dWidth+ vy*(dRefHeight-.5*dHeight));
	ptCorner.append(_Pt0 +vx*.5*dWidth+ vy*(dRefHeight+.5*dHeight));
	ptCorner.append(_Pt0 -vx*.5*dWidth+ vy*(dRefHeight+.5*dHeight));	
	
// build construction onInsert or on ELementConstructed
	Beam bm[0];
	bm = el.beam();
	if (_bOnDbCreated || _bOnElementConstructed)
	{
		
		if(bm.length()>0)
			bCreateBeams=true;
	}
	
// flag preview mode	
	if (_bOnElementDeleted)
		_Map.setInt("created",false);		

// detect bottom and top rail
	Beam bmH[0], bmV[0];
	bmH=vy.filterBeamsPerpendicularSort(bm);
	bmV=vx.filterBeamsPerpendicularSort(bm);



// display rec
	PLine plRec(vy);	
	
// distribution parameters
	int nDir =-1;
	int nQty60 = nQty60L;
	int nQty100 = nQty100L;	
	Beam bmL, bmR, bmLL, bmRR, bmSill, bmHead, bmHeader,bmThis,bmTop;
	if (bmH.length()>1)
		bmTop = bmH[bmH.length()-1];

// construction
	double dX,dY,dZ;
	dZ = el.dBeamWidth();
	if (bmH.length()>1)
		dY = abs(vy.dotProduct(bmH[0].ptCen()-bmTop.ptCen()))
			- .5*(bmH[0].dD(vy)+bmTop.dD(vy));



// manipulate vertical beams which are within the trimmer ranges, collect beam s to be split
	Beam bmSplit[0];
	if(bCreateBeams)
	{
		PLine plTrim(vy);
		plTrim.createRectangle(LineSeg(ptL,ptLLL-vz*dZ),vx,vz);
		PlaneProfile ppTrim(plTrim);
		plTrim.createRectangle(LineSeg(ptR,ptRRR-vz*dZ),vx,vz);
		ppTrim.joinRing(plTrim,_kAdd);
		ppTrim.vis(5);
		
		
		for (int b=bmV.length()-1;b>=0;b--)
		{
			// detect beams to be eraased or colored
			PlaneProfile ppShadow = bmV[b].envelopeBody().shadowProfile(Plane(_Pt0,vy));
			Point3d pt1,pt2,ptX;
			ptX = bmV[b].ptCen();
			ppShadow.intersectWith(ppTrim);
			if (ppShadow.area()>pow(dEps,2))
			{
				// initialize left
				pt1 = ptLLL+vx*.5*bmV[b].dD(vx);
				pt2 = ptL-vx*.5*bmV[b].dD(vx);		
						
				for (int i=0;i<2;i++)
				{
					double d1 = vx.dotProduct(ptX-pt1);
					double d2 = vx.dotProduct(ptX-pt2);
					// delete
					if (d1>=0 && d2<=0)
						bmV[b].dbErase();
					else
						bmV[b].setColor(1);
						
					// next will be right
					pt1 = ptR+vx*.5*bmV[b].dD(vx);
					pt2 = ptRRR-vx*.5*bmV[b].dD(vx);						
				}
			}
			// detect beams to be split
			else if (vx.dotProduct(ptX-ptCorner[0])>0 && vx.dotProduct(ptX-ptCorner[1])<0)
				bmSplit.append(bmV[b]);
		}
	}

// generate header if selected
	if (nHeader>0 && bCreateBeams)
	{
		dX = abs(vx.dotProduct(ptRRR-ptLLL));
		dY = dHeaderHeight;
		if (nHeader>3)dY=U(100);
		if (dHeaderWidth >0) dZ=dHeaderWidth;

		Point3d ptRef = ptMid-vy*(vy.dotProduct(ptMid-bmTop.ptCen()));
		ptRef .vis(5);
		
		if (dX>0 && dY>0 && dZ>0)
		{	
			bmThis.dbCreate(ptRef, vx,vz,vy, dX, dZ, dY,0,-1,0);
			if (nHeader>3)bmThis.setExtrProfile(sHeader);
			bmThis.transformBy(-vy*.5*(bmThis.dD(vy)+bmTop.dD(vy)));
			bmThis.assignToElementGroup(el,true,0,'Z');
			bmThis.setColor(32);
			bmThis.setMaterial(sHeader);
			bmThis.setName("Sturz");
			bmTop =bmThis;
		}
	}

	
// loop left and right	
	dZ = el.dBeamWidth();		
	for (int LR=0;LR<2;LR++)
	{
		Point3d ptRef = _Pt0+nDir*vx*.5*dWidth;
		
		// create small Trimmers
		dX=dWidthTrimSmall;
		plRec.createRectangle(LineSeg(ptRef,ptRef+vx*nDir*dX-vz*dZ),vx,vz);
		for (int n=0;n<nQty60 ;n++)
		{
			// generate small trimmers
			if (dX>0 && dY>0 && dZ>0 && bCreateBeams)
			{
				bmThis.dbCreate(ptRef+vy*bmH[0].dD(vy), vy,vx,vz, dY, dX, dZ,1,nDir,-1);
				bmThis.assignToElementGroup(el,true,0,'Z');
				bmThis.setColor(32);
				bmThis.setMaterial(el.zone(0).material());
				bmThis.stretchDynamicTo(bmTop);	

				if (n==0 && LR==0)bmL=bmThis;
				if (n==0 && LR==1)bmR=bmThis;
			}
			// display small trimmers
			else if (!bCreated)dp.draw(plRec);
						
			plRec.transformBy(nDir*vx*dX);
			ptRef.transformBy(nDir*vx*dX);
		}
				
		dX=dWidthTrimBig;
		plRec.createRectangle(LineSeg(ptRef,ptRef+vx*nDir*dX-vz*dZ),vx,vz);
		for (int n=0;n<nQty100 ;n++)
		{
		// generate big trimmers
			if (dX>0 && dY>0 && dZ>0 && bCreateBeams)
			{
				bmThis.dbCreate(ptRef+vy*bmH[0].dD(vy), vy,vx,vz, dY, dX, dZ,1,nDir,-1);
				bmThis.assignToElementGroup(el,true,0,'Z');
				bmThis.setColor(32);
				bmThis.setMaterial(el.zone(0).material());
				bmThis.stretchDynamicTo(bmTop);				
				if (n==0 && LR==0 && nQty60<1) bmL=bmThis;
				if (n==0 && LR==1 && nQty60<1) bmR=bmThis;
			}
		// display big trimmers			
			else if (!bCreated)dp.draw(plRec);
			plRec.transformBy(nDir*vx*dX);
			ptRef.transformBy(nDir*vx*dX);
		}					
		nQty60 = nQty60R;
		nQty100 = nQty100R;
		ptRef = _Pt0;
		nDir*=-1;
	}// end left right
	
// create sill and head and split potential verticals
	if (bCreateBeams)
	{
		dX = dWidth;
		dY = U(60);
		dZ = el.dBeamWidth();
		
		Point3d ptSplit[0];
	// sill
		if (dX>0 && dY>0 && dZ>0)
		{
			bmThis.dbCreate(ptCorner[0], vx,vy,vz, dX, dY, dZ,1,-1,-1);
			bmThis.assignToElementGroup(el,true,0,'Z');
			bmThis.setColor(32);
			bmThis.setMaterial(el.zone(0).material());	
			bmSill = bmThis;
			ptSplit.append(ptCorner[0]-vy*dY);
		}
	// head
		if (dX>0 && dY>0 && dZ>0)
		{
			bmThis.dbCreate(ptCorner[3], vx,vy,vz, dX, dY, dZ,1,1,-1);
			bmThis.assignToElementGroup(el,true,0,'Z');
			bmThis.setColor(32);
			bmThis.setMaterial(el.zone(0).material());
			bmHead = bmThis;	
			ptSplit.append(ptCorner[3]+vy*dY);
		}	
	// stretch and split	
		for (int b=0;b<bmSplit.length() ;b++)
		{
			bmSplit[b].stretchDynamicTo(bmTop);
			Beam bmNew;
			ptSplit=Line(bmSplit[b].ptCen(),bmSplit[b].vecX())	.orderPoints(ptSplit);
			bmNew = bmSplit[b].dbSplit(ptSplit[1], ptSplit[0]);
			bmNew.stretchDynamicTo(bmHead);
			bmSplit[b].stretchDynamicTo(bmSill);	
		}
		
		_Map.setEntity("sill", bmSill);
		_Map.setEntity("head", bmHead);
	}
	
// create console trimmer
	double dC = dArC[nDiam];
	if (bCreateBeams && dC>0)
	{
		Point3d ptTrimmer[0];
		
		ptTrimmer.append(_Pt0-vx*.5*dC);	
		ptTrimmer.append(_Pt0+vx*.5*dC);	
		
		dX = dWidthTrimBig;
		dY = dRefHeight-.5*dHeight;
		dZ = el.dBeamWidth();	
		
		for (int b=0;b<ptTrimmer.length() ;b++)	
		{
			if (!(dX>0 && dY>0 && dZ>0))break;
			bmThis.dbCreate(ptTrimmer[b], vy,vx,vz, dY, dX, dZ,1,0,-1);
			bmThis.assignToElementGroup(el,true,0,'Z');
			bmThis.setColor(32);
			bmThis.setMaterial(el.zone(0).material());
			bmThis.stretchDynamicTo(bmH[0]);
			bmThis.stretchDynamicTo(bmSill);			
		}
	} 	
	

// move head and sill when ref height changes
	if (_kNameLastChangedProp == sProp0 || _kNameLastChangedProp == T("|Type|"))
	{
		Entity ent;
		ent = _Map.getEntity("sill");
		if (ent.bIsValid() && ent.bIsKindOf(Beam()))
		{
			Beam bm = (Beam)ent;
			double d = vy.dotProduct(ptCorner[0]-(bm.ptCen()+vy*.5*bm.dD(vy)));
			bm.transformBy(vy*d);		
		}	
		ent = _Map.getEntity("head");
		if (ent.bIsValid() && ent.bIsKindOf(Beam()))
		{
			Beam bm = (Beam)ent;
			double d = vy.dotProduct(ptCorner[3]-(bm.ptCen()-vy*.5*bm.dD(vy)));
			bm.transformBy(vy*d);		
		}			
	}
		
	
// show opening
	plRec.createRectangle(LineSeg(ptCorner[0],ptCorner[2]),vx,vy);	
	dp.draw(plRec);

// publish dimpoints
	_Map.setPoint3d("pLayoutDimL",ptCorner[0]);
	_Map.setPoint3d("pLayoutDimR",ptCorner[2]);

// collect outmost zones and the total thickness from both sides
	int nOuterZn[2];
	double dZTotal[2];
	int nSide=-1;
	for (int j=0;j<2;j++)
	{
		for (int i=0;i<5;i++)
			if (el.zone((i+1)*nSide).dH()>0 && el.zone((i+1)*nSide).material().makeUpper()!=sPlaster)
			{
				ElemNoNail elNN((i+1)*nSide,plRec);
				el.addTool(elNN);	
				nOuterZn[j]=	(i+1)*nSide;
				dZTotal[j]+=el.zone((i+1)*nSide).dH()+U(1);	
			}
		nSide*=-1;
	}

// add saw tools
	// segment wise to enable overshoot
	for (int j=0;j<2;j++)
	{
		for (int i=0;i<4;i++)
		{
			// continue for plaster zones
			if (el.zone(nOuterZn[j]).material().makeUpper()==sPlaster) continue;
			
			ptCorner[i].vis(i);
			int n = i+1;
			if (n>3)n=0;
			PLine plSaw(vz);
			plSaw.addVertex(ptCorner[i]);
			plSaw.addVertex(ptCorner[n]);
			ElemSaw elSaw(nOuterZn[j],plSaw,dZTotal[j],0,_kLeft,_kCCWise,_kYes);
			el.addTool(elSaw);
		}
		
	}	
	/*
	ElemSaw elSaw(nOuterZn[1],plRec,dZTotal[1],0,_kLeft,_kCCWise,_kNo);
	el.addTool(elSaw);
	ElemSaw elSaw1(nOuterZn[0],plRec,dZTotal[0],0,_kLeft,_kCCWise,_kNo);
	el.addTool(elSaw1);
	*/

	if (nOuterZn[0]<-1)
	{
		PLine plMill;
		plMill.createRectangle(LineSeg(ptCorner[0]-(vx+vy)*dOffsetGKB,ptCorner[2]+(vx+vy)*dOffsetGKB),vx,vy);	
		ElemMill elMill(nOuterZn[0],plMill,el.zone(-2).dH()+U(1),2,_kLeft,_kCCWise,_kNo);
		el.addTool(elMill);		
		
		ElemNoNail elNN(nOuterZn[0],plMill);
		el.addTool(elNN);
		
	}

// string builder
	String sTxt1, sTxt2;
	// default
	sTxt1 = "IgnisPro";
	sTxt2 = "h:" + String().formatUnit(dRefHeight,2,0);	
	
	// aussparung
	if (nType==4)
	{
		sTxt1 = "Aussparung";
		sTxt2 = String().formatUnit(dWidth,2,0)+"x"+ String().formatUnit(dHeight,2,0) + " BRH"+ String().formatUnit(dCenterHeight,2,0);
		
	}
	
	if (sExtraTxt1!="") sTxt1=sExtraTxt1;
	if (sExtraTxt2!="") sTxt2=sExtraTxt2;
	

// draw description element view
	Point3d ptMidDisplay;
	ptMidDisplay.setToAverage(ptCorner);
	dpElement.draw(sTxt1,ptMidDisplay,vx,vy,0,1.5);
	dpElement.draw(sTxt2,ptMidDisplay,vx,vy,0,-1.5);
	PLine plCirc;
	plCirc.createCircle(ptMidDisplay,vz,dDiameter/2);
	dpElement.draw(plCirc);

// draw description plan view
	dpPlan.draw(sTxt1,_PtG[0],vx,-vz,0,3);
	dpPlan.draw(sTxt2,_PtG[0],vx,-vz,0,0);
	
	//dp.draw(scriptName(),_Pt0,vx,vz,0,0,_kDeviceX);
	
	if (bCreateBeams)
		_Map.setInt("created",true);			
	
	
//Datenexport Zeitvorgabe (only IgnisPro Types
	if (el.bIsValid() && nType<4) 
	{
		Map mapItem;
		mapItem.setInt("Quantity",1);
		ElemItem item(0,"IgnisPro",_Pt0,el.vecX(),mapItem);
		item.setShow(_kNo);
		el.addTool(item);
		exportWithElementDxa(el);
	}	







#End
#BeginThumbnail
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
?%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`'__V0``







#End
