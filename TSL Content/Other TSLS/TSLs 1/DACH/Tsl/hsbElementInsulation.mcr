#Version 8
#BeginDescription
version  value="1.2" date="27jan15" author="th@hsbCAD.de"
bugfix for small insulation areas
calcualtion of wall elements based on shadow of zone 0 

DACH Dieses TSL erzeugt die Dämmung in den Gefachen eines Elementes. 
EN This TSL creates insulation objects


/// <remark Lang=de>
/// Dieses TSL kann auch als Element-TSL verwendet werden.
/// Die Eigenschaften werden in diesem Fall als Katalogeintrag vordefiniert und
/// über folgenden Eintrag als Map übertragen:
/// 	Catalog;<Katalogeintrag-Name>    z.B. Catalog;Dämmung150
/// </remark>

/// <remark Lang=en>
/// This TSL can alos be used as element tsl.
/// Properties will be set through the map with the following entry
/// 	Catalog;<Entry Name>    z.B. Catalog;Insulation150
/// </remark>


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
/// <summary Lang=de>
/// Dieses TSL erzeugt die Dämmung in den Gefachen eines Elementes (Wand und dach/Decke). 
/// </summary>

/// <summary Lang=en>
/// This TSL creates insulation objects for wall and roof elements
/// </summary>

/// <remark Lang=de>
/// Dieses TSL kann auch als Element-TSL verwendet werden.
/// Die Eigenschaften werden in diesem Fall als Katalogeintrag vordefiniert und
/// über folgenden Eintrag als Map übertragen:
/// 	Catalog;<Katalogeintrag-Name>    z.B. Catalog;Dämmung150
/// </remark>

/// <remark Lang=en>
/// This TSL can alos be used as element tsl.
/// Properties will be set through the map with the following entry
/// 	Catalog;<Entry Name>    z.B. Catalog;Insulation150
/// </remark>

/// History
///<version  value="1.2" date="27jan15" author="th@hsbCAD.de"> bugfix for small insulation areas </version>
///<version  value="1.1" date="19jan15" author="th@hsbCAD.de"> calculation of wall elements based on shadow of zone 0 </version>
///<version  value="1.0" date="05mar13" author="th@hsbCAD.de"> initial</version>




// basics and props
	U(1,"mm");	
	double dEps =U(.1);
	int bDebug=false;
	PropInt nZone(0,-5,T("|Zone|"));
	PropString sMat(0,"",T("|Material|"));
	PropDouble dThickness(0,U(100),T("|Thickness|"));
	PropInt nColor(1,61,T("|Color|"));
	double dMerge = U(5);

// bOnInsert
	if(_bOnInsert)
	{	
		if (insertCycleCount()>1) { eraseInstance(); return; }
		// show the dialog if no catalog in use
		if (_kExecuteKey == "")
			showDialog();			
		else
			// set properties from catalog
			setPropValuesFromCatalog(_kExecuteKey);	


	// selection set
		PrEntity ssE(T("|Select element(s)|"), ElementWall());
		ssE.addAllowedClass(ElementRoof());	
		Element elements[0];
		if (ssE.go())
			elements= ssE.elementSet();
			
	// declare the tsl props
		TslInst tslNew;
		Vector3d vUcsX = _XW;
		Vector3d vUcsY = _YW;
		GenBeam gbAr[0];
		Entity entAr[1];
		Point3d ptAr[1];
		int nArProps[]={nZone,nColor};
		double dArProps[]={dThickness};
		String sArProps[]={sMat};
		Map mapTsl;
		String sScriptname = scriptName();	

	// create tsl
		for(int i = 0;i <elements.length();i++)
		{
			//reportMessage("\nelement "+i);
			vUcsX = elements[i].vecX();
			vUcsY = elements[i].vecY();	
			ptAr[0] = elements[i].ptOrg();				
			entAr[0] = elements[i];	
						
			tslNew.dbCreate(sScriptname, vUcsX,vUcsY,gbAr, entAr, ptAr, 
					nArProps, dArProps, sArProps,_kModelSpace, mapTsl);
			if (tslNew.bIsValid())
				tslNew.setPropValuesFromCatalog(T("|_LastInserted|"));		
		}	
	
		eraseInstance();
		return;		
	}

// for an element based insertion try to find properties from a potential catalog entry
	if (_bOnDbCreated && _Map.hasString("Catalog"))
	{
		setPropValuesFromCatalog(_Map.getString("Catalog"));	
	}

	
	
// declare standards
	if (_Element.length() < 1)
	{
		reportMessage("no element found");
		eraseInstance();
		return;
	}
	Vector3d vx,vy,vz;
	Element el = _Element[0];
	vx=el.vecX();
	vy=el.vecY();
	vz=el.vecZ();	
	vx.vis(_Pt0,1);
	vy.vis(_Pt0,3);
	vz.vis(_Pt0,150);	
	Point3d ptOrg = el.ptOrg();
	_Pt0 = ptOrg;
// thickness may not be smaller dEPs
	if (dThickness<dEps) dThickness.set(U(100));

// declare two planes
	Plane pn1(ptOrg, vz);
	Plane pn2(ptOrg-vz*el.dBeamWidth(), vz);
	pn2.vis(2);
	pn1.vis(1);
		

// get zone height
	ElementRoof elr;
	ElementWall elw;
	if (el.bIsKindOf(ElementRoof()))
	{
		elr = (ElementRoof)el;
	}
	else if (el.bIsKindOf(ElementWall()))
	{
		elw = (ElementWall)el;
	}
	
// get zone 0 and collect contact faces
	Beam beams[0];
	beams=el.beam();
	PlaneProfile ppContact1, ppContact2;
	Body bdBeams[0], bdCombine;
	for (int i=0; i<beams.length();i++)
	{
		Beam bm = beams[i];
		if (bm.bIsDummy()) continue;
		Body bd = bm.realBody();
		//bd.vis(40);
		bdBeams.append(bd);
		bdCombine.combine(bd); // new approach
		// approach version 1.0
		//PlaneProfile pp1 = bd.extractContactFaceInPlane(pn1,dEps);//getSlice(pn1);//
		//pp1.shrink(-dEps);
		//if (pp1.area()>pow(dEps,2))
		//{
			//if (ppContact1.area()<pow(dEps,2))
				//ppContact1=pp1;
			//else
				//ppContact1.unionWith(pp1);
		//}
		
		//PlaneProfile pp2 = bd.extractContactFaceInPlane(pn2,dEps);//getSlice(pn2);//
		//pp2.shrink(-dEps);
		//if (pp2.area()>pow(dEps,2))
		//{
			//if (ppContact2.area()<pow(dEps,2))
				//ppContact2=pp2;
			//else
				//ppContact2.unionWith(pp2);
		//}		
	}
	if (elw.bIsValid())
		ppContact1= bdCombine.shadowProfile(pn1);
	else
		ppContact1= bdCombine.extractContactFaceInPlane(pn1,dEps);
	
	ppContact2= bdCombine.extractContactFaceInPlane(pn2,dEps);
	ppContact1.shrink(-dMerge );
	ppContact2.shrink(-dMerge );	
	ppContact1.shrink(dMerge );
	ppContact2.shrink(dMerge );


// wait state
	if (beams.length()<1)
	{
		Display dp(1);
		dp.textHeight(U(50));
		dp.draw(scriptName() + " " + T("|waiting for construction.|"), _Pt0,_XW,_YW,1,0,_kDeviceX);
		return;	
	}

	
	//ppContact1.vis(1);
	//ppContact2.vis(2);
	
// collect openings
	PLine plOpenings[0];
	// tsl definitions attached to an element  
	TslInst tsls[] = el.tslInst();

	// tsl definitions of the floor group
	Group gr=el.elementGroup();
	Group grFloor(gr.namePart(0)+"\\" + gr.namePart(1));
	Entity entsFloor[0];
	entsFloor = grFloor.collectEntities(true, TslInst(),_kModelSpace); 	
	for (int i=0;i<entsFloor .length();i++)
	{
		TslInst tsl = (TslInst)entsFloor[i];
		if (tsl.bIsValid() && tsls.find(tsl)<0 && tsl.entity().find(el)>-1)
			tsls.append(tsl);
	}
	for (int i=0;i<tsls .length();i++)
	{
		if (bDebug)reportMessage("\n" + tsls[i].scriptName());
		Map map = tsls[i].map();
		if (map.hasPLine("tslOpening")) 
		{
			PLine pl =map.getPLine("tslOpening");
			pl.projectPointsToPlane(pn1, vz);
			plOpenings.append(pl);
		}	
	}		
	
// from roof openings
	Entity ents[] = gr.collectEntities(true, OpeningRoof(),_kModelSpace);
	for (int i=0;i<ents .length();i++)
		if (ents[i].bIsKindOf(OpeningRoof()))
		{
			OpeningRoof op = (OpeningRoof)ents[i];
			plOpenings.append(op.plShape());	
		}
		
// from windows, doors and openings
	if (elw.bIsValid())
	{
		Opening op[] = elw.opening(); 
		for (int o=0;o<op.length();o++)
		{
			plOpenings.append(op[o].plShape());		
		}
	}
		
// get rings of contact and remove openings from list
	PLine plRings[]=ppContact1.allRings();
	int bIsOp[] = ppContact1.ringIsOpening();
	for (int o=0;o<plOpenings.length();o++)
	{	
		PlaneProfile ppOp(plOpenings[o]);
		for (int r=plRings.length()-1;r>=0;r--)
		{
			PlaneProfile pp(plRings[r]);
			pp.intersectWith(ppOp);
			if (pp.area()>pow(dEps,2))	plRings.removeAt(r);
		}
	}


// validate profiles
	if (beams.length()>0 && (ppContact1.area()<pow(dEps,2)))
	{
		reportMessage("\n" + scriptName() + " "+ T("|could not detect insulation area of element|") + " " + el.number());
		eraseInstance();
		return;	
	}

	
// collect other faces rings
	PLine plRings2[]=ppContact2.allRings();
	int bIsOp2[] = ppContact2.ringIsOpening();	


	
	ppContact1.vis(1);
	//ppContact2.vis(2);
	
	
// find rings which do intersect - if they do merge them to get the gros body of the insulation
	Body bdInsulations[0];
	for (int r=0; r<plRings.length();r++)	
	{
		PlaneProfile pp1(plRings[r]);
	// pline approach for roof elements
		if (elr.bIsValid())
			for (int q=0; q<plRings2.length();q++)
			{
				if (bIsOp2[q])
				{
					PlaneProfile pp2(plRings2[q]);
					pp2.vis(q);
					PlaneProfile ppTest = pp2;
					ppTest.intersectWith(pp1);
					if (ppTest.area()>pow(dEps,2))
					{
						pp1.unionWith(pp2);
						break;
					}
				}
			}			
		
		//plRings[r].vis(r);
		//continue;
		//pp1.vis(r);			
		pp1.shrink(dMerge );
		pp1.shrink(-2*dMerge );		
		pp1.shrink(dMerge );
		//pp1.vis(r);			

		PLine plRingsInsu[]=pp1.allRings();
		int bIsOpInsu[] = pp1.ringIsOpening();			
		PLine plContour;
		for (int i=0; i<plRingsInsu.length();i++)
			if (!bIsOpInsu[i] && plRingsInsu[i].area()>plContour.area())
				plContour =plRingsInsu[i];
			
		plContour.vis(211);
		
	// validate if not intersecting with any opening
		int bOk=true;
		for (int o=0;o<plOpenings.length();o++)
		{	
			PlaneProfile ppOp(plOpenings[o]);
			PlaneProfile pp(plContour);
			pp.intersectWith(ppOp);
			if (pp.area()>pow(dEps,2))
				bOk=false;	
		}
		if (!bOk)continue;


		PlaneProfile ppContour(el.coordSys());
		ppContour.joinRing(plContour,_kAdd);
	
	// bring to bottom
		if(elr.bIsValid())
		{
			ElementRoof elr = (ElementRoof)el;
			ppContour.transformBy(-vz*el.dBeamWidth());
			plContour.transformBy(-vz*el.dBeamWidth());
		}
		int nDir=1;
		if (elw.bIsValid())nDir*=-1;		
	// on debug	
		if (_bOnDebug || bDebug)
		{
			plContour.vis(2);
			ppContour.extentInDir(vx).vis(r);
			Body bd(plContour, vz*dThickness,nDir);
			//bd.vis(r);
			Beam beamsInt[] = bd.filterGenBeamsIntersect(beams);
			for (int i=0; i<beamsInt.length();i++)
			{
				//bdBeams[i].vis(i);
				bd.subPart(beamsInt[i].envelopeBody(false,true));			
			}
			bd.vis(r);
		}
		else
		{

			Sheet sh;
			sh.dbCreate(ppContour, dThickness,nDir)	;
			sh.assignToElementGroup(el,true,nZone, 'Z');
			sh.setColor(nColor);
			sh.setMaterial(sMat);
			sh.setName(T("|Insulation|"));
			Body bdSh = sh.envelopeBody();
			for (int i=0; i<bdBeams.length();i++)
			{
				Body bd =bdBeams[i];
				bd.intersectWith(bdSh);
				if (bd.volume() > beams[i].solidLength()*2*dEps*dThickness)
				{
					BeamCut bc(beams[i].ptCen(), beams[i].vecX(), beams[i].vecY(), beams[i].vecZ(), beams[i].solidLength(), beams[i].solidWidth(), beams[i].solidHeight(),0,0,0);
					sh.addToolStatic(bc);	
				}
			}		
		}	
			
		
	}
	
	if (!bDebug)
	{
		eraseInstance();
		return;	
	}






#End
#BeginThumbnail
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
)+ITX/5?B?__9
`



#End