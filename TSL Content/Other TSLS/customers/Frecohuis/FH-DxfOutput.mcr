#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
02.04.2010  -  version 1.6




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 6
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl creates a dxf output for sheets. Each sheet is outputted as a polyline to a dxf file. 
/// The name of the dxf file is: elementNumber_sheetNumber
/// </summary>

/// <insert>
/// Select a set of elements
/// </insert>

/// <remark Lang=en>
/// Circles created with the HSB-Electra tsl are added to a subMap of the sheet and read in this tsl
/// </remark>

/// <version  value="1.05" date="17.01.2010"></version>

/// <history>
/// AS - 1.00 - 16.09.2009 	- Pilot version
/// AS - 1.01 - 02.11.2009	- Add zone-filter, skip zone 4 & 5
///							- Add indexnumber to dxf file. Same posnum is not overwriting previous file
/// AS - 1.02 - 02.11.2009	- Change orientation of sheet
/// AS - 1.03 - 03.12.2009	- Add materialname to file name
/// AS - 1.04 - 08.01.2010	- Draw electra as circle, add electra to a specific layer
/// AS - 1.05 - 17.01.2010	- Check side of electra
/// AS - 1.06 - 02.04.2010	- Remove double transformBy, replace bd.shadowProfile with sh.profShape
/// </history>

if( _bOnInsert ){
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}

	PrEntity ssE(T("|Select a set of elements|"), Element());
	Element arEl[0];
	if( ssE.go() )
		arEl.append(ssE.elementSet());

	int arNZoneFilter[] = {
		4,
		5
	};
	
	int bRelativeToPt0 = TRUE;
	for( int e=0;e<arEl.length();e++ ){
		Element el = arEl[e];
		
		Point3d arPtElectra[0];
		PLine arPlElectra[0];
		String arSSideElectra[0];
		TslInst arTsl[] = el.tslInst();
		for(int i=0;i<arTsl.length();i++ ){
			TslInst tsl = arTsl[i];
			Map tslMap = tsl.map();
			if( tslMap.hasMap("Electra") ){
				Map mapElectra = tslMap.getMap("Electra");
				for( int j=0;j<mapElectra.length();j++ ){
					if( mapElectra.keyAt(j) == "Object" && mapElectra.hasMap(j) ){
						Map mapObject = mapElectra.getMap(j);
						arPtElectra.append(mapObject.getPoint3d("ptCen"));
						arPlElectra.append(mapObject.getPLine("plBox"));
						arSSideElectra.append(tsl.propString(T("Side")));
					}
				}
			}
		}

		Sheet arSh[] = el.sheet();
		int nShIndex = 0;
		for( int i=0;i<arSh.length();i++ ){
			Sheet sh = arSh[i];
			// skip sheets in specified zoneindexes
			if( arNZoneFilter.find(sh.myZoneIndex()) != -1 )
				continue;		
			
			CoordSys csSh = sh.coordSys();
			CoordSys csShToOrg = csSh;
			csShToOrg.invert();
			
			Plane pnSh(sh.ptCen(), sh.vecZ());
			
			Display dpDxf(-1);
	//		dpDxf.showInTslInst(_bOnDebug); // but only show in dwg when during debug
	
			PLine arPlSh[0];
			
			PlaneProfile ppSh = sh.profShape();
			ppSh.transformBy(csShToOrg);
			arPlSh.append(ppSh.allRings());
			int arBRingIsOpening[] = ppSh.ringIsOpening();
			
			String arSLayer[arPlSh.length()];
						
			Body bdShEnvelope = sh.envelopeBody();
			PlaneProfile ppShEnvelope = bdShEnvelope.shadowProfile(pnSh);
			for( int j=0;j<arPtElectra.length();j++ ){
				String sSide = arSSideElectra[j];
				if( (sSide == T("Front") && sh.myZoneIndex() < 0) || (sSide == T("Back") && sh.myZoneIndex() > 0) )
					continue;
				
				Point3d ptElectra = arPtElectra[j];
				if( ppShEnvelope.pointInProfile(ptElectra) == _kPointInProfile ){
					PLine plElectra = arPlElectra[j];
					plElectra.transformBy(csShToOrg);
					arPlSh.append(plElectra);
					arBRingIsOpening.append(true);
					arSLayer.append("hsbElectra");
				}
			}
			
			Point3d arPtCen[0];
			for( int j=0;j<arPlSh.length();j++ ){
				PLine plSh = arPlSh[j];
				int bRingIsOpening = arBRingIsOpening[j];
				String sLayer = arSLayer[j];
				if( sLayer == "" )
					sLayer = "hsbMain";
							
				Point3d arPtPl[] = plSh.vertexPoints(TRUE);
				if( arPtPl.length() == 0 || (arPtPl.length() > 6 && bRingIsOpening) )
					continue;
					
				dpDxf.layer(sLayer);
				dpDxf.draw(plSh);
			}
			
			String strFile = _kPathDwg +"\\"+ el.number() + "_" + sh.material() + "_" + sh.posnum() + "_" + nShIndex; // extension will be added automatically
			dpDxf.writeToDxfFile(strFile, bRelativeToPt0);
			reportMessage(TN("|File created: |")+strFile);
			
			// increase index for this element
			nShIndex++;
		}
	}
	
	eraseInstance();
}	





#End
#BeginThumbnail





#End
