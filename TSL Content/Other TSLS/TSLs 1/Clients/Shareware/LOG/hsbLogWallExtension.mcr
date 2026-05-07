#Version 8
#BeginDescription
Extends the top beams (Logs) in an Element.
Select the Element and then the side you want the top beams (Logs) to be extended.
You have an option to make a 'step looking' extention or a 'rounded' extension.

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 5
#KeyWords 
#BeginContents
//Version 1.0   2005-10-18   th@hsbCAD.de
//   - creates a wall extension with mode 'step' or 'sweep'
//
//Version 1.1   2007-jun-07   sb
//  - new property allows user to specify which tool is to be used for free profiles (EM,UM or VEM).
//
//Version 1.3   2008-03-11   th@hsbCAD.de
//DE
//   Anpassungen für hsbCAD 2009
//EN
//   Adapations for hsbCAD 2009
//
//**** requires hsbCAD 2009 ***** erfordert hsbCAD 2009******
//
//Version 1.4   2008-05-27   th@hsbCAD.de
//DE   neue Eigenschaft Extralänge obere Bohle (A)
//En    new property 'extra length top log' extends top log (A)
//
//Version 1.5   2008-05-27   th@hsbCAD.de
//   bugFix



// basics and props
	U(1,"mm");
	String sArNY[]={T("|No|"),T("|Yes|")};
	//the type of the tooling
	String sArType[] = { T("|Steps|") + "   (A)", T("|Sweep|") + "   (B)"};
	PropString sType(1,sArType, T("|Type|"));

	
	//tool for free profiles
	String sArFreeProfile[] = { T("|End mill|") , T("|Universal mill|"), T("|Vertical end mill|")};
	PropString sFreeProfile(2,sArFreeProfile, T("|Free profile tool|"));
	int nFreeProfileTool= sArFreeProfile.find(sFreeProfile);
	
	//props for the steps
	PropDouble dOffset(0, U(25.4), T("|Width of Step|") + "   (A)");
	int nArSteps[] = {1,2,3,4,5};
	PropInt nSteps(1, nArSteps, T("|Number of Steps|") + "   (A)");	
	PropDouble dExtraTopLog(3, U(0), T("|Extra Width Top Log|") + "   (A)");
		
	//props for sweeping profile
	PropDouble dRadius(1, U(900), T("|Radius|") + "   (B)");
	PropDouble dXOff(2, U(0), T("|Offset|") + "   (B)");
	PropInt nYOff(2, nArSteps, T("|Y-Offset Number of Logs|") + "   (B)");		
	
	PropString sDimStyle(0,_DimStyles,T("|Dimstyle|"));
	PropInt nColor (0,171,T("|Color|"));

// bOnInsert
	if(_bOnInsert)
	{
		showDialogOnce();		
		_Element.append(getElement());
		_Pt0 = getPoint(T("|select insertion point|"));
		return;
	}
	
	
// check validity
	if (_Element.length() == 0)
	{
		eraseInstance();
		return;
	}

// ints
	int nType = sArType.find(sType);

		
// declare standards
	Element el = _Element[0];
	if (!el.bIsValid()) return;

	CoordSys cs;
	Point3d ptOrg;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	ptOrg = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();

// common actions on element
	setDependencyOnEntity(_Element[0]);
	assignToElementGroup(el, TRUE, 0, 'E');
	
// relocate _Pt0 to origin of Element
	_Pt0 = _Pt0 - vy * vy.dotProduct(_Pt0 - ptOrg);
	_Pt0 = _Pt0 - vz * vz.dotProduct(_Pt0 - ptOrg);	
	

// find center point
	// get the outline of the element
	PLine plOL = el.plOutlineWall();
	Point3d ptOL[] = plOL.vertexPoints(TRUE);
	Point3d ptMid;
	ptMid.setToAverage(ptOL);
	ptMid.vis(6);	
	
// get element wall
	ElementWall elWall;
	elWall = (ElementWall )el;
	if (!elWall.bIsValid())
			return;
	
// the side of the tooling
	if (_bOnDbCreated)
	{
		int nDir = 1;
		if (vx.dotProduct(_Pt0-ptMid)< 0)
			nDir = -1;
		_Map.setInt("direction", nDir );
		
		// test the start/end
		Point3d ptStart = elWall.ptStartOutline(); 
		Point3d ptEnd = elWall.ptEndOutline(); 
		if ((_Pt0-ptStart).length()<(_Pt0-ptEnd).length())
			_Map.setString("side", "start");
		else
			_Map.setString("side", "end");
	}
	int nDir = _Map.getInt("direction");
	
// local vector at tooling side
	Vector3d vxC = vx * nDir;	
	vxC.vis(_Pt0, 6);	
	
// get the outline lineseg as ref point
	LineSeg ls;
	if (_Map.getString("side")=="start")
		ls = elWall.segStartOutline();
	else
		ls = elWall.segEndOutline();	
	ls.vis(3);
	Point3d ptRef = ls.ptMid();	
	
// adding a display
	Display dp(nColor);
	dp.dimStyle(sDimStyle);
	double dBulge = 0;
	double dDpOffset = nSteps * dOffset+dExtraTopLog;
	
	PLine pl(vy);
	if (nType == 0)
	{	
		pl.addVertex(ptRef + nDir *vz * .5*el.dBeamWidth());
		pl.addVertex(ptRef + vxC * dDpOffset + nDir *vz * .5*el.dBeamWidth() ,dBulge);
		pl.addVertex(ptRef + vxC * dDpOffset - nDir *vz * .5*el.dBeamWidth());		
		pl.addVertex(ptRef - nDir *vz * .5*el.dBeamWidth(), dBulge);		
	}
	else{
		dDpOffset = dRadius;
		Point3d pt1, pt2;
		pt1 = ptRef + nDir *vz * .5*el.dBeamWidth();
		pt2 = ptRef + vxC * dDpOffset + nDir *vz * .5*el.dBeamWidth();		
		pl.addVertex(pt1 );
		pl.addVertex(pt2,(pt1+pt2)/2 -nDir*vz*.1 * el.dBeamWidth() );
		pt1.transformBy(-nDir *vz *el.dBeamWidth());
		pt2.transformBy(-nDir *vz *el.dBeamWidth());
		pl.addVertex(pt2 );
		pl.addVertex(pt1,(pt1+pt2)/2 +nDir*vz*.1 * el.dBeamWidth() );
	
	}
	
	

	pl.close();
	dp.draw(pl);

// collect the beams from element
	Beam bmAll[0];
	bmAll = el.beam();
	Beam bm[0];
	bmAll = vxC.filterBeamsParallelUnique(bmAll);
	bmAll = (-vy).filterBeamsPerpendicularSort(bmAll );
	Body bdInt(ptRef , vx, vz, vy, U(10), U(10), U(10000), 0,0,1);	
	for (int i=0; i < bmAll.length();i++)
	{
		if (bmAll[i].envelopeBody().hasIntersection(bdInt))
			bm.append(bmAll[i]);
			
	}
	//
	if (bm.length()==0)
	{
		return;
	}
		
// flag to stretch cut
	int nCutFlag = 1;
	if (_bOnElementConstructed)	
		nCutFlag 	= 2;
		
// do the type STEPS
	if (nType == 0) 
	{
		int nIndex = nSteps;
		for (int i=0; i < bm.length();i++){		
			double dMyOffset = nIndex *dOffset;
			if (i==0)
				dMyOffset += dExtraTopLog;
			if (nIndex >= 0){
				Cut ct(ptRef + vxC *  dMyOffset , vxC);
				bm[i].addTool(ct,nCutFlag );//_kStretchOnToolChange);
				nIndex--;
			}
			else
				bm[i].addTool(Cut(ptRef ,vxC),nCutFlag );//_kStretchOnToolChange);		
		}
	}
	// type "SWEEP"
	else if (nType == 1) {	

		//cast the el into elLog
		ElementLog elLog = (ElementLog) el;
		if (!elLog.bIsValid()) return;
		double dTongue = elLog.dTongue();
		double dYOff;
		for (int i = 0; i < nYOff; i++)
			dYOff = dYOff + bm[i	].dD(vy) - dTongue;		
			
		Body bdInt(ptRef , vx, vz, vy, U(10), U(10), U(10000), 0,0,1);	
		bdInt.intersectWith(bm[0].realBody());
		bdInt.vis(3);
		Point3d ptExtr[] = bdInt.extremeVertices(-vy);
		if (ptExtr.length() > 1)
		{	
			double dElementHeight = ptExtr[0].Z() - ptOrg.Z();
			double dFreeprofileMinimum = ptRef .Z() + (dElementHeight - dYOff - dRadius);
			PLine plSweep(vz);
			plSweep.addVertex(ptRef );
			plSweep.addVertex(ptRef  + vy * (dElementHeight - dYOff - dRadius));			
			plSweep.addVertex(ptRef  + vy * (dElementHeight - dYOff) + vxC * dRadius,-nDir* 0.414);					
			plSweep.addVertex(ptRef  + vy * (dElementHeight) + vxC * dRadius);	
			plSweep.vis(3);
			
			for (int i = 0; i < bm.length(); i++){
				//define the freeprofile but don't do any cnc to the beam
				FreeProfile fp(plSweep, ptRef  + vxC * U(10000));
				fp.setCncMode(nFreeProfileTool);
			//	fp.excludeMachineForCNC(_kAnyMachine);
				
				if (vy.dotProduct((bm[i].ptCen() + vy * 0.5 * bm[i].dD(vy))- ptRef )>	dFreeprofileMinimum){
					Cut ctFP(ptRef  + vxC * dRadius, vxC);
					bm[i].addTool(ctFP,nCutFlag );
					bm[i].addTool(fp);					
				}
				else{
					Cut ctFP(ptRef , vxC);
					bm[i].addTool(ctFP,1);	
				}
				
			}			
		}
	}

	
		

			
							




#End
#BeginThumbnail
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
)4`%`!0`4`?_9
`







#End
