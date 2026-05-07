#Version 8
#BeginDescription
/// Version 1.0   th@hsbCAD.de   14.05.2010
/// initial

Dieses TSL erzeugt Nagelpunkte an Kontaktstellen zwischen Sparren, Konterlatte und Latte
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses TSL erzeugt Nagelpunkte an Kontaktstellen zwischen Sparren, Konterlatte und Latte
/// </summary>

/// <insert=en>
/// Wählen Sie ein oder mehrere Elemente. Alternativ koönnen auch die Bauteile eines Nagelpunktes ausgewählt werden.
/// </insert>

/// <property name="Klammerbreite" Lang=de>
/// Beschreibt die Breite der Klammer
/// </property>

/// <property name="Min. Klammerabstand" Lang=de>
/// Beschreibt den Mindestabstand zwischen zwei Klammern.
/// </property>

/// History
/// Version 1.0   th@hsbCAD.de   14.05.2010
/// initial

// basics and props
	U(1,"mm");
	double dEps = U(0.1);
	PropDouble dRafterEdge(0, 0, T("|Edge Offset Rafter|"));
	PropDouble dLathEdge(1, 0, T("|Edge Offset Lath|"));
	PropDouble dCounterEdge(2, 0, T("|Edge Offset Counterlath|"));

	PropDouble dNailWidth(3, U(12), T("|Nail Width|"));
	PropDouble dNailDist(4, U(12), T("|Min. Nail Distance|"));
	
	PropInt nToolingIndex(1,0,T("Tooling index"));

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
		// show the dialog if no catalog in use
		if (_kExecuteKey == "")
			showDialog();			
		else
			// set properties from catalog
			setPropValuesFromCatalog(_kExecuteKey);			
		
		// selection of elements
		PrEntity ssEl(T("|Select Element(s)|") + " ," + T("|<Enter> to select individual entities of one nailing cluster|"), ElementRoof());
  		if (ssEl.go())
	    	_Element = ssEl.elementSet();		

		Beam bm;
		Sheet shLath, shCounter;
		
		if (_Element.length()<1)
		{
			// selection of entities	
			Entity ents[0];	
			PrEntity ssE(T("|Select Rafter, Lath and Counterlath"), GenBeam());
	  		if (ssE.go())
		    	_Entity = ssE.set();
		
			for(int i=0;i<_Entity.length();i++)
			{
				Entity ent = _Entity[i];
				if (ent.bIsKindOf(Beam()))
					bm = (Beam)ent;
				else if (ent.bIsKindOf(Sheet()) && ent.myZoneIndex() == 5)
					shLath=(Sheet)ent;	
				else if (ent.bIsKindOf(Sheet()) && ent.myZoneIndex() == 4)
					shCounter=(Sheet)ent;	
			}
			
			// validate
			if (!bm.bIsValid() || !shLath.bIsValid() || !shCounter.bIsValid()  || !bm.element().bIsValid())
			{
				reportNotice(T("|Selection invalid, tool will be deleted.|"));
				eraseInstance();
				return;	
			}	
		}
	// elements selected	
		else
		{
			for(int e=0;e<_Element.length();e++)
			{
				entAr.setLength(0);
				entAr.append(_Element[e]);
				tslNew.dbCreate(sScriptname, vUcsX,vUcsY,gbAr, entAr, ptAr, 
					nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance	
			}
		}
		
		eraseInstance();			
		return;
	}
// end on insert________________________________________________________________________________________________________________________	

// this tsl supports two modes
	// 0   element collector mode: collects all possible intersections
	// 1	 connection mode

// mode
	int nMode = _Map.getInt("mode");
	
// mode 0 collector mode	
if (nMode==0)
{
	if (_Element.length()<1)
	{
		eraseInstance();
		return;	
	}
	Element el = _Element[0];
	Vector3d vx,vy,vz;
	vx = el.vecX();
	vy = el.vecY();
	vz = el.vecZ();
	_Pt0 = el.ptOrg();

// on creation
	if (_bOnDbCreated)
	{
		// set properties from catalog
		setPropValuesFromCatalog(T("|_LastInserted|"));
					
	// delete all potential other cluster nailings
		TslInst tsl[] = el.tslInst();
		int n;
		for(int i=tsl.length()-1;i>=0;i--)
		{
			if (tsl[i].scriptName()==scriptName() && tsl[i]!=_ThisInst)	
			{
				tsl[i].dbErase();
				n++;
			}
		}
		if (n>0)
			reportMessage("\n" + n + " " + T("old tools erased"));
	}
	
// get all beams / rafters
	Beam bmAll[0], bm[0];
	bmAll = el.beam();
	
// filter all valid beams of zone 0
	int nMyTypes[] = {0,4,5,7,9};// rafter, valley,hip,sloped,blind
	for(int i=0;i<bmAll.length();i++)		
	{
		if (bmAll[i].myZoneIndex()==0 && nMyTypes.find(bmAll[i].type())>-1)
		{
			bm.append(bmAll[i]);//.realBody().vis(i);	
		}
	}

// get all sheets
	Sheet shAll[0], sh4[0], sh5[0];
	shAll = el.sheet();
	
// filter all valid sheets of zone 4 and 5	
	for(int i=0;i<shAll.length();i++)		
	{
		if (shAll[i].myZoneIndex()==4)
		{
			sh4.append(shAll[i]);//
			//shAll[i].realBody().vis(i);	
		}
		if (shAll[i].myZoneIndex()==5)
		{
			sh5.append(shAll[i]);//
			//shAll[i].realBody().vis(i);	
		}
	}
	
// find intersections
	Plane pn(_Pt0,vz);
	mapTsl.setInt("mode",1);
	for(int b=0;b<bm.length();b++)
	{
		PlaneProfile ppBm = bm[b].realBody().shadowProfile(pn);
		ppBm.shrink(dRafterEdge);	
		//ppBm.vis(b);

		for(int c=0;c<sh4.length();c++)
		{
			PlaneProfile ppTest = ppBm;
			PlaneProfile ppCounter = sh4[c].realBody().shadowProfile(pn);
			ppCounter.shrink(dCounterEdge);	
			//ppCounter.vis(c);
			ppTest.intersectWith(ppCounter);		
			
			if (ppTest.area()<dNailWidth/2)	{continue;}
			//ppTest.vis(c);
			for(int d=0;d<sh5.length();d++)
			{
				PlaneProfile ppTest2 = ppTest;
				PlaneProfile ppLath = sh5[d].realBody().shadowProfile(pn);
				ppTest2.intersectWith(ppLath);	
				if (ppTest2.area()<dNailWidth/2)	{continue;}
				ppTest2.vis(d);	
				
				// create a connection
				gbAr.setLength(0);
				gbAr.append(bm[b]);
				gbAr.append(sh4[c]);
				gbAr.append(sh5[d]);
				entAr.setLength(0);
				entAr.append(el);
				
				tslNew.dbCreate(sScriptname, vUcsX,vUcsY,gbAr, entAr, ptAr, 
					nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance	
							
			}
		}// next c	
	}// next b		
	eraseInstance();
	return;	
			
}// END mode 0 collector mode


// mode 1 connectrion mode
else if (nMode==1)
{
	
// on creation
	if (_bOnDbCreated)
	{
		// set properties from catalog
		setPropValuesFromCatalog(T("|_LastInserted|"));
	}	
	
		

// get entities of one cluster
	Beam bm;
	Sheet shLath, shCounter;
	if (_GenBeam.length()<3)
	{
		eraseInstance();
		return;	
	}	
		
	GenBeam gb[0];
	gb = _GenBeam;	
	bm = (Beam)gb[0];
	shCounter=(Sheet)gb[1];
	shLath=(Sheet)gb[2];

	
// validate
	if (!bm.bIsValid() || !shLath.bIsValid() || !shCounter.bIsValid() || _Element.length()<1)
	{
		eraseInstance();
		return;	
	}	

	
// get element
	Element el = _Element[0];
	Vector3d vx,vy,vz;
	vx = el.vecX();
	vy = el.vecY();
	vz = el.vecZ();
	
// assign
	assignToElementGroup(el,true,5,'E');	

// find intersection
	Plane pn(bm.ptCen(),vz);
	PlaneProfile ppBm = bm.realBody().shadowProfile(pn);
	ppBm.shrink(dRafterEdge);
	PlaneProfile ppLath = shLath.realBody().shadowProfile(pn);
	ppLath .shrink(dLathEdge);	
	ppBm.intersectWith(ppLath);	
	PlaneProfile ppCounter = shCounter.realBody().shadowProfile(pn);
	ppCounter.shrink(dCounterEdge);
	ppBm.intersectWith(ppCounter);
	
// stop
	if (ppBm.area() <pow(dEps,2))
	{
		eraseInstance();
		return;
	}	
	_Pt0 = ppBm.extentInDir(vx).ptMid();


// project to upper plane of lath zone
	ppBm.transformBy(vz*(vz.dotProduct(el.zone(5).ptOrg()-ppBm.coordSys().ptOrg())+shLath.dD(vz)));
	ppBm.vis(2);	
	
// try to place two nail spots
	LineSeg ls = ppBm.extentInDir(vx);
	double dXMax = abs(vx.dotProduct(ls.ptStart()-ls.ptEnd()));
	double dYMax = abs(vy.dotProduct(ls.ptStart()-ls.ptEnd()));
	
	double dXWidth = sqrt(pow(dNailWidth,2)/2);	
	double dXDist = sqrt(pow(dNailDist,2)/2);	
	
	Vector3d vxNail = vx+vy;
	vxNail.normalize();

// Display
	Display dp(nToolingIndex);
	
// diagonal OK	
	PLine pl;
	Point3d pt[0], ptCluster[0];
	if (dXMax>= 2*dXWidth +dXDist && dYMax>= 2*dXWidth +dXDist)
	{	
		pt.append(ls.ptMid()-vxNail*.5*dNailDist);
		pt.append(ls.ptMid()-vxNail*(.5*dNailDist+dNailWidth));
		ptCluster.append((pt[0]+pt[1])/2);	
		pl = PLine(pt[0],pt[1]);	
		dp.draw(pl);

		pt.setLength(0);
		
		pt.append(ls.ptMid()+vxNail*.5*dNailDist);
		pt.append(ls.ptMid()+vxNail*(.5*dNailDist+dNailWidth));
		ptCluster.append((pt[0]+pt[1])/2);	
		pl = PLine(pt[0],pt[1]);	
		dp.draw(pl);
	}
	else 	if (dYMax>= 2*dXWidth +dXDist && dXMax>= dXWidth)
	{
		pt.append(ls.ptMid()- vy*(.5*dXDist +dXWidth) - vx*dXWidth/2 );
		pt.append(ls.ptMid()-vy*.5*dXDist  + vx*dXWidth/2);
		ptCluster.append((pt[0]+pt[1])/2);		
		pl = PLine(pt[0],pt[1]);	
		dp.draw(pl);

		pt.setLength(0);
		
		pt.append(ls.ptMid()+ vy*(.5*dXDist +dXWidth ) + vx*dXWidth/2);
		pt.append(ls.ptMid()+vy*.5*dXDist -vx*dXWidth/2);
		ptCluster.append((pt[0]+pt[1])/2);	
		pl = PLine(pt[0],pt[1]);	
		dp.draw(pl);		
	}	
	else
	{
		dp.color(1);
		dp.draw(ls);	
	}
	
// append cluster points
	if (ptCluster.length()>0)
	{
		ElemNailCluster cluster(5,ptCluster,nToolingIndex);
		el.addTool(cluster);	
	}	

}
// END mode 1 connection mode	


	
			
					
#End
#BeginThumbnail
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
(GV?_`($S_]EL
`

#End
