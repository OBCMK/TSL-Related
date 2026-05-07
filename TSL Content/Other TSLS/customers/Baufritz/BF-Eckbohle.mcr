#Version 8
#BeginDescription
/// Version 1.4   th@hsbCAD.de   27.05.2009
/// Koordinatensystem veröffentlicht

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 4
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses TSL erzeugt einen WW-Verbinder
/// </summary>

/// <insert Lang=de>
/// Wählen Sie eine Stütze und eine Pfette.
/// </insert>

/// <remark>
/// Baufritz design copyright applies
/// </remark>

/// <remark Lang=de>
/// Hinweis: wird die Starthöhe, der Einfügepunkt oder die Ausrichtung des definierenden TSL's geändert,
/// so wird die Eckbohle neu erzeugt (manuell eingefügte Bearbeitungen gehen verloren)
/// </remark>

/// <version  value=”1.4” date=”27mai09”></version>

/// History
/// Version 1.4   th@hsbCAD.de   27.05.2009
/// Koordinatensystem veröffentlicht
/// Version 1.3   th@hsbCAD.de   23.02.2009
/// Referenzpunkt Einzelzeichnung veröffentlicht
/// Version 1.2   th@hsbCAD.de   17.03.2008
///   - erzeugt eine Baufritz Eckbohle
// basics and props
	U(1,"mm");
	String sArNY[] = { T("|No|"), T("|Yes|")};

	PropDouble dOffset(0, 0, T("|XY-Offset|"));
	PropDouble dStart(1, 0, T("|Start at Height|"));	
	PropDouble dToolGapRafter(2, U(2), T("|Extension Rafter Tooling|"));
	PropString sAutoTooling(0, sArNY, T("|Automatic Roofplane Tooling|"));	
	String sArPatterns[0];
	sArPatterns.append(T("|None|"));
	sArPatterns.append (_HatchPatterns);
	PropString sPatterns(1,sArPatterns,T("|Hatch pattern|"));
	PropDouble dPatternScale(3, U(10), "   " + T("|Pattern Scale|"));
	PropDouble dAngleInDegrees(4, 45, "   " + T("|Pattern Rotation|"));
	PropInt nColor(0, 3, T("|Color|"));
	
// size
	double dWidth = U(185);
	double dThickness = U(50);
	
// on insert
	if (_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }
		showDialog();	
		Point3d ptLast;	
		_Pt0 = getPoint();
		ptLast = _Pt0;
		PrPoint ssP("\n" +T("|Select next point (defines direction)|"),ptLast);
		if (ssP.go()==_kOk)  // do the actual query
		{
			ptLast = ssP.value(); // retrieve the selected point
			
			_PtG.append(ptLast); // append the selected points to the list of grippoints _PtG
		}
		ERoofPlane erp = getERoofPlane();
		_Entity.append(erp);

		if (_PtG.length() < 1)
			eraseInstance();
			
			
		Vector3d vx,vy,vz;
		vz = _ZW;
		_PtG[0] = _PtG[0] - vz*vz.dotProduct(_PtG[0]-_Pt0);
		vx = _PtG[0]-_Pt0;
		vx.normalize();	
		vy = vx.crossProduct(-vz);	
		
		_Pt0.transformBy(- vx * (dWidth-dOffset-dThickness) - vy * dThickness);
		_PtG[0].transformBy(- vx * (dWidth-dOffset-dThickness) - vy * dThickness);				
		return;
	}	
//end on insert________________________________________________________________________________

// ints
	int nAuto = sArNY.find(sAutoTooling,1);
	int nPattern = sArPatterns.find(sPatterns);
// regen beam on these events
	String sRegenEvents[] = {"_Pt0","_PtG0", T("|Start at Height|")};
	if (sRegenEvents.find(_kNameLastChangedProp)>-1 && _Beam.length()>0)
	{
		_Beam[0].dbErase();
		_Beam.setLength(0);	
	}

// standards
	_Pt0.setZ(dStart);
	Vector3d vx,vy,vz;
	vz = _ZW;
	_PtG[0] = _PtG[0] - vz*vz.dotProduct(_PtG[0]-_Pt0);
	vx = _PtG[0]-_Pt0;
	vx.normalize();
	vy = vx.crossProduct(-vz);
	vx.vis(_Pt0,1);
	vy.vis(_Pt0,3);
	vz.vis(_Pt0,150);
	_PtG[0] = _Pt0 + vx * (dWidth-dThickness);

// get roofplane from entity
	ERoofPlane erp;
	Entity ents[0];
	ents = _Entity;
	for (int i = 0; i < ents.length(); i++)
		if (ents[i].bIsKindOf(ERoofPlane()))
		{
			erp = (ERoofPlane)ents[i];
			break;	
		}
		


// Points for pline
	Point3d pt[0];//,ptRef;
	//ptRef = _Pt0 - vx * (dWidth-dOffset-dThickness) - vy * dThickness;
	pt.append(_Pt0);
	pt.append(pt[0] +vx*(dWidth-dThickness));
	pt.append(pt[1] +vy*(dWidth-dThickness));
	pt.append(pt[2] +vx*dThickness);
	pt.append(pt[3] -vy*dWidth);
	pt.append(pt[4] -vx*dWidth);

					
// PLine
	PLine pl(vz);
	for (int i = 0; i < pt.length(); i++)
		pl.addVertex(pt[i]);
	pl.close();		
	pl.vis(2);

// the ebody
	Body bd(pl,vz*U(15000),1);
	if (erp.bIsValid())
		bd.addTool(Cut(erp.coordSys().ptOrg(), erp.coordSys().vecZ()),1);
	//bd.vis(4);

// the new beam	
	if (_Beam.length()<1)
	{
		Beam bmNew;
		bmNew.dbCreate(bd);
		_Beam.append(bmNew);
		
	}

// the shopdraw center points
	Point3d ptRefSD[0];
	ptRefSD.append(Line(_Beam[0].ptCen(),_Beam[0].vecX()).intersect(Plane(erp.coordSys().ptOrg(), erp.coordSys().vecZ()),0));
	ptRefSD[0].vis(3);
	
// auto tooling
	if (nAuto)
	{	
	// collect beams from erp
		ToolEnt tent = (ToolEnt)erp;
		Beam bm[] = tent.beam();
	
	// filter all intersecting beams
		Body bdInt = _Beam[0].envelopeBody();
		//bdInt.vis(4);
		
		for (int i = 0; i < bm.length(); i++)
		{
			Body bdReal = bm[i].realBody();
			if (bdInt.hasIntersection(bdReal))
			{
				// get the intersecting shape
				Body bdTest = bdInt;
				bdTest.intersectWith(bdReal);
				PlaneProfile pp = bdTest.shadowProfile(Plane(bm[i].ptCen(), bm[i].vecX()));
				if (bm[i].type() == 0)
				{
					pp.shrink(-dToolGapRafter);	
					pp.transformBy(erp.coordSys().vecZ()*dToolGapRafter);
					pp.vis(173);
				}
				LineSeg ls = pp.extentInDir(bm[i].vecY());
				double dL, dH, dW;
				dL = bm[i].dL();
				dH = abs(bm[i].vecZ().dotProduct(ls.ptStart()-ls.ptEnd()));
				dW = abs(bm[i].vecY().dotProduct(ls.ptStart()-ls.ptEnd()));
				if (dL>0 && dH>0 && dW >0)
				{
					ptRefSD.append(Line(_Beam[0].ptCen(),_Beam[0].vecX()).closestPointTo(ls.ptMid()-.5* _Beam[0].vecX()*bm[i].dD(_Beam[0].vecX())));
					ptRefSD.append(Line(_Beam[0].ptCen(),_Beam[0].vecX()).closestPointTo(ls.ptMid()+.5* _Beam[0].vecX()*bm[i].dD(_Beam[0].vecX())));

					BeamCut bc (ls.ptMid(),bm[i].vecX(),bm[i].vecY(),bm[i].vecZ(),dL, dW, dH,0,0,0);
					_Beam[0].addTool(bc);	
					
				}
			}
		}		
	}// end auto rtooling

// Display
	Display dp(nColor);
	dp.draw(pl);
	if (nPattern>0)
	{
		Hatch hatch (sPatterns, dPatternScale);
		hatch. setAngle(dAngleInDegrees);
		dp.draw(PlaneProfile(pl), hatch);
	}
	
// publish the average of the SD points	
	Point3d ptSD;
	ptSD.setToAverage(ptRefSD);
	ptSD.vis(1);
	_Map.setPoint3d("ptSD",ptSD);
	_Map.setVector3d("vx",vx);
	_Map.setVector3d("vy",vy);
	_Map.setVector3d("vz",vz);			
	//dp.draw(scriptName(),_Pt0, _XW,_YW,0,0,_kDeviceX);	


#End
#BeginThumbnail



#End
