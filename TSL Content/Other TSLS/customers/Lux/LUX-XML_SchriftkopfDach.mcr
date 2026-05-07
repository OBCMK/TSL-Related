#Version 7
#BeginDescription
Version 1.0   18.05.2006   th@hsbCAD.de
   - fügt Schriftköpfe ein
   - unterstütze Typen: BV+KV, Anstriche, Dachdaten
   - es empfiehlt sich vor dem Plot die Schriftköpfe mit dem Befehl hsb_reclac zu aktualisieren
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
	String sArType[] = {"BV+KV", "Anstrich", "Dach"};
	
	PropString sType(1,sArType,T("Type"));	
	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	PropDouble dRowHeight(0,4.02,T("Row Height"));
	PropDouble dFactor(1,1.5,T("Factor"));
	PropInt nColor (0,171,T("Color"));
	PropInt nColor2 (1,3,T("Color") + " " + T("Table Header"));
	
// bOnInsert
	if(_bOnInsert)
	{
		showDialog();
		int nType = sArType.find(sType);
		
  		Viewport vp = getViewport(T("Select a hsbViewport")); // select viewport
		 _Viewport.append(vp);		
		_Pt0 = getPoint(T("Select insertion point"));
		
		if (nType == 0)
		{
			_PtG.append(_Pt0 + _XW * U(12.35));
			_PtG.append(_Pt0 + _XW * U(36.35));
			_PtG.append(_Pt0 + _XW * U(46.35));
		}
		if (nType == 1)
		{
			_PtG.append(_Pt0 + _XW * U(27.88));
		}
		if (nType == 2)
		{
			_PtG.append(_Pt0 + _XW * U(18.35));
			_PtG.append(_Pt0 + _XW * U(45.28));
			_PtG.append(_Pt0 + _XW * U(63.44));			
		}
		return;
	}
	
// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(171);
	if (nColor2 > 255 || nColor2 < -1) nColor2.set(3);	
	sType.setReadOnly(TRUE);
	int nType = sArType.find(sType);


// get path
	String sCurPath = dwgFullName();
	String sDwgName = dwgName();
	sCurPath = sCurPath.left(sCurPath.length() - sDwgName.length()-5);
	String sParPath;
		
	// only if parent folder possible
	if (sCurPath.length() > 6)
	{
	// find parent
		int n;
		for (int i = 0; i < sCurPath.length(); i++)
		{
			n = sCurPath.find("\\",i);
			if (n == -1)
				break;
			sParPath = sCurPath.left(n);
		}
	}
		
	// Map	
	_Map.readFromXmlFile(sParPath + "\\Stammdat.xml");
	
// paperspace 
	Viewport vp;
	CoordSys csMs2Ps, csPs2Ms;
	
// _Viewport array has some elements	
	if (_Viewport.length()==0)
		return; 
	vp = _Viewport[_Viewport.length()-1]; // take last element of array
	_Viewport[0] = vp; // make sure the connection to the first one is lost
	double dScale = vp.dScale();

	csMs2Ps = vp.coordSys();
	csPs2Ms = csMs2Ps; csPs2Ms.invert(); // take the inverse of ms2ps
	
// Display
	Display dp(nColor);
	dp.dimStyle(sDimStyle);
	
	if (_bOnDebug)
		dp.draw(scriptName(),_Pt0, _XW, _YW, 0,0,_kDeviceX);		
	
	double dTxtW = dp.textLengthForStyle("e", sDimStyle);

// strings
	String sCol1[0], sCol2[0], sCol3[0], sCol4[0];
	double dMyFactor;
	if (nType == 0)
	{
		sCol1.append("M:");
		sCol1.append("Gez:");
		sCol1.append("Datum");					
		sCol1.append("Druck");		

		sCol2.append("1 : " + 1/dScale);
		sCol2.append(_Map.getString("sUser2"));
		sCol2.append("");					
		sCol2.append("");	
		
		dMyFactor = dFactor;
		sCol3.append("BV:");
		sCol3.append("KV:");	

		sCol4.append(_Map.getString("BAUHERR"));
		sCol4.append(_Map.getString("KAUFVER"));
	}
	else if (nType == 1)
	{
		sCol1.append("Sparren");
		sCol1.append("Pfetten");
		sCol1.append("Giebelschalung");					
		sCol1.append("Dachstuhl");		

		sCol2.append(_Map.getString("sColRafter"));
		sCol2.append(_Map.getString("sColPlate"));
		sCol2.append(_Map.getString("sColGable"));
		sCol2.append(_Map.getString("sColOverhang"));		
	}	
	else if (nType == 2)
	{
		sCol1.append("Type");
		sCol1.append("Dachn.");	
		sCol1.append("Pfettenkopf");	
		sCol1.append("Dachstuhl");	
				
		sCol2.append(_Map.getString("Haustyp"));
		sCol2.append(_Map.getDouble("DN"));
		sCol2.append(_Map.getString("sPfettenKopf"));
		sCol2.append(_Map.getString("FP"));
		
		/*dMyFactor = 1;		
		sCol3.append("Traufe");
		sCol3.append("Ortgang");	

		sCol4.append("");
		sCol4.append("");*/
	}
// first block
	Point3d ptRef1 = _Pt0 - 0.5 * _YW * dRowHeight + _XW * dTxtW;
	Point3d ptRef2 = _PtG[0] - 0.5 * _YW * dRowHeight + _XW * dTxtW;	
	for (int i = 0; i < sCol1.length(); i++)
	{
		dp.draw(sCol1[i], ptRef1, _XW,_YW,1,0);	
		ptRef1.transformBy(-_YW * dRowHeight);	
		dp.draw(sCol2[i], ptRef2, _XW,_YW,1,0);		
		ptRef2.transformBy(-_YW * dRowHeight);	
	}
	
// second block
	if (nType != 1)
	{
		dp.textHeight(dp.textHeightForStyle("O", sDimStyle) * dMyFactor);
		Point3d ptRef3 = _PtG[1] - 0.5 * _YW * dMyFactor * dRowHeight + _XW * dTxtW;
		Point3d ptRef4 = _PtG[2] - 0.5 * _YW * dMyFactor * dRowHeight + _XW * dTxtW;	
		for (int i = 0; i < sCol3.length(); i++)
		{
			dp.draw(sCol3[i], ptRef3, _XW,_YW,1,0);	
			ptRef3.transformBy(-_YW * dMyFactor * dRowHeight);	
			dp.draw(sCol4[i], ptRef4, _XW,_YW,1,0);		
			ptRef4.transformBy(-_YW * dMyFactor * dRowHeight);	
		}	
	}
/*
// third column
	dp.textHeight(dp.textHeightForStyle("O", sDimStyle) * dFactor);
	ptRef = _PtG[1] - 0.5 * _YW * dFactor* dRowHeight + _XW * dTxtW;
	dp.draw("BV:", ptRef, _XW,_YW,1,0);	
	ptRef.transformBy(-_YW * dFactor * dRowHeight);
	dp.draw("KV:", ptRef, _XW,_YW,1,0);	
	
// fourth column
	ptRef = _PtG[2] - 0.5 * _YW * dFactor* dRowHeight + _XW * dTxtW;
	dp.draw(_Map.getString("BAUHERR"), ptRef, _XW,_YW,1,0);	
	ptRef.transformBy(-_YW * dFactor * dRowHeight);
	dp.draw(_Map.getString("KAUFVER"), ptRef, _XW,_YW,1,0);		
	
	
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
M"`!W`(X#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"[0`4`%`!0!F5!8H&3@4@%
M*C^\OYT!<-I[<T`)M/H:``@CJ#0`E,`H`*`"@#3JR`H`*`"@`H`*`"@`H`S*
M@L</EY/7L*0#6^[^--"8B]*&-"T`)O;MTIB'###(Z]Q2'<2@`H`*`-.K("@`
MH`*`"@`H`*`"@#.'"[AR?Y5F6-I@!Y7'O0@8@PHYHW#8:3D\TQ#@WM2L.X>X
M.#0(<"&Z\-_.BP7$H&%`&G5D!0`4`%`!0`4`%`!0!FJ<'V/!K,L&7'N#T-,!
M"<?6@+A&OF,<GFFQ#B45L%3^=(!6,:M@IQ]:`$)1>&0_G0`GRN=H7!['-``3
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
<E5`^@H`7:,YP,^M``1D8-````,``#VH`6@#_V6T$
`

#End
