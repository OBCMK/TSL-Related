#Version 7
#BeginDescription
Version 1.3   09.05.2006    th@hsbCAD.de
   - bugFix Prefix UK/OK
Version 1.2   09.05.2006    th@hsbCAD.de
   - neue Kontexteinträge 'UK' und 'OK' steuern die Ausrichtung
Version 1.1   21.04.2006    th@hsbCAD.de
   - erzeugt zusätzliche Beschriftungsfahne
   - mehrfaches Einfügen je Bauteil unterbunden
   - Darstellung einzeln steuerbar
Version 1.0   21.04.2006    th@hsbCAD.de
    - trägt die Bauteilhöhe in ein Textfeld ein. 
      Eventuelle Inhalte dieses Feldes werden überschrieben
   - Auswahl über kreuzen oder picken von mehreren Bauteilen möglich, es
     werden nur horizontale Bauteile beschriftet


#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	String sArNY [] = { T("No"), T("Yes") };
	
	String sArProp[] = {T("Label"), T("Sublabel"), T("Sublabel 2"), T("Information")};
	PropString sProp(0,sArProp,T("Property"));
	String sArRef[] = {T("UK"), T("OK")};
	PropString sRef(1,sArRef,T("Reference"));	
	int nArRef[] = {-1,1};
	
	
	PropString sTxt1(4,"",T("Extra Text" + " 1"));
	PropString sTxt2(5,"",T("Extra Text" + " 2"));
		
	PropString sDimStyle(2,_DimStyles,T("Dimstyle"));
	PropString sShow(3,sArNY,T("Show"),1);

// bOnInsert
	if(_bOnInsert)
	{	
		showDialogOnce();
		PrEntity ssE(T("Select Beams"), Beam());
  		if (ssE.go()) 
   		_Beam = ssE.beamSet();	
		Beam bm[0];
		bm = _ZW.filterBeamsPerpendicularSort(_Beam);
		
		Display dp(-1);
		double dTxtH = dp.textLengthForStyle("O", sDimStyle);
		
		TslInst tsl;
		Vector3d vecUcsX = _XW;
		Vector3d vecUcsY = _YW;
		Entity lstEnts[0];
		Beam lstBeams[1];
		Point3d lstPoints[2];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
		
		lstPropString.append(sProp);
		lstPropString.append(sRef);
		lstPropString.append(sDimStyle);
		lstPropString.append(sShow);
				
		int nProp = sArProp.find(sProp);
		int nRef = sArRef.find(sRef);	

		for (int i = 0; i < bm.length(); i++)
		{
			
			
			lstBeams[0] = bm[i];	
			lstPoints[0] = bm[i].ptCen();
			lstPoints[1] = bm[i].ptCen() - (bm[i].vecX() + bm[i].vecY()) * 2 * dTxtH;			
			tsl.dbCreate(scriptName(), vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
				lstPropInt, lstPropDouble,lstPropString); 
		
		}

		eraseInstance();
		return;
	}
	
	
// the beam
	if (_Beam.length() < 1)
	{
		eraseInstance();
		return;
	}		
	
	Beam bm = _Beam[0];

// delete multiple links
	Entity ents[0];
	ents = bm.eToolsConnected();	// Werkzeuge vom _Beam[0]
	for (int i = 0; i < ents.length(); i++)
		if ( ents[i].bIsKindOf(TslInst()) ) 
		{ //  TSL
			TslInst tsl = (TslInst) ents[i]; 
			if (tsl.scriptName()==scriptName() && tsl.handle() != _ThisInst.handle()) 
				eraseInstance();
  		}


// add triggers
	String sTrigger[0];
	sTrigger.append(sArRef);
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);

// check trigger
	if (_bOnRecalc && _kExecuteKey==sTrigger[0]) 
		sRef.set(sArRef[0]);	
	if (_bOnRecalc && _kExecuteKey==sTrigger[1]) 
		sRef.set(sArRef[1]);		
	
// some ints
	int nProp = sArProp.find(sProp);
	int nRef = sArRef.find(sRef);		
	int nShow = sArNY.find(sShow);		

		
// the text
	String sHeight;
	sHeight.formatUnit(bm.ptCen().Z() + nArRef[nRef] * 0.5 * bm.dD(_ZW), 2,0);
	sHeight = sRef + " " + sHeight;
	if (nProp == 0)
		bm.setLabel(sHeight);
	else if (nProp == 1)
		bm.setSubLabel(sHeight);
	else if (nProp == 2)
		bm.setSubLabel2(sHeight);
	else if (nProp == 3)
		bm.setInformation(sHeight);	
	
// Vectors
	Vector3d vx = bm.vecX();
	int nAlign = 1;
	if (vx.dotProduct(_Pt0 - _PtG[0])<0)
		nAlign = -1;	
		
		
// realign _Pt0 to beam
	PLine pl(bm.ptCen() - vx * 0.5 * bm.dL(),bm.ptCen() + vx * 0.5 * bm.dL() );
	_Pt0 = pl.closestPointTo(_Pt0);
			
// Display
	int nColor = 1;
	if (nRef)
		nColor = 3;
	Display dp(nColor);
	
	if (nShow)
	{
		double dTxtW = dp.textLengthForStyle("O", sDimStyle);
		dp.dimStyle(sDimStyle);
		dp.draw(PLine(_Pt0, _PtG[0]));
		dp.draw(sHeight, _PtG[0] - nAlign * vx * dTxtW , vx, bm.vecY(), -1 * nAlign, 0, _kDevice);
		dp.draw(sTxt1, _PtG[0] - nAlign * vx * dTxtW , vx, bm.vecY(), -1 * nAlign, -3, _kDevice);
		dp.draw(sTxt2, _PtG[0] - nAlign * vx * dTxtW , vx, bm.vecY(), -1 * nAlign, -6, _kDevice);	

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
M"`"%`6,#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"[0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`QF.[:JY;&>N`/\`/T-`";7/5]OLH_QS_2@`VN.C[O9A
M_AC^M`"JQW;67#8SUR#_`)^@H`?0`4`%`!0`4`%`"$A1D]*`&?._3Y%_7_ZW
MZ_@:`#8W_/5_R'^%`!AUZ'>/0\'_``_#]:`'*P89'ZC%`#J`"@`H`C#.XR@`
M4]"W^'_UQ]*`#8W_`#U?\A_A0`?O%]''MP?\#^E`#P0PR.E`"T`1(&<$^8P^
M8C``]3[4`+L;_GJ_Y#_"@"2@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!DI*Q.PZ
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
C@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`_]D`
`



#End
