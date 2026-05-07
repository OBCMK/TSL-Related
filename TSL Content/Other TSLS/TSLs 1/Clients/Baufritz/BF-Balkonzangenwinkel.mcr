#Version 7
#BeginDescription
Version 1.2   10.10.2007   th@hsbCAD.de
   - Referenzpunkt gewechselt


Version 1.1   12.04.2005   th@hsbCAD.de
   - zeichnet einen Balkonzangenwinkel wahlweise in der Seitenansicht
     oder Planansicht
Version 1.0   12.04.2005   th@hsbCAD.de
   - zeichnet einen Balkonzangenwinkel in der Planansicht
   - Datenausgabe an Excel
   - die Lage kann über die Griffe ausgerichtet werden und
     bei Bedarf  über die Eigenschaften gespiegelt werden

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
// basics and props
	U(1,"mm");
	String sArType[] = {T("30er"), T("40er")};
	PropString sType(0, sArType, T("Type"));
	String sArView[] = {T("Side"), T("Planview")};
	PropString sView(3, sArView, T("View"));
	String sArNY[] = {T("No"), T("Yes")};
	PropString sMirr(1, sArNY, T("Mirroring"));

	PropString sDimStyle(2,_DimStyles,T("Dimstyle"));
	PropInt nColor (1,171,T("Color"));

// bOnInsert
	if(_bOnInsert){
		showDialog();
		_Pt0 = getPoint();
		_PtG.append(getPoint());
		_PtG[0] = _PtG[0] - _ZU * _ZU.dotProduct(_Pt0 - _PtG[0]);
		return;
	}

// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(171);
	_PtG[0] = _PtG[0] - _ZU * _ZU.dotProduct(_Pt0 - _PtG[0]);
	Vector3d vx, vy;
	vx = _PtG[0] - _Pt0;
	vx.normalize();
	vy = _ZU.crossProduct(vx);

// initialize delta values and vecs for pl0
	double dDist0[] = {U(70), U(226),U(255), U(10), U(8),U(10), U(82), U(10), U(335), U(300), U(10), U(74),U(70)};
	//double dDist0[] = {U(83), U(10),U(8), U(10), U(255),U(226), U(70), U(10), U(70), U(74), U(10), U(300),U(335)};
	Vector3d vD0[] = {vx,vy,vx, vy,vx, -vy,vx, -vy, -vx, -vy, -vx, vy, -vx};
	double dDist1[] = {U(415), U(100),U(335), U(100), U(10),U(100), U(10), U(80), U(100)};
//	double dDist1[] = {U(415), U(100),U(70), U(100), U(10),U(100), U(70), U(405), U(100)};
	Vector3d vD1[] = {vx,vy,-vx, -vy,-vx, vy,vx, -vx, -vy};

	double dDist[0];
	dDist = dDist0;
	Vector3d vD[0];
	vD = vD0;
	if (sView == sArView[0]){
		dDist = dDist1;
		vD = vD1;
	}

// declare plines
	PLine pl0(_ZW), pl1(_ZW);
	_Pt0.vis(1);
	//pl0
	pl0.addVertex(_Pt0);
	Point3d ptLast = _Pt0;
	for (int i = 0; i < dDist.length(); i++){
		ptLast = ptLast + vD[i] * dDist[i];
		//ptLast.vis(i);
		pl0.addVertex(ptLast);
	}
	pl0.close();
pl0.vis(3);
	Point3d ptTxt;
	//pl1
	if (sView == sArView[1]){
		Point3d pt1 = _Pt0 + vx * U(80) + vy * U(173);
		pt1.vis(7);
		vy.vis(_Pt0,3);
		pl1.addVertex(pt1);
		pl1.addVertex(pt1 + vx * U(43) + vy * U(43));
		pl1.addVertex(pt1 + vx * U(60) + vy * U(43));
		pl1.addVertex(pt1 - vy * U(17));
		pl1.close();
pl1.vis(2);
		ptTxt = _Pt0 + vx * U(150) - vy * U(150);
	}
	else{
		pl1.addVertex(_Pt0 - vx * U(100) + vy * U(50));
		pl1.addVertex(_Pt0 + vx * U(515) + vy * U(50));

	 	ptTxt = _Pt0 + vx * U(207.5) + vy * U(50);
	}

//mirror if desired
	if (sMirr == sArNY[1]){
		CoordSys csMirr;
		csMirr.setToMirroring(Line(_Pt0, vy));
		pl0.transformBy(csMirr);
		pl1.transformBy(csMirr);
		ptTxt.transformBy(csMirr);
	}

//Display
	PlaneProfile pp0(pl0);
	PlaneProfile pp1(pl1);	
	Display dpModel(nColor);
	dpModel.dimStyle(sDimStyle);
	if (sView == sArView[1]){
		dpModel.draw(pp0,_kDrawFilled);
		dpModel.draw(pp1,_kDrawFilled);
	}
	else{
		dpModel.draw(pl0);
		dpModel.color(2);
		dpModel.lineType("SINUS-LT31");
		dpModel.draw(pl1);
	}

	dpModel.draw(sType, ptTxt, vx, vy, 0,0,_kDeviceX);

//output and comparing
	setCompareKey(scriptName() + sType);
	model(scriptName() );
	dxaout("HSBDESC2",sType);//Bezeichnung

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
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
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
*%`!0`4`%``#_V10`
`


#End
