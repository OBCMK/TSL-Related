#Version 8
#BeginDescription
Version 1.1   th@hsbCAD.de   08.06.2009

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
/// This tsl exports all drills of a certain diameter to Microsoft Excel
/// </summary>

/// <insert Lang=de>
/// Nummerieren Sie alle Bauteile und rufen anschlieﬂend das TSL OLux-DrillExport auf.
/// Hinweis: Microsoft Excel darf sich nicht im Seitenvorschau-Modus befinden.
/// </insert>

/// <remark Lang=en>
/// Requires _kPathHsbInstall + "\\Custom\\OLuxDrillExport.dll and a <company>\excel\Bobo Bestellung.xlt
/// </remark>

// basics and props
	U(1,"mm");
	double dEps = U(0.001);
	PropDouble dDiameter (0,U(5),T("|Diameter|"));

	String strAssemblyPath = _kPathHsbInstall + "\\Custom\\OLuxDrillExport.dll";
	String strType = "hsbSoft.Tsl.OLux.DrillExport";
	String strFunction = "TslDotNet2Method";

// on insert
	if (_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }
		showDialog();		
		
		PrEntity  ssB(T("|Select beam(s)|"),Beam());
		Beam bm[0];
		if (ssB.go())
			_Beam = ssB.beamSet();
		
		//_Pt0 = getPoint();	

	// order by posnum
		for (int b=0;b<_Beam.length();b++)
			for (int c=0;c<_Beam.length()-1;c++)
				if (_Beam[c].posnum()>_Beam[c+1].posnum())
					_Beam.swap(c,c+1);	
	
	
	// thickness project
		double dThicknessProject;
		String sThicknessProject;
		int bVariies;		
				
	// loop beams
		Map mapBeams;
		int nQty=1;
		for (int b=0;b<_Beam.length();b++)
		{
			Beam bm = _Beam[b];
			//CoordSys
			Vector3d vx,vy,vz;
			vx=bm.vecX();
			vy=bm.vecY();
			vz=bm.vecZ();
			vx.vis(_Pt0,1);
			vy.vis(_Pt0,3);
			vz.vis(_Pt0,150);		
			
			if (dThicknessProject==0 && !bVariies)	
			{
				dThicknessProject=bm.dD(vz);
				sThicknessProject.formatUnit(dThicknessProject,2,0);
			}
			
			else if (dThicknessProject!=bm.dD(vz)&& !bVariies)	
			{
				sThicknessProject = ("variiert");
				bVariies=true;
			}
			// increase qty
			// first beam is same as second
			if (b==0 && _Beam.length()>1 && _Beam[b].posnum()==_Beam[b+1].posnum())
			{
				nQty++;
				continue;
			}
			// this is same as next		
			else if(_Beam.length()-1>b && _Beam[b].posnum()==_Beam[b+1].posnum())
			{
				nQty++;
				continue;
			}
		
			
	
			
		// define refernce point
			Point3d ptRef = bm.ptCenSolid() -.5*(vx*bm.solidLength()-vy*bm.solidWidth());
			ptRef.vis(6);
	
			AnalysedTool tools[] = bm.analysedTools();
			AnalysedDrill adrs[] = AnalysedDrill ().filterToolsOfToolType(tools, _kADPerpendicular);
		
		// the map data of this beam
			Map map;
			map.setString("Material", bm.material());
			map.setString("Information", bm.information());
			map.setInt("PosNum", bm.posnum());		
			map.setPoint3d("Origin",ptRef);
			map.setDouble("Length", bm.solidLength());		
			map.setDouble("Width", bm.dD(vy));	
			map.setDouble("Height", bm.dD(vz));			
			map.setInt("Quantity",nQty);
			
			
			
		// collect dX and dY's
			double dX[0], dY[0];
			for (int i=0;i<adrs.length();i++)
				if (abs(adrs[i].dDiameter()-dDiameter)<dEps)
				{
					double dXThis, dYThis;
					dXThis= round(vx.dotProduct(adrs[i].ptStart()-ptRef));
					dYThis= round(-vy.dotProduct(adrs[i].ptStart()-ptRef));				
					
					if (dX.find(dXThis)<0) dX.append(dXThis);
					if (dY.find(dYThis)<0) dY.append(dYThis);		
				}		
		// store coordinates of valid diameters		
			for (int i=0;i<dX.length();i++)
				map.setDouble("X"+i,dX[i]);
			for (int i=0;i<dY.length();i++)
				map.setDouble("Y"+i,dY[i]);		
			
			if (dX.length()>0 && dY.length()>0)
				mapBeams.setMap(bm.posnum(), map);
			
			// individual export
			/*int nCnt;
			for (int i=0;i<adrs.length();i++)
				if (abs(adrs[i].dDiameter()-dDiameter)<dEps)
				{
					double dX, dY;
					dX = vx.dotProduct(adrs[i].ptStart()-ptRef);
					dY = vy.dotProduct(adrs[i].ptStart()-ptRef);				
					
					map.setDouble("X"+nCnt, dX);
					map.setDouble("Y"+nCnt, dY);
					nCnt++;				
				}
			_Map.setMap(bm.posnum(), map);	
			*/
			nQty=1;	
		}
		
	
	// write project data
		Map mapProject;
		mapProject.setString("Name", projectName());
		mapProject.setString("Number", projectNumber());
		mapProject.setString("Street", projectStreet());
		mapProject.setString("City", projectCity());
		mapProject.setString("Comment", projectComment());				
		mapProject.setString("User", projectUser());
		
		mapProject.setString("Thickness", sThicknessProject);
		
		_Map.setMap("ProjectData",mapProject);	
		_Map.setString("Company",_kPathHsbCompany + "\\");

		_Map.setMap("BeamData",mapBeams);
	
	
	
		Map mapIn=_Map;
		Map mapOut = callDotNetFunction2(strAssemblyPath, strType, strFunction, mapIn);
		eraseInstance();
		return;
	}
// end on insert


	
	
	//_Map.writeToXmlFile("C:\\temp\bobo.xml");
	

#End
#BeginThumbnail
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
M`*`"@`H`*`"

#End
