#Version 7
#BeginDescription
Version 1.1   10.02.2006   th@hsbCAD.de
   - Definition für Wände, welche von innen betrachtet werden
Version 1.0   10.02.2006   th@hsbCAD.de
   - erzeugt eine Sägelinie an einer Pfette, welche an der gewählten Dachfläche ausgerichtet wird
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	int nArZn[] = {-5,-4,-3,-2,-1,1,2,3,4,5};
	PropInt nZn (4,nArZn,T("Zone"));	
	PropDouble dDepth(0,U(10),T("Depth"));
	PropDouble dAngle(1,30,T("Angle"));

	PropInt nToolingIndex(2,0,T("Tooling index"));
	
	String arSSide[]= {T("Left"),T("Right")};
	int arNSide[]={_kLeft, _kRight};
	PropString strSide(1,arSSide,T("Side"),0);
	int nSide = arNSide[arSSide.find(strSide,0)];

	String sArTurn[]= {T("Against course"),T("With course")};
	int nArTurn[]={_kTurnAgainstCourse, _kTurnWithCourse};
	PropString sTurn(2,sArTurn,T("Turning direction"));
	int nTurn = nArTurn[sArTurn.find(sTurn,0)];

	String sArShoot[]= {T("No"),T("Yes")};
	int nArShoot[]={_kNo, _kYes};
	PropString sShoot(3,sArShoot,T("Overshoot"));
	int nShoot = nArShoot[sArShoot.find(sShoot,0)];

		
	PropInt nColor (0,9,T("Color"));	
	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	
	
// on insert
	if (_bOnInsert){


		ERoofPlane erp = getERoofPlane();
  		_Entity.append(erp);

	  _Beam.append(getBeam(T("Select plate")));
	
		// declare standards
		CoordSys cs;
		Point3d ptOrg;
		Vector3d vx,vy,vz;

		cs = erp.coordSys();
		ptOrg = cs.ptOrg();
		vx=cs.vecX();
		vy=cs.vecY();
		vz=cs.vecZ();	
	
		// projected vector
		Vector3d vyN = vy.crossProduct(_ZW).crossProduct(_ZW);
		vyN.normalize();

		Element el;
		el = _Beam[0].element();
		if (!el.bIsValid())
		{
			el = getElement();
			if (!el.bIsValid())
			{
				eraseInstance();
				return;	
			}
		}
		_Element.append(el);
		Vector3d vzEl = el.coordSys().vecZ();
		Point3d ptOrgEl = el.coordSys().ptOrg();
		
		dAngle.set(90 - vy.angleTo(_ZW));
		showDialog();
		
		int nDir = 1;
		if (nZn < 0)
			nDir = -1;		
		
		
		//Plane pn(ptOrg - vx * vx.dotProduct(ptOrg - _Beam[0].ptCen()), vx);
		//Plane pn(_Beam[0].ptCen(), _Beam[0].vecD(nDir * vzEl));
		Plane pn(ptOrgEl, _Beam[0].vecD(nDir * vzEl));
		Point3d ptRef = ptOrg - vx * vx.dotProduct(ptOrg - _Beam[0].ptCen());
		Line ln(ptRef, vy);
		
		
		
		double dOffset;
		if (nZn < 0)
			dOffset = el.zone(0).dH();//-0.5 * _Beam[0].dD(vyN) * nDir;
		int nCnt = 0;
	
		while (nCnt < abs(nZn))
		{
			reportNotice("\n" + dOffset);
			nCnt++;
			dOffset = dOffset + el.zone(nDir * nCnt).dH();
			
		}
		//Point3d ptRef = _Beam[0].ptCen() + nDir * vzEl * 0.5 * _Beam[0].dD(vyN) + _ZW * 0.5 * _Beam[0].dD(_ZW);
		//for (int i = 0; i < abs(nZn); i++)
		//	ptRef = ptRef + nDir * vzEl * el.zone(nDir * i).dH();
		//Line ln( ptRef, _Beam[0].vecX());
		if (!_Beam[0].vecX().isPerpendicularTo(vx)) 
		{
			_Pt0 = ln.intersect(pn,dOffset);
			_PtG.append(_Pt0 - 0.5 * _Beam[0].vecX() * _Beam[0].dL());
			_PtG.append(_Pt0 + 0.5 * _Beam[0].vecX() * _Beam[0].dL());
		}
		else
			eraseInstance();
			
		return;

	}// end on insert

// Display
	Display dp(nColor);
	dp.dimStyle(sDimStyle);	
	
// get erp and pl from entity	
	PLine pl;
	ERoofPlane erp;
	for (int i=0; i<_Entity.length(); i++) {
		Entity ent= _Entity[i];
		if (ent.bIsKindOf(ERoofPlane()))
  			erp = (ERoofPlane)ent;	
	}	
	
// stop execution on missing ents
	if (_Entity.length() < 1){
		eraseInstance();
		return;
	}	
	
// declare standards
	CoordSys cs;
	Point3d ptOrg;
	Vector3d vx,vy,vz;

	cs = erp.coordSys();
	ptOrg = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();	
	
// projected vector
	Vector3d vyN = vy.crossProduct(_ZW).crossProduct(_ZW);
	vyN.normalize();
	vyN.vis(_Pt0,3);

// get element and assign
	if (_Element.length() < 1)
	{
		return;
		eraseInstance();
	}
	
	Element el = _Element[0];
	assignToElementGroup(el, TRUE, nZn, 'E');
	Vector3d vzN = el.coordSys().vecZ();
	Vector3d vyEl = el.coordSys().vecY();

// relocate grips	
	_PtG[0] = _PtG[0] - vzN * vzN.dotProduct(_PtG[0] -_Pt0) - vyEl * vyEl.dotProduct(_PtG[0] -_Pt0);
	_PtG[1] = _PtG[1] - vzN * vzN.dotProduct(_PtG[1] -_Pt0) - vyEl * vyEl.dotProduct(_PtG[1] - _Pt0);

// swap side		
	if (nZn>0)
		vzN = -vzN;
	else
	{
		if (nSide == _kLeft)
			nSide = _kRight;
		else
			nSide = _kLeft;
	}
	
// Saw
	ElemSaw elSaw(nZn, _PtG[1], _PtG[0], vzN,dDepth,nToolingIndex,nSide,nTurn,nShoot);
	elSaw.setAngle(dAngle);
	el.addTool(elSaw);
	
	_PtG[0].vis(0);	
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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"&K,BS:/R4/U%)E19:J2PH
M`*`"@"M>+\JOZ<5+*14I#"@`H`*`"@`H`*`"@`H`*`"@`'6@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@#0@;?$OMQ5+8EDE,04`%`!0`4`%`!0
M!F59D.C;9(&]#0,T!R,BH-!:`"@`H`;(N]"OJ*&",VH+"@`H`*`"@`H`*`"@
M`H`*`"@`H`7M0`E`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!8LVPY7
MUIH3+E42%`!0`4`%`!0`4`9E69!0!>MVW1#VXJ6:1V):0PH`*`"@"A<IME/^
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
`

#End
