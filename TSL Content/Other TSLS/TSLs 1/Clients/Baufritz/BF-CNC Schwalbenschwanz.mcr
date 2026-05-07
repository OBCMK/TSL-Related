#Version 7
#BeginDescription
Version 2.1   31.01.2007   th@hsbCAD.de
   - Dialog ergänzt, Vorgabewert Breite geändert (43mm)
Version 2.0   01.08.2005   th@hsbCAD.de
   - Ansatzfräsen entfernt
   - Griffe ergänzt
Version 1.9   18.07.2005   th@hsbCAD.de
   - Indexanpassung für W+P   
Version 1.7   13.07.2005   th@hsbCAD.de
   - Indexanpassung für W+P
Version 1.6   28.06.2005   th@hsbCAD.de
   - Winkelvorgabe von W+P implementiert
Version 1.5   24.05.2005   th@hsbCAD.de
   - Option 'Instanz löschen' Verschiebemaß korrigiert
Version 1.4   23.05.2005   th@hsbCAD.de
   - bei Neuberechnung wird die Instanz entfernt
Version 1.3   23.05.2005   th@hsbCAD.de
   - bugFix 2
Version 1.2   23.05.2005   th@hsbCAD.de
   - bugFix
Version 1.1   23.05.2005   th@hsbCAD.de
   - Stäbe unter Öffnungen werden beimEinfügen über BF-CNC40 erkannt
Version 1.0   23.05.2005   th@hsbCAD.de
   - erzeugt eine Schwalbenschwanzverbindung als Gratleiste am gewählten Stab und in
     der gewählten Zone
   - die Bearbeitung am Stab kann optional als CNC Bearbeitung aktiviert werden
   - ein Löschen und Zurücksetzten sollte über die Option 'instanz löschen' ausgeführt
     werden, da so auch der index und die Größe des Bauteils korrigiert wird
   - dieses TSL kann einzelnd in die Zeichnung eingefügt werden oder über das 
    TSL 'BF-CNC 40' auf alle Stiele einer Wand angewendet werden.





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 2
#MinorVersion 1
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");

	int nArZn[] = {-5,-4,-3,-2,-1,1,2,3,4,5};
	PropInt nZn(1,nArZn, T("Zone"),4);
	
	setExecutionLoops(2);

	PropDouble dWidth(0, U(43), T("Width"));
	PropDouble dAngle(1, U(12), T("Angle"));
	PropDouble dDepth(2, U(12), T("Depth"));
	PropDouble dGap(3, U(2), T("Gap"));
	
	String sArNY[] = {T("No"), T("Yes")};
	PropString sHH(1,sArNY,T("Hundegger"));	
	PropString sDelete(2,sArNY,T("Delete Instance"));

	PropInt nToolingIndex(2,1, T("Tooling index"));		
	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	PropInt nColor (0,171,T("Color"));	
// bOnInsert
	if(_bOnInsert){
		showDialog();
		_Beam.append(getBeam());
		Vector3d vz;
		vz = _Beam[0].element().coordSys().vecZ();
		_Map.setDouble("dOrgDepth", _Beam[0].dD(vz));
		_Pt0 = _Beam[0].ptCen();
		//showDialog();
		return;
	}

// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(171);


// declare standards
	if (_Beam.length() < 0){
		eraseInstance();
		return;
	}
	Element el = _Beam[0].element();
	if (!el.bIsValid()){
		eraseInstance();
		return;
	}

	assignToElementGroup(el,TRUE,0,'E');
	CoordSys cs;
	Point3d ptOrg;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	ptOrg = cs.ptOrg();
	vx = cs.vecX();
	vy = cs.vecY();
	vz = cs.vecZ();

	_Pt0 = _Beam[0].ptCen();	

		
// dove
   Vector3d vxDv,vyDv,vzDv;
	vzDv = vz;
	if (nZn < 0)
		vzDv = -vz;
	vzDv.vis(_Pt0, 150);	
	vyDv = vy;
	vxDv = vyDv.crossProduct(vzDv);
	vxDv.vis(_Pt0, 1);	
	
// enlarge beam
	double dOrgDepth;
	if (!_Map.hasDouble("dOrgDepth"))
		_Map.setDouble("dOrgDepth", _Beam[0].dD(vz));
	if (_Map.hasDouble("dOrgDepth")){
		dOrgDepth = _Map.getDouble("dOrgDepth");
		double dNewDepth = dOrgDepth + dDepth - dGap;		
		if (!_Map.hasInt("bMoved")){
			_Beam[0].setD(vzDv,dNewDepth);
			_Beam[0].setMaterial("Schwalbe");
			_Beam[0].transformBy(vzDv * (dNewDepth - dOrgDepth)/2);
			_Map.setInt("bMoved", 1);	
		}
		if (sDelete == sArNY[1]){
			_Beam[0].setD(vzDv,dOrgDepth);
			_Beam[0].setMaterial("NH");			
			_Beam[0].transformBy(-vzDv * (dNewDepth - dOrgDepth)/4);
			eraseInstance();
			return;				
		}
	}
	
// HH-Dove
	Point3d ptDv = _Pt0 + vzDv * (0.5 * _Beam[0].dD(vz) - dDepth + dGap);
	ptDv.vis(6);
	Cut ct0(ptDv, vzDv);
	Cut ct1(ptDv + vxDv * dWidth/2, vxDv.rotateBy(dAngle, vyDv));
	Cut ct2(ptDv - vxDv * dWidth/2, vxDv.rotateBy(-dAngle-180, vyDv));
	DoubleCut dc0(ct0,ct1);
	DoubleCut dc1(ct0,ct2);
	if (sHH == sArNY[0]){
		dc0.excludeMachineForCNC(_kHundegger);
		dc1.excludeMachineForCNC(_kHundegger);			
	}
	
	_Beam[0].addTool(dc1);	
	_Beam[0].addTool(dc0);

// collect opening plines
	Opening op[] = el.opening();
	PLine plOp[0];
	for (int i = 0; i < op.length(); i++)
		plOp.append(op[i].plShape());


// calculateoffset dependent from angle
	double dOffX = el.zone(nZn).dH() / (tan(90 - dAngle));
	double dSawDepth = dDepth / (sin(90-dAngle));
// find Zmin and Zmax of Zone
	Sheet sh[] = el.sheet(nZn);
	Point3d ptExtreme[2];
	Point3d ptRefInt = ptDv - vxDv * 0.5 * dWidth;
	for (int s = 0; s < 2; s++){
		ptExtreme[0] = ptOrg + vy * U(20000);
		ptExtreme[1] = ptOrg - vy * U(20000);			
		Body bdY(ptRefInt , vy, vx, vz, U(20000), U(0.1),U(1000),0,0,0);
		for (int i = 0; i < sh.length(); i++){
			Body bdInt(sh[i].envelopeBody());
			if (bdInt.intersectWith(bdY)){
				Point3d ptBdExtr[] = bdInt.extremeVertices(vy);
				if (ptBdExtr[0].Z() < ptExtreme[0].Z()){
					ptExtreme[0] = ptBdExtr[0];					
				}
				if (ptBdExtr[1].Z() > ptExtreme[1].Z()){
					ptExtreme[1] = ptBdExtr[1];					
				}
			}
			
			
		}

		//check if location is under opening
		int bUnderOp = FALSE;
		for (int o = 0; o < plOp.length(); o++){
			Point3d ptOp[0];	
		ptOp = plOp[o].intersectPoints(ptDv, vy);
			if (ptOp.length() > 0)
				ptExtreme[1] = ptOp[0];
		}
		
		// relocate
		ptExtreme[0] = ptExtreme[0] - vx.dotProduct(ptExtreme[0] -ptRefInt) * vx - vz.dotProduct(ptExtreme[0] -ptDv) * vz;
		ptExtreme[1] = ptExtreme[1] - vx.dotProduct(ptExtreme[1] -ptRefInt) * vx - vz.dotProduct(ptExtreme[1] -ptDv) * vz;
		
		ptExtreme[0].vis(1);
		ptExtreme[1].vis(2);			

		if (_PtG.length() < 2 && s == 0){
			_PtG.append(ptExtreme[0]);
			_PtG.append(ptExtreme[1]);
		}		
		Point3d ptSaw[0];
		ptSaw = ptExtreme;
		
		ptSaw[0] = ptSaw[0] - vy * vy.dotProduct(ptSaw[0] - _PtG[0]);
		ptSaw[1] = ptSaw[1] - vy * vy.dotProduct(ptSaw[1] - _PtG[1]);
				
		if (s == 1){
			ptSaw .swap(0,1);
			//ptSaw.append(ptSaw [1] + vxDv * U(dWidth)/2);
			//ptSaw[1] = ptSaw [1] + vy * U(20);//dWidth);		
		}
			
		PLine plSaw(vz);
		for (int p = 0; p < ptSaw.length(); p++)
			plSaw.addVertex(ptSaw[p]);
			
		//plSaw.transformBy(vx * dOffX);
		ElemSaw saw(nZn,plSaw, dDepth, nToolingIndex, _kLeft,_kTurnAgainstCourse, _kOverShoot);
		saw.setAngle(-dAngle);
		el.addTool(saw);
		ptRefInt = _Pt0 + vxDv * 0.5 * dWidth;	
		dOffX = -dOffX;
	}// next s	
			
//Display
	//Display dp(nColor);
	//dp.draw(scriptName(),_Pt0, _XW,_YW,0,0,_kDeviceX);





#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0```0`!``#__@`N26YT96PH4BD@2E!%1R!,:6)R87)Y
M+"!V97)S:6]N(%LQ+C4Q+C$R+C0T70#_VP!#`%`W/$8\,E!&049:55!?>,B"
M>&YN>/6ON9'(________________________________________________
M____VP!#`55:6GAI>.N"@NO_____________________________________
M____________________________________Q`&B```!!0$!`0$!`0``````
M`````0(#!`4&!P@)"@L0``(!`P,"!`,%!00$```!?0$"`P`$$042(3%!!A-1
M80<B<10R@9&A""-"L<$54M'P)#-B<H()"A87&!D:)28G*"DJ-#4V-S@Y.D-$
M149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@X2%AH>(B8J2DY25EI>8
MF9JBHZ2EIJ>HJ:JRL[2UMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KAXN/DY>;G
MZ.GJ\?+S]/7V]_CY^@$``P$!`0$!`0$!`0````````$"`P0%!@<("0H+$0`"
M`0($!`,$!P4$!``!`G<``0(#$00%(3$&$D%1!V%Q$R(R@0@40I&AL<$)(S-2
M\!5B<M$*%B0TX27Q%Q@9&B8G*"DJ-38W.#DZ0T1%1D=(24I35%565UA96F-D
M969G:&EJ<W1U=G=X>7J"@X2%AH>(B8J2DY25EI>8F9JBHZ2EIJ>HJ:JRL[2U
MMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KBX^3EYN?HZ>KR\_3U]O?X^?K_P``1
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"W60PH`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`J3V>?FBZY^[_A5*7<13((.",$58"4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`&Q60PH`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`(9[9902.']::=@*$D;1N5
M8<_SK1.XAE`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M&Q60PH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!LD:RKA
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
?3$)0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%``#_V:`"
`





#End
