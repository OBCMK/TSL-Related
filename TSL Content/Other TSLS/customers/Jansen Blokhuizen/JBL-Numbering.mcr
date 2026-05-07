#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
12.01.2010  -  version 1.1





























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
/// -
/// </summary>

/// <insert>
/// -
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>

/// <version  value="1.0" date="12.01.2010"></version>1

/// <history>
/// 1.00 - 07.01.2010 - 	Pilot version
/// 1.01 - 12.01.2010 - 	Calculate position of cut based on dotProduct
/// </hsitory>


double dEps = Unit (0.1,"mm");//script uses mm
double dEpsLength = U(1);

if( _bOnInsert ){
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	PrEntity ssE(T("|Select a set of elements|"), Element());
	if( ssE.go() ){
		_Element.append(ssE.elementSet());
	}
	
	return;
}

if( _Element.length() == 0 ){
	eraseInstance();
	return;
}

for( int e=0;e<_Element.length();e++ ){
	Element el = _Element[e];
	
	// coordinate system
	CoordSys csEl = el.coordSys();
	Point3d ptEl = el.ptOrg();
	Vector3d vxEl = csEl.vecX();
	Vector3d vyEl = csEl.vecY();
	Vector3d vzEl = csEl.vecZ();
	
	Beam arBm[] = el.beam();
	// order beams from left to right
	for(int s1=1;s1<arBm.length();s1++){
		int s11 = s1;
		for(int s2=s1-1;s2>=0;s2--){
			if( vxEl.dotProduct(arBm[s11].ptCenSolid() - arBm[s2].ptCenSolid()) < 0 ){
				arBm.swap(s2,s11);
				s11=s2;
			}
		}
	}
	// order beams from bottom to top
	for(int s1=1;s1<arBm.length();s1++){
		int s11 = s1;
		for(int s2=s1-1;s2>=0;s2--){
			if( vyEl.dotProduct(arBm[s11].ptCenSolid() - arBm[s2].ptCenSolid()) < 0 ){
				arBm.swap(s2,s11);
				s11=s2;
			}
		}
	}
	
	// number
	int arNNumber[0];
	// posnum
	String arSPosnum[0];
	// analysed tooling
	String arSCuts[0];
	String arSBeamCuts[0];
	String arSLogNotches[0];
	String arSDrills[0];
	// sizes
	double arDLength[0];
	double arDHeight[0];
	double arDWidth[0];
		
	String sElNumber = el.number();
	String sBottomRail = "O";
	int nNumber = 0;
	for( int i=0;i<arBm.length();i++ ){
		Beam bm = arBm[i];
		Point3d ptBm = bm.ptRef();
		Vector3d vxBm = bm.vecX();
		Line lnBmX(ptBm,vxBm);
		
		Point3d ptToolRef = ptEl;
		ptToolRef = lnBmX.closestPointTo(ptToolRef);
		
		String sPosnum = bm.posnum();
		
		double dBmLength = bm.solidLength();
		double dBmHeight = bm.solidHeight();
		double dBmWidth = bm.solidWidth();
		
		// compose string for tools on beam
		AnalysedTool tools[] = bm.analysedTools();
	
		// ... the cuts
		String sCuts;
		AnalysedCut cuts[] = AnalysedCut().filterToolsOfToolType(tools);
		for(int s1=1;s1<cuts.length();s1++){
			int s11 = s1;
			for(int s2=s1-1;s2>=0;s2--){
				if( vxEl.dotProduct(cuts[s11].ptOrg() - cuts[s2].ptOrg()) < 0 ){
					cuts.swap(s2,s11);
					s11=s2;
				}
			}
		}
		for( int j=0;j<cuts.length();j++ ){
			AnalysedCut cut = cuts[j];
			Point3d ptTool = cut.ptOrg();
			Vector3d vCut = cut.normal();
			double dxTool = vxEl.dotProduct(vCut);
			double dyTool = vyEl.dotProduct(vCut);
			double dzTool = vzEl.dotProduct(vCut);
						
			// position
			String sPosition;
			double dPosition = vxBm.dotProduct(ptTool - ptToolRef);
			sPosition.formatUnit(dPosition, 2, 0);
			while(sPosition.length()<6)
				sPosition = "0"+sPosition;
			// x
			String sDxTool;
			sDxTool.formatUnit(dxTool, 2, 0);
			while(sDxTool.length()<6)
				sDxTool= "0"+sDxTool;
			// y
			String sDyTool;
			sDyTool.formatUnit(dyTool, 2, 0);
			while(sDyTool.length()<6)
				sDyTool= "0"+sDyTool;
			// z
			String sDzTool;
			sDzTool.formatUnit(dzTool, 2, 0);
			while(sDzTool.length()<6)
				sDzTool= "0"+sDzTool;
	
			sCuts += (sPosition+"-"+sDxTool+"-"+sDyTool+"-"+sDzTool+" | ");
		}
		
		// ... the beamcuts
		String sBeamCuts;
		AnalysedBeamCut beamCuts[] = AnalysedBeamCut().filterToolsOfToolType(tools);
		for(int s1=1;s1<beamCuts.length();s1++){
			int s11 = s1;
			for(int s2=s1-1;s2>=0;s2--){
				if( vxEl.dotProduct(beamCuts[s11].ptOrg() - beamCuts[s2].ptOrg()) < 0 ){
					beamCuts.swap(s2,s11);
					s11=s2;
				}
			}
		}
		for( int j=0;j<beamCuts.length();j++ ){
			AnalysedBeamCut bmCut = beamCuts[j];
			Quader qdr = bmCut.quader();
			CoordSys csQdr = qdr.coordSys();
			Point3d ptTool = csQdr.ptOrg();
			Vector3d vxQdr = csQdr.vecX();
			Vector3d vyQdr = csQdr.vecY();
			Vector3d vzQdr = csQdr.vecZ();
			double dxTool = qdr.dD(vxQdr);
			double dyTool = qdr.dD(vyQdr);
			double dzTool = qdr.dD(vzQdr);
			
			if( dzTool < U(15) )
				continue;
			
			// position
			String sPosition;
			double dPosition = Vector3d(ptTool - ptToolRef).length()/10;
			sPosition.formatUnit(dPosition, 2, 0);
			while(sPosition.length()<6)
				sPosition = "0"+sPosition;
			// x
			String sDxTool;
			sDxTool.formatUnit(dxTool, 2, 0);
			while(sDxTool.length()<6)
				sDxTool= "0"+sDxTool;
			// y
			String sDyTool;
			sDyTool.formatUnit(dyTool, 2, 0);
			while(sDyTool.length()<6)
				sDyTool= "0"+sDyTool;
			// z
			String sDzTool;
			sDzTool.formatUnit(dzTool, 2, 0);
			while(sDzTool.length()<6)
				sDzTool= "0"+sDzTool;
	
			sBeamCuts += (sPosition+"-"+sDxTool+"-"+sDyTool+"-"+sDzTool+" | ");

		}
		
		// ... the log notches
		String sLogNotches;
		AnalysedLogNotch logNotches[]= AnalysedLogNotch().filterToolsOfToolType(tools);
		for(int s1=1;s1<logNotches.length();s1++){
			int s11 = s1;
			for(int s2=s1-1;s2>=0;s2--){
				if( vxEl.dotProduct(logNotches[s11].ptOrg() - logNotches[s2].ptOrg()) < 0 ){
					logNotches.swap(s2,s11);
					s11=s2;
				}
			}
		}
		for( int j=0;j<logNotches.length();j++ ){
			AnalysedLogNotch logNotch = logNotches[j];
			
			Point3d ptTool = logNotch.ptOrg();
			// position
			String sPosition;
			double dPosition = Vector3d(ptTool - ptToolRef).length()/10;
			sPosition.formatUnit(dPosition, 2, 0);
			while(sPosition.length()<6)
				sPosition = "0"+sPosition;

			double dzHeightBeam = logNotch.dZHeightBeam();
			String szHeightBeam;
			szHeightBeam.formatUnit(dzHeightBeam, 2, 0);
			while(szHeightBeam.length()<6)
				szHeightBeam= "0"+szHeightBeam;
			
			double dyWidthBeam = logNotch.dYWidthBeam();
			String syWidthBeam;
			syWidthBeam.formatUnit(dyWidthBeam, 2, 0);
			while(syWidthBeam.length()<6)
				syWidthBeam= "0"+syWidthBeam;
			
			double dyDepthHouse = logNotch.dYDepthHouse();
			String syDepthHouse;
			syDepthHouse.formatUnit(dyDepthHouse, 2, 0);
			while(syDepthHouse.length()<6)
				syDepthHouse= "0"+syDepthHouse;
			
			double dzDepthTop = logNotch.dZDepthTop();
			String szDepthTop;
			szDepthTop.formatUnit(dzDepthTop, 2, 0);
			while(szDepthTop.length()<6)
				szDepthTop= "0"+szDepthTop;
			
			double dzDepthBottom = logNotch.dZDepthBottom();
			String szDepthBottom;
			szDepthBottom.formatUnit(dzDepthBottom, 2, 0);
			while(szDepthBottom.length()<6)
				szDepthBottom= "0"+szDepthBottom;
				
			double dxWidthSide = logNotch.dXWidthSide();
			String sxWidthSide;
			sxWidthSide.formatUnit(dxWidthSide, 2, 0);
			while(sxWidthSide.length()<6)
				sxWidthSide= "0"+sxWidthSide;
				
			double dxWidthInterior = logNotch.dXWidthInterior();
			String sxWidthInterior;
			sxWidthInterior.formatUnit(dxWidthInterior, 2, 0);
			while(sxWidthInterior.length()<6)
				sxWidthInterior= "0"+sxWidthInterior;
			
			sLogNotches += (sPosition+"-"+szHeightBeam+"-"+syWidthBeam+"-"+syDepthHouse+"-"+szDepthTop+"-"+szDepthBottom+"-"+sxWidthSide+"-"+sxWidthInterior+" | ");			
		}
		
		// the drills
		String sDrills;
		AnalysedDrill drills[] = AnalysedDrill().filterToolsOfToolType(tools);
		for(int s1=1;s1<drills.length();s1++){
			int s11 = s1;
			for(int s2=s1-1;s2>=0;s2--){
				if( vxEl.dotProduct(drills[s11].ptStart() - drills[s2].ptStart()) < 0 ){
					cuts.swap(s2,s11);
					s11=s2;
				}
			}
		}
		for( int j=0;j<drills.length();j++ ){
			AnalysedDrill drill = drills[j];
			Point3d ptTool = drill.ptStart();
			Vector3d vFree = drill.vecFree();
			double dDiam = drill.dDiameter();
			double dDepth = drill.dDepth();
						
			// position
			String sPosition;
			double dPosition = Vector3d(ptTool - ptToolRef).length()/10;
			sPosition.formatUnit(dPosition, 2, 0);
			while(sPosition.length()<6)
				sPosition = "0"+sPosition;
			// diameter
			String sDiam;
			sDiam.formatUnit(dDiam, 2, 0);
			while(sDiam.length()<6)
				sDiam= "0"+sDiam;
			// depth
			String sDepth;
			sDepth.formatUnit(dDepth, 2, 0);
			while(sDepth.length()<6)
				sDepth= "0"+sDepth;
				
			sDrills += (sPosition+"-"+sDiam+"-"+sDepth+" | ");
		}

		String sNumber;
		
		int bSameBeamFound = FALSE;
		for( int j=0;j<arNNumber.length();j++ ){
			int nThisNumber = arNNumber[j];
			String sThisPosnum = arSPosnum[j];
			String sThisCut = arSCuts[j];
			String sThisBeamCut = arSBeamCuts[j];
			String sThisLogNotch = arSLogNotches[j];
			String sThisDrill = arSDrills[j];
			double dThisLength = arDLength[j];
			double dThisHeight = arDHeight[j];
			double dThisWidth = arDWidth[j];
						
			if( 	(sThisPosnum == sPosnum &&
				sThisPosnum != "-1" &&
				sPosnum != "-1")
				||
				(sThisCut == sCuts && 
				sThisBeamCut == sBeamCuts && 
				sThisLogNotch == sLogNotches && 
				sThisDrill == sDrills && 
				abs(dThisLength - dBmLength) < dEpsLength && 
				abs(dThisHeight - dBmHeight) < dEpsLength && 
				abs(dThisWidth - dBmWidth) < dEpsLength)
			){
				bSameBeamFound = TRUE;
				sNumber = nThisNumber;
				break;
			}
		}
		
		if( bSameBeamFound ){
			// existing beam
		}
		else{
			// new beam found
			nNumber++;
			arSPosnum.append(sPosnum);
			arSCuts.append(sCuts);
			arSBeamCuts.append(sBeamCuts);
			arSLogNotches.append(sLogNotches);
			arSDrills.append(sDrills);
			arDLength.append(dBmLength);
			arDHeight.append(dBmHeight);
			arDWidth.append(dBmWidth);
			arNNumber.append(nNumber);
			
			sNumber = nNumber;
		}
		
		while( sNumber.length() < 3 )
			sNumber = "0"+sNumber;
		
		if( i>0 && sBottomRail == "O"){
			if( vyEl.dotProduct(bm.ptCen() - arBm[i-1].ptCen()) > U(1) )
				 sBottomRail = "";
		}
		
		String sIdentifier = sElNumber + sBottomRail + "_" + sNumber;
		
		bm.setSubLabel(sIdentifier);
	}
}
	
eraseInstance();
	



#End
#BeginThumbnail






#End
