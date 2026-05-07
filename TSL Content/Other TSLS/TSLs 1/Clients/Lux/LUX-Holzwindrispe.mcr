#Version 7
#BeginDescription
Version 1.1   23.11.2006   HemmeterM@LUXHAUS.de
  -Gruppenzugehörigkeit abgeändert
Version 1.0   07.07.2006   th@hsbCAD.de
   - erzeugt Holzwindrispe inkl. Zusatzbauteile



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	
	PropDouble dHeight(0, U(40), T("Height") + " " + T("Rispe"));
	PropDouble dWidth(1, U(140), T("Width") + " " + T("Rispe"));		
	PropDouble dLengthInc(2, U(200), T("Length") + " " + T("Increment") + " " + T("Rispe"));
	
	PropDouble dHeightKn(3, U(200), T("Height") + " " + T("Knagge"));
	PropDouble dWidthKn(4, U(100), T("Width") + " " + T("Knagge"));		
	PropDouble dLengthKn(5, U(500), T("Length") + " " + T("Knagge"));	

	PropDouble dWidthBei(6, U(80), T("Width") + " " + T("Beiholz") + " " + T("(0 = None)"));		
	PropDouble dLengthBei(7, U(1200), T("Length") + " " + T("Beiholz"));
	
	PropInt nColor (0,33,T("Color"));
				
	int nDebug =false;
	
// bOnInsert
	if(_bOnInsert)
	{	
		showDialog();		
		_Map.setEntity("bmPlate0", getBeam(T("Select top plate")));		
		_Map.setEntity("bmRafter0", getBeam(T("Select rafter at top plate")));	
		_Map.setEntity("bmPlate1", getBeam(T("Select mid plate")));		
		_Map.setEntity("bmRafter1", getBeam(T("Select rafter at mid plate")));						

		Beam bm[0];
		PrEntity ssE(T("Select ridge") + " (" + T("optional") + ")", Beam());
  		if (ssE.go()) 
   			bm = ssE.beamSet();
		if (bm.length() > 0)
			_Map.setEntity("bmPlate2", bm[0]);				
		return;
	}	// end on insert
	
	
// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(33);
	
		
// query beam as entity from map
	Beam bmRafter[0], bmPlate[0];
	Entity ent;
	for (int i = 0; i < _Map.length(); i++)
	{
		if (_Map.hasEntity("bmPlate"+i))
		{	
			ent = _Map.getEntity("bmPlate"+i);
			bmPlate.append((Beam)ent);
		}
		if (_Map.hasEntity("bmRafter"+i))
		{	
			ent = _Map.getEntity("bmRafter"+i);
			bmRafter.append((Beam)ent);
		}	
	}
	
// bOk
	int bOk = TRUE;
	if (bmPlate.length() < 2 || bmRafter.length()<2)
		bOk = FALSE;	
	else if(bmPlate[0].vecX() .isParallelTo(bmRafter[0].vecX()) ||
			 bmPlate[1].vecX() .isParallelTo(bmRafter[1].vecX()))
		bOk = FALSE;		
	else if (bmPlate[0] == bmPlate[1] || bmRafter[0] == bmRafter[1])
		bOk = FALSE;
// stop
	if (!bOk)
	{
		eraseInstance();
		return;	
	}		


// group assignments
	Group gr0("05 Dachstuhl\\01 Stäbe-Hölzer\\05 Freie Objekte");
	
// get mid point	
	Point3d ptMid = (bmRafter[0].ptCen() + bmRafter[1].ptCen())/2;
	_Pt0 = ptMid;
	ptMid.vis(3);
	
	
// get roofplane from rafter 0
	Entity ents[] = bmRafter[0].eToolsConnected();
	// find among the etools the ERoofPlane
	ERoofPlane er;
	for (int e=0; e<ents.length(); e++)
	{
  		if (ents[e].bIsKindOf(ERoofPlane())) 
		{
    		er = (ERoofPlane) ents[e];
    		break; // out of this for loop
  		}
	}
	
// break if roofplane is invalid
	if (!er.bIsValid())
	{
		reportNotice("Die Zuordnung des Sparrens (Fußpfette) zu der Dachfläche ist fehlerhaft." + "\n" +
		"Der Befehl kann nicht ausgeführt werden.");
		eraseInstance();
		return;	
	}	

// declare standards
	CoordSys cs;
	Point3d ptOrg;
	Vector3d vx,vy,vz;

	cs = er.coordSys();
	ptOrg = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();	

	Vector3d vyN = vy.crossProduct(_ZW).crossProduct(-_ZW);
	vyN.vis(ptOrg,3);
			
	vx.vis(ptOrg,1);
	vy.vis(ptOrg,3);
	vz.vis(ptOrg,150);

// intersection points
	Point3d ptX[0], ptXP[0];
	int nFlip = 1;
		if (vx.dotProduct(ptMid-bmRafter[0].ptCen())<0)
			nFlip = -1;
			
	for (int i = 0; i < 2; i++)
	{
		Line ln(bmRafter[i].ptCen() + vz * 0.5 * bmRafter[i].dD(vz), bmRafter[i].vecX());
		ln.transformBy(vx * nFlip * 0.5 * bmRafter[i].dD(vx));
		Plane pn(bmPlate[i].ptCen(), bmPlate[i].vecD(vyN));
		
		ptX.append(ln.intersect(pn,0));
		ptX[i].vis(i);
		bmPlate[i].realBody().vis(i);
		bmRafter[i].realBody().vis(i);
		ptXP.append(ptX[i] - _ZW * (_ZW.dotProduct(ptX[i]-bmPlate[i].ptCen()) - 0.5 * bmPlate[i].dD(_ZW)));		
		ptXP[i].vis(3);
	}	
	
// rispe direction
	Vector3d vxR, vyR, vzR;
	vxR = ptX[1] - ptX[0];
	double dLength = vxR.length();
	vxR.normalize();
	vzR = vz;
	vyR = vzR.crossProduct(vxR);

// relocate ptMid
	ptMid = (ptX[1] + ptX[0])/2;
	vxR.vis(ptMid,1);
	vyR.vis(ptMid,3);
	vzR.vis(ptMid,150);	
	
// the rispe
	double dLL,dWW,dHH;
	dLL = dLength + 2 * dLengthInc;
	dWW = dWidth;
	dHH = dHeight;
	if (dLL > 0 && dWW > 0 && dHH > 0)
	{
		if (nDebug)
		{
			Body bd(ptMid, vxR, vyR, vzR,dLL , dWW, dHH, 0,0,1);
			bd.vis(6);	
		}
		else
		{
			Beam bm;
			bm.dbCreate(ptMid, vxR, vyR, vzR,dLL , dWW, dHH, 0,0,1);
			bm.setColor(nColor);
			bm.setMaterial("NH");
			bm.setGrade("S10");
			bm.setLabel("K");
			bm.setName("Holzwindrispe");
			gr0.addEntity(bm);	
		}
	}
	
// knagge
	dLL = dLengthKn;
	dWW = dWidthKn;
	dHH = dHeightKn;
	
	Vector3d vxKn0, vxKn1;
		
	if (dLL > 0 && dWW > 0 && dHH > 0)
	{
	// top plate
		Vector3d vxKn0 = bmPlate[0].vecX();
		if (vxKn0.dotProduct(ptMid - ptXP[0])<0)
			vxKn0 = -vxKn0;
		if (nDebug)
		{
			Body bd(ptXP[0], vxKn0, vxKn0.crossProduct(_ZW), _ZW,dLL , dWW, dHH, 1,0,1);
			bd.vis(3);	
		}
		else
		{
			Beam bm;
			bm.dbCreate(ptXP[0], vxKn0, vxKn0.crossProduct(_ZW), _ZW,dLL , dWW, dHH, 1,0,1);
			bm.setColor(nColor);
			bm.setMaterial("NH");
			bm.setGrade("S10");
			bm.setLabel("K");
			bm.setName("Rispenbandknagge");
			gr0.addEntity(bm);	
		}	
	// mid plate 1
	 	vxKn1 = bmPlate[1].vecX();
		if (vxKn1.dotProduct(ptMid - ptXP[1])>0)
			vxKn1 = -vxKn1;
		if (nDebug)
		{
			Body bd(ptXP[1], vxKn1, vxKn1.crossProduct(_ZW), _ZW,dLL , dWW, dHH, 1,0,1);
			bd.vis(3);	
		}
		else
		{
			Beam bm;
			bm.dbCreate(ptXP[1], vxKn1, vxKn1.crossProduct(_ZW), _ZW,dLL , dWW, dHH, 1,0,1);
			bm.setColor(nColor);
			bm.setMaterial("NH");
			bm.setGrade("S10");
			bm.setLabel("K");
			bm.setName("Rispenbandknagge");
			gr0.addEntity(bm);	
		}			
	// mid plate 1
		if (nDebug)
		{
			Body bd(ptXP[1] - vxKn1 * (bmRafter[1].dD(vxKn1) + dWidthBei), vxKn1, vxKn1.crossProduct(_ZW), _ZW,dLL , dWW, dHH, -1,0,1);
			bd.vis(3);	
		}
		else
		{
			Beam bm;
			bm.dbCreate(ptXP[1] - vxKn1 * (bmRafter[1].dD(vxKn1) + dWidthBei), vxKn1, vxKn1.crossProduct(_ZW), _ZW,dLL , dWW, dHH, -1,0,1);			
			bm.setColor(nColor);
			bm.setMaterial("NH");
			bm.setGrade("S10");
			bm.setLabel("K");
			bm.setName("Rispenbandknagge");
			gr0.addEntity(bm);	
		}		
	}
		
// beiholz
	dLL = dLengthBei;
	dWW = dWidthBei;
	dHH = bmRafter[1].dD(vz);	
	if (dLL > 0 && dWW > 0 && dHH > 0)
	{
		Line lnBei(ptX[0],vxR);
		Plane pnBei(ptX[1],-vxKn1);
		Point3d ptBei = lnBei.intersect(pnBei,1.5 * bmRafter[1].dD(vxKn1));
		BeamCut bc(bmPlate[0].ptCen(), bmPlate[1].vecX(),bmPlate[1].vecY(),bmPlate[1].vecZ(),bmPlate[1].dL(),bmPlate[1].dW(),bmPlate[1].dH(),0,0,0);
		if (nDebug)
		{
			Body bd(ptBei, bmRafter[1].vecX(), bmRafter[1].vecY(), vz,dLL , dWW, dHH, 0,0,-1);
			bd.subPart(bmPlate[1].envelopeBody());
			bd.vis(40);	
		}	
		else
		{
			Beam bm;
			bm.dbCreate(ptBei, bmRafter[1].vecX(), bmRafter[1].vecY(), vz,dLL , dWW, dHH, 0,0,-1);
			bm.setColor(nColor);
			bm.setMaterial("NH");
			bm.setGrade("S10");
			bm.setLabel("K");
			bm.setName("Beiholz");
			bm.addToolStatic(bc);
			gr0.addEntity(bm);	
		}		
			
	}		
	
	if (!nDebug)
		eraseInstance();
			



#End
#BeginThumbnail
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
CB=U<\UJSL3TQ!0`4`%`!0`4`%`!0`4`%`!0`4`%`"T`?_]D`
`



#End
