#Version 8
#BeginDescription
erzeugt eine Lattenverteilung in Dachelementen aus einem TSL-Schnitt
Version 1.6   03.04.2009   th@hsbCAD.de
Version 1.5   22.11.2007   th@hsbCAD.de
   - Material der Dachlatten auf "PANLAT" fest eingestellt
Version 1.4   12.10.2007   th@hsbCAD.de
   - Schifterelemente korrigiert 


Version 1.3   11.10.2007   th@hsbCAD.de
Version 1.2   19.03.2007   th@hsbCAD.de
   - bereits vorhandene Latten der gewählten Zone werden beim Anwenden des Befehls
     gelöscht
Version 1.1   19.03.2007   th@hsbCAD.de
   - bugFix
Version 1.0   19.03.2007   th@hsbCAD.de







#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 6
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	String sArNY[] = { T("No"), T("Yes")};

	PropDouble dGableLeft(0, U(0), T("Ortgang links"));
	PropDouble dGableRight(1, U(0), T("Ortgang rechts"));
	PropDouble dLeft(2, U(0), T("Elementstoss links"));
	PropDouble dRight(3, U(0), T("Elementstoss rechts"));
	PropDouble dHipLeft(4, U(0), T("Grat/Kehle links"));
	PropDouble dHipRight(5, U(0), T("Grat/Kehle rechts"));

	double dOff[] = {-dGableRight,dGableLeft,-dRight, dLeft, -dHipRight, dHipLeft};


	double dEps = U(0.1);
	
// on insert
	if (_bOnInsert){
		showDialog();
		
		// selection of lath's	
		Entity ents[0];
		PrEntity ssTsl(T("Select lath's in sectiom"), TslInst());
  		if (ssTsl.go())
    		ents = ssTsl.set();
		for (int t = 0; t < ents.length(); t++)
		{
			TslInst tsl = (TslInst)ents[t];
			String sInstName = tsl.scriptName();
			sInstName.makeUpper();
			if (sInstName == "BF-LATTE")
				_Entity.append(ents[t]);
		}// next t	
		
				
		// selection of element		
		PrEntity ssEl(T("Select Element"), ElementRoof());
		
		Element el[0];
  		if (ssEl.go())
    		el = ssEl.elementSet();



		TslInst tsl;	
		Vector3d vecUcsX = _XW;
		Vector3d vecUcsY = _YW;
		Beam lstBeams[0];
		Entity lstEnts[0];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];	
		Point3d lstPoints[0];	

		
		lstPropDouble.append(dGableLeft);
		lstPropDouble.append(dGableRight);
		lstPropDouble.append(dLeft);		
		lstPropDouble.append(dRight);
		lstPropDouble.append(dHipLeft);
		lstPropDouble.append(dHipRight);								
		
		for (int e = 0; e < el.length(); e++)
		{
			vecUcsX = el[e].vecX();
			vecUcsY = el[e].vecY();
			lstEnts.setLength(0);
			lstEnts = _Entity;
			lstEnts.append(el[e]);
			tsl.dbCreate(scriptName(), vecUcsX,vecUcsY,lstBeams, lstEnts, lstPoints, 
				lstPropInt, lstPropDouble, lstPropString); // create new instance		
		}		

		eraseInstance();
		return;
	}// end on insert
	
// declare standards
	if (_Element.length()==0) return;
	ElementRoof el = (ElementRoof) _Element[0];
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



// edges, collect edges and convert to linesegs
	ElemRoofEdge edges[] = el.elemRoofEdges();
	LineSeg lsEdge[0];

	for (int t=0; t<edges.length(); t++) 
	{
		ElemRoofEdge edge = edges[t];
		//edge.vecDir().vis((edge.ptNode()+edge.ptNodeOther())/2,t);
		if (!edge.vecDir().isParallelTo(vx))
		{
			lsEdge.append(LineSeg(edge.ptNodeOther(),edge.ptNode()));	
		}
		//reportNotice("\n" + +edge.constrDetail());
	}
	

// cast entities to tsl's
	TslInst tsl[0];
	Point3d pt[0];
	for (int t = 0; t < _Entity.length(); t++)
	{
		Entity ent =_Entity[t];
		TslInst tslTmp =(TslInst)ent;
		if (tslTmp.bIsValid())
		{
			tsl.append(tslTmp);
			pt.append(tslTmp.ptOrg());	
		}
	}// next t	

// stop
	if (tsl.length()==0) return;
	
// get lath distribution from first lath
	TslInst tslDistr;
	Map map = tsl[0].map();
	if (map.hasEntity("ent"))
	{
		Entity ent = map.getEntity("ent");
		TslInst tslTmp =(TslInst)ent;	
		if (tslTmp.bIsValid())
			tslDistr=tslTmp;
	}	

// stop
	if (!tslDistr.bIsValid()) return;	
	
// element contour
	int nZn = tslDistr.propInt(0);
	PLine plOL = el.plEnvelope(el.zone(nZn).ptOrg());
	plOL.vis(4);
	_Pt0 = el.zone(nZn).ptOrg();	

// collect complete contour of all elements coplanar with this element
	PlaneProfile ppCompl(CoordSys(ptOrg,vx,vy,vz));
	ppCompl.joinRing(plOL,_kAdd);
	ppCompl.vis(64);

// collect all elements within the parent group
	Group gr = Group(el. elementGroup().namePart(0) + "\\" + el. elementGroup().namePart(1));
	ElementRoof elOther[0];
	Entity entRoofs[0];
	entRoofs= gr.collectEntities(FALSE, ElementRoof(), _kModelSpace);
	for (int t=0; t<entRoofs.length(); t++) 
	{
		ElementRoof elR = (ElementRoof)entRoofs[t];
		if (elR.bIsValid() && elR!= el)
		{
			elOther.append(elR);	
			if (abs(vz.dotProduct(elR.ptOrg() - ptOrg))<dEps && vz.isCodirectionalTo(elR.vecZ()))
				ppCompl.joinRing(elR.plEnvelope(),_kAdd);
		}
	}


// get eavepoint of complete area
	ppCompl.vis(64);
	LineSeg lsCompl = ppCompl.extentInDir(vx);
	Point3d ptEave = lsCompl.ptStart();
	if (vy.dotProduct(lsCompl.ptEnd()-lsCompl.ptStart())<0)
		ptEave = lsCompl.ptEnd();	
	ptEave = ptEave - vx * vx.dotProduct(ptEave - el.zone(nZn).ptOrg()) - vz * vz.dotProduct(ptEave - el.zone(nZn).ptOrg());
	ptEave .vis(21);

// transmatrix
	CoordSys csTrans, csProj;
	el.zone(nZn).ptOrg().vis(22);
	Vector3d vyN = _ZW.crossProduct(vy.crossProduct(_ZW));	vyN.normalize();
	csTrans.setToAlignCoordSys(tslDistr.ptOrg(), _XW,_YW,_ZW, ptEave, vyN,_ZW,vx);
	csProj.setToProjection(Plane(ptOrg, vx), vx);
	LineSeg ls(tslDistr.gripPoint(1),tslDistr.gripPoint(0));	
	ls.transformBy(csTrans);
	ls.transformBy(csProj);
	
	pt = csTrans.transformPoints(pt);
	pt = csProj.transformPoints(pt);	
	ls.vis(222);
// vis the points
	for (int i = 0; i < pt.length(); i++)
		;//pt[i].vis(i);
			
// determine edge location
	int nEdgeSide[0];
	Point3d ptMid;
	ptMid.setToAverage(plOL.vertexPoints(TRUE));
	for (int t=0; t<lsEdge.length(); t++) 
	{
		Point3d pt1 = lsEdge[t].ptStart(), pt2 = lsEdge[t].ptEnd();
		double dX1 = vx.dotProduct(pt1 - ptMid);
		double dX2 = vx.dotProduct(pt2 - ptMid);
		double dX3 = vx.dotProduct((pt1+pt2)/2 - ptMid);
		Vector3d vxPt12 = pt2-pt1; 	vxPt12.normalize();	vxPt12.vis(pt2,t);
		ptMid.vis(2);
		int nIsConnecting = FALSE;
		// check if edge touches other element
		for (int x=0; x<elOther.length(); x++)
		{
			PLine plOther = elOther[x].plEnvelope();
			if ((plOther.isOn(pt1) && plOther.isOn(pt1 + vxPt12 * dEps))||
				 (plOther.isOn(pt2)  && plOther.isOn(pt2 - vxPt12 * dEps)) ||
				 (plOther.isOn((pt1+pt2)/2)  && (plOther.isOn(pt1 - vxPt12 * dEps) || plOther.isOn(pt1 + vxPt12 * dEps))))	
			{
				vxPt12.vis(pt1,1);
				nIsConnecting = TRUE;
				break;
			} 
		} 
		//reportNotice("\n is connecting " + nIsConnecting + " " + dX1 + "/" + dX2 + "/" + dX3);
		if(!nIsConnecting && dX1> 0 && dX2 > 0)
			nEdgeSide.append(0);// right ortgang
		else if(!nIsConnecting && dX1< 0 && dX2 < 0)
			nEdgeSide.append(1);// left ortgang
		else if(nIsConnecting && dX1> 0 && dX2 > 0)
			nEdgeSide.append(2);// right stoss
		else if(nIsConnecting && dX1< 0 && dX2 < 0)
			nEdgeSide.append(3);// left stoss
		// th 03.04.2009 else if((dX1> 0 || dX2> 0) && dX3 > 0)
		else if((dX1> 0 || dX2> 0) && dX3 >= 0)
			nEdgeSide.append(4);// right hip
		// th 03.04.2009 else if((dX1< 0 || dX2< 0) && dX3 < 0)
		else if((dX1< 0 || dX2< 0) && dX3 <= 0)
			nEdgeSide.append(5);// left hip	
	}		

// offset all edges
	double dZOff = _ZW.dotProduct(ptOrg - Line(ptOrg, _ZW).intersect(Plane(el.zone(nZn).ptOrg(), vz),0));
	for (int t=0; t<lsEdge.length(); t++) 
	{
		lsEdge[t].transformBy(vx * dOff[nEdgeSide[t]] - _ZW * dZOff);
		lsEdge[t].vis(t);
	}
	
// side
	int nSide = abs(nZn)/nZn;

// create linesegs on element	
	LineSeg lsLath[0];
	PLine plLath[0];
	double dThickness[0];
	int nColor[0];
	String sMat[0],sGrade[0],sName[0],sLab[0],sSub[0],sInfo[0];

	for (int t = 0; t < pt.length(); t++) 
	{	
		Plane pn(pt[t], vy);	
		Point3d ptInt[0];
		Point3d ptIntPl[0];
		
		for (int g=0; g<lsEdge.length(); g++)
		{
			Line ln(lsEdge[g].ptStart(),lsEdge[g].ptStart()-lsEdge[g].ptEnd());
			lsEdge[g].vis(nEdgeSide[g]);
			
			double dMin,dMax;
			dMin = vy.dotProduct(lsEdge[g].ptStart()-pt[t]);	
			dMax = vy.dotProduct(lsEdge[g].ptEnd()-pt[t]);	
			
			if ((dMin >= 0 && dMax < 0) || dMin < 0 && dMax >= 0)
			{
				if (ptInt.length() == 0)
				{
					dThickness.append(tsl[t].propDouble(1));
					nColor.append(tsl[t].propInt(0));
					sGrade.append(tsl[t].propString(0));
					sMat.append(tsl[t].propString(1));					
					sName.append(tsl[t].propString(2));
					sLab.append(tsl[t].propString(3));					
					sSub.append(tsl[t].propString(4));
					sInfo.append(tsl[t].propString(5));					
				}
				ptInt.append(ln.intersect(pn,0));
				ptIntPl.append(ln.intersect(pn,0.5 * tsl[t].propDouble(0)));
				ptIntPl.append(ln.intersect(pn,-0.5 * tsl[t].propDouble(0)));
			}
	
		}
		if(ptInt.length() > 1 && ptIntPl.length()>3)
		{
			//if (vx.dotProduct(ptInt[0]-ptInt[1]) > 0)
			//{
				lsLath.append(LineSeg(ptInt[0] - vy * 0.5 * tsl[t].propDouble(0),ptInt[1] + vy * 0.5 * tsl[t].propDouble(0)));
				PLine plTmp(vz*nSide);
				plTmp.addVertex(ptIntPl[0]);
				plTmp.addVertex(ptIntPl[1]);
				plTmp.addVertex(ptIntPl[3]);
				plTmp.addVertex(ptIntPl[2]);	
				plTmp.close();				
				plLath.append(plTmp);
			//}
		}
	}

//_bOnDebug = 1;
	
// delete all lath's in this zone
	Sheet shOld[0];
	shOld = el.sheet(nZn);
	for (int t = 0; t < shOld.length(); t++)
		shOld[t].dbErase();
					
// loop all lath's	
	for (int t = 0; t < lsLath.length(); t++)	
	{
		if (_bOnDebug)
		{
			Body bd(plLath[t], nSide * vz * dThickness[t], 1);
			bd.vis(t);	
		}
		else
		{
			Sheet sh;
			sh.dbCreate(lsLath[t].ptMid(),vx, vy, nSide * vz, U(1), U(1), dThickness[t],0,0,1);
			sh.joinRing(plLath[t],_kAdd);
			//sh.dbCreate(PlaneProfile(plLath[t]),  dThickness[t], TRUE);
			sh.assignToElementGroup(el, TRUE, nZn, 'Z');
			sh.setColor(nColor[t]);
			sh.setGrade(sGrade[t]);
			sh.setMaterial("PANLAT");//sMat[t]);
			sh.setName(sName[t]);
			sh.setLabel(sLab[t]);
			sh.setSubLabel(sSub[t]);
			sh.setInformation(sInfo[t]);															
		}
		
	}
	
	if (!_bOnDebug)
		eraseInstance();
	

	






#End
#BeginThumbnail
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
!V0``
`






#End
