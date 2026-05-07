#Version 7
#BeginDescription
Version 1.1   22.02.2006   AL
   - Dieses TSL kann je Pfette nur einmal eingefügt werden.
Version 1.0   22.02.2006   th@hsbCAD.de
   - erzeugt einen Längsschnitt an einer Pfette in Abhängigkeit der Dachneigung


#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	
	PropDouble dOffset(0,U(118), T("Offset"));
	
// bOnInsert
	if(_bOnInsert)
	{
		showDialog();	
		
		// mehrere Pfetten auswählen
		PrEntity ssE(T("Select a set of plates"), Beam());
  		if (ssE.go())
    		_Beam = ssE.beamSet();

		// declare tsl props für Satelit
		TslInst tsl;
		Vector3d vecUcsX = _XW;
		Vector3d vecUcsY = _YW;
		Entity lstEnts[0];
		Beam lstBeams[0];
		Point3d lstPoints[1];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
		
		//Varaiable dOffset wird hinzugefügt
		lstPropDouble.append(dOffset); 

		// für jeen Stab wird eine Sateliten-TSL erzeugt und dem Stab zugeordnet
		for (int i = 0; i < _Beam.length(); i++)
		{
			lstBeams.append(_Beam[i]);		
			tsl.dbCreate(scriptName(), vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
							lstPropInt, lstPropDouble,lstPropString );
			lstBeams.setLength(0);		
		}
		
		eraseInstance(); // der master hat seine schuldigkeit getan und wird gelöscht
		return;// keine weiter ausführung
	}	// end bOnInsert

// declare roofplane
	ERoofPlane erp;
		
	// Sämtliche Werkzeuge eines Stabes suchen
	Entity ents[0];
	ents = _Beam[0].eToolsConnected();	// Werkzeuge vom _Beam[0]
	for (int i = 0; i < ents.length(); i++)		// In der Schleife nach "ERoofPlane" suchen
	
	
		if ( ents[i].bIsKindOf(TslInst()) ) 
		{ //  TSL
			TslInst tsli = (TslInst) ents[i]; 
			if (tsli.scriptName()==scriptName() && tsli.handle() != _ThisInst.handle()) 
			{
				eraseInstance();
			} 
  		}// 
		
		else if ( ents[i].bIsKindOf(ERoofPlane()) )
		{
			erp = (ERoofPlane)ents[i];	
			//break;	// wenn erste DF gefunden --> abbruch
		}

// Wenn kein Stab gewählt --> lösche TSL und breche ab
	if (!erp.bIsValid() || _Beam.length() < 1)
	{
		eraseInstance();
		return;	
	}

// declare standards
	CoordSys cs;
	Point3d ptOrg;
	Vector3d vx,vy,vz;
	// Vektoren der Dachfläche in ptOrg anzeigen
	cs = erp.coordSys();
	ptOrg = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();	
	
	vx.vis(ptOrg,1);
	vy.vis(ptOrg,3);
	vz.vis(ptOrg,150);
	
			
// projected vector - Erzeugt BKS auf Dachfläche
	Vector3d vyN = vy.crossProduct(_ZW).crossProduct(-_ZW);
	vyN.normalize();
	vyN.vis(ptOrg, 2);	
	
// relocate _Pt0 im Zentrum der Pfette
	_Pt0 = _Beam[0].ptCen();	
	
// Referenzpunkt für Cut 
	Point3d ptCut;
//					  - vyN * (0.5 *	    Stabbreite          - Rücksp) + _ZW * 0.5 *       Stabhöhe
	ptCut = 	_Pt0 - vyN * (0.5 * _Beam[0].dD(vyN) - dOffset) + _ZW * 0.5 * _Beam[0].dD(_ZW);
	ptCut.vis(1);
	
// add cut
	Cut ct(ptCut, vy);
	_Beam[0].addTool(ct,0);
	
// Display für Linie und Text
	Display dp(106);
	dp.textHeight(U(2));
	dp.draw(PLine(ptCut, ptCut - vz * U(20)));	
	dp.draw(scriptName(), ptCut - vz * U(20), vz, vx, -1,0);		
	
	
	


#End
#BeginThumbnail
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
J`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`?__9
`


#End
