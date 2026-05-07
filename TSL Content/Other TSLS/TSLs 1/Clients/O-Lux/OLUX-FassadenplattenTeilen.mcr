#Version 7
#BeginDescription
Version 1.0   16.08.2007   th@hsbCAD.de
   - teilt Platten an beliebig vielen Punkten und konvertiert diese optional in Stäbe
   - Teil des TSL-Sets OLUX-Fassade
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
	String sArNY[] = { T("No"), T("Yes")};
	
	PropDouble dWidth(1, U(1250), T("|Width|"));	
	PropDouble dLength(2, U(3000), T("|Length|"));		
	PropDouble dThick(3, U(10), T("|Thickness|"));	
	PropDouble dGap(4, U(10), T("|Gap|"));		

	int nArZn[] = {-5,-4,-3,-2,-1,1,2,3,4,5};
	PropInt nZn(0, nArZn, T("|Zone|"));

	PropString sMat(1, "", T("|Material|"));
	PropString sLab(2, "", T("|Label|"));
	PropString sSub(3, "", T("|Subabel|"));
	PropString sGrade(4, "", T("|Grade|"));		

	String sArComposeFrom[] = {  T("|Zone contour|"), T("|Generated sheets|")};
	PropString sComposeFrom(0, sArComposeFrom, T("|Compose from|"));	
	PropDouble dMergeGap(0, U(10), T("|Merge Gap|"));
	String sArConvertTo[] = {  T("|Beam|"), T("|Sheet|")};
	PropString sConvertTo(5, sArConvertTo, T("|Convert to|"));		
// on insert
	if (_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }
		showDialog();		
		_Element.append(getElement());
		_Pt0 = getPoint(T("Select first distribution point"));
		
		while (1) 
		{
			PrPoint ssP("\n" + T("|Select additional distribution point (optional)")); 
			if (ssP.go()==_kOk) // do the actual query
				_PtG.append(ssP.value()); // retrieve the selected point	
			else // no proper selection
				break; // out of infinite while	
		}		
	}	
//end on insert________________________________________________________________________________


// declare standards
	if (_Element.length() < 1)
	{
		eraseInstance();
		return;
	}
	
	Element el = _Element[0];
	Point3d ptOrg;
	Vector3d vx,vy,vz;
	ptOrg = el.ptOrg();	
	vx=el.vecX();
	vy=el.vecY();
	vz=el.vecZ();
	
	vx.vis(ptOrg, 1);
	vy.vis(ptOrg, 3);
	vz.vis(ptOrg, 150);
	
	assignToElementGroup(el, TRUE,0, 'E');

// add triggers
	String sTrigger[] = {T("|Generate beams/sheets|")};//T("Add Point"), T("Remove Point")
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);

//ints
	int nComposeFrom = sArComposeFrom.find(sComposeFrom);
	int nConvertTo = sArConvertTo.find(sConvertTo);
	

	
// collect sheet profile from zone
	PlaneProfile pp(el.zone(nZn).coordSys());
	// compoise from Generated sheets
	if (nComposeFrom)
	{
		Sheet sh[0];
		sh = el.sheet(nZn);
		
		for (int i = 0; i < sh.length(); i++)
		{
			pp.joinRing(sh[i].plEnvelope(),_kAdd);
			pp.shrink(-abs(dMergeGap)/2);
			pp.shrink(abs(dMergeGap)/2);
			
			PLine plOp[0];
			plOp = sh[i].plOpenings();
			for (int o = 0; o < plOp.length(); o++)
				pp.joinRing(plOp[o],_kSubtract);	
		}// next o
	}// next i
	// compose from zone contour
	else
		pp = el.profNetto(nZn);
		
	pp.vis(6);
	
// element zone length
	LineSeg lsMinMax = pp.extentInDir(vx);
	double dElLength = abs(vx.dotProduct(lsMinMax.ptStart()-lsMinMax.ptEnd()));
	double dElHeight = abs(vy.dotProduct(lsMinMax.ptStart()-lsMinMax.ptEnd()));
		
// store and order distribution points
	Point3d pt[0];
	for (int i = 0; i < pt.length(); i++)
		pt[i].vis(i);

// the standard contour
	PlaneProfile ppSh[0];
	PLine plSh(el.zone(nZn).coordSys().vecZ());
	


// distribute to left
	Point3d ptStart, ptEnd;
	ptStart = _Pt0-vx * dGap;
	int nCnt;// limit looping to 1000
	
	Vector3d  vxDistr = -vx;
	ptEnd = ptOrg;
	pt.append(ptOrg);
	pt.append(_PtG);		

	for (int d = 0; d < 2; d++)
	{
		// swap direction
		if (d==1)
		{
			vxDistr = vx;	
			ptEnd = ptOrg + vx * dElLength;
			ptStart = _Pt0;
			pt = _PtG;
			pt.append(ptEnd);
		}
		pt = Line(_Pt0,vxDistr ).orderPoints(pt);
		
		for (int i = 0; i < pt.length(); i++)	
		{	
			while (vxDistr.dotProduct(ptEnd - ptStart)>0 && nCnt < 10)
			{		
				if (vxDistr.dotProduct(pt[i] - ptStart) >= dWidth)
				{
					plSh.createRectangle(LineSeg(ptStart , ptStart  + vxDistr * dWidth + vy * dLength), vxDistr, vy);
					//plSh.transformBy(ptStart - plSh.coordSys().ptOrg());
					ptStart = ptStart + vxDistr * (dWidth + dGap);
					PlaneProfile ppX(el.zone(nZn).coordSys());
					ppX.joinRing(plSh,_kAdd);	
					ppSh.append(ppX);
				}
				else if (vxDistr.dotProduct(pt[i] - ptStart) >= 0)
				{
					plSh.createRectangle(LineSeg(ptStart , ptStart  + vxDistr * vxDistr.dotProduct(pt[i]-ptStart) + vy * dLength), vxDistr, vy);
					PlaneProfile ppX(el.zone(nZn).coordSys());
					ppX.joinRing(plSh,_kAdd);
					ppSh.append(ppX);
					ptStart = ptStart + vxDistr * (vxDistr.dotProduct(pt[i]-ptStart)+dGap);	
					break;
				}
				nCnt++;
			}	
			nCnt = 0;	
		}// next i
	}// next d

// copy ppSh's vertical
	PlaneProfile ppSh0[0],ppSh1[0];
	ppSh0 = ppSh;
	ppSh1 = ppSh;
	ptStart = _Pt0;
	ptEnd = ptOrg;
	nCnt = 0;
	while (vy.dotProduct(ptEnd - ptStart)<0 && nCnt < 100)
	{
		for (int i = 0; i < ppSh0.length(); i++)
		{
			ppSh0[i].transformBy(-vy * (dLength + dGap));	
			ppSh.append(ppSh0[i]);
		}
		ptStart = ptStart - vy * (dLength+dGap);
		nCnt++;
	}
		
	//ppShBackUp.transformBy(vy* (vy.dotProduct(_Pt0 - ptStart) - dLength));
	ptStart = _Pt0;
	ptEnd = ptOrg + vy * dElHeight;
	nCnt = 0;	

	while (vy.dotProduct(ptEnd - ptStart)>0 && nCnt < 100)
	{
		for (int i = 0; i < ppSh1.length(); i++)
		{
			ppSh1[i].transformBy(vy * (dLength + dGap));	
			ppSh.append(ppSh1[i]);
		}
		ptStart = ptStart + vy * (dLength+dGap);
		nCnt++;
	}

// Display
	Display dp(1);
	//dp.draw(scriptName(),_Pt0, _XW,_YW,0,0,_kDeviceX);		
	PLine plCirc0(vz),plCirc1(vz);
	plCirc0.createCircle(_Pt0,vz, U(50) );
	plCirc1.createCircle(_Pt0,vz, U(45) );		
	PlaneProfile ppCirc(plCirc0);
	ppCirc.joinRing(plCirc1,_kSubtract);
	dp.draw(ppCirc,_kDrawFilled);
	
	PLine plCr(vz);
	plCr.addVertex(_Pt0 - (vx+vy) * U(2.5));
	plCr.addVertex(_Pt0 - (vx-vy) * U(60));	
	plCr.addVertex(_Pt0 + (vx+vy) * U(2.5));
	plCr.addVertex(_Pt0 + (vx-vy) * U(60));
	plCr.close();	
	dp.draw(PlaneProfile(plCr),_kDrawFilled);
	CoordSys csRot;
	csRot.setToRotation(90,vz,_Pt0);
	plCr.transformBy(csRot);
	dp.draw(PlaneProfile(plCr),_kDrawFilled);

		
// calc valid ppSh
	dp.color(253);
	for (int i = 0; i < ppSh.length(); i++)
	{
		ppSh[i].intersectWith(pp);
		dp.draw(ppSh[i]);
	}
	
	
// convert
	// trigger0: 
	if (_bOnRecalc && _kExecuteKey==sTrigger[0]) 
	{
		Sheet sh[0];
		sh = el.sheet(nZn);
		// erase all existing sheets
		for (int i = 0; i < sh.length(); i++)
			sh[i].dbErase();

		// loop all ppSh's
		for (int i = 0; i < ppSh.length(); i++)
		{
			if (nConvertTo)// sheets
			{
				Sheet shNew;
				shNew.dbCreate(ppSh[i], dThick);
				shNew.assignToElementGroup(el, TRUE, nZn, 'Z');
				shNew.setMaterial(sMat);
				shNew.setLabel(sLab);
				shNew.setSubLabel(sSub);							
				shNew.setGrade(sGrade);			
				shNew.setColor(el.zone(nZn).color());
			}
			else // beams
			{
				PLine pl[0];
				pl = ppSh[i].allRings();
				int nIsOp[] = ppSh[i].ringIsOpening();
				Body bd;
				for (int r = 0; r < pl.length(); r++)
					if (!nIsOp[r])
						bd.addPart(Body(pl[r], el.zone(nZn).coordSys().vecZ() * dThick, 1));	
				for (int r = 0; r < pl.length(); r++)
					if (nIsOp[r])
						bd.subPart(Body(pl[r], el.zone(nZn).coordSys().vecZ() * dThick, 1));				
				
				Beam bmNew;
				bmNew.dbCreate(bd, vy, -vx, vz);
				bmNew.assignToElementGroup(el, TRUE, nZn, 'Z');
				bmNew.setMaterial(sMat);
				bmNew.setLabel(sLab);
				bmNew.setSubLabel(sSub);							
				bmNew.setGrade(sGrade);			
				bmNew.setColor(el.zone(nZn).color());
			}
		}
		eraseInstance();
		return;
	}		

#End
#BeginThumbnail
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
M?\)1X@_Z#NI_^!<G^-`&316M_P`)1X@_Z#NI_P#@7)_C1_PE'B#_`*#NI_\`
M@7)_C0!DT5K?\)1X@_Z#NI_^!<G^-'_"4>(/^@[J?_@7)_C0!DT5K?\`"4>(
M/^@[J?\`X%R?XT?\)1X@_P"@[J?_`(%R?XT`9-%:W_"4>(/^@[J?_@7)_C1_
MPE'B#_H.ZG_X%R?XT`9-%:W_``E'B#_H.ZG_`.!<G^-'_"4>(/\`H.ZG_P"!
M<G^-`&K\2O\`DH&I_P#;+_T4E<I6M_PE'B#_`*#NI_\`@7)_C1_PE'B#_H.Z
MG_X%R?XT`9-%:W_"4>(/^@[J?_@7)_C1_P`)1X@_Z#NI_P#@7)_C0!DT5K?\
M)1X@_P"@[J?_`(%R?XT?\)1X@_Z#NI_^!<G^-`&316M_PE'B#_H.ZG_X%R?X
MT4`9-%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!11
M10`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%
M`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`
M%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4
M444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!11
M10`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%
M`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`
M%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4
.444`%%%%`!1110!__]E%
`

#End
