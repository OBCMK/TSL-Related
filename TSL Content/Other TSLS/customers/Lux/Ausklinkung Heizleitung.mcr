#Version 7
#BeginDescription
Version 1.3    25.06.2004    th@hsb-systems.de
   Bemassung zeigen ja/nein
Version 1.2    25.06.2004    th@hsb-systems.de
   Option links /  beide / rechts
Version 1.1    25.06.2004    th@hsb-systems.de
   Bemassungstext rechts
Version 1.0    24.06.2004    th@hsb-systems.de
   erzeugt Ausklinkung(en) der Heizleitung im Element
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
U(1,"mm");

PropDouble dWidth (0, U(260), T("Width"));
PropDouble dDepth (1, U(400), T("Depth"));
PropDouble dHeight (2, U(30), T("Height"));

String arSNY[]={T("No"),T("Yes")};
String arSType[]={T("Left"),T("Both"), T("Right")};
String arSide[]={T("Icon"),T("Opposite Icon")};
PropString sType(0,arSType,T("Type"));
PropString sBem(1,arSNY,T("Dimension"),1);
PropString sSide(2,arSide,T("Side"),1);
PropString sTxt(3,"Ausklinkung 3/26cm" ,T("Description"));

if(_bOnInsert) {
   _Element.append(getElement("\n" + T("Select element")));
   Element el = _Element[0];
	// preset element width
	dDepth.set(el.dPosZOutlineFront() - el.dPosZOutlineBack());
	showDialog();  

	Vector3d vx = el.coordSys().vecX();
	Vector3d vy = el.coordSys().vecY();	
	Vector3d vz = el.coordSys().vecZ();
	_Pt0 = el.coordSys().ptOrg();

	// search lowest beam
	Beam bmAll[] = el.beam();
	for (int i = 0; i < bmAll.length();i++)
		if (bmAll[i].name("beamcode").token(0)=="U")
			_Beam.append(bmAll[i]);

	//select one if none found
	if (_Beam.length() <= 0)
		_Beam.append(getBeam("\n" + T("Select reference beam")));
	
	//erase if still none found
	if (_Beam.length() <= 0) {
		eraseEntity();
		return;	
	}

	//append grips left and right	
   	_PtG.append(_Beam[0].ptCen() - vx * (0.5 * (_Beam[0].solidLength() - dWidth)));
	_PtG.append(_Beam[0].ptCen() + vx * (0.5 * (_Beam[0].solidLength() - dWidth)));

	_PtG.append(_PtG[1] + vx * (dWidth + U(300)) - vy * U(600));
	return;
}




// declare standards
	Element el[0]; 
	for (int i=0; i<_Element.length(); i++)   el.append(_Element[i]);
	CoordSys cs[0];
	for (int i=0; i<el.length(); i++)   cs.append(el[i].coordSys());

	Point3d p0[0];
	Vector3d vx[0],vy[0],vz[0];
	for (int i=0; i<cs.length(); i++)  {
		p0.append(cs[i].ptOrg());
		vx.append(cs[i].vecX());
		vy.append(cs[i].vecY());
		vz.append(cs[i].vecZ());
	}

	int nFlipSide = 1;
	if ( sSide == arSide[1]) nFlipSide = -1;

// set fixed pt0
	_Pt0 = p0[0];

// set reactor
	if (_Beam.length() > 0) setDependencyOnBeamLength(_Beam[0]);
	

//declare display
	Display dp(160);
	dp.dimStyle("INSTA");
	dp.addViewDirection(vz[0]);
	Display dp2(160);
	dp2.addViewDirection(vy[0]);


// relocate grips to outer surface at outline
	Line lnX(el[0].zone(nFlipSide * 5).ptOrg()  + vz[0] * nFlipSide * el[0].zone(nFlipSide * 5).dH(), vx[0]);
	_PtG[0] = lnX.closestPointTo(_PtG[0]);
	_PtG[1] = lnX.closestPointTo(_PtG[1]);

// collect sheets
	Sheet sh[0];
	sh = el[0].sheet();

//declare Dimension
	Point3d pLeft, pRight;
	pLeft = _Beam[0].ptCen() - 0.5 * vx[0] * _Beam[0].solidLength();
	pRight = _Beam[0].ptCen() + 0.5 * vx[0] * _Beam[0].solidLength();
	DimLine dlElement(_PtG[2],vx[0],vy[0]);
	Dim dim1(dlElement,pLeft, pRight );


// points for milling
	for (int i = 0; i < 2; i++) {
		if ( (i == 0 && (sType == arSType[0] || sType == arSType[1])) ||
			  (i == 1 && (sType == arSType[1] || sType == arSType[2]))){ 
			Point3d pBc[0];
			pBc.append(_PtG[i] - vx[0] * 0.5 * dWidth );
			pBc.append(_PtG[i] - vx[0] * 0.5 * dWidth + vy[0] * dHeight);
			pBc.append(_PtG[i] + vx[0] * 0.5 * dWidth + vy[0] * dHeight);	
			pBc.append(_PtG[i] + vx[0] * 0.5 * dWidth );
			for (int j = 0; j < 4; j++) pBc[j].vis(j);

		// polyline element view
			PLine plBc(vz[0]);
			for (int j = 0; j < 4; j++) plBc.addVertex(pBc[j]);
			plBc.addVertex(pBc[1]);
			plBc.addVertex(pBc[2]);
			plBc.close();
			dp.draw(plBc);

		// polyline plan view
			PLine plPlan(vy[0]);
			plPlan.addVertex(pBc[0]);
			plPlan.addVertex(pBc[0] - vz[0] * nFlipSide * dDepth);
			plPlan.addVertex(pBc[3] - vz[0] * nFlipSide * dDepth);
			plPlan.addVertex(pBc[3]);
			plPlan.addVertex(pBc[0]);
			plPlan.addVertex(pBc[3] - vz[0] * nFlipSide * dDepth);
			plPlan.addVertex(pBc[3]);
			plPlan.addVertex(pBc[0] - vz[0] * nFlipSide * dDepth);
			plPlan.close();
			dp2.draw(plPlan);

		//beam tooling
			_PtG[i].vis(i);
			BeamCut bc0 (_PtG[i], vx[0], vz[0] * nFlipSide, vy[0], dWidth, dDepth, dHeight, 0, -1, 1);
			if (_Beam.length() > 0)  _Beam[0].addTool(bc0);
			for (int j = 0; j<sh.length(); j++) sh[j].addTool(bc0);
			
		//polyline for elemtooling
			PLine plMill(vz[0]);
			plMill.addVertex(pBc[0]);
			plMill.addVertex(pBc[1]);
			plMill.addVertex(pBc[2]);
			plMill.addVertex(pBc[3]);

		//elemtooling
			for (int j = -5; j <= 5; j++) {
				double dZoneDepth = 0;
				double dDistToZone = abs(vz[0].dotProduct(_PtG[i] - el[0].zone(j).ptOrg()));
				// do tooling for sheeting zones if toolintersects and zone exists
				if (j !=0) dZoneDepth  = _Element[0].zone(j).dH();
				if (dZoneDepth > 0 && dDepth >= dDistToZone) {
					ElemMill elemMill(j, plMill, dZoneDepth , 1, _kRight, _kTurnAgainstCourse, _kOverShoot);
					elemMill.setVacuum(_kYes);
					_Element[0].addTool(elemMill);
				}
			}

		// add points to dim and display
			if (sBem == arSNY[1]){
				dim1.append(pBc[0]);
				dim1.append(pBc[2]);

			}		

		}
	}

dp.color(92);
if (sBem == arSNY[1]){
	dp.draw(dim1);
	dp.draw(sTxt, _PtG[2], vx[0], vy[0],1,0);

}
assignToElementGroup (_Element[0],TRUE, 0, 'E');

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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"2@`H`*`"@`H`=%C<_KQ6-
M3<:%E[5,2XD=4,*`"@`H`*`"@`H`*`"@`H`AC_X^/^!?UJGL0R[6(%6;_6M6
MD=A#*8!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`$]:B"@`H`*`"@!8OOO^%8U-QH=+VJ8EQ(ZH84`%`!0`4`%`!0`4`%`!0!!
M'_Q\=<?-5/8AEZL0*LW^M:M(["&4P"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`)ZU$%`!0`4`%`#HOO/^%8U-QH67M4Q+B1U0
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
MN1/;@_=./8TK#(&C9.HH`NTQ!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M+0)I,*8:H2D%PH&%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0&X4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0``
"_]D4
`

#End
