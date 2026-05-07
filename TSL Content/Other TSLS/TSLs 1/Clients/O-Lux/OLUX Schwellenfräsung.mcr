#Version 7
#BeginDescription
Version 1.1   14.07.2005   hs@hsbCAD.de
   -bugFix Wandausrichtung
Version 1.0   13.07.2005   hs@hsbCAD.de
   -fügt an der Unterseite der Schwelle eines Elements an der Position einer Türe zwei Fräsungen ein.
   -Eingabe einer Brüstungshöhe; Werte darüber => kein TSL

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");

	PropDouble dSillHeight (0, U(1), T("Sill Height"));
	PropDouble dWidth (3, U(60), T("Width") + " " + T("Milling"));
	PropDouble dDepth (4, U(40), T("Depth") + " " + T("Milling"));

	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	PropInt nColor (1,171,T("Color"));

// bOnInsert
	if(_bOnInsert){
		_Opening.append(getOpening());
		showDialog();
		if (_Opening.length()<=0)
			return;
	}	

// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(171);

// declare standards
	Opening op0 = _Opening[0];
	OpeningSF op = (OpeningSF)op0;
	Element el = op.element();	
	if (!el.bIsValid()) return;
	
	CoordSys cs;
	Vector3d vx,vy,vz;
	Point3d pt0;

	cs = el.coordSys();
	pt0 = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();

// assigning
	assignToElementGroup(el,true,0,'E');

// collect opening data
	op.sillHeight();
	if(op.sillHeight() > dSillHeight || dWidth == 0 || dDepth == 0){
		eraseInstance();
		return;
	} 
	_Pt0 = op.coordSys().ptOrg();
	PLine plOp = op.plShape(_Pt0);
	Point3d ptOp[] = plOp.vertexPoints(TRUE);
	int nNumPtOp = ptOp.length();
	Point3d ptOpMid;
	ptOpMid.setToAverage(ptOp);
//	for(int i = 0; i < nNumPtOp; i++)
//		ptOp[i].vis(i);
	ptOpMid.vis(2);
	plOp.vis(4);
	setDependencyOnEntity(op);

	CoordSys csOp;
	Vector3d vxOp,vyOp,vzOp;
	csOp = op.coordSys();
	vxOp=csOp.vecX();
	vyOp=csOp.vecY();
	vzOp=csOp.vecZ();
	vxOp.vis(ptOpMid,1);
	vyOp.vis(ptOpMid,3);
	vzOp.vis(ptOpMid,150);

	double dOpH, dOpW;
	dOpH = op.height();
	dOpW = op.width();

// collect beams
	Beam  bm[0], bmH[0],bmBot;
	bm = el.beam();

// find horizontal beams within range of opening
	Body bdMid(ptOpMid, vyOp, vxOp, vzOp, U(100000), dOpW, U(1000), 0,0,0);	

// bot
	bmH = (-vyOp).filterBeamsPerpendicularSort(bm);
	for (int i = 0; i < bmH.length(); i++){
		if (bmH[i].envelopeBody().hasIntersection(bdMid) && 
			bmH[i].ptCen().Z() < ptOpMid.Z()){
			bmBot = bmH[i];
		}
	}//next i

// insertion points
	double dH, dW;
	dH = bmBot.dD(vyOp);
	dW = bmBot.dD(vzOp);
	Plane pn (bmBot.ptCen() - dH/2 * vyOp, vyOp);
	PLine plPr = plOp;
	plPr.projectPointsToPlane(pn, -vyOp);
	Point3d ptPr[] = plPr.vertexPoints(TRUE);
	ptPr = Line (pt0, vxOp).orderPoints(ptPr);
	Point3d pt1, pt2;
	pt1 = ptPr[0];
	pt2 = ptPr[ptPr.length() - 1];
	Plane pnDis (ptOpMid, vxOp);
	PLine plDis1 (bmBot.ptCen(), ptOpMid); 
	plDis1.projectPointsToPlane(pnDis, -vxOp);
	Point3d ptDis1[] = plDis1.vertexPoints(TRUE);
	Point3d pt3, pt4;
	PLine plDis2 (ptDis1[0], ptDis1[1]);
	plDis2.projectPointsToPlane(pn, -vyOp);
	Point3d ptDis2[] = plDis2.vertexPoints(TRUE);
	pt3 = ptDis2[0];
	pt4 = ptDis2[1];
	
//	pt1.setY(bmBot.ptCen().Y());
//	pt2.setY(bmBot.ptCen().Y());
	pt1.transformBy((pt3 - pt4));
	pt2.transformBy(pt3 - pt4);
	pt1.vis();
	pt2.vis();
	bmBot.ptCen().vis();
	
// BeamCut
	BeamCut bc (pt1, vzOp, vxOp, vyOp, U(1000), dWidth, dDepth, 0, 1, 1);
	BeamCut bc1 (pt2, vzOp, vxOp, vyOp, U(1000), dWidth, dDepth, 0, -1, 1);  
	bmBot.addTool(bc, 0);
	bmBot.addTool(bc1, 0);	
	
// Display
	Display dp(nColor);
	PLine pl1 (pt1 + dW/2 * -vzOp, pt1 + dWidth * vxOp + dDepth * vyOp + dW/2 * vz);
	PLine pl2 (pt2 + dW/2 * -vzOp, pt2 + dWidth * -vxOp + dDepth * vyOp + dW/2 * vz);
	dp.draw(pl1);
	dp.draw(pl2);
	
//reportNotice("\nType " + nType + " called");
	/*if (_bOnDebug){
		Display dpDebug(-1);
		Beam bmDebug[0];
		bmDebug = el.beam();
		Sheet shDebug[0];
		shDebug = el.sheet(1);

		dpDebug.color(40);
		for (int i = 0; i < shDebug .length(); i++){
			Body bdDebug = shDebug [i].realBody();
			dpDebug.draw(bdDebug);
		}

		dpDebug.color(32);	
		for (int i = 0; i < bmDebug.length(); i++) {
			Body bdDebug = bmDebug[i].realBody();
			dpDebug.draw(bdDebug);
		}
	}*/

	

	
	
	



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
M"`'P`>`#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P!6&5(K!%E>M`'#I2`*!ENU
M/[H_6KB0R>F(*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@"K>#A34O<:*M(M#J0!0!,O*BH>XA:0!0`4
M`%`!0`4`0RCYNM7'8!HZU0"TABK]X4F!%/\`ZUJN.Q#W(ZH04`%`!0`4`%`%
M\\C%<Y96/6M0%'2D`M`RS9GEQ]*J),BS5$A0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`078_=?C4R&B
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
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`9EY_Q\O^'\A0!!0`4`
M%`!0`4`%`&U0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`9EY_Q\O^'\A0!!0`4`%`!0`4`%`&U0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`9EY_Q\O^'\A0!!
M0`4`%`!0`4`%`&U0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`9EY_Q\O^'\A0!!0`4`%`!0`4`%`&U0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`9EY_Q\O^'\
MA0!!0`4`%`!0`4`%`&U0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`9EY_Q\O^'\A0!!0`4`%`!0`4`%`&U0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`9EY_Q\
MO^'\A0!!0`4`%`!0`4`%`&U0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`9EY_Q\O^'\A0!!0`4`%`!0`4`%`&U0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`9E
6Y_Q\O^'\A0!!0`4`%`!0`4`%``#_V0%`
`

#End
