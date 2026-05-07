#Version 8
#BeginDescription
version  value="1.1" date="11apr13" author="th@hsbCAD.de">
Symbol text in shopdrawings always aligned in reading direction

/// This TSL calculates the required lifting system depending from the given parameters, the panel weight and it's point of gravity
/// One can release the lifting device collection into individual devices. Released devices are not sensitive to the point of gravity!















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This TSL calculates the required lifting system depending from the given parameters, the panel weight and it's point of gravity
/// One can release the lifting device collection into individual devices. Released devices are not sensitive to the point of gravity!
/// </summary>

/// <insert Lang=en>
/// Select panel(s)
/// </insert>

/// History
///<version  value="1.1" date="11apr14" author="th@hsbCAD.de">Symbol text in shopdrawings always aligned in reading direction</version>
///<version  value="1.0" date="24sep13" author="th@hsbCAD.de">initial</version>


// basics and props
	U(1,"mm");	
	double dEps =U(.1);
	String sArNY[] = {T("|No|"),T("|Yes|")};
	int bDebug = false;

// define double click action execute key
	String sDoubleClickAction = "TslDoubleClick";

	String sOffsetEdgeName=T("|Offset Lifting Direction|");
	PropDouble dOffsetEdge(0, U(130), sOffsetEdgeName);	
	double dMinOffsetEdge = U(130);
	double dDoubleDrillDist = U(100);
		
	String sDiameterName=T("|Diameter Drill|");
	PropDouble dDiameter (1, U(30), sDiameterName);	

	String sRangeOverrideName=T("|Range Override|");
	PropDouble dRangeOverride(2, 0, sRangeOverrideName);	

	String sLiftingSystemName=T("|Lifting System|");
	String sLiftingSystemShorts[] = {"W", "FR"};
	String sLiftingSystems[] = {T("|Wall|"), T("|Floor/Roof|")};
	PropString sLiftingSystem(0, sLiftingSystems, sLiftingSystemName);	
	sLiftingSystem.setDescription(T("|Defines the lifting system.|"));

// declare the tsl props
	TslInst tslNew;
	Vector3d vUcsX = _XW;
	Vector3d vUcsY = _YW;
	GenBeam gbAr[1];
	Entity entAr[0];
	Point3d ptAr[1];
	int nArProps[0];
	double dArProps[0];
	String sArProps[0];
	Map mapTsl;
	String sScriptname = scriptName();	

	String sOPMKey = "Individual";
		
// bOnInsert
	if(_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }
		
		
	// the catalog entry name
		String sEntry = _kExecuteKey;	
	// individual insertion is decided upon catalog name
		int nIndividual;//{"FB/W", "FD","VLS"};
		String sEntryUpper=sEntry;
		sEntryUpper.makeUpper();
		if (sEntryUpper.find("INDIV",0)>-1)
		{
			if(sEntryUpper.find(sLiftingSystemShorts[0],0)>-1)	nIndividual=1;
			else if (sEntryUpper.find(sLiftingSystemShorts[1],0)>-1)	nIndividual=2;
			else
			{
				reportMessage("\n" + T("|Invalid catalog entry name, the name must contain 'FB', 'FD', or 'VLS'|"));
				eraseInstance();
				return;	
			}
		}
		//reportMessage("\nnInd:" + nIndividual + " catalog: " + sEntry);
		Sip sips[0];
		
	// distribution  selection___________________distribution  selection________________________________distribution  selection
		if (nIndividual==0)
		{	
		// show the dialog if no catalog in use
			if (sEntry  == "")
			{
				showDialog();		
				sEntry = 	T("|_LastInserted|");
			}	
			else
				// set properties from catalog
				setPropValuesFromCatalog(_kExecuteKey);
			
		// selection set
			Entity ents[0];
			PrEntity ssE(T("|Select panels or elements which contain panels|"), Sip());	
			ssE.addAllowedClass(Element());
			if (ssE.go())
				ents= ssE.set();	
	
		// collect sips	
			for(int i = 0;i <ents.length();i++)
			{
				if(ents[i].bIsKindOf(Sip()))
				{
					Sip sip = (Sip)ents[i];
					if (sips.find(sip)<0)sips.append(sip);
				}
				else if(ents[i].bIsKindOf(Element()))
				{
					Element el = (Element)ents[i];
					Sip childs[]=el.sip();
					for(int c= 0;c<childs.length();c++)
					{
						Sip sip = childs[c];					
						if (sips.find(sip)<0) sips.append(sip);
					}					
				}
			}
	
		// remove those sips which do have already an instance attached
			for(int i = sips.length()-1;i>=0;i--)
			{
				Entity ents[] = sips[i].eToolsConnected();
				for(int c= 0;c<ents.length();c++)	
				{
					TslInst tsl = (TslInst)ents[c];
					if (tsl.bIsValid() && scriptName() == tsl.scriptName())
					{
						reportMessage("\n" + T("|Panel|") + " " +sips[i].posnum() + ": " + T("|Tool already attached.|"));
						sips.removeAt(i);
						break;	
					}	
				}
				
			}
	
		// remove those sips which do have already an instance attached
			for(int i = sips.length()-1;i>=0;i--)
			{
				Entity ents[] = sips[i].eToolsConnected();
				for(int c= 0;c<ents.length();c++)	
				{
					TslInst tsl = (TslInst)ents[c];
					if (tsl.bIsValid() && scriptName() == tsl.scriptName())
					{
						reportMessage("\n" + T("|Panel|") + " " +sips[i].posnum() + ": " + T("|Tool already attached.|") + " " + T("|Panel will be removed from selection set|"));
						sips.removeAt(i);
						break;	
					}	
				}
				
			}
		}// END IF distribution selection
	// individual  selection___________________individual selection________________________________individual selection
		else if(nIndividual>0)
		{
			setOPMKey(sOPMKey );

			
			int nLiftingSystem = nIndividual-1;
			/*String sLiftingOverrides[0];
			if (nLiftingSystem==0)		sLiftingOverrides=sFBOverrides;	
			if (nLiftingSystem==1)		sLiftingOverrides=sFBOverrides;	
			*/
		
		
		// preset properties
			setPropValuesFromCatalog(sEntry);

			sLiftingSystem.set(sLiftingSystems[nLiftingSystem]);
			sLiftingSystem.setReadOnly(true);	
			setCatalogFromPropValues(T("|_LastInserted|"));
			showDialog();
		
			sips.append(getSip());
			ptAr[0]= getPoint();
			mapTsl.setInt("mode",1);		
			
		}
		
	// create tsl
		for(int i = 0;i <sips.length();i++)
		{
			gbAr[0] = sips[i];
			vUcsX = sips[i].vecY();
			vUcsY = sips[i].vecY();
			if (nIndividual==0)ptAr[0] = sips[i].ptCen();
			tslNew.dbCreate(sScriptname, vUcsX,vUcsY,gbAr, entAr, ptAr, 
					nArProps, dArProps, sArProps,_kModelSpace, mapTsl);
			if (tslNew.bIsValid())
			{
				tslNew.setPropValuesFromCatalog(sEntry);
			}	
		}
		
		eraseInstance();
		return;
	}
// end on insert
	
// validate
	if (_Sip.length()<1)
	{
		eraseInstance();
		return;	
	}
	_Sip.setLength(1);

// mode
	int nMode = _Map.getInt("mode");
	
// standards	
	Sip sip = _Sip[0];
	Vector3d vx = sip.vecX();
	Vector3d vy = sip.vecY();
	Vector3d vz = sip.vecZ();	
	double dH = sip.dH();	
	
	String sReportPrefix=scriptName() + " " + T("|Panel|")+  " " +sip.posnum() + ": ";	
	
	Body bd = sip.realBody();	
	assignToGroups(sip);
	
// ref point
	Point3d ptCen = bd.ptCen();	
	double dDepth = dH;	

// collect the weight from property set, if this fails use 471kg/m³
	//Map mapPropSet = sip.getAttachedPropSetMap("propertyname");
	//double dNetWeight =mapPropSet.getDouble("weight_net");
	//if (dNetWeight<dEps) 
	double dNetWeight = sip.realBody().volume()*471/(U(1000)*U(1000)*U(1000));

// collect all surface quality style entries
	String sSQNames[] = SurfaceQualityStyle().getAllEntryNames();
	int nQualities[0];	
	for (int i=0;i<sSQNames.length();i++)
	{
		SurfaceQualityStyle sq(sSQNames[i]);
		nQualities.append(sq.quality());
	}	
// order by quality
	for (int i=0;i<sSQNames.length();i++)
		for (int j=0;j<sSQNames.length()-1;j++)
			if (nQualities[j]>nQualities[j+1])
			{
				nQualities.swap(j,j+1);
				sSQNames.swap(j,j+1);	
			}

// surface quality overrides
	String sSQRTop=sip.surfaceQualityOverrideTop();
	String sSQRBot=sip.surfaceQualityOverrideBottom();
	int nSQRTop = sSQNames.find(sSQRTop);
	int nSQRBot = sSQNames.find(sSQRBot);

// set the reference side for the lifting device
	Vector3d vzDrill = -vz;
	if (nSQRTop<nSQRBot)vzDrill*=-1;

// define a pline cross for visualization
	PLine plCross(vz);
	plCross.addVertex(_Pt0);
	plCross.addVertex(_Pt0-vx*dDiameter*.7);
	plCross.addVertex(_Pt0+vx*dDiameter*.7);
	plCross.addVertex(_Pt0);
	plCross.addVertex(_Pt0-vy*dDiameter*.7);
	plCross.addVertex(_Pt0+vy*dDiameter*.7);

// Display
	int nColor=4;
	Display dp(nColor);
	dp.textHeight(U(40));

// declare dim request map
	Map mapRequests;
	
// rotate by 45°
	CoordSys csRot;
	csRot.setToRotation(45,vz,_Pt0);
	plCross.transformBy(csRot);

// get lifting system
	int nLiftingSystem = sLiftingSystems.find(sLiftingSystem);// 0 = wall, 1 = floor/roof
	int bDoubleDrill;//=nLiftingSystem==1;
	
// add flip trigger if qualities are equal
	if (nSQRTop==nSQRBot)
	{
		String sTriggerFlipSide = T("|Flip Side|");
		int bFlip = _Map.getInt("flip");
		addRecalcTrigger(_kContext, sTriggerFlipSide );
		if (_bOnRecalc && _kExecuteKey==sTriggerFlipSide ) 
		{
			if (bFlip)	bFlip =false;
			else bFlip=true;
			_Map.setInt("flip",bFlip);		
		}
		if (bFlip)vzDrill*=-1;
	}
	

// declare output quantity and type
	int nQty;
	String sDeviceSystem = sLiftingSystemShorts[nLiftingSystem];;

// individual device________________________________________________________________________________________________________
	if (nMode==1)
	{
		setOPMKey(sOPMKey);
		setEraseAndCopyWithBeams(_kBeam0);

		
		if (bDebug)reportMessage("\nLN 487: transforming _Pt0 by " + .5*dH);
				
		_Pt0 = _Pt0-vzDrill*(vzDrill.dotProduct(_Pt0-sip.ptCen())+.5*dH);
		_Pt0.vis(6);


	// flag if other devices need a remote update
		int bRemote;
		if ( _kNameLastChangedProp ==sLiftingSystemName)
			bRemote=true;


	// remote control of potential other connectors
		if (bRemote && !_bOnDbCreated)//bRemote) && _kExecutionLoopCount==0
		{
			String sScriptName = scriptName();
			sScriptName.makeUpper();
			TslInst tslAll[0];
			TslInst tslDisplay;
			Entity ents[] = Group().collectEntities( 0, TslInst(), _kModelSpace);
			for ( int n = 0; n < ents.length(); n++)
			{
				TslInst tsl = (TslInst)ents[n];
				String sNScriptName=tsl.scriptName();
				sNScriptName.makeUpper();
				if (tsl.bIsValid() && tsl.genBeam().find(sip)>-1)
				{
					Map map = tsl.map();
					if (tsl!=_ThisInst && sNScriptName==sScriptName)
					{
						tsl.setPropString(0,sLiftingSystem);
						tslAll.append(tsl);
					}
				}
			}
		}
		
		Vector3d vecNormal = _Pt0-ptCen;
		vecNormal.normalize();

		int bDoubleDrill; // not used yet
		Point3d ptDrills[0];
		if (!bDoubleDrill)
			ptDrills.append(_Pt0);
		else
		{	
		// orthogonal to lifting rope		
	
		// align to 45° grain
			Vector3d vxGrainAlign = sip.woodGrainDirection();
			if (vecNormal.dotProduct(vxGrainAlign)<0)vxGrainAlign*=-1;
			//double dAngle = 	
			Vector3d vecPerp = vxGrainAlign .crossProduct(vz);
			CoordSys csRot;
			double dAngle=45;
			if ( vecNormal.crossProduct(vz).dotProduct(vxGrainAlign)<0)dAngle*=-1;
			csRot.setToRotation(dAngle,vz,_Pt0);
			vecPerp.transformBy(csRot);
			
			//double d = .5*(dDoubleDrillDist+dDiameter);
			double d = .5*(dDiameter);
			ptDrills.append(_Pt0-vecPerp*d);	
			ptDrills.append(_Pt0+vecPerp*d);	
		}
		
	// add drills
		for (int p=0;p<ptDrills.length();p++)
		{
			Drill dr(ptDrills[p]-vzDrill*dEps,ptDrills[p]+vzDrill*dDepth,dDiameter/2);
			sip.addTool(dr);
			
		// visualize the loaction by a cross
			plCross.transformBy(ptDrills[p]-plCross.ptStart());
			dp.draw(plCross);

		// publish pline in a request map
			Map mapRequest;
			mapRequest.setInt("Color", 5);
			mapRequest.setVector3d("AllowedView", vz);				
			mapRequest.setPLine("pline", plCross);	
			mapRequests.appendMap("DimRequest",mapRequest);			
		}		
		nQty=1;
	}
	
// device collection mode________________________________________________________________________________________________________	
	else
	{		
	// the graphical location of the hook
		Point3d ptHook = ptCen;
	
	// add triggers to select lifting system via context
		for (int i=0;i<sLiftingSystems.length();i++)
		{
			String sTriggerLiftingSystem;
			if (i==nLiftingSystem) sTriggerLiftingSystem= "[x]  " + sLiftingSystems[i];
			else sTriggerLiftingSystem= "     " + sLiftingSystems[i];
			addRecalcTrigger(_kContext, sTriggerLiftingSystem);
			if (_bOnRecalc && _kExecuteKey==sTriggerLiftingSystem) 
			{
				sLiftingSystem.set(sLiftingSystems[i]);
				nLiftingSystem = sLiftingSystems.find(sLiftingSystem);	
				setExecutionLoops(2);
			}	
		}

	//  for lifting types standard
		int bOnAxis = _Map.getInt("onAxis");
		{
			if (bDebug)reportMessage("\nLN 504: setting _Pt0 to center");
		
			_Pt0 =ptCen;
			
		// add axis drill trigger: 
			String sTriggerAxis= T("|Lifting Devices on Axis|");
			if (bOnAxis) sTriggerAxis= T("|Lifting Devices not on Axis|");
			addRecalcTrigger(_kContext, sTriggerAxis);
			if (_bOnRecalc && _kExecuteKey==sTriggerAxis) 
			{
				if (bOnAxis)
				{
					_Map.setInt("onAxis",false);	
				}	
				else
					_Map.setInt("onAxis",true);
				setExecutionLoops(2);		
			}
		}

	// limit to min offset edge
		if (dOffsetEdge<dMinOffsetEdge)
		{
			dOffsetEdge.set(dMinOffsetEdge);
			reportMessage("\n" +sReportPrefix + sOffsetEdgeName + " " + T("|corrected to|") + " " + dMinOffsetEdge );
		}

	
	// get shadow, contour and validation
		PlaneProfile ppShadow = bd.shadowProfile(Plane(ptCen,vz));
		PLine plRings[]=ppShadow .allRings();
		int bIsOp[] = ppShadow .ringIsOpening();
		// the contour should not contain any opening/drill with its approx size
		PlaneProfile ppContour(CoordSys(ptCen,vx,vy,vz));
		for (int r =0;r<plRings.length();r++)
			if (!bIsOp[r])	ppContour.joinRing(plRings[r],_kAdd);
		ppContour.shrink(dOffsetEdge);		
		for (int r =0;r<plRings.length();r++)
			if (bIsOp[r] && plRings[r].area()>pow(dDiameter,2))	ppContour.joinRing(plRings[r],_kSubtract);	
	
		ppContour.vis(2);
	
	// validate offsetd contour, for small panels remove tool
		if (ppContour.area()<pow(dEps,2))
		{
			reportMessage("\n"+ sReportPrefix + T("|Dimensions do match lifting distribution|") + "\n" + T("|Tool will be deleted.|"));
			eraseInstance();
			return;
		}
	
	// validate distribution width
		PLine plRange;
		plRange.createRectangle(ppContour.extentInDir(vx),vx,vy);
		PlaneProfile ppRange(plRange);
		LineSeg seg = ppRange.extentInDir(vx);
		double dX = abs(vx.dotProduct(seg.ptStart()-seg.ptEnd()));
		double dY = abs(vy.dotProduct(seg.ptStart()-seg.ptEnd()));
		Vector3d vxMain = vx;
		double dMaxRange=dX;
		if (dY>dX)
		{
			dMaxRange=dY;
			vxMain=vy;
		}
		Vector3d vyMain= vxMain.crossProduct(-vz);		
		seg.vis(3);
		
	// override distribution width and vectors if this instance has an additional lifting device	
		if (_Map.hasVector3d("vxLift"))
		{
			vyMain = _Map.getVector3d("vxLift");
			vxMain = vyMain.crossProduct(vz);
			dMaxRange = abs(vxMain.dotProduct(seg.ptStart()-seg.ptEnd()));
		}	
		

		//plValidation.vis(3);
	
	// the max range will be 3/5 of the max width but limited to an absoulte maximum
		dMaxRange = dMaxRange/5*3;
		double dMaximum = U(6000);	
		if (dMaxRange>dMaximum)dMaxRange =dMaximum;
	
	// remove openings
		plRings=ppContour.allRings();
		bIsOp = ppContour.ringIsOpening();
		for (int r=plRings.length()-1;r>=0;r--)
			if (bIsOp[r])plRings.removeAt(r);
		
	// recompose, version 1.4: openings are removed from the contour to snap to
		ppContour.removeAllRings();
		for (int r=plRings.length()-1;r>=0;r--)
			ppContour.joinRing(plRings[r],_kAdd);				
			
	// collect intersection points of contour rings with two planes at the end of the distribution range
		Point3d ptsInt[0];
		Plane pns[]={Plane(ptCen-vxMain*.5*dMaxRange, vxMain),Plane(ptCen+vxMain*.5*dMaxRange, vxMain)};
		for(int i=0;i<pns.length();i++)
		{
			Point3d pts[0];
			for(int r=0;r<plRings.length();r++)
			{
				pts.append(plRings[r].intersectPoints(pns[i]));	
			}
			pts = Line(pns[i].ptOrg(),vyMain).orderPoints(pts);
			if (pts.length()>0)ptsInt.append(pts[0]);
			if (pts.length()>1)ptsInt.append(pts[pts.length()-1]);		
		}
				
	// collect distance to center of gravity to distinguish the radius
		double dRadiuss[0];
		for(int i=0;i<ptsInt.length();i++)
		{
			PLine pl (ptCen, ptsInt[i]);
			//pl.vis(i);
			dRadiuss.append(pl.length());
			ptsInt[i].vis(30);
		}
		
	// select the average radius
		double dRadius;//=dMaxRange;
		for(int i=0;i<dRadiuss.length();i++)
			dRadius+=dRadiuss[i];
			
		if (dRadiuss.length()>0)
			dRadius/=dRadiuss.length();
		else
			dRadius=dMaxRange;
		if (dRadius>dMaxRange/2)dRadius = dMaxRange/2;
		
		dRangeOverride.setDescription(T("|Sets an override of the allowed 3/5 rule.|") + " " + T("|Current radius|") + ": " + dRadius);
	// use override instaed if defined
		if (dRangeOverride>0)
			dRadius=dRangeOverride/2;	
		
		
		
	// circle
		PLine plCircle;
		plCircle.createCircle(ptCen,vz,dRadius);
		plCircle.vis(6);	
		
	// collect intersection points of gravity circle with contours
		Point3d ptsLoc[0];	
		Point3d pts[0];
		if (bOnAxis)
		{
			ptsLoc.append(ptCen-vxMain*dRadius);
			ptsLoc.append(ptCen+vxMain*dRadius);
			ptsInt=ptsLoc;
		}
		else
			for(int r=0;r<plRings.length();r++)
			{
				Point3d pts[] = plRings[r].intersectPLine(plCircle);
				for(int p=0;p<pts.length();p++)
					pts[p].vis(p);
				ptsLoc.append(pts);	
			}
		
		
	// snap potential locations closest to default intersections
		Point3d ptsTest[0];
		Point3d ptsLift[0];
		ptsTest = ptsLoc;	
		for(int j=0;j<ptsInt.length();j++)
		{
			Point3d pt=ptsInt[j];
			if (ptsTest.length()>0)pt=ptsTest[0];
			double dMin = dMaxRange;
			int nIndex;
			for (int i=ptsTest.length()-1;i>=0;i--)
			{
				double d = Vector3d(ptsTest[i]-ptsInt[j]).length();
				if (d<dMin )
				{
					dMin =d;
					pt = ptsTest[i];	
					nIndex=i;
				}
			}
			
		// remove found index from list of available test points
			ptsTest.removeAt(nIndex);pt.vis(211);	
			ptsLift.append(pt);		
		}	

	// on a wall system take the two upmost points ____________WALL____________WALL____________WALL____________WALL____________WALL
		Vector3d vxLift;
		if (nLiftingSystem ==0)
		{		
		// set the lifting direction
			
			if (_Map.hasVector3d("vxLift"))
				vxLift = _Map.getVector3d("vxLift");
			else if(vz.isParallelTo(_ZW))vxLift = _YW;// wall panel in XY-Worldplane	
			else if(vz.isPerpendicularTo(_ZW)) vxLift = _ZW;
			else
			{
				reportMessage("\n"+ sReportPrefix + T("|Panel is not aligned like a wall panel|") + "\n" + T("|Tool will be deleted.|"));
				eraseInstance();
				return;
			}
		
		
		// if the weight is below 1000kg and the length does not exceed 5.5m apply only one device
			Vector3d vyLift = vxLift.crossProduct(-vz);
			vyLift.vis(_Pt0,3);
			LineSeg seg = ppContour.extentInDir(vxLift);
			double dX = abs(vxLift.dotProduct(seg.ptStart()-seg.ptEnd()));
			double dY = abs(vyLift.dotProduct(seg.ptStart()-seg.ptEnd()));
			double dL = bd.lengthInDirection(vyLift);

		// order lifting points
			ptsLift = Line(_Pt0,-vxLift).orderPoints(ptsLift);
			if (ptsLift.length()>1)ptsLift.setLength(2);	
				
		// order location points and remove those below the point of gravity
			ptsLoc = Line(_Pt0,-vxLift).orderPoints(ptsLoc);
			for (int p=ptsLoc.length()-1;p>=0;p--)
				if (vxLift.dotProduct(ptsLoc[p]-ptCen)<0)
					ptsLoc.removeAt(p);	
		
		// snap to upper edge if dXLift>dYLift
			if (dX>dY)
			{
				plRings = ppContour.allRings();
				if (plRings.length()>0)
				{
					for(int p=0; p<ptsLift.length();p++)	
					{
						Point3d pts[] =plRings[0].intersectPoints(Line(ptsLift[p],-vxLift));
						if (pts.length()>0)	ptsLift[p] =pts[0];
						ptsLift[p].vis(3);
					}
				}

			}
		
					
		// for double system // depreciated
			if (0)
			{
				ptsLift = Line(_Pt0,vyLift).orderPoints(ptsLift);
				ptsLoc = Line(_Pt0,vyLift).orderPoints(ptsLoc);
				
				Point3d ptNew;
				if (ptsLift.length()>1)
				{
					ptNew=ptsLift[0]+vyLift*U(400);
					ptsLift.append(ptNew);
					ptNew=ptsLift[1]-vyLift*U(400);
					ptsLift.append(ptNew);
				}

				if (ptsLoc .length()>1)
				{
					ptNew=ptsLoc [0]+vyLift*U(400);
					ptsLoc .append(ptNew);
					ptNew=ptsLoc [1]-vyLift*U(400);
					ptsLoc .append(ptNew);
				}									
			}			
							
			
				
			ptHook.setToAverage(ptsLift);
			ptHook.transformBy(vxLift*dOffsetEdge);	
			
			
		// add additional lifting direction trigger
		 	if(!_Map.hasVector3d("vxLift"))
			{
				String sTriggerAdditionalLift= T("|Add additional Lifting Direction|");
				addRecalcTrigger(_kContext, sTriggerAdditionalLift);
				int bCreateSingles;
				if (_bOnRecalc && _kExecuteKey==sTriggerAdditionalLift) 
				{
					setCatalogFromPropValues(T("|_LastInserted|"));	
					PrPoint ssP("\n"+ T("|Select point closed to edge|"),ptHook); 
					if (ssP.go()==_kOk)
					{ // do the actual query
						ptAr[0] = ssP.value(); // retrieve the selected point
						gbAr[0]=sip;
						Vector3d vxNewLift = vyLift;
						if (vxNewLift.dotProduct(ptAr[0]-ptCen)<0)vxNewLift*=-1;
						mapTsl.setVector3d("vxLift", vxNewLift);
						tslNew.dbCreate(sScriptname, vUcsX,vUcsY,gbAr, entAr, ptAr, 
							nArProps, dArProps, sArProps,_kModelSpace, mapTsl);	
						if (tslNew.bIsValid())
							tslNew.setPropValuesFromCatalog(T("|_LastInserted|"));
					}				
				}
			}			
		}	
		// END WALL_______________END WALL_______________END WALL_______________END WALL_______________END WALL_______________END WALL_______________
		
		
	
		
	// draw potential other locations and detect if grips are desired for custom locations
		int bShowGrips = ptsLift.length()<ptsLoc.length();
	
	// reset grips when mode changes
		if (_kNameLastChangedProp == sLiftingSystemName || _kNameLastChangedProp == sRangeOverrideName)
		{
			_PtG.setLength(0);
			_Map.setInt("bShowOptional", false);
		}
						
	// assign grips
		if (bShowGrips && _PtG.length()<1)
			_PtG.append(ptsLift);
		else if (!bShowGrips)
			_PtG.setLength(0);
			
	// if one of the grips has been dragged snap to the nearest potential location
		if (_kNameLastChangedProp.find("_PtG",0)>-1)
		{
		// get grip index
			String s = _kNameLastChangedProp;
			int index = (s.right(s.length()-4)).atoi()	;
			double dMin = dMaximum;
			int nIndexLoc;
			for(int i=0;i<ptsLoc.length();i++)
			{
				double d=Vector3d(ptsLoc[i]-_PtG[index]).length();
				if (d<dMin)
				{
					dMin =d;
					nIndexLoc=i;
				}			
			}
			_PtG[index] = ptsLoc[nIndexLoc];
		}	
		
	// if the geometry has changed the stored grips might not snap to the valid points: snap to closest locations then
		for(int j=0;j<_PtG.length();j++)
		{	
			int nIndexLoc;
			double dMin = dMaximum;
			for(int i=0;i<ptsLoc.length();i++)
			{
				double d=Vector3d(ptsLoc[i]-_PtG[j]).length();
				if (d<dMin)
				{
					dMin =d;
					nIndexLoc=i;
				}			
			}
			if (dMin>dEps)_PtG[j]=ptsLoc[nIndexLoc];
		}// next j
	
	
	// add edit in place trigger
		int bCreateSingles;
		String sTriggerEditInPlace= T("|Edit in Place|");
		addRecalcTrigger(_kContext, sTriggerEditInPlace);
		
		if (_bOnRecalc && _kExecuteKey==sTriggerEditInPlace) 
		{
			bCreateSingles=true;
			setCatalogFromPropValues(T("|_LastInserted|"));	
			vUcsX = vx;
			vUcsX = vx.crossProduct(-vzDrill);
			gbAr[0] = sip;
			mapTsl = _Map;
			mapTsl.setInt("mode",1);	
		}
	
	
		
	// if we have grips the location of the lifting devices is dependent from the grips
		nColor = 12;
		if (_PtG.length()>0)
		{
			ptsLift=_PtG;
			nColor=96;	
		}
				
		for(int i=0;i<ptsLift.length();i++)
		{
		// declare drill locations
			Point3d ptDrills[0];
			Point3d ptRef = ptsLift[i].projectPoint(Plane(sip.ptCen(), -vzDrill),0.5*dH);
			
		// on the event of 'Edit in PLace'
			if (bCreateSingles)
			{
				ptAr[0] = ptRef;
				
				dArProps.setLength(0);
				dArProps.append(dOffsetEdge);
				dArProps.append(dDiameter);
				dArProps.append(dRangeOverride);
				
				sArProps.setLength(0);
				sArProps.append(sLiftingSystem);

												
				tslNew.dbCreate(sScriptname, vUcsX,vUcsY,gbAr, entAr, ptAr, 
					nArProps, dArProps, sArProps,_kModelSpace, mapTsl);	

				continue;	
			}

				
			Vector3d vecNormal = ptsLift[i]-ptCen;
			vecNormal.normalize();
			vecNormal .vis(ptRef,2);
			
		// device collection mode		
			if (!bDoubleDrill)
				ptDrills.append(ptRef);
			else
			{	
			// orthogonal to lifting rope	
				//Vector3d vecPerp = vecNormal.crossProduct(vz);
			// align to 45° grain
				Vector3d vxGrainAlign = sip.woodGrainDirection();
				if (vecNormal.dotProduct(vxGrainAlign)<0)vxGrainAlign*=-1;
				//double dAngle = 	
				Vector3d vecPerp = vxGrainAlign .crossProduct(vz);
				CoordSys csRot;
				double dAngle=45;
				if ( vecNormal.crossProduct(vz).dotProduct(vxGrainAlign)<0)dAngle*=-1;
				csRot.setToRotation(dAngle,vz,ptRef);
				vecPerp.transformBy(csRot);
				vecPerp .vis(ptRef,3);
				
				double d = .5*(dDoubleDrillDist+dDiameter);
				ptDrills.append(ptRef-vecPerp*d);	
				ptDrills.append(ptRef+vecPerp*d);	
			}
	
		// add drills
			for (int p=0;p<ptDrills.length();p++)
			{
				Drill dr(ptDrills[p]-vzDrill*dEps,ptDrills[p]+vzDrill*dDepth,dDiameter/2);
				sip.addTool(dr);
				
			// visualize the loaction by a cross
				plCross.transformBy(ptDrills[p]-plCross.ptStart());
				dp.draw(plCross);
	
			// publish pline in a request map
				Map mapRequest;
				mapRequest.setInt("Color", 5);
				mapRequest.setVector3d("AllowedView", vz);				
				mapRequest.setPLine("pline", plCross);	
				mapRequests.appendMap("DimRequest",mapRequest);			
			}
			
		// draw device info
			String sTxt = sDeviceSystem;
			dp.draw(sTxt, ptsLift[i]- vecNormal * U(100), vx, vy, 0,0,_kDeviceX);
			if (nLiftingSystem==1)
			{
				dp.draw(PLine(_Pt0,ptsLift[i]));	
			}
			else if (ptsLift.length()==2)
			{
				PLine plCirc1, plCirc2;
				plCirc1.createCircle(ptsLift[0], vz, dRadius);
				//plCirc2.createCircle(ptsLift[1], vz, dRadius);
				//plCirc1.vis(3);
				//plCirc2.vis(4);
				
				Vector3d vec = ptsLift[0]-ptsLift[1]; vec.normalize();
				vec=vz.crossProduct(vec);
				if (vec.dotProduct(vxLift)>0)vec*=-1;
				vec.vis(ptsLift[0],3);
				Line ln((ptsLift[0]+ptsLift[1])/2, vec);
				Point3d ptsX[] = plCirc1.intersectPoints(ln);
				if (ptsX.length()>0)
					dp.draw(PLine(ptsX[0],ptsLift[i]));	
				
			}
			
			
		// publish device info in a request map
			Map mapRequest;
			mapRequest.setInt("Color", 5);
			mapRequest.setVector3d("AllowedView", vz);				
			mapRequest.setPoint3d("ptLocation",ptsLift[i]- vecNormal * U(100) );		
			mapRequest.setVector3d("vecX", vx);
			mapRequest.setVector3d("vecY", vy);
			mapRequest.setDouble("dXFlag", 0);
			mapRequest.setDouble("dYFlag", 0);	
			mapRequest.setInt("deviceMode",_kDevice);		
			mapRequest.setString("text", sTxt);	
			mapRequests.appendMap("DimRequest",mapRequest);	
		
			//ptsLift[i].vis(i);
		}		
		
		if (bCreateSingles)
		{
			reportMessage("\n" + sReportPrefix + " " + ptsLift.length()+ " " + T("|individual Lifting Devices created.|"));
			eraseInstance();
			return;	
		}
		else
			nQty=ptsLift.length();	
		

	// collect optional locations
		Point3d ptsLocOptional[0];
		for(int i=0;i<ptsLoc.length();i++)
		{
		// test against selected lifting locations	
			int bOk=true;
			for(int j=0;j<ptsLift.length();j++)
				if ((ptsLift[j]-ptsLoc[i]).length()<dEps)
				{
					bOk=false;
					break;	
				}
			if (!bOk)continue;
			
			ptsLocOptional.append(ptsLoc[i]);
		}

	// add trigger to show optional display if applicable
		if (ptsLocOptional.length()>0)
		{
			int bShowOptional = _Map.getInt("bShowOptional");			
			String sTriggerShowOptional= T("|Show optional locations|");
			if(bShowOptional)sTriggerShowOptional= T("|Hide optional locations|");
			addRecalcTrigger(_kContext, sTriggerShowOptional);
			if (_bOnRecalc && (_kExecuteKey==sTriggerShowOptional || _kExecuteKey==sDoubleClickAction)) 
			{
				if (bShowOptional)bShowOptional=false;
				else bShowOptional=true;
				_Map.setInt("bShowOptional",bShowOptional);
				setExecutionLoops(2);
			}
	
		// show optional drill locations, default = do not show
			if(bShowOptional)
			{		
				Display dpOpt(nColor);
				dpOpt.lineType("HIDDEN");				
				for(int i=0;i<ptsLocOptional.length();i++)
				{
					PLine plCirc;
					plCirc.createCircle(ptsLocOptional[i], vz,dDiameter/2);
					dpOpt.draw(plCirc);//.vis(252);
				}// next i
			}
		}
	}		
	
// declare hardware comps for data export
	HardWrComp hwComps[0];

// add hardware if not in detach mode
	//if (nDetachHardware==0)
	{
		HardWrComp hw(sDeviceSystem , nQty);	
		hw.setCategory("LiftingDevice");
		hw.setDescription(sLiftingSystem);
		hw.setDScaleX(dDiameter);
		hw.setDScaleY(dDiameter);
		hw.setDScaleZ(dDepth);	
		hwComps.append(hw);
		if ((_bOnDbCreated && nMode==1) || nMode==0 || _kNameLastChangedProp==sLiftingSystemName)
		{
			//reportMessage("\nattaching "+ hwComps.length() + " components");
			_ThisInst.setHardWrComps(hwComps);
			_Map.setInt("AttachHardware",false);
		}
	}
	/*
	else if (nDetachHardware==nMode)
	{
		_ThisInst.setHardWrComps(hwComps);
		_Map.setInt("DetachHardware", 2);// allow the user to add something	
	}*/
	setCompareKey(sLiftingSystem);//(sDeviceSystem 	+nQty);

			
	if (bDebug)
	{
		dp.draw("Device: " +sDeviceSystem ,_Pt0,_XW,_YW,1,1.5);
		dp.draw("Diameter: " +dDiameter ,_Pt0,_XW,_YW,1,-1.5);
		dp.draw("Depth: " +dDepth ,_Pt0,_XW,_YW,1,-4.5);
		dp.draw("Weight: " +dNetWeight ,_Pt0,_XW,_YW,1,-7.5);		
	}


// draw individual device system
	if (nMode==1)
	{
		Vector3d vecNormal = _Pt0-ptCen;
		vecNormal.normalize();
		
	// draw device info, for individual types it is dependent from the attached hardware
		String sTxt = "";
		hwComps = _ThisInst.hardWrComps();
		if (hwComps.length()>0)	sTxt = hwComps[0].description();	
		dp.draw(sTxt, _Pt0- vecNormal * U(100), vx, vy, 0,0,_kDeviceX);

	// publish device info in a request map
		Map mapRequest;
		mapRequest.setInt("Color", 5);
		mapRequest.setVector3d("AllowedView", vz);				
		mapRequest.setPoint3d("ptLocation",_Pt0- vecNormal * U(100) );		
		mapRequest.setVector3d("vecX", vx);
		mapRequest.setVector3d("vecY", vy);
		mapRequest.setDouble("dXFlag", 0);
		mapRequest.setDouble("dYFlag", 0);	
		mapRequest.setInt("deviceMode",_kDeviceX);		
		mapRequest.setString("text", sTxt);	
		mapRequests.appendMap("DimRequest",mapRequest);
	}

// draw a 'V' to visualize that this instance is forced to be vertical
	/*
	if (bIsVerticalLoading)
	{
		Display dpV(30);
		dpV.textHeight(.7*dDiameter);
		dpV.draw("V",_Pt0,vx,vy,0,0,_kDeviceX);	
		
	// publish device info in a request map
		Map mapRequest;
		mapRequest.setInt("Color", 30);
		mapRequest.setVector3d("AllowedView", vz);				
		mapRequest.setPoint3d("ptLocation",_Pt0);		
		mapRequest.setVector3d("vecX", vx);
		mapRequest.setVector3d("vecY", vy);
		mapRequest.setDouble("dXFlag", 0);
		mapRequest.setDouble("dYFlag", 0);			
		mapRequest.setString("text", "V");	
		mapRequests.appendMap("DimRequest",mapRequest);			
	}
	*/


// publish dim requests	
	_Map.setMap("DimRequest[]", mapRequests);














#End
#BeginThumbnail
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
:D,0'"1J%'Z5%:M4C9-_=_7^15.G!ZK\3_]G6
`


#End