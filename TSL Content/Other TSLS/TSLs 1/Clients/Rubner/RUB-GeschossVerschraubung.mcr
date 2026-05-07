#Version 8
#BeginDescription
/// Version 1.0   th@hsbCAD.de   15.01.2010
/// initial
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This Tsl connects floor beams with underlying wall element beams
/// </summary>

/// <insert=en>
/// Select one or multiple floor beams to insert the connecting drills
/// </insert>

/// <remark Lang=en>
/// Supports hsbBOM
/// </remark>

/// History
/// Version 1.0   th@hsbCAD.de   15.01.2010
/// initial


// basics and prop
	U(1,"mm");
	double dEps = U(0.01);
	String sArNY[] = {T("No"), T("Yes") };
	PropDouble dDiameter(0,U(12),T("|Diameter|"));
	PropDouble dLength(1,U(12),T("|Screw|") +" "+ T("|Length|") + " " + T("|(0=Automatic)|"));
			
	PropInt nColor(0,252,T("|Color|") );		
	PropString sDimStyle(0, _DimStyles, T("|Dimstyle|"));

// declare arrays for tsl cloning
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
	String sScriptname = scriptName();
		
// on insert
	if (_bOnInsert)
	{	
		PropDouble dMinOffsetBeamend(2,U(20),T("|End Offset Distribution|"));
		PropDouble dDistribution(3,U(1250),T("|Distribution Offset|"));
		PropDouble dEdgeOffset(4,U(0.01),T("|Offset from Edge|"));	
	
		String sArDistribution[] = { T("|Fixed Distribution|"), T("|Even Distribution|")};
		PropString sDistribution(1, sArDistribution, T("|Distribution|"));	
				
		if (insertCycleCount()>1) { eraseInstance(); return; }
		// show the dialog if no catalog in use
		if (_kExecuteKey == "")
			showDialog();			
		else
			// set properties from catalog
			setPropValuesFromCatalog(_kExecuteKey);	

		PrEntity ssE(T("|Select floor beams to connect|"), Beam());
		if (ssE.go())
			_Beam = ssE.beamSet(); 

		return;		
	}// end on insert_______________________________________________________________________________________________

// declare standards
	if (_Beam.length() < 1)
	{
		eraseInstance();
		return;
	}

// properties for cloning	
	dArProps.append(dDiameter);
	dArProps.append(dLength);
	nArProps.append(nColor);
	sArProps.append(sDimStyle);	
		
// this script has various modes
	// Mode = 0	insert mode, collects all possible connections and creates instances for each of them
	// Mode = 1  connector mode, holds all beams of a connection
	int nMode = _Map.getInt("Mode");	
		
// Mode 0
	if (nMode ==0)
	{
		PropDouble dMinOffsetBeamend(2,U(20),T("|End Offset Distribution|"));
		PropDouble dDistribution(3,U(1250),T("|Distribution Offset|"));
		PropDouble dEdgeOffset(4,U(0.01),T("|Offset from Edge|"));	
	
		String sArDistribution[] = { T("|Fixed Distribution|"), T("|Even Distribution|")};
		PropString sDistribution(1, sArDistribution, T("|Distribution|"));	
				
	// ints
		int nDistribution=sArDistribution.find(sDistribution,0);
				
	// get the associated floor elements
		ElementRoof elFloor[0];
		for (int b=0;b<_Beam.length();b++)
		{
			Element el = _Beam[b].element();
			// floor element	
			if (el.bIsKindOf(ElementRoof ()))
				elFloor.append((ElementRoof )el);
		}		
	
	// build a global floor body
		Body bdFloor;
		for (int e=0;e<elFloor.length();e++)
		{
			Vector3d vz = elFloor[e].vecZ();
			LineSeg ls = elFloor[e].segmentMinMax();
			Point3d pt[] = {ls.ptStart(),ls.ptEnd()};
			pt = Line(elFloor[e].ptOrg(),vz).orderPoints(pt);
			
		// get boxed realbody of element (no bevels). the realbody() on roofelement does not exist
			Body bd(elFloor[e].plEnvelope(),vz*abs(vz.dotProduct(ls.ptStart()-ls.ptEnd())),-1);
			if (pt.length()>1) bd.transformBy(vz*vz.dotProduct(pt[1]-elFloor[e].ptOrg()));
			//bd.vis(1);
			bdFloor.addPart(bd);		
		}	
	
	// transform the global floor body by the allowed tolerance to find underneath wall elements
		bdFloor.transformBy(-_ZW*U(1));
		//bdFloor.vis(1);
	
	// get all wall elements
		Group grElements [] = Group().allElementGroups();	
		ElementWall elWall[0];
		for (int e=0;e<grElements.length();e++)
		{
			Element elGr = grElements[e].elementLinked();
			// wall element	
			if (elGr.bIsKindOf(ElementWall()))
				elWall.append((ElementWall)elGr);
		}
	
	// find all wall elements interfering
		ElementWall elContact[0];	
		for (int e=0;e<elWall.length();e++)	
		{	
			//elWall[e].plOutlineWall().vis(4);
		// get boxed realbody of element (no bevels). the realbody() on element only works if model is shown
			Body bd(elWall[e].plOutlineWall(),elWall[e].vecY()*U(20000),1);
			bd.intersectWith(Body(elWall[e].plEnvelope(),elWall[e].vecZ()*U(5000),0));
			
			if (bd.hasIntersection(bdFloor))
				elContact.append(elWall[e]);	
			//bd.vis(4);		
		}
	
	// find all top plates of wall elements interfering
		Beam bmWall[0];
		for (int e=0;e<elContact.length();e++)
		{
			Beam bm[] = elContact[e].beam();
			bm = (-elContact[e].vecY()).filterBeamsPerpendicularSort(bm);
			for (int b=0;b<bm.length();b++)
				if (bm[b].realBody().hasIntersection(bdFloor))
					bmWall.append(bm[b]);
			//elContact[e].plOutlineWall().vis(6);		
		}
	
	// extract contact pp
		PlaneProfile ppWall;
		for (int b=0;b<bmWall.length();b++)
		{
	//		bmWall[b].realBody().vis(b);		
			PlaneProfile pp = bmWall[b].envelopeBody().shadowProfile(Plane(bmWall[b].ptCen(),_ZW));
			pp.shrink(dEdgeOffset);
			if (ppWall.area()<pow(dEps,2))
				ppWall=pp;
			else
				ppWall.unionWith(pp);			
		}	
		ppWall.vis(6);		
	
	
	// extract floor beam face
		PlaneProfile ppFloor;
		for (int b=0;b<_Beam.length();b++)
		{
			PlaneProfile pp = _Beam[b].envelopeBody().shadowProfile(Plane(_Beam[b].ptCenSolid(),_ZW));
			
			// an end shrinkage caused some troubles...
			//double dL = _Beam[b].solidLength();
			//CoordSys cs;
			// shrink it along the x-axis to protect beam end
			//cs.setToAlignCoordSys(_Beam[b].ptCenSolid(),_Beam[b].vecX(),_Beam[b].vecY(),_Beam[b].vecZ(),
			//	_Beam[b].ptCenSolid(),_Beam[b].vecX()*(dL-2*dMinOffsetBeamend+2*dEdgeOffset)/dL,_Beam[b].vecY(),_Beam[b].vecZ());
			//pp.transformBy(cs);
			
			pp.shrink(dEdgeOffset);
			//pp.vis(20);
			if (ppFloor.area()<pow(dEps,2))
				ppFloor=pp;
			else
				ppFloor.unionWith(pp);
				
		// extract the contact for this beam
			pp.intersectWith(ppWall);	
			//pp.vis(3);			
		
		// analyse rings
			PLine plRings[] = pp.allRings();
			int bIsOp[]=pp.ringIsOpening();	
			for (int r=0;r<plRings.length();r++)
			{
				if (!bIsOp[r])
				{
					PlaneProfile ppRing(plRings[r]);
					LineSeg ls=ppRing.extentInDir(_Beam[b].vecX());	
					double dL =	abs(_Beam[b].vecX().dotProduct(ls.ptStart()-ls.ptEnd()));		
					ls.vis(3);
				// distribute if length is > .5 distribution offset, otherwise place in center
					Point3d ptIns[0];
					if (dL<dDistribution*.5)
					{
						ptIns.append(ls.ptMid());
						ls.ptMid().vis(1);	
					}
					else
					{
						int n = (dL-2*dMinOffsetBeamend)/dDistribution+1;
						double dMyOffset = dDistribution;
						Point3d ptDrill;
						if(nDistribution==1)
						{
							if(n<=0)n=1;
							dMyOffset =(dL-2*dMinOffsetBeamend)/n;
							n++;
						}
						ptDrill = ls.ptMid() -.5*(n-1)*dMyOffset*_Beam[b].vecX();
						for (int p= 0;p<n;p++)
						{	
							ptDrill.vis(1);
							ptIns.append(ptDrill);
							ptDrill.transformBy(_Beam[b].vecX()*dMyOffset);
						}			
					}
				// create singles
					mapTsl.setInt("Mode",1);
					for (int p= 0;p<ptIns.length();p++)
					{
						ptAr.setLength(0);
						bmAr.setLength(0);
						
						bmAr.append(_Beam[b]);
						bmAr.append(bmWall);
						ptAr.append(ptIns[p]);
						tslNew.dbCreate(sScriptname, vUcsX,vUcsY,bmAr, entAr, ptAr, 
							nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance
						tslNew.transformBy(Vector3d(0,0,0));			
					}// next p
				}// not an opening ring
			}// next r		
		}// next b _Beam	
		eraseInstance();
		return;
	}
// end mode 0___________________________________________________________	


// Mode 1
	else if (nMode ==1)
	{
	// get the associated floor element
		ElementRoof elFloor;
		Element el = _Beam[0].element();
		assignToGroups(_Beam[0]);
		
		int bDelete; // flag if this instance needs to be erased
		// floor element	
		if (el.bIsKindOf(ElementRoof ()))
		{
			ElementRoof elFloor=(ElementRoof )el;
			Vector3d vx =elFloor.vecX();
			Vector3d vy =elFloor.vecY();
			Vector3d vz =elFloor.vecZ();

		// get start / end point drill and screw
			Point3d ptStart, ptEnd;
			Point3d ptTmp[0];
			Point3d ptLbi = _Pt0+elFloor.vecZ()*U(20000);
			for (int c= 0;c<2;c++)
			{
				for (int b= 0;b<_Beam.length();b++)
				{
					LineBeamIntersect lbi(ptLbi,elFloor.vecZ(),_Beam[b]);
					if (lbi.nNumPoints()>1)
					{
						ptTmp.append(lbi.pt1());
						ptTmp.append(lbi.pt2());					
					}	
					else if (lbi.nNumPoints()>0)
						ptTmp.append(lbi.pt1());
				}	
				ptLbi = _Pt0-elFloor.vecZ()*U(20000);	
			}
			ptTmp= Line(_Pt0,elFloor.vecZ()).projectPoints(ptTmp);
			ptTmp= Line(_Pt0,-elFloor.vecZ()).orderPoints(ptTmp);
			//for (int p= 0;p<ptTmp.length();p++)
			//	ptTmp[p].vis(p);
			
		// declare drill and add to beams
			if (ptTmp.length()>1)
			{
				ptStart=ptTmp[0];
				ptEnd=ptTmp[ptTmp.length()-1];					
				ptStart.vis(1);
				ptEnd.vis(2);
			
			// Display
				Display dp(nColor), dpPlan(nColor);
				dp.addHideDirection(vz);
				dpPlan.addViewDirection(vz);
				
			//	declare washer geometry 
				double dWasherDiameter=U(40), dWasherThickness=U(4);
				Body bdWasher(ptStart,ptStart+vz*dWasherThickness,dWasherDiameter/2);
				dp.draw(bdWasher);
				PLine plCirc(vz);
				plCirc.createCircle(_Pt0+vz*U(1000),vz,U(40));
				dpPlan.draw(PlaneProfile(plCirc),_kDrawFilled);
								
			// calculate the length of the screw  iterate steps
				double dScrewLength = dLength;
				if (dLength<=0)
				{
					dScrewLength =abs(vz.dotProduct(ptStart-ptEnd));
					dScrewLength +=dWasherThickness;
					// allow screw length in full 20mm steps
					int n = dScrewLength/U(20);	
					if (n*U(20)<dScrewLength)
						dScrewLength = (n)*U(20);
				}					
				String sScrewLengthMM;
				sScrewLengthMM.formatUnit(dScrewLength /U(1,"mm"),2,0);		
				
			// show the bold of the screw
				Body bdBolt(ptStart,ptStart-vz*dScrewLength, dDiameter/2);
				bdBolt.transformBy(vz*dWasherThickness);		
				
			// screwhead
				PLine plHex(vz);
				Point3d ptHex = ptStart+vx*dDiameter+vz*dWasherThickness;
				CoordSys csHex;
				csHex.setToRotation(60,vz,ptStart);
				plHex.addVertex(ptHex);
				for (int i=0;i<6;i++)
				{
					ptHex.transformBy(csHex);
					plHex.addVertex(ptHex);
				}
				plHex.close();
				bdBolt.addPart(Body(plHex,vz*dDiameter/1.5,1));			

			// beam tool
				Drill dr(ptStart,ptEnd, (dDiameter+U(10))/2);
				_Beam[0].addTool(dr);				
			
			// elemtools
				int nElemZones[] = {-1,1};
				PLine plNN(vz);
				plNN.createRectangle(LineSeg(_Pt0-0.5*(vx+vy)*U(40),_Pt0+.5*(vx+vy)*U(40)),vx,vy);
				plNN.vis(88);
				for (int i=0;i<nElemZones.length();i++)
				{
					ElemZone ez = elFloor.zone(nElemZones[i]);
					Point3d ptDr = _Pt0-ez.vecZ()*(ez.vecZ().dotProduct(_Pt0-ez.ptOrg()) -ez.dH());
					ptDr.vis(40);
					ElemDrill elDrill(nElemZones[i], ptDr, -ez.vecZ(), ez.dH(),U(40), 0);
					elFloor.addTool(elDrill);
					
					ElemNoNail elNN(nElemZones[i],plNN);
					elFloor.addTool(elNN);					
				}				
				dp.draw(bdBolt);	

			// compare key
				String sCompKey = scriptName()+"_"+sScrewLengthMM+"_"+"_"+dDiameter;
				setCompareKey(sCompKey);
			
			// output screw, sleeve, washer
				String sDiameterMM;
				sDiameterMM.formatUnit(dDiameter/U(1,"mm"),2,0);
				String sDiamMM ,sLMM ;

			// TslBom
				Map mapBOM;
				mapBOM.setString("Name", T("|Floor/Wall Connection|") );
				mapBOM.setInt("Qty", 1);
				//mapBOM.setDouble("Width", dXMain/U(1,"mm"));
				//mapBOM.setDouble("Length", dYMain/U(1,"mm"));				
				//mapBOM.setString("Mat", T("|Steel, zincated|"));	
				_Map.setMap("TSLBOM", mapBOM);
	
			// Sub parts
				Map mapShop,mapParts,mapPart;
				// connecting screw
				String sScrewType = T("|Wood Screw|");
				mapPart.setString("Name", sScrewType);		
				mapPart.setInt("Qty", 1);
				mapPart.setDouble("Length", dScrewLength/U(1,"mm"));		
				mapPart.setDouble("Height", dDiameter/U(1,"mm"));	
				mapPart.setString("Mat", T("|Steel, zincated|"));						
				mapParts.appendMap("part",mapPart);
				mapShop.setMap("parts",mapParts);
				Hardware( sScrewType , sScrewType , sScrewType  + " " + sDiameterMM+" x "+sScrewLengthMM, dScrewLength,dDiameter, 1,  T("|Steel, zincated|"), "");
				
				mapPart.setString("Name", T("|Washer|"));		
				mapPart.setInt("Qty", 1);
				mapPart.setDouble("Length", dWasherDiameter/U(1,"mm"));	
				mapPart.setDouble("Height", dWasherThickness /U(1,"mm"));	
				mapPart.setString("Mat", T("|Steel, zincated|"));						
				mapParts.appendMap("part",mapPart);
				mapShop.setMap("parts",mapParts);
				
				sDiamMM.formatUnit(dWasherDiameter/U(1,"mm"),2,0);		
				sLMM.formatUnit(dWasherThickness/U(1,"mm"),2,0);					
				Hardware( T("|Washer|"), T("|Washer|"), T("|Washer|") + " " + sDiamMM +" / " +sLMM + " / " +  (dWasherThickness /U(1,"mm")) , dWasherThickness, dWasherDiameter, 1,  T("|Steel, zincated|"), "");
	
				_Map.setMap("TslShop",mapShop);		
	
			}
			// no intersection points found
			else
				bDelete=true;	
		}// end valid floor element
		// no valid element
		else
			bDelete=true;
		
		if (bDelete || _bOnElementDeleted)
		{
			eraseInstance();
			return;	
		}			
	}// end mode 1
		
#End
#BeginThumbnail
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
`

#End
