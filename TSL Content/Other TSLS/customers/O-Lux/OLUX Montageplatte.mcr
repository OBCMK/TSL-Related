#Version 7
#BeginDescription
Version 1.2   06.05.2008   th@hsbCAD.de
   - Schraffurdarstellung in Draufsicht unterdrückt
   - Sperrfläche ergänzt
Version 1.1   06.09.2007   th@hsbCAD.de
   - Zuordnung zum Layer der gewählten Platte -> Schraffur wird unabhängig
     von den Elementwerkzeugen angezeigt
   - Verwendung von AutoCAD Schraffurmustern
   - Berücksichtigung von Öffnungen in der Platte
Version 1.0   13.12.2005   th@hsbCAD.de
   - konvertiert gewählte Platten in Montageplatten
   - schraffiert Montageplatten
   - zusätzliche Platten können über den Befehl HSB_LINKTOOLS ergänzt werden
   - es werden Platten mit der Zeichenkette 'Montage' in der Materialbezeichnung erkannt


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	PropString sHatch(0, _HatchPatterns, T("Hatch pattern"));
	PropDouble dPatternScale(0,U(100), T("Hatch Scale"));
	PropDouble dAngleInDegrees(1,0, T("Hatch Angle"));
//on insert
	if(_bOnInsert){
	
		PrEntity ssE("\n" + T("Select Sheets"),Sheet());
		Entity ents[0];
		if (ssE.go())
			ents = ssE.set();
		
		for (int i = 0; i < ents.length(); i++)
			_Sheet.append((Sheet)ents[i]);

		Sheet sh[0];
		sh = _Sheet;
		for (int i = 0; i < sh.length(); i++){
			String sMat = sh[i].material();
			String sMont = T("Montage");
			sMat.makeUpper();
			sMont.makeUpper();			
			if (sMat.find(sMont,0) < 0)
				sh[i].setMaterial(sh[i].material() + " " + T("Montage"));
		}
		// preset ansi31 if available
		if (_HatchPatterns.find("ANSI31")>-1)
			sHatch.set("ANSI31");
					
	}
	
// declare standards
	if (_Sheet.length() < 1)
		return;
		
	Element el = _Sheet[0].element();
	if (!el.bIsValid()) return;

	CoordSys cs;
	Point3d ptOrg;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	ptOrg = cs.ptOrg();
	_Pt0 = ptOrg;
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ(); 
	
	Sheet sh[0];
	sh = _Sheet;

// assign to element
	for (int i = 0; i < sh.length(); i++)
		assignToElementGroup(el,FALSE,sh[i].myZoneIndex(),'Z');	

// Display
	Display dp, dp1(-1),dp2(-1),dp3(-1), dp4(-1),dp5(-1), dp_1(-1), dp_2(-1), dp_3(-1), dp_4(-1), dp_5;
	dp1.elemZone(el,1, 'Z');
	dp2.elemZone(el,2, 'Z');
	dp3.elemZone(el,3, 'Z');
	dp4.elemZone(el,4, 'Z');
	dp5.elemZone(el,5, 'Z');				
	dp_1.elemZone(el,-1, 'Z');
	dp_2.elemZone(el,-2, 'Z');
	dp_3.elemZone(el,-3, 'Z');
	dp_4.elemZone(el,-4, 'Z');
	dp_5.elemZone(el,-5, 'Z');

//hatch
	Hatch hatch(sHatch, dPatternScale);
	hatch.setAngle(dAngleInDegrees);

	
// show sheets
	int nCnt;
	String sMont = T("Montage");
	sMont.makeUpper();
	for (int i = 0; i < sh.length(); i++){
		
		String sMat = sh[i].material();	
		sMat.makeUpper();	
		if (sMat.find(sMont,0) > -1){
			//append to _Entity
			_Entity.append(sh[i]);
			setDependencyOnEntity(_Entity[_Entity.length()-1]);
			
			nCnt++;
			int nZn = sh[i].myZoneIndex();
			if (sh[i].myZoneIndex() == 1)
				dp = dp1;
			else if (sh[i].myZoneIndex() == 2)
				dp = dp2;
			else if (sh[i].myZoneIndex() == 3)
				dp = dp3;
			else if (sh[i].myZoneIndex() == 4)
				dp = dp4;	
			else if (sh[i].myZoneIndex() == 5)
				dp = dp5;
			else if (sh[i].myZoneIndex() == -1)
				dp = dp_1;
			else if (sh[i].myZoneIndex() == -2)
				dp = dp_2;
			else if (sh[i].myZoneIndex() == -3)
				dp = dp_3;
			else if (sh[i].myZoneIndex() == -4)
				dp = dp_4;
			else if (sh[i].myZoneIndex() == -5)
				dp = dp_5;																								
	
			dp.addHideDirection(vy);			
			dp.color(sh[i].color());
			PlaneProfile pp;
			//pp = sh[i].profShape();		
			//06.05.2008 th
			//pp = sh[i].realBody().extractContactFaceInPlane(Plane(sh[i].ptCen(),el.zone(nZn).vecZ()), el.zone(nZn).dH());
			pp = sh[i].realBody().shadowProfile(Plane(sh[i].ptCen(),el.zone(nZn).vecZ()));
			dp.draw(pp,hatch);
			
			// add nonail area
			PLine plNN[] = pp.allRings();
			int bIsOp[] = pp.ringIsOpening();
			for (int i = 0; i < plNN.length();i++)
			{
				if (!bIsOp[i])
					el.addTool(ElemNoNail(sh[i].myZoneIndex(),plNN[i]));
			}
		}
	}
	
	if (nCnt < 1){
		eraseInstance();
		return;
	}




#End
#BeginThumbnail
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
:****`"BBB@`HHHH`****`"BBB@`HHHH`_]FB
`


#End
