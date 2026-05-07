#Version 8
#BeginDescription
Version 1.8   27.03.2008    th@hsbCAD.de
   - bugfix Stirnblatt Stütze
Version 1.7   27.03.2008    th@hsbCAD.de
   - Bemerkungen in Abhängigkeit des Typs Baustelle oder Werk
Version 1.6   19.03.2008    th@hsbCAD.de
   - neue Eigenschaften 'Lage', 'Werkzeugform' und Achsverschiebung
   - Positionierung nun auch an Bauteilseite möglich

Version 1.5   29.05.2007    th@hsbCAD.de
   - Beschriftung wird bereits beim Einfügen aktualisiert
Version 1.4   23.05.2007    th@hsbCAD.de
   - Versionskonflikt aufgelöst
   - neuer Kontextbefehl zur Anzeige der Beschriftungsfahne
Version 1.3   07.05.2007    th@hsbCAD.de
   - rechteckige Tragplatte ergänzt
Version 1.2   30.11.2006    th@hsbCAD.de
   - Planausgabe über BF-Einzelzeichnung wird unterstützt
Version 1.1   26.10.2006   th@hsbCAD.de
Version 1.0   26.10.2006   th@hsbCAD.de
   - erzeugt Baufritz Stützenfuß





#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 8
#KeyWords post; shoe; baufritz
#BeginContents
// // ########################################################################
// Script			:  BF-Stützenfuß II
// Description	:  creates baufritz shoe for posts
// Author		: th@hsbCAD.de
// Date			: 26.10.2006
// ------------------------------------------------------------------------------------------------------------------------------------
// Changes:
// ---------------
// Date		Change By		Description
// ------------------------------------------------------------------------------------------------------------------------------------
// 07.05.07	th@hsbCAD.de	squared top metal plate added
//
// #########################################################################

	setExecutionLoops(2);

// basics and props
	U(1,"mm");
	String sArNY[] = { T("No"), T("Yes")};
	String sArType[] = {T("|at End|"), T("at Side")};
	String sHWNotes[]= {"Werk", "Baustelle"};
	PropString sType(2,sArType,T("|Location|"));	
	PropDouble dLength(0, U(200), T("Length"));
	PropDouble dDiam(1, U(100), T("Diameter / Width"));
	PropDouble dGap(2, U(1), T("Offset Diameter / Width"));	
	PropDouble dDepth(3, U(20), T("Depth"));
	PropDouble dAxisOffset(5, 0, T("|Offset from Axis|"));	


	String sArShape[] = {T("round"), T("squared")};
	PropString sShape(1,sArShape,T("Shape"));	
	String sArRelief[] = {T("|not rounded|"),T("|rounded|"),T("|relief|"),T("|rounded with small diameter|"),T("|relief with small diameter|"),T("|rounded|")};
	int nArRelief[] ={_kNotRound, _kRound, _kRelief, _kRoundSmall,_kReliefSmall,_kRounded };
	PropString sRelief(3, sArRelief, T("|Tooling|"));		
	
	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	PropInt nColor (0,3,T("Color"));
	PropDouble prHeightWCS (4, 0, "Height from WCS");
	prHeightWCS.setReadOnly ( TRUE );
		//PropInt nXX(0, 0, T("Int"));
	//PropDouble dXX(0, 0, T("Double"));
	//PropString sXX(0, "hsbCAD", T("String"));	
	
// strings
	String sContext0[] = 	{T("|Show flag in plan view|"),T("Show flag always")};	
// on insert
	if (_bOnInsert){
		showDialogOnce();
		_Beam.append(getBeam());
		_Pt0 = getPoint();
		_Map.setString("mode",sContext0[0]);
		return;
	}//_____________________________________________________________________________________

// ints
	sType.setReadOnly(TRUE);
	int nType = sArType.find(sType,0);
	int nRelief = nArRelief[sArRelief.find(sRelief,0)];
	
// Vectorrs
	Vector3d vx,vy,vz;
	vx = _X0; 
	vy = _Y0;
	vz = _Z0;
	Point3d ptOrg = _Pt0;

	
// at side
	if (nType)
	{
		vx = - _Z0;
		vy = _X0;
		vz = _Y0;	
		ptOrg.transformBy(vx * (.5 * _Beam[0].dD(vx)+dLength-dDepth));
	}	
	vx.vis(ptOrg ,1);
	vy.vis(ptOrg ,3);
	vz.vis(ptOrg ,150);
	ptOrg.transformBy(vz *  dAxisOffset);
			
// change map "view" on opm change
	int nView;
	String sMode = _Map.getString("mode");
	if(sMode == sContext0[0] || sMode == "")
		nView =1;
	else
		nView =0;

// add triggers
	String sTrigger[] = {_Map.getString("mode")};
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);

// trigger0: Toggle positioning mode
	if (_bOnRecalc && _kExecuteKey==sTrigger[0]) 
	{
		setExecutionLoops(2);
		if (sMode == sContext0[0])
		{
			_Map.setString("mode", sContext0[1]);
			nView = 1; 
		}
		else
		{
			_Map.setString("mode", sContext0[0]);
			nView = 0; 
		}
		//reportNotice("\n opm:" + sFree);
	}

// check validity
	if (dDepth > dLength - U(6))
		dDepth.set(dLength - U(6));

// the House
	House hs;
	
// Cut
	if (nType==0)
	{
		Cut ct(ptOrg - vx * (dLength-dDepth), vx);
		_Beam[0].addTool(ct,1);
	}
	
	
// shape
	int nShape = sArShape.find(sShape);

// Drill/mortise
	if (dDepth > 0 && nShape == 0) // drill
	{
		Drill dr(ptOrg, ptOrg - vx * dLength, dDiam/2+dGap);	
		_Beam[0].addTool(dr);
	}
	else if (dDepth > 0 && nShape == 1) // squared
	{	
		hs = House(ptOrg - vx * (dLength - dDepth), vy,vz,-vx,dDiam+dGap,dDiam+dGap, dDepth, 0,0,1);
		hs.setRoundType(nRelief);
		if (nType==0)	
			hs.setEndType(_kFemaleEnd);
		else
			hs.setEndType(_kFemaleSide);					
		_Beam[0].addTool(hs);		
	}
	
	
// Hardware
	Hardware( "Stützenfuss", scriptName(), scriptName(), 0, 0, 1, "Stahl", sHWNotes[nType]);
	Hardware( "Schrauben", "Häko Schrauben", "Häko Schrauben", U("140"), U("10"), 4, "Stahl", sHWNotes[nType]);
	Hardware( "Expressanker", "Upat EXA 12/15", "Upat EXA 12/15", U("113"), U("12"), 2, "Stahl", "Baustelle");

//Display	
	Display dpPlan(nColor),dp(252);
	dpPlan.dimStyle(sDimStyle);
	if (!nView)
		dpPlan.addViewDirection(-vx);
	if(_PtG.length() < 1)
		_PtG.append(ptOrg + _XW * U(150) + _YW * U(100));	

	// text
	String sHeight;	
	sHeight.formatUnit(prHeightWCS,2,0);
	sHeight = "UK " + sHeight;
	dpPlan.draw(sHeight, _PtG[0], _XW, _YW, 0,0); 
	double dOff = 0.6 * dp.textLengthForStyle(sHeight,sDimStyle);
	Vector3d vxTxt = _PtG[0] - ptOrg;
	vxTxt .normalize();
	dpPlan.draw(PLine(ptOrg, (_PtG[0] - vxTxt  * dOff)));	
	
	// body
	Body bd(ptOrg, vy, vz, vx, U(200), U(70), U(6), 0, 0, -1);
	PLine plCirc;
	plCirc.createCircle(ptOrg, -vx, U(35)/2);
	bd.addPart(Body(plCirc, -vx * dLength, 1));

	// top metalplate
	if (nShape == 0) 
		plCirc.createCircle(ptOrg - vx * dLength, -vx, dDiam/2);
	else if (nShape ==1)
		plCirc.createRectangle(LineSeg(ptOrg - vx * dLength - (vy - vz) * dDiam/2,
											 ptOrg - vx * dLength + (vy - vz) * dDiam/2), vy,vz);
	
	bd.addPart(Body(plCirc, -vx * U(6), -1));
	dp.draw(bd);

//Calc distance from _PtW to bottom point of shoe
	prHeightWCS.set ( ptOrg.Z() );
	ptOrg.vis(2);
	
// Shopdrawing
	Point3d ptDimSide[0], ptDimFront[0];
	Map mapShop;
	ptDimSide.append(ptOrg + vz * U(35) + vy * U(100));	
	ptDimSide.append(ptOrg - vz * U(35) - vy * U(100)- vx * U(6));
	ptDimSide.append(ptOrg + vz * dDiam/2 + vy *dDiam/2- vx * (dLength-U(6)));
	ptDimSide.append(ptOrg - vz * dDiam/2 - vy *dDiam/2- vx * (dLength));
	
	ptDimFront.append(ptOrg - vz * U(35)/2 - vy * U(35)/2- vx * U(6));
	ptDimFront.append(ptOrg + vz * U(35)/2 + vy * U(35)/2);	
	ptDimFront.append(ptOrg + vz * dDiam/2 + vy *dDiam/2- vx * (dLength));
	ptDimFront.append(ptOrg - vz * dDiam/2 - vy *dDiam/2- vx * (dLength- U(6)));
						
	for (int i = 0; i < ptDimFront.length(); i++)
		ptDimFront[i].vis(3);
		
	mapShop.setVector3d("vx", vx);
	mapShop.setVector3d("vy", vy);
	mapShop.setVector3d("vz", vz);	
	mapShop.setPoint3d("ptOrg", ptOrg - vx * dLength);	
	mapShop.setString("desc0", String(dLength) + "/" + String(dDiam));			
	mapShop.setPoint3dArray("ptSide", ptDimSide);
	mapShop.setPoint3dArray("ptFront", ptDimFront);
	mapShop.setPoint3dArray("ptTop", ptDimSide);	
	_Map.setMap("TslShop", mapShop);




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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"E0`4`%`%JT^Y)^']:4MBH
M[DM9FH4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`.3[XIK<4MB
MO6Q`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`-N_OI_N"I(9!0`4`%`!0`4`%`!
M0`4`6K3[DGX?UI2V*CN2UF:A0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`Y/OBFMQ2V*];$!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`V[^^G^X*
MDAD%`!0`4`%`!0`4`%`!0!:M/N2?A_6E+8J.Y+69J%`!0`4`%`!0`4`%`!0`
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
-*`"@`H`*`"@`H`#_V0*`
`






#End
