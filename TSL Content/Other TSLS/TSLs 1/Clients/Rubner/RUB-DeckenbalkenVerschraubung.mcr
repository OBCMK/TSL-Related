#Version 8
#BeginDescription
/// Version 1.2   th@hsbCAD.de   15.01.2009
/// Darstellung auf Infolayer
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses TSL erzeugt eine Deckenbalkenverbindung
/// </summary>

/// <insert Lang=de>
/// Dieses TSL kann über die Auswahl mehrerer Elemente oder zwei zu verbindener Deckenbalken  eingefügt werden.
/// Die Lage der Verbindung ist frei verschieblich.
/// </insert>

/// <remark Lang=en>
/// Supports hsbBOM
/// </remark>

/// History
/// Version 1.2   th@hsbCAD.de   15.01.2009
/// Darstellung auf Infolayer
/// Version 1.1   th@hsbCAD.de   11.01.2009
/// Fräslinien in Öffnungen unterdrückt
/// Version 1.0   th@hsbCAD.de   11.01.2009
/// initial 

// basics and prop
	U(1,"mm");
	double dEps = U(0.01);
	String sArNY[] = {T("No"), T("Yes") };

	PropDouble dMinEdgeOffset(0,U(200),T("|Min Edge Offset|"));
	PropDouble dDistribution(1,U(1250),T("|Distribution Offset|"));
	PropDouble dDiameter(2,U(12),T("|Diameter|"));
	PropDouble dZOffset(3,U(0),T("|Offset from Center|"));	
	
	PropInt nColor(0,3,T("|Color|") );		
	PropString sDimStyle(0, _DimStyles, T("|Dimstyle|"));
		
// on insert
	if (_bOnInsert)
	{	
		if (insertCycleCount()>1) { eraseInstance(); return; }
		showDialog();
		
		Element el[0];
		PrEntity ssE(T("|Select floor elements|") + " " + T("|<Enter> to select two connecting beams|"), ElementRoof());
		if (ssE.go())
			el = ssE.elementSet(); 
		
		// beam selection
		Beam bm[0];
		if (el.length()<2)
		{
			bm.append(getBeam());
			bm.append(getBeam(T("|Select second beam|")));
			
			el.setLength(0);
			el.append(bm[0].element());
			el.append(bm[1].element());	
						
			// stopp
			if (!bm[0].vecX().isParallelTo(bm[1].vecX()) || !el[0].bIsValid() || !el[1].bIsValid())
			{
				eraseInstance();
				return;	
			}
		
			if (el[0]==el[1])
			{
				reportNotice(TN("|The beams must belong to different elements|"));
				eraseInstance();
				return;	
			}
			_Pt0 = getPoint();
			_Beam.append(bm[0]);
			_Beam.append(bm[1]);
			_Map.setInt("Mode",2);
		}
		_Element.append(el);
		return;		
	}// end on insert_______________________________________________________________________________________________

	Element el[0];
	el = _Element;
// this script has various modes
	// Mode = 0	collector mode, all element connections are deteced, each connection spot receives one separate instance
	// Mode = 1  separate instance for each sealing
	int nMode = _Map.getInt("Mode");


	// declare the tsl props
	TslInst tslNew;
	String sScriptName = scriptName(); // name of the script
	Vector3d vUcsX = _XW;
	Vector3d vUcsY = _YW;
	Beam bmAr[0];
	Entity entAr[0];
	Point3d ptAr[0];
	int nArProps[0];
	double dArProps[0];
	String sArProps[0];
	Map mapTsl;				
	nArProps.append(nColor);
	sArProps.append(sDimStyle);
	dArProps.append(dMinEdgeOffset);
	dArProps.append(dDistribution);
	dArProps.append(dDiameter);
	dArProps.append(dZOffset);
	
	dMinEdgeOffset.setReadOnly(true);
	dDistribution	.setReadOnly(true);
	
// mode 0: find adjacent elements
	if (nMode==0)
	{
		// find adjacents
		Element elA[0], elB[0];
		for (int a=0; a<el.length(); a++)	
		{	
			PlaneProfile ppA = PlaneProfile(el[a].plEnvelope());
			ppA.shrink(-U(10));
			for (int b=0; b<el.length(); b++)	
			{	
				if (a==b) continue;
				PlaneProfile ppB = PlaneProfile(el[b].plEnvelope());
				ppB.shrink(-U(10));
				ppB.intersectWith(ppA);
				if (ppB.area()>pow(dEps,2) && elA.find(el[b])<0)
				{
					ppB.vis(b);
					elA.append(el[a]);					
					elB.append(el[b]);
				}
			}// next f	
		}// next e

		
				
		mapTsl.setInt("Mode",1);
		for (int a=0; a<elA.length(); a++)	
		{
			entAr.setLength(0);
			entAr.append(elA[a]);
			entAr.append(elB[a]);
			tslNew.dbCreate(sScriptName , vUcsX,vUcsY,bmAr, entAr, ptAr, nArProps, dArProps, sArProps,_kModelSpace,mapTsl); 			
		}	
		eraseInstance();
		return;	
	}

// mode 1: test neighbouring elements
	else if (nMode==1 && el.length()>1)
	{
		entAr.setLength(0);
		entAr.append(el[0]);
		entAr.append(el[1]);
		
		PlaneProfile ppA = PlaneProfile(el[0].plEnvelope());
		ppA.shrink(-U(10));
		PlaneProfile ppB = PlaneProfile(el[1].plEnvelope());
		ppB.shrink(-U(10));		
		ppB.intersectWith(ppA);
		_Pt0 = ppB.extentInDir(el[0].vecX()).ptMid();
		ppB.vis(1);
		
		// get all beams
		Beam bm0[0],bm1[0];
		bm0 = el[0].beam();
		bm1 = el[1].beam();
		
		// collect all beams in the test area
		Beam bmC0[0], bmC1[0];
		for (int i=0;i<bm0.length();i++)
		{
			PlaneProfile ppBm = bm0[i].envelopeBody().shadowProfile(Plane(_Pt0,el[0].vecZ()));
			if (ppBm.intersectWith(ppB))
				bmC0.append(bm0[i]);	
		}
		for (int i=0;i<bm1.length();i++)
		{
			PlaneProfile ppBm = bm1[i].envelopeBody().shadowProfile(Plane(_Pt0,el[0].vecZ()));
			if (ppBm.intersectWith(ppB))
				bmC1.append(bm1[i]);	
		}		
		
		// test connecting beams for parallelism and valid connnecting length
		//dMinEdgeOffset
		Beam bmA[0], bmB[0];
		for (int a=0;a<bmC0.length();a++)	
		{	
			for (int b=0;b<bmC1.length();b++)			
			{
				Vector3d vx,vy0,vy1;
				vx = bmC0[a].vecX();
				vy0 = bmC0[a].vecX().crossProduct(-el[0].vecZ());
				vy1 = bmC1[b].vecX().crossProduct(-el[0].vecZ());
				PlaneProfile ppA = bmC0[a].realBody().shadowProfile(Plane(_Pt0,vy0));
				PlaneProfile ppB = bmC1[b].realBody().shadowProfile(Plane(_Pt0,vy1));
				ppB.intersectWith(ppA);
				
				if (ppB.area()>pow(dEps,2)  && vy0.isParallelTo(vy1))
				{
					// get all t-connected beams of each connection beam
					Beam bmT[0];
					bmT = bmC0[a].filterBeamsCapsuleIntersect(bm0);
					bmT.append(bmC1[b].filterBeamsCapsuleIntersect(bm1));					
					// subtract from connecting area
					// this method is inaccurate for sloped connections !
					for (int b=0;b<bmT.length();b++)	
					{
						if (bmC0.find(bmT[b])<0 && bmC1.find(bmT[b])<0)
						{
							PlaneProfile ppT = bmT[b].realBody().shadowProfile(Plane(_Pt0,vy0));	
							bmT[b].realBody().vis(5);
							ppB.subtractProfile(ppT);
						}
					}
					LineSeg ls = ppB.extentInDir(bmC0[a].vecX());
					double dL = abs(vx.dotProduct(ls.ptStart()-ls.ptEnd()));
					
					//ls.vis(3);
					//ppB.vis(b);
					
					// distribute
					if (dL>2*dMinEdgeOffset)
					{
						PLine plRings[] = ppB.allRings();
						int bIsOp[]=ppB.ringIsOpening();	
						Line ln(bmC0[a].ptCen(),bmC0[a].vecX());
						for (int r=0;r<plRings.length();r++)
						{
							if (!bIsOp[r])
							{
								PlaneProfile pp(plRings[r]);
								pp.vis(6);
								ls = pp.extentInDir(bmC0[a].vecX());
								ls.vis(3);
								dL = abs(vx.dotProduct(ls.ptStart()-ls.ptEnd()));
								if (dDistribution<=0)dDistribution.set(U(1250));
								int n = (dL-2*dMinEdgeOffset)/dDistribution+1;
								
								Point3d pt = ls.ptMid()-vx*(.5*(n-1)*dDistribution);
								for (int p=0;p<n;p++)
								{
									pt.vis(p);
									ptAr.setLength(0);
									// send single drill
									ptAr.append(pt);
									bmAr.append(bmC0[a]);
									bmAr.append(bmC1[b]);
									mapTsl.setInt("Mode",2);
									tslNew.dbCreate(sScriptName , vUcsX,vUcsY,bmAr, entAr, ptAr, nArProps, dArProps, sArProps,_kModelSpace,mapTsl); 			
									pt.transformBy(vx*dDistribution);										
								}
							}
						}// next r					
					}					
				}//next b		
			}// next a
		}
		eraseInstance();
		return;
	}// end mode 1
	
	
// mode 2: drill and cutouts
	else if (nMode==2 && _Beam.length()>1 && _Element.length()>1)
	{
		int nToolingIndex=0;
		
		assignToElementGroup(el[0],false,0,'I');
		assignToElementGroup(el[1],false,0,'I');
				
		Vector3d vx,vy,vz;
		vx = _Beam[0].vecX();
		vz = el[0].vecZ();
		vy = vx.crossProduct(-vz);		
		vx.vis(_Pt0,1);
		vy.vis(_Pt0,3);
		vz.vis(_Pt0,150);
	
		Point3d pt1,pt2;
		pt1 = _L0.closestPointTo(_Pt0);
		pt1.transformBy(_Beam[0].vecD(pt1-_Pt0)*.5*_Beam[0].dD(pt1-_Pt0));
		pt2 = _L1.closestPointTo(_Pt0);
		pt2.transformBy(_Beam[1].vecD(pt2-_Pt0)*.5*_Beam[1].dD(pt2-_Pt0));
		_Pt0 = (pt1+pt2)/2;

		Vector3d vy1 = pt1-_Pt0;
		vy1.normalize();
		
		Drill dr(pt1,pt2,dDiameter/2);
		_Beam[0].addTool(dr);
		_Beam[1].addTool(dr);
		
		Display dp0(nColor), dp1(nColor),dp0Model(252), dp1Model(252);
		dp0.elemZone(el[0],0,'I');
		dp1.elemZone(el[1],0,'I');	
		dp0.addViewDirection(vz);
		dp1.addViewDirection(vz);
			
		dp0Model.elemZone(el[0],0,'I');
		dp1Model.elemZone(el[1],0,'I');	
		dp0Model.addHideDirection(vz);
		dp1Model.addHideDirection(vz);
		
		// planview					
		double dSymSize = U(150);
		PLine pl(vz);
		pl.addVertex(_Pt0);
		pl.addVertex(_Pt0+vy1*dSymSize +vx*dSymSize/3);//(dDiameter+abs(vy.dotProduct(pt1-_Pt0)))
		pl.addVertex(_Pt0+vy1*dSymSize -vx*dSymSize/3);
		pl.close();
		pl.transformBy(vz*(vz.dotProduct(el[0].zone(1).ptOrg()-_Pt0)+el[0].zone(1).dH()));// always visible
		dp0.draw(PlaneProfile(pl),_kDrawFilled);
		
		CoordSys csRot;
		csRot.setToRotation(180,vz,_Pt0);
		pl.transformBy(csRot);
		dp1.draw(PlaneProfile(pl),_kDrawFilled);				
		
		// model
		double dPlateThickness = U(8);

		Body bd(pt1+vy1* 2*dPlateThickness,pt2-vy1* 2*dPlateThickness,dDiameter/2);
		dp0Model.draw(bd);
		
		//Plate
		Body bdPlate1(pt1,vx,vz,vy1,U(100),U(100), dPlateThickness,0,0,1);
		dp0Model.draw(bdPlate1);		

		Body bdPlate2(pt2,vx,vz,-vy1,U(100),U(100), dPlateThickness,0,0,1);
		dp1Model.draw(bdPlate2);		
		
		// add tools to sheets per element
		Point3d ptThis = pt1;
		for (int e=0;e<2;e++)
		{
			Element elThis=el[1];
			if (PlaneProfile(el[0].plEnvelope()).pointInProfile(ptThis)==_kPointInProfile)
				elThis = el[0];
			ptThis.vis(e);
			Sheet sh[0];
			sh = elThis.sheet();	
						
			// mounting holes
			PLine plMount(vz);
			double dXMount = U(50);
			plMount.createRectangle(LineSeg(ptThis+(vx+vy)*dXMount,ptThis-(vx+vy)*dXMount),vx,vy);
			plMount.transformBy(_Beam[0].vecD(ptThis-_Pt0)*dXMount);
			plMount.vis(3);
			SolidSubtract sosu(Body(plMount,vz*U(1000),1));
			sosu.cuttingBody().vis(5);			
			
			for (int s=0;s<sh.length();s++)
				if (sh[s].envelopeBody().hasIntersection(sosu.cuttingBody()))
					sh[s].addTool(sosu,_kSubtract);	
			
			PlaneProfile ppMount(plMount);

			ppMount.intersectWith(elThis.profNetto(1));
			elThis.profNetto(1).vis(e);
			if (ppMount.area()>pow(dEps,2))
			{	
				ElemMill mill(1, plMount, elThis.zone(1).dH(), nToolingIndex, -1, _kTurnAgainstCourse, _kOverShoot);
				elThis.addTool(mill);	
			}
			ptThis = pt2;
		}// next e		
		
		
		
		// OUTPUT	
	// excel output
		String sModel =  T("|Floor Connector|");	
		model(sModel);
		material(T("|Steel, zincated|"));	

		double dScrewLength = vy1.dotProduct(pt1-pt2);
		dScrewLength+=U(20)+dPlateThickness; // nut height, steel height
		// allow screw length in full 20mm steps
		int n = dScrewLength/U(20);	
		if (n*U(20)<dScrewLength)
			dScrewLength = (n+1)*U(20);
		String sScrewLengthMM;
		sScrewLengthMM.formatUnit(dScrewLength /U(1,"mm"),2,0);

	// the compare key
		String compKey = scriptName()+"_"+sScrewLengthMM+"_"+dDiameter;	
		setCompareKey(compKey);	


	// TslBom
		Map mapBOM;
		mapBOM.setString("Name", sModel );
		mapBOM.setInt("Qty", 1);	
		mapBOM.setString("Mat", T("|Steel, zincated|"));	
		_Map.setMap("TSLBOM", mapBOM);		

	// Sub parts
		Map mapShop,mapParts,mapPart;
		// short connecting screw
		mapPart.setString("Name", T("|Screw|"));		
		mapPart.setInt("Qty", 1);
		mapPart.setDouble("Length", dScrewLength/U(1,"mm"));		
		mapPart.setDouble("Height", dDiameter/U(1,"mm"));	
		mapPart.setString("Mat", T("|Steel, zincated|"));						
		mapParts.setMap("part",mapPart);
		mapShop.setMap("parts",mapParts);
		_Map.setMap("TslShop",mapShop);	
			
		Hardware( T("|Screw|"), T("|Screw|"), T("|Screw|") + "M12 x "+sScrewLengthMM, dScrewLength , U(12), 1,  T("|Steel, zincated|"), "");


	// 				
		
	}	
// standards


#End
#BeginThumbnail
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
3`%%%%`!1110`4444`%%%%`'_V444
`


#End
