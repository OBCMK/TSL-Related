#Version 8
#BeginDescription
/// Version 1.7   th@hsbCAD.de   20.08.2010
/// Zone 0 will now control the area where jacks under/above openings will be created. Use the grips to influence
/// this hatched area
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 6
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// Each Construction Directives defines an area where the sheeting of a particular zone
/// needs to be cut respectively where no studs will be placed. As default value it will 
/// take the contour of the opening.
/// For the all sheeting zones hsbCAD will not generate any sheeting within this area.
/// The entire area of the element is defined between the two extreme grips seen in element X-Direction.
/// hsbCAD will calculate this zone as defined by the wall style if a construction directive
/// of a particular zone is deleted.
/// </summary>

/// <insert Lang=de>
/// Select a set of openings
/// </insert>

/// History
/// Version 1.7   th@hsbCAD.de   20.08.2010
/// Zone 0 will now control the area where jacks under/above openings will be created. Use the grips to influence
/// this hatched area
/// Version 1.6   th@hsbCAD.de   20.08.2010
/// Grip behaviour changed: the grips are located now at the center of each segment and will stretch
/// the contour as a sheeting edge
/// New Property 'Edge Offset' applies offset on all edges and for round or spline shapes
/// Version 1.5   th@hsbCAD.de   17.08.2010
/// Tolerance for sheetings added
/// Version 1.4   th@hsbCAD.de   10.08.2010
/// New custom command "Add/Remove Genbeam"
///   - it is now possible to extend the area where the standard generate construction will not 
///     place any sheets/beams by selecting a genbeam. If the area seen in the element z-direction intersects
///     the polyline of the zone definition (based on the grips) the area of the sheet will be added
///   - the method will pick up the gap value of the current zone to merge adjacent entities to one area
/// Version 1.3   th@hsbCAD.de   10.08.2010
/// TSL renamed, all TSL's of this group abbreviate DynamciAssembly by DA
/// Version 1.2   th@hsbCAD   04.08.2010
/// Zone 0 removed
/// Display property added
/// Version 1.0   th@hsbCAD   21.07.2010
/// initial


// basics and props
	U(1,"mm");
	double dEps = U(.1);

	int nDebug = false;

	int nArZone[] = {-5,-4,-3,-2,-1,1,2,3,4,5};
	PropInt nZone(0, nArZone, T("|Zone|"));
	PropDouble dAllOffset(0, 0, T("|Edge Offset|"));
	String sArDisplay[] = {T("|Definition Visibility|"),T("|Hidden|")};
	PropString sDisplay(0,sArDisplay,T("|Display|")); 

// declare the tsl props
	TslInst tslNew;
	Vector3d vUcsX = _XW;
	Vector3d vUcsY = _YW;
	GenBeam gbAr[0];
	Entity entAr[0];
	Point3d ptAr[0];
	int nArProps[0];
	double dArProps[0];
	String sArProps[0];
	Map mapTsl;
	String sScriptname = scriptName();
	
		
// on insert
	if (_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }
		
	// prompt for reference selection
		PrEntity ssRef(T("|Select Openings)|"), Opening());
		Entity entsRef[0];
		if (ssRef.go())
			entsRef = ssRef.set();
		
		for (int e=0;e<entsRef .length();e++)
		{
			entAr.setLength(0);
			entAr.append(entsRef[e]);
			ptAr.setLength(0);
			ptAr.append(entsRef[e].coordSys().ptOrg());
			
			for (int z=0;z<nArZone.length();z++)
			{
				nArProps.setLength(0);
				nArProps.append(nArZone[z]);
				tslNew.dbCreate(sScriptname, vUcsX,vUcsY,gbAr, entAr, ptAr, 
					nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance		
			}			
		}
		eraseInstance();
		return;
	}	
//end on insert____________________________________________________________________________________________________________________________________________
// ________________________________________________________________________________________________________________________________________________________
	
	
// standard
	Opening op;

	if (_Entity.length()<1 || !_Entity[0].bIsKindOf(Opening()))
	{
		eraseInstance();
		return;				
	}	
	else
	{
		Entity ent = _Entity[0];
		op = (Opening)ent;
		setDependencyOnEntity(_Entity[0]);
	}
	
	Vector3d vx,vy,vz;
	vx = op.coordSys().vecX();
	vy = op.coordSys().vecY();
	vz = op.coordSys().vecZ();

	vx.vis(op.coordSys().ptOrg(),1);
	vy.vis(op.coordSys().ptOrg(),3);
	vz.vis(op.coordSys().ptOrg(),150);
	
// valdiate element
	Element elOp;
	elOp = op.element();
	if (!elOp .bIsValid() || !elOp .bIsKindOf(ElementWallSF()))
	{
		eraseInstance();
		return;				
	}	
	ElementWallSF el = (ElementWallSF)elOp;	
	setExecutionLoops(2);
	assignToElementGroup(el,TRUE,0,'E');

	
// the zone pline and profile
	PLine plZone = op.plShape();
	PlaneProfile ppZone(plZone);
	ppZone.shrink(-dAllOffset);
	
// apply overall offset
// extract the zone contour as being the biggest ring of the planeprofile
	PLine plRings[] = ppZone.allRings();
	int bIsOp[] = ppZone.ringIsOpening();
	for (int r=0;r<plRings.length();r++)
		if(!bIsOp[r] && plRings[r].area()>plZone.area())
			plZone = plRings[r];		
	
	
	Point3d pt[] =plZone.vertexPoints(true);
	Point3d ptMid;
	ptMid.setToAverage(pt);
	if (_bOnDbCreated)_Pt0 = ptMid;
	
// Display
	Display dp(252);
	dp.textHeight(U(20));

	if (nZone==0)dp.color(32);
	else dp.color(el.zone(nZone).color());

// declare / get the map of segments
	Map mapSegments = _Map.getMap("Segment[]");	

// collect each segment
	LineSeg lsEdge[0];
	CoordSys csEdge[0];		
	int bSetGrips;
	if (_PtG.length()<pt.length())
	{
		bSetGrips=true;
		_PtG.setLength(0);
		mapSegments = Map();
	}
	for (int p=0;p<pt.length();p++)
	{
		int a,b;
		a = p;
		b = p+1;
		if (p==pt.length()-1)b=0;

		LineSeg ls (pt[a],pt[b]);
		lsEdge.append(ls);
		
		Vector3d vxEdge = lsEdge[p].ptEnd()-lsEdge[p].ptStart();
		vxEdge.normalize();		
		Vector3d vyEdge = vxEdge.crossProduct(vz);	
		vyEdge.normalize();		
		// test dir
		if (PlaneProfile(plZone).pointInProfile(lsEdge[p].ptMid()+vyEdge *dEps)==_kPointInProfile)
			vyEdge *=-1;
		vyEdge.vis(lsEdge[p].ptMid(),p);

		if (bSetGrips)_PtG.append(ls.ptMid());
		csEdge.append(CoordSys(lsEdge[p].ptMid(),vxEdge,vyEdge,vxEdge.crossProduct(vyEdge)));		
	}
	
// declare and initialize the offset values
	double dArCurrentOffset[0];	
	for (int p=0;p<_PtG.length();p++)
	{
		Vector3d vx=csEdge[p].vecX(),vy=csEdge[p].vecY(), vz =csEdge[p].vecZ();
		_PtG[p] =_PtG[p]-vx*vx.dotProduct(_PtG[p]-lsEdge[p].ptMid())-vz*vz.dotProduct(_PtG[p]-lsEdge[p].ptMid());
		double d = vy.dotProduct(_PtG[p]-lsEdge[p].ptMid());
		dArCurrentOffset.append(d);
		if (bSetGrips || !_Map.hasMap("Segment[]"))
		{
			Map mapSegment;
			mapSegment.setDouble("OffsetY",d);
			mapSegment.setInt("Index",p);
			mapSegments.appendMap("Segment",mapSegment);		
		}	
	}
	
// modify map if grip is moved
	if (_kNameLastChangedProp.find("_PtG",0)>-1)
	{
		mapSegments=Map();
		for (int p=0;p<_PtG.length();p++)
		{
			Vector3d vx=csEdge[p].vecX(),vy=csEdge[p].vecY(), vz =csEdge[p].vecZ();
			_PtG[p] =_PtG[p]-vx*vx.dotProduct(_PtG[p]-lsEdge[p].ptMid())-vz*vz.dotProduct(_PtG[p]-lsEdge[p].ptMid());
			double d = vy.dotProduct(_PtG[p]-lsEdge[p].ptMid());
			Map mapSegment;
			mapSegment.setDouble("OffsetY",d);
			mapSegment.setInt("Index",p);
			mapSegments.appendMap("Segment",mapSegment);		
		}			
	}	

// store segment values
	_Map.setMap("Segment[]",mapSegments);	

// control grip location by a potential map entry. 
//this will control the shape and the location of the pline which is used to define no sheet area	
	for (int i=0;i<mapSegments.length();i++)
	{
		Map mapSegment = mapSegments.getMap(i);
		double dOffset = mapSegment.getDouble("OffsetY");
		int p = mapSegment.getInt("Index");
		if (p>=csEdge.length() || p>=_PtG.length()) continue;	
		Vector3d vx=csEdge[p].vecX(),vy=csEdge[p].vecY(), vz =csEdge[p].vecZ();
		Point3d ptM=lsEdge[p].ptMid();
		
		if (abs(vy.dotProduct(_PtG[p]-ptM))>dEps)
			_PtG[p] = ptM+vy*dOffset;
	}

	
// stretch to grip
	Point3d pnts[] = ppZone.getGripEdgeMidPoints();
	
// loop all edges
	for (int i=0;i<_PtG.length();i++)
	{
	// determine which point is closest to _PtG[i]
		int nInd = -1;
		double dDistMin = 0;
		for (int p=0; p<pnts.length(); p++) 
		{
			Point3d pt = pnts[p];
			pt.vis();
			double dDist = Vector3d(_PtG[i]-pt).length();
			if (p==0 || dDist<dDistMin)
			{
				dDistMin = dDist;
				nInd = p;
			}
		}
		double dMove = csEdge[i].vecY().dotProduct(_PtG[i]-pnts[nInd]);
		if (abs(dMove>dEps))
		ppZone.moveGripEdgeMidPointAt(nInd, csEdge[i].vecY()*dMove);
	}


// add triggers
	String sTrigger[] =  {T("|Add/Remove GenBeam|")};
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);	
		

// trigger 0: add/remove
	if (_bOnRecalc && _kExecuteKey==sTrigger[0])
	{
		Entity ents[0];
		// selection new/remove entities	
		PrEntity ssE(T("Select GenBeams to add(remove)"), GenBeam());
  		if (ssE.go())
	    	ents=ssE.set();
	
		for (int e=0;e<ents.length();e++)
		{
			GenBeam gb = (GenBeam)ents[e];
			
			int n = _GenBeam.find(gb);
			if (n<0)
			{
				_GenBeam.append(gb);
				
			}
			else
			{
				_GenBeam.removeAt(n);
			}
		}
	}// end trigger add/remove

// append selected genbeam shapes to the zone contour
	double dGap = el.zone(nZone).dVar("gap")+dEps;
	PlaneProfile ppShadow,ppTemp;
	for (int i=0;i<_GenBeam.length();i++)
	{
	// in zone 0 we do not want any sheet or dummy to retrieve a valid area for the cripples	
		if (_GenBeam[i].bIsDummy() || (nZone==0 && !_GenBeam[i].bIsKindOf(Beam())))continue;
		PlaneProfile pp = _GenBeam[i].realBody().shadowProfile(Plane(_Pt0,vz));	
		pp.shrink(-dGap);
		if (ppShadow.area()<pow(dEps,2))
			ppShadow=pp;
		else
			ppShadow.unionWith(pp);
	}

// manipulate for sheeting zones
	if (nZone!=0)
	{
		ppTemp = ppShadow;
		ppTemp.intersectWith(ppZone);
		ppShadow.shrink(dGap);	
		if (ppTemp.area()>pow(dEps,2))
			ppZone.unionWith(ppShadow);
		ppZone.vis(1);
	}	
		
// extract the zone contour as being the biggest ring of the planeprofile
	plRings = ppZone.allRings();
	bIsOp = ppZone.ringIsOpening();
	for (int r=0;r<plRings.length();r++)
		if(!bIsOp[r] && plRings[r].area()>plZone.area())
			plZone = plRings[r];

// construction directives
	PlaneProfile ppAreaStud(CoordSys(_Pt0,vx,vy,vz));
	if (nZone==0)
	{
		plZone.vis(3);
		LineSeg lsShadow = ppShadow.extentInDir(vx);

	// get an oversized rectangle
		PLine plRec(vz);
		plRec.createRectangle(lsShadow,vx,vy);
		CoordSys csStretch;
		csStretch.setToAlignCoordSys(lsShadow.ptMid(),vx,vy,vz,lsShadow.ptMid(),vx,vy*3,vz);
		plRec.transformBy(csStretch);

	// compute the area where cripples can be placed
		ppAreaStud =PlaneProfile(plRec);

		PlaneProfile pp;
		plRec.createRectangle(ppShadow.extentInDir(vx),vx,vy);
		pp = PlaneProfile(plRec);
		ppAreaStud.intersectWith(PlaneProfile(el.plEnvelope()));
		ppAreaStud.vis(2);		
		ppAreaStud.intersectWith(pp);
		ppAreaStud.subtractProfile(ppShadow);
		pp = PlaneProfile(plZone);
		pp.shrink(-dEps);
		ppAreaStud.subtractProfile(pp);


	// extract area stud plines
		PLine plRings[] = ppAreaStud.allRings();
		int bIsOp[] = ppAreaStud.ringIsOpening();
		for (int r=0;r<plRings.length();r++)
			if(!bIsOp[r])
				el.setAreaStud(plRings[r]);

	}
	else
	{
		if (plZone.area()>pow(dEps,2))
			el.setAreaNoSheet(nZone,plZone);
		el.setOpeningOverwrite(op,nZone);
	}

// draw	
	if (sArDisplay.find(sDisplay)==0)
	{
		dp.draw(ppZone);		
		dp.draw(T("|Zone|") + " " + nZone,ptMid, vx,vy,0,3*nZone,_kDeviceX);	
		
		if (nZone ==0)
		{
			String hatchPattern = "ANSI31";
			if (_HatchPatterns.find(hatchPattern)<0 && _HatchPatterns.length()>0)
				hatchPattern = _HatchPatterns[0];
			Hatch hatch(hatchPattern ,U(100));
			dp.draw(ppAreaStud,hatch);
		}	
	}
	
	
		
	
	



#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0$`:P!K``#_VP!#``@&!@<&!0@'!P<)"0@*#!0-#`L+
M#!D2$P\4'1H?'AT:'!P@)"XG("(L(QP<*#<I+#`Q-#0T'R<Y/3@R/"XS-#+_
MVP!#`0D)"0P+#!@-#1@R(1PA,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R
M,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C+_P``1"`$L`9`#`2(``A$!`Q$!_\0`
M'P```04!`0$!`0$```````````$"`P0%!@<("0H+_\0`M1```@$#`P($`P4%
M!`0```%]`0(#``01!1(A,4$&$U%A!R)Q%#*!D:$((T*QP152T?`D,V)R@@D*
M%A<8&1HE)B<H*2HT-38W.#DZ0T1%1D=(24I35%565UA96F-D969G:&EJ<W1U
M=G=X>7J#A(6&AXB)BI*3E)66EYB9FJ*CI*6FIZBIJK*SM+6VM[BYNL+#Q,7&
MQ\C)RM+3U-76U]C9VN'BX^3EYN?HZ>KQ\O/T]?;W^/GZ_\0`'P$``P$!`0$!
M`0$!`0````````$"`P0%!@<("0H+_\0`M1$``@$"!`0#!`<%!`0``0)W``$"
M`Q$$!2$Q!A)!40=A<1,B,H$(%$*1H;'!"2,S4O`58G+1"A8D-.$E\1<8&1HF
M)R@I*C4V-S@Y.D-$149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@H.$
MA8:'B(F*DI.4E9:7F)F:HJ.DI::GJ*FJLK.TM;:WN+FZPL/$Q<;'R,G*TM/4
MU=;7V-G:XN/DY>;GZ.GJ\O/T]?;W^/GZ_]H`#`,!``(1`Q$`/P#W^BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBFEE7JP'U-`#J*:K*PRI!'L:=0
M`4444`%%%%`!1110`4444`%%%%`!1156ZU*RL03=744(`S\[8H`M45C1>*]`
MF@DGCU:U>*-BCLL@(!`!QQ]16=<?$?PC:,5EURV4CZ_X4`=517)V7Q*\(:@L
MK6VMVKB+&[+;<9SCKCT-3_\`"?\`AC_H+VW_`'V/\:`.EHK*TSQ'I6L%_L%Y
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
MMX%TF;1_#,,-PFR9B689''/'2@#-B^%^B1S,[-*Z;B50GH/3-='I7A_3=''^
MAVRHW]X\G\ZU:*`$`"C```]J6BB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`X#QUX0%\LFHV<3?:`O(7OCVKR@R/$Y1P593@@CI7TKVKEO$/@;
M3-9BGE2(1794[&7@;NV0*`/&/M'O3&G/K6U>>`O$-I(0MD\J#^)",52/A'7P
M,G390!U)(&/UH`S'E/K4!))KH=.\$:[J:[HK0H/64[/YUWGA[X8P6>)=5=9Y
M.R)T'^-`&%\-/#OVR];4;B$^5$,(3TS7L`P.*KV5E;Z?:);6T82-!@`"K-`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%
M%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%
M%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110!__9
`

#End
