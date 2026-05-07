#Version 7
#BeginDescription
Version 1.4   20.11.2006   th@hsbCAD.de
   - Layerzuordnung auf 'Wandinfo' (Layer J) geändert
Version 1.3   16.08.2006
   - Excelausgabe implementiert
Version 1.2   02.05.2006
   - neuer Text 5
Version 1.1   02.05.2006
   - automatische Nummerierung aufgehoben
   - neue Eigenschaft 'Positionsnummer' kann bei eingefügten Stempeln manuell
     geändert werden, oder über das TSL 'HuS Öffnungsstempel nummerieren'
     für eine Auswahl nummeriert werden
Version 1.0   12.04.2006
   - erzeugt einen Bauteilstempel einer Öffnung und generiert optional
     einen zugehörigen Ansichtsstempel
   - die Darstellung ist auf Zeichnungen mit der Einheit 'mm' begrenzt
   - Änderungen im Öffnungsstempel werden im Ansichtsstempel automatisch
     aktualisert





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	String sArNY[] = {T("No"), T("Yes")};
	String sArBotTop[] = {T("Bottom"), T("Top")};
	String sArLR[] = {T("Left"), T("Right")};
	
	PropString sNum(8,"xxx",T("PosNum"));		
	PropDouble dBTU(0, 0, T("Bautoleranz") + " " + T("bottom"));		
	PropDouble dBTS(1, 0, T("Bautoleranz") + " " + T("side"));
	PropDouble dBTO(2, 0, T("Bautoleranz") + " " + T("top"));
	PropDouble dRVB(4, 0, T("RVB unten"));	
	PropString sTxt1(1, "", T("Text") + " 1");	
	PropString sTxt2(2, "", T("Text") + " 2");	
	PropString sTxt3(3, "", T("Text") + " 3");			
	PropDouble dFBA(5, 0, T("Fußbodenaufbau"));	
	PropString sSohlbank(4, "", T("Sohlbankschiene"));		
	PropDouble dAusladung(6, 0, T("Ausladung"));
	PropString sTxt4(5, "", T("Text") + " 4");	
	PropString sTxt5(9, "", T("Text") + " 5");	
	PropString sBotTop(6,sArBotTop,T("Alligment"));	
	//PropString sLR(7,sArLR,T("Alligment") + " " + T("horizontal"),1);	
	PropString sCreate(7,sArNY,T("Create view tsl"));		
	
	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	PropInt nColor (0,171,T("Color"));

// bOnInsert
	if(_bOnInsert){
		_Opening.append(getOpening());
		sNum.setReadOnly(TRUE);		
		showDialog();

		if (_Opening.length()<=0)
			return;
		Element el = _Opening[0].element();	
		if (!el.bIsValid()) return;
		_Element.append(el);
		
		CoordSys csOp = _Opening[0].coordSys();
		_Pt0 = csOp.ptOrg() + csOp.vecX() * 0.5 * _Opening[0].width() - el.vecZ() * U(200);
		return;
	}// end bOnInsert

// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(171);
	sNum.setReadOnly(FALSE);

	int nBotTop = sArBotTop.find(sBotTop);
	//int nLR = sArLR.find(sLR);
	int nArLR[] = {-1,1};
	int nCreate = sArNY.find(sCreate);
			
// declare standards
	Opening op0 = _Opening[0];
	OpeningSF op = (OpeningSF)op0;
	Element el = _Element[0];	
	if (!el.bIsValid() || !op.bIsValid()) 
	{	
		reportNotice("\n" + T("Error caused by selection set.") + " " + T("No valid element or opening found."));
		eraseInstance();
		return;
	}

	CoordSys cs;
	Vector3d vx,vy,vz;
	Point3d ptOrg;

	cs = el.coordSys();
	ptOrg = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();	

// assitgning
	assignToElementGroup(el, TRUE, 0, 'J');
	
// query main group
	Group gr[] = el.groups();
	String sLevel;
	if (gr.length()>0)
		sLevel = gr[0].namePart(0);

// collect my brothers to get number
	TslInst tsl[0];
	tsl.append(_ThisInst);
	for (int g = 0; g < gr.length(); g++)
	{
		Entity ents[0];
		ents = gr[g].collectEntities(TRUE, TslInst(), _kModelSpace);
		for (int e = 0; e < ents.length(); e++)
		{	
			if (ents[e].bIsKindOf(TslInst()))
			{
				TslInst tslEnt = (TslInst)ents[e];
				Map map = tslEnt.map();
				if (tslEnt.scriptName() == scriptName() && tsl.find(tslEnt) < 0)//
					tsl.append(tslEnt);	
			}
		}// next e
		
	}// next g
	
// writeposnum to map
	/*int nNum = 0;
	for (int i = 1; i < tsl.length(); i++)
	{
		Map mapTsl;
		mapTsl = tsl[i].map();
		int nTslNum;
		if (mapTsl.hasInt("num"))
			nTslNum = mapTsl.getInt("num");
		if (nTslNum > nNum)
			nNum= nTslNum;
	}	
	nNum++;
	if (!_Map.hasInt("num"))
		_Map.setInt("num", nNum);
	*/
	

// writedata to list
	String sData[0], sMyTxt1,sMyTxt2 ;
	// Txt5
	if (sTxt5 != "")
		sData.append(sTxt5);	
	// Txt4
	if (sTxt4 != "")
		sData.append(sTxt4);		
	// Ausladung
	sMyTxt1.formatUnit(dAusladung, 2, 0);	
	sData.append(T("Ausladung") + ": " + sMyTxt1 + " mm");		
	if (sSohlbank != "")
	{
	// Länge Sohlbankschiene
		sMyTxt1.formatUnit(op.width() - 2 * dBTS, 2, 0);	
		sData.append(T("Länge") + ": " + sMyTxt1 + " mm");		
	// Sohlbankschiene
		sData.append(T("Sohlbankschiene") + ": " + sSohlbank);	
	}	
	// STUK
	sMyTxt1.formatUnit(op.headHeight(), 2, 0);	
	sData.append(T("STUK") + ": " + sMyTxt1 + " mm");		
	// RFB
	sMyTxt1.formatUnit(op.sillHeight(), 2, 0);	
	sData.append(T("RFB") + ": " + sMyTxt1 + " mm");		
	// FFB
	sMyTxt1.formatUnit(op.sillHeight() - dFBA, 2, 0);	
	sData.append(T("FFB") + ": " + sMyTxt1 + " mm");	
	// Txt3
	if (sTxt3 != "")
		sData.append(sTxt3);	
	// Txt2
	if (sTxt2 != "")
		sData.append(sTxt2);		
	// Txt1
	if (sTxt1 != "")
		sData.append(sTxt1);
	// RVB
	if (dRVB > 0)
	{
		sMyTxt1.formatUnit(dRVB, 2, 0);	
		sData.append(T("RVB unten") + ": " + sMyTxt1 + " mm");
	}
	// STAM
	sMyTxt1.formatUnit(op.width() - dBTS*2, 2, 0);
	sMyTxt2.formatUnit(op.height() - dBTO - dBTU, 2, 0);
	sData.append(T("Stam") + ": " + sMyTxt1 + " x " + sMyTxt2 + " mm");		
	// POSNUM
	sData.append(sNum);
	//sData.append(sLevel + " " + nNum);

	
// Display
	Display dp(nColor);
	dp.dimStyle(sDimStyle);
	dp.addViewDirection(_ZW);
	double dTxtH = dp.textHeightForStyle("O", sDimStyle);
	//dp.draw(scriptName(),_Pt0, _XW, _YW, 0,0,_kDeviceX);
	
// get max width and writemap
	Map map;
	double dMaxWidth;
	for (int i = 0; i < sData.length(); i++)
	{
		map.setString("data" + i, sData[i]);
		double dMyWidth = dp.textLengthForStyle(sData[i], sDimStyle);
		if (dMaxWidth < dMyWidth)
			dMaxWidth = dMyWidth;
	}	

// create stamp
	double dOff = 0;
	Point3d ptRef = _Pt0;
	int nAlign = 1;
	if (nBotTop){
		ptRef = _Pt0 - vz * sData.length() * dTxtH * 1.5 ;
		nAlign = -1;	
	}
	ptRef.transformBy(-nAlign * vx * 0.5 * dMaxWidth);
	
	
	for (int i = 0; i < sData.length(); i++)
	{
		dp.draw(sData[i],ptRef , vx, vy, nAlign ,dOff,_kDevice);//nArLR[nLR]
		dOff += 3;
	}
	
	// update view
	if (_Map.hasEntity("viewtsl"))
	{
		Entity ent = _Map.getEntity("viewtsl");
		if (ent.bIsValid())
		{
			TslInst tslView = (TslInst)ent;
			tslView.setMap(map);
		}
	}
	
	// createview tsl
	if (nCreate)
	{
		TslInst tslView;
		Vector3d vecUcsX = _XW;
		Vector3d vecUcsY = _YW;
		Entity lstEnts[0];
		Beam lstBeams[0];
		Point3d lstPoints[0];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
		
		lstPropString.append(sDimStyle);
		lstPropInt.append(nColor);
		lstEnts.append(op);
		lstPoints.append(_Pt0);
		tslView.dbCreate("HuS Ansichtsstempel", vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
				lstPropInt, lstPropDouble,lstPropString, _kModelSpace, map ); 
		_Map.setEntity("viewtsl", tslView);
		
	}
	
	// turn creation off
	sCreate.set(sArNY[0]);

	String sCompKey = sNum + String(sTxt1) +  String(sTxt2) +  String(sTxt3)+  String(sTxt4)+  String(sTxt5)+ 
	   String(dBTU) + String(dBTS) + String(dBTO) + 
		String(dRVB) + String(dFBA) + String(dAusladung) + sSohlbank;
	setCompareKey(sCompKey );
	dxaout("Opening Number", sNum);
	dxaout("Text 1", sTxt1);
	dxaout("Text 2", sTxt2);
	dxaout("Text 3", sTxt3);
	dxaout("Text 4", sTxt4);
	dxaout("Text 5", sTxt5);	
	dxaout("40Bautoleranz unten", dBTU);	
	dxaout("40Bautoleranz Seite", dBTS);	
	dxaout("40Bautoleranz oben", dBTO);	
	dxaout("40RVB unten", dRVB);
	dxaout("40Bautoleranz oben", dFBA);		
	dxaout("40Fußbodenaufbau", dFBA);	
	dxaout("Sohlbankschiene", sSohlbank);
	dxaout("40Ausladung", dAusladung);	
	
	dxaout("40Opening Width", op.width());	
	dxaout("40Opening Height", op.height());	
	dxaout("40Opening Sill Height", op.sillHeight());				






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
M"`#K`4`#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"Y0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`"_='TH9,=D%!04`%`!0`
M4`'\0^E!/7[_`-`H*"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`%^Z/I0R8[(*"@H`*`"@`H`/XA]*"
M>OW_`*!04%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`+]T?2ADQV04%!0`4`%`!0`?Q#Z4$]?O_`$"@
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
6B'TH)Z_?^@4%!0`4`%`!0`4`%`#_V0H`
`




#End
