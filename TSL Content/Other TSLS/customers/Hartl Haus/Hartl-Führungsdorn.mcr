#Version 7
#BeginDescription
fügt an einem oder mehreren Wandelementen Führungsdorne ein

Version 1.0   14.03.2007   th@hsbCAD.de / yves.suter@hartlhaus.at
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
// // ########################################################################
// Script			:  
// Description	: 
// Author		: 
// Date			: 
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
	//PropInt nXX(0, 0, T("Int"));
	//PropDouble dXX(0, 0, T("Double"));
	PropString sFree(0, sArNY, T("Allow free positioning"));	
	
	
// on insert
	if (_bOnInsert){

		// selection of element		
		PrEntity ssEl(T("Select Element(s)"), ElementWallSF());
		Element el[0];
  		if (ssEl.go())
    		el = ssEl.elementSet();

	// declare tsl props
		TslInst tsl;	
		Vector3d vecUcsX = _XW;
		Vector3d vecUcsY = _YW;
		Beam lstBeams[0];
		Entity lstEnts[1];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];	
		Point3d lstPoints[0];
		
		lstPropString.append(sArNY[0]);
			
		for (int i = 0; i < el.length(); i++)
		{
			lstEnts[0] = el[i];
			tsl.dbCreate(scriptName(), vecUcsX,vecUcsY,lstBeams, lstEnts, lstPoints, 
				lstPropInt, lstPropDouble, lstPropString); // create new instance	
			
		}		
		eraseInstance();
		return;
	}	
//end on insert________________________________________________________________________________


// ints
	int nFree = sArNY.find(sFree);

// strings
	String sContext0[] = 	{T("Disable free positioning"),T("Allow free positioning")};
	
// change map "mode" on opm change
	if (nFree)
		_Map.setString("mode", sContext0[0]);
	else
		_Map.setString("mode", sContext0[1]);	

// add triggers
	String sTrigger[] = {_Map.getString("mode")};
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);

// trigger0: Toggle positioning mode
	if (_bOnRecalc && _kExecuteKey==sTrigger[0]) 
	{
		setExecutionLoops(2);
		if (_Map.getString("mode") == sContext0[0])
			sFree.set(sArNY[0]); 

		else
			sFree.set(sArNY[1]); 
		//reportNotice("\n opm:" + sFree);
	}

	
// declare standards
	if (_Element.length() < 1)
	{
		eraseInstance();
		return;
	}

	Element el = _Element[0];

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
	
// determine wall length
	Point3d ptOL[] = el.plOutlineWall().vertexPoints(TRUE);
	ptOL = Line(ptOrg,vx).orderPoints(ptOL);
	double dWallLength;
	if (ptOL.length() > 0)
		dWallLength = vx.dotProduct(ptOL[ptOL.length()-1] - ptOL[0]);
	
// get beams
	Beam bm[] = el.beam();
	Beam bmH[] = vy.filterBeamsPerpendicularSort(bm);


// Display
	Display  dp(1);

// relevant beam
	if (bmH.length() < 1)
	{
		if (_Map.getInt("bClone") == FALSE)
		{
			_Pt0.setToAverage(ptOL);
			dp.draw(scriptName() + " " + T("appended"),_Pt0,vx,vy,0,0,_kDeviceX);	
		}
		else
		{
			Body bd(_Pt0 + vy * U(100), _Pt0 - vy * U(300), U(14));
			dp.draw(bd);		
		}	
		return;//									stop execution, no beam found	
	}
		
	Beam bmTop = bmH[bmH.length()-1];
	Beam bmRest[0];
	// 
	for(int i = 0; i <bm.length(); i++)
		if (bm[i] != bmTop)
			bmRest.append(bm[i]);

// identify protected areas
	PlaneProfile ppProtected;
	
// store in _Entity
	_Entity.append(el);	
	_Entity.append(bmTop);	
		
// filter beams which make contact to the top beam		
	Beam bmContact[] = bmTop.filterBeamsCapsuleIntersect(bmRest);
	for(int i = 0; i <bmContact.length(); i++)
	{
		_Entity.append(bmContact[i]);	
		PlaneProfile pp = bmContact[i].realBody().shadowProfile(Plane(bmTop.ptCen(),vy));
		pp.shrink(-U(16));
		if (ppProtected.area()< U(10))
			ppProtected = pp;
		else
			ppProtected.unionWith(pp);	
		
	}
	//ppProtected.vis(1);


// collect relevant protected tsl's of element
	if (_Map.getInt("bClone") == TRUE)
	{
		TslInst tslList[] = el.tslInstAttached();
		for (int t = 0; t < tslList.length(); t++)
		{
			Map mapTsl = tslList[t].map();
			PlaneProfile pp;
			if (mapTsl.hasPLine("plProtected"))
				pp = PlaneProfile(mapTsl.getPLine("plProtected"));
			if (ppProtected.area()< U(10))
				ppProtected = pp;
			else
				ppProtected.unionWith(pp);				
		}// next t
	}


// set dependencies
	for(int i = 0; i <_Entity.length(); i++)	
		setDependencyOnEntity(_Entity[i]);

	
// create planeprofile with width of 28mm and length of top beam
	PLine plValid(vy);
	LineSeg lsValid(bmTop.ptCen()- vx * 0.5 * bmTop.dL() - vz * U(14),bmTop.ptCen() + vx * 0.5 * bmTop.dL() + vz * U(14));
	plValid.createRectangle(lsValid,vx,vz);
	PlaneProfile ppValid(plValid);							//ppValid.vis(2);
	
	// declare 2 copies to subtract start and end areas
	PlaneProfile ppCopy1 = ppValid;
	PlaneProfile ppCopy2 = ppValid;	
	
	// get toatal length
	LineSeg ls = ppValid.extentInDir(vx);
	
	// transform and subtract
	ppCopy1.transformBy(vx * 7/8 * vx.dotProduct(ls.ptStart()-ls.ptEnd()));
	ppCopy2.transformBy(-vx * 7/8 * vx.dotProduct(ls.ptStart()-ls.ptEnd()));
	ppValid.subtractProfile(ppCopy1);	
	ppValid.subtractProfile(ppCopy2);
	
	// subtract protected area (derived from beams, tsl's etc)	
	ppValid.subtractProfile(ppProtected);					
	
// get lineseg of the planeprofile
	ls = ppValid.extentInDir(vx);
	
// realign _Pt0
	_Pt0 = _Pt0 - vz * vz.dotProduct( _Pt0 - ls.ptMid());		
	if (_bOnDebug) dp.draw(scriptName(),_Pt0,vx,vy,0,0,_kDeviceX);
	
// check all rings for valid size = 784mm²
	PLine plRings[] = ppValid.allRings();
	ppValid = PlaneProfile(CoordSys(bmTop.ptCen(), vx, vz, -vy));
	for(int i = 0; i <plRings.length(); i++)
		if(plRings[i].area()>= U(784))
			ppValid.joinRing(plRings[i],_kAdd);
	

	
// collect insertion points for new instances
	Point3d ptIns[0];		
	if (dWallLength >= U(2000))
	{
		ptIns.append(ls.ptStart() + vx * U(14));
		ptIns.append(ls.ptEnd() - vx * U(14));		
	}
	else
		ptIns.append(ls.ptMid());
	

// declare tsl props
	TslInst tsl;	
	Vector3d vecUcsX = vx;
	Vector3d vecUcsY = vy;
	Beam lstBeams[0];
	Entity lstEnts[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];	
	Point3d lstPoints[1];	
		
// set flag for clone	
	Map mapTsl;
	mapTsl.setInt("bClone",TRUE);
	
// clone generation	
	if (_Map.getInt("bClone") == FALSE)
	{
		lstEnts.append(el);
		for (int i = 0; i < ptIns.length(); i++)
		{
			lstPoints[0] = ptIns[i];
			tsl.dbCreate(scriptName(), vecUcsX,vecUcsY,lstBeams, lstEnts, lstPoints, 
				lstPropInt, lstPropDouble, lstPropString,TRUE, mapTsl ); // create new instance	
		}		
		// kill master
		eraseInstance();
	}
	
// this code is only for clones...
	
// create lines through rings and  collect all start/end points
	ppValid.transformBy(vy * 0.5 * bmTop.dD(vy));
	plRings = ppValid.allRings();
	LineSeg lsSnap[0];
	Point3d ptSnap1[0], ptSnap2[0];
	for(int i = 0; i <plRings.length(); i++)
	{
		PlaneProfile ppSnap(plRings[i]);
		LineSeg ls = ppSnap.extentInDir(vx);
		Point3d pt1,pt2;
		pt1 = ls.ptStart() + vx * U(14) - vz * vz.dotProduct(ls.ptStart() - ls.ptMid());
		pt2 = ls.ptEnd() - vx * U(14) - vz * vz.dotProduct(ls.ptEnd() - ls.ptMid());
		ptSnap1.append(pt1);
		ptSnap2.append(pt2);
		lsSnap.append(LineSeg(pt1,pt2));
		lsSnap[i].vis(i);	
	}
	
//
		

	
// find closest distance and snap to it if user drags _Pt0
	int nSnap;
	if (!nFree)
	{
		double dDist = U(20000);
	
		for(int i = 0; i <lsSnap.length(); i++)
		{
			if (abs(vx.dotProduct(ptSnap1[i] - _Pt0)) < dDist)
			{
				dDist = abs(vx.dotProduct(ptSnap1[i] - _Pt0));
				nSnap = i;	
			}	
			if (abs(vx.dotProduct(ptSnap2[i] - _Pt0)) < dDist)
			{
				dDist = abs(vx.dotProduct(ptSnap2[i] - _Pt0));
				nSnap = i;	
			}		
		}
		_Pt0 = lsSnap[nSnap].closestPointTo(_Pt0);	
	}	

	ppValid.vis(nSnap);

// drill beam
	Drill dr(_Pt0 + vy * U(100), _Pt0 - vy * U(300), U(14));
	bmTop.addTool(dr);
		
// draw peg
	Body bd(_Pt0 + vy * U(100), _Pt0 - vy * U(300), U(14));
	dp.draw(bd);	
	
	
	
	
	
#End
#BeginThumbnail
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
J4`*P'I0`X<#TJD`4P"@`H`*`"@`H`*`"@`H`*`"@`H`KW?\`!^-`'__9
`

#End
