#Version 8
#BeginDescription
/// Version 1.6   th@hsbCAD.de   28.07.2010
/// Änderungen von Eigenschaften bewirken kein sofortiges Neuberechnen der Konstruktion, sondern werden nur noch durch den entsprechenden
/// Kontextbefehl umgesetzt
/// neuer Kontextbefehl 'Auswahl neu verteilen' löscht alle Stützen und Füllhölzer der Auswahl und erzeugt mit den aktuellen Parametern eine
/// neue Verteilung
/// neue Eigenschaften um Projektdaten anzugeben
/// neue Eigenschaften um die Stärke der Eckstiele, sowie der Pfette getrennt von den globalen Einstellungen steueren zu können



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 6
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// Dieses Tsl erzeugt aus ACA Wänden Pfosten-Rigelkonstruktionen und berechnet Füllhölzer und Glasscheiben
/// </summary>

/// <insert>
/// Wählen Sie eine oder mehrere ACA Wände aus. Bei der Wahl einer einzelnen Wand kann (optional) eine Polylinie ausgewählt werden,
/// welche die Umhüllung des Elementes überschreibt
/// </insert>

/// <command name="Konstruktion erzeugen" Lang=de>
/// Berechnet die Konstruktion. Bei einer bestehenden Konstruktion wird diese automatisch gelöscht.
/// Die Konstruktion wird auch beim verändern der beiden Griffe neu erzeugt.
/// Die Konstruktion kann auch über den Standardbefehl 'Konstruktion löschen' (hsb_sebv_erase) gelöscht werden
///</command>

/// <command name="Füllungen erzeugen" Lang=de>
/// In eine bestehendende Konstruktion können Füllhölzer und Gläser hinzugefügt werden. Die zu teilenden Felder können in der Minivorschau
/// der Planansicht oder in der Elementansicht gewählt werden.
///</command>

/// History
/// Version 1.6   th@hsbCAD.de   28.07.2010
/// Änderungen von Eigenschaften bewirken kein sofortiges Neuberechnen der Konstruktion, sondern werden nur noch durch den entsprechenden
/// Kontextbefehl umgesetzt
/// neuer Kontextbefehl 'Auswahl neu verteilen' löscht alle Stützen und Füllhölzer der Auswahl und erzeugt mit den aktuellen Parametern eine
/// neue Verteilung
/// Version 1.5   th@hsbCAD.de   10.03.2010
/// neue Eigenschaften um Projektdaten anzugeben
/// Version 1.4   th@hsbCAD.de   10.03.2010
/// neue Eigenschaften um die Stärke der Eckstiele, sowie der Pfette getrennt von den globalen Einstellungen steueren zu können
/// Version 1.3   th@hsbCAD.de   08.03.2010
/// bugfix Pfetten und/oder Breite oben dürfen auch Null sein
/// Version 1.2   th@hsbCAD.de   04.11.2009
/// neue Optionen zur Definition einer Pfette mit Überständen
/// neue Optionen zur Definition zusätzlicher Eckstiele
/// automatische Neuberechnung der Konstruktion beim Ändern einer Eigenschaft (nur reele Zahlen)
/// bugfixes (Öffnungsmaß, Orientierung Eckstiele)
/// Version 1.1   th@hsbCAD.de   03.09.2009
/// Bugfix EIgenschaften, Farbauswahl standardisiert
/// Version 1.0   th@hsbCAD.de   03.09.2009
/// initial

// basics and props
	U(1,"mm");
	String s[0];
	double dEps = U(0.01);
	String sArNY[] = { T("|No|"), T("|Yes|")};
	String propS[0],propD[0],propN[0];
	propS.append(T("|Material|"));
	PropString sMat(1, "BSH", propS[propS.length()-1]);	
	propS.append(T("|Grade|"));	
	PropString sGrade(2, "GL24H", propS[propS.length()-1]);	
	propD.append(T("|Thickness|"));
	PropDouble dThickness(0,U(120),propD[propD.length()-1]);
	propD.append(T("|Width|") + " " + T("|Left|"));	
	PropDouble dWidthLeft(1,U(120),propD[propD.length()-1]);
	propD.append("   " + T("|Thickness|") + " " + T("|Left|"));
	PropDouble dThicknessLeft(26,U(120),propD[propD.length()-1]);		
	propD.append("   "  + T("|Width|") + " " + T("|Extra|")+" " + T("|Left|"));		
	PropDouble dWidthExtraLeft(20,U(0),propD[propD.length()-1]);
	propD.append(T("|Width|") + " " + T("|Right|"));		
	PropDouble dWidthRight(2,U(120),propD[propD.length()-1]);
	propD.append("   " + T("|Thickness|") + " " + T("|Right|"));
	PropDouble dThicknessRight(27,U(120),propD[propD.length()-1]);	
	propD.append("   " + T("|Width|") + " " + T("|Extra|")+ " " + T("|Right|"));	
	PropDouble dWidthExtraRight(21,U(0),propD[propD.length()-1]);	

	


	propD.append(T("|Width|") + " " + T("|Bottom|"));			
	PropDouble dWidthBottom(3,U(120),propD[propD.length()-1]);
	propD.append(T("|Width|") + " " + T("|Top|"));			
	PropDouble dWidthTop(4,U(120),propD[propD.length()-1]);	
	propD.append(T("|Width|") + " " + T("|Plate|"));			
	PropDouble dWidthPlate(22,U(0),propD[propD.length()-1]);
	propD.append("   " + T("|Thickness|") + " " + T("|Plate|"));
	PropDouble dThicknessPlate(25,U(120),propD[propD.length()-1]);		
	propD.append("   " + T("|Overhang|") + " " + T("|Plate|")+" " + T("|Left|"));		
	PropDouble dOverhangLeft(23,U(0),propD[propD.length()-1]);	
	propD.append("   " + T("|Overhang|") + " " + T("|Plate|")+" " + T("|Right|"));		
	PropDouble dOverhangRight(24,U(0),propD[propD.length()-1]);	
	propD.append(T("|Width|") + " " + T("|Slope Edge|"));							
	PropDouble dWidthSlope(5,U(120),propD[propD.length()-1]);
	propD.append(T("|Width|") + " " + T("|Stud|"));			
	PropDouble dWidthStud(6,U(120),propD[propD.length()-1]);	
	propD.append("   " + T("|Distribution Offset|") + " " + T("|Stud|"));		
	PropDouble dDistribution(7,U(625),propD[propD.length()-1]);
	
	String sArDistribution[] = { T("|Even Distribution|"), T("|Fixed Distribution|")};
	PropString sDistribution(3, sArDistribution, "   " + T("|Distribution Rule|"));	

	propD.append(T("|Width|") + " " + T("|Sill|"));		
	PropDouble dWidthSill(8,U(60),propD[propD.length()-1]);
	propD.append("   " + T("|Width|") + " " + T("|Header|"));		
	PropDouble dWidthHeader(9,U(60),propD[propD.length()-1]);	
	propD.append("   " + T("|Width|") + " " + T("|Opening Side||"));		
	PropDouble dWidthKing(10,U(60),propD[propD.length()-1]);		
	propD.append("   " + T("|Gap|") + " " + T("|Left|"));		
	PropDouble dGapLeft(11,U(10),propD[propD.length()-1]);
	propD.append("   " + T("|Gap|") + " " + T("|Right|"));		
	PropDouble dGapRight(12,U(10),propD[propD.length()-1]);
	propD.append("   " + T("|Gap|") + " " + T("|Bottom|"));		
	PropDouble dGapBottom(13,U(5),propD[propD.length()-1]);
	propD.append("   " + T("|Gap|") + " " + T("|Top|"));		
	PropDouble dGapTop(14,U(10),propD[propD.length()-1]);

	propD.append(T("|Width Blocking|"));		
	PropDouble dWidthBlocking(18,U(120),propD[propD.length()-1]);	
	propD.append("   "  + T("|Distribution Offset|") + " " + T("|Blocking|"));		
	PropDouble dDistributionBlocking(17,U(625),propD[propD.length()-1]);
	PropString sDistributionBlocking(4, sArDistribution, "   " + T("|Distribution Rule Blocking|"));
	propD.append("   " + T("|Width Blocking|") + " " + T("|Bottom|"));	
	PropDouble dWidthBlockingBottom(15,U(120),propD[propD.length()-1]);
	propD.append(T("|Glass Thickness|"));	
	PropDouble dThicknessGlass(19,U(30),propD[propD.length()-1]);
	propD.append("   " +T("|Glass Depth Rabbet|"));	
	PropDouble dRabbetGlass(16,U(15),propD[propD.length()-1]);
	PropString sMatGlass(5, "Float","   " + T("|Glass Material|"));
	
	//PropDouble dOffset(15,U(30),T("|Offset inner Edge|"));
				
	PropInt nColor(0, 32, T("|Color|"));
	PropString sDimStyle(0, _DimStyles, T("|Dimstyle|"));		


	propS.append("Dach Pforie");	
	PropString sTxt1(6, "", propS[propS.length()-1]);
	propS.append("Holzart");	
	PropString sTxt2(7, "", propS[propS.length()-1]);
	propS.append("Farbe innen");	
	PropString sTxt3(8, "", propS[propS.length()-1]);
	propS.append("Farbe außen");	
	PropString sTxt4(9, "", propS[propS.length()-1]);
	propS.append("Glas / U-Wert");	
	PropString sTxt5(10, "", propS[propS.length()-1]);
	propS.append("Höhe ü. N.N.");	
	PropString sTxt6(11, "", propS[propS.length()-1]);
	propD.append("Dachneigung");		
	PropDouble dDN(28,0,propD[propD.length()-1],_kAngle);


	
	double dMinSize=U(50);
	double dSnap = U(200);
	

// prop arrays
	int nArProperties[]={nColor};
	double dArProperties[]={dThickness,dWidthLeft,dWidthRight,dWidthBottom,dWidthTop,dWidthSlope,dWidthStud,dDistribution,
		dWidthSill,dWidthHeader,dWidthKing,dGapLeft ,dGapRight ,dGapBottom ,dGapTop ,dWidthBlockingBottom, 
		dRabbetGlass,dDistributionBlocking ,dWidthBlocking , dThicknessGlass,dWidthExtraLeft,dWidthExtraRight,dWidthPlate,
		dOverhangLeft,dOverhangRight,dThicknessPlate,dThicknessLeft,dThicknessRight};
		
	String sArProperties[]={sDimStyle, sMat,sGrade ,sDistribution ,sDistributionBlocking , sMatGlass};	
		
// on mapIO
	if (_bOnMapIO)
	{
		reportNotice("\n mapIO call");	
		
		// do not call eraseInstance(), otherwise no _Map changes are accepted
		return;
	}



	
// on insert
	if (_bOnInsert)
	{
		
		if (insertCycleCount()>1) { eraseInstance(); return; }
		// show the dialog if no catalog in use
		if (_kExecuteKey == "")
			showDialogOnce();			
		else
			// set properties from catalog
			setPropValuesFromCatalog(_kExecuteKey);	
		
		PrEntity ssE(T("|Select wall elements|"), ElementWall());
		Element el[0];
		if (ssE.go())
			el = ssE.elementSet(); 


		if (el.length()<1)
			eraseInstance();	
		else if (el.length()==1)
		{
			PrEntity ssP(T("|Select <optional> bounding Polylines|"), EntPLine());
			Entity ents[0];
			if (ssP.go())
				ents = ssP.set();
			for (int i=0;i<ents.length();i++)
				if (ents[i].bIsKindOf(EntPLine()))
					_Entity.append(ents[i]);				

			_Element.append(el[0]);
			// _Pt0
			ElementWall elWall = (ElementWall) _Element[0];
			if (elWall.bIsValid())
				_Pt0 = elWall.ptArrow() + _Element[0].vecZ()*U(200);
		}
		else
		{
		// prop arrays
			int nArProperties[]={nColor};
			double dArProperties[]={dThickness,dWidthLeft,dWidthRight,dWidthBottom,dWidthTop,dWidthSlope,dWidthStud,dDistribution,
				dWidthSill,dWidthHeader,dWidthKing,dGapLeft ,dGapRight ,dGapBottom ,dGapTop ,dWidthBlockingBottom, 
				dRabbetGlass,dDistributionBlocking ,dWidthBlocking , dThicknessGlass,dWidthExtraLeft,dWidthExtraRight,dWidthPlate,
				dOverhangLeft,dOverhangRight,dThicknessPlate,dThicknessLeft,dThicknessRight};
	
				
			String sArProperties[]={sDimStyle, sMat,sGrade ,sDistribution ,sDistributionBlocking , sMatGlass};				
			
			
		// declare the tsl props
			TslInst tslNew;
			Vector3d vUcsX = _XW;
			Vector3d vUcsY = _YW;
			Beam bmAr[0];
			Entity entAr[1];
			Point3d ptAr[1];
			int nArProps[0];
			double dArProps[0];
			String sArProps[0];
			Map mapTsl;
			String sScriptname = scriptName();
	
			nArProps=nArProperties;	
			sArProps=sArProperties;	
			dArProps=dArProperties;								
			for (int e = 0;e<el.length();e++)
			{
				ElementWall elWall = (ElementWall) el[e];
					if (elWall.bIsValid())
						ptAr[0] = elWall.ptArrow() + el[e].vecZ()*U(200);
					else
						ptAr[0]=el[e].ptOrg();
				entAr[0] =el[e];
			// create tsl
				tslNew.dbCreate(sScriptname, vUcsX,vUcsY,bmAr, entAr, ptAr, 
					nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance		
			}
			eraseInstance();
		}
		return;	
	}// end on insert_______________________________________________________________________________________________
	
	
// Mode
	int nMode = _Map.getInt("mode");	
	
// declare standards
	if (_Element.length() < 1)
	{
		eraseInstance();
		return;
	}

	Element el = _Element[0];
	Point3d ptOrg;
	Vector3d vx,vy,vz;
	ptOrg = el.ptOrg();	
	vx=el.vecX();			vx.vis(ptOrg, 1);
	vy=el.vecY();			vy.vis(ptOrg, 3);
	vz=el.vecZ();			vz.vis(ptOrg, 150);
	Line lnOrg(ptOrg,vx);
	assignToElementGroup(el, TRUE,0, 'E');	

// min max segment, transformation matrix for the mini preview and standard offset
	LineSeg lsMinMax = el.segmentMinMax();
	double dX, dY;
	dX = abs(vx.dotProduct(lsMinMax.ptStart()-lsMinMax.ptEnd()));
	dY = abs(vy.dotProduct(lsMinMax.ptStart()-lsMinMax.ptEnd()));	
	CoordSys csMini,csMini2Real;
	csMini.setToAlignCoordSys(ptOrg+vx*.5*dX+vy *dY,vx,vy,vz,_Pt0, vx*.1, -vz*.1,-vy*.1);	
	csMini2Real=csMini;
	csMini2Real.invert();
	
// set dependencies
	for (int i=0;i<_Entity.length();i++)
		setDependencyOnEntity(_Entity[i]);

// Mode 0: create frame from adt container, allow modifications by grip edit	
if (nMode==0)
{	
	// add triggers
	String sTrigger[] = {T("|Build Construction|"), T("|Create Fillings|"),"----------------", T("|Distribute Selection|")};
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);

// properties on which the construction needs to be triggered
	String sTriggerProps[0];
	// Version 1.6
	// this is now deactivated to allow partly changes on the distribution
	// for (int i = 0; i < propD.length(); i++)
	//	sTriggerProps.append((String)propD[i]);

// ints
	int nDistribution=sArDistribution.find(sDistribution,0);	
	int bCreate;
	if ((_bOnRecalc && _kExecuteKey==sTrigger[0]) || _kNameLastChangedProp == "_PtG0" ||
		 _kNameLastChangedProp == "_PtG1" || _bOnDbCreated || sTriggerProps.find(_kNameLastChangedProp )>0)//|| _bOnDebug)
		bCreate=true;	

// ACA outline wall
	PlaneProfile ppACAOutlineWall = el.realBody().shadowProfile(Plane(ptOrg,vy));
	LineSeg lsACAOutlineWall = ppACAOutlineWall.extentInDir(vx);
	PLine plACAOutlineWall;
	PLine plRings[] = ppACAOutlineWall .allRings();
	int bIsOp[] = ppACAOutlineWall.ringIsOpening();
	for (int r=0;r<plRings.length();r++)
		if (plRings[r].area() > plACAOutlineWall.area() && !bIsOp[r])
			plACAOutlineWall=plRings[r];	
	plACAOutlineWall.vis(4);
	Point3d ptACA[] = plACAOutlineWall.vertexPoints(false);

// create start/end grip from contour
	if (_PtG.length()<2)
	{
		Point3d ptMinMax[] = lnOrg.orderPoints(ptACA);
		if (ptMinMax.length()>1)
		{
			_PtG.append(lnOrg.closestPointTo(ptMinMax[0]));
			_PtG.append(lnOrg.closestPointTo(ptMinMax[ptMinMax.length()-1]));				
		}
	}
	
// repos grips
	for (int i=0;i<_PtG.length();i++)
		_PtG[i] = lnOrg.closestPointTo(_PtG[i]);

// iconside ref plane
	double dACAWidth = abs(vz.dotProduct(lsACAOutlineWall.ptStart()-lsACAOutlineWall.ptEnd()));
	Line lnRef(lsACAOutlineWall.ptMid() + vz*(.5*dACAWidth),vx);//-dOffset
	Point3d ptRef = lnRef.closestPointTo(ptOrg);
	ptRef.vis(4);

// a base plEnvelope derived from grips
	Point3d ptBaseEnvelope[] = el.plEnvelope().vertexPoints(false);
	PlaneProfile ppBaseEnvelope(el.plEnvelope());
	//collect valid segments
	Point3d ptOnBase[0];
	for (int j=0;j<ptBaseEnvelope.length()-1;j++)
	{
		Vector3d vxSeg, vySeg, vzSeg;
		Point3d pt1,pt2;
		pt1 = ptBaseEnvelope[j+1] + vz*vz.dotProduct(ptRef-ptBaseEnvelope[j+1]);
		pt2 = ptBaseEnvelope[j] + vz*vz.dotProduct(ptRef-ptBaseEnvelope[j]);
		LineSeg ls(pt1,pt2);
		vxSeg = ls.ptStart()-ls.ptEnd();
		vxSeg.normalize();					//vxSeg.vis(ls.ptMid(),2);
		if (vxSeg.isPerpendicularTo(vx))
			ptOnBase.append(ls.ptMid());
	}
	// take only first and last
	ptOnBase = lnOrg.orderPoints(ptOnBase);
	if (ptOnBase.length()>1)
	{
		Point3d ptMinMax[2];
		ptMinMax[0] = ptOnBase[0];
		ptMinMax[1] = ptOnBase[ptOnBase.length()-1];

		// find stretch grip on segment
		Point3d ptEdgeMid[] = ppBaseEnvelope.getGripEdgeMidPoints();
		for (int i=0;i<ptEdgeMid .length();i++)
		{
			for (int j=0;j<ptOnBase.length();j++)
			{
				double d = abs(vx.dotProduct(ptOnBase[j]-ptEdgeMid[i]));
				if (d<dEps)
				{				
					Vector3d vxMove = _PtG[j]-ptEdgeMid [i];
					double dMove = abs(vx.dotProduct(vxMove));
					vxMove = vxMove.crossProduct(vy).crossProduct(-vy);
					vxMove.normalize();
					if (dMove > 0)
					{
						//vxMove.vis(ptEdgeMid[i],5);
						ppBaseEnvelope.moveGripEdgeMidPointAt(i,vxMove*dMove);	
					}
				}
			}// next j
		}// next i
	}
	//ppBaseEnvelope.vis(1);

// get relevant contour(s)
	PLine plEnvelope[0];
	// loop entities
	for (int i=0;i<_Entity.length();i++)
	{
		setDependencyOnEntity(_Entity[i]);
		Entity ent = _Entity[i];
		if (ent.bIsKindOf(EntPLine()))
		{
			EntPLine epl= (EntPLine) ent;
			plEnvelope.append(epl.getPLine());
		}
	}

// no additional envelopes selected, take stretched element plEnvelope
	if (plEnvelope.length()<1)
	{
		PLine plAll[] = ppBaseEnvelope.allRings();
		// assuming only one
		if (plAll.length()>0)
			plEnvelope.append(plAll[0]);			
		else// the unlikely event of not having one
			plEnvelope.append(el.plEnvelope());	
	}

	
// collect all openings
	Opening op[] = el.opening();
	PLine plOpStretched[0];
	
// declare bodies
	Body bdOpSub, bdKing;	
	
// append all openings to a pp and build a huge opening subtraction body
	PlaneProfile ppOpAll(CoordSys(ptOrg,vx,vy,vz));
	for (int o; o<op.length();o++)
	{
		// stretch opening
		PlaneProfile ppOp(op[o].plShape());
		Point3d pt[] = op[o].plShape().vertexPoints(true);
		Point3d ptMid;
		ptMid.setToAverage(pt);
		
		Point3d ptEdgeMid[] = ppOp.getGripEdgeMidPoints();
		int nClosest[0];
		for (int n; n<ptEdgeMid.length();n++)
			nClosest.append(n);
			
		
		for (int n; n<ptEdgeMid.length();n++)
			for (int m; m<ptEdgeMid.length()-1;m++)
			{
				double d1, d2;
				d1 = abs(vx.dotProduct(ptEdgeMid[m]-ptMid));
				d2 = abs(vx.dotProduct(ptEdgeMid[m+1]-ptMid));	
				if (d1>d2)
				{
					ptEdgeMid.swap(m,m+1);
					nClosest.swap(m,m+1);
				}
			}
		ptEdgeMid = ppOp.getGripEdgeMidPoints()	;
		if (nClosest.length()>1)
		{
			int n = nClosest[0];
			Vector3d vxMove = ptEdgeMid[n]-ptMid;
			vxMove = vxMove.crossProduct(vx).crossProduct(-vx);
			vxMove.normalize();
			double dMove;
			// first do bottom and top	
			for (int i; i<2;i++)
			{
				if (vxMove.isCodirectionalTo(vy))
					dMove = dGapTop;//+dWidthHeader;
				else
					dMove = dGapBottom;//+dWidthSill;		
				ppOp.moveGripEdgeMidPointAt(n,vxMove*dMove);
				//vxMove.vis(ptEdgeMid[n],2);
				vxMove*=-1;
				n = nClosest[1];
			}	
			
			for (int i=2; i<nClosest.length();i++)
			{
				int n = nClosest[i];
				Vector3d vxMove = ptEdgeMid[n]-ptMid;
				vxMove.normalize();
				//vxMove.vis(ptEdgeMid[n],1);
				// align with vx
				vxMove = vxMove.crossProduct(vy).crossProduct(-vy);
				if (vxMove.isCodirectionalTo(vx))
					dMove = dGapLeft;
				else
					dMove = dGapRight;		
				ppOp.moveGripEdgeMidPointAt(n,vxMove*dMove);			
			}			
		}
		
		
		// assuming it has only one ring
		PLine plAllRingsOp[] = ppOp.allRings();
		if(plAllRingsOp.length()>0)
		{
			plOpStretched.append(plAllRingsOp[0]);
			//plAllRingsOp[0].vis(4);
			ppOpAll.joinRing(plAllRingsOp[0],_kAdd);
			bdOpSub.addPart(Body(plAllRingsOp[0],vz*U(1000),0));	
		}
	}
	//ppOp.vis(2);		


// Standard PLine for beam shape
	PLine plBox;
	plBox.createRectangle(LineSeg(ptRef, ptRef+(vx-vz)*U(1)),vx,vz);
	plBox.vis(2);
	CoordSys cs;
			
// declare beam
	Beam bmNew, bmHor[0], bmT[0], bmVer[0], bmOp[0],bmAll[0];	
	double dL,dW,dH, dW2;
	dH = dThickness;
		
// delete existing construction
	if (bCreate)
	for(int i=0;i<_Map.length();i++)
		if (_Map.hasEntity(i))
		{
			Entity ent = _Map.getEntity(i);
			if (ent.bIsValid() && ent.bIsKindOf(Beam()))
				ent.dbErase();
		}	

	for(int i=0;i<_Map.length();i++)	
		if (_Map.hasEntity(i))
		{
			Entity ent = _Map.getEntity(i);
			if (!ent.bIsValid())
				_Map.removeAt(i,true);	
		}	
// Display
	int nMyColor = nColor;
	Display dp(nMyColor),dpElement(161);
	dpElement.dimStyle(sDimStyle);	
	dpElement.addViewDirection(vz);
	dp.dimStyle(sDimStyle);
	dp.addHideDirection(vz);
			
// generate construction for each pline
if (bCreate || _bOnDebug)
{
	for (int i=0;i<plEnvelope.length();i++)
	{
		// build a envelope pp 
		PlaneProfile pp(plEnvelope[i]);	
		
		// if there is more than one pline defined make sure it is intersecting the base
		if (plEnvelope.length()>1)
			pp.intersectWith(ppBaseEnvelope);
		
		Point3d ptEnvelope[] = plEnvelope[i].vertexPoints(false);
		if (ptEnvelope.length() < 3)
			continue;	
			
		// build a local opening pp to get also openings which are spanning multiple elements
		PlaneProfile ppOp(CoordSys(ptOrg,vx,vy,vz));
		ppOp = pp;
		ppOp.intersectWith(ppOpAll);
		//ppOp.vis(1);
		
		// declare the shape of the verticals
		PLine plShape = plBox;
		Point3d ptIns;
		double dL = U(3000);
		Point3d ptInt[0];
		Body bdStud;
		
	// beams bottom, top and slope
		// set the display and beam color
		nMyColor =nColor;// 177;
		dp.color(nMyColor);
		for (int j=0;j<ptEnvelope.length()-1;j++)
		{
			Vector3d vxSeg, vySeg, vzSeg;
			Point3d pt1,pt2;
			pt1 = ptEnvelope[j+1] + vz*vz.dotProduct(ptRef-ptEnvelope[j+1]);
			pt2 = ptEnvelope[j] + vz*vz.dotProduct(ptRef-ptEnvelope[j]);
			LineSeg ls(pt1,pt2);
			vxSeg = ls.ptStart()-ls.ptEnd();			
			double dL = vxSeg.length();
			vxSeg.normalize();
			vySeg = vxSeg.crossProduct(vz);
		// test dir
			if (pp.pointInProfile(ls.ptMid()+vySeg*U(1)) == _kPointOutsideProfile)
				vySeg*=-1;
			vzSeg = vxSeg.crossProduct(vySeg);			//vySeg.vis(ls.ptMid(),3);
			
			// filter bottom, top and slope and valid length
			if (!vxSeg.isParallelTo(vy) && dL > 0)
			{
				int nBeamType;
				// slope
				if (!vxSeg.isParallelTo(vx))
				{
					//vxSeg.vis(ls.ptMid(),4);
					dW = dWidthSlope;
					nBeamType = 80;// rising beam
				}
				// bottom
				else if (abs(vy.dotProduct(ls.ptMid()-ptOrg))<dWidthBottom)	
				{
					//vxSeg.vis(ls.ptMid(),1);			
					dW = dWidthBottom;
					nBeamType = 25;// bottom plate
				}
				// top
				else
				{
					//ls.vis(3);
					//vxSeg.vis(ls.ptMid(),2);
					dW = dWidthTop;
					nBeamType = 24;// top plate

					// exceptional condition for top detail, if top plate is selected
					if(dWidthPlate>0) ls.transformBy(-vy*dWidthPlate);
				}					
				
				
				{
					int n=1;
					if(dWidthPlate>0 && nBeamType ==24)
						n=2;
					
					for (int b=0;b<n;b++)
					{
						plShape = plBox;
						cs.setToAlignCoordSys(ptRef, vx,-vz,-vy, ls.ptMid(),vySeg*dW,vzSeg*dH,vxSeg);	
						plShape .transformBy(cs);
						if (_bOnDebug)
						{
							bdStud = Body(plShape,vxSeg*dL,0);
							dp.draw(bdStud);
						}
						if (dL>0 && dW>0 && dH>0)
						{
							bmNew.dbCreate(ls.ptMid(),vxSeg,vySeg,vzSeg,dL,dW,dH,0,1,1);
							bmNew.setMaterial(sMat);
							bmNew.setGrade(sGrade);
							bmNew.setColor(nMyColor);
							bmNew.setType(nBeamType);
							bmNew.assignToElementGroup(el,true,0,'Z');
							bmHor.append(bmNew);
							
							// add static cuts
							if (nBeamType == 80)
							{
								bmNew.addToolStatic(Cut(pt1,Vector3d(pt1-pt2).crossProduct(vy).crossProduct(-vy)),1);	
								bmNew.addToolStatic(Cut(pt2,Vector3d(pt2-pt1).crossProduct(vy).crossProduct(-vy)),1);							
							}
						}
						// if a top plate needs to be created relocate the ls
						if(n==2)
						{
							ls.transformBy(vy*dWidthPlate + vx *(dOverhangRight-dOverhangLeft)/2);
							dL+=dOverhangRight+dOverhangLeft;
							dW = dWidthPlate;
							dH = dThicknessPlate;
							nBeamType =1;
						}
					}
				}// end valid section
			}// next j ptEnvelope
		}// next i envelope
		dH = dThickness;
		
	// the vertical offset
		double dDVertical = dWidthBottom+dWidthTop+dWidthPlate;
		
	// beams left and right	
		// set the display and beam color
		nMyColor =nColor;// 96;
		dp.color(nMyColor);	
		// initialize left
		dW = dWidthLeft;	
		dH = dThicknessLeft;
		dW2 = dWidthExtraLeft;
		int nBeamType = 52;
		int nBeamType2 = 64;
		
		String sTypes[0];
		sTypes = _BeamTypes;
		if (_bOnDebug)
			for (int j=0;j<sTypes.length();j++)
				reportNotice("\n" + j + " : " + sTypes[j]);
		
		int nDirLR=1;

		for (int j=0;j<2;j++)
		{
			int n=1;
			if(dW2>0)
				n=2;
			
			
			ptIns= lnRef.closestPointTo(_PtG[j])+vy*dWidthBottom;
			for (int b=0;b<n;b++)
			{		
				plShape = plBox;
				cs.setToAlignCoordSys(ptRef, vx,vy,vz, ptIns,nDirLR *vx*dW,vy,vz*dH);
				plShape.transformBy(cs);		//plShape.vis(3);
				// length at location
				ptInt = plEnvelope[i].intersectPoints(Plane(ptIns,vx));
				if (ptInt.length()>0)
					dL = abs(vy.dotProduct(ptInt[0]-ptInt[ptInt.length()-1]))-dDVertical ;
				
				if (_bOnDebug)
				{
					bdStud = Body(plShape,vy*dL,1);
					dp.draw(bdStud);
				}
				else if (dL>0 && dW>0 && dH>0)
				{
					bmNew.dbCreate(ptIns,vy,vx,-vz,dL,dW,dH,1,nDirLR,1);
					bmNew.setMaterial(sMat);
					bmNew.setGrade(sGrade);
					bmNew.setColor(nMyColor);
					bmNew.setType(nBeamType);
					bmNew.assignToElementGroup(el,true,0,'Z');	
					bmVer.append(bmNew);			
					//bmNew.setType(nBeamType);
					// stretch dynamic
					bmT = bmNew.filterBeamsTConnection(bmHor, dSnap,true);
					for (int b=0;b<bmT.length();b++)
						bmNew.stretchDynamicTo(bmT[b]);	
				}
				
				// if a extra left/right needs to be created relocate the ptIns
				if(n==2)
				{
					ptIns.transformBy(vx*nDirLR*dW);
					dW = dW2;
					nBeamType = nBeamType2;
					dH = dThickness;
				}				
				
				
			}
			dW = dWidthRight;
			dH = dThicknessRight;
			dW2 = dWidthExtraRight;	
			nBeamType = 53;
			nBeamType2 = 65;					
			nDirLR = -1;
		}//next j
		dH = dThickness;
		
	// re-extract openings
		PLine plRings[] = ppOp.allRings();
		PLine plOp[0];
		Body bdHeader, bdSill;
		for (int r=0;r<plRings.length();r++)
		{
			Beam bmKing[0];
			PlaneProfile ppOpening(plRings[r]);
			Point3d ptOp[] = plRings[r].vertexPoints(false);
			if (ptOp.length()<4)
				continue;

		// do left and right
			Point3d ptOpSorted[0];		
			ptOpSorted=Line(ptOrg,vx).orderPoints(ptOp);
			// initialize left
			dW = dWidthKing;	
			int nDirOpLR=-1;
			Point3d ptOpRef = ptOpSorted[0];
			double dGapOp = dGapLeft;
			
			for (int j=0;j<2;j++)
			{
				plShape = plBox;
				ptIns= lnRef.closestPointTo(ptOpRef)+vy*dWidthBottom;//+nDirOpLR*vx*dGapOp
				cs.setToAlignCoordSys(ptRef, vx,vy,vz, ptIns,nDirOpLR*vx*dW,vy,vz*dH);
				plShape.transformBy(cs);		//plShape.vis(3);
				// length at location
				ptInt = plEnvelope[i].intersectPoints(Plane(ptIns,vx));
				if (ptInt.length()>0)
					dL = abs(vy.dotProduct(ptInt[0]-ptInt[ptInt.length()-1]))-dDVertical ;	
				bdStud = Body(plShape,vy*dL,1);	
				if (bdStud.hasIntersection(bdKing))
				{
					// initialize right
					nDirOpLR=1;
					ptOpRef = ptOpSorted[ptOpSorted.length()-1];
					dGapOp = dGapRight;
					continue;
				}
				bdKing.addPart(bdStud);
				
				if (_bOnDebug)
				{
					bdStud = Body(plShape,vy*dL,1);
					//bdStud.vis(20);
				}
				else if (dL>0 && dW>0 && dH>0)
				{
					bmNew.dbCreate(ptIns,vy,-vz,-vx,dL,dH,dW,1,1,-nDirOpLR);// width / height swapped
					bmNew.setMaterial(sMat);
					bmNew.setGrade(sGrade);
					bmNew.setColor(nColor);//20);
					
					bmNew.assignToElementGroup(el,true,0,'Z');	
					bmVer.append(bmNew);									
					//bmNew.setType(nBeamType);
					// stretch dynamic
					bmT = bmNew.filterBeamsTConnection(bmHor, dSnap,true);
					for (int b=0;b<bmT.length();b++)
						bmNew.stretchDynamicTo(bmT[b]);	
					bmKing.append(bmNew);	
					
				}
				// initialize right
				nDirOpLR=1;
				ptOpRef = ptOpSorted[ptOpSorted.length()-1];
				dGapOp = dGapRight;
			}

		// do window/door beams bottom, top and slope
			LineSeg lsOp[0];
			for (int j=0;j<ptOp.length()-1;j++)
			{
				Vector3d vxSeg, vySeg, vzSeg;
				Point3d pt1,pt2;
				pt1 = ptOp[j+1] + vz*vz.dotProduct(ptRef-ptOp[j+1]);
				pt2 = ptOp[j] + vz*vz.dotProduct(ptRef-ptOp[j]);
				LineSeg ls(pt1,pt2);
				vxSeg = ls.ptStart()-ls.ptEnd();
				dL = vxSeg.length();
				vxSeg.normalize();
				vySeg = vxSeg.crossProduct(vz);
				vzSeg = vxSeg.crossProduct(vySeg);
				// test dir
				if (PlaneProfile(plRings[r]).pointInProfile(ls.ptMid()+vySeg*U(1)) != _kPointOutsideProfile)
					vySeg*=-1;
				//vySeg.vis(ls.ptMid(),j);
				dW = dWidthHeader;
				
				double dGap,dEdgeDistMin;
				dGap = dGapTop;
				dEdgeDistMin = dWidthTop+dWidthHeader;
				if (vySeg.dotProduct(vy)<0)
				{
					dW = dWidthSill;
					dGap = dGapBottom;
					dEdgeDistMin = dWidthBottom+dWidthSill+dWidthBlockingBottom;
				}
				
				if (!vxSeg.isParallelTo(vy) 
					&& dL>0 && dW>0 && dH>0)
				{
					plShape = plBox;
					ptIns= ls.ptMid();//+vySeg*dGap;
					
					ptInt = plEnvelope[i].intersectPoints(Plane(ptIns,vxSeg));
					ptInt =Line(ptIns,-vySeg).orderPoints(ptInt);
					double dEdgeDist;
					
					if (ptInt.length()>0)
						dEdgeDist=vySeg.dotProduct(ptInt[0]-ptIns);

					if (_bOnDebug)
					{
						cs.setToAlignCoordSys(ptRef, vx,vy,vz, ptIns,vySeg*dW,vxSeg,-vzSeg*dH);
						plShape .transformBy(cs);
						//plShape .vis(5);
						bdHeader=Body(plShape,vxSeg*dL,0);
						bdHeader.vis(150);
					}
					else if(dEdgeDist>dEdgeDistMin)
					{
						bmNew.dbCreate(ptIns,vxSeg,vySeg,vzSeg,dL,dW,dH,0,1,1);
						bmNew.setMaterial(sMat);
						bmNew.setGrade(sGrade);
						bmNew.setColor(nColor);//150);
						bmNew.assignToElementGroup(el,true,0,'Z');	
						bmOp.append(bmNew);	
						// append vertical cut if vxSeg not hoizontal			
						if (!vxSeg.isParallelTo(vx))
						{
							bmNew.addToolStatic(Cut(pt1,Vector3d(pt1-pt2).crossProduct(vy).crossProduct(-vy)),1);	
							bmNew.addToolStatic(Cut(pt2,Vector3d(pt2-pt1).crossProduct(vy).crossProduct(-vy)),1);	
						}
						// stretch dynamic
						dSnap = U(200);//dGapLeft;
						//if (dSnap < dGapRight) dSnap=dGapRight;
						bmT = bmNew.filterBeamsTConnection(bmVer, dSnap,true);
						for (int b=0;b<bmT.length();b++)
							bmNew.stretchDynamicTo(bmT[b]);
						//bmNew.setType(nBeamType);
					}
					// add lower blocking	
					else if(dEdgeDist>dEdgeDistMin-dWidthBlockingBottom && vySeg.isCodirectionalTo(-vy))
					{
						PLine plBlockBottom(vz);
						plBlockBottom.createRectangle(LineSeg(ptInt[0]-vxSeg*.5*dL,ptInt[0]+vxSeg*.5*dL-vySeg*dWidthBlockingBottom),vx,vy);
						plBlockBottom.transformBy(vy*dWidthBottom);
						Body bdBlockBottom(plBlockBottom,vz*dThickness,-1);
						bdOpSub.addPart(Body (plBlockBottom,vz*U(1000),0));
					}					
				}
			}
		
		}// next r plOp
		
	// distribute studs
		dSnap = U(200);
		double dMaxL,dDistrOffset;
		int nQty ;
		
		if(nDistribution == 0)// even
		{	
			dMaxL = abs(vx.dotProduct(_PtG[1]-_PtG[0]))-dWidthLeft-dWidthRight+dWidthStud;	
			nQty = dMaxL /dDistribution+1;
			dDistrOffset = (dMaxL)/(nQty);
		}
		else// fixed
		{
			dMaxL = abs(vx.dotProduct(_PtG[1]-_PtG[0]))-dWidthLeft-dWidthRight+dWidthStud;
			nQty = dMaxL /dDistribution+1;
			dDistrOffset = dDistribution;
			if (nQty==1) nQty=2;
		}
		Point3d ptStud = lnRef.closestPointTo(_PtG[0])+vx*(dWidthLeft-.5*dWidthStud)+vy*dWidthBottom;
		plShape = plBox;
		cs.setToAlignCoordSys(ptRef, vx,vy,vz, ptStud-vx*.5*dWidthStud,vx*dWidthStud,vy,vz*dH);
		plShape.transformBy(cs);
		//ptStud.vis(1);
		for (int j=0;j<nQty-1;j++)
		{
			ptStud.transformBy(vx*dDistrOffset);
			plShape.transformBy(vx*dDistrOffset);
			//plShape.vis(3);
			//ptStud.vis(j);
			// length at location
			ptInt = plEnvelope[i].intersectPoints(Plane(ptStud,vx));
			if (ptInt.length()>0)
				dL = abs(vy.dotProduct(ptInt[0]-ptInt[ptInt.length()-1]))-dDVertical ;	
			bdStud = Body(plShape,vy*dL,1);
			bdStud.subPart(bdOpSub);
			
			if (bdKing.hasIntersection(bdStud))
				continue;
				
			if (_bOnDebug)
				;//bdStud.vis(40);
			else
			{	
				// extract the single rings
				PlaneProfile ppStud = bdStud.shadowProfile(Plane(ptRef,vz));
				plRings= ppStud.allRings();
				bIsOp=ppStud.ringIsOpening();
				for (int r=0;r<plRings.length();r++)
				{
					if (plRings[r].area() > dEps*dEps && !bIsOp[r])
					{
						LineSeg ls= PlaneProfile(plRings[r]).extentInDir(vy);
						dL = abs(vy.dotProduct(ls.ptStart()-ls.ptEnd()));
						dW = abs(vx.dotProduct(ls.ptStart()-ls.ptEnd()));
						dH = dThickness;
						if (dL>dEps&&dW>0&&dH>0)
						{
							bmNew.dbCreate(ls.ptMid(),vy,vx,-vz,dL,dW,dH,0,0,1);
							bmNew.setMaterial(sMat);
							bmNew.setGrade(sGrade);
							bmNew.setColor(nColor);//40);
							bmNew.assignToElementGroup(el,true,0,'Z');	
							bmVer.append(bmNew);				
							//bmNew.setType(nBeamType);
							// stretch dynamic
							bmT=bmHor;
							bmT.append(bmOp);
							bmT = bmNew.filterBeamsTConnection(bmT, dSnap,true);
							for (int b=0;b<bmT.length();b++)
								bmNew.stretchDynamicTo(bmT[b]);	
						}
					}	
				}// next r
			}	
		}
		
	// define bottom blockings
		PlaneProfile ppBB;
		PLine plBB(vz);
		plBB.createRectangle(LineSeg(_PtG[0], _PtG[1]+vy*dWidthBlockingBottom),vx,vy);
		plBB.transformBy(vy*dWidthBottom + vz*vz.dotProduct(ptRef-_PtG[0]));
		ppBB = PlaneProfile(plBB);
		for(int i=0;i<bmVer.length();i++)
			ppBB.subtractProfile(bmVer[i].realBody().shadowProfile(Plane(ptOrg,vz))); 
		for(int i=0;i<plOpStretched.length();i++)
			ppBB.joinRing(plOpStretched[i],_kSubtract); 
	// get rings
		plRings = ppBB.allRings();	
		bIsOp = ppBB.ringIsOpening();
		for (int r=0;r<plRings.length();r++)
			if (!bIsOp[r])
			{
				Body bd(plRings[r],vz*dThickness,-1);
				bmNew.dbCreate(bd,vx,vy,vz);
				bmNew.setMaterial(sMat);
				bmNew.setGrade(sGrade);
				bmNew.setColor(nColor);//150);
				bmNew.setType(26);//SFBlocking
				bmNew.assignToElementGroup(el,true,0,'Z');	
				bmHor.append(bmNew);	
				bmT = bmNew.filterBeamsTConnection(bmVer, U(200),true);
				for (int b=0;b<bmT.length();b++)
					bmNew.stretchDynamicTo(bmT[b]);			
			}
		
		bmAll.append(bmHor);
		bmAll.append(bmVer);
		bmAll.append(bmOp);					
	}// next i plEnvelope
}
//_____________________________________________________________________________________________________________


// store all in map 
	LineSeg lsEl[0];
	for (int i=0;i<bmAll.length();i++)
		_Map.appendEntity("bm", bmAll[i]);
		
	
// new selection distribution		
	if (_bOnRecalc && _kExecuteKey==sTrigger[3])
	{
		// select the beams to redistribute
		PrEntity ssBm(T("|Select Beams to distribute|"), Beam());
		Beam bmSD[0];
		if (ssBm.go())
			bmSD = ssBm.beamSet(); 		
		
		// store for debugging in map
		Map mapSD;
		for (int i=0;i<bmSD.length();i++)
			mapSD.appendEntity("Beam",bmSD[i]);
		
		// propmt distribution points	
		Point3d ptDistr[0];
		PrPoint ssP("\n" + T("|Select Start Point|")); 
		while (ptDistr.length()<2)
		{
			if (ssP.go()==_kOk)
			{
				ptDistr.append(ssP.value());
				if (ptDistr.length()==2)break;
				ssP = PrPoint("\n" + T("|Select End Point|"),ptDistr[0]); 
			}
			else
				break;
		}

	// bring to plane and baseline
		for (int i=0;i<ptDistr .length();i++)
			ptDistr[i] = ptDistr[i]-vz*vz.dotProduct(ptDistr[i]-ptOrg)-vy*vy.dotProduct(ptDistr[i]-ptOrg);

		
	// the distribution direction	
		Vector3d vxDistribute = vx;
		if (ptDistr.length()==2)
			vxDistribute = ptDistr[1]-ptDistr[0];
		if (vx.dotProduct(vxDistribute)<0)
			vxDistribute = -vx;
		vxDistribute.normalize();
			
	// order and filter beams in distribution direction				
		Beam bmVertical[0];
		bmVertical= vxDistribute.filterBeamsPerpendicularSort(bmSD);
		for (int i=0;i<bmVertical.length();i++)	
			bmVertical[i].realBody().vis(i);

	// filter potential stretchTo beams and create a pp from the shadow
		Beam bmStretchTo[0];		
		Beam bmBlockings[0];
		PlaneProfile ppStretchTo;
		PlaneProfile ppEnvelope(el.plEnvelope());
		for (int i=0;i<bmSD.length();i++)
		{
			if (bmSD[i].type() == _kSFBlocking)
				bmBlockings.append(bmSD[i]);
			if (bmVertical.find(bmSD[i])>-1 || bmSD[i].type() == _kSFBlocking)
			{
				continue;	
			}
			bmStretchTo.append(bmSD[i]);
			PlaneProfile pp = bmSD[i].realBody().shadowProfile(Plane(ptOrg,vz));
			if (ppStretchTo.area()<pow(dEps,2))
				ppStretchTo=pp;
			else
				ppStretchTo.unionWith(pp);
		}
		
	// erase all selected studs and blockings
		for (int j=bmVertical.length()-1;j>=0;j--)
			bmVertical[j].dbErase();		
		for (int j=bmBlockings.length()-1;j>=0;j--)
			bmBlockings[j].dbErase();
					
	// distribute studs
		double dMaxL,dDistrOffset;
		int nQty ;
		Point3d ptStud =ptDistr[0];	
		double dSnap = U(100);	
		if(nDistribution == 0)// even
		{	
			ptStud.transformBy(-vxDistribute*.5*dWidthStud);
			dMaxL = abs(vx.dotProduct(ptDistr [1]-ptDistr [0]));	
			nQty = dMaxL /dDistribution+1;
			dDistrOffset = (dMaxL-(nQty-1)*dWidthStud)/nQty+dWidthStud;
		}
		else// fixed
		{
			ptStud.transformBy(-vxDistribute*.5*dWidthStud);
			dMaxL = abs(vx.dotProduct(ptDistr [1]-ptDistr[0]));
			nQty = dMaxL /dDistribution+1;
			double hj = (nQty-1)*(dWidthStud+dDistribution);
			if ((nQty-1)*(dWidthStud+dDistribution)>dMaxL)
				nQty--;
			dDistrOffset = dDistribution+dWidthStud;
			if (nQty==1) nQty=2;
		}

	// create studs at new position
		Beam bmStuds[0];
		PlaneProfile ppStuds;
		PLine plRec(vz);
		for (int j=0;j<nQty-1;j++)
		{
			ptStud.transformBy(vxDistribute *dDistrOffset);
			
			plRec.createRectangle(LineSeg(ptStud-vx*.5*dWidthStud,ptStud+vx*.5*dWidthStud+vy*U(10000)),vx,vy);
			PlaneProfile pp(plRec);
			pp.intersectWith(ppEnvelope);
			pp.subtractProfile(ppStretchTo);
			plRings=pp.allRings();
			bIsOp = pp.ringIsOpening();
			for (int r=0;r<plRings.length();r++)
			{
				Body bd(plRings[r],vz*dThickness,-1);
				Beam bmNew;
				bmNew.dbCreate(bd,vy,-vx,vz);
				bmNew.setMaterial(sMat);
				bmNew.setGrade(sGrade);
				bmNew.setColor(nColor);//40);
				bmNew.setType(_kStud);
				bmNew.assignToElementGroup(el,true,0,'Z');	
				
				//append to map 
				_Map.appendEntity("bm", bmNew);

				Beam bmT[0];
				bmT = bmStretchTo;
				bmT = bmNew.filterBeamsTConnection(bmT, dSnap,true);
				for (int b=0;b<bmT.length();b++)
					bmNew.stretchDynamicTo(bmT[b]);		
					
			// collect pp for blocking creation
				bmStuds.append(bmNew);
				PlaneProfile pp = bmNew.realBody().shadowProfile(Plane(ptOrg,vz));
				if (ppStuds.area()<pow(dEps,2))
					ppStuds=pp;
				else
					ppStuds.unionWith(pp);											
			}	

		}// next j distribution	

	// create blockings between
		plRec.createRectangle(LineSeg(ptDistr[0],ptDistr[1]+vy*dWidthBlockingBottom),vx,vy);
		LineSeg lsStuds = ppStuds.extentInDir(vy);
		plRec.transformBy(vy*vy.dotProduct(lsStuds.ptStart()-ptOrg));
		PlaneProfile pp(plRec);
		pp.intersectWith(ppEnvelope);
		pp.subtractProfile(ppStuds);

		plRings=pp.allRings();
		bIsOp = pp.ringIsOpening();
		for (int r=0;r<plRings.length();r++)
		{
			Body bd(plRings[r],vz*dThickness,-1);
			Beam bmNew;
			bmNew.dbCreate(bd,vx,vy,vz);
			bmNew.setMaterial(sMat);
			bmNew.setGrade(sGrade);
			bmNew.setColor(nColor);//40);
			bmNew.setType(_kSFBlocking);
			bmNew.assignToElementGroup(el,true,0,'Z');	
			
			//append to map 
			_Map.appendEntity("bm", bmNew);

			Beam bmT[0];
			bmT = bmStuds;
			bmT = bmNew.filterBeamsTConnection(bmT, U(1),true);
			for (int b=0;b<bmT.length();b++)
				bmNew.stretchDynamicTo(bmT[b]);													
		}	
	}		

	
		
		
	
// display miniature element view
	PlaneProfile ppMini,ppFrame;
	Beam bm[0];
	bm=el.beam();
	for(int i=0;i<bm.length();i++)//_Map
	{
		lsEl.append(bm[i].realBody().hideDisplay(CoordSys(ptOrg,vx,vy,vz),false,false,true));	
		if (ppFrame.area()< dEps*dEps)
			ppFrame=bm[i].realBody().shadowProfile(Plane(ptOrg,vz));
		else
			ppFrame.unionWith(bm[i].realBody().shadowProfile(Plane(ptOrg,vz)));
	}
	ppMini = ppFrame;
	ppMini.transformBy(csMini);			
	for(int i=0;i<lsEl.length();i++)
		lsEl[i].transformBy(csMini);

// draw		
	dp.color(nColor);
	dp.draw(ppMini);
	dp.draw(lsEl);
	if (lsEl.length()<1)	dp.draw(scriptName(),_Pt0, _XW,_YW,0,-3,_kDevice);	
	dpElement.draw(scriptName(),_Pt0, _XW,_YW,0,-3,_kDevice);		
	dp.color(171);
	for(int o=0;o<op.length();o++)//plOpStretched
	{
		PLine plOp = op[o].plShape();//plOpStretched[o];
		dpElement.draw(plOp);	
		plOp.transformBy(csMini);
		dp.draw(plOp);		
	}

	
// trigger1: 
	if (_bOnRecalc && _kExecuteKey==sTrigger[1]) 
	{	
	// declare the tsl props
		TslInst tslJig, tslFilling;
		Vector3d vUcsX = _XW;
		Vector3d vUcsY = _YW;
		Beam bmAr[0],bmArJig[0];
		Entity entAr[0];
		Point3d ptAr[0],ptArJig[0];
		int nArProps[0];
		double dArProps[0];
		String sArProps[0];
		Map mapTsl,mapTslFilling;
		String sScriptname = scriptName();
		
		// common
		entAr.append(el);
		nArProps = nArProperties;
		dArProps = dArProperties;
		sArProps = sArProperties;
				
		// jig
		for(int i=0;i<plOpStretched.length();i++)
			mapTsl.setPLine("plSub"+i,plOpStretched[i]);
		mapTsl.setInt("mode",1);
		bmArJig.append(bm);
		ptArJig.append(_ThisInst.ptOrg());						
		tslJig.dbCreate(sScriptname, vUcsX,vUcsY,bmArJig, entAr, ptArJig, 
			nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance	
			
	// build pp's to find jig point in	
		PlaneProfile ppFrameFilling(CoordSys(ptRef,vx,vy,vz)),ppMiniFilling;	
		PLine plRings[] = ppFrame.allRings();
		int bIsOp[] = ppFrame.ringIsOpening();
		for (int r=0;r<plRings.length();r++)
		{
			if (bIsOp[r])
			{
				if (ppFrameFilling.area() < dEps*dEps)
					ppFrameFilling=PlaneProfile(plRings[r]);
				else
					ppFrameFilling.unionWith(PlaneProfile(plRings[r]));				
			}
		}
		ppMiniFilling=ppFrameFilling;
		ppMiniFilling.transformBy(csMini);	
	
	// picking a point in one of the previews...			
		while (1) 
		{
			PrPoint ssP("\n" + T("|Select point in Filling|")); 
			if (ssP.go()==_kOk)
			{
				Point3d ptPick = ssP.value();
				int bOk;
				// the user has picked a valid point in the mini preview
				if (ppMiniFilling.pointInProfile(ptPick) != _kPointOutsideProfile)
				{
					bOk=true;
					ptPick.transformBy(csMini2Real);// transform the point to element view
				}
				// the user has picked a valid point in the element view
				else if (ppFrameFilling.pointInProfile(ptPick) != _kPointOutsideProfile)
					bOk=true;
				// the user has picked a valid point
				if (bOk)
				{
					// query the ring selected
					plRings = ppFrameFilling.allRings();
					for (int r=0;r<plRings.length();r++)
					{
						plRings[r].projectPointsToPlane(Plane(ptRef,vz),vz);
						PlaneProfile ppRing(plRings[r]);
						if (ppRing.pointInProfile(ptPick) != _kPointOutsideProfile)	
						{
							mapTslFilling.setPLine("pl",plRings[r]);
							mapTslFilling.setInt("mode",2);// filling mode
							//filter beams around ring
							bmAr.setLength(0);
							ptAr.setLength(0);
							ppRing.shrink(-U(1));
							for (int b=0;b<bm.length();b++)
							{
								PlaneProfile ppBm = bm[b].realBody().shadowProfile(Plane(ptOrg,vz)); 
								ppBm.intersectWith(ppRing);
								if (ppBm.area()>dEps*dEps)
									bmAr.append(bm[b]);
									
							}
							ptAr.append(ppRing.extentInDir(vx).ptMid());						
							tslFilling.dbCreate(sScriptname, vUcsX,vUcsY,bmAr, entAr, ptAr, 
								nArProps, dArProps, sArProps,_kModelSpace, mapTslFilling); // create new instance	
							
							tslJig.dbErase();
							bmArJig=el.beam();	
							tslJig.dbCreate(sScriptname, vUcsX,vUcsY,bmArJig, entAr, ptArJig, 
								nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance	
							break;	
						}
					}
				}					
			}
			else
				break;
		}
		tslJig.dbErase();		
	}		
}	
// end Mode 0: create frame from adt container, allow modifications by grip edit	



//_________________________________________________________________________________________JIG MODE_______________	
else if (nMode==1)
{
	if(_Map.getInt("killMe")==true)
	{
		eraseInstance();
		return;	
	}
	PlaneProfile pp,ppMini;
	Beam bm[0];
	bm=_Beam;	
	Display dp(32);	
	for(int i=0;i<bm.length();i++)//_Map
	{
		PlaneProfile ppBm = bm[i].realBody().shadowProfile(Plane(ptOrg,vz)); 
		dp.draw(ppBm);

		PlaneProfile ppHiddenMiniFrame = ppBm;
		ppHiddenMiniFrame.transformBy(csMini);
		dp.draw(ppHiddenMiniFrame);
		
		if (pp.area()< dEps*dEps)
			pp=ppBm;
		else
			pp.unionWith(ppBm);
	}
	
	// add all stretched openings to non valid area
	for(int i=0;i<_Map.length();i++)
		if (_Map.hasPLine("plSub"+i))
		{
			PLine plSub = _Map.getPLine("plSub"+i);
			pp.unionWith(PlaneProfile(plSub));//,_kSubtract);	

		}
	// collect all sheets of zone 1 and append to non valid area
	Sheet sh[0];
	sh = el.sheet(1);
	dp.color(151);
	for(int i=0;i<sh.length();i++)	
	{		
		PlaneProfile ppSh = sh[i].profShape();
		pp.unionWith(ppSh);	
	}
		
	// show the valid openings
	dp.color(152);
	PLine plRings[] = pp .allRings();
	int bIsOp[] = pp.ringIsOpening();
	for (int r=0;r<plRings.length();r++)
		if (bIsOp[r])
		{
			PlaneProfile pp1(plRings[r]);
			pp1.shrink(U(1));

			LineSeg ls = pp1.extentInDir(vx);
			if (abs(vx.dotProduct(ls.ptStart()-ls.ptEnd()))<dMinSize ||
				abs(vy.dotProduct(ls.ptStart()-ls.ptEnd()))<dMinSize)
				continue;
			dp.draw(pp1,_kDrawFilled);
			if (ppMini .area()< dEps*dEps)
				ppMini =pp1;
			else
				ppMini.unionWith(pp1);
		}
	//pp.vis(5);
	ppMini.transformBy(csMini);
	dp.draw(ppMini,_kDrawFilled);
	
	_Map.setInt("killMe",true);
}
//_____________________________________________________________________________________END JIG MODE_______________	
	



//_____________________________________________________________________________________FILLING MODE_______________	
else if (nMode==2)
{	
// ints
	int nDistribution=sArDistribution.find(sDistributionBlocking,0);	
	
// get the filling contour from map
	PLine plFilling = _Map.getPLine("pl");
	
// get ref point from instance
	Point3d ptRef = _Pt0;//ptOrg;
/*	Wall wl = (Wall)_Element[0];
	if (wl.bIsValid())
	{
		CoordSys csW =wl.coordSys();
		ptRef = csW.ptOrg();
ptRef.vis(3);
double dww = wl.instanceWidth();


		if (vz.dotProduct(ptRef-ptOrg)<0)
			ptRef.transformBy(vz*wl.instanceWidth());
	}*/
	ptRef.vis(1);
	
// projection plane
	Plane pn(ptRef,vz);
	plFilling.projectPointsToPlane(pn,vz);
	PlaneProfile ppFilling(plFilling);
	ppFilling.vis(1);
	LineSeg lsFilling = ppFilling.extentInDir(vy);
	//_Pt0 = pn.closestPointTo(_Pt0);
	
// calc distribution	
	int nQty ;
	double dMaxL, dDistrOffset;
	dMaxL = abs(vy.dotProduct(lsFilling.ptStart()-lsFilling.ptEnd()))+dWidthBlocking;
	if(nDistribution == 0)// even
	{	
		nQty = dMaxL /dDistributionBlocking+1;
		if(nQty==0)nQty=1;
		dDistrOffset = (dMaxL)/(nQty);
	}
	else// fixed
	{
		nQty = dMaxL /dDistributionBlocking+1;
		dDistrOffset = dDistributionBlocking;
		if (nQty==1) nQty=2;
	}	

// declare beams
	Beam bmNew, bmT[0], bmVer[0], bm[0];
	bmVer = vx.filterBeamsPerpendicularSort(_Beam);	
	double dL,dW,dH;
	
// distibute	
	//if (_bOnDbCreated)
	{
		Point3d ptBm = _Pt0-vy*(.5*dMaxL); 
		for (int j=0;j<nQty-1;j++)
		{
			ptBm.transformBy(vy*dDistrOffset);		
			ptBm.vis(j);
			dL = abs(vx.dotProduct(lsFilling.ptStart()-lsFilling.ptEnd()));
			dW = dWidthBlocking;
			dH = dThickness;
			PLine plBlocking(vz);
			plBlocking.createRectangle(LineSeg(ptBm-vx*.5*dL-vy*.5*dW,ptBm+vx*.5*dL+vy*.5*dW),vx,vy);
			PlaneProfile ppBlocking(plBlocking);
			ppBlocking.intersectWith(ppFilling);
			
			// test minmal entity size
			LineSeg ls = ppBlocking.extentInDir(vx);
			if (abs(vx.dotProduct(ls.ptStart()-ls.ptEnd()))<dMinSize ||
				abs(vy.dotProduct(ls.ptStart()-ls.ptEnd()))<dMinSize)
				continue;
			
			
			
			PLine plRings[] = ppBlocking.allRings();
			if (dH>0 && plRings.length()>0)//(dL>dEps&&dW>0&&dH>0)
			{
				//bmNew.dbCreate(ptBm,vx,vy,vz,dL,dW,dH,0,0,-1);
				bmNew.dbCreate(Body(plRings[0],vz*dH,-1),vx,vy,vz);
				bmNew.setMaterial(sMat);
				bmNew.setGrade(sGrade);
				bmNew.setColor(nColor);//94);
				bmNew.assignToElementGroup(el,true,0,'Z');	
							
				// test if the beam intersects with the inverted filling outline
				PlaneProfile ppFillingInverted = ppFilling;
				ppFillingInverted.shrink(-U(200));
				ppFillingInverted.subtractProfile(ppFilling);
				PlaneProfile ppBm = bmNew.envelopeBody().shadowProfile(Plane(_Pt0,vz));
				ppFillingInverted.intersectWith(ppBm);
				if (ppFillingInverted.area() > dEps*dEps)
				{
					Vector3d vxIntersect = bmNew.vecX();
					// loop left and right side of new beam
					for (int i=0;i<2;i++)
					{
						Beam bmHalfInter[0];
						for (int b=0;b<_Beam.length();b++)
						{
							ppBm=bmNew.envelopeBody().shadowProfile(Plane(_Pt0,vz));
							ppBm.transformBy(vxIntersect * U(1));
							ppBm.intersectWith(ppFillingInverted);
							if (ppBm.area() > dEps*dEps && !_Beam[b].vecX().isParallelTo(vxIntersect))
								bmHalfInter.append(_Beam[b]);
						}
						if (bmHalfInter.length()>1)		bmNew.stretchDynamicToMultiple(bmHalfInter[0],bmHalfInter[1]);
						else if (bmHalfInter.length()>0)	bmNew.stretchDynamicTo(bmHalfInter[0]);
						vxIntersect *=-1;	
					}
				}
				_Beam.append(bmNew);
			}
		}// next j
	}

// create glass
	bm = _Beam;
	PlaneProfile ppModule;
	for (int b=0;b<bm.length();b++)
	{
		PlaneProfile ppBm = bm[b].envelopeBody().shadowProfile(Plane(ptRef+vz*U(10),vz));
		if (ppModule.area()< dEps*dEps)
			ppModule=ppBm;
		else
			ppModule.unionWith(ppBm);	
	}	
	
	PLine plRings[] = ppModule.allRings();	
	int bIsOp[] = ppModule.ringIsOpening();
	for (int r=0;r<plRings.length();r++)
		if (bIsOp[r])
		{
			PlaneProfile ppGlas(CoordSys(ptRef+vz*U(10),vx,vy,vz));
			ppGlas.joinRing(plRings[r],_kAdd);
			ppGlas.shrink(-dRabbetGlass);
			ppGlas.vis(5);
			
			Sheet sh;
			sh.dbCreate(ppGlas, dThicknessGlass, 1);
			sh.setColor(151);
			sh.setMaterial(sMatGlass);
			sh.setName(T("|Pane|"));
			sh.setLabel(el.number());
			sh.assignToElementGroup(el,true,1,'Z');
		}
	eraseInstance();
}	
//_________________________________________________________________________________END FILLING MODE_______________			






#End
#BeginThumbnail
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
5M*_RL-:?(!@<8X'U[>U%OD&WR/_9
`






#End
