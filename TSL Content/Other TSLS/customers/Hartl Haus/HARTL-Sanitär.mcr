#Version 7
#BeginDescription
Version 1.0   24.10.2006   th@hsbCAD.de
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
// // ########################################################################
// Script			: HARTL-Sanitär 
// Description	: adds sanitary objects to SF elements
// Author			: th@hsbCAD.de
// Date			: 24.10.2006
// ------------------------------------------------------------------------------------------------------------------------------------
// Changes:
// ---------------
// Date		Change By		Description
// ------------------------------------------------------------------------------------------------------------------------------------
//
//
// #########################################################################


// basics and props
	U(1,"mm");
	String sArNY[] = { T("No"), T("Yes")};
	PropDouble dHeight(0, U(700), T("Height"));
	
	String sPath = _kPathHsbCompany+ "\\hsbSymbolRecords.xml";
	String sArSymbol[0];
	Map mapXML;
	mapXML.readFromXmlFile(sPath);
	for (int i = 0; i < mapXML.length(); i++)
		if (mapXML.hasMap(i))
		// check category
		{
		String sCat;
		Map map = mapXML.getMap(i);
		if (map.hasString("Cat"))
			sCat = map.getString("Cat");
		// append to list if it is not categorized or for this tsl
		if (sCat == "HartlSani" || sCat == scriptName()) // change conditions if you want to use categories
			sArSymbol.append(mapXML.keyAt(i)); 
		} 
	PropString sSymbol(2, sArSymbol, T("Symbol")); 
	
	//PropInt nXX(0, 0, T("Int"));
	//PropDouble dXX(0, 0, T("Double"));
	//PropString sXX(0, "hsbCAD", T("String"));		
	
// on insert
	if (_bOnInsert){
		showDialog();
		
		// selection of element		
		PrEntity ssEl(T("Select Element"), ElementWallSF());
		Element el[0];
  		if (ssEl.go())
    		el = ssEl.elementSet();
		if (el.length() > 0)
			_Element.append(el[0]);
		else
		{
			eraseInstance();
			return;
		}
		
		_Pt0 = getPoint(T("Select insertion point"));
	}// end on insert
	
	
	
// declare standards
	if (_Element.length() < 1)
	{
		eraseInstance();
		return;
	}
	
	Element elTmp = _Element[0];
	ElementWallSF el = (ElementWallSF) elTmp;
	if (!el.bIsValid()) return;

	CoordSys cs;
	Point3d ptOrg;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	ptOrg = cs.ptOrg();	
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();
	
	vx.vis(ptOrg, 1);
	vy.vis(ptOrg, 3);
	vz.vis(ptOrg, 150);

	assignToElementGroup(el, TRUE,0, 'E');
	
// project selected point to frame
	Point3d ptRef = ptOrg;
	int nSide = 1;
	if (vz.dotProduct(_Pt0 - ptOrg) <0)
	{
		ptRef = ptOrg - vz * el.dBeamWidth();
		nSide = -1;	
	}
	_Pt0 = _Pt0 - vz * vz.dotProduct(_Pt0 - ptRef);
	
// collect sheeting thickness on insertion side
	double dOff = 0;
	for (int i = 0; i < 6 ; i++)
		if(el.zone((i+1)*nSide).dH()>0)
			dOff = dOff + el.zone((i+1)*nSide).dH();
	
	ptRef = _Pt0 + vz * nSide * dOff;	
	Point3d ptIns = ptRef + vy * dHeight;
		
// Display
	Display dp(1), dpModel(255);
	dpModel.addHideDirection(vy);
	dp.addViewDirection(vy);
	Block bl(sSymbol);
	dpModel.draw(bl, ptIns, vx, vz*nSide, vy);
	//dp.draw(scriptName(), ptOrg, vx, vz,0,0);		

	
	
// get symbol from map
	int bDrawOk = TRUE;
	PLine plSym[0];
	Point3d ptOrgSym;
	Vector3d vxSym, vySym, vzSym;
	Map map = mapXML.getMap(sSymbol);
	for (int i = 0; i < map.length(); i++)
	if (map.hasPLine("pl"+i))
	plSym.append(map.getPLine("pl"+i));
	if (map.hasVector3d("vx")) vxSym = map.getVector3d("vx"); else bDrawOk = FALSE; 
	if (map.hasVector3d("vy")) vySym = map.getVector3d("vy"); else bDrawOk = FALSE; 
	if (map.hasVector3d("vz")) vzSym = map.getVector3d("vz"); else bDrawOk = FALSE; 
	if (map.hasPoint3d("ptOrg")) ptOrgSym = map.getPoint3d("ptOrg"); else bDrawOk = FALSE; 
	if (map.hasInt("Color"))
		{
		int nMyColor = map.getInt("Color");
		if (nMyColor > -2 && nMyColor < 256)
		{
			dp.color(nMyColor);
			_Map.setInt("Color", nMyColor); 
		}
	}
	ptOrgSym.vis(1); 
	CoordSys csTrans;
	csTrans.setToAlignCoordSys(ptOrgSym, vxSym, vySym, vzSym, ptRef, vx, vz*nSide, vy);
	// make sure the map has correct values
	if (bDrawOk)
	{
		// draw all plines
		for (int i = 0; i < plSym.length(); i++) 
		{
			PLine plDraw = plSym[i];
			plDraw.transformBy(csTrans);
			dp.draw(plDraw);
			_Map.setPLine("pl" + i, plDraw);
		}
	} 

	// try to draw from map, useful if dwg refers to company-folder which does not have xml file
	else if (_Map.hasPLine("pl0"))
	{ 
		if (_Map.getInt("Color") > -2 && _Map.getInt("Color") < 256)
		dp.color(_Map.getInt("Color"));
		// draw all plines
		for (int i = 0; i < _Map.length(); i++) 
		{
			if (_Map.hasPLine("pl" + i))
			{
			PLine plDraw = _Map.getPLine("pl" + i);
			//plDraw.transformBy(csTrans);
			dp.draw(plDraw);
			}
		}// next i 
	}// endif draw from map
	


	
// START construction
	if (_bOnInsert || _bOnElementConstructed)
	{
		Body bdInt(ptRef, vx, vy, vz, U(300), U(10000), U(1000), 0,1,0);
		double dCutOff = U(150) + 0.5 * el.dBeamHeight();
		Beam bm[0], bmV[0];
		bm = el.beam();
	
	//filter beams at installation box
	bmV = vx.filterBeamsPerpendicularSort(bm);
	for(int i = 0; i < bmV.length(); i++)
	{
		double dDist = abs(vx.dotProduct(_Pt0 - bmV[i].ptCen()));//+ 0.5 * bmV[i].dD(vx)
		if (dDist< dCutOff ){
			bmV[i].dbErase();
		}		
	}
	
		// filter bordering beams
		Beam bmBorder[0];
		for(int i = 0; i < bm.length(); i++)
		{
			Body bdBeamInt = bdInt;
			if (!bm[i].vecX().isParallelTo(vy) && bdBeamInt.intersectWith(bm[i].envelopeBody()))
					bmBorder.append(bm[i]);
		}	
	
	 
	
	// create bordering beams
	Beam bmSani, bmL, bmR;
	bmSani.dbCreate(_Pt0 - vx * U(150) + vy * dHeight, vy, vx, vz, U(100), el.dBeamHeight(), el.dBeamWidth(), 1, -1, -nSide);
	bmSani.setColor(4);
	if (bmV.length() > 0)
		bmSani.setMaterial(bmV[0].material());
	if (bmBorder.length() > 1)
	{
		bmSani.stretchDynamicTo(bmBorder[0]);
		bmSani.stretchDynamicTo(bmBorder[bmBorder.length()-1]);
	}		
	bmSani.assignToElementGroup(el, TRUE, 0, 'Z');		
	bmL = bmSani;
		
	bmSani.dbCreate(_Pt0 + vx * U(150) + vy * dHeight, vy, vx, vz, U(100), el.dBeamHeight(), el.dBeamWidth(), 1, 1, -nSide);
	bmSani.setColor(4);
	if (bmV.length() > 0)
		bmSani.setMaterial(bmV[0].material());
	if (bmBorder.length() > 1)
	{
		bmSani.stretchDynamicTo(bmBorder[0]);
		bmSani.stretchDynamicTo(bmBorder[bmBorder.length()-1]);
	}		
	bmSani.assignToElementGroup(el, TRUE, 0, 'Z');		
	bmR = bmSani;
	
	// create horizontal beam
	bmSani.dbCreate(_Pt0 + vy * dHeight, vx, vy, vz, U(100), U(200), el.dBeamWidth(), 0, -1, -nSide);	
	bmSani.setColor(4);
	if (bmV.length() > 0)
		bmSani.setMaterial(bmV[0].material());
	if (bmL.bIsValid())
		bmSani.stretchDynamicTo(bmL);
	if (bmR.bIsValid())	
		bmSani.stretchDynamicTo(bmR);	
	bmSani.assignToElementGroup(el, TRUE, 0, 'Z');		
	
	
	
	// filter sheets
	Sheet sh[0];
	for(int z = 1; z < 6; z++)
	{
		Sheet shX[0];
		
		if (el.zone(z*nSide).dH()>0)
		{
			sh=el.sheet(z*nSide);	
			for(int s = 0; s < sh.length(); s++)
			{
				Body bdSh = sh[s].realBody();
				bdSh.intersectWith(bdInt);
				if (bdSh.volume() > U(100)){
					shX.append(sh[s]);
					sh[s].ptCen().vis(3);	
				}
			}//next s
		}
		
		// split intersecting sheets if more than 1 in range
		Sheet shSan[0];
		if (shX.length()>1)
		{
			for(int s = 0; s < shX.length(); s++)
			{
				double dDist = vx.dotProduct(_Pt0 - shX[s].ptCen());
				Plane pn;
				
				if (dDist>0)
					pn = Plane(_Pt0 - vx * dCutOff , nSide * vx);
				else
					pn = Plane(_Pt0 + vx * dCutOff , -nSide * vx);

				Sheet shSplit[] = shX[s].dbSplit(pn,0);
				shSan.append(shSplit);
			}	
			
			// filter interior split sheet
			Sheet shJoin;
			for(int s = 0; s < shSan.length(); s++)
			{
				if (shSan[s].realBody().hasIntersection(bdInt)){
					if (!shJoin.bIsValid())
						shJoin = shSan[s];
					else
						shJoin.dbJoin(shSan[s]);	
				}
				
			}// next s
			if(shJoin.bIsValid())
				shJoin.setColor(4);
		}
		else
			;
		
		
	}// next z
	}	
// END construction
	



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
M"`$P`94#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P":@`H`*`"@`H`*`"@`H`KV
MO^K/UI,":@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@"%O^/M/I_C0A/8G
MIF84`%`!0`4`%`!0!6M/X_P_K29J6*`"@`H`*`"@`H`*`$'3O^-`"T`%`!0`
M4`%`!0`4`%`!0`ZF`4`%`!0`4`%`!0`4`5[7_5GZTF!-0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0!"W_`!]I]/\`&A">Q/3,PH`*`"@`H`*`"@"M:?Q_
MA_6DS4L4`%`!0`4`%`!0`4`)W-`"T`%`!0`4`%`!0`4`%`!0`ZF`4`%`!0`4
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
2"@`H`*`"@`H`*`"@`H`*`/_9
`

#End
