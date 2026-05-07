#Version 7
#BeginDescription
Version 1.0   1.12.2004   th@hsb-systems.de 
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
// general
	U(1,"mm");

	PropDouble dOffset0(0,U(0), T("Offset") + " 1");
	PropDouble dOffset1(1,U(0), T("Offset") + " 2");
	PropDouble dDiam (2,U(20), T("Diameter"));
	PropDouble dDelta (3,U(50), T("Istor") + " " + T("Delta"));

	PropDouble dPH(4, U(60), T("Height"));
	PropDouble dPW(5, U(60), T("Width"));
	PropDouble dAngle (6,0, T("Angle"));

	PropDouble dCutOffset1(7,U(0), T("Offset") + " " + T("Cut"));
	//setExecutionLoops(2);




// Props
	

// on insert
	if (_bOnInsert){
		_Beam.append(getBeam(T("select first gluelam")));
		_Beam.append(getBeam(T("select second gluelam")));
		
		_Pt0 = getPoint();
		for (int i = 0; i < 4; i++){
			_PtG.append(getPoint());
			_Beam.append(getBeam(T("select packet")));
		}
	}// end bOnInsert

// add beams from mapWVX to beam array
	int bValidBm[0];
	for (int i = 0; i < 2; i++){
		for (int j = 0; j < 2; j++){
			if (_Map.hasEntity("bm" + i + "_" +j)){
				Entity ent = _Map.getEntity("bm" + i + "_" +j);
				Beam bm;
				bm = (Beam)ent;
				_Beam.append(bm);
				bValidBm.append(TRUE);
			}//endif
			else
				bValidBm.append(FALSE);
		}//next j
	}//next i


// reposition grips relative to packet x-axis
		//_PtG[0] = _PtG[0] - _Beam[2].vecZ() * (_Beam[2].vecZ().dotProduct(_PtG[0] - _Beam[2].ptCen()) - dOffset0);
		//_PtG[1] = _PtG[1] - _Beam[3].vecZ() * (_Beam[3].vecZ().dotProduct(_PtG[1] - _Beam[3].ptCen()) - dOffset1);
		//_PtG[2] = _PtG[2] - _Beam[4].vecZ() * (_Beam[4].vecZ().dotProduct(_PtG[2] - _Beam[4].ptCen()) - dOffset0);
		//_PtG[3] = _PtG[3] - _Beam[5].vecZ() * (_Beam[5].vecZ().dotProduct(_PtG[3] - _Beam[5].ptCen()) - dOffset1);

	for (int i = 0; i < 4; i++){
		
		_PtG[i].vis(i);
	}


// define local vectors
	Vector3d vx0, vx1;
	vx0 = _PtG[0] - _PtG[3];
	vx0.normalize();
	vx1 = _PtG[2] - _PtG[1];
	vx1.normalize();


	vx0.vis(_Pt0,1);

// draw istor
	Display dpIstor(151);
	Body bd0(_PtG[0] + vx0 * dDelta, _PtG[3] - vx0 * dDelta, dDiam);
	Body bd1(_PtG[2] + vx1 * dDelta, _PtG[1] - vx1 * dDelta, dDiam);
	dpIstor.draw(bd0);
	dpIstor.draw(bd1);


// Drill
	Drill dr0(_PtG[0] + vx0 * U(10000) , _PtG[3] - vx0 * U(10000), dDiam);
	Drill dr1(_PtG[2] + vx1 * U(10000) , _PtG[1] - vx1 * U(10000), dDiam);

	dr0.addMeToGenBeamsIntersect(_Beam);
	dr1.addMeToGenBeamsIntersect(_Beam);


// now do quadcut+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
// collect all vectors along line
	Vector3d vxCRef[0];
	vxCRef.append(_PtG[0]- _PtG[3]);
	vxCRef[0].normalize();
	vxCRef.append(_PtG[1]- _PtG[2]);
	vxCRef[1].normalize();
	vxCRef.append(-vxCRef[1]);
	vxCRef.append(-vxCRef[0]);

	for (int i = 0; i < 4; i++) {
		Vector3d vxC, vyC, vzC;
		vxC = vxCRef[i];
		vxC.normalize();
		vxC.vis(_PtG[i],1);

		// setRotation CoordSys
		CoordSys csRot;
		csRot.setToRotation(dAngle,vxC,_PtG[i]);

		vyC = vxC.crossProduct(_Beam[i+2].vecD(_ZW));
		vyC.transformBy(csRot);
		vyC.vis(_PtG[i],3);
		vzC = vxC.crossProduct(vyC);
		vzC.vis(_PtG[i],150);

		// collect vectors of beam aligned in vxC
		Vector3d vx, vy, vz;
		vz = _Beam[i+2].vecD(_ZW);
		vy = _Beam[i+2].vecD(vyC);
		if (vy.dotProduct(vxC) < 0)
			vy = -vy;
		vx = vy.crossProduct(vz);
		vx.vis(_Beam[i+2].ptCen());
		vy.vis(_Beam[i+2].ptCen());
		vz.vis(_Beam[i+2].ptCen());

		// get plane in beamY dir
		Plane pnY(_Beam[i+2].ptCen(), vy);
		Line ln0(_PtG[i], vxC);

		// find intersection on plane
		Point3d ptX0;
		ptX0 = ln0.intersect(pnY,0);
		ptX0.vis(3);

		// declare reference
		Point3d ptRef = ptX0;

		// declare rectangle vertices at reference
		Point3d ptCorner[0];
		ptCorner.append(ptRef - vyC * 0.5 * dPW - vzC * 0.5 * dPH);
		ptCorner.append(ptRef - vyC * 0.5 * dPW + vzC * 0.5 * dPH);
		ptCorner.append(ptRef + vyC * 0.5 * dPW + vzC * 0.5 * dPH);
		ptCorner.append(ptRef + vyC * 0.5 * dPW - vzC * 0.5 * dPH);

		// array for distances
		double dDistX[0];

		// loop over rectangle corners
		for (int i= 0; i < ptCorner.length(); i++){
			// find intersection with beam
			LineBeamIntersect lbi(ptCorner[i], vxC, _Beam[i+2],0);
			if (lbi.nNumPoints()>0){
				lbi.pt1().vis(5);
				lbi.pt2().vis(5);
			}
			double dTmpDist;
			dTmpDist = vxC.dotProduct(lbi.pt1() - ptCorner[i]);
			if (abs(dTmpDist) <= _Beam[i+2].dD(vy)) dDistX.append(dTmpDist);
			dTmpDist = vxC.dotProduct(lbi.pt2() - ptCorner[i]);
			if (abs(dTmpDist) <= _Beam[i+2].dD(vy)) dDistX.append(dTmpDist);
		}

		// order distances
		double dTmp;
		for (int i = 0; i < dDistX.length()-1; i++){
			for (int j = 0; j < dDistX.length()-1; j++){
				if (dDistX[j] > dDistX[j+1]){
					dTmp = dDistX[j];
					dDistX[j] = dDistX[j+1];
					dDistX[j+1] = dTmp;
				}
			}
		}

		// define cut with smallest distance to reference, as it is ordered it will be the 4th entry in array
		if (dDistX.length()<=0) dDistX.append(0);
		Cut ct(ptX0 + vxC * (dDistX[0] - dCutOffset1), vxC);

		// addTool
		_Beam[i+2].addTool(ct,0);

		// show metals
		MetalPart mp3(ptX0 + vxC * (dDistX[0] - dCutOffset1), vxC, vyC, vzC, U(10), dPW, dPH, 1,0,0);
		mp3.addTool(dr0);
		mp3.addTool(dr1);

	}


// draw collisions
	Display dpColl(1);
	Body bdColl;
	bdColl = bd1;
	bdColl.intersectWith(bd0);
	if (bdColl.volume() > U(200)){
		dpColl.draw(bdColl);
		dpColl.draw(T("Collision") + "!", bdColl.ptCen(), _XW, _YW, 0,0,_kDeviceX);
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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"E0`4`%`$D+[6P>AIH3+:F
MJ)%-,"&5-PP.O:I:&BK4E!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`#UC9O84FTB7)(E6-5]S4-M
MD.38ZD2%`%6M3<*`"@`H`M0ON6J1+)A5"$89%("K,N&W=CU^M2RD14AA0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`#UC9O84FTB7)(E6-5]S4-MD.38ZD2%`!0`4`5:U-PH`*`"@!\;;6]J:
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
E*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@#_V6F-
`

#End
