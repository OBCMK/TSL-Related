#Version 8
#BeginDescription
/// Version 2.0    30.07.2009   th@hsbCAD.de
///    - die erste Maﬂkette vermaﬂt nun optional vorhandene GKB Platten





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 2
#MinorVersion 0
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses TSL f¸gt einen Elementschnitt ein und bemaﬂt diesen
/// </summary>

/// <remark Lang=en>
/// Lux Haus  design copyright applies
/// </remark>

/// History
/// Version 2.0    30.07.2009   th@hsbCAD.de
///    - die erste Maﬂkette vermaﬂt nun optional vorhandene GKB Platten
/// Version 1.9    16.01.2009   AL
///    -  Eigenschaften Bem-Style auf "HSB25" und Zeige auf "Modell" voreingestellt. 
/// Version 1.8    27.07.2007   th@hsbCAD.de
///    - Sonderdarstellung f¸r Boden/Deckel erg‰nzt
/// Version 1.7    05.07.2007   th@hsbCAD.de
///    - bugFix stirnseitige Platte
/// Version 1.6    07.06.2007   th@hsbCAD.de
///    - extrem kleine Schraffurfl‰chen werden nicht schraffiert
///    - Korrektur f¸r ungleiche stirnseitige Inthermoplatten
/// Version 1.5    27.02.2007   th@hsbCAD.de
///    - Referenzpunkt stirnseitige Inthermobemassung
///    - Toleranzbehandlung bei Schraffurerkennung
/// Version 1.4    27.02.2007   th@hsbCAD.de
///    - neuer Kontextbefehl zum Wechseln der Ansichtsrichtung
/// Version 1.3    27.02.2007   th@hsbCAD.de
///    - stirnseitige Inthermo-Bemassung erg‰nzt
///    - automatischer Einf¸gepunkt 3m rechts des Elementes
///    - D‰mmungs-Schraffurerkennung verbessert
/// Version 1.2    21.02.2007   th@hsbCAD.de
///    - Bemassungen erg‰nzt
///    - Darstellungssatz 'Schnitt erg‰nzt', vergl. n‰here Dokumentation
///      in hsbLux.doc
///    - D‰mmungsschraffur erg‰nzt
/// 
/// 
/// Version 1.1    08.02.2007   th@hsbCAD.de
///    - verdeckte Linien erg‰nzt
///    - unterschiedliche Schraffuren f¸r Platten, senkrecht und parallel
///      geschnittene St‰be
/// Version 1.0    08.09.2006   th@hsbCAD.de
///    - erzeugt einen Vertikalschnitt durch ein Element


// basics and props
	U(1,"mm");
	String sArNY[] = { T("No"), T("Yes")};
	int nDebug = true;
	String sArView[] = {T("Welt"), T("Element")};
	PropString sView(0,sArView, T("Section view"),1);
	String sArViewAlways[] = {T("Layout"), T("Modell")};
	PropString sViewAlways(1,sArViewAlways, T("Show"),1);
	//PropString sDimStyle(2,_DimStyles,T("Dimstyle"));	
	PropString sDimStyle(2,"HSB25",T("Dimstyle"));

	
	PropInt nColorInsul(0, 134, T("|Color insulation|"));

// on insert
	if (_bOnInsert){
		_Element.append(getElement());	
		_Pt0 = getPoint(T("Select point on section line"));	
		
		Point3d ptOL[] =_Element[0].plOutlineWall().vertexPoints(TRUE);
		ptOL = Line(_Element[0].ptOrg(), _Element[0].vecX()).orderPoints(ptOL);
		// set section 2m right of element
		if (ptOL.length() > 0)
		{
			_PtG.append(ptOL[ptOL.length()-1] + _Element[0].vecX() * U(3000));
			_PtG[0] = _PtG[0] - _Element[0].vecZ() * _Element[0].vecZ().dotProduct(_PtG[0]-_Element[0].ptOrg());
		}	
		// if it fails ask user
		else
		{
			_PtG.append(getPoint(T("Select insertion point")));
			_PtG[0] = _PtG[0] - _Element[0].vecY() * _Element[0].vecY().dotProduct(_PtG[0]-_Element[0].ptOrg());	
		}
		// store all grips in map
		for (int i = 0; i < _PtG.length(); i++)
			_Map.setVector3d("v" + i, _PtG[i] - _PtW);
		
		// predefine view direction
		_Map.setInt("nViewDir",1);
			
		return;
	}//____________________________________________________________________________________________________________
	

// add triggers
	String sTrigger[] = {T("Toggle view direction")};
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);	
	
// trigger0: Toggle view direction
	if (_bOnRecalc && _kExecuteKey==sTrigger[0]) 
	{
		if (_Map.getInt("nViewDir") == 1)
			_Map.setInt("nViewDir",-1);
		else
			_Map.setInt("nViewDir",1);
	}
			
// some ints on dim props	
	int nViewDir = _Map.getInt("nViewDir");	
	int nDispDelta = _kDimPar, nDispChain = _kDimNone;
	int nView = sArView.find(sView);
	
// declare standards
	if (_Element.length() < 1)
	{
		eraseInstance();
		return;
	}
	
	Element elTmp = _Element[0];
	ElementWallSF el = (ElementWallSF) elTmp;
	if (!el.bIsValid()) return;

	CoordSys cs;
	Point3d ptOrg;
	Vector3d vx,vy,vz;
	
	cs = el.coordSys();
	ptOrg = cs.ptOrg();	
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();
	
	vx.vis(ptOrg, 1);
	vy.vis(ptOrg, 3);
	vz.vis(ptOrg, 150);

	assignToElementGroup(el, TRUE,0, 'E');			

// relocate _pt0	
	_Pt0 = Line(ptOrg,vx).closestPointTo(_Pt0);


// relocate grip if _Pt0 has moved
	if (_kNameLastChangedProp == "_Pt0")
		for (int i = 0; i < _Map.length(); i++)
			if (_Map.hasVector3d("v" +i) && _PtG.length() > i)
				_PtG[i] =  _PtW + _Map.getVector3d("v" +i);
				
// store all vectors to grips in map
	for (int i = 0; i < _PtG.length(); i++)
	{
		if (_kNameLastChangedProp == "_PtG" + i)
			_Map.setVector3d("v" + i, _PtG[i] - _PtW);		
	}
			

	

// 2D planview
// section pline
	PLine pl0;
	Point3d pt1,pt2;
	pt1 = _Pt0 + vz * (U(200)+ el.dPosZOutlineFront());
	pt2 = _Pt0 - vz * (U(200)  - el.dPosZOutlineBack());	
	pl0.addVertex(pt1);
	pl0.addVertex(pt2);
	Display dpPlan(1);
	double dSymbol = U(100);	
	//dpPlan.textHeight(dSymbol/2);
	//dpPlan.addViewDirection(vy);

	PLine plView;
	plView.addVertex(pt1 - (vz + nViewDir * vx) * dSymbol);
	plView.addVertex(pt1);
	plView.addVertex(pt1 + (vz - nViewDir * vx) * dSymbol);	
	plView.addVertex(pt1 - (vz + nViewDir * vx) * dSymbol);			
	plView.close();
	PlaneProfile ppView(plView);
	PLine plCirc;
	plCirc.createCircle(pt1 - nViewDir * vx * dSymbol  , _ZW, dSymbol * 0.7 );	
	ppView.subtractProfile(PlaneProfile(plCirc));
	
	dpPlan.draw(plCirc);
	dpPlan.draw(ppView,_kDrawFilled);
	dpPlan.draw("A", pt1 - nViewDir * vx * dSymbol, vz, nViewDir * vx, 0,0);	

	plCirc.transformBy(Vector3d(pt2-pt1));
	ppView.transformBy(Vector3d(pt2-pt1));
	dpPlan.draw(plCirc);
	dpPlan.draw(ppView,_kDrawFilled);
	dpPlan.draw("A", pt2 - nViewDir * vx * dSymbol, vz, nViewDir * vx, 0,0);	
		
	dpPlan.lineType("Strichpunkt");
	dpPlan.draw(pl0);
	pt1.vis(2);
	
	//Body bdShadow(pt1, -vz, vx, vy, Vector3d(pt1-pt2).length(), U(20000), U(20000),1,1,0);
	//bdShadow.vis(2);


	
// reset _Map on elementdeleted but save v0
	if (_bOnElementDeleted || _bOnElementConstructed || _bOnRecalc || _kNameLastChangedProp == "_Pt0" || (_bOnRecalc && _kExecuteKey==sTrigger[0]))
	{
		Vector3d v0 = _Map.getVector3d("v0");
		int nViewDir = _Map.getInt("nViewDir");
		_Map = Map();			
		_Map.setVector3d("v0",v0);
		_Map.setInt("nViewDir",nViewDir);
	}
	
// collect beams and sheets to map


	if (_bOnDbCreated || _bOnElementConstructed || _bOnRecalc || _kNameLastChangedProp == "_Pt0" || (_bOnRecalc && _kExecuteKey==sTrigger[0]) || _bOnDebug)
	{
		
		GenBeam gb[] = el.genBeam();	

		Body bdInt(pt1, -vz, vx, vy, Vector3d(pt1-pt2).length(), U(10), U(20000),1,0,0);
		Body bdShadow(pt1, -vz, -vx, vy, Vector3d(pt1-pt2).length(), U(20000), U(20000),1,-nViewDir,0);
		int nCnt;
		for (int i = 0; i < gb.length(); i++)
		{
			//gb[i].realBody().vis(2);
			String sGbTypeName = "bm";//0=Beam
			if (gb[i].bIsKindOf(Sheet()))
				sGbTypeName = "sh"; // sheet
					
			if (gb[i].envelopeBody().hasIntersection(bdInt))
			{
				//find free index
				int nIndex;
				for (int j = 0; j < _Map.length(); j++)
					if (_Map.hasEntity(sGbTypeName  + j))
						nIndex++;
				_Map.setEntity(sGbTypeName + nIndex, gb[i]);
			}// end if intersection
			
			if (gb[i].envelopeBody().hasIntersection(bdShadow))
			{
				//gb[i].realBody().vis(1);
				_Map.setEntity("shadow" + nCnt, gb[i]);	
				nCnt++;
			}
		}	// next i
	}//endif





		
// section 
	Display dpSect(32);
	dpSect.dimStyle(sDimStyle);
	if (sViewAlways == sArViewAlways[0])
		dpSect.showInDispRep("Schnitt");
				
// cast to tsl
	CoordSys csSect;
	Vector3d vxSect, vySect, vzSect, vRead;
	if (nView)//element
	{		
		vxSect = vx;
		vySect = vy;
		vzSect = vz;				
	}
	else // world
	{
		vxSect = _XW;
		vySect = _YW;
		vzSect = _ZW;	
	}
	vRead = vySect-vxSect;
	
	// set section to relativ element location if no grips found
	Point3d ptSectLocation = ptOrg - vx * U(2000);	
	if (_PtG.length() > 0)
		ptSectLocation = _PtG[0]; 	
	
	csSect.setToAlignCoordSys(_Pt0, nViewDir * vz, vy, nViewDir * vx, ptSectLocation , vxSect , vySect , vzSect );		
	CoordSys csToProj; csToProj.setToProjection(Plane(ptSectLocation ,vzSect),vzSect);
	//csSect.transformBy(csToProj);
		
	PlaneProfile ppBm;
	Hatch hatchBm("ANSI31",U(10));
	Hatch hatchBmVertical("ANSI31",U(10));
	hatchBmVertical.setAngle(45);
	Hatch hatchSh("LINE",U(15));
	Body bdShadow	, bdZn[12];	
	Point3d ptZn1_Head[0];

	
	// collect shadow
	for(int i = 0; i < _Map.length(); i++)
	{
		Entity ent;
		if (_Map.hasEntity("shadow"+i))	
		{
			ent = _Map.getEntity("shadow"+i);
			Body bd = ent.realBody();
			//bd.vis(i);
			if (bdShadow.volume()< U(10))
				bdShadow=bd;			
			else
				bdShadow.combine(bd);
			
			if (ent.myZoneIndex() == 1)
			{
				Sheet sh = (Sheet)ent;
				if (sh.bIsValid())
				{
				// regular sheets
					if (sh.vecZ().isParallelTo(vz))
					{
						if (bdZn[6].volume() < U(10))
							bdZn[6]= ent.realBody();
						else
							bdZn[6].addPart(ent.realBody());	
					}	
					// head	
					else
					{
						PLine plSh = sh.plEnvelope();
						plSh.transformBy(csSect);
						plSh.transformBy(csToProj);
						ptZn1_Head.append(plSh.vertexPoints(TRUE));
						if (bdZn[11].volume() < U(10))
							bdZn[11]= ent.realBody();
						else
							bdZn[11].addPart(ent.realBody());	
						bdZn[11].vis(3);	
					}	
				}// end valid sheet	
			}									
						
							
		}
	}

	
	
//	bdZn[6].vis(1);
//	bdZn[11].vis(2);
	
	// draw shadow
	PlaneProfile ppShadow;
	if (bdShadow.volume() > U(10))
	{
		ppShadow = bdShadow.shadowProfile(Plane(_Pt0,vx));	
		ppShadow .transformBy(csSect);
		dpSect.color(254);
		dpSect.draw(ppShadow );
	}


// dimpoints
	Point3d ptZn0[0], ptZn1[0],ptZn_1[0],ptZn_2[0];

// collect dimpoints of heading sheets
	PlaneProfile ppHead = bdZn[11].shadowProfile(Plane(_Pt0, vx));
	ppHead.transformBy(csSect);
	//ppHead.vis(2);
	
// draw section
	PlaneProfile ppIns;
	PLine plExtraIns[0];
	// collect section
	for(int i = 0; i < _Map.length(); i++)
	{
		Entity ent;
		if (_Map.hasEntity("bm"+i))	
		{
			ent = _Map.getEntity("bm"+i);
			ppBm = ent.realBody().getSlice(Plane(_Pt0,vx));	
			ppBm.transformBy(csSect);
			LineSeg lsPP = ppBm.extentInDir(vxSect);
			ptZn0.append(lsPP.ptStart());
			ptZn0.append(lsPP.ptEnd());			

			dpSect.color(ent.color());
			//dpSect.draw(ppBm);
			if (ent.coordSys().vecX().isPerpendicularTo(vx))
				dpSect.draw(ppBm,hatchBmVertical);
			else
				dpSect.draw(ppBm,hatchBm);
				
			// collect insulation
			if (ppIns.area() < U(10))
			{
				ppBm.shrink(U(1));//ppBm.shrink(U(-.01));
				ppIns = ppBm;
			}
			else
			{
				ppBm.shrink(U(1));//ppBm.shrink(U(-.01));
				ppIns.unionWith(ppBm);
			}
					
		}
		if (_Map.hasEntity("sh"+i))	
		{
			ent = _Map.getEntity("sh"+i);
			Sheet sh = (Sheet)ent;
			if (sh.bIsValid())
			{
				ppBm = ent.realBody().getSlice(Plane(_Pt0,vx));					
				ppBm.transformBy(csSect);
			
				// set a flag if the sheet should be treated as insulation
				int bAsInsulation = FALSE;
			
				// collect dimpoints of sheets
				LineSeg lsPP = ppBm.extentInDir(vxSect);
				if (ent.myZoneIndex() > 0)
				{
				
				
					// flag insulation and store in extra insulation pline array
					if (sh.material() == "D‰mmung")
					{
						bAsInsulation = TRUE;
						plExtraIns.append(ppBm.allRings());
					}
					
				// regular sheets
					if (sh.vecZ().isParallelTo(vz))
					{
						ptZn1.append(lsPP.ptStart());
						ptZn1.append(lsPP.ptEnd());
					}
				// head sheets
					else
					{
						PLine plEnv = sh.plEnvelope();
						ptZn1_Head.append(plEnv.vertexPoints(TRUE));
					}					
				}
				
				else if (ent.myZoneIndex() == -1)
				{
					ptZn_1.append(lsPP.ptStart());
					ptZn_1.append(lsPP.ptEnd());			
				}
				
				else if (ent.myZoneIndex() == -2)
				{
					ptZn_2.append(lsPP.ptStart());
					ptZn_2.append(lsPP.ptEnd());			
				}
				
				dpSect.color(ent.color());
				if (!bAsInsulation)
				{
					dpSect.draw(ppBm);
					// don't hatch boden/deckel
					if (sh.material() != "Boden/Deckel")
						dpSect.draw(ppBm,hatchSh);
				}
			
				// collect insulation
				if (ppIns.area() < U(10))
				{
					ppBm.shrink(U(1));//ppBm.shrink(U(-.01));
					ppIns = ppBm;
				}
				else
				{
					//ppBm.vis(i);
					ppBm.shrink(U(1));//ppBm.shrink(U(-.01));
					ppIns.unionWith(ppBm);	
				
				}
			}// end valid sheet			
		}
		
	}
	ppIns.shrink(-U(1));// tolerance problems on some rare occasions
	ppIns.vis(2);
	dpSect.draw(ppIns);
	
	
// collect the linesegments for the projected view: hidden line set, and visible line set
	int bShowHiddenEdges = false;
	int bShowOnlyHiddenEdges = false;
	int bShowApproxEdges = true;
	LineSeg segs[] = bdZn[6].hideDisplay(CoordSys(_Pt0, vz,vy, -vx), bShowHiddenEdges, 
		bShowOnlyHiddenEdges, bShowApproxEdges);
	segs = csSect.transformLineSegs(segs);
	segs = csToProj.transformLineSegs(segs);

	
	
	Point3d ptZn1Hide[0];
	for (int i = 0; i < segs.length(); i++)
	{
		ptZn1Hide.append(segs[i].ptStart());
		ptZn1Hide.append(segs[i].ptEnd());		
	}
	dpSect.color(254);
	dpSect.draw(segs);

	

// section origin	
	Point3d ptOrgSect = ptOrg;
	
	ptOrgSect.transformBy(csSect);	
	ptOrgSect.transformBy(csToProj);						ptOrgSect.vis(5);	
	
	
// dimension_____________________________________________________________________________________________________
	Point3d ptDim0[0], ptDim1[0],ptDim1Hide[0],ptDim2[0],ptDim3[0],ptDim4[0], ptExtr[0], ptHorRef;
	LineSeg lsShadow = ppShadow.extentInDir(vxSect);
	ptExtr.append(lsShadow.ptStart());
	ptExtr.append(lsShadow.ptEnd());
	ptZn0 = Line(ptOrgSect, vySect).orderPoints(ptZn0);
	ptZn1 = Line(ptOrgSect, vySect).orderPoints(ptZn1);
	ptZn1Hide = Line(ptOrgSect, vySect).orderPoints(ptZn1Hide);
	ptExtr= Line(ptOrgSect, vySect).orderPoints(ptExtr);
	
	if (ptZn0.length() > 0)
	{
		ptDim1.append(ptZn0[ptZn0.length()-1]);			
		for (int i = 0; i < ptZn0.length(); i++)
			ptDim2.append(ptZn0[i]);	
		ptDim3.append(ptZn0[0])	;
		ptDim3.append(ptZn0[ptZn0.length()-1]);
	}

	if (ptZn1.length() > 0)
	{
		//ptDim0.append(ptZn1[0]);
		//ptDim0.append(ptZn1[ptZn1.length()-1]);	
		
		ptDim1.append(ptZn1[0]);
		ptDim1.append(ptZn1[ptZn1.length()-1]);	
	}
	if (ptZn_2.length() > 0)
	{
		ptDim0.append(ptZn_2[0]);
		ptDim0.append(ptZn_2[ptZn_2.length()-1]);	
	}
	if (ptZn1Hide.length() > 0)
	{
		//ptDim0.append(ptZn1Hide[ptZn1Hide.length()-1]);	
		ptDim3.append(ptZn1Hide[ptZn1Hide.length()-1]);
		ptDim4.append(ptZn1Hide[ptZn1Hide.length()-1]);
	}	
	if (ptExtr.length() > 0)
	{
		ptDim0.append(ptExtr[0]);
		ptDim1.append(ptExtr[0]);
		ptDim3.append(ptExtr[0]);		
		ptDim4.append(ptExtr[0]);
		ptHorRef = ptExtr[ptExtr.length()-1];	
	}	

// make up a dimline
	double dDimTxtH = dpSect.textHeightForStyle("O", sDimStyle) * 2;
	DimLine dl0(ptSectLocation - vxSect * dDimTxtH * 2, vySect, -vxSect);	
	DimLine dl1(ptSectLocation - vxSect * dDimTxtH * 3.5, vySect, -vxSect);
	DimLine dl2(ptSectLocation - vxSect * dDimTxtH * 5, vySect, -vxSect);
	DimLine dl3(ptSectLocation - vxSect * dDimTxtH * 6.5, vySect, -vxSect);
	DimLine dl4(ptSectLocation - vxSect * dDimTxtH * 8, vySect, -vxSect);

	DimLine dlHead(ptSectLocation + vxSect * dDimTxtH * 3, vySect, -vxSect);
	
	DimLine dlH0(ptHorRef  + vySect *  2 * dDimTxtH , vxSect, vySect);
	DimLine dlH1(ptHorRef  + vySect *  5 * dDimTxtH , vxSect, vySect);
					
//the dimlines
	Dim dim0= Dim(dl0,  ptDim0, "<>",  "<>",nDispDelta,nDispChain);	
	Dim dim1= Dim(dl1,  ptDim1, "<>",  "<>",nDispDelta,nDispChain);	
	Dim dim2= Dim(dl2,  ptDim2, "<>",  "<>",nDispDelta,nDispChain);	
	Dim dim3= Dim(dl3,  ptDim3, "<>",  "<>",nDispDelta,nDispChain);	
	Dim dim4= Dim(dl4,  ptDim4, "<>",  "<>",nDispDelta,nDispChain);	

	ptZn1_Head.append(ptOrgSect);
	Dim dimHead= Dim(dlHead,  ptZn1_Head, "<>",  "<>",nDispDelta,_kDimPerp);
	dimHead.setReadDirection(vRead);
		
		
	Dim dimH0= Dim(dlH0,  ptZn0 , "<>",  "<>",nDispDelta,nDispChain);	
	for (int i = 0; i < ptZn1.length(); i++) dimH0.append(ptZn1[i]);
	for (int i = 0; i < ptZn_1.length(); i++) dimH0.append(ptZn_1[i]);
	for (int i = 0; i < ptZn_2.length(); i++) dimH0.append(ptZn_2[i]);	
	Dim dimH1= Dim(dlH1,  ptExtr, "<>",  "<>",nDispDelta,nDispChain);
		
	if (ptDim0.length() > 0) dpSect.draw(dim0);		
	if (ptDim1.length() > 0) dpSect.draw(dim1);
	if (ptDim2.length() > 0) dpSect.draw(dim2);
	if (ptDim3.length() > 0) dpSect.draw(dim3);
//	if (ptDim4.length() > 0) dpSect.draw(dim4);

	if (ptZn1_Head.length() > 0) dpSect.draw(dimHead);
	
	if (ptDim0.length() > 0) dpSect.draw(dimH0);
	if (ptExtr.length() > 0) dpSect.draw(dimH1);

	
// create an oversized frame zone pp

	PLine plZn0(vzSect);
	plZn0.createRectangle(LineSeg(ptOrgSect-vySect * U(1000),ptOrgSect+vySect * U(10000) - nViewDir * vxSect * el.dBeamWidth()), vxSect, vySect);
	PlaneProfile ppZn0(plZn0);			ppZn0.vis(3);

	ppShadow.vis(2);	
	// identify insulation
	ppShadow.intersectWith(ppZn0);
	ppShadow.subtractProfile(ppIns);
	ppShadow.vis(3);
	PLine plIns[0];
	plIns = ppShadow.allRings();
	
	// append extra insulation rings
	plIns.append(plExtraIns);
	
	dpSect.color(nColorInsul);
	for (int n = 0; n < plIns.length(); n++)
	{	
		plIns[n].vis(n);
		// all vertices must be on or inside the ring
		Point3d pt[] = plIns[n].vertexPoints(TRUE);
		int bInsOk = TRUE;
		for (int p = 0; p < pt.length(); p++)
			if (ppIns.pointInProfile(pt[p])== 1)
			{
				bInsOk = FALSE;
				break;
			}
		if (bInsOk)
		{
			// declare pp of single ring
			PlaneProfile ppSingle(CoordSys(ptOrgSect,vxSect, vySect, vzSect));
			plIns[n].projectPointsToPlane(Plane(ptOrgSect,vzSect), vzSect);
			ppSingle.joinRing(plIns[n],_kAdd);						
			LineSeg ls = ppSingle.extentInDir(vxSect);
			
			
			// get extremes and project to most left location
			Point3d ptPl[] = plIns[n].vertexPoints(TRUE);
			Plane pn(ptOrgSect - vxSect * el.dBeamWidth(), vxSect);
			ptPl = pn.projectPoints(ptPl);
			ptPl = Line(ptOrgSect, vySect).orderPoints(ptPl);
			
			Point3d ptInsRef;
			if (ptPl.length() > 0)
			{
				ptInsRef = ptPl[0];	
				
			}
			ptInsRef = plIns[n].closestPointTo(ptInsRef);			ptInsRef.vis(222);
			//csSect.vis(222);

			double dWidth = abs(vxSect.dotProduct(ls.ptStart()-ls.ptEnd()));
			double dHeight = abs(vySect.dotProduct(ls.ptStart()-ls.ptEnd()));
			if (dWidth < U(0.1) || dHeight < U(0.1))
				continue;
			ppSingle.vis(3);
			//Point3d ptInsRef = ptOrgSect - vxSect * el.dBeamWidth() - vySect * vySect.dotProduct(ls.ptEnd()- ptOrgSect);
			ptInsRef.vis(3);
		// the standard path of the insulation, pts given for single segments
			Point3d pts[0];
			pts.append(ptInsRef);
			pts.append(ptInsRef  + vxSect * .0628 * dWidth + vySect * .1515 * dWidth);
			pts.append(ptInsRef  + vxSect * .2143 * dWidth + vySect * .2143 * dWidth);

			pts.append(ptInsRef  + vxSect * .2143 * dWidth + vySect * .2143 * dWidth);
			pts.append(ptInsRef  + vxSect * .3622 * dWidth + vySect * .1741 * dWidth);
			pts.append(ptInsRef  + vxSect * .5 * dWidth + vySect * .1072 * dWidth);

			pts.append(ptInsRef  + vxSect * .5 * dWidth + vySect * .1072 * dWidth);
			pts.append(ptInsRef  + vxSect * .6378 * dWidth + vySect * .0402 * dWidth);
			pts.append(ptInsRef  + vxSect * .7857 * dWidth);

			pts.append(ptInsRef  + vxSect * .7857 * dWidth);
			pts.append(ptInsRef  + vxSect * .9372 * dWidth + vySect * .0628 * dWidth);
			pts.append(ptInsRef  + vxSect * dWidth + vySect * .2143 * dWidth);

			pts.append(ptInsRef  + vxSect * dWidth + vySect * .2143 * dWidth);
			pts.append(ptInsRef  + vxSect * .9372 * dWidth + vySect * .3659 * dWidth);
			pts.append(ptInsRef  + vxSect * .7857 * dWidth + vySect * .4286 * dWidth);

			pts.append(ptInsRef  + vxSect * .7857 * dWidth + vySect * .4286 * dWidth);	
			pts.append(ptInsRef  + vxSect * .6378 * dWidth + vySect * .3884 * dWidth);
			pts.append(ptInsRef  + vxSect * .5 * dWidth + vySect * .3215 * dWidth);

			pts.append(ptInsRef  + vxSect * .5 * dWidth + vySect * .3215 * dWidth);
			pts.append(ptInsRef  + vxSect * .3622 * dWidth + vySect * .2545 * dWidth);
			pts.append(ptInsRef  + vxSect * .2143 * dWidth + vySect * .2141 * dWidth);

			pts.append(ptInsRef  + vxSect * .2143 * dWidth + vySect * .2141 * dWidth);
			pts.append(ptInsRef  + vxSect * .0628 * dWidth + vySect * .2771 * dWidth);
			pts.append(ptInsRef  + vySect * .4288 * dWidth);

			
			//Display dp(nColor);
			int bOk = TRUE;
			while (vySect.dotProduct(pts[0] - (ptInsRef  + vySect * dHeight)) < 0)
			{
				for (int i = 0; i < pts.length(); i++)
				{
					PLine pl(vzSect);
					pl.addVertex(pts[i]);	
					pl.addVertex(pts[i+2],pts[i+1] );
					// one of the points is outside
					if (ppSingle.pointInProfile(pts[i]) == 1 ||
						ppSingle.pointInProfile(pts[i+1]) == 1 || 
						ppSingle.pointInProfile(pts[i+2]) == 1)
					{
						pl.convertToLineApprox(dWidth/20);
						Point3d ptX[] = pl.vertexPoints(TRUE);
						for (int p = 0; p < ptX.length()-1; p++)
						{
							Vector3d vxSectP = ptX[p+1]-ptX[p];
							vxSectP.normalize();
							PLine pl2(vz);
							pl2.addVertex(ptX[p]);
							pl2.addVertex(ptX[p+1])	;	
											
							// both valid
							if (ppSingle.pointInProfile(ptX[p]) != 1 && ppSingle.pointInProfile(ptX[p+1]) != 1)
								dpSect.draw(pl2);	
							else
							{
								bOk = FALSE;
								int nIndexBackwards =0;
								Point3d ptInt[] = plIns[n].intersectPoints(ptX[p], vxSectP);
								for(int x = 0; x < ptInt.length();x++)
								{
									if (vxSectP.dotProduct(ptInt[x] - ptX[p])>0 && pl2.isOn(ptInt[x]) && (ppSingle.pointInProfile(ptX[p])!=1))
										dpSect.draw(PLine(ptX[p],ptInt[x]));
									else if (vxSectP.dotProduct(ptInt[x] - ptX[p+1])<0 && plIns[n].isOn(ptInt[x]) && ppSingle.pointInProfile(ptX[p+1])!=1)
									{
										ptInt = Line(ptX[p+1], -vxSectP).orderPoints(ptInt);
										for(int y = 0; y < ptInt.length();y++)
											if (vxSectP.dotProduct(ptInt[y] - ptX[p+1])<0)
											{
												dpSect.draw(PLine(ptX[p+1],ptInt[y]));
												break;
											}
										break;
									}
								}	
							}
						}			
					}
					else
						bOk = TRUE;
					if (bOk)
						dpSect.draw(pl);
					i = i+2;
				}
				for (int i = 0; i < pts.length(); i++)
					pts[i].transformBy(vySect * .4288 * dWidth);
			}

			
		}
	}

	
	








#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0$`:P!K``#_VP!#``@&!@<&!0@'!P<)"0@*#!0-#`L+
M#!D2$P\4'1H?'AT:'!P@)"XG("(L(QP<*#<I+#`Q-#0T'R<Y/3@R/"XS-#+_
MVP!#`0D)"0P+#!@-#1@R(1PA,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R
M,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C+_P``1"`$L`8`#`2(``A$!`Q$!_\0`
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
M@`HHHH`****`"D)`(!(!/`]Z6JEY_P`?6G_]?!_]%/2;L)NQ;HHHIC"BBB@`
MHHHH`*YWQ$B2:G8!U5AY,W!&>\==%7/Z_P#\A2P_ZXS?^A1TT",W[/!_SQC_
M`.^12?9X/^>,?_?(J6J%UK%G9O=K<.R&U@%P^5ZH<\CUY4C'KCUJBBU]G@_Y
MXQ_]\BE^SP?\\8_^^16:_B*RCC661+A(G\SRW:/B0H"6`[YPK8SC..,TRZ\0
M10P7Y$4\<EG'OF+1AQ#E2REE#`D8YX/XCL!H:GV>#_GC'_WR*/L\'_/&/_OD
M5GQZ_9NK-F1HT;RWF"83>%W%1DYZ?AGC.:GL-5AU#RS'%-&)8A-'YJ;=Z>HY
M]QU]10&A>@@@WM^YCSQ_"*EAAA*EO*CY)_@%5WNH+."6XNKB*"%2`9)7"J#T
MZFIT;%D&4@@C@]1S4DVZG54444@"BBB@`HIDDJ0J&<X!95SCN2`/U(I]`!11
M10`4444`%%%%`!113$E21I%4Y,;;6&.AP#_(B@!]%%%`!1110`4444`%%%%`
M!1110`4444`%%4I;\M*T%E&MS.IP_P`^U(_9FP<'V`)Z<`<TNF7$US9;[@QF
M5998V,:E5.R1ER`2<?=]:`+E%1S3Q6Z!Y7V@G`XSG_(R?H":B:_MEE,>]B1@
M%EC8J,@$98#`X([]Z5T)M(LU4O/^/K3_`/KX/_HIZMUSFK6NK/J%B4N8\F3$
M;(C*J,$<DLOF<\8]<X(X[J;LB9MI;&^LZ/,\2[BR8W?*<#\>E1:@'.GW'ER&
M-A&QW+U'';T/O2V5N]M:K%)(LC#)+A=NXDY)(R>2>:DGB\ZWDBSC>A7..F13
MU:'JT,O':.U9E?R^1E^/E7(R>>.!D\U366"VO[2*"9Y/M(.0T[2#;M+!ADGT
MQ[Y/I6DX8HP0@-C@D9`/TJG;VL@G\V6.WC`+,$B&=SGJY/'.,CIW/)S2:U%)
M.^A&D!OUFF:::-O,=(_+E90@4E>@.#R">1WQT%7+:1I8%9P`XRKA>FX'!Q[9
M!J`P74)D2V,0CD8L"^<QD\G`_BR23R1U]*FCA:"."*)AY2#:V\98C''/KG%"
M!:$%WY@OK`B5E0RE2B\!OW;GGUZ#C\>>,9NO#=JM@/\`IA-_Z%%6S-!YLMN^
M['DR%\8Z_*RX_P#'OTK'US_D*V/_`%PG_P#0HJJ*U*6EREY?O6/J_AV/5KZQ
MN3<&+[.W[Q57/G)N5MAYZ;D4]^_K6W7->(=!GU"X>\E\37^F6448S';2")5Q
MG+%OQ[^E6.Y&G@Y(YI"C:<D;"4*Z:<HG^=6'S2;N<;NP!.!SUR[7/"DNM37)
M:[M$26,HCFR#3194@A9`P^4DY((/&1D9XYJ#7M=M?AT;B2YD>:YO1:V5W,N)
M#`Q`$A'<_>P?H>:DODU3P/K6FR+KE_J=K=^:DL%])OP53<"I/2@1TD?A62,2
M0+?J;*1S,8C!\PD*;<AMWW<_-C&<]\5I6>E?9!9_OM_V:U^S_<QN^[SUX^[T
M]Z\UC?Q!<^"7\;'Q'>K=AFE2T1L6X59"FTIT/0_YYJ35_$KZAJEJ-9UJ_P!!
MT^73X;FV>Q#CSG=5+9*@DX)(QTX_,'<U_B#<ZF?"VH0R:9$EEYJ8N1=98@.,
M?)M[_7BNJT:YU6>*WBO=,AM81$I21+OS"Y`'&-HQQSUKD?";KXQ\-:KI5_>S
MWUI#>*L5R1LDD3AAN]^/K7HL<:QM%$H.V-,#/Y5BH-3<KG5.O"5"-/EU3??K
M;S\CJ***@O$G>W/V>1DD!S\NW)'IR"!5LY63T54^QS_]!*Z_[YB_^(JT@*HJ
MEBQ`P6.,GWXI)B3*NI?\>J?]?$/_`*-6K=4M4D2.TC+NJ@W$(!8X_P"6BU=H
MZB^T%%%%,H***9%(LL22+G:ZAAGT-`#Z*HBVNVGEW7TZIG*;%CP`>W*D\5/#
M!)$Q+W4TP(Z2!`!_WRHI7$GY$]5+/_CZU#_KX'_HI*MU2L75[K4=K!L7(!P<
MX/EIQ0]T)[HNT444R@HHHH`****`"BBB@`HJ*XN8+2+S;B5(TSC+'&3V`]3[
M559[R]P(5-K;L,F5_P#6L/0+_#QW;D<C;WH`GN;V&V(0YDF(^6&,9=O3CL/<
MX`[D5`+:ZO"&O6$40Z6T39#?[[8Y_P!T8'4'<*LVUK#:1E($V@G<Q))9CZDG
MDG@<FIJ`&QQI$@2-%1%X"J,`51T;_CQD_P"ONY_]'/6A6?HW_'C)_P!?=S_Z
M.>@"6Y25;J&YBC\W8CH4#`'YBIR,\?P_K^!H16EW!HSZ9]FW.Z.OFHRB,;LG
MN=V!GT[5HW<UU"8S;VZ3*QVL6D*E<XP<!3D>OI^>&B34,C-M;`=R+AC_`.R5
M#2N9M*Y;JI>?\?6G_P#7P?\`T4]6ZI7LB+>Z;&74.T[%5)Y.(GS@54MBI;%V
MBBBF4%%%%`!1110`5A:S_P`A>Q_ZX3_^A15NUAZS_P`A>Q_ZX3_^A14"97P/
M05P_B[P=KGB74@4U>!-,3:4LI(VVD@<EMN-W/K7=8HQ3N+4Y&3POJFK:!<Z9
MK6H6S,"CV<MI!Y?D,O0X[CIQZ9J&+PAJNI:M:WGB75H;R*T5Q#;V\'EJ2PP2
MQ^G^1W["66*",R32)&BC)9C@"L2;QKX<@?:^JQ9_V59OY`T"U.;'P]U6/3'T
M"+7P/#[R;C$;<&95W;MH;IU[_IVK=U?0-3FM[*RT>\LK6SMXA%BXM1.P`P`5
MSQT%6+?QGX=N91''JL(<]`X9/_0@*VXW2:,21.KH>C*<@T!J8/AKP[#X=T]X
MHYY)Y[BX,L\\@P9'/7@=![5OJ/WKGTP*B0?<&<_.:ES@.?3_``H*.DHHJM?*
M&B3?&9(0^94"[MRX/;OSCBI8-V+!S@X(![$C-,@65;>-9W5Y0H#LB[03Z@9.
M*@$'V5`]E"HC/+0`;,^Z^A]C@'VZTFF'=9EL,`TTK`,I!P9&(X/(I7U%?6QF
MZ[IDUQY4ZWCD"1$\IT0KAI$Z?*?3OG-:UG;R6L"QR74UP0`-\NW/`]@/UJ#5
M[B&"TC,LJIFXAQN.,XD4G\AS5^DDN9L2BE-L****LL*@L?\`D'VW_7)?Y"I9
M)$BC,DCJB+R68X`_&J^FR)+IEJ\;!E,2\@^V#2ZBZEJH\2_:`V]?)VXV[>=V
M>N<],=L50MK2)Y9?/MRMV)783F/YMNX[2'QZ8&/08(Q4R-/_`&C&DR=(GQ(O
MW6&4Z^A]OR[X5Q7+,T;RH%2>2$YSN0*2?;Y@:P=%T>:TOKEC?2'R62([40>:
M`B$;OE^O?C)YY-=%5#3KB&>[U$12HY6X&0K9Q^[3_`TI)-HF44Y)LOT4459H
M%%!&01G'O6#+8WG]O1[;MMKAI1+N&]578"F-N"#D\9QD@XRHS,G8F4K=#>HI
M%!50"Q8CN<9/Y4M44%%%%`&'_9TUSK%[=+?W,;)((XP/+(C'EH3MW(V,D\X/
M/'H*T=-:5K+]]*TLBR2(78`$@.P&<`#H!VIMJI-U?D.P_?C@8_YYI[4[31BU
M?G/[^;G_`+:-4J]QENBBBJ$%9^C?\>,G_7W<_P#HYZT*HZ6OEPW"`D@7,Q&?
M=RQ_4FDW9V%?6Q>HHHIC"N>U;29[B]M<7TNV64+DJF8RJ2,"/EZC/'H1GZ=#
M52\_X^M/_P"O@_\`HIZF:36I$XIK4+$S(AM[F66:>/[TK(`''J"`!^';GKUH
MU-&DTVY596C_`';99/O8P>A[?7_]=6Z9-&)H)(B<!U*Y],BG;2P[:6%DCCFC
M,<J*Z-U5AD'\*H1V5FNIKY%K#$UNN\M'&%R6R`,CVW9'NM:-100"$/R6=V+N
MQ[G_`.L``/8"AJX-794O+6`+-/.@FE8@0<`.AP`%5NQW9.>V<]JNQ!UB02L&
MD"@,P&`3W-4S:WIN6F^U6YY(0-;L=B^GW^OJ>_L.*M[9OW69$X_UF$^]QVYX
MYY[TEN"WO8J7B/\`VCI\GFN%$K+Y8.`?W;\GUZ"J6L?\A>Q_ZX3_`/H45:\L
M`ED@<D@Q.7'O\I7_`-FK(UC_`)"]C_UPG_\`0HJ:6XTK7(JY[Q?XC'AW2?,B
M"M=S'9"K=`>['V%=#7EWQ5+?VEIRCIY+_P`Q5)78-Z'&_P#$TUJY+;;J^G8Y
M.`7/U/H*T4\!>(Y!N&G$9_ONH_3-=QX(UC1-+\+V\<]_:P7#EFE5G`;.3C/X
M8KH?^$L\/_\`08L_^_HJFV2DCR6?P)XDAC)&G,WKY;*3^`K/LKS6?#&HJT7V
MBTE!R8Y5(5Q[J>HKVL^+/#X_YB]I_P!_!7$?$C5=*U;3K$6-[!<2QS-GRV!(
M4KS^H%";>X-);'8^&-<C\0:9#>(H20,RRIG[K#'3VYS^-;#9,3#^\^/UQ7!?
M"H$6%\,\>=GG_=%=ZIW+'[DFD]RDSIZ@N[H6D!E,4DB@@$)C@>IR0`/4U/2$
M!@00"#P0>]2P95^V3_\`0-NO^^HO_BZM(2R*Q4J2,E3C(]N*6BDD"1C:WIJW
M"Q3I<3Q2K+&@*R'&&D3/'X`C'?UK1BMEL[8QVJDE4VQI)*Q'`X&3G`]\?G3-
M2_X]4_Z^(?\`T:M6G=8T9W8*JC)8G``]:5E=LE12DV8USJ.HBPNLVMO!<)"[
M;3<'(P"<K\F&_#\<5K0M,R$SQQHV>`CEACZD"JD][I-S$8I[NRD0]5:52/YU
M;AN(;E"\$T<J@X+(P89].*2WW".^]R&]L8[Z/8\DT9RI#12%<$$$''3J/2J^
MC6*6MC"_F2R2R('=FD)!)`'3.,```>P')/-:506/_(/MO^N2_P`A3LKW'RKF
MN0C4'::6)+&Y9HS@\H,CL1E@<'U]CZ5-#/)*Q#VLT(`ZR%"#_P!\L:FP,DX&
M3QFEIV8TGW&2QK*A1BX!_N.5/YCFL/1=%CL[FZ!N)Y5@98807*[5$:=<'DG"
MCT^48`YK?JI9_P#'UJ'_`%\#_P!%)2E%-IDRBFTV6Z***HL*J28_M:WY.?(E
MXQ_M1U;JI)_R&+;_`*]Y?_0HZ3)EL6Z***904444`9\`A^V7^^+<WGCGRR?^
M6:=\56LD`B>1C(J^?,(H4=@7/F-R1_3H!R?:W;&07=_M1"//')8C_EFGM5>P
M/[N;RS^^,\PDD)R(AYC'']<>^36-E=Z?A_5R[76I+Y)&Z(32F4\R.)6VQ#VR
M>OIGZFEVH0'#3BW3A?WKEI3[<]/Y]>G5WR>6H"E;53\J]6F;KWYQGGGDGV^\
M[,@D#L`URP^2//$8]3_4_@*?*A<J[%:[$D-G<-F4W#1LRHLS8C`!Y)S^M2Z3
ML,-P4!`-Q)]Y2#U[YYJ*]XTZ["S801N9IR<%C@C:/3T/IT'/(GTLN8[C>JJW
MVB3(4Y'7Z"E9<Z^9G))25B]1116Q054O/^/K3_\`KX/_`**>K=5+S_CZT_\`
MZ^#_`.BGI/8F6Q;HHHIE!1110`4444`%8FL#_B;6)_Z83?\`H45;=8FL?\A6
MR_ZX3?\`H4=`$-<+XY\+ZIKVH6LMC'&T<414[G"D'/O7=5F:IX@TO1B%OKM(
MW(R$P2Q'T%-"9Y=_PKKQ%C_4P9_Z["FGX<>(N,06X_[;"NMN/B?IJ$BWLKF7
M'=B$']:P;[XF:K<`K9VT%L#QN)+M^O%5[Q-D4&^'7B`*28;<`>LX_.LF]\/S
MZ=G[3=V`/=$N`S?D,TE_K6J:HI^V7\TJ>A;"G\!Q6EH?@K4];M5NH/)CMV)`
MDE?&<'!X`)I^HO0ZKX7'%A?GTD'X<"N\C'*>R?S_`/U5SGA/P[-X<M;N*::.
M5I&W?("`.!ZUTGW`Q`SM&/RJ66MCI:***D84444`5-2_X]4_Z^(?_1JU:(#`
M@@$'@@]ZJZE_QZI_U\0_^C5JW2ZBZD<$*V\0B0G:"2`>P)S@>PZ`>@%2444Q
ME+4K.:\@V0W+Q<KE!MVN-P)!RIZC(].:JZ'8SVUC`9+N0H5#+"`FQ1M'&=H/
MOVZXY[Z]06/_`"#[;_KDO\A4\JYKD.*YKD]%%%46%5+/_CZU#_KX'_HI*MU4
ML_\`CZU#_KX'_HI*3Z">Z+=%%%,854D_Y#%M_P!>\O\`Z%'5NJDG_(8MO^O>
M7_T*.D]B9;%NBBBF4%%%%`%&V1FN[\B5U_?C@`?\\T]JSHR88"D]Q<>5)<S%
M5A16)_>-P5"EB,GG&>^<#-7X!#]LO]\6YO/'/ED_\LT[XIVEQ0I;R/$=V^:7
M+>G[QOE]L<C'U[YK-)-N_P"8IIM)(JQ.UW='RI[D2JIP)O+7:/79C<,Y'4#C
MTJTFGRB)U>_G+R<NZ!%)^G&1Z=>*MRPQSJ%D0,`<CU!]0>Q]Q5$W,D0*VA:\
MP>%/;V\SIQ[Y-7[.+V_,SUC\3_KT(=5LVCTJ9UNG"P0L51@@0`#V7C@''I5G
M2U*QW`+LY^T2<MC/7VJM?R3SV=S!=PB")HF'#[Q)E3\N>,?ES4^D",07'E)L
M3[0^!LV]_2LFE&HD2G>H:%%%%;&X54O/^/K3_P#KX/\`Z*>K=5+S_CZT_P#Z
M^#_Z*>D]B9;%NBBBF4%%%%`!1110`5BZL"VK60'_`#PF_P#0HZVJR-3_`.0Q
M9?\`7O-_Z%%0!7\MO2O-_B/H^HW>I6]Q;V4TT*0[6:-=V#GT%>GT4T[":N?-
MP(CD`E0L`?F3.TFNFTG7O#EK(IN?#@8]Y/.,I^NUN*]<OM$TS4E(O+&"7/<I
MS^?6N>N?AKH$P/DK<6Y[;),C_P`>S5<R%9G`^,-8TW6+JSDTQ"D<<15E\O;@
MYXKT#X?_`#>$+4*02&DR`?\`;-<YJ'PPNXE+6%U'<^B2C8?SZ?RKGGTC7]`E
M\SR+NV_Z:0DX_,4]&K(6J=SV-QB1^H.#_2I3T"_WG&*Y#P/J=YJ=G=->7#3/
M'(J@L!D#CO77IRZYZ`LW]*AZ%'14444AA1110!4U+_CU3_KXA_\`1JU;JIJ7
M_'JG_7Q#_P"C5JW2ZBZA1113&%06/_(/MO\`KDO\A4]06/\`R#[;_KDO\A2Z
MBZD]%%%,854L_P#CZU#_`*^!_P"BDJW52S_X^M0_Z^!_Z*2D^@GNBW1113&%
M5)/^0Q;?]>\O_H4=6ZJ2?\ABV_Z]Y?\`T*.D]B9;%NBBBF4%%%%`%&V,@N[_
M`&HA'GCDL1_RS3VJG8I<RI(;21(-MS-YC.I='/F-D`<?F".>H/:Y;(S7=^1*
MZ_OQP`/^>:>U&GW2LC12'9)YTJJ&(_>`.W(]??T_4S&]W_P"9I.R&>5<IN^V
M9NHSU\O@#U_=]Q[98\=.:NPRQ2QYA92J_*0/X3Z$=C[4PW<666-O.D4X*1_,
M0?0]A^.*@EM)KL[I7$'H8?\`6#_@?],?C6F^Y"T^'7^NXFM%1HE[N7>3"^U<
MX+-@X`/8Y[]J72RYCN-ZJK?:),A3D=?H*@O[7[+9S3QM+*%B8,LC%R!@Y9<\
M@_3J!TSBI]+4K'<`NSG[1)RV,]?:L9?Q$2K^UU+U%%%:&X54O/\`CZT__KX/
M_HIZMU4O/^/K3_\`KX/_`**>D]B9;%NBBBF4%%%%`!1110`5D:E_R%K/_KA-
M_P"A1UKUD:E_R%K/_KA-_P"A1T`)7FGQ#UZ\BU6+3[6>6&.)!(QC8KECTR1Z
M?UKTNO,?B-I<R:M%J"J6AFC",W96'K]13CN)['8^$7U*;P_!<:G<F:68;T)4
M`A#TR>Y[UNUPOA+QC9IIL.GZC((9(5"1R'[K*.F3V-=>NJ:>XRM];,/:5?\`
M&AH$6ZXWXB->PZ5!+;7$L<1<QRHC8#`C@G\OUKII-6TZ)2SW]LH'K*O^-<)X
MV\16NIQ0Z?92>9&C^9)(!\I(&`!Z]?Y4+<'L2_#RX9K2Z@8#,3K@]\'L?7H?
MSKN$SY;-T.T#/N37%>`H&CM[FX((21@%+<;MH/\`C7;H#^[`P1GGZ`4V"V.@
MHHHJ1A1110!4U+_CU3_KXA_]&K5NJFI?\>J?]?$/_HU:MTNHNH4444QA4%C_
M`,@^V_ZY+_(5/4%C_P`@^V_ZY+_(4NHNI/1113&%5+/_`(^M0_Z^!_Z*2K=5
M+/\`X^M0_P"O@?\`HI*3Z">Z+=%%%,854D_Y#%M_U[R_^A1U;JI)_P`ABV_Z
M]Y?_`$*.D]B9;%NBBBF4%%%%`&?`(?ME_OBW-YXY\LG_`)9IWQ3+&RCD@<W$
M<<B^=*8T9<A%+MV/?_\`5]9;8R"[O]J(1YXY+$?\LT]JK6-Q/$'18VN`9YBR
MJXS%^\;`R<9'MD8^G2(+WG;\K?B*>ROL718I$!]E9K?'14^Y]-G0#Z8/O227
MAM(B]XJJH./,0_*?P/.?89^IJ);JXD;9.GV/<<*3ARWT;[H/L<U:BM88G\P)
MF3&#(W+'\3_*M?4S6OP:?UV_X8H:A=I>:?=6UNSAW@8L64H50@_,,X)]B.AJ
M72!&(+CRDV)]H?`V;>_I2ZR%&D74K-L\F)Y`V,XPI_ID?0TNEES'<;U56^T2
M9"G(Z_05A+^(B5?VNI>HHHK4W"JEY_Q]:?\`]?!_]%/5NJEY_P`?6G_]?!_]
M%/2>Q,MBW1113*"BBB@`HHHH`*R-2_Y"UG_UPF_]"CK7K*U$;M7LQ_TPF_\`
M0HZ`&5%<6\-W;R6\\:R12#:RL."*L>7[T>7[T"NCS+5/A[>P2/)ITBSQ9^6-
MCM<#TYX-8%QH.I6/-U:-&!SDD5ZQX@U-=&TF2YZR'Y(QCJQZ?XUY7%!?:U?$
M1K)<W+\]<_CDU:N2[%%+9I&VKMR>[,%'YFNI\.>$H]0E$M[<P&)?^6,$P=FY
M[XZ"H!X-ULC_`(\L#T,B\_K5.XTW4]#G226*6U<\JZMC./0BCT`].FA2!K>*
M*-5C5"JJ.`.E3KD@XZXVCZDUSV@ZU)J]G'Y^#<0-M=@/O`]#]>#71)C"[C]W
MYB?PQ4E&_1112&%%%%`%34O^/5/^OB'_`-&K5NJFI?\`'JG_`%\0_P#HU:MT
MNHNH4444QA4%C_R#[;_KDO\`(5/4%C_R#[;_`*Y+_(4NHNI/1113&%5+/_CZ
MU#_KX'_HI*MU4L_^/K4/^O@?^BDI/H)[HMT444QA523_`)#%M_U[R_\`H4=6
MZJ2?\ABV_P"O>7_T*.D]B9;%NBBBF4%%%%`%*U4FZOR'8?OQP,?\\T]J-+,/
MV:40YXN)@^>N[S&SG^?TQ3+<Q?;+_=&2?/'/ED_\LT]JKV=H;J)G#2VJK/-M
M,?R,_P"\;KD=/05,6FVK_B*=U9I&K*8Q$_FE?+P=V_ICWJB!,5(T\,B=C,3Y
M?X`_-CV&!Z4Y+)[9_,5VNN<D3G+C_=/0?3]15F.ZB<A23')G&R0;6S_7ZC(K
M38S^+?3^NYGZ@MPMI)]L>.2+8<&-2@WX.,@D\9QCGKCCO5C3`5CN06+'[1)R
M<>M-UJ3&DW<2[3++"ZHIYR2IY(]!U-&DE##<>6I5?M#X!4KW]#6$OXB)2M5L
M:%%5;RT-T8B)I4*-R$D9`P.,YVD'IT]Z0:=`I!#W.1SS=2'_`-FK34VN[ENJ
MEY_Q]:?_`-?!_P#13U;JI>?\?6G_`/7P?_13T/84MBW1113*"BBB@`HHHH`*
MR[__`)#%G_U[S?\`H45:E9=]_P`ABS_Z]YO_`$**@&/Q7+WWC:SL+Z:TDM+A
MFB<JQ&,<=QS74UR^I>"[?4M2FNVNWC\T@E%08'`']*:\R6C#\0>)[#7-+-JL
M%Q'(&#JS!2!CUYK-\,:VNAW,S/`98Y5`.WA@1Z5OW7@BRLK*:XDOIMD2%V^0
M<UE:/I&EZS*($NKJ*XQG8R`C`]Q5:!8WO^$\L?\`GTN/_'?\:Q/$OB.#7+.&
MWBMY(]DF\ER/0C''UJ'7M(L-&E6".YFFN"-Q7``0>_O6/'Y8<&0,4[[3@_K0
MK!8Z;PC#&EM(X?+O,%9<=!@X/ZFNS1"0`1@MU[\=:YK0[6TAM(IK.9IDEE^8
M2+AD('3CZUTZ+D<<%^./U_2I8T;E%%0W,LD,)>.$RD'E0<8'<]"3]!S2&]":
MBLUKZX=[4P+;.DLI1B)B>B,<?=X.0*T5SM&X`-CD`Y%)-,2DGL5=2_X]4_Z^
M(?\`T:M6ZJ:E_P`>J?\`7Q#_`.C5JT2%!)(`'))[4=0ZBT5!#>07#E(Y,MC(
M!!&X>HSU'N.*E#J9#&#\R@$CV.<?R-.X73'5!8_\@^V_ZY+_`"%3U!8_\@^V
M_P"N2_R%+J'4?-<0VR!YYHXE)P&=@HSZ<TZ.1)8Q)&ZNC<AE.0?QK-MY+:SE
ME>[00W#2/F>1,!D+$J/,Z=,<9[=*FMS!+>F:VCPK(?,D$942'(VG./FXW<C/
M7WI*1*D7JJ6?_'UJ'_7P/_125;JI9_\`'UJ'_7P/_124WT*>Z&REI]0:V:9X
MXUB5PL9VF3)8'GKQA>F.ON*22'[$8W@DF8M(J&-Y&D#`D`GYLD8&3QCIS[.N
M&@FF>WGA#I$@F9WQA<[@".^>#SVJ*!$MWCG>VV>80HDDE,DBYZ*2W3GC`.,G
M\:DAFC523_D,6W_7O+_Z%'5NJDG_`"&+;_KWE_\`0HZI[%2V+=%%%,H****`
M*-L9!=W^U$(\\<EB/^6:>U0VE^MO`WVUTCW3RA'SP1YC<>Q'_P!?U`FMD9KN
M_(E=?WXX`'_/-/:C3(!%%(QD\UVFE^<]AYC<?A_.IC>[O^@I=+;CTU"*X!^R
M?OV!P<<*/J?\,GVH>R%RA%X[2ANL8)5![8'7\<_ATJ:6VAG(:2,%AT<<,OT(
MY%56NY(6:)"+QU/1.''LV!M!]R5'Y5IZ&;T^/^OE_P`.0W]E;V.GW4]E;PPL
M(F,@C0)YBA3P?<#IGZ9`)J?2RYCN-ZJK?:),A3D=?H*K7\TEW8W-O-;26T;Q
M.#YK*3(-I)4;20/Q.>#CU%G2U*QW`+LY^T2<MC/7VK&7\5$1M[3W=BU-/%;Q
M^9-*D:=-SL`/S-,G:.6R=Q<&.(IN\Z-APO7(/(Z4V>-_M<-PJ[PBLI0$9^8K
M\PSQQ@_@3]#6U*UD6PO/LB;C+$X:%>-S$'D>_P#.J;>ILV]32JI>?\?6G_\`
M7P?_`$4]6ZJ7G_'UI_\`U\'_`-%/3>P2V+=%%%,H****`"BBB@`K+OO^0Q9_
M]>\W_H45:E9=]_R&+/\`Z]YO_0HJ`)****`,#QBSC0'"_=,BAL>F:P_!]W86
M$=Y)<LL4V,@L>JCL/?-=K=VL5[:R6\RY208/M[UYQ>:0]G.8_M-M,,\%)!G\
M1VIH3*]W))JNIO,5):>3Y0>P)P.*Z+6/#&GZ=HC3Q"3[0F/GW9W'Z=*K:':6
MMO>K<W]W;J$^98PVXENV?I5WQ/?1WUK&EI<121J2S*&P<]N*+@9WAMBKRHV<
M!U;CL><UVRJP'N?E'MZUR7A^%4@+"1/,))*@]!V!]^OYUUT9)"@'YCW]/6A@
MC9J.641!206+':JKU)J2HIXFE52CA)$;<C%<@'!'([\$TF#*EQY/V]94M9I9
M83EGB88!((PP+#)P?0G!]ZO1R)+&LD;!D<!E([@UGQ0:E'<3$&T"2D,9#N)#
M``9V^F%'&[U.3TJ[;0"W@6($L1RS'JS$Y)_$DFI1,;W(=2_X]4_Z^(?_`$:M
M2W4'VFSGM]VWS8V3=C.,C&:BU+_CU3_KXA_]&K5F16:-E1RC$$!@,[3Z\T=1
M]60F-KF$"93'(K95D(RI_O*?\?<'(I(%G^U3/,J@;%4,O1L%CT[=165>I=QZ
M?=1W%_<K)Y#['41[9,*3Q\F0>^/R)P36U#&\2%7GDF.<[G"@CV^4"DG=B3NR
M2H+'_D'VW_7)?Y"IZ@L?^0?;?]<E_D*KJ5U(4NIGM7E_=@^>8D&T\`2;,GGG
MU[5)%YL-P(9)C,K(6#,H##!&<XP#U'8=.]$MA;2[\H5+G+&-V0D^IVD<^]21
M6\<)RFXG&-SN6./J2:5F))DM5+/_`(^M0_Z^!_Z*2K=5+/\`X^M0_P"O@?\`
MHI*;Z#>Z'S6N^4RQN%=DV.&7<KJ,X!'MD]#WYS4<-I.(H8KFX69(B#G806(Z
M%B6.3T/U'X47-O=2743PWDT47W9(U"8Z$[AE2<YP,9Q3X[69)`S7UPX'566/
M!_)0:778FVNQ9JI)_P`ABV_Z]Y?_`$*.K=5)/^0Q;?\`7O+_`.A1TWL.6Q;H
MHHIE!1110!GP"'[9?[XMS>>.?+)_Y9IWQ5;3C,(Y5L501_:)=_F@A5/F-G:.
MN>>>WXYJW;&07=_M1"//')8C_EFGM2Z;.LL,J[0CI-*&3_MHW/N#CK]>X-1"
MRDW^@IZV0Q_M1.+M&,7?[-R"/]K^+\%_'-7(#"85-N8S%_#Y>-OX8I)KB.#`
M=OF;[J#EF^@[U5:VFN'9P!:%NK(<R-Z9QQD>^X5KN9_"]-0US;_85\6SQ"Q7
M;UW8^7'OG&/>DT@1B"X\I-B?:'P-FWOZ5#J$$EM92SR3R7"I$V[S`,K\I&X!
M0!WYXZ=/0V-++F.XWJJM]HDR%.1U^@K"7\1$IWJW?8+D2OJ=LD<[Q#RI&(`!
M#$%,9![<GI@^XJ3SKF%\30B2/IYD.<_BO4#Z$_A3KB>TMI$DN)H8GP50R.%.
M.,XS]!3!JFGL0!?6Q)X`$R\_K5Z7W--$]RW52\_X^M/_`.O@_P#HIZMU4O/^
M/K3_`/KX/_HIZ;V'+8MT444R@HHHH`****`"LR^_Y#%G_P!>\W_H4=:=9E[_
M`,ABT_Z]YO\`T*.@!]%+7.WOB5[.]EM_L@.QB,E^3[T["N6O$LTL.D-Y1(+L
M%)'85Q^GZ3<:E(X@"_(,L6.*V[KQ&+RTD@>RRLBX^_TK(TR_FTN[\U!N!&'3
M/WJ!%W_A%+_&-\/OS2#PG?@_>AZ_WJT#XLD_Y\A_WW35\6R$X^Q#_ON@-`TK
M3I;"26*0HS9&`#701#,2XS\P&3Z"L73;[[=)+(\>T[P>.>I%:\8)A_>8CC'7
MGG/I0,W*KWAN5MRUKL\Q3DAU+9'<#D<^G/\`B+%%)C>I4\O4?^?JU_\``9O_
M`(NK2!@BAR"V.2!@$_2EHI)6$E8J:E_QZI_U\0_^C5JR[K&C.QPJ@DG':JVI
M?\>J?]?$/_HU:MT=1=2H;NUN(1E))8G`(_<.RL.H/2K$<BRKN4.!G'S(5/ZT
M1Q)"I5!@%F;&>Y))_4FGT*_4:OU"H+'_`)!]M_UR7^0J>H+'_D'VW_7)?Y"C
MJ'4C&G6PGEE,,;"3!*E`<-W/X\?EGJ34\=O!"28H8T)X)50*DHHL@22"JEG_
M`,?6H?\`7P/_`$4E6ZJ6?_'UJ'_7P/\`T4E#Z`]T6Z***8PJI)_R&+;_`*]Y
M?_0HZMU4D_Y#%M_U[R_^A1TGL3+8MT444R@HHHH`HVR,UW?D2NO[\<`#_GFG
MM45C9>8C/=`/LGF\M3T`+MR1T)/Z<>]/@$/VR_WQ;F\\<^63_P`LT[XJ+3[E
MHE>+8\H::4H$7E!YC<-G&!QP>_([<Q!^\[?F*=K*^Q92P6W+-:2-"6Y*D;U/
MUSS^1%/-WY*,UU&8@O5E^=#^(&?S`_&HOMLDLHA6,V[$XW3CG/\`L@<-^?YU
M,EG$KB1]TL@Y#R'<0?;LOX`5KZF:_N%/4;N.[TRZAM)5=VA8%T.1&"#R3Z\'
M`]<5-I:E8[@%V<_:).6QGK[4FLHO]EW,^0CPPNZN>PVG(/L1_G(%)I`C$%QY
M2;$^T/@;-O?TK"7\1$J_M=2Y+`DVW>.48,I'4$'-2445J;A52\_X^M/_`.O@
M_P#HIZMU4O/^/K3_`/KX/_HIZ3V)EL6Z***904444`%%%%`!69>_\ABT_P"O
M>;_T*.M.LV\_Y#-I_P!>\W_H45-`/K,NM!LKRZ>XE$F]\9PV!P,5JT50^4Q1
MX:TX?PRY]=]'_",Z=_=E_P"^ZV20!DG%-RS#CY1CJ:0N5&.WAS35&-LO/8/U
MJM>:#86\)90ZDG"AGZFM]0H)V#)[L:H:@=TR1G,A7+%0.!Z4A6*EC:):HPA4
M@DC)8\9XYK0A"*1N8R."=H`]^M0A=L3!SL48!'<^U6H>L@C4`@_>/3'I0,V*
M***0!1110!4U+_CU3_KXA_\`1JU;JIJ7_'JG_7Q#_P"C5JW2ZBZA1113&%06
M/_(/MO\`KDO\A4]06/\`R#[;_KDO\A2ZBZD]%%%,854L_P#CZU#_`*^!_P"B
MDJW52S_X^M0_Z^!_Z*2D^@GNBW1113&%5)/^0Q;?]>\O_H4=6ZJ2?\ABV_Z]
MY?\`T*.D]B9;%NBBBF4%%%%`%&V,@N[_`&HA'GCDL1_RS3VI=,6);>4QX):X
ME+X.?FWG/^%%JI-U?D.P_?C@8_YYI[55L()91(\4KP+]HF#L`"9")&YP>!Z9
MQD^P`-*-[NXI.UK&K(L;QLLJJT9'S!AD8]ZH*\W(L',J?WIR2@^C?>/ZCW%*
MUK.K[Y6-X@/"'Y2/PX5C]0*MPW$4^1&V67[RD$,OID'D5>QG\3UT_,SM1,[V
M<B7:HD)0_P"J;<&;!P&)`P"<8`ZD8)YP;&EES'<;U56^T29"G(Z_04W6W"Z-
M=IA6DDB=(U/\3;3C_'V`)[4[3`5CN06+'[1)R<>M82_B(E*U6Q>HHHK4W"JE
MY_Q]:?\`]?!_]%/5NJEY_P`?6G_]?!_]%/2>Q,MBW1113*"BBB@`HHHH`*S;
MS_D,VG_7O-_Z%%6E69?'&L6F!D_9YO\`T*.A`34S>2<*,CU[4,1@;^OH*.=N
M2=H]*HH;\N_^\W\J5QQ\Y)_V1WI1D]!M7U/6D'7Y!GU8T"$=MD;,Q"(HR<=:
MR8=TLK2[1ACRV<XJWJ#Y*0`[F;DCVID,>`-Q\L)UP?;_`.O28F&T"-MWS/C/
M^[R?UJRH+(2243/`'5NG.:A`S"%2/DJ#S_,U-M'F'<0S\9)Z=/2@#7HHHI`%
M%%%`%34O^/5/^OB'_P!&K5NJFI?\>J?]?$/_`*-6K=+J+J%%%%,85!8_\@^V
M_P"N2_R%3U!8_P#(/MO^N2_R%+J+J3T444QA52S_`./K4/\`KX'_`**2K=5+
M/_CZU#_KX'_HI*3Z">Z+=%%%,854D_Y#%M_U[R_^A1U;JI)_R&+;_KWE_P#0
MHZ3V)EL6Z***904444`9]N8OME_NC)/GCGRR?^6:>U-L;U$MW^T%85$TH1V&
MU2/,8`9/0^U26QD%W?[40CSQR6(_Y9I[4FG6NU&EF"O+YTI4]0@+MP/P/)[_
M`$P!$=W_`)"E?2Q-]MB<#R,SL>GE\C\6Z#\33)+(W>#>%2!TCCR`/^!=3^GT
MJ1[.!G,BH(Y3SYD?RM^)[_0Y%0O?-;.8I@)G'00<N1ZE.H^HS^'2M5Y&;_O[
M$%_:+9V5S<6X<D1,)%9BQ9<=B<D$=>.N,>F)=)*&&X\M2J_:'P"I7OZ&H=2F
M^V6%U:&*2(/"X<R+C*E3D+ZG^7-6-++F.XWJJM]HDR%.1U^@K"7\5>A$;>T]
MW8O4445J=`54O/\`CZT__KX/_HIZMU4O/^/K3_\`KX/_`**>D]B9;%NBBBF4
M%%%%`!1110`5F7V3K%G@X_T>;_T**M.LR^(&KVF03_H\W`[_`#1T`/SG[G/^
MT:0[=V,;G'Z4[!/)R!Z4AR1UVCU[U0P/`^<YSV%1S2>3"\K<*HS@5(3C[H^I
M-9<TXN+K`9BJ=`>C&@&,A$DDC-]YFZMZ>P_6K0VHC'[[[22.N*:H91ESLR"0
M`>O85+GEA&HQA1NQ@"D(4@^4Y<[$V@<'DTY617;:O88&:1U`67)W-M^\WX]*
M<#(TN(T`7:,LXZT`:U%%%(`HHHH`J:E_QZI_U\0_^C5JW534O^/5/^OB'_T:
MM6Z7474****8PJ"Q_P"0?;?]<E_D*GJ"Q_Y!]M_UR7^0I=1=2>BBBF,*J6?_
M`!]:A_U\#_T4E6ZJ6?\`Q]:A_P!?`_\`124GT$]T6Z***8PJI)_R&+;_`*]Y
M?_0HZMU4D_Y#%M_U[R_^A1TGL3+8MT444R@HHHH`HVR,UW?D2NO[\<`#_GFG
MM573FGC$L=J%E47$WF"1MH5C(QX(!YYSC'?J.]B`0_;+_?%N;SQSY9/_`"S3
MOBG:4\#6LBP)Y86>8%",$'S&R<>YR:B#7,_\_P!!35[#9);@N1=JUO".K0G<
M#]6ZJ,=?E&,?>JY`D*1+Y`01GY@5Z'/?W^M++-'`H:1L`G`'4D^@'<^U4O(G
MD=GMD%GN.2Q.2WN4'&3ZYS6NYG\+[BZWM&AWKMD%(7=2O4,`<8]\]N_2ETM2
ML=P"[.?M$G+8SU]J@U)'ALY99Y3+"D3$Y`&QL$;N.W/?IU^DND",07'E)L3[
M0^!LV]_2L)?Q$2G>K\C0HHHK4W"JEY_Q]:?_`-?!_P#13U;JI>?\?6G_`/7P
M?_13TGL3+8MT444R@HHHH`****`"LR]S_:]IC'^HFY/^]'6G69>X_MBTW9Q]
MGFX'?YHZ`'C'4?,?6E[\\FGG/<A5K/N;X,&@M<ANA<C@50R.\NC(WE1M\G1R
MO\J6)&V[%^5<8Y'/Y5G7.JZ5I,1>\O(HB.3N<#/X=ZYF\^*>@V\1,7VFZ=1D
M!(]JLWN3C^592JPC\3.FC@L17UIP;^6GWG>*B@DJI<ENF?3U-+\S*'=E`+\#
ML,>_X5X+KWQ5U_6,6.F[-.B;C,)^?'?YO\*M>`O'MOHNMS6&ISS3VSJ&;)+%
M'_O<]>.OX5C]:AS)=#T8Y%B'1E-M76B7=]EYI:V/<LHR2,H#GU`XI2A:;,K_
M`,/W%Z"F).MU:F6%U,4F"A0[MPQ4K!4D7<RJ-IY8UU'BM-.S-2BBBD(****`
M*FI?\>J?]?$/_HU:MU4U+_CU3_KXA_\`1JU;I=1=0HHHIC"H+'_D'VW_`%R7
M^0J>H+'_`)!]M_UR7^0I=1=2>BBBF,*J6?\`Q]:A_P!?`_\`125;JI9_\?6H
M?]?`_P#124GT$]T6Z***8PJI)_R&+;_KWE_]"CJW523_`)#%M_U[R_\`H4=)
M[$RV+=%%%,H****`*-L9!=W^U$(\\<EB/^6:>U0V%H\H>6X!0K-,$5'P<&1N
M21S^'3H2,])(##]LO]\NUO/''F$?\LT[9J/3[LQHT<A:16FF,;HI8@"1N#CG
M\>GX]8@WS-7_`*^X4TK*Y.+%H)3-;REGQC;-\_'7`;[PY]R!Z5*MVJG;<*8&
M'=ONGZ-T_`X/M42WWVB9H+90)`,DR_+@>NS.[\P`?7IF3[%&_-P6N#W$ARO_
M`'ST_3-:^IFO[G_`*VJ7"RZ7=16TJM*\3J"I#;/E/S'Z?J<#O4FEES'<;U56
M^T29"G(Z_04S5H433;BX0)')%"Q#'@%0#E2?3^77M2Z08S!<>4^]/M#X._=W
M]:PE_$1*O[74T****U-PJI>?\?6G_P#7P?\`T4]6ZJ7G_'UI_P#U\'_T4])[
M$RV+=-DD2)"[L%4=2:BBF>6>9=B"*-MH</DL<`GC''7'7M4=]RUJ&_U1N%W_
M`(`E?_'PE%]!MZ7)H+F*XSY9.Y>JLI5AZ9!P>QJ6JEQQJ-F4YD.\,/\`IGC)
M/_?03\ZMT($PHHHIC"LZ[.-7M3P,6\W)[?-'6C6!KY/]I6*[]JF&;(_O?-'Q
M0@$N;XS%HK<%AT,H[?2J=Y:&?39[83LCO$P5U^\A((W?X58AC\M2`?*4?G4R
M!<G"`X.6+<TP6]SYB$[7`:65F>7)5RQR=PX-5[F0)&13_$4<F@>.-5L)%Q&]
MTY`Z;=QROZ$51E+7,RQ@X#'&?05XTJ7+/R/T:CCU7PZ:^+:WG_P0A?[-;27[
MC)/RQKZFLDQ2,_VA9"LP.[<#SFMU)HIVE@$2O%!'E`>Y%4A=%D`6"W0GLJ9Q
M^=:4Y--Z:_H<F-I0E&"Y_=5[:/675_Y:['IGPN^)*6D?]A:O(84=P8IL\)GK
M^'\J]S4P><I3]]QG<.<U\?+:BXM[AV.+B)@RN."!_G->P?"GXGIFW\.:ZX65
M<K:71/#YQA&]_0_A751J)>[T7]?<>%F.$E)*L_B>OKNOE+37OOOO[M11174>
M"%%%%`%34O\`CU3_`*^(?_1JU:=UC1G=@JJ,EB<`#UK"UW5FB,=I:6<]S<^8
MDA7RW"A4D0GD*<_@,<'D=[T=S%K>C.UMYB)<P?*98F3AEXZCGKVJ.97:1GSI
MR:6Y-_:-L5)#.2#]T1-N/N%QDC@\@8X-30SQW"%HR>#@AE*D'T(/([?G5)_M
M1NHKMK3)C1HC&CJ6(;:2P)(&,J.#@X.>,8JQ;+(SR3RQF)I,`1D@D`9Y."1D
M_P`L4TW<:;N,U"6\AMV:UB1S\N2220"0"0H!S@9/]*KZ'->2Z;!]HB0*%`63
M)5G7`P2I`QZ>^,@8(J?4M2CTZ$,T4TKL0J)'&QW,2`.0,#K]<=`:IZ!JZWUE
M'"]O-#<0@1R*8W*`[`W#%0,$$'G'6I;7/N2VN>US9HJA-+>P2LSO!]F)R)!$
M<QC_`&OFZ?[0_$`#-+I?GF!S+(CCSI@,(0?]8WN:J^MB^;6Q>JE8NKW6H[6#
M8N0#@YP?+3BI;P[8<^=/%@]88]['VQM;^5<GX==4U"0FXOQD*(\6F!)&$CQO
M(3J,_AN.#R:F4K-(B<[22.MFNEB<1JDDLI&1'&,G'J2<`=#U(S@XJ*UU*.ZV
M9AGA+DA1(G4C.1D$@$8/!P>*=+%,ERUQ;K&[.BHR2,5&`6(((!_O'C'_`-=B
MV3-#B1P&>=9W"C(!!!`'_?(Y[\G`S5:W*]ZY<<,48(0&QP2,@'Z5RKVNMCQ3
M'(UP&W!S&X4B)(OW>04\SKD'L3EASCA>J)V@DYP.>!FL";78%UR$&WNO+1'B
M9_L[Y#,8B.,=.0/7)Z=ZFI;2[)JJ-E=F^@8(H<@MCD@8!/TI::CB1%=0P!&1
MN4J?R/(IU:&H4444`4;9V6[OP(G;]^.01_SS3WJ&Q8P12-'%N:6XEX9_F)WM
MZ#``_P`\U+)ITK7$LL6I7<`E8,R1K$5R%"\;D)Z`=ZKVP^R!H,W3N6<O.\))
MP6)XVJ!WSQQ6<GR]0?+UT+<I,[-%)!$P3YBWF'"'MSC@X.>.GMD5`);V&/?&
MJ2QDX2.1SO/IAL=/J,]232B>,Q?ZFY$2G*Q"%]S^YR.Y]?J?0.^T_,KE)3*>
M!^XD*QCOVY_K[5/M/[PFH7O<AU0W,UI-`\,0C\EFDVRDY&#P?E'!_7!&*M:<
MK""5VX+SR-MQROS$8/)]*JW,@>RN88EN1N1MS&!]TC$>N..P_08P*O6086WS
M@@EW;D8ZL3T/2B+4IW(Y8\]T[EBBJ]W]K"JUH8LC[R2*3N'L<C!^O7VZU22:
MXGU.WVSQX$4H9#"RD$-'P1NZ\_D?>M&[%.5C5K.U"ZMX;_3(I9XDDDN#L1G`
M+?NW'`[]1^=:-<)XE1'E99KR^^S,O^D2-:#<BA)<,IV`?+\QSQCJ,GI-27*B
M*T^6-SL-,YT^.3_GL6F`]-[%L?ANQ5B6))HS'(,J??'T(/8^]16.T6JJC2LJ
M_*/-B\L@>F-J\?A5BK6Q<=B&"V2$EMSR2'@O(<G'I[?A^//-3444RK6"BBB@
M`K&U89U:Q&T$F&;&?]Z.MFL/6X6GU"U1;F2W)@F_>1XS]Z/UH`:Q1?O,9.>,
MG`)J"YU2RM!MN;R.,#EE!_3UKC]7T?78&:833W5OSM=&P<>ZBN:.2QW9+9Y)
MZU20KG(?&$6E[XGAU&P+[;B+Y\C`++QQ^&*X^W^TG]XT6>V0.N>,UZ;KFFP:
MGILJS)NDBC9H3G[K8XKSO2[KS(2A)RIX^E<6+3CJCZ7(W"K+DE)I_P!6+%K$
ML=^4`P&C(YJ"P6`W*1M&"Q4C/N*G9Q'>P29X)VG\:KC3[F2]?[,LC.CDC8N<
M5Q1O*Z[H^CK<M'EG9-1D^VSL^OS+5C,+#7$RJNA;[C@$'!R`1W%?4^GVFDSV
M<,]OIMKY<D:LH6!0.1GTKY:;0M5N',GV219"^X<@8-?2'PWN+UO`U@FI02PW
M46Z-E<<X!."/;&*[</&2>JZ'SF<5:52FN22=I.WH_P#)K\3M****ZSYL****
M`(+FRMKLJ9X5=E!"L>"`>HSUP>X[]ZF1%C1410JJ,!0,`#TI:*+"LMPHHHH&
M1SP0W,+0SQ))&V,JXR#@Y'ZU7TJWAMM-@6&-4#(';:/O,1R3ZD^M7*@L?^0?
M;?\`7)?Y"E;6Y-E>Y/3(HHX(Q'%&D:#HJ#`'X4^BF4%9VFVL%O=ZB884C)F5
M3M7'`C0@?09/'N?6M&JEG_Q]:A_U\#_T4E)[HEK5%NBBBF4%9TMK`=>MIO)3
MS?)E;=MYSF,9^N"1GT.*T:J2?\ABV_Z]Y?\`T*.E(F6Q;HHHIE!1110`4444
M`%%%%`!1110`4SRH_.\[RT\W;MWX^;'7&?2GT4`%9^H6T$M]ITDD2,XN.I'H
MCD?D>1Z'FM"JEY_Q]:?_`-?!_P#13TI;$RV#3.-.AC[P@PD^I0E2?TJW5>".
M6*><%8Q"S;TVL<Y(&>,8'.3U[TMW*T-LS(KLY^5=JEL$\9('8=3[4+1`M$2K
M(CLZJZLR':X!SM.`<'T."#^(IU9>E-"EQ?11K*,SAB7C89/EIDDD=:U*$[H<
M7=!1113&%96H*S:Q98Q@039S_O1UJUDZBN_6+)<$CR)B?^^HZ`'?*!O;+GM@
M52O]%LM0B;[1:Q!V_C4`,/QJ]\[..B*M*JJ7+\MC@9IC.0U#P+;D`6$[AP,E
M)?F!'U[5Y%J7PB\0V$U_J5O`&B60".WA^=F#-CC'IFOH]#(%,@7&>F?2E$<B
MQG+X)]*F<5)69K0K2HS4X]#YYL/@YXHU.V\RY:VLEZA9I,MGZ*#_`#KU?P3X
M1DT'1?(UB&PN)E.4E5,L1[DUUYAC""//MR:<5BWJ`%XYQ40I1AJCIQ./K8A.
M,[6_R_X<C6"V@AVI%"N[J%4"K"[%4*"H`&!BD!4R=N!@4^M#C1-11100%%%%
M`!1110`4444`%,BC$,*1*2510HSUXI]%`!1110`5''"L4DSJ3F5][9[':%X_
M!14E%`!1110`5&T*M<I.2=R(R`=L,5)_]!%244`%%%%`!1110`4444`%%%%`
M!1110`4444`%1R0K+)"[$YB?>N.YVE>?P8U)10`4444`,2)(VD91@R-N8YZG
M`'\@*?110`4444`%9=]SK%F,D?Z/-T_WHJU*YCQ9JL^D7-A/`D3LR2H1("1C
M*'L1Z4`6M1FDM--N+B%"9%'!8;MHS@G\!S^%8=GK>J2:/YQ$3S-/#&A;@?.X
M!4D#&0.X'\7?%9<GC+4,.!!:@$$\*W_Q5(?&6H,R9M[0XY^ZW_Q5,#5D\5R2
M7$4:)"B"4!@9QDKL<X.!A6RO`ZGVS2'7KI;-YO.AED1_F8+F)#L9@H(8Y)*A
M><'YAQD@5F+XQOM[$VMF3D=4;T_WJ$\97XB`%K9C)R?D;D_]]4`;:WVJSO+/
M&UM!&+H6ZJ\&_`W`=1(,GGT'UJWJFHR:?-,D<ULTOV;S#"4PR'<!OZ\J!DX[
M8ZUS9\9W^`/LMF!GH$;_`.*H_P"$TU'S`PM[0$#&=K?_`!5`&O;ZU?2(Z*EO
MD6LDHE(VJ=K[1)DD#:P)(!_N]:W])EDN]+M[B8%))$R<#&?0XYQD8/XUQ)\=
?:HK;?(LR#QRC?_%5,/'.I_\`/"T_[X;_`.*I,:/_V4R<
`

#End
