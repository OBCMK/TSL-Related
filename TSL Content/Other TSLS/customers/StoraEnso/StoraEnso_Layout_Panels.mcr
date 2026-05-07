#Version 7
#BeginDescription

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
//basics and props
	Unit(1,"mm"); // script uses mm
	String sArNY[] = { T("No"), T("Yes")};


	PropString sDisplayElem(4,sArNY,T("Display") + " " + T("Element"),1);
	PropString sDisplayOpen(5,sArNY,T("Display") + " " + T("Opening"),1);
	PropString sDisplayLift(6,sArNY,T("Display") + " " + T("Lifting"),1);
	PropString sDisplayElec(7,sArNY,T("Display") + " " + T("Electra"),1);
				
	
	String sArDisplayMode[] = {T("Parallel"),T("Perpendicular"),T("None")};
	//PropString sDisplayModeDelta(2,sArDisplayMode,T("Display mode") + " " + T("Delta"));
	//PropString sDisplayModeChain(3,sArDisplayMode,T("Display mode") + " " + T("Chain"));	
	String sDisplayModeDelta = sArDisplayMode[0];
	String sDisplayModeChain= sArDisplayMode[2];

	int nArDimType[] = {_kLeft, _kRight, _kLeftAndRight, _kCenter};
	String sArDimType[] = {T("Left"), T("Right"), T("Left & Right"), T("Center"), T("All")};
	//PropString sDimType(1,sArDimType,T("collect dimpoints"));	
	String sDimType = sArDimType[2] ;	
		
	PropString sDimStyle(0, _DimStyles, T("Dimstyle"));
	//PropString sDescAlias(4,"",T("Description Alias"));
	PropInt nColor (0,171,T("Color"));
		
	if (_bOnInsert) {
		_Pt0 = getPoint(T("insertion point")); // select point
		Viewport vp = getViewport(T("Select a viewport")); // select viewport
  		_Viewport.append(vp);
		showDialog();
  		return;
	}	
	
// set the diameter of the 3 circles, shown during dragging
	setMarbleDiameter(U(4));

// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(171);	
	
// do something for the last appended viewport only
	if (_Viewport.length()==0) return; // _Viewport array has some elements
	Viewport vp = _Viewport[_Viewport.length()-1]; // take last element of array
	_Viewport[0] = vp; // make sure the connection to the first one is lost

// check if the viewport has hsb data
	if (!vp.element().bIsValid()) return;

	CoordSys ms2ps = vp.coordSys();
	CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps
	Element el = vp.element();	
	//setDependencyOnEntity(el);
	
	CoordSys cs;
	Point3d ptOrg;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	ptOrg = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();

	
// _pt0 in modelspace
	Point3d pt0ms = _Pt0;
	pt0ms.transformBy(ps2ms);		
	
//ints
	int nDisplayElem = sArNY.find(sDisplayElem);
	int nDisplayOpen = sArNY.find(sDisplayOpen);
	int nDisplayLift = sArNY.find(sDisplayLift);
	int nDisplayElec = sArNY.find(sDisplayElec);			
	
// dim appearance
	int nDimType = sArDimType.find(sDimType);	
	int nDispDelta = _kDimNone, nDispChain = _kDimNone;
	if (sDisplayModeDelta == sArDisplayMode[0])	
		nDispDelta = _kDimPar;
	else if (sDisplayModeDelta == sArDisplayMode[1])	
		nDispDelta = _kDimPerp;
	if (sDisplayModeChain == sArDisplayMode[0])	
		nDispChain = _kDimPar;
	else if (sDisplayModeChain == sArDisplayMode[1])	
		nDispChain = _kDimPerp;	

// declare dimpoints
	Point3d ptDimX[0], ptDimY[0];	
	Point3d ptDimXOp[0], ptDimYOp[0];	
	Point3d ptDimXElec[0], ptDimYElec[0];	
	Point3d ptDimXLift[0], ptDimYLift[0];			
	DimLine dlXMs(pt0ms , vx, vy);
	DimLine dlYMs(pt0ms , vy, -vx);

	DimLine dlX(_Pt0 , _XW, _YW);
	DimLine dlY(_Pt0 , _YW, -_XW);
		
// collect from element
	ptDimX.append(dlXMs.collectDimPoints(el.plEnvelope(), _kLeftAndRight));
	ptDimY.append(dlYMs.collectDimPoints(el.plEnvelope(), _kLeftAndRight));	

// collect from tsl
	Opening op[] = el.opening();
	for (int o = 0; o < op.length(); o++)
	{
		Point3d ptOp[] = op[o].plShape().vertexPoints(TRUE);
		ptDimXOp.append(ptOp);
		ptDimYOp.append(ptOp);		
		/*
		TslInst tsl[0];	
		tsl = op[o].tslInstAttached();
		for (int t = 0; t < tsl.length(); t++)
		{
			if (tsl[t].scriptName() == "MB-Opening")
			{
				Map mapTsl = tsl[t].map().getMap("MB-Opening");
				ptDimXOp.append(mapTsl.getPoint3dArray("ptDimX"));
				ptDimYOp.append(mapTsl.getPoint3dArray("ptDimY"));	
			}	
			else if (tsl[t].scriptName() == "MB-Lifting")
			{
				Map mapTsl = tsl[t].map().getMap("MB-Lifting");
				ptDimXLift.append(mapTsl.getPoint3dArray("ptDimX"));
				ptDimYLift.append(mapTsl.getPoint3dArray("ptDimY"));	
			}
			else if (tsl[t].scriptName() == "MB-Electra")
			{
				Map mapTsl = tsl[t].map().getMap("MB-Electra");
				ptDimXElec.append(mapTsl.getPoint3dArray("ptDimX"));
				ptDimYElec.append(mapTsl.getPoint3dArray("ptDimY"));		
			}
		}	*/		
	}

	TslInst tsl[0];	
	tsl = el.tslInstAttached();
	for (int t = 0; t < tsl.length(); t++)
	{
		if (tsl[t].scriptName() == "MB-Lifting")
		{
			Map mapTsl = tsl[t].map().getMap("MB-Lifting");
			ptDimXLift.append(mapTsl.getPoint3dArray("ptDimX"));
			ptDimYLift.append(mapTsl.getPoint3dArray("ptDimY"));	
		}
		else if (tsl[t].scriptName() == "MB-Electra")
		{
			Map mapTsl = tsl[t].map().getMap("MB-Electra");
			ptDimXElec.append(mapTsl.getPoint3dArray("ptDimX"));
			ptDimYElec.append(mapTsl.getPoint3dArray("ptDimY"));		
		}
	}			
	


// transform to PS
	for (int p = 0; p < ptDimX.length(); p++)
		ptDimX[p].transformBy(ms2ps);
	for (int p = 0; p < ptDimY.length(); p++)
		ptDimY[p].transformBy(ms2ps);	
			
	for (int p = 0; p < ptDimXOp.length(); p++)
		ptDimXOp[p].transformBy(ms2ps);
	for (int p = 0; p < ptDimYOp.length(); p++)
		ptDimYOp[p].transformBy(ms2ps);	
			
	for (int p = 0; p < ptDimXLift.length(); p++)
		ptDimXLift[p].transformBy(ms2ps);
	for (int p = 0; p < ptDimYLift.length(); p++)
		ptDimYLift[p].transformBy(ms2ps);	
			
	for (int p = 0; p < ptDimXElec.length(); p++)
		ptDimXElec[p].transformBy(ms2ps);
	for (int p = 0; p < ptDimYElec.length(); p++)
		ptDimYElec[p].transformBy(ms2ps);		

					
// Display
	Display dp(nColor);
	dp.dimStyle(sDimStyle, 1/vp.dScale());
	dp.textHeight(dp.textHeightForStyle("O", sDimStyle) * vp.dScale());
	if (_bOnDebug)
		dp.draw(scriptName(), _Pt0, vx, vz, 0, 0,_kDevice);	
	
	//offset vectors
	Vector3d vxOff, vyOff;
	vxOff = _XW * 3 * dp.textHeightForStyle("O", sDimStyle);
	vyOff = _YW * 3 * dp.textHeightForStyle("O", sDimStyle);	
	
	
	// draw elem dim	
	if (ptDimX.length() > 1 && nDisplayElem)	
	{
		Dim dimX(dlX,  ptDimX, "<>",  "<>",nDispDelta, nDispChain); 
		dp.draw(dimX);
		dlX.transformBy(vyOff );		
	}
	if (ptDimY.length() > 1 && nDisplayElem)	
	{	
		Dim dimY(dlY,  ptDimY, "<>",  "<>",nDispDelta, nDispChain);	
		dp.draw(dimY);
		dlY.transformBy(vxOff );				
	}
	
	// draw opening dim
	if (ptDimXOp.length() > 1 && nDisplayOpen)	
	{
		ptDimXOp.append(ptDimX);
		ptDimXOp = Line(_Pt0, _XW).orderPoints(ptDimXOp);
		Dim dimXOp(dlX,  ptDimXOp, "<>",  "<>",nDispDelta, nDispChain);
		dp.draw(dimXOp);
		dlX.transformBy(vyOff );	
	}
	if (ptDimYOp.length() > 1 && nDisplayOpen)	
	{		
		ptDimYOp.append(ptDimY);
		ptDimYOp = Line(_Pt0, _YW).orderPoints(ptDimYOp);		
		Dim dimYOp(dlY,  ptDimYOp, "<>",  "<>",nDispDelta, nDispChain);
		dp.draw(dimYOp);
		dlY.transformBy(vxOff );					
	}		

	// draw electra dim
	if (ptDimXElec.length() > 1 && nDisplayElec)	
	{
		ptDimXElec.append(ptDimX);
		ptDimXElec = Line(_Pt0, _XW).orderPoints(ptDimXElec);		
		Dim dimXElec(dlX,  ptDimXElec, "<>",  "<>",nDispDelta, nDispChain);
		dp.draw(dimXElec);
		dlX.transformBy(vyOff );	
	}
	if (ptDimYElec.length() > 1 && nDisplayElec)	
	{
		ptDimYElec.append(ptDimX);
		ptDimYElec = Line(_Pt0, _YW).orderPoints(ptDimYElec);		
		Dim dimYElec(dlY,  ptDimYElec, "<>",  "<>",nDispDelta, nDispChain);
		dp.draw(dimYElec);
		dlY.transformBy(vxOff );	
	}
		
	// draw lifting dim
	if (ptDimXLift.length() > 1 && nDisplayLift)	
	{
		ptDimXLift.append(ptDimX);
		ptDimXLift = Line(_Pt0, _XW).orderPoints(ptDimXLift);
		Dim dimXLift(dlX,  ptDimXLift, "<>",  "<>",nDispDelta, nDispChain);
		dp.draw(dimXLift);
		dlX.transformBy(vyOff );	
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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"[0`4`%`!0`4`1Q_?D_P![
M^@H`DH`CB`P6P,[F&?Q-`$E`$4(`5B`,ECD^O)H`EH`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`CC^_)_O?T%`$E`$<7W#_O-_,T`24`1Q?</^\W\S0!)0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0!'']^3_>_H*`)*`(XON'_>;^9H`DH`CB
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
H`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`#_V0H`
`

#End
