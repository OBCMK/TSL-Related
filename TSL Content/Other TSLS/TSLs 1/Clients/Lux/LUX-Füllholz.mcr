#Version 7
#BeginDescription
Version 1.5   23.11.2006   HemmeterM@LUXHAUS.de
  -Gruppenzugehörigkeit geändert
Version 1.4   09.08.2006   th@hsbCAD.de
   - Auswahl einer Sparrenverteilung möglich. Die Auswahl kann ungerichtet mit
     'Kreuzen' erfolgen. Die Sparren des Auswahlsatzes dürfen maximal 2 unterschiedliche
     Achsrichtungen haben, weitere Richtungen bleiben bei der nachfolgenden Berechnung
     unberücksichtigt
Version 1.3   29.06.2006   th@hsbCAD.de
   - Label 'K'* ergänzt
Version 1.2   25.04.2006   HemmeterM@LuxHaus.de 
   - Gruppenzuordnung aktualisiert
Version 1.1   08.04.2006   th@hsbCAD.de
   - Verteilung wahlweise zwischen Pfetten oder Sparren
Version 1.0   16.02.2006   th@hsbCAD.de
   - erzeugt Füllholz-Verteilung zwischen zwei Pfetten entlang 
     zweier Zangen






#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 5
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	int bDebug = false;
	PropDouble dDistr(0, U(650), T("Module"));
	PropDouble dHeight(1, U(180), T("Height"));
	PropDouble dLength(2, U(240), T("Length"));		
	
	PropInt nColor (0,5,T("Color"));
	
// bOnInsert
	if(_bOnInsert)
	{	
		Beam bm[0];
		
		PrEntity ssE(T("Select 2 tie beams"), Beam());
  		if (ssE.go()) 
   		bm = ssE.beamSet();
		for (int i = 0; i < bm.length(); i++)
			_Map.setEntity("bmTie"+i, bm[i]);

		PrEntity ssE2(T("Select 2 plates or a set of rafters"), Beam());
  		if (ssE2.go()) 
   		bm = ssE2.beamSet();
		for (int i = 0; i < bm.length(); i++)
			_Map.setEntity("bmPR"+i, bm[i]);	

		showDialog();
		return;
	}	// end on insert

// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(5);
		
// query beam as entity from map
	Beam bmPR[0], bmTie[0], bm1[0], bm2[0];
	Entity ent;
	for (int i = 0; i < _Map.length(); i++)
	{
		if (_Map.hasEntity("bmTie"+i))
		{	
			ent = _Map.getEntity("bmTie"+i);
			bmTie.append((Beam)ent);
		}
		if (_Map.hasEntity("bmPR"+i))
		{	
			ent = _Map.getEntity("bmPR"+i);
			bmPR.append((Beam)ent);
		}	
	}
		
	
// check alignment and required qty
	int nStop = 0;
	if (bmPR.length() < 2) nStop = 1;
	else if (bmTie.length() < 2) nStop = 2;				
	else if (abs(_ZW.dotProduct(bmTie[0].ptCen() - bmTie[1].ptCen()) > U(1))) nStop = 3;	
	else if (!bmTie[0].vecX().isParallelTo(bmTie[1].vecX())) nStop = 4;
	else if (bmPR[0].vecX().isParallelTo(bmTie[0].vecX())) nStop = 5;			
	else if (bmPR[1].vecX().isParallelTo(bmTie[0].vecX())) nStop = 6;
		
	if (nStop>0)
	{
		reportMessage("Error code: " + nStop);
		eraseInstance();
		return;	
	}	
	
// declare standards
	Vector3d vx,vy,vz;

	vx=bmTie[0].vecX();
	vz=_ZW;
	vy= vz.crossProduct(vx);	

	double dWidth = Vector3d(bmTie[0].ptCen()-bmTie[1].ptCen()).length() - 0.5 * (bmTie[0].dD(vy)+bmTie[1].dD(vy));
	
// group assignments
	Group gr0("05 Dachstuhl\\01 Stäbe-Hölzer\\03 Zangen-Kehlbalken-Kehlriegel");
	Group gr1("05 Dachstuhl\\01 Stäbe-Hölzer\\05 Freie Objekte");	
	
// find range
	Point3d ptStart, ptMid, ptEnd, ptX[0];;
	_Pt0 = (bmTie[0].ptCen() + bmTie[1].ptCen())/2; 
	_Pt0.vis(1);	
	vx.vis(_Pt0,1);
	vy.vis(_Pt0,3);
	vz.vis(_Pt0,150);		
	
	
// sort sides
	int nSet1[0], nSet2[0];
	for (int i = 0; i < bmPR.length(); i++)
	{
		// assuming rafters: takle only beams which are perp to the brace
		if (bmPR[i].vecX().isPerpendicularTo(vy))
		{	
			// the first
			if (i==0)			
				bm1.append(bmPR[i]);
			// compare to first
			else if(bmPR[i].vecX().isParallelTo(bm1[0].vecX())	)
				bm1.append(bmPR[i]);
			// if it does notbelong the first set, append the next one to second
			else if(bm2.length() < 1)
					bm2.append(bmPR[i]);	
			// compare to second		
			else if(bmPR[i].vecX().isParallelTo(bm2[0].vecX())	)
				bm2.append(bmPR[i]);		
		}	
		// assuming plates
		else if(bmPR.length() == 2)
		{
			if (i==0)	
			{
				bm1.append(bmPR[i]);
				nSet1.append(i);
			}
			else
			{
				bm2.append(bmPR[i]);		
				nSet1.append(i);	
			}	
		}									
	}	

	bm1 = vy.filterBeamsPerpendicularSort(bm1);
	bm2 = vy.filterBeamsPerpendicularSort(bm2);	
	
	for (int i = 0; i < bm1.length(); i++)
		bm1[i].ptCen().vis(i);
	for (int i = 0; i < bm2.length(); i++)
		bm2[i].ptCen().vis(i);		

// find valid couples
	for (int i = 0; i < bm1.length(); i++)
		for (int j = 0; j < bm2.length(); j++)
			if (abs(vy.dotProduct(bm1[i].ptCen()-bm2[j].ptCen())) <= U(1))
			{
				nSet1.append(i);
				nSet2.append(j);
				break;	
			}

// if at least one set is found
	if (nSet1.length() > 0)
	{
	
	// calc intersection bmPR0
		for (int i = 0; i < bmTie.length(); i++)
		{
			Beam bm;
			if (i == 0)
				bm = bm1[0];
			else if (i==1)
				bm = bm2[0];
								
			if (bm.type() == _kTopPlate || bm.type() == _kMidPlate || bm.type() == _kRidge)
			{
				Plane pn(_Pt0, bm.vecX());
				ptX.append(Line(bm.ptCen(), bm.vecX()).intersect(pn,0));	
				ptX[i].transformBy(- _ZW * (_ZW.dotProduct(ptX[i] - _Pt0) + 0.5 * bmTie[0].dD(_ZW)));
			}	
			else if (bm.type() == _kRafter)
			{
				Plane pn(_Pt0, _ZW);
				Line ln(bm.ptCen() - bm.vecD(_ZW) * 0.5 * bm.dD(_ZW), bm.vecX());
				ptX.append(ln.intersect(pn,0.5 * bmTie[0].dD(_ZW)));	
				ptX[i].transformBy(- _ZW * (_ZW.dotProduct(ptX[i] - _Pt0) + 0.5 * bmTie[0].dD(_ZW)));
			}
		}
		
		ptX[0].vis(2);
		ptX[1].vis(3);
	
		ptX = Line(_Pt0, vx).orderPoints(ptX);
	
	// calc distribution
		double dRange = vx.dotProduct(ptX[1]-ptX[0]) - dLength;

		int nNum = dRange/dDistr + 1.99;
		if (_bOnDebug)
			reportMessage("\nRange" + dRange + "  distr:" + dDistr );	
		if (nNum == 0)
		{
			reportMessage("\n" + T("Quantity of 0 calculated, change values."));
			eraseInstance();
			return;			
		}
		double dOffset = dRange / nNum;
	
	// distribute
		Beam bm;
		for (int b = 0; b < nSet1.length(); b++)
		{
			Point3d ptF = ptX[0] + _ZW * U(5) + vx * 0.5 *  dLength;
			//transform point to next set of rafters
			ptF.transformBy(vy * vy.dotProduct(bm1[nSet1[b]].ptCen() - bm1[0].ptCen()));
			ptF.vis(3);			
			for (int i = 0; i <= nNum; i++)
			{
				ptF.vis(i);
				if(!bDebug)
				{
					bm.dbCreate(ptF, vx, vy, vz, dLength, dWidth, dHeight, 0,0,1);	
					bm.setColor(nColor);
					bm.setMaterial("NH");
					bm.setLabel("K");
					bm.setName("Füllholz");
					gr0.addEntity(bm);
					gr1.addEntity(bm);
				}
				ptF.transformBy(vx * dOffset);
				if (_bOnDebug)
					reportMessage("\nptF" + ptF);	
			}
		}
	}// endif set found
// end
	if(!bDebug)
		eraseInstance();
		
	
	

	
	
			
			
			
			
			
			
			






#End
#BeginThumbnail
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
G*$7HSZ,KVCP`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`__9
`






#End
