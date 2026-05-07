#Version 8
#BeginDescription
/// Version 1.2   th@hsbCAD.de   19.01.2010
/// new command to add additional subtraction areas via polyline
/// new command to remove additional subtraction areas via polyline
/// new property 'elevation' allows movement in height. Elevation can also be set by moving the main Grip in height (World Z-Axis)
/// new property 'max height' sets max height of subelement
/// bugfix roofplane triggers

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This Tsl creates an insualtion sub element attached to a wall element.
/// It creates two additional zones where the properties of the selected zones will be overwritten. The framing
/// zone will be created in the designated zone while the siding/sheeting zone will be created in the next outer zone.
/// The outer zone can be created as beam or as sheet where beams may have the association to an extrusion profile.
/// The generated entities will be assigned to the element within the associated zones and all layout and shopdraw 
/// functionality is supported.
/// </summary>

/// <insert=en>
/// Select one or multiple elements to insert the preview entities. You can now use the grips for
/// corner cleanup and/or use the context commands to create the additional zones.
/// </insert>

/// <remark=en>
/// The extrusion profile which is potentially used must be defined in the convention such that the outer face of the profile
/// is pointing towards positive WCS X and the height is defined with WCS Y.
/// </remark>

/// <remark=en>
/// The extrusion profile which is potentially used must be defined in the convention such that the outer face of the profile
/// is pointing towards positive WCS X and the height is defined with WCS Y.
/// </remark>

/// <remark=en>
/// If a t-connecting wall will split the subelement multiple subelements will be created. One could well copy the TSL instance
/// within the same element with the possibiliy to obtain multiple different sub zones within the same zone (alternating thickness,
/// material, color etc in the same wall.
/// </remark>

/// <command name="Build Complete/Frame/Zone Construction" Lang=en>
/// Computes the construction <Complete>/Frame/Zone
///</command>

/// <command name="Remove Complete/Frame/Zone Construction" Lang=en>
/// Removes the construction <Complete>/Frame/Zone
///</command>

/// <command name="Subtract Polyline as Opening"
/// Subtracts the projected area of the polyline from the construction area.
///</command>

/// <command name="Remove Polyline"
/// Removes a polyline which was added as subtraction area.
///</command>

/// History
/// Version 1.2   th@hsbCAD.de   19.01.2010
/// new command to add additional subtraction areas via polyline
/// new command to remove additional subtraction areas via polyline
/// new property 'elevation' allows movement in height. Elevation can also be set by moving the main Grip in height (World Z-Axis)
/// new property 'max height' sets max height of subelement
/// entities which have an elevation or max height defined will display the values
/// new properties for a second additional zone
/// new commands to build/remove a second additional zone
/// bugfix roofplane triggers
/// Version 1.1   th@hsbCAD.de   13.01.2010
/// bugfix iconside
/// Version 1.0   th@hsbCAD.de   13.01.2010
/// initial


// basics and props
	U(1,"mm");
	double dEps = U(0.01);
	String sArNY[] = { T("|No|"), T("|Yes|")};
	
	String propS[0],propD[0],propN[0];
	
	int nArZn[] = {-4,-3,-2,-1,1,2,3,4};
	propN.append(T("|Framing Zone|"));
	PropInt nZone(1, nArZn, propN[propN.length()-1],3);
	propD.append("   " + T("|Thickness Frame|"));
	PropDouble dThickness(0,U(60),propD[propD.length()-1]);	
	propS.append("   " + T("|Material|"));
	PropString sMat(1, "KVH", propS[propS.length()-1]);	
	propS.append("   " + T("|Grade|"));	
	PropString sGrade(2, "S10", propS[propS.length()-1]);	
	propD.append("   " +T("|Width|") + " " + T("|Left|"));	
	PropDouble dWidthLeft(1,U(60),propD[propD.length()-1]);
	propD.append("   " + T("|Width|") + " " + T("|Right|"));		
	PropDouble dWidthRight(2,U(60),propD[propD.length()-1]);
	propD.append("   " + T("|Width|") + " " + T("|Bottom|"));			
	PropDouble dWidthBottom(3,U(60),propD[propD.length()-1]);
	propD.append("   " + T("|Width|") + " " + T("|Top|"));			
	PropDouble dWidthTop(4,U(60),propD[propD.length()-1]);	
	propD.append("   " + T("|Width|") + " " + T("|Slope Edge|"));							
	PropDouble dWidthSlope(5,U(60),propD[propD.length()-1]);
	propD.append("   " + T("|Width|") + " " + T("|Stud|"));			
	PropDouble dWidthStud(6,U(60),propD[propD.length()-1]);	
	propD.append("   " + T("|Distribution Offset|") + " " + T("|Stud|"));		
	PropDouble dDistribution(7,U(625),propD[propD.length()-1]);
	
	String sArDistribution[] = { T("|Even Distribution|"), T("|Fixed Distribution|")};
	PropString sDistribution(3, sArDistribution, "   " + T("|Distribution Rule|"));	

	propD.append("   " + T("|Width|") + " " + T("|Sill|"));		
	PropDouble dWidthSill(8,U(60),propD[propD.length()-1]);
	propD.append("   " + T("|Width|") + " " + T("|Header|"));		
	PropDouble dWidthHeader(9,U(60),propD[propD.length()-1]);	
	propD.append("   " + T("|Width|") + " " + T("|Opening Side|"));		
	PropDouble dWidthKing(10,U(60),propD[propD.length()-1]);	

	propN.append("   " + T("|Color|"));		
	PropInt nColor(0, 43, propN[propN.length()-1]);	

	propD.append(T("|Thickness additonal Zone|") + " (1)");
	PropDouble dThicknessZone1(11,U(60),propD[propD.length()-1]);
	propD.append("   " + T("|Visible Height|"));
	PropDouble dVisHeight(13,U(50),propD[propD.length()-1]);	
	propD.append("   " + T("|Gap|"));
	PropDouble dGapBetween(14,U(0),propD[propD.length()-1]);	
	propS.append("   " + T("|Material|")+" ");
	PropString sMatZone1(4, "KVH", propS[propS.length()-1]);	
	propS.append("   " + T("|Grade|")+" ");	
	PropString sGradeZone1(5, "S10", propS[propS.length()-1]);			
	propS.append("   " + T("|Profile|"));
	String sArProfile[] = {T("|Sheet|")};
	sArProfile.append(ExtrProfile().getAllEntryNames());
	PropString sProfile(6, sArProfile, propS[propS.length()-1]);		
	propD.append("   " + T("|Offset Bottom|"));
	PropDouble dOffsetBottomZone1(12,U(50),propD[propD.length()-1]);
	propN.append("   " + T("|Color|")+" ");		
	PropInt nColorZone1(2, 40, propN[propN.length()-1]);	

	propD.append(T("|Thickness additonal Zone|") + " (1)");
	PropDouble dThicknessZone2(15,U(60),propD[propD.length()-1]);
	propD.append("   " + T("|Visible Height|") + " ");
	PropDouble dVisHeight2(16,U(50),propD[propD.length()-1]);	
	propD.append("   " + T("|Gap|")+ " ");
	PropDouble dGapBetween2(17,U(0),propD[propD.length()-1]);	
	propS.append("   " + T("|Material|")+"  ");
	PropString sMatZone2(7, "KVH", propS[propS.length()-1]);	
	propS.append("   " + T("|Grade|")+"  ");	
	PropString sGradeZone2(8, "S10", propS[propS.length()-1]);			
	propS.append("   " + T("|Profile|")+ " ");
	PropString sProfile2(9, sArProfile, propS[propS.length()-1]);		
	propD.append("   " + T("|Offset Bottom|")+ " ");
	PropDouble dOffsetBottomZone2(18,U(50),propD[propD.length()-1]);
	propN.append("   " + T("|Color|")+"  ");		
	PropInt nColorZone2(3, 40, propN[propN.length()-1]);	
			
	propD.append(T("|Elevation|"));
	PropDouble dElevation(19,U(0),propD[propD.length()-1]);
	propD.append(T("|Max Height|") + " " +T("|(0 = Automatic)|"));
	PropDouble dMaxHeight(20,U(0),propD[propD.length()-1]);	
	
/*	propD.append("   " + T("|Gap|") + " " + T("|Left|"));		
	PropDouble dGapLeft(15,U(10),propD[propD.length()-1]);
	propD.append("   " + T("|Gap|") + " " + T("|Right|"));		
	PropDouble dGapRight(16,U(10),propD[propD.length()-1]);
	propD.append("   " + T("|Gap|") + " " + T("|Bottom|"));		
	PropDouble dGapBottom(13,U(5),propD[propD.length()-1]);
	propD.append("   " + T("|Gap|") + " " + T("|Top|"));		
	PropDouble dGapTop(14,U(10),propD[propD.length()-1]);
*/

	PropString sDimStyle(0, _DimStyles, T("|Dimstyle|"));	
	

// prop arrays
	int nArProperties[]={nColor,nZone,nColorZone1,nColorZone2};
	double dArProperties[]={dThickness,dWidthLeft,dWidthRight,dWidthBottom,dWidthTop,dWidthSlope,dWidthStud,dDistribution,
		dWidthSill,dWidthHeader,dWidthKing,dThicknessZone1,dOffsetBottomZone1,dVisHeight,dGapBetween,dThicknessZone2,dVisHeight2,dGapBetween2,dOffsetBottomZone2,dMaxHeight,dElevation};//,  dGapLeft ,dGapRight ,dGapBottom ,dGapTop};
	String sArProperties[]={sDimStyle, sMat,sGrade ,sDistribution,sMatZone1,sGradeZone1,sProfile,sMatZone2,sGradeZone2,sProfile2};

// on insert
	if (_bOnInsert)
	{
		
		if (insertCycleCount()>1) { eraseInstance(); return; }
		// show the dialog if no catalog in use
		if (_kExecuteKey == "")
			showDialog();			
		else
			// set properties from catalog
			setPropValuesFromCatalog(_kExecuteKey);	
		
		PrEntity ssE(T("|Select wall elements|"), ElementWall());
		Element el[0];
		if (ssE.go())
			el = ssE.elementSet(); 


		if (el.length()<1)
			eraseInstance();	
		/*else if (el.length()==1)
		{
			PrEntity ssP(T("|Select <optional> bounding Polylines|"), EntPLine());
			Entity ents[0];
			if (ssP.go())
				ents = ssP.set();
			for (int i=0;i<ents.length();i++)
				if (ents[i].bIsKindOf(EntPLine()))
					_Entity.append(ents[i]);				

			_Element.append(el[0]);
			// _Pt0
			ElementWall elWall = (ElementWall) _Element[0];
			if (elWall.bIsValid())
				_Pt0 = elWall.ptArrow() + _Element[0].vecZ()*U(200);
		}	*/		
		else
		{
		// prop arrays
			int nArProperties[]={nColor,nZone,nColorZone1,nColorZone2};
			double dArProperties[]={dThickness,dWidthLeft,dWidthRight,dWidthBottom,dWidthTop,dWidthSlope,dWidthStud,dDistribution,
				dWidthSill,dWidthHeader,dWidthKing,dThicknessZone1,dOffsetBottomZone1,dVisHeight,dGapBetween,dThicknessZone2,dVisHeight2,dGapBetween2,dOffsetBottomZone2,dMaxHeight,dElevation};//,  dGapLeft ,dGapRight ,dGapBottom ,dGapTop};
			String sArProperties[]={sDimStyle, sMat,sGrade ,sDistribution,sMatZone1,sGradeZone1,sProfile,sMatZone2,sGradeZone2,sProfile2};

			
		// declare the tsl props
			TslInst tslNew;
			Vector3d vUcsX = _XW;
			Vector3d vUcsY = _YW;
			Beam bmAr[0];
			Entity entAr[1];
			Point3d ptAr[1];
			int nArProps[0];
			double dArProps[0];
			String sArProps[0];
			Map mapTsl;
			String sScriptname = scriptName();
	
			nArProps=nArProperties;	
			sArProps=sArProperties;	
			dArProps=dArProperties;								
			for (int e = 0;e<el.length();e++)
			{
				ElementWall elWall = (ElementWall) el[e];
					if (elWall.bIsValid())
						ptAr[0] = elWall.ptArrow() + el[e].vecZ()*U(200);
					else
						ptAr[0]=el[e].ptOrg();
				entAr[0] =el[e];
			// create tsl
				tslNew.dbCreate(sScriptname, vUcsX,vUcsY,bmAr, entAr, ptAr, 
					nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance		
			}
			eraseInstance();
		}
		return;			
			
			
	}// end on insert_______________________________________________________________________________________________


// Mode
	int nMode = _Map.getInt("mode");	

// ints
	int nDistribution=sArDistribution.find(sDistribution,0);
		
// arrays
	int nArColorZones[] = {nColorZone1,nColorZone2};
	double dArThicknessZones[] = {dThicknessZone1,dThicknessZone2};
	double dArVisHeights[] = {dVisHeight,dVisHeight2};
	double dArGapBetweens[] = {dGapBetween,dGapBetween2};	
	double dArOffsetBottomZones[] = {dOffsetBottomZone1,dOffsetBottomZone2};
	String sArMatZones[] = {sMatZone1,sMatZone2};	
	String sArGradeZones[] = {sGradeZone1,sGradeZone2};
	String sArProfiles[] = {sProfile,sProfile2};
	
// declare standards
	if (_Element.length() < 1)
	{
		eraseInstance();
		return;
	}
	Element el = _Element[0];

	Display dp(nColor);
	dp.elemZone(el,nZone,'J');
	
	Point3d ptOrg;
	Vector3d vx,vy,vz;
	ptOrg = el.ptOrg();	
	vx=el.vecX();			vx.vis(ptOrg, 1);
	vy=el.vecY();			vy.vis(ptOrg, 3);
	vz=el.vecZ();			vz.vis(ptOrg, 150);
	Line lnOrg(ptOrg,vx);

// min max segment
	LineSeg lsMinMax = el.segmentMinMax();
	double dX, dY;
	dX = abs(vx.dotProduct(lsMinMax.ptStart()-lsMinMax.ptEnd()));
	dY = abs(vy.dotProduct(lsMinMax.ptStart()-lsMinMax.ptEnd()));	
		
// set dependencies
	for (int i=0;i<_Entity.length();i++)
		setDependencyOnEntity(_Entity[i]);

// assign and drawFilledMode: if a construction is not build the symbol will be drawn filled
	int nFillMode;
	String sPreviewKey ="preview"+(nZone+nZone/(abs(nZone)));
	if (!_Map.hasInt(sPreviewKey) || _Map.getInt(sPreviewKey)==true)
	{
		nFillMode=_kDrawFilled;
		assignToLayer(el.layerName());
	}
	else
		assignToElementGroup(el, TRUE,0, 'E');


// the array of zones to use
	int nZones[] = {nZone,nZone+nZone/abs(nZone)};
	if (dThicknessZone2>0) 
		nZones.append(nZone+2*nZone/abs(nZone));	


// change thickness if extrusion profile is selected
	for (int i=1;i<nZones.length();i++)
	{
		int nProfile = sArProfile.find(sArProfiles[i-1]);
		int n = nZones[i];	
		dp.color(nArColorZones[i-1]);	
		if (nProfile>2)
		{
			PlaneProfile prof = ExtrProfile(sArProfiles[i]).planeProfile();			
			prof.transformBy(CoordSys(_Pt0,-vz,vx,vx.crossProduct(-vz)));
			LineSeg ls = prof.extentInDir(vz);
			
			if (i==1)
			{
				dThicknessZone1.set(abs(vz.dotProduct(ls.ptStart()-ls.ptEnd())));
				dThicknessZone1.setReadOnly(true);				
				dVisHeight.set(abs(vx.dotProduct(ls.ptStart()-ls.ptEnd())));
				dVisHeight.setReadOnly(true);
			}
			else if (i==2)
			{
				dThicknessZone2.set(abs(vz.dotProduct(ls.ptStart()-ls.ptEnd())));
				dThicknessZone2.setReadOnly(true);				
				dVisHeight2.set(abs(vx.dotProduct(ls.ptStart()-ls.ptEnd())));
				dVisHeight2.setReadOnly(true);
			}			
			prof.transformBy(el.zone(n).vecZ()*el.zone(n).vecZ().dotProduct(el.zone(n).ptOrg()-_Pt0));
			prof.transformBy(el.zone(n).vecZ()*.5*dArThicknessZones[i-1]);
			dp.draw(prof,nFillMode);		
		}
		else
		{
			Point3d pt = _Pt0;
			pt.transformBy(el.zone(n).vecZ()*el.zone(n).vecZ().dotProduct(el.zone(n).ptOrg()-_Pt0));
			PLine pl(vy);
			pl.createRectangle(LineSeg(pt-.5*vx*dArVisHeights[i-1], pt+.5*vx*dArVisHeights[i-1]+el.zone(n).vecZ()*dArThicknessZones[i-1]),vx,el.zone(n).vecZ());	
			dp.draw(PlaneProfile(pl),nFillMode);
		}
	}
	dp.color(nColor);	

// display txt	
	String sTxt;
	if (dElevation !=0)
		sTxt = T("|Elevation|") + ": " + dElevation + " ";
	if(dMaxHeight > 0)
	{
		if (sTxt!="") sTxt=sTxt +", ";
		sTxt =sTxt + T("|max Height|")+ ": " + dMaxHeight;
	}
	if (sTxt!="")	
	{
		int n = dElevation/U(1,"mm")/1000;
		Point3d ptTxt = _Pt0 + vz*n*dp.textHeightForStyle("sTxt",sDimStyle);			
		dp.draw(sTxt, ptTxt, vx,-vz,1,1.5,_kDeviceX);	
	}


// set zone properties
	ElemZone ez;
	ez.setDH(dThickness);
	ez.setMaterial(sMat);
	ez.setColor(nColor);
	el.setZone(nZone,ez);	

	for (int i=1;i<nZones.length();i++)
	{
		ez.setDH(dArThicknessZones[i-1]);
		ez.setMaterial("");
		ez.setColor(nArColorZones[i-1]);
		el.setZone(nZones[i],ez);
	}
			
// Mode 0: create frame from adt container, allow modifications by grip edit	
if (nMode==0)
{	
// collect connected elements, don't use the getConnectedElements as the customer wants to snap also to walls with a tolerance of 1mm
	PLine plThis;
	if (el.bIsKindOf(ElementWall()))
		plThis = el.plOutlineWall();
	else
	{
		reportNotice("\nnot supported");
		eraseInstance();
		return;
	}

	LineSeg lsMinMax = el.segmentMinMax();
	double dX = abs(vx.dotProduct(lsMinMax.ptStart()-lsMinMax.ptEnd()));
	double dY = abs(vy.dotProduct(lsMinMax.ptStart()-lsMinMax.ptEnd()));
	double dZ = abs(vz.dotProduct(lsMinMax.ptStart()-lsMinMax.ptEnd()));	
	PlaneProfile ppThis(plThis);
	Body bdBoxThis(plThis,vy*dY,1);
	ppThis.vis(1);

// the raw outline of the new zones
	PLine plRaw[0];
	LineSeg lsRaw(lsMinMax.ptMid()-.5*vx*dX-.5*vz*dThickness,lsMinMax.ptMid()+.5*vx*dX+.5*vz*dThickness);
	// append framing zone
	PLine plTmp;
	ElemZone elzo;
	int nSgn = nZone/abs(nZone);
	plTmp.createRectangle(lsRaw,vx,vz);
	plTmp.projectPointsToPlane(Plane(ptOrg,vy),vy);
	elzo =el.zone(nZone); 
	plTmp.transformBy(elzo.vecZ()*(elzo.vecZ().dotProduct(elzo.ptOrg()-lsMinMax.ptMid())+0.5*dThickness));
	plRaw.append(plTmp);
	plTmp.vis(5);
	// append next zone
	lsRaw=LineSeg (lsMinMax.ptMid()-.5*vx*dX-.5*vz*dThicknessZone1,lsMinMax.ptMid()+.5*vx*dX+.5*vz*dThicknessZone1);
	plTmp.createRectangle(lsRaw,vx,vz);
	plTmp.projectPointsToPlane(Plane(ptOrg,vy),vy);
	elzo =el.zone(nZone+nSgn); 
	plTmp.transformBy(elzo.vecZ()*(elzo.vecZ().dotProduct(elzo.ptOrg()-lsMinMax.ptMid())+0.5*dThicknessZone1));
	plRaw.append(plTmp);
	plTmp.vis(6);	

// create a raw pp
	PlaneProfile ppRaw;
	for (int i=0;i<plRaw.length();i++)
	{
		if (i==0) ppRaw=PlaneProfile(plRaw[i]);
		else
			ppRaw.unionWith(PlaneProfile(plRaw[i]));	
	}
	//ppRaw.vis(3);

// find all elements interfering
	Group grElements [] = Group().allElementGroups();	
	Element elOthers[0];
	// test pp
	PlaneProfile ppTest;
	for (int e=0;e<grElements.length();e++)
	{
		Element elOther = grElements[e].elementLinked();
		if (elOther == el) continue;
		Vector3d vxOther,vyOther,vzOther;
		vxOther=el.vecX();	
		vyOther=el.vecY();
		vzOther=el.vecZ();	
		PLine plOther;
		if (elOther.bIsKindOf(ElementWall()))
			plOther= elOther.plOutlineWall();		
		else
			continue;	
		PlaneProfile ppOther(plOther);

		// #1: test if the outline intersects
		LineSeg lsMinMax = elOther.segmentMinMax();
		double  dXOther,dYOther, dZOther;
		dXOther= abs(elOther.vecX().dotProduct(lsMinMax.ptStart()-lsMinMax.ptEnd()));
		dYOther= abs(elOther.vecY().dotProduct(lsMinMax.ptStart()-lsMinMax.ptEnd()));			
		dZOther= abs(elOther.vecZ().dotProduct(lsMinMax.ptStart()-lsMinMax.ptEnd()));
		CoordSys cs;			
		cs.setToAlignCoordSys(lsMinMax.ptMid(),vxOther,vyOther,vzOther,lsMinMax.ptMid(),vxOther* (dXOther+U(2))/dXOther,vyOther,vzOther);
		ppTest = ppOther;		
		ppTest.transformBy(cs);
		ppTest.intersectWith(ppThis);
		if (ppTest.area()<pow(dEps,2))
			continue;
		ppOther.vis(1);		
		
		// #2: test if it intersects in y-direction		
		Body bdBoxOther(plOther,vyOther*dYOther,1);
		
		PlaneProfile ppZ(bdBoxOther.shadowProfile(Plane(ptOrg,vz)));
		ppTest=ppZ;
		if (ppTest.area()<pow(dEps,2))
			continue;
		
		elOthers.append(elOther);

	}
// create outline instance for each sub element, ignore rings which are shorter than 2 x stud width
// declare the tsl props
	TslInst tslNew;
	Vector3d vUcsX = _XW;
	Vector3d vUcsY = _YW;
	Beam bmAr[0];
	Entity entAr[0];
	Point3d ptAr[0];
	int nArProps[0];
	double dArProps[0];
	String sArProps[0];
	Map mapTsl;
	
	entAr.append(el);
	nArProps = nArProperties;
	dArProps = dArProperties;
	sArProps = sArProperties;
	
	ppTest = ppRaw;
	for (int e=0;e<elOthers.length();e++)
	{
		if (elOthers[e].bIsKindOf(ElementWall()))
			ppTest.joinRing(elOthers[e].plOutlineWall(),_kSubtract);	
		else
			continue;
	}
	ppTest.vis(3);	
	PLine plRings[] = ppTest.allRings();
	int bIsOp[] = ppTest.ringIsOpening();
	for (int r=0; r<plRings.length(); r++)	
	{
		mapTsl = Map();
		mapTsl.setInt("Mode",1);	
		ppTest = PlaneProfile(plRings[r]);
		LineSeg lsTest = ppTest.extentInDir(vx);
		double dXTest= abs(vx.dotProduct(lsTest.ptStart()-lsTest.ptEnd()));
		if (!bIsOp[r] && dXTest>2*dWidthStud)
		{
			mapTsl.setPLine("plRawOutline",plRings[r]);
			for (int i=0;i<plRaw.length();i++)
				mapTsl.setPLine("plRaw_"+i,plRaw[i]);
		// create tsl
			//reportNotice("\ncreate " + r);
			tslNew.dbCreate(scriptName(), vUcsX,vUcsY,bmAr, entAr, ptAr, 
				nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance				
		}	
	}
	eraseInstance();
			
}	
// end Mode 0: create frame from adt container, allow modifications by grip edit	


// Mode 1: the zone outline is known allow modifications by grip edit	
else if (nMode==1)
{	
// add triggers
	String sTrigger[] = {T("|Build|")+" " + T("|Complete Construction|"),"   " +T("|Build|")+" " + T("|Frame Construction|"),"   " +T("|Build|")+" " + T("|Zone Construction|") + " 1","   " +T("|Build|")+" " + T("|Zone Construction|") + " 2",
								T("|Remove|")+" " + T("|Complete Construction|"),"   " +T("|Remove|")+" " + T("|Frame Construction|"),"   " +T("|Remove|")+" " + T("|Zone Construction|") + " 1","   " +T("|Remove|")+" " + T("|Zone Construction|") + " 2",
		"________________", T("|Stretch to Roofplane|"),"   " + T("|Remove Roofplane|"),"________________ ", T("|Subtract Polyline as Opening|"),"   " + T("|Remove Polyline|")};
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);	

// trigger 9 add roof
	if ((_bOnRecalc && _kExecuteKey==sTrigger[9]))
	{
		_Entity.append(getERoofPlane());	
	}
// trigger 10 remove
	else if ((_bOnRecalc && _kExecuteKey==sTrigger[10]))
	{
		Entity ent = getERoofPlane();
		for (int i=0;i<_Entity.length();i++)
			if (ent == _Entity[i])
				_Entity.removeAt(i);
	}	
// trigger 12 add pline
	if ((_bOnRecalc && _kExecuteKey==sTrigger[12]))
	{
		_Entity.append(getEntPLine(T("|Select Polyline|")));	
	}
// trigger 13 remove pline
	else if ((_bOnRecalc && _kExecuteKey==sTrigger[13]))
	{
		Entity ent = getEntPLine(T("|Select Polyline|"));
		for (int i=0;i<_Entity.length();i++)
			if (ent == _Entity[i])
				_Entity.removeAt(i);
	}	

// get potential stretching eroofplanes and/or plines
	ERoofPlane erp;
	PLine plSubtract[0];
	for (int i=0;i<_Entity.length();i++)
	{
		if (_Entity[i].bIsKindOf(ERoofPlane()))
		{
			Entity ent = _Entity[i];
			erp = (ERoofPlane)ent;	
		}	
		else if (_Entity[i].bIsKindOf(EntPLine()))
		{
			Entity ent = _Entity[i];
			EntPLine epl = (EntPLine)ent;
			plSubtract.append(epl.getPLine());	
		}
	}	

// change elevation by grip
	if (_kNameLastChangedProp == "_Pt0")
	{
		dElevation.set(vy.dotProduct(_Pt0-ptOrg));
	}

//get the outline contour
	PLine plOutline = _Map.getPLine("plRawOutline");
	//plOutline.vis(1);
	Line ln(el.zone(nZone).ptOrg()+vy*dElevation,vx);
	_Pt0 = ln.closestPointTo(PlaneProfile(plOutline).extentInDir(vx).ptMid());
	
	
		
// the envelope and openings
	Opening op[]= el.opening();	
	PlaneProfile ppNetto(el.plEnvelope());	
	PLine plOpenings[0];
	Body bdOpSub;	
	for (int i=0;i<op.length();i++)	
	{
		plOpenings.append(op[i].plShape());
		// add openings as dependent entities to allow dynmic movement of openings	
		_Entity.append(op[i]);
		setDependencyOnEntity(_Entity[_Entity.length()-1]);	
		bdOpSub.addPart(Body(op[i].plShape(),vz*U(1000),0));	
	}
	// additional subtract plines
	for (int i=0;i<plSubtract.length();i++)
	{	
		plSubtract[i].projectPointsToPlane(Plane(ptOrg,vz),vz);
		plSubtract[i].vis(11);		
		plOpenings.append(plSubtract[i]);	
		bdOpSub.addPart(Body(plSubtract[i],vz*U(1000),0));	
	}
	

	for (int i=0;i<plOpenings.length();i++)
		ppNetto.joinRing(plOpenings[i],_kSubtract);	


// subtract/add elevation
	PLine plElevation(vz);
	if (dElevation!=dEps)
	{	
		LineSeg lsElevation=ppNetto.extentInDir(vx);
		Point3d ptElevation = lsElevation.ptMid() - vy*vy.dotProduct(lsElevation.ptMid()-_Pt0);
		lsElevation = LineSeg(ptElevation -vx*.5*abs(vx.dotProduct(lsElevation .ptStart()-lsElevation .ptEnd())),
				ptElevation +vx*.5*abs(vx.dotProduct(lsElevation .ptStart()-lsElevation .ptEnd()))-vy*dElevation);
		plElevation.createRectangle(lsElevation ,vx,vy);
		PlaneProfile ppElevation(plElevation);
		//ppElevation.vis(5);		
		if (dElevation>0)
			ppNetto.subtractProfile(ppElevation);
		if (dElevation<0)
			ppNetto.unionWith(ppElevation);
	}
// subtract max height
	if (dMaxHeight>0)
	{
		PLine plMaxHeight(vz);
		LineSeg lsMaxHeight=ppNetto.extentInDir(vx);;
		plMaxHeight.createRectangle(lsMaxHeight,vx,vy);
		PlaneProfile ppMaxHeight(plMaxHeight);
		ppMaxHeight.transformBy(vy*(dMaxHeight));
		ppMaxHeight.vis(64);		
		ppNetto.subtractProfile(ppMaxHeight);	
	}	
	
// no net area
	if(ppNetto.area()<=pow(dEps,2))
	{
		reportMessage(TN("|No area to distribute could be calculated.|") + " " + T("|Tool will be deleted.|"));	
		eraseInstance();
		return;
	}	
	ppNetto.vis(1);

// the array of zones to use
	//int nZones[] = {nZone,nZone+nZone/abs(nZone)};
	//if (dThicknessZone2>0) nZones.append(nZone+2*nZone/abs(nZone));

// on dbCreate add start/end grips of zones
	if (_bOnDbCreated || _bOnDebug)
	{
		if (_bOnDebug) _PtG.setLength(0);
		Point3d ptMinMax[] = plOutline.vertexPoints(true);
		for (int i=0;i<nZones.length();i++)			
		{
			if (_PtG.length() < (i+1)*2)
			{
				Line ln(el.zone(nZones[i]).ptOrg(),vx);
				ptMinMax = ln.orderPoints(ptMinMax );
				_PtG.append(ln.closestPointTo(ptMinMax[0]));
				_PtG.append(ln.closestPointTo(ptMinMax[ptMinMax.length()-1]));	
			}
		}
	}
// repos grips
	/*for (int i=0;i<_PtG.length();i++)
	{
		int nThisZone = nZone;
		if (i>1) nThisZone+=nZone/abs(nZone);
		Line lnZn(el.zone(nThisZone).ptOrg()+vy*dElevation,vx);
		_PtG[i] = lnZn.closestPointTo(_PtG[i]);
	}*/	

	for (int i=0;i<nZones.length();i++)
	{
		Line lnZn(el.zone(nZones[i]).ptOrg()+vy*dElevation,vx);	
		int n = (i+1)*2-1;
		if (n>_PtG.length()-1) continue;
		_PtG[n-1] = lnZn.closestPointTo(_PtG[n-1]);		
		_PtG[n] = lnZn.closestPointTo(_PtG[n]);		
	}

//______________________________________________________________________________________________________________________________________	
// build construction and/or preview ---------------------------------------------------------------------------------------------------
	for (int i=0;i<nZones.length();i++)	
	{
		// flag construction / deconstruction conditions
		int nConstructionMode;	
			//	0	nothing
			// 1	create frame
			// 2	create zone 1
			// 3	create zone 2
			// 4	delete frame
			// 5	delete zone 1
			// 6	delete zone 2
			
			
			
		if (i==0 && 
			(
				(_bOnRecalc && _kExecuteKey==sTrigger[0]) ||
				(_bOnRecalc && _kExecuteKey==sTrigger[1]) ||
			 	_kNameLastChangedProp=="_PtG0" ||
			 	_kNameLastChangedProp=="_PtG1"
			))
			nConstructionMode=1;
		else if (i==1 && 
			(
				(_bOnRecalc && _kExecuteKey==sTrigger[0]) ||
				(_bOnRecalc && _kExecuteKey==sTrigger[2]) ||
			 	_kNameLastChangedProp=="_PtG2" ||
			 	_kNameLastChangedProp=="_PtG3"
			))
			nConstructionMode=2;		
		else if (i==2 && 
			(
				(_bOnRecalc && _kExecuteKey==sTrigger[0]) ||
				(_bOnRecalc && _kExecuteKey==sTrigger[3]) ||
			 	_kNameLastChangedProp=="_PtG4" ||
			 	_kNameLastChangedProp=="_PtG5"
			))
				nConstructionMode=3;	
		else if (i==0 && 
			(
				(_bOnRecalc && _kExecuteKey==sTrigger[4]) ||
				(_bOnRecalc && _kExecuteKey==sTrigger[5])
			))
			nConstructionMode=4;		
		else if (i==1 && 
			(
				(_bOnRecalc && _kExecuteKey==sTrigger[4]) ||
				(_bOnRecalc && _kExecuteKey==sTrigger[6])
			))
			nConstructionMode=5;	
		else if (i==2 && 
			(
				(_bOnRecalc && _kExecuteKey==sTrigger[4]) ||
				(_bOnRecalc && _kExecuteKey==sTrigger[7])
			))
			nConstructionMode=6;		
		//reportNotice("\n mode : " + nConstructionMode);				
		ElemZone ez = el.zone(nZones[i]);
		PLine pl(vy);
		Point3d pt1,pt2;
		int n=(i+1)*2;
		
		// allow instances inserted with version 1.1 to be valid
		if (_PtG.length()<n-1) continue;
		
		pt1 = Line(_Pt0,vx).closestPointTo(_PtG[n-2]);
		pt2 = Line(_Pt0,vx).closestPointTo(_PtG[n-1]);
		
		pt1.transformBy(ez.vecZ()*ez.vecZ().dotProduct(ez.ptOrg()-_Pt0));	
		pt2.transformBy(ez.vecZ()*ez.vecZ().dotProduct(ez.ptOrg()-_Pt0));	
		pt1.vis(i);
		pl.createRectangle(LineSeg(pt1,pt2+vy*U(20000)),vx,vy);//ez.vecZ()*ez.dH()),vx,ez.vecZ());
		//pl.transformBy(ez.vecZ()*ez.vecZ().dotProduct(ez.ptOrg()-_Pt0));
		if (i==1)
		{
			pl.transformBy(vy*dOffsetBottomZone1);
			dp.color(nColorZone1);		
		}
		PlaneProfile ppPreview(pl);
		ppPreview.intersectWith(ppNetto);

		// stretch the ring to a potential roofplane
		if (erp.bIsValid() && !vy.isParallelTo(erp.coordSys().vecZ()))
		{
			Plane pnErp(erp.coordSys().ptOrg(),erp.coordSys().vecZ());	
			Point3d ptInt= (pt1+pt2)/2;
			//ptInt.transformBy(ez.vecZ()*ez.vecZ().dotProduct(ez.ptOrg()-_Pt0));			
			ptInt=Line(ptInt,vy).intersect(pnErp,0);
			ptInt.vis(6);
			
			Point3d pnts[0];
			pnts= ppPreview.getGripEdgeMidPoints();
			
			// determine which point is closest to _PtG[0]
			int nInd = -1;
			double dDistMin = 0;
			for (int p=0; p<pnts.length(); p++) 
			{
				Point3d pt = pnts[p];
				double dDist = Vector3d(ptInt-pt).length();
				if (p==0 || dDist<dDistMin) 
				{
					dDistMin = dDist;
					nInd = p;
				}
			}
			// move a grip point with a vector towards _PtG[0]
			if (nInd>=0) 
			{
				ppPreview.moveGripEdgeMidPointAt(nInd, ptInt-pnts[nInd]);
			}
			//ppPreview.vis(1);
		}	

		PLine plRings[] = ppPreview.allRings();
		PLine plEnvelope(ez.vecZ());
		int bIsOp[] = ppPreview.ringIsOpening();
		Body bdAdd,bdSub;
		for (int r=0; r<plRings.length(); r++)	
		{
			if (ez.dH()<=dEps)continue;
			Body bd(plRings[r],ez.vecZ()*ez.dH(),1);
			if (!bIsOp[r])
			{
				bdAdd.addPart(bd);
				if (plEnvelope.area()<plRings[r].area())
					plEnvelope=plRings[r];
			}
			else
				bdSub.addPart(bd);			
		
		}// next r
		if (bdSub.volume()>pow(dEps,3))
			bdAdd.subPart(bdSub);
			
			
	// build or delete zone
		if (nConstructionMode>0)
		{
			// erase all beams of this zone
			for (int b=_Beam.length()-1; b>-1; b--)
				if (_Beam[b].myZoneIndex() == nZones[i])
					_Beam[b].dbErase();			
			// erase all sheets of this zone
			for (int b=_Sheet.length()-1; b>-1; b--)
				if (_Sheet[b].myZoneIndex() == nZones[i])
					_Sheet[b].dbErase();
		}			
			
	// trigger 1 build frame construction________________________________________________________________________________
		int nFlip=1;
		if (nZones[i]<0)nFlip*=-1;
		if (nConstructionMode==1)	
		{
			
			
			Point3d ptEnvelope[] = plEnvelope.vertexPoints(false);
			Point3d ptRef = ez.ptOrg()+vy*dElevation;	
			Point3d ptIns, ptInt[0];
			Line lnRef(ptRef,vx);
			double dSnap = U(200);
					
			// Standard PLine for beam shape
			PLine plBox,plShape;
			plBox.createRectangle(LineSeg(ptRef, ptRef+(vx-vy)*U(1000)),vx,vy);
			CoordSys cs;
			Body bdStud,bdKing,bdHeader;
				
			// declare beam arrays
			Beam bmNew, bmHor[0], bmT[0], bmVer[0], bmOp[0],bmAll[0];	
			double dL,dW,dH=dThickness;

			int nMyColor =nColor;// 177;
			dp.color(nMyColor);
				
		// create bottom, top and sloped frame				
			for (int j=0;j<ptEnvelope.length()-1;j++)
			{
				Vector3d vxSeg, vySeg, vzSeg;
				Point3d pt1,pt2;
				pt1 = ptEnvelope[j+1] + vz*vz.dotProduct(ptRef-ptEnvelope[j+1]);
				pt2 = ptEnvelope[j] + vz*vz.dotProduct(ptRef-ptEnvelope[j]);
				LineSeg ls(pt1,pt2);
				vxSeg = ls.ptStart()-ls.ptEnd();			
				dL = vxSeg.length();
				vxSeg.normalize();
				vySeg = vxSeg.crossProduct(vz);
			// test dir
				if (ppPreview.pointInProfile(ls.ptMid()+vySeg*U(1)) == _kPointOutsideProfile)
					vySeg*=-1;
				vzSeg = vxSeg.crossProduct(vySeg);			vySeg.vis(ls.ptMid(),3);
				
				// filter bottom, top and slope and valid length
				if (!vxSeg.isParallelTo(vy) && dL > 0)
				{
					int nBeamType;
					// slope
					if (!vxSeg.isParallelTo(vx))
					{
						vxSeg.vis(ls.ptMid(),4);
						dW = dWidthSlope;
						nBeamType = 80;// rising beam
					}
					// bottom
					else if (abs(vy.dotProduct(ls.ptMid()-ptOrg))<dWidthBottom)	
					{
						vxSeg.vis(ls.ptMid(),1);			
						dW = dWidthBottom;
						nBeamType = 25;// bottom plate
					}
					// top
					else
					{
						ls.vis(3);
						vxSeg.vis(ls.ptMid(),2);
						dW = dWidthTop;
						nBeamType = 24;// top plate
	
						// exceptional condition for top detail, if top plate is selected
						//if(dWidthPlate>0) ls.transformBy(-vy*dWidthPlate);
					}					
					
					if (dL>0 && dW>0 && dH>0)
					{
						int n=1;
						//if(dWidthPlate>0 && nBeamType ==24)
						//	n=2;
						
						for (int b=0;b<n;b++)
						{
							plShape.createRectangle(LineSeg(ptRef, ptRef+vx*dW-vy*dH),vx,vy);
							cs.setToAlignCoordSys(ptRef, vx,vy,vz, ls.ptMid(),vySeg,vzSeg,vxSeg);	
							plShape.transformBy(cs);
							if (_bOnDebug)
							{
								bdStud = Body(plShape,vxSeg*dL,0);
								dp.draw(bdStud);
							}
							else
							{
								bmNew.dbCreate(ls.ptMid(),vxSeg,vySeg,vzSeg,dL,dW,dH,0,1,nFlip);
								bmNew.setMaterial(sMat);
								bmNew.setGrade(sGrade);
								bmNew.setColor(nMyColor);
								bmNew.setType(nBeamType);
								bmNew.assignToElementGroup(el,true,nZones[i],'Z');
								bmHor.append(bmNew);
								
								// add static cuts
								if (nBeamType == 80)
								{
									bmNew.addToolStatic(Cut(pt1,Vector3d(pt1-pt2).crossProduct(vy).crossProduct(-vy)),1);	
									bmNew.addToolStatic(Cut(pt2,Vector3d(pt2-pt1).crossProduct(vy).crossProduct(-vy)),1);							
								}
								_Beam.append(bmNew);
							}
							// if a top plate needs to be created relocate the ls
							//if(n==2)
							//{
							//	ls.transformBy(vy*dWidthPlate + vx *(dOverhangRight-dOverhangLeft)/2);
							//	dL+=dOverhangRight+dOverhangLeft;
							//	dW = dWidthPlate;
							//	nBeamType =1;
							//}
							
							
						}
					}// end valid section
				}
			}// next j ptEnvelope
		
		// the vertical offset
			double dDVertical = dWidthBottom+dWidthTop;//+dWidthPlate;
		
		// create beams left and right	
			// set the display and beam color
			nMyColor =nColor;// 96;
			dp.color(nMyColor);	
			// initialize left
			dW = dWidthLeft;	
			int nDirLR=1;
			
			Point3d ptLR[]={pt1,pt2};
			if (vx.dotProduct(pt2-pt1)<0)
				ptLR.swap(0,1);
			for (int j=0;j<ptLR.length();j++)
			{
				ptLR[j].vis(j);
				plShape.createRectangle(LineSeg(ptRef, ptRef+vx*dW+vy*dH),vx,vy);
				cs.setToAlignCoordSys(ptRef, vx,vy,vz, ptLR[j],nDirLR*vx,ez.vecZ(),vx.crossProduct(ez.vecZ()));	
				plShape.transformBy(cs);
				plShape.vis(1);
				
				
				ptIns= Line(ez.ptOrg(),vx).closestPointTo(ptLR[j])+vy*dWidthBottom;
				ptInt = plEnvelope.intersectPoints(Plane(ptIns,vx));
				if (ptInt.length()>0)
					dL = abs(vy.dotProduct(ptInt[0]-ptInt[ptInt.length()-1]))-dDVertical ;			
				if (_bOnDebug)
				{
					bdStud = Body(plShape,vy*dL,1);
					bdStud.transformBy(vy*dWidthBottom);
					dp.draw(bdStud);
				}			
				else if (dL>0 && dW>0 && dH>0)
				{
					bmNew.dbCreate(ptIns,vy,vz,vx,dL,dH,dW,1,nFlip,nDirLR);
					bmNew.setMaterial(sMat);
					bmNew.setGrade(sGrade);
					bmNew.setColor(nMyColor);
					bmNew.assignToElementGroup(el,true,nZones[i],'Z');	
					bmVer.append(bmNew);			
					//bmNew.setType(nBeamType);
					// stretch dynamic
					bmT = bmNew.filterBeamsTConnection(bmHor, U(200),true);
					for (int b=0;b<bmT.length();b++)
						bmNew.stretchDynamicTo(bmT[b]);
					_Beam.append(bmNew);		
				}			
				nDirLR*=-1;
			}// end create beams left and right
			
		// create opening beams
			for (int r=0;r<plOpenings.length();r++)
			{
				Beam bmKing[0];
				plOpenings[r].projectPointsToPlane(Plane(ptRef,ez.vecZ()),ez.vecZ());
				PlaneProfile ppOpening(plOpenings[r]);
				Point3d ptOp[] = plOpenings[r].vertexPoints(false);
				if (ptOp.length()<4)
					continue;
	
			// do left and right
				Point3d ptOpSorted[0];		
				ptOpSorted=lnRef.orderPoints(ptOp);
				// initialize left
				dW = dWidthKing;	
				int nDirOpLR=-1;
				Point3d ptOpRef = ptOpSorted[0];
				double dGapOp = 0;//dGapLeft;
				for (int j=0;j<2;j++)
				{
					//plShape = plBox;
					ptIns= lnRef.closestPointTo(ptOpRef)+vy*dWidthBottom;//+nDirOpLR*vx*dGapOp
					//cs.setToAlignCoordSys(ptRef, vx,vy,vz, ptIns,nDirOpLR*vx*dW,vy,vz*dH);
					
					plShape.createRectangle(LineSeg(ptRef, ptRef+vx*dW+vy*dH),vx,vy);
					cs.setToAlignCoordSys(ptRef, vx,vy,vz, ptIns,nDirOpLR*vx,ez.vecZ(),vx.crossProduct(ez.vecZ()));	
					plShape.transformBy(cs);//plShape.vis(3);		
					// length at location
					ptInt = plEnvelope.intersectPoints(Plane(ptIns,vx));
					if (ptInt.length()>0)
						dL = abs(vy.dotProduct(ptInt[0]-ptInt[ptInt.length()-1]))-dDVertical ;	
					bdStud = Body(plShape,vy*dL,1);	
					if (bdStud.hasIntersection(bdKing))
					{
						// initialize right
						nDirOpLR*=-1;
						ptOpRef = ptOpSorted[ptOpSorted.length()-1];
						//dGapOp = dGapRight;
						continue;
					}
					bdKing.addPart(bdStud);
					
					if (_bOnDebug)
					{
						bdStud = Body(plShape,vy*dL,1);
						//bdStud.vis(3);
					}
					else if (dL>0 && dW>0 && dH>0)
					{
						bmNew.dbCreate(ptIns,vy,vz,-vx,dL,dH,dW,1,nFlip,-nDirOpLR);// width / height swapped
						bmNew.setMaterial(sMat);
						bmNew.setGrade(sGrade);
						bmNew.setColor(nColor);//20);
						bmNew.assignToElementGroup(el,true,nZones[i],'Z');	
						_Beam.append(bmNew);
						bmVer.append(bmNew);									
						//bmNew.setType(nBeamType);
						// stretch dynamic
						bmT = bmNew.filterBeamsTConnection(bmHor, dSnap,true);
						for (int b=0;b<bmT.length();b++)
							bmNew.stretchDynamicTo(bmT[b]);	
						bmKing.append(bmNew);	
					}
					// initialize right
					nDirOpLR=1;
					ptOpRef = ptOpSorted[ptOpSorted.length()-1];
					//dGapOp = dGapRight;
				}
	
			// do window/door beams bottom, top and slope
				LineSeg lsOp[0];
				for (int j=0;j<ptOp.length()-1;j++)
				{
					Vector3d vxSeg, vySeg, vzSeg;
					Point3d ptOp1,ptOp2;
					ptOp1 = ptOp[j+1] + vz*vz.dotProduct(ptRef-ptOp[j+1]);
					ptOp2 = ptOp[j] + vz*vz.dotProduct(ptRef-ptOp[j]);
					LineSeg ls(ptOp1,ptOp2);
					vxSeg = ls.ptStart()-ls.ptEnd();
					dL = vxSeg.length();
					vxSeg.normalize();
					vySeg = vxSeg.crossProduct(vz);
					vzSeg = vxSeg.crossProduct(vySeg);
					// test dir
					if (PlaneProfile(plOpenings[r]).pointInProfile(ls.ptMid()+vySeg*U(1)) != _kPointOutsideProfile)
						vySeg*=-1;
					vxSeg.vis(ls.ptMid(),1);
					vySeg.vis(ls.ptMid(),j);
					dW = dWidthHeader;
					
					double dGap,dEdgeDistMin;
					//dGap = dGapTop;
					dEdgeDistMin = dWidthTop+dWidthHeader;
					if (vySeg.dotProduct(vy)<0)
					{
						dW = dWidthSill;
						//dGap = dGapBottom;
						dEdgeDistMin = dWidthBottom+dWidthSill;
					}
					
					if (!vxSeg.isParallelTo(vy) 
						&& dL>0 && dW>0 && dH>0)
					{
						plShape.createRectangle(LineSeg(ptRef, ptRef+vx*dW+vy*dH),vx,vy);
						cs.setToAlignCoordSys(ptRef, vx,vy,vz, (ptOp1+ptOp2)/2,vySeg,vzSeg,vxSeg);
						plShape.transformBy(cs);		plShape.vis(5);
						
						ptIns= ls.ptMid();//+vySeg*dGap;
						
						ptInt = plEnvelope.intersectPoints(Plane(ptIns,vxSeg));
						ptInt =Line(ptIns,-vySeg).orderPoints(ptInt);
						double dEdgeDist;
						
						if (ptInt.length()>0)
							dEdgeDist=vySeg.dotProduct(ptInt[0]-ptIns);
	
						if (_bOnDebug)
						{
							//cs.setToAlignCoordSys(ptRef, vx,vy,vz, ptIns,vySeg*dW,vxSeg,-vzSeg*dH);
							//plShape .transformBy(cs);
							//plShape .vis(5);
							bdHeader=Body(plShape,vxSeg*dL,0);
							bdHeader.vis(1);
						}
						else if(dEdgeDist>dEdgeDistMin)
						{
							bmNew.dbCreate(ptIns,vxSeg,vySeg,vzSeg,dL,dW,dH,0,1,nFlip);
							bmNew.setMaterial(sMat);
							bmNew.setGrade(sGrade);
							bmNew.setColor(nColor);//150);
							bmNew.assignToElementGroup(el,true,nZones[i],'Z');	
							bmOp.append(bmNew);	
							_Beam.append(bmNew);
							// append vertical cut if vxSeg not hoizontal			
							if (!vxSeg.isParallelTo(vx))
							{
								bmNew.addToolStatic(Cut(ptOp1,Vector3d(ptOp1-ptOp2).crossProduct(vy).crossProduct(-vy)),1);	
								bmNew.addToolStatic(Cut(ptOp2,Vector3d(ptOp2-ptOp1).crossProduct(vy).crossProduct(-vy)),1);	
							}
							// stretch dynamic
							//dSnap = U(200);//dGapLeft;
							//if (dSnap < dGapRight) dSnap=dGapRight;
							bmT = bmNew.filterBeamsTConnection(bmVer, dSnap,true);
							for (int b=0;b<bmT.length();b++)
								bmNew.stretchDynamicTo(bmT[b]);
							//bmNew.setType(nBeamType);
						}			
					}
				}
			}// next r plOp	
			
		// distribute studs
			double dMaxL,dDistrOffset;
			int nQty ;
			
			if(nDistribution == 0)// even
			{	
				dMaxL = abs(vx.dotProduct(pt1-pt2))-dWidthLeft-dWidthRight+dWidthStud;	
				nQty = dMaxL /dDistribution+1;
				dDistrOffset = (dMaxL)/(nQty);
			}
			else// fixed
			{
				dMaxL = abs(vx.dotProduct(pt1-pt2))-dWidthLeft-dWidthRight+dWidthStud;
				nQty = dMaxL /dDistribution+1;
				dDistrOffset = dDistribution;
				if (nQty==1) nQty=2;
			}
			Point3d ptStud = lnRef.closestPointTo(ptLR[0])+vx*(dWidthLeft-.5*dWidthStud)+vy*dWidthBottom;
			plShape.createRectangle(LineSeg(ptRef, ptRef+vx*dWidthStud+vy*dH),vx,vy);
			cs.setToAlignCoordSys(ptRef, vx,vy,vz, ptStud-vx*.5*dWidthStud,vx,ez.vecZ(),vy);
			plShape.transformBy(cs);
			for (int j=0;j<nQty-1;j++)
			{
				ptStud.transformBy(vx*dDistrOffset);
				plShape.transformBy(vx*dDistrOffset);
				//plShape.vis(3);
				//ptStud.vis(j);
				// length at location
				ptInt = plEnvelope.intersectPoints(Plane(ptStud,vx));
				if (ptInt.length()>0)
					dL = abs(vy.dotProduct(ptInt[0]-ptInt[ptInt.length()-1]))-dDVertical ;	
				bdStud = Body(plShape,vy*dL,1);
				bdStud.subPart(bdOpSub);
				
				if (bdKing.hasIntersection(bdStud))
					continue;
					
				if (_bOnDebug)
				{
					bdStud.vis(40);
					
				}
				else
				{	
					// extract the single rings
					PlaneProfile ppStud = bdStud.shadowProfile(Plane(ptRef,vz));
					plRings= ppStud.allRings();
					bIsOp=ppStud.ringIsOpening();
					for (int r=0;r<plRings.length();r++)
					{
						if (plRings[r].area() > dEps*dEps && !bIsOp[r])
						{
							LineSeg ls= PlaneProfile(plRings[r]).extentInDir(vy);
							dL = abs(vy.dotProduct(ls.ptStart()-ls.ptEnd()));
							dW = abs(vx.dotProduct(ls.ptStart()-ls.ptEnd()));
							dH = dThickness;
							if (dL>dEps&&dW>0&&dH>0)
							{
								bmNew.dbCreate(ls.ptMid(),vy,vx,vz,dL,dW,dH,0,0,nFlip);
								bmNew.setMaterial(sMat);
								bmNew.setGrade(sGrade);
								bmNew.setColor(nColor);//40);
								bmNew.assignToElementGroup(el,true,nZones[i],'Z');	
								_Beam.append(bmNew);
								bmVer.append(bmNew);				
								//bmNew.setType(nBeamType);
								// stretch dynamic
								bmT=bmHor;
								bmT.append(bmOp);
								bmT = bmNew.filterBeamsTConnection(bmT, dSnap,true);
								for (int b=0;b<bmT.length();b++)
									bmNew.stretchDynamicTo(bmT[b]);	
							}
						}	
					}// next r
				}	
			}// end distribute studs														
		}
	// end build frame construction________________________________________________________________________________________________________	
		
	// trigger 2 build zone construction___________________________________________________________________________________________________
		if (nConstructionMode==2 || nConstructionMode==3)// || (_bOnDebug && i!=0))
		{
			int nProfile = sArProfile.find(sArProfiles[i-1]);
			double dX, dY, dZ;
			dX = Vector3d(pt1-pt2).length();
			dY =dArVisHeights[i-1];
			dZ = dArThicknessZones[i-1];
			if (dX>0&&dY>0&&dZ>0 && dY>dArGapBetweens[i-1])
			{
				/*int g = (i+1)*2-1;
				reportNotice("\ngrip "+(g-1));
				Point3d ptBox = (_PtG[g-1]+_PtG[g])/2;
				ptBox.vis(z-1);*/
				Body bdBox((pt1+pt2)/2+vy*dArOffsetBottomZones[i-1],vx,vx.crossProduct(ez.vecZ()),ez.vecZ(),dX,dY, dZ,0,-nFlip,1);					
				//bdBox.vis(3);
				while (bdBox.hasIntersection(bdAdd))
				{
					Body bdThis = bdBox;
					bdThis.intersectWith(bdAdd);
					bdThis.vis(i-1);
					GenBeam gb;
					
					Body bdAr[] = bdThis.decomposeIntoLumps();
					for (int l=0; l<bdAr.length(); l++)
					{
						// create as sheet
						if (nProfile==0 && !_bOnDebug)
						{
							PlaneProfile ppSh = bdAr[l].shadowProfile(Plane(ez.ptOrg(),ez.vecZ()));
							Sheet sh;
							sh.dbCreate(ppSh,dZ,1);
							sh.assignToElementGroup(el,true,nZones[i],'Z');
							sh.setMaterial(sArMatZones[i-1]);
							sh.setGrade(sArGradeZones[i-1]);
							sh.setColor(nArColorZones[i-1]);
							_Sheet.append(sh);								
						}
						// create as beam
						else if (!_bOnDebug)
						{
							Beam bm;
							bm.dbCreate(bdAr[l],vx,ez.vecZ(),vx.crossProduct(ez.vecZ()));
							bm.setExtrProfile(sProfile);
							bm.assignToElementGroup(el,true,nZones[i],'Z');
							bm.setMaterial(sArMatZones[i-1]);
							bm.setGrade(sArGradeZones[i-1]);
							bm.setColor(nArColorZones[i-1]);
							_Beam.append(bm);
							// move and add static cut for half logs
							if (bm.dD(vy)>bdAr[l].lengthInDirection(vy))
							{
								bm.transformBy(vy * .5*(bm.dD(vy)-bdAr[l].lengthInDirection(vy)));
								Point3d pt = bm.ptCen()-vy*(.5*bm.dD(vy)-bdAr[l].lengthInDirection(vy));
								bm.addToolStatic(Cut(pt,vy),0);	
							}
						}
					}				
					bdBox.transformBy(vy*(dY+dArGapBetweens[i-1]));
				}// do while
			}// valid dX/dY/dZ	
		}
	// end build zone construction________________________________________________________________________________________________________	

	// show preview
		int bShow=true;
		
		for (int b=0; b<_Beam.length(); b++)
			if (_Beam[b].myZoneIndex() == nZones[i])
			{
				bShow=false;
				break;	
			}
		for (int b=0; b<_Sheet.length(); b++)
			if (_Sheet[b].myZoneIndex() == nZones[i])
			{
				bShow=false;
				break;	
			}
		_Map.setInt("preview"+nZones[i],bShow);	
		if (bShow)
		{
			if (i>0)
				dp.color(nArColorZones[i-1]);	
			dp.draw(bdAdd);	
		}	
				
	}// next i zone
}// end mode
		

#End
#BeginThumbnail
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
BBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`__V2B@
`


#End
