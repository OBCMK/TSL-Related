#Version 7
#BeginDescription
Version 1.3   04.12.2006   th@hsbCAD.de
   - die Höhe über Dach kann nun zur Firsthöhe oder zur
     Durchdringungsfläche berechnet werden
Version 1.3   11.05.2006   th@hsbCAD.de
   - Kaminkopf variabel
Version 1.2   11.05.2006   th@hsbCAD.de
   - Beschriftung im Schnitt ergänzt
Version 1.1   16.02.2006   th@hsbCAD.de
   - Veröffentlichung der Kamindaten
Version 1.0   16.02.2006   th@hsbCAD.de
   - erzeugt einen Kamin aus der Kontur und Lage einer Polylinie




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
// basics and props
	U(1,"mm");
	String sArRefChimneyTo[] = {T("Ridge"), T("intersection of chimney")};
	PropString sRefChimneyTo(2,sArRefChimneyTo,T("Reference height to"));
	PropDouble dHeightOverRoof(0, U(1000), T("Height over Roof"));
	PropDouble dHeadOffset(1, U(15), T("Offset Chimney Head"));
	
	String sArNY[] = {T("No"), T("Yes")};
	PropString sChimneyHead(1,sArNY,T("Head of Chimney"));
	int nChimneyHead = sArNY.find(sChimneyHead);


	PropInt nColor (0,9,T("Color"));	
	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	

// on insert
	if (_bOnInsert){
		showDialog();

		ERoofPlane erp = getERoofPlane();
  		_Entity.append(erp);

		EntPLine pl = getEntPLine();
	  _Entity.append(pl);
		//return;

	}// end on insert

// trap
	if (!_Entity[0].bIsValid() || !_Entity[0].bIsValid())
	{
		eraseInstance();
		return;
	}
	
	
// get erp and pl from entity	
	PLine pl, plErp;
	ERoofPlane erp;
	for (int i=0; i<_Entity.length(); i++) {
		Entity ent= _Entity[i];
		if (ent.bIsKindOf(EntPLine())){
  			EntPLine epl = (EntPLine)ent;
  			pl = epl.getPLine();
		}
		else if (ent.bIsKindOf(ERoofPlane()))
  			erp = (ERoofPlane)ent;	
	}
	plErp = erp.plEnvelope();

// declare standards
	CoordSys cs;
	Point3d ptOrg;
	Vector3d vx,vy,vz;

	cs = erp.coordSys();
	ptOrg = cs.ptOrg();
	_Pt0 = ptOrg;
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();

// set dependecy
	setDependencyOnEntity(_Entity[1]);
	
// baseheight
	Point3d ptBase[0];
	ptBase= pl.vertexPoints(TRUE);
	ptBase= Line(ptOrg, _ZW).orderPoints(ptBase);
	if (ptBase.length() < 1)
		return;

// ints
	int nRefChimneyTo = sArRefChimneyTo.find(sRefChimneyTo);
	
// set _Pt0
	_Pt0.setToAverage(ptBase);
	Point3d ptDir = pl.closestPointTo(_Pt0);
	ptDir.vis(3);
	Vector3d vxChim = ptDir - _Pt0;
	vxChim.normalize();
	vxChim.vis(_Pt0,1);	
	Vector3d vyChim = _ZW.crossProduct(vxChim);
	vyChim.normalize();
	vyChim.vis(_Pt0,3);	

// calc chim xy dimensions
	Point3d ptDimChim[0];
	Line lnChim(_Pt0, vxChim);
	ptDimChim = pl.intersectPoints(lnChim);	
	double dWidth = Vector3d(ptDimChim[0] - ptDimChim[ptDimChim.length()-1]).length();	
	lnChim = Line(_Pt0, vyChim);
	ptDimChim = pl.intersectPoints(lnChim);	
	double dDepth = Vector3d(ptDimChim[0] - ptDimChim[ptDimChim.length()-1]).length();	
	
	
// projected pline
	PLine plRoof = pl;
	plRoof.projectPointsToPlane(Plane (ptOrg, vz), _ZW); 
	plRoof.vis(nColor);
	
// get highest point at roof intersection
	Point3d ptX[0], ptLayoutCen;
	ptX = plRoof.vertexPoints(TRUE);
	ptLayoutCen.setToAverage(ptX);
	ptLayoutCen.vis(6);
	ptX= Line(_Pt0, -_ZW).orderPoints(ptX);
	if (nRefChimneyTo == 0)	
	{
		Point3d ptIntPline[] = plErp.intersectPoints(ptLayoutCen, vy);
		ptX[0]= ptIntPline[ptIntPline.length()-1];
	}
	if (ptX.length() < 1)
		return;

// create Body
	double dTotalHeight = _ZW.dotProduct(ptX[0] - ptBase[0]) + dHeightOverRoof;
	Body bd(pl, _ZW * dTotalHeight, 1);	

// calc head height
	double dHeadHeight;
	dHeadHeight = dTotalHeight - _ZW.dotProduct(ptX[ptX.length()-1] - ptBase[0]) + U(100);
	dHeadHeight = dHeadHeight/10;
	dHeadHeight  = (int)dHeadHeight;
	dHeadHeight  *=10;
	
	PlaneProfile ppHead(pl);
	ppHead.shrink(-dHeadOffset);
	PLine plHead[] = ppHead.allRings();
	Body bdHead(plHead[0], _ZW * dHeadHeight, 1);	
	bdHead.transformBy(_ZW * (dTotalHeight-dHeadHeight));
	
	if(nChimneyHead)
		bd.addPart(bdHead);
	
// Display
	Display dp(nColor);
	dp.dimStyle(sDimStyle);
	dp.draw(bd);	

// store chimney data in map
	_Map.setDouble("width", dWidth);
	_Map.setDouble("depth", dDepth);
	_Map.setDouble("widthHead", dWidth + 2 * dHeadOffset);
	_Map.setDouble("depthHead", dDepth + 2 * dHeadOffset);
	_Map.setVector3d("vx", vxChim);
	_Map.setVector3d("vy", vyChim);	
	_Map.setDouble("totalHeight", dTotalHeight);
	_Map.setDouble("headHeight", dHeadHeight);
	_Map.setInt("hasHead", nChimneyHead);
	_Map.setPoint3d("ptLayoutCen", ptLayoutCen);			
	
// display on section
	if (_Map.hasPoint3d("Pt0Sect") && !vz.isParallelTo(_ZW))
	{
		Point3d ptRef = _Map.getPoint3d("Pt0Sect");
		Vector3d vxRef = _Map.getVector3d("vxSect");
		Vector3d vyRef = _Map.getVector3d("vySect");
		Vector3d vzRef = _Map.getVector3d("vzSect");		
		if (_PtG.length() < 1){
			_PtG.append(ptRef);
			_PtG.append(ptRef + _YW * (dTotalHeight-dHeadHeight));
		}
		
		CoordSys csTrans;
		csTrans.setToAlignCoordSys(_Pt0, vxRef , vzRef , vyRef , ptRef, _XW,_YW,_ZW);
		Display  dpSect(nColor);
		dpSect.dimStyle(sDimStyle);
		//dpSect.draw(scriptName(), _PtG[1], _XW, _YW,  1, 1.2, _kDevice);
		
		
		// format values
		String sChimDim[6];
		sChimDim[0].formatUnit(dWidth/10, 2, 0);
		sChimDim[1].formatUnit(dDepth/10 , 2, 0);
		sChimDim[2].formatUnit(dTotalHeight/10 , 2, 0);						
		sChimDim[3].formatUnit((dWidth + 2 * dHeadOffset)/10, 2, 0);
		sChimDim[4].formatUnit((dDepth + 2 * dHeadOffset)/10 , 2, 0);
		sChimDim[5].formatUnit(dHeadHeight /10, 2, 0);		
		
		dpSect.draw(sChimDim[0] + "x" + sChimDim[1],_PtG[0] + _YW * dpSect.textLengthForStyle(sChimDim[0] + "x" + sChimDim[1], sDimStyle), _YW, -_XW, 0,1.5);						
		dpSect.draw(sChimDim[2], _PtG[0] + _YW * dpSect.textLengthForStyle(sChimDim[0] + "x" + sChimDim[1], sDimStyle), _YW, -_XW, 0,-1.5);

		if (nChimneyHead)
		{	
			Vector3d vOff = _YW * dpSect.textLengthForStyle(sChimDim[3] + "x" + sChimDim[4],sDimStyle);
			dpSect.draw(sChimDim[3] + "x" + sChimDim[4],_PtG[1] + vOff, _YW, -_XW, 0,1.5);						
			dpSect.draw(sChimDim[5],_PtG[1]+vOff , _YW, -_XW, 0,-1.5);			
		}

		/*if (pl.length() > 0)
		{
			PLine plSect = pl[0];
			plSect.transformBy(csTrans);
			dpSect.draw(plSect);	
			Point3d pt1 = plSect.closestPointTo(_PtG[1]);
			dpSect.draw(PLine(_PtG[1], pt1));
		}*/
		
		//_Map.removeAt("Pt0Sect",TRUE);
	}	
	else
		_PtG.setLength(0);
	
	
	
	
	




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
M"`$L`9`#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P":@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`3>._'UI)IA86F`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!$NT_ZN0CV/-9OS+%^9
M>J?BG^%"?85A5DR<`@GT/!JN;N*P[<._'UIIIBL+3`*`"@`H`*`"@`H`*`"@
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
;H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*``/_9
`

#End
