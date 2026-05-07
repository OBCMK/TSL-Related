#Version 8
#BeginDescription
/// Version 1.2   th@hsbCAD.de   27.04.2010
/// anstelle der Profilbezeichnung wird das Bauteilmaterial für den letzten Dateinamensteil verwendet.
/// Erfordert mindestens hsbCAD Version 15,3,13,0
/// Acis Export mit hoher Genauigkeit (Radien, Bohrungen etc)
/// Es werden nur Bauteile exportiert, welche andere Bearbeitungen haben als zwei winkelrechte Schnnitte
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
/// Diese TSL erteugt eine Sat Datei je Stab
/// </summary>

/// History
/// Version 1.2   th@hsbCAD.de   27.04.2010
/// anstelle der Profilbezeichnung wird das Bauteilmaterial für den letzten Dateinamensteil verwendet.
/// Version 1.1   th@hsbCAD.de   26.04.2010
/// Erfordert mindestens hsbCAD Version 15,3,13,0
/// Acis Export mit hoher Genauigkeit (Radien, Bohrungen etc)
/// Es werden nur Bauteile exportiert, welche andere Bearbeitungen haben als zwei winkelrechte Schnnitte
/// Version 1.0   th@hsbCAD.de   22.04.2010
/// initial



// basics and props
	U(1,"mm");
	
	// flag to export only beams which have differnt toolings than 2 perp cuts
	int bExportOnlyNonPerp=true;

// on insert
	if (_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }



	// collect the entities			
		PrEntity ssE(T("|Select element(s)|"), ElementWallSF());
		if (ssE.go())
			_Element= ssE.elementSet();

		/*Beam bm[0];
		if (_Element.length()<1)
		{
			PrEntity ssBm(T("|Select beam(s) to connect|"), Beam());
			if (ssBm.go())
				bm= ssBm.beamSet();
		}
		*/
		
		//_Pt0 = getPoint();
		return;	
	}
	
	
// order beams by element and by number
	Element el[0];
	el = _Element;
	String sPathName = _kPathDwg +"\\";
	int nStartTime=	getTickCount(); 


	Vector3d vec(1,1,1);
   String strDispRep = "";

	reportNotice ("\n***" + scriptName() + " " + T("|Starting Export in|") + " " + sPathName + "...");
	for(int e=0;e<el.length();e++)
	{
		
		int nDebugColor =1;
		String sElemName = el[e].number();
		if (sElemName.length()>3) sElemName = sElemName.left(3);
		
		reportNotice ("\n   " + T("|Element|") +" " +sElemName);
		
		// collect beams
		Beam bm[0];
		bm = el[e].beam();
		
		// order by posnum
		for(int b=0;b<bm.length();b++)
			for(int c=0;c<bm.length()-1;c++)
				if (bm[c].posnum()>bm[c+1].posnum())
					bm.swap(c,c+1);
		 
		// count and export
		int qty=1;	
				
		for(int b=0;b<bm.length();b++)
		{
			if (bExportOnlyNonPerp)
			{
				AnalysedTool tools[] = bm[b].analysedTools();
				AnalysedCut cuts[] = AnalysedCut().filterToolsOfToolType(tools,_kACPerpendicular);
				if (cuts.length()==2 && tools.length()==2)
					continue;
			}
			
			
			Body bd = bm[b].realBody();
			int pos = bm[b].posnum();
			
			if (pos<0)
			{
				reportNotice("\n\n***" + T("|Warning|") +"***\n" + bm[b].extrProfile() + " " + T("|is not numbered and exported!|")+"\n" );
				continue;	
			}
			
			// increment
			if (b<bm.length()-1 && pos==bm[b+1].posnum())
			{
				qty++;
				bd.vis(nDebugColor);
			}
			// export
			else
			{
				// no dots allowed in file name
				String sProf = bm[b].material();//extrProfile();
				int n = sProf.find(".",0);
				while (n>-1)
				{
					String left = sProf.left(n);
					String right = sProf.right(sProf.length()-n-1);
					sProf = left + "," + right;
					n = sProf.find(".",0);
				}				
				String sFileName = sElemName +"_"+pos+"_"+qty+"_"+sProf;//+
				
				//bd.vis(nDebugColor);
				String sFullPathName = sPathName+ sFileName; // extension will be added automatically
				
				//Body bdAr[0];
				//bdAr.append(bd);
				Entity ents[0];			
		      ents.append(bm[b]);
		      String strFile = _kPathDwg +"\\"+ scriptName(); // extension will be added automatically
		      Entity().createRealBodySatFile(vec, strDispRep, ents, sFullPathName);
	      	//Body().createSatFile(bdAr,sFullPathName );
				reportNotice("\n      Pos " + pos + "  " + qty + T("|Pcs|") + "  ->  " +sFileName+".sat");
				//nDebugColor++;
				qty=1;
			}
		}
		
	}
	int nEndTime=	getTickCount(); 
	double time =(double)nEndTime -(double)nStartTime;
	
	reportNotice("\n\n" + T("|Time for export|") + " " + (time/1000) + " " + T("|Seconds|"));
	
	eraseInstance();
	return;
		
	
#End
#BeginThumbnail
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
E_85D_P#1<==S0`4444`%%%%`!1110`4444`%%%%`!1110!__V=<-
`

#End
