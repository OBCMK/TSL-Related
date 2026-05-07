#Version 8
#BeginDescription
/// Version 2.7   th@hsbCAD.de   04.02.2010
/// bugfix mehrere Deckenebenen











#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 2
#MinorVersion 7
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses TSL verschraubt Wände vertikal. Es sind die Wände der oberen Etage zu wählen.
/// </summary>

/// <insert Lang=de>
/// Zum Einfügen des TSL's wählen Sie bitte die oberen Elemente der zu verbindenen Elemenete. Das Programm
/// filtert automatsich alle Elemente unterhalb der gewählten und prüft mögliche Einfügepunkte.
/// </insert>

/// <remark Lang=en>
/// Requires LUX-Balkenbohrung and hsbTslDim
/// </remark>

/// <remark Lang=en>
/// Lux Haus  design copyright applies
/// </remark>

/// <History Lang=de>
/// Version 2.7   th@hsbCAD.de   04.02.2010
/// bugfix mehrere Deckenebenen
/// Version 2.6   A.L.   11.12.2009
/// Deckenrücksprung von 75 auf 80 mm geä.
/// Version 2.5   A.L.   11.12.2009
/// obere Bohrung im Untergurt von 16 auf 21 mm geä.
/// Version 2.4   th@hsbCAD.de   27.11.2009
/// Sperrbereiche von Deckenbalken berücksichtigt
/// Version 2.3   th@hsbCAD.de   20.11.2009
/// Geschossverschraubung verbessert
/// Version 2.2   th@hsbCAD.de   19.11.2009
/// Geschossverschraubung ergänzt
/// Version 2.1   th@hsbCAD.de   10.09.2009
/// bugfix sehr kurze verteilungsbereiche
/// Version 2.0   th@hsbCAD.de   19.08.2009
/// bugfix geteilte Unter/Obergurte 
/// bugfix Dummies
/// Version 1.9   th@hsbCAD.de   16.07.2009
/// - Parameterübergabe für Gewindehülse ergänzt
/// - Innenwände werden ausgefiltert
/// Version 1.8   th@hsbCAD.de   28.05.2009
/// - Toleranzen bei der Erkennung darunter liegender Elemente ergänzt
/// Version 1.7   th@hsbCAD.de   07.05.2009
/// - Bohrungstiefe korrigiert
/// - Abhängigkeiten zwischen ausgerichteten Bohrungen veröffentlicht (die jeweils andere zugeordnete Bohrung richtet
///   sich nach Griffverschiebung mit der gewähltren Bohrung aus) 
/// Bemmassungsskalierung ergänzt
/// Version 1.6   AL   27.04.2009
/// Bemmassungsfarbe weiß (7) wird jetz übergeben
/// Version 1.5   th@hsbCAD.de   17.04.2009
/// Bemmassungsskalierung ergänzt
/// Version 1.4   th@hsbCAD.de   17.04.2009
/// neue Eigenschaft Bohrungsdurchmesser oben korrigiert
/// Version 1.3   th@hsbCAD.de   16.04.2009
/// Eckenerkennung verbessert. Es werden nur noch kontaktierende Elemente mit paralleler Ausrichtung
/// in den Auswahlsatz aufgenommen.
/// Bemassungsoptionen angepaßt
/// Version 1.2   th@hsbCAD.de   16.04.2009
/// neue Eigenschaft Bohrungsdurchmesser oben
/// Version 1.1   th@hsbCAD.de   19.09.2008
/// - Bemassung ergänzt
/// - Verteilung korrigiert
/// - Kontaktflächen-Erkennung verbessert
/// Version 1.0   aj@hsb-cad.com    11.07.2008   
///    - verschraubt Wände vertikal. Es sind die Wände der oberen Etage zu wählen.


// basics and props
	U(1,"mm");
	double dEps = U(0.01);

	int nDebug = 0;
	
	String sArNY[] = { T("No"), T("Yes")};
	//PropInt nXX(0, 0, T("Int"));
	//PropDouble dXX(0, 0, T("Double"));
	PropDouble dDrillDiamTop (5, U(21), T("|Drill Diameter|") + T("|Top|"));
	PropDouble dDrillDiam (0, U(21), T("|Drill Diameter|"));
	PropDouble dDepthSinkhole(1, U(10), T("|Depth Sinkhole|"));
	PropDouble dDiameterSinkhole(2, U(63), T("|Diameter Sinkhole|"));
	PropDouble dOffsetAxis(3,U(0),T("|Offset Axis|"));
	PropDouble dDistribution(4,U(1250),T("|Distribution|"));

	PropString sDimStyle(0,_DimStyles,T("|Dimstyle|"));
		
	double dOffsetNext=U(40);
	double dDistBoxToEdge=U(80);

	
	//PropDouble dDiameterSinkhole(4,U(63),T("|Nut Size|"));	
	//PropDouble dOffsetInt(5,U(300),T("|Offset Interior Walls|"));
	
	
	String sExtCode[] = {"A","B","C","D","E","F","G","H"};
	double dMinDistance=U(100); // Minimun distance between the two floors
	double dMaxDistance=U(400); // Maximun distance between the two floors
// on insert
	if (_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }
		
		if (_DimStyles.find("HSB25")>-1)
			sDimStyle.set("HSB25");
		showDialog();
		// selection of element		
		PrEntity ssEl(T("Select Element(s)"), ElementWallSF());
  		if (ssEl.go())
	    		_Element = ssEl.elementSet();

		return;
	}
//end on insert________________________________________________________________________________
	
// declare standards
	if (_Element.length() < 1)
	{
		eraseInstance();
		return;
	}
	
	
// declare the tsl props
	TslInst tslFloor;
	Vector3d vUcsXFloor = _XW;
	Vector3d vUcsYFloor = _YW;
	Beam bmArFloor[0];
	Entity entArFloor[1];
	Point3d ptArFloor[1];
	int nArPropsFloor[0];
	double dArPropsFloor[0];
	String sArPropsFloor[0];
	Map mapTslFloor;
	String sScriptnameFloor = "LUX-DE_GeschossVerschraubung";	
	
	dArPropsFloor.append(U(160));// width
	dArPropsFloor.append(U(160));// length
	dArPropsFloor.append(U(0));// offset y
	dArPropsFloor.append(U(0));// offset x
				
	for (int n=0; n<_Element.length(); n++)
	{
		Element el=_Element[n];
		Point3d ptOrg;
		Vector3d vx,vy,vz;
		ptOrg = el.ptOrg();	
		_Pt0 = ptOrg;
		vx=el.vecX();
		vy=el.vecY();
		vz=el.vecZ();
		
		vx.vis(ptOrg, 1);
		vy.vis(ptOrg, 3);
		vz.vis(ptOrg, 150);
		
		//assignToElementGroup(el, TRUE,0, 'E');	

	// the ref point from the zone
		Point3d ptRef = _Pt0;
		ptRef.vis(2);
	
	// find all elements interfering
		Group grElements [] = Group().allElementGroups();
		Element elSF[0];
		Element elRoof[0];
	
	// get beams of selected element
		Beam bm[] = el.beam();
		Beam bmH[] = vy.filterBeamsPerpendicularSort(bm);
	
	// relevant beam
		if (bmH.length() < 1)
		{
			return;//									stop execution, no beam found	
		}
	
	// the bottom body: used for contact detection
		Body bdBottom;
			
	// assign lowest non dummy to be the ref beam		
		Beam bmBottom = bmH[0];
		for(int i = 0; i <bmH.length(); i++)
			if (!bmH[i].bIsDummy())
			{
				bmBottom = bmH[i];
				//bdBottom.addPart(bmBottom.realBody());
				break;
			}
		
	//Check for more than one Bottom Plate
		Beam bmAllBottom[0];
		for(int i = 0; i <bmH.length(); i++)
			if (abs(vy.dotProduct(bmH[i].ptCen()-bmBottom.ptCen()))<U(1) && !bmH[i].bIsDummy())
			{
				bmAllBottom.append(bmH[i]);
				Body bd = bmH[i].realBody();
				
				// shorten the contact body to ensure that the length offset will be used on splitted beams
			//	bd.addTool(Cut(bmH[i].ptCenSolid()-bmH[i].vecX()*(.5*bmH[i].solidLength()-dEps), -bmH[i].vecX()),0);
			//	bd.addTool(Cut(bmH[i].ptCenSolid()+bmH[i].vecX()*(.5*bmH[i].solidLength()-dEps), bmH[i].vecX()),0);
				bdBottom.addPart(bd);
			}		
	
	// remaining beams
		Beam bmRest[0];
		for(int i = 0; i <bm.length(); i++)
			if (bmAllBottom.find(bm[i])<0 && !bm[i].bIsDummy())
			//if (bm[i] != bmBottom && !bm[i].bIsDummy())
				bmRest.append(bm[i]);

		//bdBottom.vis(3);



	// identify protected areas
		PlaneProfile ppProtected;


	// filter beams which make contact to the top beam
		for (int b=0; b<bmAllBottom.length(); b++)
		{
				
			Beam bmContact[] = bmAllBottom[b].filterBeamsCapsuleIntersect(bmRest);
			for(int i = 0; i <bmContact.length(); i++)
			{
				//bmContact[i].realBody().vis(44);
				PlaneProfile pp = bmContact[i].realBody().extractContactFaceInPlane(Plane(bmAllBottom[b].ptCen(),vy),U(100));
				//PlaneProfile pp = bmContact[i].realBody().shadowProfile(Plane(bmAllBottom[b].ptCen(),vy));
				pp.shrink(-dOffsetNext);
				if (ppProtected.area()< U(1)*U(1))
					ppProtected = pp;
				else
					ppProtected.unionWith(pp);
			}
		}
		ppProtected.vis(1);
		
	// collect relevant protected tsl's of element
		TslInst tslList[] = el.tslInstAttached();
		for (int t = 0; t < tslList.length(); t++)
		{
			Map mapTsl = tslList[t].map();
			PlaneProfile pp;
			if (mapTsl.hasPLine("plProtected"))
				pp = PlaneProfile(mapTsl.getPLine("plProtected"));
			if (ppProtected.area()< U(10))
				ppProtected = pp;
			else
				ppProtected.unionWith(pp);				
		}// next t


		
		PLine plAllRings[]=ppProtected.allRings();
		int nIsOpening[]=ppProtected.ringIsOpening();
		
		for (int i=0; i<plAllRings.length(); i++)
		{
			if (nIsOpening[i])
			{
				PlaneProfile ppAux(plAllRings[i]);
				ppAux.shrink(-dDiameterSinkhole);
			}
		}
		
	// PlaneProfile with the shape of the Main element minus the offset on the edges
		PlaneProfile ppEl(el.plOutlineWall());
		LineSeg lsEl = ppEl.extentInDir(vx);
		
		PLine plValid(vy);
		LineSeg lsValid(lsEl.ptStart() - vx * dOffsetNext - vz * U(400), lsEl.ptStart() + vx * dOffsetNext + vz * U(400));
		plValid.createRectangle(lsValid,vx,vz);
		//PlaneProfile ppSubstract (plValid);
		
		ppEl.joinRing(plValid, TRUE);		//Remove the ring of the left side
		
		lsValid=LineSeg(lsEl.ptEnd() - vx * dOffsetNext - vz * U(400), lsEl.ptEnd() + vx * dOffsetNext + vz * U(400));
		plValid.createRectangle(lsValid,vx,vz);
		
		ppEl.joinRing(plValid, TRUE);		//Remove the ring of the right side

	// collect all roof elements below this element
		for (int e=0;e<grElements.length();e++)
		{
			Element elGr = grElements[e].elementLinked();
			if (elGr.bIsKindOf(ElementRoof()) && vy.dotProduct((ptOrg-vy*U(10))-elGr.ptOrg())>dEps)
			{
				elRoof.append((ElementRoof)elGr);
			}
		}


	// collect all floorbeams
		Beam bmFloor[0];
		for (int r=0; r<elRoof.length(); r++)
		{
			bmFloor.append(elRoof[r].beam());
		}


	//Loop for all the elements than were selected
		for (int e=0;e<grElements.length();e++)
		{
			Element elGr = grElements[e].elementLinked();
		// stickframe element	
			if (elGr.bIsKindOf(ElementWallSF()))
			{	
			// the width of the beamcut of the geschossverschraubung
				double dWidthFloorBox = U(100);
				if (elGr.code()=="F")dWidthFloorBox = U(160);
				
							
				LineSeg ls = PlaneProfile(elGr.plEnvelope()).extentInDir(elGr.vecX());
				Point3d pt[0];
				pt.append(ls.ptStart());
				pt.append(ls.ptEnd());
				pt = Line(ptOrg,elGr.vecY()).orderPoints(pt);
				if (pt.length()<2)continue;
				double dDistBottom, dDistTop;
				dDistBottom = elGr.vecY().dotProduct(ptRef-pt[1]);
				//dDistTop = elGr.vecY().dotProduct(pt[1]-ptRef);
				
				//if (dDistBottom < -dMinDistance && dDistTop>-dMinDistance && !(sExtCode.find(elGr.code()))>-1 )//+el.dBeamWidth() && elGr.vecX().isParallelTo(vx)
				if (dDistBottom>dMinDistance && dDistBottom<dMaxDistance && vx.isParallelTo(elGr.vecX()) && (sExtCode.find(elGr.code())>-1))
				{
					
					PlaneProfile ppElUnder(elGr.plOutlineWall());
					
					// it appears that the pp.intersect does not work under some rare conditions
					PlaneProfile ppTest = ppElUnder;
					ppTest.intersectWith(ppEl);
					if (ppTest.area() < pow(dEps,2))
						ppElUnder.transformBy((_XW+_YW)*dEps);	

				//if the wall is under the main wall, find the intersection plane profile
					ppElUnder.intersectWith(ppEl);
					if (ppElUnder.area() > pow(dEps,2))
					{
						elGr.plOutlineWall().vis(e);
						// get beams
						Beam bm[] = elGr.beam();
						Beam bmH[] = (-elGr.vecY()).filterBeamsPerpendicularSort(bm);
				
					// relevant beam, skip this wall, no beam found	
						if (bmH.length() < 1)	continue;					

					// extract contact face of bottom beam //th 19.09.2008
						PlaneProfile ppBottomBeam = bdBottom.extractContactFaceInPlane(Plane(bmBottom.ptCen()-vy*.5*bmBottom.dD(vy),vy),U(1));
						ppEl.intersectWith(ppBottomBeam );
						
						ppEl.transformBy(-vy*U(100));
						
						ppEl .vis(5);			
					// find the top most non dummy							
						Beam bmTop;
						for(int i = 0; i <bmH.length(); i++)
							if (!bmH[i].bIsDummy())
							{
								bmTop = bmH[i];
								break;	
							}
						//bmTop.realBody().vis(2);
								
						
					//Check for more than one Top Plate
						Beam bmAllTop[0];
						for(int i = 0; i <bmH.length(); i++)
							if (abs(vy.dotProduct(bmH[i].ptCen()-bmTop.ptCen()))<U(1) && !bmH[i].bIsDummy())
							{
								bmAllTop.append(bmH[i]);
							}						
						
						
						Beam bmRest[0];

						for(int i = 0; i <bm.length(); i++)
							if (bmAllTop.find(bm[i])<0 && !bm[i].bIsDummy())
							{
								bmRest.append(bm[i]);
								bm[i].realBody().vis(11);		
							}	
					
						CoordSys csPP (bmTop.ptCen(), vx, -vz, vy);
											
						PlaneProfile ppIntersection(csPP);
						for (int i=0; i<bmAllTop.length(); i++)
						{
							// extract contact face bottom/top side of beam //th 19.09.2008: if cut outs at top face need to be excluded set ppAux0 to an empty pp
							PlaneProfile ppAux0 = bmAllTop[i].realBody().extractContactFaceInPlane(Plane(bmAllTop[i].ptCen()-vy*.5*bmAllTop[i].dD(vy),vy),U(1));
							PlaneProfile ppAux1 = bmAllTop[i].realBody().extractContactFaceInPlane(Plane(bmAllTop[i].ptCen()+vy*.5*bmAllTop[i].dD(vy),vy),U(1));
							//PlaneProfile ppAux = bmTop.realBody().shadowProfile(Plane(bmTop.ptCen(),vy));
							ppAux0.unionWith(ppAux1);
							ppIntersection.unionWith(ppAux0);
						}					
						ppIntersection.intersectWith(ppEl);
					
						//Collect the protected areas of the conected element too
						TslInst tslList[] = elGr.tslInstAttached();
						for (int t = 0; t < tslList.length(); t++)
						{
							Map mapTsl = tslList[t].map();
							PlaneProfile pp;
							if (mapTsl.hasPLine("plProtected"))
								pp = PlaneProfile(mapTsl.getPLine("plProtected"));
							if (ppProtected.area()< pow(U(3),2))
								ppProtected = pp;
							else
								ppProtected.unionWith(pp);				
						}// next t
						
						// collect the floorbeams as protected are if perpendicular to main element
						for (int i=0; i<bmFloor.length(); i++)
						{
							if (bmFloor[i].vecX().isPerpendicularTo(el.vecX()))
							{
								PlaneProfile ppShadow = bmFloor[i].envelopeBody().shadowProfile(Plane(bmFloor[i].ptCen(),vy));	
								ppShadow.shrink(-dOffsetNext);
								if (ppProtected.area()< pow(U(3),2))
									ppProtected = ppShadow ;
								else
									ppProtected.unionWith(ppShadow );		
							}
						
						}
						
						ppIntersection.subtractProfile(ppProtected);
						ppIntersection.vis();
						
						PLine plAllRings[]=ppIntersection.allRings();
						int nIsOpening[]=ppIntersection.ringIsOpening();
						
						for (int i=0; i<plAllRings.length(); i++)
						{
							if (nIsOpening[i])
							{
								PlaneProfile ppAux(plAllRings[i]);
								ppAux.shrink(-dDiameterSinkhole);
								ppIntersection.subtractProfile(ppAux);
							}
						}
						
						//ppIntersection.shrink(-U(10)); //Just to visualize REMOVE at the end
						
					//Analyze the shape of the profile and remove the part with a smaler width
						LineSeg ls = ppIntersection.extentInDir(vx);
						Point3d ptStartDistribution=Line(bmBottom.ptCen()+vz*(dOffsetAxis), vx).closestPointTo(ls.ptStart());ptStartDistribution.vis(150);
						Point3d ptEndDistribution=Line(bmBottom.ptCen()+vz*(dOffsetAxis), vx).closestPointTo(ls.ptEnd());ptEndDistribution.vis(150);
						
						PLine plValidSinkHole(vy);
						LineSeg lsValidSinkHole(ptStartDistribution - .5*(vz-vx) * U(dDiameterSinkhole), ptEndDistribution +.5*(vz-vx) * U(dDiameterSinkhole));
						plValidSinkHole.createRectangle(lsValidSinkHole,vx,vz);
						PlaneProfile ppValidSinkHole(plValidSinkHole);
						
						ppIntersection.intersectWith(ppValidSinkHole);
						ppValidSinkHole.vis(3);
						
						int nFlag=0;
						int bFinish=TRUE;
						
						ls = ppIntersection.extentInDir(vx);
						Point3d ptStartPp=ls.ptStart();
						ptStartPp=Line(bmBottom.ptCen()+vz*(dOffsetAxis), vx).closestPointTo(ptStartPp);
						Point3d ptEndPp=ls.ptEnd();
						ptEndPp=Line(bmBottom.ptCen()+vz*(dOffsetAxis), vx).closestPointTo(ptEndPp);
						
						Point3d ptAreaSubstract[0];
						Point3d pt1=ptStartPp;

						do
						{
							if (vx.dotProduct(ptEndPp-pt1)<0)
							{
								bFinish=FALSE;
								break;
							}
							PLine plShapeSink(vy);
							LineSeg lsShapeSink(pt1- vz * U(dDiameterSinkhole)*0.5, pt1+ vx * (dDiameterSinkhole)*0.2  + vz * U(dDiameterSinkhole)*0.5);
							plShapeSink.createRectangle(lsShapeSink,vx,vz);
							PlaneProfile ppShapeSink(plShapeSink);
							
							PlaneProfile pp =ppShapeSink;
							
							pp.subtractProfile(ppIntersection);
							if (pp.area()>U(2)*U(2))
							{
								ppShapeSink.vis(2);
								ppIntersection.subtractProfile(ppShapeSink);
							}
							pt1=pt1+vx*(dDiameterSinkhole)*0.2;
							
						
						//Security check to avoid infinite loops
							nFlag++;
							if (nFlag>500)
								bFinish=FALSE;
						}while (bFinish);
						
						ppIntersection.vis(2);
					
					
					//Distribute the points
						Point3d ptAllValidPoints[0];
						pt1=ptStartDistribution;
						
						nFlag=0;
						bFinish=TRUE;
						do
						{
							if (vx.dotProduct(ptEndDistribution-pt1)<0)
							{
								bFinish=FALSE;
								break;
							}
							if (ppIntersection.pointInProfile(pt1)==0)
							{
								ptAllValidPoints.append(pt1);
							}
							else							
							{
								pt1=ppIntersection.closestPointTo(pt1);
								ptAllValidPoints.append(pt1);
							}
							
							pt1=pt1+vx*(dDistribution);
							
						//Security check to avoid infinite loops
							nFlag++;
							if (nFlag>500)
								bFinish=FALSE;
							
						} while (bFinish);
						
					//Project the point to the center of the beam
						ptAllValidPoints=Line(bmBottom.ptCen()+vy*(bmBottom.dD(vy)*0.5)+vz*(dOffsetAxis), vx).projectPoints(ptAllValidPoints);
						ptAllValidPoints=Line(bmBottom.ptCen()+vy*(bmBottom.dD(vy)*0.5)+vz*(dOffsetAxis), vx).orderPoints(ptAllValidPoints);

					// length of element
						LineSeg lsMinMax = el.segmentMinMax();
						double dLengthElement = abs(vx.dotProduct(lsMinMax.ptStart()-lsMinMax.ptEnd()));
					
					// collection of bottom and top tsl's
						TslInst tslBot[0], tslTop[0], tslCenter[0];
					
					//Prepate to Clone the TSL
					// declare tsl props
						String strScriptName = "LUX-Balkenbohrung"; // name of the script
						Vector3d vecUcsX = -vy;
						Vector3d vecUcsY = vz;
						Beam lstBeams[0];
						Element lstElements[0];
						Point3d lstPoints[0];
						int lstPropInt[0];
						double lstPropDouble[0];
						String lstPropString[0];
				
						//lstBeams.append(bm0V[0]);
						lstPropDouble.append(dDrillDiamTop);
						lstPropDouble.append(bmBottom.dD(vy));
						lstPropDouble.append(dDiameterSinkhole);//Diameter Sinkhole
						lstPropDouble.append(0);//Depth Sinkhole	
						lstPropString.append(T("|No|"));	
						lstElements.append(el);

					// declare the tsl props of the dim tls
						TslInst tslNew;
						String sScriptNameDim = "hsbTslDim"; // name of the script
						Vector3d vUcsX = vx;
						Vector3d vUcsY = vy;
						Beam bmAr[0];
						Entity entAr[0];
						Point3d ptAr[0];
						int nArProps[0];
						double dArProps[0];
						String sArProps[0];
						Map mapTsl;
						entAr.append(el);
						ptAr.append(el.ptOrg()+vx*(U(300)+dLengthElement)-vy*U(300));
						sArProps.append(sDimStyle);
						//{T("|Parallel|"),T("|Perpendicular|"),T("|None|")};
						sArProps.append(T("|Parallel|")); //sDisplayModeDelta
						sArProps.append(T("|None|")); //sDisplayModeChain
						sArProps.append(T("|No|")); //sMirrorDim
						sArProps.append("Bohrung 21 mm-M12/160 Linksgewinde mit U-Scheibe lose einlegen"); //sAlias						
						sArProps.append(strScriptName); //sTslToDim
						sArProps.append(T("|TSL's|")); //sAddDims
						sArProps.append(T("|No|")); //sDeltaOnTop
						
						dArProps.append(10);//linear scaling
						nArProps.append(7);//nColor 

						mapTsl.setVector3d("vx",vx);
						mapTsl.setString("gr0",el.elementGroup());
					
	
					// distribute	
						for (int i=0; i<ptAllValidPoints.length(); i++)
						{
							ptAllValidPoints[i].vis(i);
						// Create the tool for the bottom plate
							lstElements.setLength(0);
							lstPoints.setLength(0);
							lstElements.append(el);
							lstPoints.append(ptAllValidPoints[i]);
							TslInst tslDrill;
							if (nDebug==0)
								tslDrill.dbCreate(strScriptName, vecUcsX, vecUcsY, lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString ); // create new instance
							// collect beams for automatic dimensioning
							Beam bmDim[] = tslDrill.beam();
							for (int b=0; b<bmDim.length(); b++)
								entAr.append((Entity)bmDim[b]);
							
							// collect the bottom drills to link them later on
							tslBot.append(tslDrill);
							
						// find intersecting floor element at this location and insert the connecting beamcut
							for (int r=0; r<elRoof.length(); r++)
							{
								PlaneProfile pp(elRoof[r].plEnvelope());
								pp.intersectWith(ppIntersection);
								if (pp.area()> pow(dEps,2) && pp.pointInProfile(ptAllValidPoints[i]) != _kPointOutsideProfile)
								{
									entArFloor[0] = elRoof[r];
									Point3d pt = ptAllValidPoints[i];
									pt = pt-elRoof[r].vecZ()*elRoof[r].vecZ().dotProduct(pt-elRoof[r].ptOrg());
									pt.vis(6);
									
									// calculate the offset to the outer edge of the lower wall
									Point3d ptOuter = elGr.ptOrg()+elGr.vecZ()*elGr.dPosZOutlineFront();
									ptOuter.vis(3);
									double dToEdge = elGr.vecZ().dotProduct(ptOuter-pt);
									double dOffsetY = dToEdge-.5*dWidthFloorBox-dDistBoxToEdge;
									
									dArPropsFloor[0] = dWidthFloorBox;// width
									dArPropsFloor[2] = dOffsetY;// offset y
									
									ptArFloor[0] = pt;
									elRoof[r].plEnvelope().vis(4);	
									if (nDebug==0) //&& i<2
									{
										//reportNotice(TN("|Creating|") + " " + sScriptnameFloor+ ", " + elRoof[r].number());
										tslFloor.dbCreate(sScriptnameFloor, elRoof[r].vecX(), elRoof[r].vecY(), bmArFloor, entArFloor, ptArFloor, nArPropsFloor, dArPropsFloor, sArPropsFloor); // create new instance
										tslFloor.transformBy(Vector3d(0,0,0));
									}
									tslCenter.append(tslFloor);
									break;
								}
							}

							
						}
						// create dim tsl
						if (entAr.length()>1)
							tslNew.dbCreate(sScriptNameDim , vUcsX,vUcsY,bmAr, entAr, ptAr, 
								nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance	
													
						
					//Create the tool for the top plate
						lsMinMax = elGr.segmentMinMax();
						dLengthElement = abs(elGr.vecX().dotProduct(lsMinMax.ptStart()-lsMinMax.ptEnd()));
						double dHeightElement = abs(elGr.vecY().dotProduct(lsMinMax.ptStart()-lsMinMax.ptEnd()));
						entAr.setLength(0);
						ptAr.setLength(0);
						entAr.append(elGr);
						ptAr.append(elGr.ptOrg()+elGr.vecX()*(U(300)+dLengthElement)+elGr.vecY()*(U(300)+dHeightElement));
						mapTsl.setVector3d("vx",elGr.vecX());
						mapTsl.setString("gr0",elGr.elementGroup());

						vecUcsX = vy;
						vecUcsY = vx;
					
						lstPropInt.setLength(0);
						lstPropDouble.setLength(0);
						lstPropString.setLength(0);
				
						//lstBeams.append(bm0V[0]);
						lstPropDouble.append(dDrillDiam);
						lstPropDouble.append(bmTop.dD(vy));
						lstPropDouble.append(dDiameterSinkhole);//Diameter Sinkhole
						lstPropDouble.append(dDepthSinkhole);//Depth Sinkhole
						
						if(dDiameterSinkhole>dDrillDiam)
							lstPropString.append(T("|Yes|"));
						else
							lstPropString.append(T("|No|"));	
												
						lstElements.setLength(0);		
						lstElements.append(elGr);


							
						
						for (int i=0; i<ptAllValidPoints.length(); i++)
						{	
							double dDistanceToMove=abs(vy.dotProduct(ptAllValidPoints[i] - (bmTop.ptCen()-vy*(bmTop.dD(vy)*0.5))));
							ptAllValidPoints[i].transformBy( -vy * dDistanceToMove);
							lstPoints.setLength(0);
							lstPoints.append(ptAllValidPoints[i]);
							TslInst tslDrill;
							if (nDebug==0)
								tslDrill.dbCreate(strScriptName, vecUcsX , vecUcsY, lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString ); // create new instance
							Beam bmDim[] = tslDrill.beam();
							for (int b=0; b<bmDim.length(); b++)
								entAr.append((Entity)bmDim[b]);
							ptAllValidPoints[i].vis(i);
							
							// collect the top drills to link them later on
							tslTop.append(tslDrill);							
						}
						//Loop for the array of valid point
						// create dim tsl
						sArProps[4] ="GH M12 einbauen"; //sAlias
						sArProps[7] = T("|Yes|"); //sDeltaOnTop
						if (entAr.length()>1)
							tslNew.dbCreate(sScriptNameDim , vx,vy,bmAr, entAr, ptAr, 
								nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance						

						elSF.append(elGr);
						//reportNotice(elGr.code()+elGr.number());
						
						
						// write link maps to the alligned drills
						for (int i=0;i<tslCenter.length();i++)
						{
							Map mapThis, mapOther, mapCenter;
							mapCenter = tslCenter[i].map();
							
							if (tslBot.length()>i && tslTop.length()>i)
							{
								TslInst tslThis;
								tslThis = tslBot[i];
								mapThis = tslThis.map();
								// linked entities if the bottom drill is transformed
								mapThis.setEntity("linkedScrew", tslCenter[i]);								
								mapThis.setEntity("linkedDrill", tslTop[i]);
								tslThis.setMap(mapThis);	
								// linked entitiy if the screw is transformed							
								mapCenter.setEntity("top",tslBot[i]);

								tslThis = tslTop[i];
								mapThis = tslThis.map();
								// linked entities if the top drill is transformed
								mapThis.setEntity("linkedScrew", tslCenter[i]);								
								mapThis.setEntity("linkedDrill", tslBot[i]);
								tslThis.setMap(mapThis);
								// linked entitiy if the screw is transformed									
								mapCenter.setEntity("bottom",tslTop[i]);					
							}							
							tslCenter[i].setMap(mapCenter);
						}
					}
				}
			}
		}
	}//end for elements

if (nDebug<1)
	eraseInstance();
return;



















#End
#BeginThumbnail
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
CH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`_]D`
`



















#End
