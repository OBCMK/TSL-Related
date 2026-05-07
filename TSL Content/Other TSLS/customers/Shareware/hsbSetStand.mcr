#Version 8
#BeginDescription
/// Version 1.1   th@hsbCAD.de   29.09.2009
/// Constant elevation added

This tsl controls the stand of a set of plates.
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl controls the stand of a set of plates.
/// </summary>

/// <insert>
/// Select one or multiple roofplanes and one or multiple plates.
/// The properties indexed with 2 will only take effect if a ridge plate will be detected.
/// One can insert this tsl in a resident mode which allows to access an entity to change properties
/// after insert.
/// The default mode deletes the tsl after execution from the drawing
/// </insert>

/// <property name="Stand" Lang=en>
/// Sets the value of the new stand.
///</property>

/// <property name="Stand Type" Lang=en>
/// Toggles between a stand perpendicular to the roofplane or a vertical one.
///</property>

/// <property name="Constant Elevation" Lang=en>
/// This property determines if the plate must keep it's elevation or if the change of the stand may result 
/// in a vertical transformation. This property is only applicable for plates which have not a dependency on two roofplanes
/// (ridge plates)
///</property>

/// <property name="Remove after execution" Lang=en>
/// Toggles if the tsl will be removed from the entity after execution. If this option is set to 'No' one can move the linked 
/// plates easily while keeping the correct stand.
///</property>

/// History
/// Version 1.1   th@hsbCAD.de   29.09.2009
/// Constant elevation added
/// Version 1.0   th@hsbCAD.de   25.09.2009
/// initial

// basics and props
	U(1,"mm");
	double dEps =U(.1);
	String sArNY[] = { T("|No|"), T("|Yes|")};
	String sArMode[] = { T("|Perpendicular to roofplane|") + " (C)", T("|Vertikal|")+ " (D)"};
	
	PropDouble dOb1(0, U(170), T("|Stand|") + " 1 (CD)");
	PropString sMode1(0, sArMode, T("|Stand Type|") + " 1");
	PropString sConstantElevation(4, sArNY, T("|Constant Elevation|"));
	PropDouble dOb2(1, U(170), T("|Stand|") + " 2 (CD)");
	PropString sMode2(1, sArMode, T("|Stand Type|") + " 2");

	PropString sRemove(2, sArNY, T("|Remove after execution|"),1);
	PropInt nColor(0, 65, T("|Color|"));	
	PropString sDimStyle(3, _DimStyles, T("|Dimstyle|"));	
					
// on insert
	if (_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }
		showDialog();	
		
		Entity ents[0];
		ERoofPlane erp[0];
	// get the roofplane	
		PrEntity  ssE(T("|Select Roofplane(s)|"),ERoofPlane());
		if (ssE.go())
			_Entity.append(ssE.set());	

		PrEntity  ssB(T("|Select Plate(s)|"),Beam());
		Beam bm[0];
		if (ssB.go())
			bm = ssB.beamSet();	

	// filter those beams which have already this tsl attached
		for (int i=0; i<bm.length(); i++)
		{	
			int bOk=true;
			Entity entTools[] = bm[i].eToolsConnected();
			for (int e=0; e<entTools.length(); e++)
			{
				TslInst tsl = (TslInst)entTools[e];
				if (tsl.bIsValid() && tsl.scriptName().makeUpper()==scriptName().makeUpper())
				{
					bOk=false;
					break;
				}
			}// next e tool
			
			if (bOk)
				_Beam.append(bm[i]);
		}// next beam


	// stopp
		if (_Beam.length()<1 || _Entity.length()<1)
		{
			reportMessage("\n" + scriptName()+ ": " + T("|Tool will be not be inserted|") + " " + T("|due to an invalid selection|"));
			eraseInstance();
			return;	
		}	
	
		
		return;	
	}// end on insert
	
// modes
	int nMode1 = sArMode.find(sMode1);	
	int nMode2 = sArMode.find(sMode2);	
	int nRemove = sArNY.find(sRemove);
	int bConstantElevation= sArNY.find(sConstantElevation);

// control readOnly
	int bReadonlySecond=true;
	
// get plate and roofplane
	ERoofPlane erp[0];
	Beam bm[0];
	bm = _Beam;
	
	for (int i=0; i<_Entity.length(); i++)
	{
		if (_Entity[i].bIsKindOf(ERoofPlane()))
		{
			erp.append((ERoofPlane)_Entity[i]);
		}
	}	
	
// stopp
	if (bm.length()<1 || erp.length()<1)
	{
		reportMessage("\n" + scriptName()+ ": " +T("|Tool will be deleted|") + " " + T("|due to an invalid selection|"));
		eraseInstance();
		return;	
	}	

// Display
	Display dp(3);
	dp.dimStyle(sDimStyle);
	dp.color(nColor);

// valid beam types
	int nValidTypes[] = {_kTopPlate, _kMidPlate,_kRidge};
	
// loop beams
	for (int b=0; b<bm.length(); b++)
	{
		assignToGroups(bm[b]);
		if (nValidTypes.find(bm[b].type())<0)continue;
		// get the associated roofplane
		ERoofPlane erpThis[0];
		for (int i=0; i<erp.length(); i++)
		{
			Beam bmErp[] = erp[i].beam();	
			if (bmErp.find(bm[b])>-1)
				erpThis.append(erp[i]);
		}	
		
		// declare a local copy of the flag for constant elevation
		int bLocalConstantElevation = bConstantElevation;
		if (erpThis.length()>1)
			bLocalConstantElevation =false;
		
		{
			ERoofPlane e = erpThis[0];
			// declare Standards
			Point3d ptOrg = e.coordSys().ptOrg();
			Vector3d vx, vy, vz, vyN;
			vx = e.coordSys().vecX();
			vy = e.coordSys().vecY();
			vz = e.coordSys().vecZ();	
			vyN = vy.crossProduct(_ZW).crossProduct(-_ZW);
			vyN.normalize();
			vyN.vis(ptOrg	,93);
			vz.vis(ptOrg,150);
			
			Point3d ptStart = bm[b].ptCen() - vyN*.5*bm[b].dD(vyN)+bm[b].vecD(_ZW)*.5*bm[b].dD(_ZW);
			ptStart.vis(b);
			Point3d ptTarget;
			Vector3d vec = vz;	
			if (nMode1==1) vec = _ZW;
			ptTarget = Line(ptStart,vec).intersect(Plane(ptOrg,vz),0);
			ptTarget.vis(78);
			
			double dMove;					
			if (bLocalConstantElevation)
			{
				Point3d pt2 = Line(ptStart,vyN).intersect(Plane(ptOrg,vz),0);
				pt2.vis(2);				
				
				double dX1,dZ1,dX2;
				dX1=vyN.dotProduct(pt2-ptStart);
				dZ1=vec.dotProduct(ptTarget-ptStart);
				dX2 = dOb1/(dZ1/dX1);
			
				if (abs(dX2)>abs(dEps))	
				{
					dMove=dX1-dX2;
					ptStart.transformBy(vyN*dMove);
					ptTarget = Line(ptStart,vec).intersect(Plane(ptOrg,vz),0);
					ptTarget.vis(17);
					bm[b].transformBy(vyN*dMove);	
				}
			}
			// allow z-movement
			else
			{
				dMove = vec.dotProduct(ptTarget-ptStart)-dOb1;	
				if (abs(dMove)>dEps)
				bm[b].transformBy(vec*dMove);				
			}

			// Remove
			if (!nRemove)
			{
				PLine plCirc;
				plCirc.createCircle(ptStart,bm[b].vecX(),U(5));
				dp.draw(PLine(ptStart,ptTarget));	
				dp.draw(PlaneProfile(plCirc),_kDrawFilled);	
				plCirc.transformBy(ptTarget-ptStart);
				dp.draw(PlaneProfile(plCirc),_kDrawFilled);	
				dp.draw(T("|Stand|")+" " +dOb1,(ptStart+ptTarget)/2, _XW,_YW,0,0,_kDeviceX);	
			}
		}//END top or midplate
		
		
		
		if (erpThis.length()==2)
		{
			ERoofPlane e = erpThis[1];
			// declare Standards
			Point3d ptOrg = e.coordSys().ptOrg();
			Vector3d vx, vy, vz, vyN;
			vx = e.coordSys().vecX();
			vy = e.coordSys().vecY();
			vz = e.coordSys().vecZ();	
			vyN = vy.crossProduct(_ZW).crossProduct(-_ZW);
			vyN.normalize();
			vyN.vis(ptOrg	,93);
			vz.vis(ptOrg,150);			

			Point3d ptStart = bm[b].ptCen() - vyN*.5*bm[b].dD(vyN)+bm[b].vecD(_ZW)*.5*bm[b].dD(_ZW);
			ptStart.vis(b);	

			Point3d ptTarget;
			Vector3d vec = vz;
			if (nMode2==1) vec = _ZW;			
			Plane pn(ptOrg-vec*dOb2,vz);
			ptTarget = Line(ptStart,erpThis[0].coordSys().vecY()).intersect(pn,0);
			ptTarget.vis(78);
			
			// move
			double dMove = erpThis[0].coordSys().vecY().dotProduct(ptTarget-ptStart);
			if (abs(dMove)>dEps)
				bm[b].transformBy(erpThis[0].coordSys().vecY()*dMove);	
				
			if (!nRemove)
			{
				Point3d ptStart = Line(ptTarget,vec).intersect(Plane(ptOrg,vz),0);
				PLine plCirc;
				plCirc.createCircle(ptStart ,bm[b].vecX(),U(5));
				dp.draw(PLine(ptStart,ptTarget));	
				dp.draw(PlaneProfile(plCirc),_kDrawFilled);	
				plCirc.transformBy(ptTarget-ptStart);
				dp.draw(PlaneProfile(plCirc),_kDrawFilled);					
				dp.draw(PLine(ptTarget,ptStart));		
				dp.draw(T("|Stand|")+" " +dOb2,(ptTarget+ptStart)/2, _XW,_YW,0,0,_kDeviceX);	
			}			
			//control readOnly
			bReadonlySecond	=false;					
		}		
			
	}	
	
// set read only
	dOb2.setReadOnly(bReadonlySecond);
	sMode2.setReadOnly(bReadonlySecond);
	
// remove non Remove
	if (nRemove)	
	{
		eraseInstance();
		return;	
	}
	
	
#End
#BeginThumbnail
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
"_]G+
`

#End
