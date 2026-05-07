#Version 8
#BeginDescription
/// Version 1.3   th@hsbCAD.de   26.08.2009




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses TSL erzeugt eine Bohrungsverteilung in einem oder meheren GenBeams (Stäben, Platten oder Panelen). Optional
/// kann diese Verteilung zunächst visualisiert und vermaßt dargestellt werden. In diesem Modus können weitere Objekte
/// hinzugefügt werden.
/// </summary>

/// <insert Lang=de>
/// Wählen Sie die gwünschten Genbeams und anschließend die Polylinien aus welchen die Bohrungen abgeleitet werden sollen.
/// Die Ausrichtung ist abhängig von der aktuellen Z-Achse zum Zeitpunkt des Einfügens.
/// </insert>

/// <property Bohrungsrichtung Lang=de>
/// Wechselt zwischen der Ausrichtung parralel zur Z-Achse zum Zeitpunkt des Einfügens und der am nächsten dazu aus-
/// gerichteten Objektebene
/// </property>

/// <property CNC Zuordnung Lang=de>
/// Legt den Maschinentyp zur Ausführung der Bohrung fest.
/// </property>

/// <command GenBeam/Polylinie hinzufügen Lang=de>
/// Fügt ein oder mehrere Objekte der Instanz hinzu.
/// </command>

/// <command GenBeam/Polylinie entfernen Lang=de>
/// Löscht ein oder mehrere Objekte von der Instanz.
/// </command>

/// <command Bohrungen erzeugen Lang=de>
/// Generiert Bohrungen gemäß der Vorschau der Instanz und löscht diese anschließend. Dieser Befehl benötigt das TSL
/// HuS-Bohrung in der Zeichnung oder im TSL-Suchpfad!
/// </command>

/// <property Gruppe, Layername oder Zonenbuchstabe Lang=de>
/// Diese Eigenschaft gestattet dem Benutzer eine variable Steuerung der Layer,-
/// bzw Gruppenzuordnung des TSL's
/// Gültige Eingaben sind existierende Gruppennamen (z.B. Haus\Dach\Zange), freie 
/// Layernamen oder Zonenbuchstaben (C,I,J,T,Z)
/// Die Eingabe eines gültigen Gruppennamens ordnet das TSL der betreffenden Gruppe zu.
/// Wird ein gültiger Zonenbuchstabe eingegeben und ist das abhängige Bauteil einer Gruppe
/// zugeordnet, so wird das TSL dem entsprechenden Gruppenlayer zugewiesen und ist
/// dadurch über den Reiter Einstellungen in der Konsole steuerbar (I = Information, 
/// T = Werkzeug etc).
/// Entspricht die Eingabe weder einem gültigen Gruppennamen, noch einem Zonenbuchstaben,
/// so wird ein Layer mit dem angegebenen Namen erzeugt. Ungültige Buchstaben des
/// Layernamens werden automatisch ersetzt.
/// </property>

/// <property Group, Layername or Zone Character Lang=en>
/// This property enables a flexible group or layer control of the tsl
/// Valid entries are existing group names (i.e. House\Roof\Rafter), Layernames
/// or zone characters.
/// If you enter a valid group name the instance will be assigned to this group.
/// Entering a valid zone character (C,I,J,T,Z) will assign the instance to the 
/// designated layer of the group if the linked instance is also assigned to a group.
/// If the entered string is not a valid group name and not a valid zone character it
/// will assign the instance to a new layer with the given name. Invalid characters will
/// be automatically replaced.
/// </property>

/// <remark Lang=de>
/// Es wird eine Prüfung der Konturen vorgenommen. Berühren sich Bauteile im Bereich der angegebenen zulässigne Fuge,
/// so wird der Abstand 'innere Kante' verwendet, ansonsten wird die Kontur um das Maß der 'äußeren Kante' versetzt. Sollte das
/// betroffene Segment an einem Bauteilende/anfang  liegen, so wird das Versatzmaß durch den Abstand X-Achse bestimmt.
/// Versatzmaße im Bereich der halben Bauteilbreite/länge können dazu führen, dass keine Bohrungen erzeugt werden.
/// </remark>

/// <remark Lang=de>
/// Unterstützt Katalog basiertes Einfügen aus Werkzeugpaletten.
/// </remark>

/// History
/// Version 1.3   th@hsbCAD.de   26.08.2009
/// Berechnungsgeschwindigkeit bei komplexen Bauteilen erhöht
/// Dummies werden nicht in den Auswahlsatz übernommen
/// Version 1.2   th@hsbCAD.de   05.08.2009
/// unterstützt gekrümmte Polyliniensegmente im Modus 'fortlaufend entlang Polylinie'
/// Version 1.1   th@hsbCAD.de   04.08.2009
/// Elementtools appended, requires HuS-Bohrung Version 1.1
/// Version 1.0   th@hsbCAD.de   04.08.2009
/// initial



// basics and props
	U(1,"mm");
	double dEps =U(.1);
	String sArNY[] = { T("|No|"), T("|Yes|")};

	PropDouble dDiameter(4,U(12), T("|Diameter|"));
	PropDouble dDepth(5,U(12), T("|Depth|"));
	PropDouble dDiameterSink(6,U(0), T("|Diameter|")+ " " + T("|Sinkhole|"));
	PropDouble dDepthSink(7,U(0), T("|Depth|") + " " + T("|Sinkhole|"));
	String sArDirection[] = {T("|Perpendicular to UCS|"), T("|Perpendicular to ECS|")};
	PropString sDirection(1, sArDirection, T("|Drill Direction|"));
	
	PropDouble dDistr(2,U(300), T("|Distribution Offset|"));			
	PropDouble dEdgeOuter(0,U(150), T("|Offset outer Edge|"));
	PropDouble dEdgeXAxis(8,U(30), T("|Offset X-Axis|"));
	PropDouble dEdgeInner(1,U(100), T("|Offset inner Edge|"));
	PropDouble dGap(3,U(5), T("|Allowed Gap|"));		

	String sArMode[] = {T("|Continuos along Polyline|"), T("|Continuos along Segments|"), T("|Centered on Segment|")};
	PropString sMode(0, sArMode, T("|Distribution Mode|"));

	String propNameZone = T("|Zone|");
	int nArZn[] = {-5,-4,-3,-2,-1,0,1,2,3,4,5};
	PropInt nZn(1,nArZn,T("|Zone|"),5);
	String sArCNC[] ={"Hundegger", "MFB", T("|Both|")};
	PropString sCNC(5,sArCNC,T("|CNC Assignment|"));
	PropInt nToolingIndex(2,1,T("|Toolindex|"));

	PropString sLayerGroup(4, "T", T("|Group, Layername or Zone Character|"));	
	sLayerGroup.setDescription(T("|Valid entries are existing group names (i.e. House\Roof\Rafter), Layernames or zone characters.|"));

	PropString sPreview(2, sArNY, T("|Show Preview|"),1);	
	PropInt nColor(0, 3, T("|Color|"));	
	PropString sDimStyle(3, _DimStyles, T("|Dimstyle|"));
			
// on insert
	if (_bOnInsert)
	{
	// on insertion set properties from execute key if applicable
		// set properties from catalog
		if (_kExecuteKey != "")
			setPropValuesFromCatalog(_kExecuteKey);		
		
		if (insertCycleCount()>1) { eraseInstance(); return; }
		showDialog();		

		Entity ents[0];		
		PrEntity  ssE(T("|Select genbeam(s)|"),Beam());
		ssE.addAllowedClass(Sheet());
		ssE.addAllowedClass(Sip());
		
		if (ssE.go())
			ents = ssE.set();
		for (int i=0;i< ents.length();i++)
		{
			GenBeam gb = (GenBeam)ents[i];
			if (!gb.bIsDummy())
				_Entity.append(ents[i]);
			else
				reportMessage("\n" + T("|Dummy from selection set excluded|"));
		}

		PrEntity  ssPl(T("|Select pline(s)|"),EntPLine());
		ents.setLength(0);
		if (ssPl.go())
			_Entity.append(ssPl.set());
		return;
	}
// end on insert	
	


// declare Standards
	Vector3d vx, vy, vz;
	vx = _XU;
	vy = _YU;
	vz = _ZU;
	
	vz.vis(_Pt0,150);

// ints
	int nMode = sArMode.find(sMode);
	int nDirection = sArDirection.find(sDirection);
	int nPreview = sArNY.find(sPreview);

// Display
	Display dp(nColor);
	dp.dimStyle(sDimStyle);

// declare tsl props
	TslInst tsl;
	String sScriptName = "HuS-Bohrung"; // name of the script
	Vector3d vecUcsX = _XU;
	Vector3d vecUcsY = _YU;
	Beam bmAr[0];
	Entity entAr[1];
	Point3d ptAr[1];
	int nArProps[0];
	double dArProps[0];
	String sArProps[0];	
	Map mapTsl;
	
	dArProps.append(dDiameter);
	dArProps.append(dDepth);
	dArProps.append(dDiameterSink);
	dArProps.append(dDepthSink);		
			
	nArProps.append(nColor);
	nArProps.append(nZn);
	nArProps.append(nToolingIndex);	
	
	sArProps.append(sDirection);	
	sArProps.append(sLayerGroup);
	sArProps.append(sCNC);

		
// add triggers
	String sTrigger[] = {T("|Add GenBeam|"),T("|Remove GenBeam|"),T("|Add Polyline|"),T("|Remove Polyline|"),"---------", T("|Generate Drills|")};
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);

// trigger0: 
	if (_bOnRecalc && _kExecuteKey==sTrigger[0]) 
	{
		PrEntity ssE(T("|Select entity (Beam, Sheet or Panel)|"), Beam());
		ssE.addAllowedClass(Sheet());
		ssE.addAllowedClass(Sip());		
  		if (ssE.go())
		{
			Entity ents[0];
    		ents = ssE.set();
			for (int i=0;i< ents.length();i++)
			{
				GenBeam gb = (GenBeam)ents[i];
				if (!gb.bIsDummy() && _Entity.find(ents[i]) < 0)
					_Entity.append(ents[i]);
				else if (gb.bIsDummy())
					reportMessage("\n" + T("|Dummy from selection set excluded|"));
			}					
		}	

	}
// trigger1: 
	if (_bOnRecalc && _kExecuteKey==sTrigger[1]) 
	{
		PrEntity ssE(T("|Select entity (Beam, Sheet or Panel)|"), Beam());
		ssE.addAllowedClass(Sheet());
		ssE.addAllowedClass(Sip());		
  		if (ssE.go())
		{
			Entity ents[0];
    		ents = ssE.set();
			for (int i = 0; i < ents.length(); i++)
			{
				int n = _Entity.find(ents[i]);
				if(n > -1)
					_Entity.removeAt(n);
			}
		}	

	}
// trigger2: 
	if (_bOnRecalc && _kExecuteKey==sTrigger[2]) 
	{
		PrEntity ssE(T("|Select a Polyline|"), EntPLine());	
  		if (ssE.go())
		{
			Entity ents[0];
    		ents = ssE.set();
			for (int i = 0; i < ents.length(); i++)
				if(_Entity.find(ents[i]) < 0)
					_Entity.append(ents[i]);
		}		
	}
// trigger3: 
	if (_bOnRecalc && _kExecuteKey==sTrigger[3]) 
	{
		PrEntity ssE(T("|Select a Polyline|"), EntPLine());	
  		if (ssE.go())
		{
			Entity ents[0];
    		ents = ssE.set();
			for (int i = 0; i < ents.length(); i++)
			{
				int n = _Entity.find(ents[i]);
				if(n > -1)
					_Entity.removeAt(n);
			}
		}	
	}
	
// the bounds, used for preview dimensioning
	PlaneProfile	ppBounds;
	Point3d ptDrillCollection[0];
	
// declare the max edge
	double dEdgeMax = dEdgeOuter;
	double dEdgeMin = dEdgeInner;
	if (dEdgeOuter< dEdgeInner)
	{
		 dEdgeMax = dEdgeInner;
		 dEdgeMin = dEdgeOuter;	
	}

// the reference plane
	Plane pnRef(_Pt0,vz);
	
// get genbeams and plines
	PlaneProfile profiles[0];
	GenBeam gb[0];
	PLine plines[0];
	
	for (int i=0; i<_Entity.length(); i++)
	{
		setDependencyOnEntity(_Entity[i]);
		if (_Entity[i].bIsKindOf(EntPLine()))
		{
			EntPLine epl = (EntPLine)_Entity[i];
			plines.append(epl.getPLine());
		}
		if (_Entity[i].bIsKindOf(GenBeam()))
		{
			GenBeam gbThis = (GenBeam)_Entity[i];
			gb.append(gbThis);
			profiles.append(gbThis.realBody().shadowProfile(pnRef));
		}
	}
	
// get the outer contour of all genbeams and reassign to profiles
	for (int p=0; p<profiles.length(); p++)
	{
		PLine plRings[] = profiles[p].allRings();
		int bIsOp[] =  profiles[p].ringIsOpening();
		PLine plThis;
		for (int r=0; r<plRings.length(); r++)
			if (!bIsOp[r] && plThis.area()<plRings[r].area())
				plThis = plRings[r];
		profiles[p] = PlaneProfile(plThis);		
	}		
	
	
// loop all profiles (genbeams)
	for (int p=0; p<profiles.length(); p++)
	{
		// collect boundaries
		if (ppBounds.area() < pow(dEps,2))
			ppBounds = profiles[p];
		else
			ppBounds.unionWith(profiles[p]);
		
		
		// expand the contour of the body to find intersecting
		// find intersecting 
		PlaneProfile ppThis = profiles[p];
		PlaneProfile ppFinal = profiles[p];
		
	// shrink the prefinal shape anisotrop
		// get all mid grips
		Point3d ptMidGrip[] = ppFinal.getGripEdgeMidPoints();
		for (int i=0; i<ptMidGrip.length(); i++)
		{
			PlaneProfile ppTmp =ppFinal;
			ppTmp.shrink(dEps);
			Point3d ptNext = ppTmp.closestPointTo(ptMidGrip[i]);
			
			Vector3d  vMove = ptNext-ptMidGrip[i];
			vMove.normalize();
			vMove.vis(ptNext,i);
			
			double dMove = dEdgeMin;
			if (abs(gb[p].vecX().dotProduct(vMove))>=.5)
				dMove = dEdgeXAxis;
			ppFinal.moveGripEdgeMidPointAt(i, vMove*dMove);		
			
		}
		ppFinal.vis(p);
		//ppFinal.shrink(dEdgeMin);
		ppThis.shrink(-(dGap+dEps));


		ppFinal.vis(p);
		
		PlaneProfile ppIntersect;
		for (int q=0; q<profiles.length(); q++)
		{
			if (p==q)continue;
			PlaneProfile	ppOther = profiles[q];
			ppOther.intersectWith(ppThis);
			ppIntersect.unionWith(ppOther);
			if (ppOther.area()>pow(dEps,2))
			{
				// get a point on the outer contour of the contacting
				LineSeg ls = ppOther.extentInDir(vx);
				ppOther = profiles[q];
				Point3d ptNext = ppOther.closestPointTo(ls.ptMid());
				//ptNext.vis(2);
				
				// get all mid grips
				Point3d ptMidGrip[] = ppOther.getGripEdgeMidPoints();
				
				// determine which point is closest to ptNext
				int nInd = -1;
				double dDistMin = 0;
				for (int i=0; i<ptMidGrip.length(); i++) 
				{
					Point3d pt = ptMidGrip[i];
					pt.vis();
					double dDist = Vector3d(ptNext-pt).length();
					if (i==0 || dDist<dDistMin)
					{
						dDistMin = dDist;
						nInd = i;
					}
				}
				
			//	ppFinal.transformBy(vz*U(100));
			//ppFinal.vis(p);
				
				Vector3d vMove = ptNext-ls.ptMid();
				vMove.normalize();
				vMove.vis(ptNext,nInd);
				ppOther.moveGripEdgeMidPointAt(nInd, vMove*dEdgeMax);
				//ppOther.transformBy(vz*U(150));
				//ppOther.vis(2);
				ppFinal.subtractProfile(ppOther);
			}
		}
		//if (_bOnDebug) ppFinal.transformBy(vz*U(100));
		ppFinal.vis(p);

	
		PLine plFinal[] = ppFinal.allRings();

		// loop all plines and find valid segments
		for (int q=0; q<plines.length(); q++)
		{
			// project the points of the pline onto the profile
			plines[q].projectPointsToPlane(pnRef,vz);

			// the linesegments found in one pline
			LineSeg ls[0];
			
			PLine plShape = plines[q];
			plShape.convertToLineApprox(U(1));
			Point3d pnts[] = plShape.vertexPoints(false);
			
			
			PLine pl(vz);
			for (int i=0; i<pnts.length()-1; i++)
			{
				// test segments
				//pnts[i].vis(3);
				//pnts[i+1].vis(4);
				
				Vector3d  vxSeg, vySeg;
				vxSeg = pnts[i+1]-pnts[i];
				vxSeg.normalize();
				vySeg = vxSeg.crossProduct(-vz);
				vxSeg.vis((pnts[i+1]+pnts[i])/2,1);
				vySeg.vis((pnts[i+1]+pnts[i])/2,3);
				
				
				int bIsInside0 = ppFinal.pointInProfile(pnts[i])!=_kPointOutsideProfile;
				int bIsInside1 = ppFinal.pointInProfile(pnts[i+1])!=_kPointOutsideProfile;
				
				Point3d ptInt[0];
				for (int r=0; r<plFinal.length(); r++)
				{
					
					Point3d ptTmp[] = plFinal[r].intersectPoints(Plane(pnts[i],vySeg));
					for (int t=0; t<ptTmp.length(); t++)	
					{
						ptTmp[t].vis(84);
						if (plines[q].isOn(ptTmp[t]))
							ptInt.append(ptTmp[t]);	
					}
					PLine plDebug = plFinal[r];
					plDebug.transformBy(vz*U(100));
					plDebug.vis(66);		
				}
				ptInt = Line(pnts[i],vxSeg).orderPoints(ptInt);
				
				if ( bIsInside0 && bIsInside1)
					ls.append(LineSeg(pnts[i],pnts[i+1]));
				else if ((bIsInside0 && !bIsInside1)||(!bIsInside0 && bIsInside1))
				{
					for (int r=0; r<ptInt .length(); r++)ptInt [r].vis(r);
						
					if (ptInt.length()>0 && bIsInside0)
					{
						ls.append(LineSeg(pnts[i],ptInt[ptInt.length()-1]));
						//vxSeg.vis(ptInt[ptInt.length()-1],3);	
					}
					else if (ptInt.length()>0 && bIsInside1)
					{	
						ls.append(LineSeg(ptInt[0],pnts[i+1]));			
						//vxSeg.vis(ptInt[0],4);	
					}
				}							
				else if (!bIsInside0 && !bIsInside1 && ptInt.length()>1)
				{
					// test if there is any outside parallel segment
					Vector3d v1,v2;
					v1 = (ptInt[ptInt.length()-1]+ptInt[0])/2-pnts[i];
					v2 = (ptInt[ptInt.length()-1]+ptInt[0])/2-pnts[i+1];
					if (!v1.isCodirectionalTo(v2))
						ls.append(LineSeg(ptInt[0],ptInt[ptInt.length()-1]));
				}
			}	


			if (_bOnDebug) 
				reportNotice("\nPLine " + q + " contained " +pnts.length() + " points. " + ls.length() + " segments have been collected");

			
			// collect segments which could build a pline
			PLine plSegs[0];
			for (int l=0; l<ls.length(); l++) 
			{
				// the first in list is always valid
				if (l==0)
				{
					plSegs.append(PLine(ls[l].ptStart(),ls[l].ptEnd()));
				}
				// the next segment continues the last pline	
				else if (Vector3d(ls[l].ptStart()-ls[l-1].ptEnd()).length()<dEps && nMode==0)
				{
					plSegs[plSegs.length()-1].addVertex(ls[l].ptEnd());
				}
				// the next segment continues the last pline to it's first vertex	
				else if (l==ls.length()-1 && 
					Vector3d(ls[l].ptEnd()-ls[0].ptStart()).length()<dEps &&
					Vector3d(ls[l].ptStart()-ls[l-1].ptEnd()).length()<dEps && nMode==0)
					plSegs[plSegs.length()-1].addVertex(ls[0].ptStart());
				// the next segment conrtinues the last pline at it's beginning	
				else if (l==ls.length()-1 && 
					Vector3d(ls[l].ptEnd()-ls[0].ptStart()).length()<dEps &&
					Vector3d(ls[l].ptStart()-ls[l-1].ptEnd()).length()>=dEps && nMode==0)
				{	
					PLine plThis = plSegs[plSegs.length()-1];
					// shift the verteces
					Point3d pt[0];
					pt.append(ls[l].ptStart());
					pt.append(plThis.vertexPoints(true));
					plThis = PLine(vz);
					for (int x=0; x<pt.length(); x++)
						plThis.addVertex(pt[x]);
					plSegs[plSegs.length()-1]=plThis;		
				}	
				// none of the continue rules was applicable. collect a new pline			
				else
				{
					plSegs.append(PLine(ls[l].ptStart(),ls[l].ptEnd()));	
				}
			}	
			
			if (_bOnDebug) reportNotice("\nPLine " + q + " was separated into " +plSegs.length() + " segments");
			
			
			// a set of plines was collected		
			for (int l=0; l<plSegs.length(); l++) 
			{			
				// the verteces of the segmented pline
				Point3d ptSeg[] = plSegs[l].vertexPoints(false);

				// the collection of drill start points
				Point3d ptDrill[0];
				// distribution start point
				if (ptSeg.length()<1)continue;
				
				// centered
				if (nMode ==2)
				{
					ptDrill.append((ptSeg[0]+ptSeg[ptSeg.length()-1])/2);			
				}
				// continuos
				else
				{
					ptDrill.append(ptSeg[0]);
				
					// the ref index
					int nInd=0;
					
					// calculate distribution
					int n = plSegs[l].length()/dDistr;
					
					if (n<1)continue;
					double d = plSegs[l].length()/(n+1);
	
					int cnt;
					double dDistanceToPrevious;
					Point3d ptLast = ptSeg[0];;
					for (int x=0; x<ptSeg.length()-1; x++)
					{
						// ignore very short segments
						if (Vector3d(ptSeg[x]-ptSeg[x+1]).length()<dEps)continue;
	
						PLine plTest(ptSeg[x+1],ptSeg[x]);
						
						Vector3d vxSeg = ptSeg[	x+1]-ptSeg[x];
						double dSeg = vxSeg.length();
						vxSeg.normalize();
						//vxSeg.vis(ptLast,x+1);
						Point3d ptTest =ptLast+vxSeg*(d-dDistanceToPrevious);//(d-dRemaining);
						ptTest.vis(4);
						while(plTest.isOn(ptTest) && cnt<1000)
						{
							dDistanceToPrevious=0;
							ptDrill.append(ptTest);
							ptLast = ptTest;
							ptTest.vis(6);
							ptTest.transformBy(vxSeg*(d-dDistanceToPrevious));		
							cnt++;
						}
						dDistanceToPrevious += Vector3d(ptSeg[x+1]-ptLast).length();
						ptLast = ptSeg[x+1];
						ptLast .vis(12);
					}// next x
				}
				
				
				Vector3d vxDrill = -gb[p].vecD(vz);

				double dDrillDepth = dDepth;
				if (dDrillDepth<=0) dDrillDepth= gb[p].dD(vxDrill);
				
				Plane pnThis(gb[p].ptCenSolid(), -vxDrill);
				PlaneProfile ppProtect;
				
				// append drills, check doublettes
				for (int x=0; x<ptDrill.length(); x++)
				{
					// project point to genbeam surface
					Point3d ptThis = Line(ptDrill[x],vz).intersect(pnThis,.5*gb[p].dD(vz));		
					Point3d ptOther = Line(ptDrill[x],vz).intersect(pnThis,-.5*gb[p].dD(vz));	
					ptThis.vis(p+1);
					ptDrillCollection.append(ptThis);
					
					// the protection diameter
					int bDo;
					double dProtectDiam = dDiameter;
					if (dDiameterSink>dDiameter) dProtectDiam =dDiameterSink;
					PLine plDrillCirc(vxDrill);
					plDrillCirc.createCircle(ptThis, vxDrill, dDiameterSink/2);
					if (ppProtect.area()<pow(dEps,2))
					{
						ptThis.vis(p+1);	
						ppProtect = PlaneProfile(plDrillCirc);	
						bDo = true;
					}
					else if (ppProtect.pointInProfile(ptThis) == _kPointOutsideProfile)
					{
						ptThis.vis(p+1);	
						ppProtect.unionWith(PlaneProfile(plDrillCirc));
						bDo = true;							
					}
					
					
					// the drill points
					Point3d ptDrillStart = ptThis;
					Point3d ptDrillEnd = ptOther;
					
					
					// ecs direction
					if (nDirection == 1) 
					{
						ptDrillEnd = ptDrillStart +vxDrill*dDrillDepth;
					}					
					
					
					Vector3d vxThis = ptDrillEnd-ptDrillStart;
					vxThis.normalize();
					
					// show a preview
					if (bDo && nPreview==1)
					{
						
						if (dDepth > 0) ptDrillEnd = ptDrillStart+vxThis*dDepth;
						Body bd(ptDrillStart , ptDrillEnd , dDiameter/2);
						
						if (dDiameterSink>dDiameter && dDepthSink>0)
							bd.addPart(Body(ptDrillStart-vxThis*dDepthSink , ptDrillStart +vxThis*dDepthSink, dDiameterSink/2));
						bd.addTool(Cut(ptDrillStart, gb[p].vecD(vz)),0);
						bd.addTool(Cut(ptDrillEnd, -gb[p].vecD(vz)),0);
						dp.draw(bd);
					}
					
					// fire the single drill
					if (bDo && (_bOnRecalc && _kExecuteKey==sTrigger[5]))
					{
						entAr[0] = gb[p];
						ptAr[0] = ptThis;
						mapTsl.setVector3d("vz",-vxThis);
						tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,bmAr, entAr,ptAr,
							nArProps, dArProps,sArProps, _kModelSpace, mapTsl);
					}
					
				}
				//ppProtect.vis(3);
			}// next l
		}// next q of plines		
	}// next p of genbeams	


	
// erase instance after generation	
	if (_bOnRecalc && _kExecuteKey==sTrigger[5])
	{
		eraseInstance();
		return;	
		
	}	
// alert user of preview mode and dim
	else if (nPreview==1)
	{	
	// dimension the bounds
		LineSeg lsBounds = ppBounds.extentInDir(vx);		
		
	// relocate _Pt0
		_Pt0 = lsBounds.ptStart()-vx*2 * dp.textLengthForStyle("2000", sDimStyle)-vy*3 * dp.textHeightForStyle("O", sDimStyle);	

		Point3d ptDim[0];
		ptDim.append(lsBounds.ptStart());
		ptDim.append(lsBounds.ptEnd());
		ptDim.append(ptDrillCollection);
		
		DimLine dlVertical(_Pt0, vy, -vx);
		ptDim.append(dlVertical.collectDimPoints(gb,_kLeftAndRight));
		dlVertical.collectDimPoints(gb,_kLeftAndRight);
		Dim dimVertical(dlVertical,ptDim,"<>","<>",_kDimPar,_kDimPerp);
		dimVertical.setReadDirection(-vx+vy);
		dp.draw(dimVertical);
	
		DimLine dlHorizontal(_Pt0, vx, vy);
		ptDim.append(dlHorizontal.collectDimPoints(gb,_kLeftAndRight));
		Dim dimHorizontal(dlHorizontal,ptDim,"<>","<>",_kDimPar,_kDimPerp);
		dp.draw(dimHorizontal);

			


		dp.color(1);
		dp.textHeight(U(50));
		dp.draw(T("|Preview|") +" " + scriptName(), _Pt0,_XW,_YW,-1,0);
		dp.draw(T("|Right click -> Custom -> Generate drills|"), _Pt0,_XW,_YW,-1,-3);			
		
	}


	




#End
#BeginThumbnail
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
:K=EXNO[[4+2VEAM@DD\:DJK9^\/]JDRC_]D_
`





#End
