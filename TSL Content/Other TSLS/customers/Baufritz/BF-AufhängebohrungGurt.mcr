#Version 7
#BeginDescription
Version 1.6   08.05.2006   th@hsbCAD.de
   - neue Option 'Instanz löschen' reduziert den Querschnitt um 1mm und löscht das TSL
Version 1.5   20.04.2006   th@hsbCAD.de
   - Aufhängungssymbol durch Linien getauscht
   - automatische Anpassung der Höhe
   - abgeleitet von BF-Aufhängebohrung
Version 1.4   13.04.2006   th@hsbCAD.de
Version 1.3   22.12.2005   th@hsbCAD.de
   - optionale Ausrichtung der Bohrung / Aufhängung erweitert
Version 1.2   10.06.2005   th@hsbCAD.de
   - kompatibel für Multiwände
Version 1.1   24.05.2005   th@hsbCAD.de
   - Bohrung lotrecht zu WKS wird komplett gebohrt
   - Bohrung wird in oberem berührende Stab ausgeführt, bei Verwendung von zusätzlichen
     Bearbeitungen am Stabende, sollte der Wert für hsbIntelliSelect auf einen entsprechend
     eingestellt werden
Version 1.0   24.05.2005   th@hsbCAD.de
   - fügt BF-Aufhängebohrung ein
   - die Seite kann über den Dialog oder über den griff beeinflußt werden






#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 6
#KeyWords 
#BeginContents
//Version 1.4   13.04.2006   th@hsbCAD.de
// resizing iincluded


// basics and props
	U(1,"mm");
	String sArSide[] = {T("Left"),T("Right")};
	int nArSide[] = {-1,1};
	PropString sSide(0,sArSide,T("Side"),0);
	int nSide = nArSide[sArSide.find(sSide,0)];

	PropDouble dDiam(0,U(15),T("Diameter"));
	String sArDrillDir[] = {T("perpendicular to beam"), T("perpendicular to WCS")};
	PropString sDrillDir(1,sArDrillDir,T("Drill Direction"));
	PropDouble dXOff(1,U(10),T("X-Offset"));
	PropDouble dZOff(2,U(0),T("Z-Offset"));
	PropDouble dRange(3, U(5), T("hsbIntelliSelect"));
	PropDouble dOffTop(4,U(350), T("Top offset"));
	PropDouble dOffBottom(5,U(300), T("Bottom offset"));
	
	String sArNY [] = { T("No"), T("Yes") };		
	PropString sShowLength(2, sArNY , T("Show Length"),1);

	int nShowLength = sArNY.find(sShowLength);
	PropString sExcludeAutoSize(5, sArNY, T("Exclude from AutoSize"),0);
	sExcludeAutoSize.setDescription(T("Excludes this instance from the automatic resizing.") + " " + T("This property allows you to shorten the straps below the maximum value"));
	
		
	int nExcludeAutoSize = sArNY.find(sExcludeAutoSize);
	String sarrOrientation [] = { T("Horizontal"), T("Vertical") };		
	PropString sOrientation(3, sarrOrientation , T("Dim Orientation"),0);
	int nOrientation = sarrOrientation.find(sOrientation);
	
	PropString sDelete(6,sArNY,T("Delete Instance"));	
	PropString sDimStyle(4,_DimStyles,T("Dimstyle"), 2);
	PropInt nColor (0,171,T("Color"));	

	setExecutionLoops(2);

// bOnInsert
	if(_bOnInsert){
		_Beam.append(getBeam(T("Select Beam")));

		Vector3d vx;
		vx = _Beam[0].element().coordSys().vecX();
		showDialog();
		_Pt0 = _Beam[0].ptCen() + nSide * vx * (0.5 * _Beam[0].dD(vx) + dXOff);		

		//Changing width of vertical beam
		double dBmW = _Beam[0].dD (vx);
		double dAdd = U(1);
		dBmW = dBmW + dAdd;
		_Beam[0].setD(vx, dBmW);

		return;
	}

// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(171);



	
if (_Map.getInt("resize"))
{
	Element el = _Element[0];
	
	//Searching the highest hook
	double dOffHighestTop = _Map.getDouble("absoluteZ");
	//reportNotice("\n");
	TslInst tsl[] = el.tslInst();
	Point3d ptHighest;//= _PtW + _ZW * dOffHighestTop;
	
	for(int i=0; i< tsl.length();i++)
	{
		Map map = tsl[i].map();
		
		// do only for this tsl, but not if it is in resize mode
		if( tsl[i].scriptName() == scriptName() && !map.getInt("resize"))
		{
			
			if (tsl[i].propString(5) == sArNY[0])
			{
				double dActuallHeight = 0;
				Point3d ptTop = map.getPoint3d("ptRef") + _ZW * tsl[i].propDouble(4);
			
			
				dActuallHeight = ptTop.Z(); ptTop.vis(3);
				if( dActuallHeight > dOffHighestTop)
				{
					dOffHighestTop = dActuallHeight;
					ptHighest=ptTop;
					//dHighestOffx=tsl[i].propDouble(1);							

				}	
			}												
		}
	}
	for(int i=0; i< tsl.length();i++)
	{
		Map map = tsl[i].map();
		map.setInt("locked",TRUE);
		map.setDouble("dOffHighestTop",  dOffHighestTop);// store max value for the instancechanged by prop and topoffset below max

		
		tsl[i].setMap(map);
		// do only for this tsl, but not if it is in resize mode
		if( tsl[i].scriptName() == scriptName() && !map.getInt("resize") && tsl[i].propString(5) == sArNY[0] )
		{	
			
			double dNewHeight = _ZW.dotProduct(ptHighest -  tsl[i].map().getPoint3d("ptRef"));
			tsl[i].setPropDouble(4, dNewHeight);
			map.setInt("locked",false);
			tsl[i].setMap(map);
		}
	}
	eraseInstance();
}// end resize mode

//Standard mode
else
{
// declare standards
	if (_Beam.length() < 0){
		return;
	}	
	
	Element el = _Beam[0].element();
	if (!el.bIsValid()){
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


// erase Instance
	int nDelete = sArNY.find(sDelete);
	if (nDelete)
	{
		double dBmW = _Beam[0].dD (vx);
		if (bLastExecutionLoop())
			_Beam[0].setD(vx, dBmW- U(1));
		eraseInstance();
		return;
	}	
	
	
	if (_kNameLastChangedProp == "_Pt0")
		if (vx.dotProduct(_Pt0 - _Beam[0].ptCen()) >= 0)
			sSide.set(sArSide[1]);
		else
			sSide.set(sArSide[0]);			
	_Pt0 = _Beam[0].ptCen() + nSide * vx * (0.5 * _Beam[0].dD(vx) + dXOff);
	
// find Zmin and Zmax of Zone 0 
	Beam bm[] = el.beam();
	Beam bmTop;
	Point3d ptExtreme[2];
	Point3d ptRefInt = _Pt0;
	ptExtreme[0] = ptOrg + vy * U(20000);
	ptExtreme[1] = ptOrg - vy * U(20000);			
	Body bdY(ptRefInt , vy, vx, vz, U(20000), dDiam,U(1000),0,0,0);
	for (int i = 0; i < bm.length(); i++){
		Body bdInt(bm[i].envelopeBody());
		if (bdInt.intersectWith(bdY) && _Beam[0].hasTConnection(bm[i], dRange,TRUE) ){
			setDependencyOnBeamLength(bm[i]);
			Point3d ptBdExtr[] = bdInt.extremeVertices(vy);
			if (ptBdExtr[1].Z() > ptExtreme[1].Z()){
				ptExtreme[1] = ptBdExtr[1];
				ptExtreme[0] = ptBdExtr[0];	
				bmTop = bm[i];					
			}
		}
		
		
	}

// delete if no top beam
	if (!bmTop.bIsValid()){
		eraseInstance();
		return;
	}
	
	// relocate
	ptExtreme[0] = ptExtreme[0] - vx.dotProduct(ptExtreme[0] -ptRefInt) * vx - vz.dotProduct(ptExtreme[0] -bmTop.ptCen()) * vz;
	ptExtreme[1] = ptExtreme[1] - vx.dotProduct(ptExtreme[1] -ptRefInt) * vx - vz.dotProduct(ptExtreme[1] -bmTop.ptCen()) * vz;
	
// drill points		
	_Pt0 = ptExtreme[1] + vz * dZOff;	Plane pn(bmTop.ptCen(), bmTop.vecD(vy));
	Line lnDr(_Pt0, vy);
	Point3d ptDr = Line (_Pt0, vy).intersect(pn, -0.5 * bmTop.dD(vy));		
	if (sDrillDir == sArDrillDir[1])
		ptDr = _Pt0 - vy * vy.dotProduct(_Pt0 - ptExtreme[0]);
	else
		_Pt0 = ptDr + bmTop.dD(vy) * bmTop.vecD(vy);
	
	//Drill
	Drill dr(_Pt0, ptDr, dDiam/2);
	bmTop.addTool(dr);

	
// ref point
	double dDist=U(10);
	Vector3d vecUp = _Beam0.vecX();
	if(vecUp.Z()<0)
		vecUp = -vecUp;

	Line ln(_Beam[0].ptCen(), vecUp);
	Point3d ptRef = ln.intersect(Plane (bmTop.ptCen(), bmTop.vecD(vecUp)), 0.5 * bmTop.dD(vecUp));
	
	ptRef.transformBy(vx * nSide * (dDist + 0.5 * _Beam[0].dD(vx)));//
	ptRef.vis(1);

// bottom and top points
	Point3d ptUpOffset = ptRef + vecUp * dOffTop;
	Point3d ptDownOffset = ptRef - vecUp * dOffBottom;
	
// draw strap lines
	PLine plHook (vz);
	plHook.addVertex(ptDownOffset);	
	plHook.addVertex(ptUpOffset);
	Display dspl (nColor);
	dspl.dimStyle(sDimStyle);
	dspl.draw (plHook);
	plHook.transformBy(vx * nSide * dDist);
	dspl.draw (plHook);
	
// show optional length
	String sTotalLength;
	sTotalLength.formatUnit(vy.dotProduct(ptUpOffset - ptDownOffset), 2,0);
	if (nShowLength)
		if (nOrientation)
			dspl.draw (sTotalLength + "mm", ptUpOffset + vy * U(10), vy, -vx, 1,1);
		else
			dspl.draw (sTotalLength + "mm", ptUpOffset + vy * U(10), vx, vy, 0,1);		



//Marking
	Mark mrk (ptRef - vecUp * dOffBottom, vx * nSide );
	_Beam0.addTool(mrk);


	// check if this instanceis below max
	if (_kNameLastChangedProp == T("Top offset"))
	{	
		double dOffset;
		if (!nExcludeAutoSize)
			dOffset = _Map.getDouble("dOffHighestTop")-ptRef.Z();
		if (dOffset  > dOffTop)
			dOffTop.set(dOffset);

	}
					
	// callthe resize on insert and if property changes, but lock indefinite looping
	if (!nExcludeAutoSize && 
		(!_Map.getInt("inserted") || 	_kNameLastChangedProp == T("Exclude from AutoSize") ||
		(_kNameLastChangedProp == T("Top offset") && !_Map.getInt("locked"))))
	{

		Map map;
		map.setInt("resize", TRUE);
		map.setDouble("absoluteZ", ptRef.Z() + dOffTop);
		map.setPoint3d("ptRef", ptRef);

		
		TslInst tsl;
		Vector3d vecUcsX = _XW;
		Vector3d vecUcsY = _YW;
		Entity lstEnts[0];
		Beam lstBeams[0];
		Point3d lstPoints[0];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
		
		lstEnts.append(el);	
		tsl.dbCreate(scriptName(), vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
				lstPropInt, lstPropDouble,lstPropString, _kModelSpace, map ); 
		_Map.setInt("inserted", TRUE); 
	}

}// end standard mode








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
M"`&C`74#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"Y0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`$/SN20<`'Z5>B$+Y<G]_\`6BZ`EJ!A0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`0X=R2&P,XQTJ]$(7RY/[_ZT
M70$M0,*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`A&YW+)P/7UJ]
M$M1#L2_WA_G\*5XC)*D`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`(5WLS,N%JW9:,0[$O\`>'^?PI7B,DJ0"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`(0)`Q(4<]15Z"'9E_NC_/XTK1&25(!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`0JLBGA>O:K;
M3$.S+_='^?QI6B,DJ0"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M(?G<D@X`/TJ]$(7RY/[_`.M%T!+4#"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`AP[DD-@9QCI5Z(0OER?W_`-:+H"6H&%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`0C<[EDX'KZU>B6HAV)?[P_P`_
MA2O$9)4@%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0!"N]F9EPM6[+1B'8E_O#_/X4KQ&25(!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`$($@8D*.>HJ]!#LR_W1_G\:5HC)*D`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`(5613PO7M5MIB'9E_NC_`#^-
M*T1DE2`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`$<C$L$7K5):78#
M65UY+''L:I-,0H+1XW'*GO2LGL!+4#"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@"-V9GV+Q5I)*[$'EM_ST-+F788F7C(W'(/Z4]'L
M(EJ!A0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`1R(2P9.M4GT8#2))
M.HP*>B$.969MO1!232U&25(!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`QT);<IYJD^C`;NE'&W/X4[1$`1V(+]!VHNEL!+4#"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`C=F+;%ZU22M=@`C?',AHYEV`3
M+1L-QRIIZ/81+4#"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@"-V9GV+Q5I)*[$'EM_ST-+F788F7C(W'(/Z4]'L(EJ!A0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`,="6W*<&J3Z,!NZ4<%<T[1$`1V(+]!V
MHNEL!+4#"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!
MCH2VY3S5)]&`W=*.-N?PIVB(`CL07Z#M1=+8"6H&%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`PL?-"YX(JK:`-9F:3:IP*:22NQ"_-&1ELJ3WI:,9
M)4@%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`$;LQ?:
ME4DK78#=TA;9GGUIV6XA3NC();*GK1HP):@84`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`$<B,6#+VJDU:S`:H<2`D=>IINUA#G5G;!X4&DFD,DJ0"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@"-U;?N2J35K
M,!NR0$-U:G=;"'`-(06&`.WK2T6PR2I`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`$9B/R)II`+2`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`0L1N]AFG8!:0!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`U^_^Z::_4!U(`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!K?Q_[O^--=/4!U(`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`:_?_=--?J`ZD`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`UOX_]W_&FNGJ`ZD`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`-?O\`[IIK]0'4@"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`&M_'_N_XTUT
M]0'4@"@`H`*`"@`H`*`"@`H`*`"@`H`0$YZ\5"EW&*#D52=Q!3`*`"@`H`*`
M"@!K]_\`=--?J`ZD`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`UOX_P#=_P`::Z>H#J0!0`4`%`!0`4`%`!0`4`%`!0`4`)60
MQ",C!H`7)&,=*I2`7()QWJDTQ!3`*`"@`H`:_?\`W337Z@.I`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`-;^/_=_QIKIZ@.I
M`%`!0`4`%`!0`4`%`!0`4`%`!0`W<._!/8UD,6@`H`*`$'`XIIV`7<.,]ZNZ
M%86F`4`-?O\`[IIK]0'4@"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`&M_'_N_XTUT]0'4@"@`H`*`"@`H`*`"@`H`*`"@`H`9
M69(<@\'\#0-2`-Q\W'XTBM]AU`!0`4``X.>::8`&XR>*I206&OS_`-\G^E6O
M\A#Z0!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`#6_C_W?\::Z>H#J0!0`4`%`!0`4`%`!0`4`%`!0`4`,K,@*`"@8F,=.*0U(
M=NYY&/>@I.XM`!0`4`(1GN::DT`%\'D<57,%AP((R#FJ$%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`UOX_]W_&FNGJ`ZD`4`%`!
M0`4`%`!0`4`%`!0`4`%`#*S("@`H`*`"@!,=<'%!28N[&,@GW`I%)W'4`%`$
M9))Z]>G^?Z^]`QX&!@<4T["%R>.,U2D%A:H04`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`UOX_P#=_P`::Z>H#J0!0`4`%`!0`4`%`!0`
M4`%`!0`4`,K,@*`"@`H`*`"@`H`,<Y[T#38A;`PW.?2BQ:8)@\\9I#8^@04`
M'?/>A.P`"0.<FJ4NX"CFK$%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`#6_C_W?\::Z>H#J0!0`4`%`!0`4`%`!0`4`%`!0`4`,K,@*`"@`H`*
M`"@`H`*`&M_0U4?U0Q5&=WUZ_A4%K8=R/>@8M`@H`*`$P.OI0`H)SUXJE+N`
MH.15)W$%,`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`:W\?^[_C373U`
M=2`*`"@`H`*`"@`H`*`"@`H`*`"@!E9D!0`4`%`!0`4`%`!0`UOZ&JC^J&.7
MJWU_I4%K8=0`F.<T`)G;UY]*`%!S0`M`!0`A&1@T`+DC&.E4I`+D$X[U2:8@
MI@%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`UOX_]W_&FNGJ`ZD`4`%`!0`4`
M%`!0`4`%`!0`4`%`#*S("@`H`*`"@`H`*`"@!K?T-5']4,<O5OK_`$J"UL.H
M`*`&MU7Z_P!*`>P$9ID7L'.>O%`^87-(H6@`H`*`$'`XIIV`7<.,]ZNZ%86F
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`UOX_P#=_P`::Z>H#J0!0`4`%`!0`4`%
M`!0`4`%`!0`4`,K,@*`"@`H`*`"@`H`*`&M_0U4?U0QR]6^O]*@M;#J`"@!K
M=5^O]*`>P4S,*`"@8<@<?K0-2[B[AG!I%+46@`H`*``<'/--,`W<?-Q5*2"P
MO6J$%`!0`4`%`!0`4`%`!0`4`%`#6_C_`-W_`!IKIZ@.I`%`!0`4`%`!0`4`
M%`!0`4`%`!0`RLR`H`*`"@`H`*`"@`H`:W]#51_5#'+U;Z_TJ"UL.H`*`&MU
M7Z_TH![!3,PH`*`"@`H`!QG'>@KF%W8'/%(I.XM`!0`4`'IR:=V``\XQ^-4I
M!84$$9!S5""@`H`*`"@`H`*`"@`H`:W\?^[_`(TUT]0'4@"@`H`*`"@`H`*`
M"@`H`*`"@`H`969`4`%`!0`4`%`!0`4`-;^AJH_JACEZM]?Z5!:V'4`%`#6Z
MK]?Z4`]@IF84`%`!0`4`%`!0`=\Y-`TPW=<TBT[B@@C(YH`6@`H`3Z<4[V`7
M)XXS5<P6%JA!0`4`%`!0`4`%`#6_C_W?\::Z>H#J0!0`4`%`!0`4`%`!0`4`
M%`!0`4`,K,@*`"@`H`*`"@`H`*`&M_0U4?U0QR]6^O\`2H+6PZ@`H`:W5?K_
M`$H![!3,PH`*`"@`H`*`"@`H`*``_7%`T["YYZ<4%7`$'H:0Q:`"@`[Y[T)V
M``2!SS]*I2[@*.:L04`%`!0`4`-;^/\`W?\`&FNGJ`ZD`4`%`!0`4`%`!0`4
M`%`!0`4`%`#*S("@`H`*`"@`H`*`"@!K?T-5']4,<O5OK_2H+6PZ@`H`:W5?
MK_2@'L%,S"@`H`*`"@`H`*`"@`H`*`"@`]?>@:=@R1CC-!28ZD,*`"@!,#KZ
M4`*"<]>*I2[@*#D52=Q!3`*`&M_'_N_XTUT]0'4@"@`H`*`"@`H`*`"@`H`*
M`"@`H`969`4`%`!0`4`%`!0`4`-;^AJH_JACEZM]?Z5!:V'4`%`#6ZK]?Z4`
M]@IF84`%`!0`4`%`!0`4`%`!0`4`%`!0`=\T#N`)'N/UH*YA0<BD,6@`H`0\
MT`+DC&.E4I`+D$X[U2:8AK?Q_P"[_C5+IZ@.I`%`!0`4`%`!0`4`%`!0`4`%
M`!0`RLR`H`*`"@`H`*`"@`H`:W]#51_5#'+U;Z_TJ"UL.H`*`&MU7Z_TH![!
M3,PH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*``C-`[V#G=UX]*!\PH/6D4+0`4
M`%`#2ORD#N*I2L`XNHP&(!-5=!86F(*`"@`H`*`"@`H`*`"@`H`*`&5F0%`!
M0`4`%`!0`4`%`#6_H:J/ZH8Y>K?7^E06MAU`!0`UNJ_7^E`/8*9F%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0,3D=#^?\`G_&@:EW';AG%(I:BT`%`
M#.&!&"":8QPX/]*$["%#<9/%4I!87K5""@`H`*`"@`H`*`"@`H`969`4`%`!
M0`4`%`!0`4`(1G^5-.PQ5ZM]?Z5):V'4`%`#6ZK]?Z4`]@IF84`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`(!C.">?6@KF`L1CH#W]J-M2E9BJ
M=P#?A1<>PZD(*`#TY-.[``><8_&J4@L*"",@YJA!0`4`%`!0`4`%`#*S("@`
MH`*`"@`H`*`"@`H`%ZM]?Z4C1;#J`"@!K=5^O]*`>P4S,*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!K?Q?3_&J73U_R&*%Y;!P<_TJ"T]!
M<XQD$^X%`QU`@H`*`$^G%.]@%R>.,U7,%A:H04`%`!0`4`,K,@*`"@`H`*`"
M@`H`*`"@`7JWU_I2-%L.H`*`&MU7Z_TH![!3,PH`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`&M_%]/\`&J73U_R&.7JWU_I4%K8=0`F!G/0T
M`'(Z\_2@8`Y%`A:`"@`[Y[T)V``2!SS]*I2[@*.:L04`%`#*S("@`H`*`"@`
MH`*`"@`H`%ZM]?Z4C1;#J`"@!K=5^O\`2@'L%,S"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`:W\7T_QJET]?\`(8Y>K?7^E06MAU`!0`4`
M(0#0`A)#8X(H#04$'I0`M`!0`F!U]*`%!.>O%4I=P%!R*I.XAE00%`!0`4`%
M`!0`4`%`!0`+U;Z_TI&BV'4`%`#6ZK]?Z4`]@IF84`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`#6_B^G^-4NGK_D,<O5OK_2H+6PZ@`H`*`"
M@!K??'T/]*!/8",TR4[!DCW%(I2[B[AG&>:!BT`%`!0`VF9A0`4`%`!0`4`%
M`!0`4`"]6^O]*1HMAU`!0`UNJ_7^E`/8*9F%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`UOXOI_C5+IZ_Y#'+U;Z_TJ"UL.H`*`"@`H`:WW
MQ]#_`$H$]@ID!0`4##D=.?K2'S=Q=P[\'WH*%H`;3,PH`*`"@`H`*`"@`H`*
M`!>K?7^E(T6PZ@`H`:W5?K_2@'L%,S"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`:W\7T_QJET]?\ACEZM]?Z5!:V'4`%`!0`4`-;[X^A_I
M0)[!3("@`H`*`"@8F#V8BD/F%IDA0`4`%`!0`4`%`!0`4`"]6^O]*1HMAU`!
M0`UNJ_7^E`/8*9F%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`UOXOI_C5+IZ_Y#'+U;Z_TJ"UL.H`*`"@`H`:WWQ]#_`$H$]@ID!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`"]6^O\`2D:+8=0`4`-;JOU_I0#V"F9A0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`-;^+Z?XU2Z>O\`D,<O
M5OK_`$J"UL.H`*`"@`H`:WWQ]#_2@3V"F0%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`+U;Z_TI&BV'4`%`#6ZK]?Z4`]@IF84`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`#6_B^G^-4NGK_D,<O5OK_2H+6PZ@`H`*`"@!K?
M?'T/]*!/8*9`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%``O5OK_2D:+8=0`4`
M-;JOU_I0#V"F9A0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M-;^+Z?XU2Z>O^0QR]6^O]*@M;#J`"@`H`*`&M]\?0_TH$]@ID!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`"]6^O]*1HMAU`!0`UNJ_7^E`/8*9F%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`UOXOI_C5+IZ_Y#'+U;Z_TJ
M"UL.H`*`"@`H`:WWQ]#_`$H$]@ID!0`4`%`!0`4`)N7^\/SH'9AN7^\/SH"S
M#<O]X?G0%F&Y?[P_.@+,-R_WA^=`68;E_O#\Z`LPW+_>'YT!9AN7^\/SH"S#
M<O\`>'YT!9@K+EOF'7UI%I.PN]?[P_.@=F&]?[P_.@+,1F7*_,.OK0)IV#<O
M]X?G3(LPW+_>'YT!9AN7^\/SH"S#<O\`>'YT!9AN7^\/SH"S#<O]X?G0%F&Y
M?[P_.@+,-R_WA^=`68;E_O#\Z`LPW+_>'YT!9AN7^\/SH"S#<O\`>'YT!9AN
M7^\/SH"S#<O]X?G0%F&Y?[P_.@+,-R_WA^=`68;E_O#\Z`LPW+_>'YT!9AN7
M^\/SH"S#<O\`>'YT!9AN7^\/SH"S&EA\W(Z52:T]?\AV8Y67+?,.OK4%).PN
M]?[P_.@=F&]?[P_.@+,-Z_WA^=`68;U_O#\Z`LQ"R[A\PZ'O0)IV#<O]X?G3
M(LPW+_>'YT!9AN7^\/SH"S#<O]X?G0%F&Y?[P_.@+,-R_P!X?G0%F/I%A0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
<`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%``#_V10`
`


#End
