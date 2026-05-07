#Version 7
#BeginDescription
erzeugt Stufenkerve an einem Gratsparren und überblattet optional die verbundenen Pfetten
Version 1.6   22.03.2007   th@hsbCAD.de
   - Warnmeldung bei vorhandenem Werkzeug 'Dachfläche' beim Einfügen
   - Kerven werden bei deaktivierter Funktion 'Überblattung' ducrh die Geometrie
    der Pfetten bestimmt.
Version 1.5   21.03.2007   th@hsbCAD.de
   - Pfetten werden bei Kehlsparren nicht gestreckt
   - die Option 'Überblattung' wird bei Kehlsparren ausgeschaltet, kann
     jedoch bei Bedarf vom Benutzer aktiviert werden
   - Stufenkerve an Kehlsparren korrigiert
Version 1.4   19.02.2007   th@hsbCAD.de
   - Standardkerve auch wenn keine Stufenkerve definiert wurde
Version 1.3   19.02.2007   th@hsbCAD.de
   - Lage Kerve
Version 1.2   19.02.2007   th@hsbCAD.de
   - Verschiebemaß Überblattung ergänzt
Version 1.1   19.02.2007   th@hsbCAD.de
   - Taschenluft zur Bearbeitung ergänzt




#End
#Type G
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 6
#KeyWords hip;valley;birdsmouth, plate
#BeginContents
// // ########################################################################
// Script			:  BF-Gratsparrenblatt
// Description	:  creates double birdsmouth on hiprafter, optional lap joint of plates
// Author		: 	th@hsbCAD.de
// Date			: 21.03.2007
// ------------------------------------------------------------------------------------------------------------------------------------
// Changes:
// ---------------
// Date		Change By		Description
// ------------------------------------------------------------------------------------------------------------------------------------
// 19.02.07	th@hsbCAD.de	gap added to beam
// 19.02.07	th@hsbCAD.de	lap offset added
// 19.02.07	th@hsbCAD.de	birdsmouth corrected
// 21.03.07	th@hsbCAD.de	birdsmouth with valley rafter corrected, no lapjoint on valley, no stretch of plates
// 22.03.07	th@hsbCAD.de	birdsmouth no lapjoint and no stretch of plates, alert msg oninsert added
// #########################################################################

// basics and props
	U(1,"mm");
	String sArNY[] = { T("No"), T("Yes")};

	PropDouble dExtraDepth(0, U(20), T("Tiefe Pfettenabblattung"));
	PropDouble dGap(3, U(5), T("Luft Gratsparren-Tasche"));

	PropDouble dDepth(1, U(20), T("Tiefe Stufenkerve"));
	PropDouble dWidth(2, U(30), T("Breite Stufenkerve"));
		
	PropString sLapJoint(0, sArNY, T("Überblattung"));	
	PropDouble dZOff(4, 0, T("Verschiebung Überblattung"));
	PropInt nColor(0, 3, T("Color"));	
	
	
// on insert
	if (_bOnInsert)
	{
		// set properties from catalog
		setPropValuesFromCatalog(_kExecuteKey);
		
		String sMsg = T("|Select 2 plates|");
		Beam bm[0];
		while (1 && _Beam.length() < 2)
		{
			PrEntity ssE(sMsg , Beam());
			if (ssE.go()) 
			{
				bm=ssE.beamSet();
				for (int i = 0; i < bm.length(); i++)
					if (_Beam.find(bm[i])<0)
						_Beam.append(bm[i]);
				sMsg = _Beam.length() + " " + T("plate(s) selected") + ", " +  (2-_Beam.length()) + " " + T("|more to select|");
			}
		}
		_Beam.append(getBeam(T("|Select hip rafter|")));

		// valley rafters preset with no lap
		if (_Beam[2].type() == 4)
			sLapJoint.set(sArNY[0]);
			

				
		showDialog("|_Default|");	
		
		// check if roofplane tool still linked
		int nCnt;
		Entity entTool[] = _Beam[2].eToolsConnected();
		for (int i = 0; i < entTool.length(); i++)
		{
			ERoofPlane er = (ERoofPlane) entTool[i];
			if (er.bIsValid())
				nCnt++;
		}
		
		if(nCnt > 0)
		{
			reportNotice("\n*****************************************************************\n" + 
			scriptName() + ": " + T("Incorrect user input.") + "\n" + 
			"Es sind " + nCnt + " Dachflächen mit dem gewählten " + _BeamTypes[_Beam[2].type()] + " verbunden." + "\n" + 
			"Dies kann zu einer falschen Ausbildung der Bearbeitung führen." + "\n" +
			"Bitte entfernen Sie die Dachfläche(n) über das Register Werkzeuge der hsbKonsole" + "\n" +
			"*****************************************************************");
		}
		
		return;	
	}	
//end on insert________________________________________________________________________________


// check beams
	if (_Beam.length() < 3)
	{
		reportNotice("\n*****************************************************************\n" + 
			scriptName() + ": " + T("Incorrect user input.") + "\n" + 
			T("This tsl requires 2 plates and a hip rafter") + "\n" + 
			T("Tool will be deleted") + "\n" +
			"*****************************************************************");
		eraseInstance();
		return;	
	}

	if (_X0.isParallelTo(_X1))
	{
		reportNotice("\n*****************************************************************\n" + 
			scriptName() + ": " + T("Incorrect user input.") + "\n" + 
			T("The plates may not be parallel") + "\n" + 
			T("Tool will be deleted") + "\n" +
			"*****************************************************************");
		eraseInstance();
		return;	
	}
	
// standards
	Vector3d vx,vy,vz;
	vz = _Beam[0].vecD(_ZW);
	vx = _ZW.crossProduct(_Beam[2].vecX()).crossProduct(_ZW);
	vx.normalize();															
	vy = vx.crossProduct(vz);											
	
	Point3d ptOrg;
	ptOrg = _Pt0 - vz *( vz.dotProduct(_Pt0 - _Beam[0].ptCen()) - 0.5 * _Beam[0].dD(vz));		ptOrg.vis(3);

	double dHeight = _Beam[0].dD(vz);

// connection type
	int bIsValley = FALSE;
	if (_Beam[2].type() == 4)
		bIsValley = TRUE;
	int nLap = sArNY.find(sLapJoint);

// flip direction for valley
	Point3d ptRef = _Pt0T;
	Vector3d vMyZ = _Z;
	if (bIsValley)
	{
		vx *=-1;	
		vMyZ *=-1;	
		ptRef = _Pt0B;
	}
	vx.vis(_Pt0,1);
	vy.vis(_Pt0,3);	
	
// stretch
	if (!bIsValley && nLap)
	{
		_Beam[0].addTool(Cut(_Pt0T, _Beam[1].vecD(_X0)),1);
		_Beam[1].addTool(Cut(_Pt0T, _Beam[0].vecD(_X1)),1);
	}
	
// project pp
	Plane pn(ptOrg,vz);
	PlaneProfile pp = _Beam[2].realBody().shadowProfile(pn);
	pp.shrink(-dGap);
	PlaneProfile pp2 = _Beam[0].realBody().shadowProfile(pn);
	pp2.unionWith(_Beam[1].realBody().shadowProfile(pn));	
	pp.intersectWith(pp2);												pp.vis(1);
	LineSeg ls = pp.extentInDir(vx);									ls.vis(3);

// Display and intersection
	Display dp(nColor);
	dp.draw(pp);
	dp.draw(PLine(ls.ptStart(), ls.ptEnd()));
		
// add extra plate beamcut
	if (dExtraDepth > 0)
	{
		BeamCut bc(ls.ptMid(), vx,vy,vz,abs(vx.dotProduct(ls.ptStart()-ls.ptEnd())),_Beam[2].dD(vy)+2 * dGap, dExtraDepth,0,0,-1);
		_Beam[0].addTool(bc);												//bc.cuttingBody().vis(5);	
		_Beam[1].addTool(bc);		
	}// end if extra depth
	
// add lapjoint
	if (nLap)
	{	
		Point3d ptLapOrg = ptOrg - vz * ((dHeight -dExtraDepth) * 0.5 + dExtraDepth + dZOff); 
		ptLapOrg.vis(6);
		BeamCut bc1(ptLapOrg, _X0, _Z0, _Y, _Beam[0].dL(), _Beam[0].dD(_Z0),_Beam[0].dD(_Y),0,0,1);
		_Beam[1].addTool(bc1);												//bc1.cuttingBody().vis(1);	

		BeamCut bc2(ptLapOrg, _X1, _Z1, -_Y, _Beam[1].dL(), _Beam[1].dD(_Z1),_Beam[1].dD(_Y),0,0,1);
		_Beam[0].addTool(bc2);												//bc2.cuttingBody().vis(2);
	}// end lap joint	


// add birdsmouth
	Point3d pt = ptRef - vz * (vz.dotProduct(ptRef - ptOrg) +  dExtraDepth);	pt.vis(222);
	BeamCut bc1(pt, _X0, _Beam[0].vecD(vMyZ), vz, _Beam[0].dL(), _Beam[0].dD(vMyZ), _Beam[0].dD(vz),-1,-1,-1);
	BeamCut bc2(pt, _X1, _Beam[1].vecD(vMyZ), vz, _Beam[1].dL(), _Beam[1].dD(vMyZ), _Beam[1].dD(vz),-1,-1,-1);
	if (!nLap)
	{
		bc1.transformBy(-_X0 * _X0.dotProduct(pt-(_Beam[0].ptCen()+_X0 * 0.5 * _Beam[0].dL())));
		bc2.transformBy(-_X1 * _X1.dotProduct(pt-(_Beam[1].ptCen()+_X1 * 0.5 * _Beam[1].dL())));
	}
	bc1.cuttingBody().vis(2);
	bc2.cuttingBody().vis(3);	
	_Beam[2].addTool(bc1);	
	_Beam[2].addTool(bc2);													
												

// add second birdsmouth
	if (dDepth > 0 && dDepth > dExtraDepth && dWidth > 0)
	{
		Point3d pt = ptRef - vz * (vz.dotProduct(ptRef - ptOrg) + dDepth);
		Line ln(pt + _Beam[0].vecD(vMyZ)* dWidth,_X0);
		pt = ln.intersect(Plane(pt,_Beam[1].vecD(vMyZ)),dWidth);
		pt.vis(222);
		BeamCut bc1(pt, _X0, _Beam[0].vecD(vMyZ), vz, _Beam[0].dL(), _Beam[0].dD(vMyZ), _Beam[0].dD(vz),-1,-1,-1);
		BeamCut bc2(pt, _X1, _Beam[1].vecD(vMyZ), vz, _Beam[1].dL(), _Beam[1].dD(vMyZ), _Beam[1].dD(vz),-1,-1,-1);
		
		if (bIsValley )
		{
			bc1.transformBy(_X0 * dWidth);
			bc2.transformBy(_X1 * dWidth);
		}
		if (!nLap)
		{
			bc1.transformBy(-_X0 * _X0.dotProduct(pt-(_Beam[0].ptCen()+_X0 * 0.5 * _Beam[0].dL())));
			bc2.transformBy(-_X1 * _X1.dotProduct(pt-(_Beam[1].ptCen()+_X1 * 0.5 * _Beam[1].dL())));
		}
		GenBeam gb[0];
		gb.append(_Beam[2]);
		bc1.cuttingBody().vis(5);bc2.cuttingBody().vis(6);
		bc1.addMeToGenBeamsIntersect(gb);
		bc2.addMeToGenBeamsIntersect(gb);												
	}




#End
#BeginThumbnail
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
.@`H`*`"@`H`*`"@#_]D`
`




#End
