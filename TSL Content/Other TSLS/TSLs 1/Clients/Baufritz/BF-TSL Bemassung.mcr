#Version 7
#BeginDescription
Version 1.2   02.12.2004   th@hsb-systems.de
   - Master/Slave Relation eingeführt
   - Veröffentlichung der Eigenschaft 'Bemassungsstil'
Version 1.1   02.12.2004   th@hsb-systems.de
   - erzeugt eine Bemassung frei wählbarer Punkte





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
U(1,"mm");

// props
	String sArDimDir[] = {T("horizontal"), T("vertical"), T("aligned")};
	PropString sDimDir(0,sArDimDir, T("Alignment"));
	int nArDimMode[] = {_kDimDelta,_kDimCumm,_kDimBoth};
	PropInt nDimMode(0,nArDimMode,T("Dimension mode"));

	PropString sDimStyle(1, _DimStyles, T("Dimstyle"));

// bOnInsert
	if(_bOnInsert){
		_Element.append(getElement());
		_PtG.append(getPoint(T("Select insertion point")));
		while (1) {
	   		PrPoint ssP2("\nSelect point to add"); 
		   if (ssP2.go()==_kOk) // do the actual query
      			_PtG.append(ssP2.value()); // retrieve the selected point
		   else // no proper selection
		      break; // out of infinite while
	  	}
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

// remove me if none found
	if (_PtG.length() < 3){
		eraseInstance();
		return;
	}
	

// get grips from map
	for (int i = 0; i < _Map.length(); i++){
		if (_Map.hasPoint3d("pt" + i)){
			if (_PtG.length() > i)
				_PtG[i] = _Map.getPoint3d("pt" + i)	;
			else
				_PtG.append(_Map.getPoint3d("pt" + i));
		}
	}
	// Dimstyle
	if (_kNameLastChangedProp == T("Dimstyle"))		_Map.setString("sDimStyle", sDimStyle);
	if (_Map.hasString("sDimStyle"))						sDimStyle.set(_Map.getString("sDimStyle"));
	
	

// set dim vectors
	Vector3d vxDim, vyDim;
	vxDim = vx;
	vyDim = vy;
	if (sDimDir == sArDimDir[1]){
		vxDim = vy;
		vyDim = -vx;
	}
	else if (sDimDir == sArDimDir[2]){
		vxDim = _PtG[1] - _PtG[0];
		vxDim.normalize();
		vyDim = vz.crossProduct(vxDim);
	}

// declare dimline
	Point3d ptDim[0];	
	DimLine dl(_PtG[0], vxDim, vyDim);

// 
	//_PtG[0].vis(0);
	for (int i = 1; i < _PtG.length(); i++){
		ptDim.append(_PtG[i]);
	}



	for (int i = 0; i < ptDim.length(); i++)
		;//ptDim[i].vis(i);
// orderpoints
	ptDim = Line(_PtG[0],vy).orderPoints(ptDim);






// declare dim
	Dim dim(dl,  ptDim, "<>",  "<>",nDimMode);
	Display dp(-1);
	dp.dimStyle(sDimStyle);
	dp.draw(dim);

//assigning
	assignToElementGroup(el,TRUE,0,'D');

	for (int i = 0; i < _PtG.length(); i++){
		_PtG[i].vis(i);
	}
	
/* debug display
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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"S6104`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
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
L6BV$Q],04`%`!0`4`1)]Q?I610'[X^A_I0`/]QOI0!+6I(4`%`!0`4``_]GG
`


#End
