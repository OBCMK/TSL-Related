#Version 7
#BeginDescription
Version 1.4   18.07.2005   th@hsbCAD.de
   - bugFix Dachneigung >= 45°
Version 1.3   11.10.2004   th@hsb-systems.de
   - Übersetzung ergänzt
   - Stellbretter zwischen ungleich starken Sparren werden korrekt berechnet
Version 1.2   16.09.2004   th@hsb-systems.de
   - kein DX-Export der Bearbeitung
Version 1.1   24.08.2004   th@hsb-systems.de
   - Ausrichtung WKS korrigiert
Version 1.0   30.07.2004   th@hsb-systems.de
   - erzeugt die Bearbeitung zwischen einem Stellbrett und zwei Sparren
   - dieses wird über das hsbTSL STELLBRETT VERTEILUNG.MCR aufgerufen




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 4
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");

	PropDouble dWidth(0,U(16),T("Width"));
	PropDouble dHeight(4,U(200),T("Height"));
	PropDouble dDepth(1,U(15),T("Depth of groove"));
	PropDouble dGapAtSide(2,U(1.5),T("Gap at side"));
	PropDouble dGapLength(3,U(5),T("Gap in length"));


	String sArOrient[] = { T("Perpendicular to RCS"), T("Perpendicular to WCS")}; 
	PropString sOrient(0,sArOrient,T("Orientation"));

	String sMasterTSL = "Stellbrett Verteilung";

	setExecutionLoops(2);
//on insert
	if(_bOnInsert) {
		//showDialog();
		reportNotice("\n\n*****************************************************************************" +  
						"\n" + T("NOTE") + ":" + 
						"\n" + scriptName() + " " + T("is a satellite tsl") + "\n" +
							T("The insertion can only be done by the tsl") + ": " + sMasterTSL +
						  "\n*****************************************************************************");
		eraseInstance();
		return;
		/*_Beam.append(getBeam(T("select first rafter")));
		_Beam.append(getBeam(T("select second rafter")));
		_Beam.append(getBeam(T("select blocking")));
		_Pt0 = getPoint(T("select insertion point"));
		*/
		//_XU = _Beam[0].vecY();
		//_YU = _Beam[0].vecZ();
	}
// END _bOnInsert____________________________________________________________________________________________________________________


//collect roofplane
	if (_Beam.length()<3){
		eraseInstance();
		return;
	}
	
	ERoofPlane rp;
	if (_Map.hasEntity("ER")) { // move to the _Entity array
		Entity ent = _Map.getEntity("ER");
		rp = (ERoofPlane)ent;
		if (rp.bIsValid()) {
			_Entity.append(rp);
		}
		else{
			reportMessage("\n" + T("No Roofplane found"));
			eraseInstance();
			return;	
		}		
		//_Map = Map(); // assign empty map
	}

	CoordSys csRoof;
	csRoof = rp.coordSys();
	csRoof.vis(8);
	
	Vector3d vx,vy,vz;
	Point3d p0 = csRoof.ptOrg();
	vx = csRoof.vecX();
	vy = csRoof.vecY();
	vz = csRoof.vecZ();

/*
	Vector3d vx,vy,vz;
	vx = -_Beam[0].vecY();
	vy = _Beam[0].vecX();
	vz = vx.crossProduct(vy);
*/
vx.vis(_Pt0,1);
vy.vis(_Pt0,3);
vz.vis(_Pt0,150);
// get insertion point
	Vector3d vxx;
	vxx = _ZW.crossProduct(vx);
	vxx.vis(_Pt0, 2);

//collect all ref points of valid beams
	Point3d pRef[0];
	Plane pnRef(_Pt0, vxx);
	Beam bmRoof[0];
	bmRoof.append(_Beam[0]);
	bmRoof.append(_Beam[1]);

	for (int i = 0; i < bmRoof.length(); i++) {
		Point3d pInter = Line(bmRoof[i].ptCen() , bmRoof[i].vecX()).intersect(pnRef,0);//- dProject * bmRoof[i].vecD(vz)
		pInter = pInter - _ZW * _ZW.dotProduct(pInter - _Pt0);
		pRef.append(pInter);
		pRef[pRef.length()-1].vis(i);
	}	
// now vis it
	CoordSys cs;
	double dRotAngle;
	if (sOrient == sArOrient[1]) {
		if (_bOnDebug) 
			reportMessage("\nRotate it" + vz);
		dRotAngle =-_ZW.angleTo(vz);
		cs.setToRotation(dRotAngle ,vx,_Pt0);
	}
	if (_bOnDebug) 
		reportMessage("\n" + sOrient + " " + "Rotation" + dRotAngle);

	for (int i=0; i<bmRoof.length()-1; i++) {
		Point3d pIns = (pRef[i] + bmRoof[i].dD(vx) * 0.5 * vx + pRef[i+1] - bmRoof[i+1].dD(vx) * 0.5 * vx)/2;
		double dLength = Vector3d(pRef[i] - pRef[i+1]).length() - (bmRoof[i].dD(vx) + bmRoof[i+1].dD(vx)) * 0.5 + 2 * dDepth; 
		//MetalPart mp(pIns, vx, vz, vy, dLength, dHeight, dWidth,0,1,1);
		//mp.transformBy(cs);

		Cut ct0 (pIns + vx * 0.5 * dLength, vx);
		Cut ct1 (pIns - vx * 0.5 * dLength, -vx);
		_Beam[2].addTool(ct0,1);
		_Beam[2].addTool(ct1,1);
		BeamCut bc0(pIns, vx, vz, vy, dLength + dGapLength * 2, dHeight*3, dWidth + dGapAtSide,0,0,1);
		bc0.transformBy(cs);
		_Beam[0].addTool(bc0);
		_Beam[1].addTool(bc0);
	}

// allign blocking
	double dAngle = _Beam[2].vecZ().angleTo(_Beam[0].vecX()) + dRotAngle;
	CoordSys csBm;
	if (abs(dAngle) >= 0.001){
		csBm.setToRotation(dAngle ,vx,_Pt0);
		_Beam[2].transformBy(csBm);
	}
	_Beam[2].setPtCtrl(_Pt0 + _Beam[2].dD(vxx) * _Beam[2].vecD(vxx) * 0.5 + _Beam[2].dD(_ZW) * _ZW * 0.5  , vx);

// set display
	Display  dp(_Beam[2].color());
	int nFlipDp = -1;
	double dDpDepth = dDepth + dGapLength;
	for (int i = 0; i < 2; i++) {
		Vector3d vxDp = (pRef[0] + pRef[1])/2 - pRef[i];
		vxDp.normalize();
		PLine plDp(_ZW);
		 
		Point3d pDp = pRef[i] + vxDp * 0.5 * bmRoof[i].dD(vxDp);
		plDp.addVertex(pDp);
		plDp.addVertex(pDp  - vxDp * dDpDepth);
		plDp.addVertex(pDp  - vxDp * dDpDepth + nFlipDp  * vxDp.crossProduct(_ZW) * (dWidth + dGapAtSide));
		plDp.addVertex(pDp  + nFlipDp  * vxDp.crossProduct(_ZW) * (dWidth + dGapAtSide));
		plDp.addVertex(pDp  - vxDp * dDpDepth);
		plDp.addVertex(pDp  - vxDp * dDpDepth + nFlipDp  * vxDp.crossProduct(_ZW) * (dWidth + dGapAtSide));
		plDp.addVertex(pDp);		
		plDp.close();
		//plDp.transformBy(cs);
		dp.draw(plDp);
		nFlipDp = 1;	
	}


setDependencyOnEntity(rp);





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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P`J#0.M`"?6@!?K0`=*`"@`
MH`*`&D8H$)0`4`212F,XZKZ4[B:+8(8`@Y!JB1:`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@"F1V-9F@
MG\Z8!UH`3V-`"T`'2@`^E`!0`4`-(]*!#<T`+0`Z.1HVR.G<>M,"XCK(,J:H
M@=0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0!78`DCTK,LC(QP:!B=Z8!UXH`3I0`O2@`^E`!UH`*`"@!"N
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
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
-*`"@`H`*`"@`H`#_V0*`
`




#End
