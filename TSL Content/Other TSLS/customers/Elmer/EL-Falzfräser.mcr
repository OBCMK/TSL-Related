#Version 7
#BeginDescription
Version 1.3   10.11.2005   th@hsbCAD.de
   - Nuttiefe geändert
Version 1.2   10.11.2005   th@hsbCAD.de
   - Darstellung Länge und Breite vertauscht
Version 1.1   10.11.2005   th@hsbCAD.de
   - HH Export verbessert
   - Position Falzfräsung korrigiert
Version 1.0   09.11.2005   th@hsbCAD.de
   - erzeugt Falzfräsungen in Abhängigkeit einer Glasscheibe an gewählten Bauteilen
   - Darstellung der Scheibengröße in der Elementansicht
   - Nutfräsung wird an HH übergeben, jedoch nicht dargestellt
   - Falzfräsung wird dargestellt, jedoch nicht an HH übergeben


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
//basics and props
	U(1,"mm");
	PropDouble dGapDepth(0, U(3), T("Gap Depth"));
	PropDouble dGapWidth(1, U(5), T("Gap Width"));


	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	PropInt nColor (0,171,T("Color"));	
	
//on insert
	if (_bOnInsert){
		PrEntity ssE(T("Select a set of beams"), Beam());		
  		if (ssE.go()){
	 		Entity ents[0];
    		ents = ssE.set();
			for (int i = 0; i < ents.length(); i++) 
				_Beam.append((Beam)ents[i]);
		}
		_Sheet.append(getSheet(T("Select Glass-Sheet")));
		Point3d pt[0];
		pt = _Sheet[0].plEnvelope().vertexPoints(TRUE);
		_Pt0.setToAverage(pt);	
		return;
	}


// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(171);
	
// set standards
	Sheet sh;
	if (_Sheet.length() < 1){
		if (_Entity.length() > 0){
			Entity ent= _Entity[0];
			Sheet shFromEnt = (Sheet)ent;
			if(shFromEnt.bIsValid())
				_Sheet.append(shFromEnt); 
		}
		else{
			eraseInstance();
			return;
		}
		
	}
	Beam bm[0];
	if (_Beam.length() < 1){
		eraseInstance();
		return;
	}	
	bm = _Beam;
	
	
	sh = _Sheet[0];
	Vector3d vx, vy, vz;
	vx = 	sh.vecY();
	vy = 	sh.vecX();
	vz = 	sh.vecZ();

// assigning
	assignToGroups(sh);

// reposition _Pt0
	_Pt0 = _Pt0 - vz * vz.dotProduct(_Pt0 - sh.ptCen());		
	
		
// get length & width
	double dLengthSh, dWidthSh;
	dLengthSh = sh.solidLength();
	dWidthSh = sh.solidWidth();	

	// get length and width from map after dbCreate
	if (dLengthSh <= 0 || dWidthSh <= 0){
		if (_Map.hasDouble("dXBound"))
			dWidthSh = _Map.getDouble("dXBound");
		if (_Map.hasDouble("dYBound"))
			dLengthSh = _Map.getDouble("dYBound");
	}
	
//Display
	Display dp(nColor);
	dp.dimStyle(sDimStyle);
	dp.addViewDirection(vz);
	String sLengthSh, sWidthSh;
	sLengthSh.formatUnit(dLengthSh, sDimStyle);
	sWidthSh.formatUnit(dWidthSh, sDimStyle);	
	dp.draw(sWidthSh + "x" + sLengthSh, _Pt0, vx, vy, 0,0);

// loop over verteces
	Point3d pt[0];
	pt = sh.plEnvelope().vertexPoints(FALSE);
	for (int i = 0; i < pt.length()-1;i++){
		Vector3d vxDD, vyDD, vzDD;
		vxDD = pt[i+1] - pt[i];
		vzDD = vz;
		vyDD = vxDD.crossProduct(vzDD);
		double dDDLength =vxDD.length();
		vxDD.normalize();
		vyDD.normalize();
		vxDD.vis((pt[i] + pt[i+1])/2	,1);
		vyDD.vis((pt[i] + pt[i+1])/2	,3);
		vzDD.vis((pt[i] + pt[i+1])/2	,150);
		
		Point3d ptTool = (pt[i] + pt[i+1])/2;
		ptTool.vis(4); 
		double dDaddoDepth;
		if (bm.length() > 0)
				dDaddoDepth = vzDD.dotProduct(bm[0].ptCen() - ptTool) + 0.5 * bm[0].dD(vz);
		Point3d ptRef = ptTool + vz * dDaddoDepth;
		ptRef.vis(1);
		Daddo dd(ptTool - vz * (dGapDepth + U(4)), vxDD, vyDD, -vzDD, dDDLength + dGapWidth *2, U(5), dDaddoDepth + (dGapDepth + U(4)),0,0,-1);	
		dd.setOverShoot(_kOverShoot);
		dd.setDoSolid(FALSE);
		dd.transformBy( -vyDD * dGapWidth/2 - vzDD * (dGapDepth + U(5)));

		
		Rabbet rb(ptTool , vxDD, vyDD, -vzDD, dDDLength + dGapWidth *2, U(100), U(1000),0,1,-1);
		rb.setOverShoot(_kOverShoot);		
		rb.transformBy( -vyDD * dGapWidth - vzDD * dGapDepth);
		rb.excludeMachineForCNC(_kAnyMachine);
		for (int b = 0; b < bm.length();b++){
			PlaneProfile ppBm = bm[b].envelopeBody().extractContactFaceInPlane(Plane(ptRef, vz), U(1));
			ppBm.vis(3);
			if (ppBm.pointInProfile(ptTool) == _kPointInProfile || ppBm.pointInProfile(ptTool) == _kPointOnRing && 
				bm[b].vecX().isParallelTo(vxDD)){
				//reportNotice("\nadding:" + i + " to " + b);
				bm[b].addTool(dd);
				bm[b].addTool(rb);				
			}
		}// next b
		
		
	}
		
	
	
	
	
	
	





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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"-4"]/SK=)(Z%%(=3*"@`H
M`*`"@!"<#)H`8SYX%0Y=C-R[#*@@*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`#'K3&+U]A0&XF?2@`I""@`H`%^\/K36XUN.?[[?6L5L)[B4Q!0`4`#?
MZL_4?UH6X/8BJB0H`*`"@`H`*`"@`H`MUT'4%`!0`4`%`#6<+]:3=B7*Q$26
MZUFW<S;N%(04`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0``9I@+TZ<F@?H'3
MKR:`]1"<T""D`4`%`!0`J_>'UIC6X$Y.36)(4P"@`H`1O]6?J/ZT+<'L1U1(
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
>??7ZTGL-;D-60%`!0`4`%`!0`4`%`!0`4`%``/_9
`



#End
