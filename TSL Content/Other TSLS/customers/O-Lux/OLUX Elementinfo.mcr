#Version 7
#BeginDescription
Version 1.2   14.08.2006   th@hsbCAD.de
   - Formatierung ohne Rahmen
   - Darstellung Index ausgeschaltet
   - neue Optionen zur Darstellung von Sondertexten für die
     Materialien Fermacell und OSB
     Diese Optionen sind Instanz abhängig und werden nicht
     in der Aggregatzuordnung gespeichert
     Die Darstellung erfolgt nur,w enn mindestens ein Sondertext
     ausgewählt wurde
Version 1.1   03.08.2006   th@hsbCAD.de
    - Pfadänderung: XML-Datei wird aus dem Verzeichnis "hsbCompany" gelesen
    - bugfix bei fehlenden Definitionen
Version 1.0   11.04.2006   th@hsbCAD.de
   - erzeugt eine Liste der gewählten Zonen mit Angabe der Nagelabstände, Geräte
     und Indizes
   - verwendet Aggregatzuordnung aus externer XML-Datei
   - XML-Datei kann über OLUX-WuP-AggregatZuordung erzeugt werden


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");

	PropInt nColor (0,7,T("Color"));
	PropInt nColor2 (1,1,T("Color") + " " + T("Table Header"));
	PropString sSelectedZones(1, "", T("Zones to display") + " "  + T("(Seperate by ';')"));	

	String sArMsgFerm[] = {"","Fugen verkleben"};
	String sArMsgOSB[] = {"","abkleben"};
	PropString sMsgFerm(2,sArMsgFerm,T("Info Fermacell"));
	PropString sMsgOSB(3,sArMsgOSB,T("Info OSB"));
		
	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));

	String sPath = _kPathHsbCompany + "\\OLUX-WuP-AggregatZuordung.xml";
	
	
				
// bOnInsert
	if(_bOnInsert){
		showDialog();
		//get sset	
  		Viewport vp = getViewport(T("Select the viewport from which the element is taken")); // select viewport
		 _Viewport.append(vp);		
		_Pt0 = getPoint(T("Select insertion point"));
	}//end OnInsert
	
// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(7);
	if (nColor2 > 255 || nColor2 < -1) nColor2.set(1);
	
// vecs for textbox
	Vector3d vxT, vyT;
	vxT = _XW;
	vyT = -_YW;
	
// some ints
	// set the flags if display needed in this zone
	int bDoZn[11];
	for (int i = 0; i < 11; i++)
	{
		String sToken = sSelectedZones.token(i, ";")	;
		int nZn = sToken.atoi();
		int nIndex = nZn + 5;
		if (nIndex != 5)
			bDoZn[nIndex] = TRUE;
	}
		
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
	double dTxtH = dp.textHeightForStyle("O", sDimStyle);
	Display dp2(nColor2);
	dp2.dimStyle(sDimStyle);
	double dTxtH2 = dp2.textHeightForStyle("O", sDimStyle);
		
// read map
	_Map.readFromXmlFile(sPath);
	
	String sMatList[0];
	String sAg1List[0];
	String sAg2List[0];	
	double dLimitList[0];	
			
	for (int i=0; i<_Map.length(); i++) {
		String sMyMat = _Map.keyAt(i);
		if (_Map.hasMap(sMyMat))		
		{
			Map mapSub = _Map.getMap(sMyMat);		
			sMatList.append(sMyMat);
			String sAg = mapSub.getString("Ag1");
			// make the first character capital
			sAg.makeLower();
			String sFirst = sAg.left(1);
			sFirst.makeUpper();
			sAg = sFirst + sAg.right(sAg.length() -1);
			sAg1List.append(sAg);

			sAg = mapSub.getString("Ag2");
			// make the first character capital
			sAg.makeLower();
			sFirst = sAg.left(1);
			sFirst.makeUpper();
			sAg = sFirst + sAg.right(sAg.length() -1);
			sAg2List.append(sAg);
			
			dLimitList.append(mapSub.getDouble("Limit"));									
		}	
		sAg1List.append("-");
		sAg2List.append("-");
	}


	
// get element
	Element el = vp.element();
	
// get matfrom element	
	String sMat[0];
	double dThick[0];
	int nZone[0];
	String sMsg[0];
	int nMsgCnt;
	for (int i = 0; i < 12; i++)
	{
		int nZn = i - 5;
		if (el.zone(nZn).dH()> 0 && nZn != 0 && bDoZn[i])
		{
			String sMyMat = el.zone(nZn).material();
			sMat.append(sMyMat);
			dThick.append(el.zone(nZn).dH());	
			nZone.append(nZn);	
			
			sMyMat.makeUpper();
			if (sMyMat.find("FERM",0)>-1)
			{
				sMsg.append(sMsgFerm);
				if (sMsgFerm != "") nMsgCnt++;
			}
			else if(sMyMat.find("OSB",0)>-1)	
			{
				sMsg.append(sMsgOSB);
				if (sMsgOSB != "") nMsgCnt++;
			}						
			else
				sMsg.append("");						
		}
	}	
	
// check if matof element is in definition list
	for (int i = 0; i < sMat.length(); i++)
	{
		String sMyMat = sMat[i];
		sMyMat.makeUpper();
		int nFound = sMatList.find(sMyMat);
		if (nFound < 0)
			reportNotice("\n\n************************\n" + scriptName() + ":\n" + sMat[i] + " :" + T("not found in definition.") + 
				"\n" + T("Please update") + " <hsbCompany>\Wall\OLUX-WuP-AggregatZuordung.xml");
	}
	
// collect naillines	
	int nToolindex[nZone.length()];	
	// initialize with -1
	for (int t = 0; t < nToolindex.length(); t++)
		nToolindex[t] = -1;
	
	double dSpacing[nZone.length()];	


	Group gr[] = el.groups();
	for (int g = 0; g < gr.length(); g++)
	{
		Entity ents[0];
		ents = gr[g].collectEntities(FALSE, ToolEnt(), _kModelSpace);
		for (int e = 0; e < ents.length(); e++)
		{
			
			if (ents[e].typeDxfName() == "HSBEELEMENTNAIL")
			{
				NailLine nl = (NailLine)ents[e];
				int nFindIndex = nZone.find(nl.zoneIndex());
				if (nFindIndex >-1)
				{
					nToolindex[nFindIndex] = nl.toolIndex();
					dSpacing[nFindIndex] = nl.spacing();
				}
			}	
		}
	}
		
	
	//dp.draw(scriptName(), _Pt0, _XW, _YW, 1,0);
	
// declare some varias for table			
	Point3d ptRef = _Pt0;
	double dMaxWidth, dMyWidth;
	double dLineHeight1 = 1.6, dLineHeight2 = 2;	
	Vector3d vCrt = sMat.length() * -vyT * dLineHeight1 * dTxtH - vyT * dLineHeight2 *  dTxtH2;
	String sVal;
	double dColOffset[0];

// get max width of left aligned column zone
	sVal = T("Zone");
	dMyWidth = dp2.textLengthForStyle(sVal, sDimStyle);
	if (dMyWidth > dMaxWidth)	dMaxWidth = dMyWidth ;
	for (int i = 0; i < sMat.length(); i++)
	{
		sVal = nZone[i];	
		dMyWidth = dp.textLengthForStyle(sVal, sDimStyle);
		if (dMyWidth > dMaxWidth)	dMaxWidth = dMyWidth ;		
	}
	dColOffset.append(dMaxWidth);
		
// draw zone
	//header
	sVal = T("Zone");
	dp2.draw(sVal , ptRef + vxT * dMaxWidth , _XW, _YW, -1,-1);
	ptRef.transformBy(vyT * dTxtH2 *dLineHeight2);
	
	//values
	for (int i = 0; i < sMat.length(); i++)
	{
		sVal = nZone[i];	
		dp.draw(sVal, ptRef + vxT * dMaxWidth , _XW, _YW, -1,-1);	
		ptRef.transformBy(vyT * dTxtH *dLineHeight1);		
	}
	ptRef.transformBy(vCrt + vxT * (dMaxWidth + dTxtH));

// get max width of left aligned column MAT
	dMaxWidth = 0;
	sVal = T("Material");
	dMyWidth = dp2.textLengthForStyle(sVal, sDimStyle);
	if (dMyWidth > dMaxWidth)	dMaxWidth = dMyWidth ;
	for (int i = 0; i < sMat.length(); i++)
	{
		sVal = sMat[i];
		dMyWidth = dp.textLengthForStyle(sVal, sDimStyle);
		if (dMyWidth > dMaxWidth)	dMaxWidth = dMyWidth ;	
	}	
	dColOffset.append(dMaxWidth);	
	
// draw mat
	//header
	sVal = T("Material");
	dp2.draw(sVal , ptRef, _XW, _YW, 1,-1);
	ptRef.transformBy(vyT * dTxtH2 *dLineHeight2);

	//values	
	for (int i = 0; i < sMat.length(); i++)
	{
		String sVal;
		sVal = sMat[i];	
		dp.draw(sVal, ptRef, _XW, _YW, 1,-1);	
		ptRef.transformBy(vyT * dTxtH *dLineHeight1);		
	}
	ptRef.transformBy(vCrt + vxT * (dMaxWidth + dTxtH));
ptRef.vis(1);

// get max width of left aligned column THICK
	dMaxWidth = 0;
	sVal = T("Thickness");
	dMyWidth = dp2.textLengthForStyle(sVal, sDimStyle);
	if (dMyWidth > dMaxWidth)	dMaxWidth = dMyWidth ;
	for (int i = 0; i < sMat.length(); i++)
	{
		sVal.formatUnit(dThick[i],2,1);
		dMyWidth = dp.textLengthForStyle(sVal, sDimStyle);
		if (dMyWidth > dMaxWidth)	dMaxWidth = dMyWidth ;	
	}	
	dColOffset.append(dMaxWidth);	
		
// draw thick
	//header
	sVal = T("Thickness");
	dp2.draw(sVal , ptRef + vxT * dMaxWidth, _XW, _YW, -1,-1);
	ptRef.transformBy(vyT * dTxtH2 *dLineHeight2);
	dMyWidth = dp.textLengthForStyle(sVal, sDimStyle);
	if (dMyWidth > dMaxWidth)	dMaxWidth = dMyWidth ;		

	//values		
	for (int i = 0; i < sMat.length(); i++)
	{
		sVal.formatUnit(dThick[i],2,1);
		dp.draw(sVal, ptRef + vxT * dMaxWidth, _XW, _YW, -1,-1);	
		ptRef.transformBy(vyT * dTxtH *dLineHeight1);		
	}
	ptRef.transformBy(vCrt + vxT * (dMaxWidth + dTxtH));



// get max width of center aligned column INDEX
	dMaxWidth = 0;
	sVal = T("Index");
	dMyWidth = dp2.textLengthForStyle(sVal, sDimStyle);
	if (dMyWidth > dMaxWidth)	dMaxWidth = dMyWidth ;
	for (int i = 0; i < sMat.length(); i++)
	{
		sVal = nToolindex[i];
		dMyWidth = dp.textLengthForStyle(sVal, sDimStyle);
		if (dMyWidth > dMaxWidth)	dMaxWidth = dMyWidth ;	
	}	
	dColOffset.append(dMaxWidth);	
	
// draw toolinde
/*
	//header
	sVal = T("Index");
	dp2.draw(sVal , ptRef + 0.5 * vxT * dMaxWidth, _XW, _YW, 0,-1);
	ptRef.transformBy(vyT * dTxtH2 *dLineHeight2);
	dMyWidth = dp.textLengthForStyle(sVal, sDimStyle);
	if (dMyWidth > dMaxWidth)	dMaxWidth = dMyWidth ;		

	//values		
	for (int i = 0; i < sMat.length(); i++)
	{
		String sVal;
		sVal = nToolindex[i];
		if (sVal == "-1") sVal = "-";
		dp.draw(sVal, ptRef + 0.5 * vxT * dMaxWidth, _XW, _YW, 0,-1);	
		double dMyWidth = dp.textLengthForStyle(sVal, sDimStyle);
		if (dMyWidth > dMaxWidth)
			dMaxWidth = dMyWidth ;
		ptRef.transformBy(vyT * dTxtH *dLineHeight1);		
	}
	ptRef.transformBy(vCrt + vxT * (dMaxWidth + dTxtH));
*/

// get max width of center left column Aggregat
	dMaxWidth = 0;
	String sMyAg[0];
	sVal = T("Gerät");
	dMyWidth = dp2.textLengthForStyle(sVal, sDimStyle);
	if (dMyWidth > dMaxWidth)	dMaxWidth = dMyWidth ;
	for (int i = 0; i < sMat.length(); i++)
	{
		sMat[i].makeUpper();
		int nFound = sMatList.find(sMat[i]);
		if (nFound > -1)
		{
			if (dLimitList[nFound]>dThick[i])
				sVal = sAg2List[i];
			else
				sVal = sAg1List[i];	
		}
		else
			sVal = "-";
		sMyAg.append(sVal);
		dMyWidth = dp.textLengthForStyle(sVal, sDimStyle);
		if (dMyWidth > dMaxWidth)	dMaxWidth = dMyWidth ;	
	}	
	dColOffset.append(dMaxWidth);	
	
// draw toolindex

	//header
	sVal = T("Gerät");
	dp2.draw(sVal , ptRef + 0.5 * vxT * dMaxWidth, _XW, _YW, 0,-1);
	ptRef.transformBy(vyT * dTxtH2 *dLineHeight2);
	dMyWidth = dp.textLengthForStyle(sVal, sDimStyle);
	if (dMyWidth > dMaxWidth)	dMaxWidth = dMyWidth ;		

	//values		
	for (int i = 0; i < sMat.length(); i++)
	{
		String sVal;
		sVal = sMyAg[i];
		dp.draw(sVal, ptRef + 0.5 * vxT * dMaxWidth, _XW, _YW, 0,-1);	
		double dMyWidth = dp.textLengthForStyle(sVal, sDimStyle);
		if (dMyWidth > dMaxWidth)
			dMaxWidth = dMyWidth ;
		ptRef.transformBy(vyT * dTxtH *dLineHeight1);		
	}
	ptRef.transformBy(vCrt + vxT * (dMaxWidth + dTxtH));




// get max width of left aligned column SPACING
	dMaxWidth = 0;
	sVal = T("Spacing");
	dMyWidth = dp2.textLengthForStyle(sVal, sDimStyle);
	if (dMyWidth > dMaxWidth)	dMaxWidth = dMyWidth ;
	for (int i = 0; i < sMat.length(); i++)
	{
		sVal.formatUnit(dSpacing[i],2,1);
		dMyWidth = dp.textLengthForStyle(sVal, sDimStyle);
		if (dMyWidth > dMaxWidth)	dMaxWidth = dMyWidth ;	
	}
	dColOffset.append(dMaxWidth);		
	
// draw spacing
	//header
	sVal = T("Spacing");
	dp2.draw(sVal , ptRef + vxT * dMaxWidth, _XW, _YW, -1,-1);
	ptRef.transformBy(vyT * dTxtH2 *dLineHeight2);
	dMyWidth = dp.textLengthForStyle(sVal, sDimStyle);
	if (dMyWidth > dMaxWidth)	dMaxWidth = dMyWidth ;		

	//values	
	for (int i = 0; i < sMat.length(); i++)
	{
		String sVal;
		sVal.formatUnit(dSpacing[i],2,0);
		if (nToolindex[i] == -1) sVal = "-";
		
		dp.draw(sVal, ptRef + vxT * dMaxWidth, _XW, _YW, -1,-1);
		double dMyWidth = dp.textLengthForStyle(sVal, sDimStyle);
		if (dMyWidth > dMaxWidth)
			dMaxWidth = dMyWidth ;
		ptRef.transformBy(vyT * dTxtH *dLineHeight1);		
	}
	ptRef.transformBy(vCrt + vxT * (2 * dMaxWidth + dTxtH));
	ptRef.vis(1);	


// get max width of left aligned column Notes
	dMaxWidth = 0;
	sVal = T("Notes");
	dMyWidth = dp2.textLengthForStyle(sVal, sDimStyle);
	if (dMyWidth > dMaxWidth)	dMaxWidth = dMyWidth ;
	for (int i = 0; i < sMat.length(); i++)
	{
		sVal = nToolindex[i];
		dMyWidth = dp.textLengthForStyle(sVal, sDimStyle);
		if (dMyWidth > dMaxWidth)	dMaxWidth = dMyWidth ;	
	}	
	dColOffset.append(dMaxWidth);	
	

// draw note
	if (nMsgCnt > 0)
	{
		sVal = T("Notes");
		dp2.draw(sVal , ptRef + 0.5 * vxT * dMaxWidth, _XW, _YW, 0,-1);
		ptRef.transformBy(vyT * dTxtH2 *dLineHeight2);
		dMyWidth = dp.textLengthForStyle(sVal, sDimStyle);
		if (dMyWidth > dMaxWidth)	dMaxWidth = dMyWidth ;		
	
		//values		
		for (int i = 0; i < sMsg.length(); i++)
		{
			String sVal;
			sVal = sMsg[i];
			dp.draw(sVal, ptRef + 0.5 * vxT * dMaxWidth, _XW, _YW, 0,-1);	
			double dMyWidth = dp.textLengthForStyle(sVal, sDimStyle);
			if (dMyWidth > dMaxWidth)
				dMaxWidth = dMyWidth ;	
			ptRef.transformBy(vyT * dTxtH *dLineHeight1);		
		}
		ptRef.transformBy(vCrt + vxT * (dMaxWidth + dTxtH));
	}


// draw box
/*
	double dTableWidth  = vxT.dotProduct(ptRef - _Pt0) + dTxtH;
	double dTableHeight;
	
	// horizontal lines
	PLine plHor(_Pt0 - vxT * dTxtH, ptRef);
	plHor.transformBy(0.5 * _YW * dTxtH2);
	dp.draw(plHor);		
	plHor.transformBy(-2 * _YW * dTxtH2);
	dTableHeight = dTableHeight + 2 * dTxtH2;	
	dp.draw(plHor);	
	for (int i = 0 ; i < sMat.length(); i++)
	{
		plHor.transformBy(-1.1 * dLineHeight1  * _YW * dTxtH);
		dTableHeight = dTableHeight + 1.1 * dLineHeight1  * dTxtH;	
		dp.draw(plHor);		
	}
*/

/*	
	// vertical lines
	Point3d ptVer = _Pt0 - vxT * dTxtH + 0.5 * _YW * dTxtH2; 
	PLine plVer(ptVer , ptVer  + vyT * dTableHeight);
	dp.draw(plVer);
	plVer.transformBy(_XW * 0.5 * dTxtH);
	for (int i = 0 ; i < dColOffset.length(); i++)
	{
		plVer.transformBy(_XW * (dColOffset[i] + dTxtH));
		if (i == dColOffset.length()-1) plVer.transformBy(_XW * 0.5 * dTxtH);
		dp.draw(plVer);				
	}	
*/	
	
	
	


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
M"`#S`E$#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"Y0`4`%`!0`4`%`!0`4`!H
M`;0`Z@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!I.:`%
MQQ0`"@!:`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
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
)?_04`0T``/_9
`



#End
