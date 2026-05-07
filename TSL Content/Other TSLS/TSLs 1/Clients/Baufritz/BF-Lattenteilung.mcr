#Version 7
#BeginDescription
definiert die Lattenteilung in einem TSL-Schnitt
Version 1.4   31.10.2007   th@hsbCAD.de
   - Doppelte Latte wird nicht erzeugt, wenn Start- und Verteilungspunkt identisch sind
Version 1.3   12.10.2007   th@hsbCAD.de
Version 1.2   12.10.2007   th@hsbCAD.de
Version 1.1   19.03.2007   th@hsbCAD.de





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 4
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	String sArNY[] = { T("No"), T("Yes")};
	int nArZn[] = {-5,-4,-3,-2,-1,1,2,3,4,5};
	PropInt nZn(0, nArZn, T("Zone"));
	PropDouble dHeight(1, U(32), T("Height"));
	PropDouble dWidth(0, U(56), T("Width"));
	PropDouble dModule(2, U(433), T("Module"));
	//PropString sXX(0, "hsbCAD", T("String"));	

	PropInt nColor(1, 1, T("Color of lath"));	
	PropString sGrade(0, "", T("Grade"));		
	PropString sMat(1, "", T("Material"));		
	PropString sName(2, "", T("Name"));
	PropString sLab(3, "", T("Label"));	
	PropString sSub(4, "", T("Sublabel"));	
	PropString sInfo(5, "", T("Information"));	
	
// on insert
	if (_bOnInsert){
		showDialogOnce();
		// selection of element		
		PrEntity ssEl(T("Select Element"), ElementRoof());
		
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
		_Pt0 = getPoint(T("Select eave point"));
		_PtG.append(getPoint(T("Select start point (eave)")));
		_PtG.append(getPoint(T("Select end point (ridge)")));
		_PtG.append(getPoint(T("Select start point distribution")));
		
		
		TslInst tsl;	
		Vector3d vecUcsX = _XW;
		Vector3d vecUcsY = _YW;
		Beam lstBeams[0];
		Entity lstEnts[0];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];	
		Point3d lstPoints[0];	
		
		lstEnts.append(_Element[0]);
	
		lstPropDouble.append(dWidth);
		lstPropDouble.append(dHeight);
		lstPropDouble.append(dModule);
	
		lstPropInt.append(nZn);	
		lstPropInt.append(nColor);	
		
		lstPropString.append(sGrade);	
		lstPropString.append(sMat);	
		lstPropString.append(sName);	
		lstPropString.append(sLab);	
		lstPropString.append(sSub);	
		lstPropString.append(sInfo);		
				
		lstPoints.append(_Pt0);	
		lstPoints.append(_PtG);	
		
		tsl.dbCreate(scriptName(), vecUcsX,vecUcsY,lstBeams, lstEnts, lstPoints, 
				lstPropInt, lstPropDouble, lstPropString); // create new instance	
		
		_Map.setEntity("vert",tsl);
		_Map.setInt("master",1);		
		
		return;
	}// end on insert
	
	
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

	//assignToElementGroup(el, TRUE,0, 'E');	

// transformation
	Vector3d  vyN = _ZW.crossProduct(vy.crossProduct(_ZW)); vyN.normalize();
	vyN.vis(ptOrg,2);
	CoordSys csTrans;
	csTrans.setToAlignCoordSys(ptOrg, vx, vyN, _ZW, _Pt0, _ZW, _XW,_YW);
	Vector3d vyS = vy;
	vyS.transformBy(csTrans);
	vyS.vis(_Pt0,2);
	Vector3d vzS = vz;
	vzS.transformBy(csTrans);
	vzS.vis(_Pt0,4);	

// Plane on section
	Plane pnS(_Pt0, vzS);
	for(int i = 0; i < _PtG.length(); i++)
		_PtG[i] = _PtG[i].projectPoint(pnS,-vz.dotProduct(ptOrg - el.zone(nZn).ptOrg()));

// declare snap lineSeg
	LineSeg ls(_PtG[0], _PtG[1]);
	ls.vis(4);
	
// side
	int nSide = abs(nZn)/nZn;
		
// declare tsl props
	TslInst tsl;	
	Vector3d vecUcsX = vyS;
	Vector3d vecUcsY = vzS;
	Beam lstBeams[0];
	Entity lstEnts[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];	
	Point3d lstPoints[1];	
	
	//lstEnts.append(_ThisInst);
	
	lstPropDouble.append(dWidth);
	lstPropDouble.append(dHeight);
	//lstPropDouble.append(dModule);

	lstPropInt.append(nColor);		
	lstPropString.append(sGrade);	
	lstPropString.append(sMat);	
	lstPropString.append(sName);	
	lstPropString.append(sLab);	
	lstPropString.append(sSub);	
	lstPropString.append(sInfo);	

									
	//lstPropInt.append(nZn);

// Display
	Display dp(1);
	dp.draw(PLine(_PtG[0] + nSide * vzS * U(50), _PtG[0], _PtG[1], _PtG[1] + nSide * vzS * U(50)));
	//dp.draw(scriptName(),_Pt0, _XW,_YW,0,0,_kDeviceX);		

	PLine pl(_ZW);
	LineSeg lsDiag(_PtG[2] - vyS * 0.5 * dWidth, _PtG[2] + 0.5 * vyS * dWidth + nSide * vzS * dHeight);
	pl.createRectangle(lsDiag,vyS,vzS);
	pl.vis(0);
		
// distribute to start
	//if (_Map.getInt("created") != TRUE)
	Map mapTsl;
	mapTsl.setEntity("ent",_Map.getEntity("vert"));
	_PtG[2].vis(5);
	if (_Map.getInt("master"))//!_bOnDbCreated && !
	{
		lstPoints[0] = _PtG[2];
		tsl.dbCreate("BF-Latte", vecUcsX,vecUcsY,lstBeams, lstEnts, lstPoints, 
			lstPropInt, lstPropDouble, lstPropString, TRUE, mapTsl); // create new instance	
	}	
		
	double dNum = vyS.dotProduct(_PtG[2]-_PtG[0])/dModule + 0.99;	
	int nNum = (int)dNum;
	Point3d pt = _PtG[2];
	for (int i = 0; i < nNum;i++)
	{
		pt.transformBy(-dModule * vyS);
		pl.transformBy(-dModule * vyS);
		if (vyS.dotProduct(pt-_PtG[0]) < 0)
		{
			pt = _PtG[0] + vyS * 0.5 * dWidth;
			pl.transformBy(pt - pl.coordSys().ptOrg() - vyS * 0.5 * dWidth);
		}	
		pt.vis(i);	
		pl.vis(i);		
			
		lstPoints[0] = pt;
		if (_Map.getInt("master") && dWidth <= Vector3d(pt-_PtG[2]).length())
			tsl.dbCreate("BF-Latte", vecUcsX,vecUcsY,lstBeams, lstEnts, lstPoints, 
				lstPropInt, lstPropDouble, lstPropString, TRUE, mapTsl); // create new instance	
	}	

// distribute to end	
		pl.createRectangle(lsDiag,vyS,vzS);
		dNum = vyS.dotProduct(_PtG[1]-_PtG[2])/dModule + 0.99;	
		nNum = (int)dNum;
		pt = _PtG[2];
		for (int i = 0; i < nNum;i++)
		{
			pt.transformBy(dModule * vyS);
			pl.transformBy(dModule * vyS);
			if (vyS.dotProduct(pt-_PtG[1]) > 0)
			{
				pt = _PtG[1] - vyS * 0.5 * dWidth;
				pl.transformBy(pt - pl.coordSys().ptOrg() - vyS * 0.5 * dWidth);
			}	
			pt.vis(i);	
			pl.vis(i);	
			lstPoints[0] = pt;
			if (_Map.getInt("master"))
				tsl.dbCreate("BF-Latte", vecUcsX,vecUcsY,lstBeams, lstEnts, lstPoints, 
					lstPropInt, lstPropDouble, lstPropString, TRUE, mapTsl); // create new instance				
		}
		if (_Map.getInt("master"))
		{
			eraseInstance();
			return;
		}
	
			
// map
	_Map.setVector3d("vx",vyS);
	_Map.setVector3d("vy",vzS);
	_Map.setEntity("el", el);	





#End
#BeginThumbnail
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
`




#End
