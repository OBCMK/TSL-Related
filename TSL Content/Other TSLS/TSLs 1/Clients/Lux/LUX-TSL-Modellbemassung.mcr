#Version 8
#BeginDescription
Version 1.3  th@hsbCAD.de   23.04.2009
   - optional filtering vector for auto search tsl's (TSL Name) appended
Version 1.2   30.06.2005   th@hsbCAD.de
   - Fehlermeldung bei Neuberechnung unterdrückt
Version 1.1   02.12.2004   th@hsb-systems.de
   - interpretiert jetzt beliebig viele Punkte des gefilterten TSL's
     Die Punkte des gefilterten TSLs müssen im Map des TSL's mit der Syntax 'ptExtraDim<n>'
     gespeichert werden (n ist der fortlaufende Zähler beginnend bei 0)
Version 1.0   02.12.2004   th@hsb-systems.de
   erzeugt eine Bemassung der Einfügepunkte gewählter TSL-Typen eines Elementes




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
U(1,"mm");

// props
	String sArDimObj[] = {"LUX-Balkenbohrung", "LUX-Giebel_FP1_8"};
	PropString sDimObj(0,sArDimObj, T("dimension object"));
	String sArDimDir[] = {T("horizontal"), T("vertical")};
	PropString sDimDir(1,sArDimDir, T("Alignment"));
	int nArDimMode[] = {_kDimDelta,_kDimCumm,_kDimBoth};
	PropInt nDimMode(0,nArDimMode,T("Dimension mode"));

	PropString sDimStyle(2, _DimStyles, T("Dimstyle"));

// bOnInsert
	if(_bOnInsert){
		_Element.append(getElement());
		_Pt0 = getPoint();
		showDialog();
		return;
	}	


// declare standards
	Element el = _Element[0];
	if (!el.bIsValid()) return;

	CoordSys cs;
	Point3d pt0;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	pt0 = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();

// set dim vectors
	Vector3d vxDim, vyDim;
	vxDim = vx;
	vyDim = vy;
	if (sDimDir == sArDimDir[1]){
		vxDim = vy;
		vyDim = -vx;
	}

// find extreme beam opposite to vxDim
	Beam bm[0];
	bm = el.beam();
	bm = vxDim.filterBeamsPerpendicularSort(bm);

// stop if no beams
	if (bm.length() < 1){
		Display dpErr(12);
		dpErr.textHeight(U(5));
		dpErr.draw(scriptName() + " / " + T("Element") + " " + el.number() + " / " + sDimObj,
			_Pt0,_XW, _YW, 0,0,_kDeviceX);
		return;
	}
	//for (int i = 0; i < bm.length(); i++)
	//	bm[i].setColor(32);

// declare dimline
	Point3d ptDim[0];	
	DimLine dl(_Pt0, vxDim, vyDim);
	ptDim.append(bm[0].ptCen() - 0.5 * vxDim * bm[0].dD(vxDim));

// filter side
	int nSide = 1;
	if (vyDim.dotProduct(_Pt0 - ptDim[0]) > 0)
		nSide = -1;


// check attached tsl's
	TslInst tslList[] = el.tslInstAttached();
	for (int i = 0; i < tslList.length(); i++) {
		String sTSLName = tslList[i].scriptName();
		sTSLName.makeUpper();
		String sTSLNameToCheck = sDimObj;
		sTSLNameToCheck.makeUpper();
		if (sTSLName == sTSLNameToCheck)
		{
			if (tslList[i].map().hasVector3d("normal"))
			{
				Vector3d vecNormal;
				vecNormal=tslList[i].map().getVector3d("normal");
				if (!vecNormal.isParallelTo(vyDim))
					continue;	
			}
			
			setDependencyOnEntity(tslList[i]);
			if (vyDim.dotProduct(tslList[i].ptOrg()-ptDim[0]) > 0 && nSide == -1)
				ptDim.append(tslList[i].ptOrg());
			else if (vyDim.dotProduct(tslList[i].ptOrg()-ptDim[0]) < 0 && nSide == 1)
				ptDim.append(tslList[i].ptOrg());
			for (int j=0; j<tslList[i].map().length(); j++)
				if (tslList[i].map().hasPoint3d("ptExtraDim" + j))
					ptDim.append(tslList[i].map().getPoint3d("ptExtraDim" + j));
		}
	}// next i


// remove me if none found
	if (ptDim.length() < 2){
		eraseInstance();
		return;
	}


	for (int i = 0; i < ptDim.length(); i++)
		ptDim[i].vis(i);

// declare dim
	Dim dim(dl,  ptDim, "<>",  "<>",nDimMode); 
	Display dp(92);
	dp.dimStyle(sDimStyle);
	dp.draw(dim);

//assigning
	assignToElementGroup(el,TRUE,0,'D');

// debug display
	if (_bOnDebug){
		for (int k = 0; k < 2; k++){
			Display dpDebug(-1);
			Beam bmDebug[0];
			bmDebug = el.beam();
			Sheet shDebug[0];
			shDebug = el.sheet(-1);

			dpDebug.color(40+k);
			for (int i = 0; i < shDebug .length(); i++) 
				dpDebug.draw(shDebug [i].realBody());
			dpDebug.color(32);
			for (int i = 0; i < bmDebug .length(); i++) 
				dpDebug.draw(bmDebug [i].realBody());
		}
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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"Q6904`%`",H=2IZ&@"FP,
M3E3T]:>XT.J1A0!8@E&`C?@:M/H2T6*HD*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`BK,
MH*`"@`H`9+&)$QW[&@"KRC%&ZBFQICJD8=#D4`6X9=XP?O#]:T3N0U8EIB"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`BK,H*`"@`H`*`(YHA(N0/F'2A,"LC9X/6AH:'4AB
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
L@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*``_]D"
`




#End
