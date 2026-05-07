#Version 7
#BeginDescription
Version 1.9   04.04.2006   th@hsbcad.de
   - free angles beamcuts enhanced
Version 1.8   29.08.2005   th@hsbcad.de
   - new option 'dove end gap' shortens male dove
Version 1.7   22.08.2005   th@hsbcad.de
   - new option 'dove gap' enlarges female dove milling
Version 1.6   18.08.2005   th@hsbcad.de
   - bugFix for TopMillwidth = 0  
Version 1.5   17.08.2005   th@hsbcad.de
   - tool completly reviewed
   - new option ' use half angle' will set some of the properties
     automaticly and restrict some values
   - dove creation controlled by minimal value of ground of housing
   - new option 'create dove' will create faster cuts at the end of the
     log if set to 'no'
Version 1.4   16.08.2005   th@hsbcad.de
   - new option 'Extra Width Base of Dove' extends the base of the dove and
     calculates angle of side millings regarding to it.
Version 1.3   12.08.2005   th@hsbcad.de
   - Top Milling now consists of two seperate millings which can
     be adjusted individually
   - latereal offset of dovetail has being introduced
Version 1.2   10.08.2005   hs@hsbcad.de
   -top milling shape hardcoded to predefined log extrusionprofile
   -top milling consists of two beamcuts
Version 1.1   08.08.2005   th@hsbCAD.de
   - supports now also mitred connections
   - reference for the offset of top mill is now the outside surface of the selected side
Version 1.0   05.08.2005   th@hsbCAD.de
   - creates a log connection between two logs of the same Z-elevation









#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	String sArNY[] = {T("No"), T("Yes")};
	PropDouble dDepthHs(0, U(33), T("Depth House"));
	PropDouble dXWidth(1, U(74), T("Dove Width"));
	PropDouble dGap(12, U(0), T("Dove Gap"));
	PropDouble dGapEnd(13, U(0), T("Dove End Gap"));
	PropDouble dYHeight(2, U(179), T("Dove Height"));
	PropDouble dZDepth(3, U(25), T("Dove Depth"));
	PropDouble dAlfa(4, U(3), T("Angle"));
	PropDouble dOffset(8, U(0), T("Dove Lateral Offset"));
	PropDouble dExtraWidth(11, U(0), T("Extra Width Base of Dove"));
	PropString sWithDove(3, sArNY, T("Create Dove"),1);
	PropString sHalfAngle(2, sArNY, T("Use half angle"),1);

	
	String sArSide[] = {T("Left"), T("Right")};
	PropString sSide(1, sArSide, T("Side of Top Mill"));	
	PropDouble dWidthTop(5, U(20), T("Width of Top Mill"));
	PropDouble dHeightTop(6, U(20), T("Height  of Top Mill"));						
	PropDouble dOffTop(7, U(32), T("Offset Top Mill to Edge"));
	PropDouble dOffTop1(10, U(0), T("Offset Rotated Mill to Edge"));
	PropDouble dAngleTop(9, 22.823696, T("Angle Top Mill"));
				
	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	PropInt nColor (0,4,T("Color"));


// bOnInsert
	if(_bOnInsert){
		_Beam.append(getBeam(T("Select Male Beam")));
		_Beam.append(getBeam(T("Select Female Beam")));
		showDialog();

		return;
	}


// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(3);

// ints
	int nSide = sArSide.find(sSide,0);
	if (nSide == 0)
		nSide = -1;
	int nHalfAngle = sArNY.find(sHalfAngle,1);
	int bCreateBcs = TRUE;
	int bCreateGroundBc = TRUE;
	
// limitations
	if (nHalfAngle){
		dOffset.set(0);
		dOffset.setReadOnly(TRUE);
		dExtraWidth.setReadOnly(TRUE);
	}
	else{
		dExtraWidth.setReadOnly(FALSE);	
		dOffset.setReadOnly(FALSE);
	}		
			
// invalid
	if (_Beam.length() < 2){
		eraseInstance();
		return;
	}
	
	

// declare standards
	Beam bm0, bm1;
	bm0 = _Beam[0];
	bm1 = _Beam[1];

	Vector3d vx, vy, vz;
	vz = _Z1;
	vy = bm1.vecD(_ZW);
	vx = vz.crossProduct(vy);
	vy.vis(_Pt0,3);
	vx.vis(_Pt0,1);
	vz.vis(_Pt0,150);
	
//	stretch
	Point3d ptOrg = Line(_Pt0, _X0).intersect(_Plf,dDepthHs ); //_Pt0 + _Z1 * dDepthHs - dOffset * vx;
	double dMyDepth = dZDepth;
	if (sWithDove == sArNY[0])
		dMyDepth = 0;
	bm0.addTool(Cut(ptOrg + _Z1 * (dMyDepth - dGapEnd) , _Z1), _kStretchOnToolChange);	

	if (!nHalfAngle)
			ptOrg.transformBy(vx * dOffset);
	ptOrg.vis(0);


		
// find have angle
	double dAngleTo = _X0.angleTo(vx);
	double dHalfAngleL = -dAngleTo/2;
	double dHalfAngleR = (180 -dAngleTo)/2;	
	
// base points	
	Point3d pt0, pt1, pt11, pt2, pt31,  pt3;	
	pt0 = _Pt0 - 0.5 * vx * bm0.dD(vx)/sin(dAngleTo);//bm0.dD(vx);	
	//pt2 = _Pt0 + 0.5 * vx * bm0.dD(vx)/sin(dAngleTo);//bm0.dD(vx);		
	CoordSys csMirr;
	csMirr.setToMirroring(Plane(_Pt0, vx));
	pt2 = pt0;
	pt2.transformBy(csMirr);
	if (nHalfAngle){
		// left		
		Line ln (pt0, _X0);
		CoordSys csRotL, csRotR;
		csRotL.setToRotation(dHalfAngleL, vy, pt0);
		ln.transformBy(csRotL);
		pt1 = ln.intersect(_Plf, dDepthHs);
		pt11 = pt1;
		
		//right
		ln = Line (pt2, _X0);
		csRotR.setToRotation(dHalfAngleR, vy, pt2);
		ln.transformBy(csRotR);
		pt3 = ln.intersect(_Plf, dDepthHs);
		pt31 = pt3;//ptOrg + 0.5 * vx * dExtraWidth;

		
		// get imaginary intersection point
		Plane pnX(pt0, bm0.vecD(vx));
		//csRot.setToRotation(dHalfAngleL, vy, pt0);	
		pnX.transformBy(csRotL);	
		Point3d ptX;
		ptX = ln.intersect(pnX,0);
		ptX.vis(6);
		
		double dDist1_3 = vx.dotProduct(pt3-pt1);
		if (dDist1_3 <=0){
			sWithDove.set(sArNY[0]);
			dExtraWidth.set(0);
			dDepthHs.set(vz.dotProduct(ptX-pt0));
			bCreateGroundBc = FALSE;
		}	
		else
			// set extrawidth to calculated value
			dExtraWidth.set(dDist1_3);		
			
		if (sWithDove == sArNY[0]){
			// create cuts
			Vector3d vxC, vzC;
			//left
			vxC = ptX - pt0;
			vxC.normalize();
			vzC = vy.crossProduct(vxC);
			bm0.addTool(Cut(pt0,vzC),0);
			
			//right
			vxC = pt2 - ptX;
			vxC.normalize();
			vzC = vy.crossProduct(vxC);
			bm0.addTool(Cut(pt2,vzC),0);	
			bCreateBcs = FALSE;		
		}

		// readjust dove width
		if (dExtraWidth< dXWidth)
			dXWidth.set(dExtraWidth);

	}
	else{
		pt1 = ptOrg - 0.5 * vx * dXWidth;
		pt11 = ptOrg - 0.5 * vx * dExtraWidth;
		pt3 = ptOrg + 0.5 * vx * dXWidth;	//hs
		pt31 = ptOrg + 0.5 * vx * dExtraWidth;
		if (dExtraWidth <= dXWidth || (dExtraWidth + 2*dOffset) >= bm0.dD(vx)){
			pt31 = pt3;
			pt11 = pt1;	
		}				
	}
	
	
	
// Dovetail
	if (sWithDove == sArNY[1]){
		if (nHalfAngle)
			ptOrg = (pt1+pt3)/2;
		ptOrg.vis(1);
		Dove dv(ptOrg + vy * 0.5 * bm0.dD(vy), vx, vy, vz, dXWidth, dYHeight, dZDepth, dAlfa,_kMaleEnd);
		bm0.addTool(dv);
		Dove dv1(ptOrg + vy * 0.5 * bm0.dD(vy), vx, vy, vz, dXWidth + dGap * 2, dYHeight, dZDepth, dAlfa,_kFemaleSide);
		bm1.addTool(dv1);
		
	}		
	
//Mill

	pt0.vis(0);
	pt1.vis(2);
	pt11.vis(66);
	pt2.vis(0);	//hs
	pt31.vis(3);
	pt3.vis(2); 	//hs
	
	Vector3d vxM, vyM, vzM, vxM1, vyM1, vzM1;	//hs
	vxM = pt11-pt0;
	vxM1 = pt31-pt2;						//hs
	double dMillWidth = vxM.length();
	double dMillWidth1 = vxM1.length();			//hs
	vxM.normalize();
	vxM1.normalize();									//hs
	vyM = vy;
	vzM = vyM.crossProduct(vxM);
	vzM1 = vyM.crossProduct(vxM1);				//hs
	
	//Mill sides
	BeamCut bc(pt0, vxM, vyM, vzM, dMillWidth * 2, U(1000), U(1000), 0,0,1);		//hs
	BeamCut bc1(pt2, vxM1, vyM, -vzM1, dMillWidth1 * 2, U(1000), U(1000), 0,0,1); //hs
	if (bCreateBcs ){	
		bm0.addTool(bc);
		bm0.addTool(bc1);
	}
	bc.transformBy(-vzM * U(1000));	//hs
	bc1.transformBy(vzM1 * U(1000));	//hs
	bm1.addTool(bc);						//hs
	bm1.addTool(bc1);						//hs

	
	//Mill Ground
	BeamCut bc2(pt1, vz,vy, vx, bm1.dD(vz),U(1000), Vector3d(pt11-pt31).length() , -1,0,1);
	bc2.cuttingBody().vis(3);
	if (bCreateGroundBc)
		bm1.addTool(bc2);	
	
// top milling
	Point3d ptTop;
	ptTop = pt0 + vy * 0.5 * bm0.dD(vy) ;//- U(14) * vy + U(12) * vx;
	//ptTop.vis(3);
	double dHeightTop1 = dHeightTop;
	if (dAngleTop != 0)
	 dHeightTop1 = dHeightTop1 * tan(dAngleTop)/sin(dAngleTop);
	BeamCut bcTop (ptTop + bm0.vecD(vx) * dOffTop, vy,  bm0.vecD(vx), _X0, dHeightTop,   dWidthTop,U(1000), 0, 1, 0);
	BeamCut bcTop1 (ptTop + bm0.vecD(vx) * dOffTop1, vy,  bm0.vecD(vx), _X0, dHeightTop1,   dWidthTop,U(1000), 0, 1, 0);

	CoordSys csRotate;
	csRotate.setToRotation(-dAngleTop, _X0, ptTop + bm0.vecD(vx) * dOffTop1);
	if (nSide == 1){
		bcTop.transformBy(bm0.vecD(vx) * (bm0.dD(vx) - dWidthTop - 2 * dOffTop));
		bcTop1.transformBy(bm0.vecD(vx) * (bm0.dD(vx) - dWidthTop - 2 * dOffTop1));
		csRotate.setToRotation(dAngleTop, _X0, ptTop + bm0.vecD(vx) * (bm0.dD(vx)  - dOffTop1));
	}
	bcTop1.transformBy(csRotate);
	//bcTop.cuttingBody().vis();	
	//bcTop1.cuttingBody().vis(1);	
	bm1.addTool(bcTop);
	bm1.addTool(bcTop1);
		
// center mill in beam 1 if extrawidth is used
	if (dExtraWidth > dXWidth && (dExtraWidth + 2*dOffset)< bm0.dD(vx)){
		BeamCut bcCenter((pt1 + pt3)/2,vy,vx,vz	, U(1000), dExtraWidth, U(1000), 0,0,-1);
		bm1.addTool(bcCenter);
	}
	
// display
	Display dp(nColor);
	PLine pl(vy);
	pl.addVertex(pt0);
	pl.addVertex(pt11);
	pl.addVertex(pt1);	
	pl.addVertex(pt3);
	pl.addVertex(pt31);	
	pl.addVertex(pt2);

	dp.draw(pl);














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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"E0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`.1&D8*
MHYH$W8OQ1+$N!U[FJ,6[ZL?U^E,G<*!BT`%`!0`4`%`!0`4`%`!0!E5!T!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`#D1I&"J.:!-V+\42Q+@=>Y]:HQ;N.Z_2F3N+0,6@`H`*`"@`H`*`"
M@`H`*`"@#*J#H"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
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
$:0S_V51Z
`
#End
