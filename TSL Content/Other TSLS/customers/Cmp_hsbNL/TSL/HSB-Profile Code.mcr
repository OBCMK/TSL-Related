#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
08.07.2010  -  version 1.3





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl sets the subLabel2 field of a beam when its a profiled beam. Each unique profile gets a unique sublabel2
/// </summary>

/// <insert>
/// Select a set of beams
/// </insert>

/// <remark Lang=en>
/// The profile check will not be done on beams with the sections in the section filter. Section list should be in the following format: 120x71;45x58
/// </remark>

/// <version  value="1.03" date="08.07.2010"></version>

/// <history>
/// 1.00 - 08.01.2008 - 	Pilot version
/// 1.01 - 18.06.2010 - 	Add property for area tolerance
/// 1.02 - 05.07.2010 - 	Filter points close to each other, filter points on 1 lineSeg
/// 1.03 - 08.07.2010 - 	Add a section filter
/// </hsitory>

double dEps = Unit(.01, "mm");

//tolerance for area's
PropDouble dAreaTolerance(0, U(1), T("|Area tolerance|"));
PropDouble dPtTolerance(1, U(0.1), T("|Point tolerance|"));

PropString sSectionFilter(0, "120x71", T("|Section filter|"));
sSectionFilter.setDescription(T("|The profile check will not be done on beams with the sections in this list. Section list should be in the following format: 120x71;45x58|"));

String arSCode[] = {
	"A","B","C","D","E","F","G","H","I","J","K","L","M","N","O","P","Q","R","S","T","U","V","W","X","Y","Z",
	"AA","AB","AC","AD","AE","AF","AG","AH","AI","AJ","AK","AL","AM","AN","AO","AP","AQ","AR","AS","AT","AU","AV","AW","AX","AY","AZ",
	"BA","BB","BC","BD","BE","BF","BG","BH","BI","BJ","BK","BL","BM","BN","BO","BP","BQ","BR","BS","BT","BU","BV","BW","BX","BY","BZ",
	"CA","CB","CC","CD","CE","CF","CG","CH","CI","CJ","CK","CL","CM","CN","CO","CP","CQ","CR","CS","CT","CU","CV","CW","CX","CY","CZ"
};

//Insert
if( _bOnInsert ){
	//Only one insert cycle allowed
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	//Dialog
	showDialog();
	
	//Select a set of beams
	PrEntity ssE(T("|Select a set of beams|"), Beam());
	if( ssE.go() ){
		_Beam = ssE.beamSet();
	}
	return;	
}

//Check number of selected beams
if( _Beam.length() == 0 ){
	eraseInstance();
	return;
}



//Array of unique profiles
PlaneProfile arProfile[0];
//Check all beams

//CoordSys for 90 degree rotation
CoordSys csRotate90;
csRotate90.setToRotation(90, _XW, _PtW);
//CoordSys for flip
CoordSys csFlip;
csFlip.setToRotation(180, _ZW, _PtW);
for( int i=0;i<_Beam.length();i++ ){
	Beam bm = _Beam[i];
	//Clear sublabel2 first
	bm.setSubLabel2("");
	bm.removeSubMap("Profilemap");
	
	double dBmH = bm.dH();
	double dBmW = bm.dW();
	String sBmH;
	sBmH.formatUnit(dBmH,2,0);
	String sBmW;
	sBmW.formatUnit(dBmW,2,0);
	String sSectionHW = sBmH+"x"+sBmW;
	String sSectionWH = sBmW+"x"+sBmH;
	if( sSectionFilter.find(sSectionHW,0) != -1 || sSectionFilter.find(sSectionWH,0) != -1 )
		continue;
	
	//CoordSys of beam
	CoordSys csBm = bm.coordSys();
	CoordSys csBmToOrg = csBm; csBmToOrg.invert();
	
	//Plane for shadowprofile
	Plane pnBmX(csBm.ptOrg(), csBm.vecX());
	//Find shadowprofile
	PlaneProfile ppBm = bm.realBody().shadowProfile(pnBmX);
	ppBm.transformBy(csBmToOrg);

	//ignore rectangular beams
	int bIsRectangular = FALSE;
	PLine arPlBm[] = ppBm.allRings();
	if( arPlBm.length() == 0 )continue;
	Point3d arPtBmTmp[] = arPlBm[0].vertexPoints(true);
	Point3d arPtBm[0];
	Point3d ptPrev;
	int startIndex = -1;
	for( int j=0;j<arPtBmTmp.length();j++ ){
		Point3d pt = arPtBmTmp[j];
		if( j==0 ){
			ptPrev = pt;
			continue;
		}

		double dDistBetweenPoints = Vector3d(pt - ptPrev).length();
		if( dDistBetweenPoints < dPtTolerance ){
//			reportMessage(T("|Points filtered with point tolerance|"));
			continue;
		}

		if( j==(arPtBmTmp.length() - 1) ){
			arPtBm.append(pt);
			continue;
		}
		
		Point3d ptNext = arPtBmTmp[j+1];
		
		Vector3d vToThis(pt-ptPrev);
		vToThis.normalize();
		Vector3d vToNext(ptNext - pt);
		vToNext.normalize();
		
		double d = vToThis.crossProduct(vToNext).length();
				
		if( vToThis.crossProduct(vToNext).length() < U(0.01) ){
//			reportMessage(TN("|Points filtered on one line|"));
			continue;
		}
		else{
			arPtBm.append(pt);
			ptPrev = pt;
			if( startIndex == -1 ){
				startIndex = j;
				for( int k=0;k<=startIndex;k++ )
					arPtBmTmp.append(arPtBmTmp[k]);
			}
		}
	}
	
	PLine pl;
	for( int j=0;j<arPtBm.length();j++ ){
		Point3d pt = arPtBm[j];
		pl.addVertex(pt);
		pt.vis(j);
	}

	if( arPtBm.length() == 5 ){
		bIsRectangular = TRUE;
		for( int j=1;j<4;j++ ){
			Point3d ptPrev = arPtBm[j-1];
			Point3d ptThis = arPtBm[j];
			Point3d ptNext = arPtBm[j+1];
			
			//Crossproduct must be equal to 1
			Vector3d vThis(ptThis - ptPrev);vThis.normalize();
			Vector3d vNext(ptNext - ptThis);vNext.normalize();
			if( abs((vThis.crossProduct(vNext)).length() - 1) > dEps ){
				bIsRectangular = FALSE;
				break;
			}
		}
	}
	//Rectangular?
	if( bIsRectangular )continue;
	
	//Area
	double dAreaBm = ppBm.area();
		
	//Check if this profile was already found
	int bProfileFound = FALSE;
	for( int j=0;j<arProfile.length();j++ ){
		//Existing Profile
		PlaneProfile ppProfile = arProfile[j];
		double dAreaProfile = ppProfile.area();

		//Area must be the same
		if( abs(dAreaBm - dAreaProfile) > dAreaTolerance )continue;
		
		for( int k=0;k<2;k++ ){
			//flip ppBm
			if( k>0 ) ppBm.transformBy(csFlip);
			//Rotate profile and subtract from each other. Its an existing profile if the resulting area equals zero
			for( int l=0;l<4;l++ ){
				//Rotate ppBm
				if( l>0 ) ppBm.transformBy(csRotate90);
				//Create a temporary plane profile
				PlaneProfile ppTmp = ppBm;ppTmp.vis(k);
				//Subtract existing profile
				int bSubtracted = ppTmp.subtractProfile(ppProfile);
				//Create a temporary plane profile
				PlaneProfile ppTmp2 = ppProfile;ppTmp2.vis(k);
				//Subtract existing profile
				int bSubtracted2 = ppTmp2.subtractProfile(ppBm);

				//Resulting area must be equal to 0.
				double dResultingArea = ppTmp.area() + ppTmp2.area();
				if( dResultingArea < dAreaTolerance ){
					Map pfMap;
					pfMap.setString("ProfileCode", arSCode[j]);
					bm.setSubLabel2(arSCode[j]);
					bm.setSubMap("Profilemap", pfMap);
					bProfileFound = TRUE;
					break;
				}
			}
			//profile found?
			if( bProfileFound )break;
		}
		//profile found?
		if( bProfileFound )break;
	}
	
	//...if not: create profile
	if( !	bProfileFound ){
		arProfile.append(ppBm);
		//Add code to this beam
		Map pfMap;
		pfMap.setString("ProfileCode", arSCode[arProfile.length() - 1]);
		bm.setSubMap("Profilemap", pfMap);
		bm.setSubLabel2(arSCode[arProfile.length() - 1]);
	}
}

eraseInstance();






#End
#BeginThumbnail






#End
