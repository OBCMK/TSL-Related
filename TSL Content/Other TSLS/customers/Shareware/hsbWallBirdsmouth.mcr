#Version 8
#BeginDescription
/// Version 1.6   02.02.2009   th@hsbCAD.de
/// DE Blindsparren werden korrekt erkannt
/// EN hidden rafter corrected
/// EN complexe geometry detected (Tiroler Schloss)







#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 6
#KeyWords 
#BeginContents
/// <summary>
/// This tsl creates birdsmouth's in detection of an element (i.e. log elements)
/// </summary>

/// <insert>
/// Select a wall element and a roofplane. Visualization of the tool is the contact face of the birdsmouth.
/// Additional beams of a roofplane can be selected
/// </insert>

/// <command name="Add Beam">
/// Select an additional beams of a roofplane. Certain beams are detected by default (rafters, plates etc)
/// If you would like to add an arbitrary beam which you have placed manually use this command to add it.
/// </command>

/// History
/// Version 1.6   02.02.2009   th@hsbCAD.de
/// DE Blindsparren werden korrekt erkannt
/// EN hidden rafter corrected
/// Version 1.5   19.01.2009   th@hsbCAD.de
/// DE komplexe Bauteilgeometrien werden erkannt (Tiroler Schloss)
/// EN complexe geometry detected (Tiroler Schloss)
/// Version 1.4   20.08.2008   th@hsbCAD.de
/// DE   Unabhängigkeit von Wandausrichtung ergänzt
/// EN   independent from wall alignment
/// 
/// 
/// 
/// Version 1.3   23.06.2008   th@hsbCAD.de
/// DE Verhalten bei Kehl/Gratsparren verbessert
/// EN Enhancements on hip/valley rafters
/// Version 1.2   04.02.2008   th@hsbCAD.de
/// DE
///    - Verhalten bei schräg geschnittenen Bohlen und Kehl-/Gratsparren verbessert
/// 
/// EN
///    - enhanced for logs with non perpendicular end cuts and for hip and valley rafters 
/// 
/// 
/// Version 1.1   30.01.2008   th@hsbCAD.de
/// DE
///    - neue Option Wand oder Stäbe als Referenzkontur
///    - neue Option nicht Dachfächen bezogene Stäbe zu ergänzen
///    - dynamische Abhängigkeiten ergänzt
/// 
/// EN
///    - new option wall or beams as reference contour
///    - new option to add beams on insert and through context menu
///    - dynamic dependencies added
/// 
/// Version 1.0   29.01.2008   th@hsbCAD.de
/// DE
/// Definitiert Sonderkerven aus der Wandkontur eines Elementes
/// 
/// Aus der größten umhüllenden Kontur eines Wandelementes werden die Kerven einer gewählten Dachfläche abgeleitet.
/// Die Form kann optional als geschlossene oder offene Kerve ausgeführt werden.
/// Zur Anwendung wählen Sie ein Wandelement und die gewünschte Dachfläche. Die Visualisierung dieses Werkzeugs
/// ist die Fläche des Kervengrundes.
/// 
/// Systemvorraussetzung: hsbCAD 2009
/// 
/// Hinweis: Bitte achten Sie darauf, dass keine andere Kervendefinition angewandt wird. Steigende Kerven werden nicht unterstützt.
/// EN
/// Defines special birdsmouth shapes dependent from a wall element. The shape can be chosen between open and
/// closed birdsmouth.
/// Select a wall element and a roofplane. Visualization of the tool is the contact face of the birdsmouth.
/// Requires hsbCAD 2009
/// Note: Please do not use any other birdsmouth rules in conjunction with this tool. Rising birdsmouth's are not supported

// basics and props
	U(1,"mm");

	String sArType[] = {T("|closed birdsmouth|"), T("|open birdsmouth|")};
	String sArSource[] = {T("|Beams|"), T("|Wall|")};	
	PropString sSource(1, sArSource, T("|Relevant contour|"));	
	PropString sType(0, sArType, T("|Type|"));	
	PropInt nColor(0, 3, T("|Color|"));
	
// on insert
	if (_bOnInsert)
	{
		// make sure insertion is only done once
		if (insertCycleCount()>1) { eraseInstance(); return; }
		
		
		// set properties from catalog
		setPropValuesFromCatalog(_kExecuteKey);
		
		showDialog();	
		
		PrEntity  ssE(T("|Select a wall element|"), ElementWall());
		if (ssE.go())
			_Element.append(ssE.elementSet());

		ERoofPlane erp = getERoofPlane();
		_Entity.append(erp);

		PrEntity  ssB(T("|Select a (optional) non roofplane beams|"), Beam());
		if (ssB.go())
			_Beam.append(ssB.beamSet());
		return;
	}	
//end on insert________________________________________________________________________________
	setExecutionLoops(2);

// declare standards
	ERoofPlane erp;
	for (int i = 0; i < _Entity.length();i++)
	{
		setDependencyOnEntity(_Entity[i]);
		if (_Entity[i].bIsKindOf(ERoofPlane()))
		{
			Entity ent = _Entity[i];
			erp = (ERoofPlane)ent;	
			break;
		}
	}
		
	if (_Element.length() < 1 || !erp.bIsValid())
	{
		eraseInstance();
		return;
	}

	Vector3d vxErp,vyErp,vzErp;
	vxErp=erp.coordSys().vecX();
	vyErp=erp.coordSys().vecY();
	vzErp=erp.coordSys().vecZ();
	_Pt0 = erp.coordSys().ptOrg();
	vxErp.vis(_Pt0, 1);
	vyErp.vis(_Pt0, 3);
	vzErp.vis(_Pt0, 150);

	Element el = _Element[0];
	Point3d ptOrg;
	Vector3d vx,vy,vz;
	ptOrg = el.ptOrg();	
	vx=el.vecX();
	vy=el.vecY();
	vz=el.vecZ();
	
	vx.vis(ptOrg, 1);
	vy.vis(ptOrg, 3);
	vz.vis(ptOrg, 150);

	assignToElementGroup(el, TRUE,0, 'T');	

// retrigger
	//if(_kNameLastChangedProp ==  T("|Type|"))

// ints
	int nType = sArType.find(sType);
	int nSource = sArSource.find(sSource);
		
// add triggers
	String sTrigger[] = {T("|Add beam|")};
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);
		
// trigger0: 
	if (_bOnRecalc && _kExecuteKey==sTrigger[0]) 
	{
		PrEntity ssB(T("|Select beams|"),Beam());
		if (ssB.go())
			_Beam.append(ssB.beamSet());
	}		
		
// get the normal horizontal vector pointing to the ridge
	Vector3d vyN = vyErp.crossProduct(_ZW).crossProduct(-_ZW);
	vyN.normalize();
	vyN.vis(_Pt0,6);

// set extension type dependent
	double dExt;
	if (nType)
		dExt = U(10000);

// element body
	LineSeg ls = el.segmentMinMax();
	double dX, dY, dZ;
	dX = abs(vx.dotProduct(ls.ptStart()-ls.ptEnd()));
	dY = abs(vy.dotProduct(ls.ptStart()-ls.ptEnd()));
	dZ = abs(vz.dotProduct(ls.ptStart()-ls.ptEnd()));	


// collect rafters from erp
	ToolEnt tent = (ToolEnt)erp;
	Beam bm[] = tent.beam();
	for (int i = 0; i < bm.length();i++)	
		;//bm[i].realBody().vis(i);

// append additional beams
	for (int i = 0; i < _Beam.length();i++)	
		if (bm.find(_Beam[i])<0)
			bm.append(_Beam[i]);
	
// derive beamcut body
	Body bdOpen, bdClosed;
	Beam bmEl[0];
	if (nSource==0)// beams
	{	
		bmEl = el.beam();	
		
		// prefilter beams
		Beam bmX[0];
		for (int i = 0; i < bm.length();i++)	
		{
			Body bdBm=bm[i].envelopeBody();
			for (int b = 0; b < bmEl.length();b++)
			{
				Body bdEl = bmEl[b].envelopeBody();
				
				if (bdEl.hasIntersection(bdBm))
				{
					AnalysedTool tools[] = bmEl[b].analysedTools(1);
					for (int t=0; t<tools.length(); t++) {
						AnalysedTool tool = tools[t];
						AnalysedCut ct = (AnalysedCut)tool; // explicit cast
						AnalysedTool tool2 = ct; // allowed without explicit casting, because a AnalysedCut is derived from AnalysedTool 
						// ct = tool; // not allowed without explicit casting
						if (ct.bIsValid())
							bdEl.addTool(Cut(ct.ptOrg(),ct.normal()),0);
					}
					
					if (bdEl.hasIntersection(bdBm) && bmX.find(bmEl[b])<0)
					{
						bmX.append(bmEl[b]);
						//bdEl.vis(3);
					}
				}
			}
		}
		
		PlaneProfile ppContour(CoordSys(ls.ptMid(), vx,vy,vz));// - vyN*.5*dZ
		for(int i = 0; i < bmX.length();i++)
		{
			
			// add dependency
			/*if (_Entity.find(bmEl[i])<0)
			{
				_Entity.append(bmEl[i]);	
				setDependencyOnEntity(_Entity[_Entity.length()-1]);	
			}*/
			
			if (ppContour.area()<U(1)*U(1))
			{
				ppContour = bmX[i].realBody().shadowProfile(Plane(bmX[i].ptCen()-vyN*.5*bmX[i].dD(vyN),vz));
				/*ppContour = bmX[i].realBody().getSlice(Plane(bmX[i].ptCen(),vz));//
				ppContour.unionWith(bmX[i].realBody().getSlice(Plane(bmX[i].ptCen()-vyN*bmX[i].dD(vyN),vz)));
				ppContour.unionWith(bmX[i].realBody().getSlice(Plane(bmX[i].ptCen()+vyN*bmX[i].dD(vyN),vz)));*/
				ppContour.vis(4);
			}
			else
			{
				/*ppContour.unionWith(bmX[i].realBody().getSlice(Plane(bmX[i].ptCen(),vz)));
				ppContour.unionWith(bmX[i].realBody().getSlice(Plane(bmX[i].ptCen()-vyN*bmX[i].dD(vyN),vz)));
				ppContour.unionWith(bmX[i].realBody().getSlice(Plane(bmX[i].ptCen()+vyN*bmX[i].dD(vyN),vz)));				
				*/
				// shadowProfile seems to fail in conjunction with tiroler schloss
				ppContour.unionWith(bmX[i].realBody().shadowProfile(Plane(bmX[i].ptCen()-vyN*.5*bmX[i].dD(vyN),vz)));	
			}				 		
			//bmX[i].realBody().vis(i);	
				
		}
		ppContour.vis(20);
		PLine plAllRings[0];
		int bIsOp[0];
		plAllRings = ppContour.allRings();
		bIsOp = ppContour.ringIsOpening();
		
		for(int i = 0; i < plAllRings.length();i++)
			if (!bIsOp[i] && bmX.length()>0)
			{	
				bdClosed.addPart(Body(plAllRings[i], bmX[0].vecD(vyN)*dZ,1));//vx.crossProduct(vyN).crossProduct(-vx)
				bdOpen.addPart(Body(plAllRings[i],bmX[0].vecD(vyN)*(dZ+dExt),1)); //vx.crossProduct(vyN).crossProduct(-vx)
			}
		//bdClosed.vis(1);
		//bdOpen.vis(2);
				
	}
	else
	{
		bdClosed=Body(ls.ptMid() - vyN*.5*dZ,vx,vy,vyN,dX, dY, dZ,0,0,1);	
		bdOpen=Body(ls.ptMid() - vyN*.5*dZ,vx,vy,vyN,dX, dY, dZ+dExt,0,0,1);			
	}



// count changed tools
	int nCnt;

// Display
	Display dp(nColor);
	
// add tool
	for (int i = 0; i < bm.length();i++)
	{
		
		Body bdBm = bm[i].envelopeBody();
		CoordSys csStretch;
		csStretch.setToAlignCoordSys(bm[i].ptCen(),bm[i].vecX(),bm[i].vecY(),bm[i].vecZ(),bm[i].ptCen(),2*bm[i].vecX(),bm[i].vecY(),bm[i].vecZ());
		bdBm.transformBy(csStretch);
		bdBm.vis(1);
		if (nType==1 && !bm[i].vecX().isPerpendicularTo(_ZW))
		{
			bdBm.intersectWith(bdOpen);
		}
		else
			bdBm.intersectWith(bdClosed);
					
		if (nType==1 && bm[i].vecX().isPerpendicularTo(_ZW))
			nCnt++;		
			
		//bdBm.vis(4);	
		
		// get bounding box
		double dXBd,dYBd,dZBd;
		dXBd = bdBm.lengthInDirection(vx);
		dYBd = bdBm.lengthInDirection(vy);
		dZBd = bdBm.lengthInDirection(vz);	
	

		LineSeg lsBd = bdBm.shadowProfile(Plane(bdBm.ptCen(),vx)).extentInDir(vz);	
		lsBd.vis(5);	
		
		// relocate the cutting body for hip/valley
		// Version 1.3   23.06.2008   th@hsbCAD.de
		LineSeg lsX = bdBm.shadowProfile(Plane(bdBm.ptCen(),vy)).extentInDir(vx);	
		//lsX.vis(3);		
		lsBd.transformBy(vx * vx.dotProduct(lsX.ptMid()-lsBd.ptMid()));
	
		BeamCut bc(lsBd.ptMid(),vx,vy,vz,dXBd, dYBd, dZBd,0,0,0);
		bm[i].addTool(bc);
		
		PlaneProfile pp =  bm[i].realBody().extractContactFaceInPlane(Plane(lsBd.ptMid() + vy*.5*dYBd,vy), U(.1));
		dp.draw(pp);		
	}

// report	changed tools
	if ((_bOnDbCreated || _kNameLastChangedProp == T("|Type|")) && nCnt==1)
		reportMessage("\n" + nCnt + " " + T("tool was set to 'closed' as the beam is aligned horizontal."));
	if ((_bOnDbCreated || _kNameLastChangedProp == T("|Type|")) && nCnt>1)
		reportMessage("\n" + nCnt + " " + T("tools were set to 'closed' as the beams are aligned horizontal."));

	if(_bOnDebug)
		dp.draw(scriptName(),_Pt0, _XW,_YW,0,0,_kDeviceX);	
	









#End
#BeginThumbnail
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
$KD)@@@``
`






#End
