#Version 8
#BeginDescription
version  value="1.2" date="10mai14" author="th@hsbCAD.de"
Houses are supported, symbol display enhanced
Slot depth corrected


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
/// Diese TSL klont die Werkzeuge eines Dummies (welcher Teil eines metallteils (Massengruppe) ist) und verbindet diese mit dem gew‰hlten Stab, 
/// </summary>

/// <summary Lang=en>
/// This TSL clones the tools of a massgroup/metalpart and links it to the selected beam
/// </summary>

/// <insert=de>
/// W‰hlen Sie zun‰chst den Stab und anschlieﬂend das Metallteil aus
/// </insert>


/// History
///<version  value="1.2" date="10mai14" author="th@hsbCAD.de"> Houses are supported, symbol display enhanced</version>
///<version  value="1.1" date="28feb14" author="th@hsbCAD.de"> Slot depth corrected</version>

// basics and props
	U(1,"mm");
	double dEps = U(0.1);
	String sArNY[]={T("|No|"),T("|Yes|")};
	String propS[0];
	
	propS.append(T("|Add Cuts|"));
	PropString sAddCuts(0, sArNY, propS[propS.length()-1]);

// declare arrays for tsl cloning
	TslInst tslNew;
	Vector3d vUcsX = _XW;
	Vector3d vUcsY = _YW;
	GenBeam gbAr[0];
	Entity entAr[1];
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
		
	// get execute key
		String sKey = _kExecuteKey.makeUpper();
		if (sKey=="ADDCUT")
		{
			sAddCuts.set(sArNY[1]);
			setCatalogFromPropValues(T("|_LastInserted|"));	
		}
		else if (sKey=="NOCUT")
		{
			sAddCuts.set(sArNY[0]);
			setCatalogFromPropValues(T("|_LastInserted|"));	
		}
		else	
			showDialog();

	// selection of beams to be processed
		Entity entsGb[0];	
		PrEntity ssGb(T("|Select GenBeam(s)|"), GenBeam());
  		if (ssGb.go())
	    	entsGb= ssGb.set();
		for(int e=0;e<entsGb.length();e++)
		{
			gbAr.append((GenBeam)entsGb[e]);	
		}

	// selection of massgroups	
		Entity ents[0];	
		PrEntity ssE(T("|Select Metalpart(s)|"), MassGroup());
  		if (ssE.go())
	    	ents = ssE.set();

		for(int e=0;e<ents.length();e++)
		{
			entAr[0] = ents[e];
			tslNew.dbCreate(sScriptname, vUcsX,vUcsY,gbAr, entAr, ptAr, 
				nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance	
			if (tslNew.bIsValid())
				tslNew.setPropValuesFromCatalog(T("|_LastInserted|"));	
		}
		eraseInstance();
		return;
	}
//end on insert________________________________________________________________________________


// validate the entity
	MassGroup mgThis;
	if (_Entity.length()>0 && _Entity[0].bIsKindOf(MassGroup()))
	{ 
			mgThis= (MassGroup)_Entity[0]; // would be valid if added to a massGroup in the drawing
	}

	if (!mgThis.bIsValid() ) {
		//if (bDebug)reportMessage("\n"+scriptName() +": " + T("|No Entity found!|") + " (" +_Entity[0].typeDxfName()+") "+ T("|Instance erased.|"));
		eraseInstance();
		return;
	}
	setDependencyOnEntity(_Entity[0]);
	setEraseAndCopyWithBeams(_kBeam0);
	setExecutionLoops(2);
	
// set origin on insert
	//if (_bOnDbCreated || _bOnRecalc || _kNameLastChangedProp=="_Pt0")
		_Pt0 = mgThis.realBody().ptCen();
	
// collect potential dummies with tools
	Beam bmDummy[0];

// flags
	int bAddCuts = sArNY.find(sAddCuts,0);
	
// collect the entities of the massGroup
	Entity entsMg[] = mgThis.entity();
	for (int e=0; e<entsMg.length();e++)
		if(entsMg[e].bIsKindOf(MassGroup()))
		{
			MassGroup mgChild = (MassGroup)entsMg[e];
			Entity entsChild[] = mgChild.entity();
			for (int i=0; i<entsChild.length();i++)
				if(entsChild[i].bIsKindOf(Beam()))
				{
					Beam bm = (Beam)entsChild[i];
					if (bm.bIsDummy()==2)
						bmDummy.append(bm);	
				}			
		}
		else if(entsMg[e].bIsKindOf(Beam()))
		{
			Beam bm = (Beam)entsMg[e];
			if (bm.bIsDummy()==2)
				bmDummy.append(bm);	
		}	

// the display
	Display dp(-1);
	dp.textHeight(U(20));
		
// loop all dummy beams, collect and assign tools to genbeams
	for (int i=0; i<bmDummy.length();i++)
	{
		Beam bm = bmDummy[i];
	// collect some specific tools of this beam
		AnalysedTool tools[] = bm.analysedTools(_bOnDebug); // 2 means verbose reportNotice 
		AnalysedDrill drills[]= AnalysedDrill().filterToolsOfToolType(tools);//,_kADPerpendicular);	
		AnalysedBeamCut beamcuts[]= AnalysedBeamCut().filterToolsOfToolType(tools);//,_kADPerpendicular);			
		AnalysedSlot slots[]= AnalysedSlot().filterToolsOfToolType(tools);//,_kADPerpendicular);
		AnalysedMortise mortises[]= AnalysedMortise().filterToolsOfToolType(tools);
		AnalysedHouse houses[]= AnalysedHouse ().filterToolsOfToolType(tools);
		AnalysedCut cuts[]= AnalysedCut().filterToolsOfToolType(tools);
		
		int nDebugColor;
	// apply cuts
		nDebugColor++;
		if (bAddCuts || _Map.getInt("cutAdded")==true)
		{	
			//bm.realBody().vis(nDebugColor);
			for (int t=0; t<cuts.length();t++)
			{
				String sToolSubtype = cuts[t].toolSubType();
				//	_kACHip, _kACPerpendicular, _kACSimpleAngled, _kACSimpleBeveled, _kACCompound
				if (sToolSubtype == _kACHip || sToolSubtype == _kACCompound)continue;
				
			// the aligned vector between _Pt0 and the center of the dummy beam distinguishes the cut to be valid
				Vector3d vxCut = bm.vecX();
				if (vxCut.dotProduct(_Pt0-bm.ptCenSolid())<0) vxCut*=-1;
				if (vxCut.dotProduct(cuts[t].normal())<0)continue;
								
			// clone and draw something
				Cut cut(cuts[t].ptOrg(),cuts[t].normal());
				cuts[t].normal().vis(cuts[t].ptOrg(),nDebugColor);
				PLine plCirc();
				plCirc.createCircle(cuts[t].ptOrg(),cuts[t].normal(), U(10));
				dp.draw(plCirc);
				
				
			// add tool to genbeams
				for(int g=0;g<_GenBeam.length();g++)
				{
					GenBeam gb = _GenBeam[g];
					if (bAddCuts)
					{
						gb.addTool(cut,2);	
						_Map.setInt("cutAdded", true);
					}
					
					else if(_Map.getInt("cutAdded")==true && bAddCuts==false)
					{
						gb.addToolStatic(cut,1);	
						_Map.setInt("cutAdded", false);
					}
				}	
			}
		}// add cuts

	
	// clone slots	
		nDebugColor++;	
		dp.color(124);
		for (int t=0; t<slots.length();t++)
		{
			CoordSys cs = slots[t].coordSys();
			Quader qdr = slots[t].quader();
			Point3d ptSlot = slots[t].ptOrg()+.5*slots[t].vecSide()*qdr.dD(slots[t].vecSide());
			// clone it
			Slot slot(ptSlot,cs.vecX(),-cs.vecY(),-cs.vecZ(),qdr.dD(cs.vecX()),qdr.dD(cs.vecY()),qdr.dD(cs.vecZ()),0,0,1);
			Body bd = slot.cuttingBody();
			
			Plane pn(ptSlot,cs.vecZ());
			PlaneProfile pp=bd.extractContactFaceInPlane(pn,dEps);
			// create simple envelope body
			PlaneProfile pp2(cs);
			for (int g=0;g<_GenBeam.length();g++)
			{
				Body bd = _GenBeam[g].realBody();
				PlaneProfile pp1=bd.extractContactFaceInPlane(pn,dEps);	
				PLine pl;
				pl.createRectangle(pp1.extentInDir(cs.vecX()), cs.vecX(), cs.vecY());
				pp1=PlaneProfile(pl);//pp1.vis(3);
				pp2.unionWith(pp1);
			}
			if (pp2.area()>pow(dEps,2))	pp.intersectWith(pp2);
	
			slot.addMeToGenBeamsIntersect(_GenBeam);	
			
			dp.draw(pp);//pp.vis(2);
			dp.draw(PLine(ptSlot,ptSlot-cs.vecZ()*qdr.dD(cs.vecZ())));
		}		
	// clone houses	
		nDebugColor++;
		dp.color(44);	
		for (int t=0; t<houses.length();t++)
		{
			CoordSys cs = houses[t].coordSys();
			Vector3d vecZ = cs.vecZ();
			Quader qdr = houses[t].quader();
			double dZ = qdr.dD(vecZ);
			Point3d ptOrg = houses[t].ptOrg()+vecZ*.5*dZ;
			String sToolSubtype = houses[t].toolSubType();
//_kAHSimple, _kAHPerpendicular, _kAHRotated, _kAHTilted, _kAH5Axis, , _kAHHeadSimpleAngled, _kAHHeadSimpleAngledTwisted, _kAHHeadSimpleBeveled, _kAHHeadCompound, _kAHTenonPerpendicular _kAHTenonSimpleAngled, _kAHTenonSimpleAngledTwisted, _kAHTenonSimpleBeveled, _kAHTenonCompound

			// clone it
			House house(ptOrg,cs.vecX(),-cs.vecY(),-cs.vecZ(),qdr.dD(cs.vecX()),qdr.dD(cs.vecY()),dZ,0,0,1);
			house.setRoundType(houses[t].nRoundType());
			if (sToolSubtype==_kAHHeadPerpendicular || sToolSubtype==_kAHHeadSimpleAngledTwisted|| sToolSubtype==_kAHHeadSimpleBeveled)
				house.setEndType(_kFemaleEnd);
			house.addMeToGenBeamsIntersect(_GenBeam);
			
			PlaneProfile pp=house.cuttingBody().extractContactFaceInPlane(Plane(ptOrg, vecZ),dEps);
			dp.draw(pp);
			dp.draw(PLine(ptOrg, ptOrg-vecZ*dZ));
		}
	// clone mortises	
		nDebugColor++;
		dp.color(54);	
		for (int t=0; t<mortises.length();t++)
		{
			CoordSys cs = mortises[t].coordSys();
			Quader qdr = mortises[t].quader();
			String sToolSubtype = mortises[t].toolSubType();
//			, _kAMRotated, _kAMTilted, _kAM5Axis, _kAMHeadPerpendicular, _kAMHeadSimpleAngled, _kAMHeadSimpleAngledTwisted, _kAMHeadSimpleBeveled, _kAMHeadCompound, _kAMTenonPerpendicular, _kAMTenonSimpleAngled, _kAMTenonSimpleAngledTwisted, _kAMTenonSimpleBeveled, _kAMTenonCompound

			// clone it
			Mortise mortise(mortises[t].ptOrg(),cs.vecX(),-cs.vecY(),-cs.vecZ(),qdr.dD(cs.vecX()),qdr.dD(cs.vecY()),qdr.dD(cs.vecZ()),0,0,1);
			mortise.setRoundType(mortises[t].nRoundType());
			if (sToolSubtype==_kAMPerpendicular)
				mortise.setEndType(_kFemaleSide);
			mortise.addMeToGenBeamsIntersect(_GenBeam);	
		}	
	// clone beamcuts	
		nDebugColor++;
		dp.color(64);	
		for (int t=0; t<beamcuts.length();t++)
		{
			CoordSys cs = beamcuts[t].coordSys();
			Quader qdr = beamcuts[t].quader();
			String sToolSubtype = beamcuts[t].toolSubType();
			qdr.vis(nDebugColor);
	//_kABCSeatCut, _kABCRisingSeatCut, _kABCOpenSeatCut, _kABCLapJoint, _kABCBirdsmouth, _kABCReversedBirdsmouth, _kABCClosedBirdsmouth, _kABCDiagonalSeatCut, _kABCOpenDiagonalSeatCut, _kABCBlindBirdsmouth, _kABCHousing, _kABCHousingThroughout, _kABCHouseRotated, _kABCHouseTilted, _kABCJapaneseHipCut, _kABCHipBirdsmouth, _kABCValleyBirdsmouth, _kABCRisingBirdsmouth, _kABCHoused5Axis, _kABCSimpleHousing, _kABCRabbet, _kABCDado, _kABC5Axis, _kABC5AxisBirdsmouth, _kABC5AxisBlindBirdsmouth

			Vector3d vxBc = beamcuts[t].coordSys().vecX();
			Vector3d vyBc = beamcuts[t].coordSys().vecY();
			Vector3d vzBc = beamcuts[t].coordSys().vecZ();
			double dXYZ[] = {qdr.dD(vxBc),qdr.dD(vyBc),qdr.dD(vzBc)};
			Vector3d vXYZ[]={vxBc,vyBc,vzBc};
			Point3d ptOrg = beamcuts[t].coordSys().ptOrg();
			

			Body bdTest(ptOrg, vxBc,vyBc,vzBc,dXYZ[0],dXYZ[1],dXYZ[2],0,0,0);
			//bdTest.vis(nDebugColor);
			
		//enlarge free directions
			for(int j=0;j<vXYZ.length();j++)
			{
				if (beamcuts[t].bIsFreeD(vXYZ[j]))
				{
					ptOrg.transformBy(vXYZ[j]*.5*dXYZ[j]);
					dXYZ[j]*=2;	
				}	
				if (beamcuts[t].bIsFreeD(-vXYZ[j]))
				{
					ptOrg.transformBy(-vXYZ[j]*.5*dXYZ[j]);
					dXYZ[j]*=2;	
				}					
			}
			
			BeamCut bc(ptOrg, vxBc,vyBc,vzBc,dXYZ[0],dXYZ[1],dXYZ[2],0,0,0);
			//bc.cuttingBody().vis(nDebugColor);
		// add tool only to those which do intersect	
			for(int g=0;g<_GenBeam.length();g++)
			{
				Body bd = _GenBeam[g].envelopeBody();
				if (bd.intersectWith(bdTest))
				{
					_GenBeam[g].addTool(bc);
						
				}
			}	
			PlaneProfile pp= bdTest.getSlice(Plane(ptOrg,cs.vecX()));
			dp.draw(pp);
			dp.draw(PLine(ptOrg,ptOrg+cs.vecX()*qdr.dD(cs.vecX())));
		}
	
	// clone drills	
		nDebugColor++;	
		dp.color(24);
		for (int t=0; t<drills.length();t++)
		{
			// clone it
			Drill drill(drills[t].ptStartExtreme(),drills[t].ptEndExtreme(),drills[t].dRadius());
			//drill.cuttingBody().vis(nDebugColor);
			drill.addMeToGenBeamsIntersect(_GenBeam);	
			dp.draw(PLine(drills[t].ptStartExtreme(),drills[t].ptEndExtreme()));	
		}		
		
	}// next i dummy beam		
		
	
	
	


#End
#BeginThumbnail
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
CZ;8VL%O`D%O$D,0'"1J%'Z5%:M4C9-_=_7^15.G!ZK\3_]G6
`


#End
