#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
25.02.2010  -  version 1.2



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
/// <summary Lang=en>
/// Calculates the amount of roofing material needed for the selected roof
/// </summary>

/// <insert>
/// 
/// </insert>

/// <remark Lang=en>
/// .
/// </remark>

/// <version  value="1.02" date="25.02.2010"></version>

/// <history>
/// AS - 1.00 - 16.02.2010 -	Pilot version
/// AS - 1.01 - 16.02.2010 -	Update logging
/// AS - 1.02 - 25.02.2010 -	Output roofplane
/// </history>

// log levels
// 	0 = nothing
// 	1 = info
int nLogLevel = 1;

if( nLogLevel == 1 ){
	reportNotice("\n\n\n\t\tROOFING");
	reportNotice("\n----------------------------------------------------------------------------");
	reportNotice("\n----------------------------------------------------------------------------");
}

double dEps = Unit(.01, "mm");

PropString sDimStyle(0, _DimStyles, T("|Style|"));

// assign this tsl to the selected floorgroup
String arSNameFloorGroup[0];
Group arFloorGroup[0];
Group arAllGroups[] = Group().allExistingGroups();
for( int i=0;i<arAllGroups.length();i++ ){
	Group grp = arAllGroups[i];
	if( grp.namePart(2) == "" && grp.namePart(1) != ""){
		arSNameFloorGroup.append(grp.name());
		arFloorGroup.append(grp);
	}
}
PropString sNameFloorGroup(1, arSNameFloorGroup, T("|Assign to floorgroup|"));

String arSType[] = {
	"Classic zadeldak",
	"Classic enkelhellend",
	"Colorado",
	"Cosmos",
	"Cottage",
	"Royal",
	"Carports plat dak",
	"Carports zadeldak"
};
PropString sType(2, arSType, T("|Type|"));

String arSRoofing[] = {
	"Shingels",
	"Cambridge shingels",
	"Biber shingels",
	"Metro shingels",
	"Metaal profielplaten",
	"Dakpanplaten",
	"Epdm"
};
PropString sRoofing(3, arSRoofing, T("|Roofing|"));

String arSColor[] = {
	T("|Brown|"),
	T("|Black|"),
	T("|Green|"),
	T("|Red|"),
	T("|Blue|"),
	T("|Dual Brown|"),
	T("|Black-Brown|"),
	T("|Brown-Black|"),
	T("|Custom|")
};
PropString sColor(4, arSColor, T("|Color|"));
PropString sCustomColor(5, "", T("|Custom color|"));

if( _bOnInsert ){
	// only run this insert once
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	// show dialog
	if( _kExecuteKey == "" )
		showDialog();
	
	PrEntity ssE(T("|Select roofplanes|"), ERoofPlane());
	if( ssE.go() ){
		Entity arEnt[] = ssE.set();
		for( int i=0;i<arEnt.length();i++ ){
			ERoofPlane eRfPlane = (ERoofPlane)arEnt[i];
			if( eRfPlane.bIsValid() )
				_Entity.append(eRfPlane);
		}
	}
	
	_Pt0 = getPoint(T("|Select an insertion point|"));
	
	return;
}

// resolve properties, properties dialog is closed.
int nType = arSType.find(sType);
int nRoofing = arSRoofing.find(sRoofing);
int nColor = arSColor.find(sColor);
String sTypeRoofing = String(nType) + String(nRoofing);

if( nLogLevel == 1 ){
	reportNotice("\nModel:\t\t\t"+sType);
	reportNotice("\nBedekking:\t\t"+sRoofing);
	reportNotice("\n----------------------------------------------------------------------------");
}

String arSClassicColloradoCottage[] = {
	"00","10","20","40","70",
	"01","11","21","41","71",
	"02","12","22","42","72"
};

double dAreaPerPackRegular = 3.0; // m2
double dAreaPerPackCollorado = 3.1; // m2
int nShingelsPerPackRegular = 21;
int nShingelsPerPackCollorado = 20;
double dUsableArea = 0.143; // m2

// used for calculation of the main roof
double dAreaPerPack = dAreaPerPackRegular;
int nShingelsPerPack = nShingelsPerPackRegular;
if( nRoofing == 1 ){
	dAreaPerPack = dAreaPerPackCollorado;
	nShingelsPerPack = nShingelsPerPackCollorado;
}

Map mapRoofing;
int nStartShingels;
int nRidgeShingels;
int nShingels;
for( int i=0;i<_Entity.length();i++ ){
	ERoofPlane rfPlane = (ERoofPlane)_Entity[i];
	if( !rfPlane.bIsValid() )
		continue;
	
	// coordinate system
	CoordSys csRfPlane = rfPlane.coordSys();
	csRfPlane.vis(i);
	Point3d ptRfPlane = csRfPlane.ptOrg();
	Vector3d vxRfPlane = csRfPlane.vecX();
	Vector3d vyRfPlane = csRfPlane.vecY();
	Vector3d vzRfPlane = csRfPlane.vecZ();
	
	// line used for sorting
	Line lnX(ptRfPlane, vxRfPlane);
	Line lnY(ptRfPlane, vyRfPlane);
	
	// find values for calculation of 'shingels'
	double dLengthRfPn = 0;
	double dBaseSmall = 0;
	double dHeightRfPn;
	
	// shape
	PLine plRfPlane = rfPlane.plEnvelope();
	// and its points
	Point3d arPtRfPlane[] = plRfPlane.vertexPoints(FALSE);
	Point3d arPtRfPlaneY[] = lnY.orderPoints(arPtRfPlane);
	Point3d arPtRfPlaneX[] = lnX.orderPoints(arPtRfPlane);
	
	// height
	dHeightRfPn = vyRfPlane.dotProduct(arPtRfPlaneY[arPtRfPlaneY.length() - 1] - arPtRfPlaneY[0]);
	
	// length
	dLengthRfPn = vxRfPlane.dotProduct(arPtRfPlaneX[arPtRfPlaneX.length() - 1] - arPtRfPlaneX[0]);
	
	// height and big base must be more than zero
	if( (dHeightRfPn * dLengthRfPn) == 0 )
		continue;
		
	// convert to meters
	dHeightRfPn /= 1000;
	dLengthRfPn /= 1000;
	double dAreaRfPn = rfPlane.plEnvelope().area() / 1000000;
	
	Map mapRoofPlane;
	mapRoofPlane.setString("Code", rfPlane.code());
	mapRoofPlane.setPLine("Envelope", rfPlane.plEnvelope());
	mapRoofPlane.setPLine("WallBoundary", rfPlane.plWallBoundary());
	mapRoofPlane.setDouble("Area", dAreaRfPn, _kArea);
	mapRoofing.appendMap("RoofPlane", mapRoofPlane);
	
	if( nLogLevel == 1 ){
		reportNotice("\nLengte dakbalk:\t\t"+dLengthRfPn);
		reportNotice("\nLengte dakbeplanking:\t"+dHeightRfPn);
		reportNotice("\nOppervlakte:\t\t"+dAreaRfPn);
		reportNotice("\n----------------------------------------------------------------------------");
	}
	
	if( arSClassicColloradoCottage.find(sTypeRoofing) != -1 ){
		if( nType == 2 )
			nStartShingels += int(ceil(0.5 * dLengthRfPn));
		else
			nStartShingels += int(ceil(dLengthRfPn));
		int nRidge =  int(ceil(ceil(dLengthRfPn/dUsableArea)/dAreaPerPackRegular));
		if( nRidge > nRidgeShingels )
			nRidgeShingels = nRidge;
		nShingels += int(ceil(dAreaRfPn / dAreaPerPack * nShingelsPerPack));	
	}
}

if( arSClassicColloradoCottage.find(sTypeRoofing) != -1 ){	
	if( nLogLevel == 1 ){
		reportNotice("\nBegin-shingels:\t\t"+nStartShingels);
		reportNotice("\nNok-shingels:\t\t"+nRidgeShingels);
		reportNotice("\nShingels:\t\t\t"+nShingels);
		reportNotice("\n----------------------------------------------------------------------------");
	}
	
	int nPacks = int(nShingels/nShingelsPerPack);
	int nLoose = nShingels - nPacks * nShingelsPerPack + 3;
	if( nLoose/nShingelsPerPack >= 1 ){
		nPacks++;
		nLoose -= nShingelsPerPack;
	}
	if( nRoofing == 1 ){
		Map mapShingelsCollorado;
		mapShingelsCollorado.setString("TYPE", sType);
		mapShingelsCollorado.setString("ROOFING", sRoofing);
		mapShingelsCollorado.setInt("PACKS", nPacks);
		mapShingelsCollorado.setInt("LOOSE", nLoose);
		mapRoofing.setMap("SHINGELS COLLARADO", mapShingelsCollorado);
		
		if( nLogLevel == 1 ){
			reportNotice("\nCollorado Pakken:\t\t"+nPacks);
			reportNotice("\nCollorado Losse:\t\t"+nLoose);
			reportNotice("\n----------------------------------------------------------------------------");
		}
		
		int nTotalShingels = nStartShingels + nRidgeShingels;
		nPacks = int(nTotalShingels/nShingelsPerPackRegular);
		nLoose = nTotalShingels - nPacks * nShingelsPerPackRegular + 3;
		if( nLoose/nShingelsPerPackRegular >= 1 ){
			nPacks++;
			nLoose -= nShingelsPerPackRegular;
		}
		Map mapShingelsMarathon;
		mapShingelsMarathon.setString("TYPE", sType);
		mapShingelsMarathon.setString("ROOFING", sRoofing);
		mapShingelsMarathon.setInt("PACKS", nPacks);
		mapShingelsMarathon.setInt("LOOSE", nLoose);
		mapRoofing.setMap("SHINGELS MARATHON", mapShingelsMarathon);
		
		if( nLogLevel == 1 ){
			reportNotice("\nMarathon Pakken:\t"+nPacks);
			reportNotice("\nMarathon Losse:\t"+nLoose);
			reportNotice("\n----------------------------------------------------------------------------");
		}
	}
	else{
		if( nLogLevel == 1 ){
			reportNotice("\nRegular Pakken:\t\t"+nPacks);
			reportNotice("\nRegular Losse:\t\t"+nLoose);
			reportNotice("\n----------------------------------------------------------------------------");
		}
		int nTotalShingels = nPacks * nShingelsPerPack + nLoose + nStartShingels + nRidgeShingels;
		nPacks = int(nTotalShingels/nShingelsPerPack);
		nLoose = nTotalShingels - nPacks * nShingelsPerPack;
		if( nLoose/nShingelsPerPack >= 1 ){
			nPacks++;
			nLoose -= nShingelsPerPack;
		}

		Map mapShingels;
		mapShingels.setString("TYPE", sType);
		mapShingels.setString("ROOFING", sRoofing);
		mapShingels.setInt("PACKS", nPacks);
		mapShingels.setInt("LOOSE", nLoose);
		mapRoofing.setMap("SHINGELS REGULAR", mapShingels);
		
		if( nLogLevel == 1 ){
			reportNotice("\nTotaal Regular Pakken:\t"+nPacks);
			reportNotice("\nTotaal Regular Losse:\t"+nLoose);
			reportNotice("\n----------------------------------------------------------------------------");
		}
	}
}

// display
Display dp(-1);
dp.dimStyle(sDimStyle);
dp.draw(scriptName(), _Pt0, _XW, _YW, 1, 0);

// store data
_Map.setMap("ROOFING", mapRoofing);

// get the floorgroup for the main information
Group grpFloor = arFloorGroup[arSNameFloorGroup.find(sNameFloorGroup)];
// add this tsl to this floorgroup; to the dimension layer
grpFloor.addEntity(_ThisInst, TRUE, 0, 'I');

if( nLogLevel == 1 ){
	reportNotice("\n----------------------------------------------------------------------------\n\n");
}


/*

double H = 0;
double B = 0;
double T = 0;

for( int i=0;i<_Entity.length();i++ ){
	ERoofPlane rfPlane = (ERoofPlane)_Entity[i];
	if( !rfPlane.bIsValid() )
		continue;
	
	// coordinate system
	CoordSys csRfPlane = rfPlane.coordSys();
	csRfPlane.vis(i);
	Point3d ptRfPlane = csRfPlane.ptOrg();
	Vector3d vxRfPlane = csRfPlane.vecX();
	Vector3d vyRfPlane = csRfPlane.vecY();
	Vector3d vzRfPlane = csRfPlane.vecZ();
	
	// line used for sorting
	Line lnY(ptRfPlane, vyRfPlane);
	
	// find values for calculation of 'shingels'
	double dBaseBig = 0;
	double dBaseSmall = 0;
	double dHeight;
	
	// shape
	PLine plRfPlane = rfPlane.plEnvelope();
	// and its points
	Point3d arPtRfPlane[] = plRfPlane.vertexPoints(FALSE);
	Point3d arPtRfPlaneY[] = lnY.orderPoints(arPtRfPlane);
	
	// height
	dHeight = vyRfPlane.dotProduct(arPtRfPlaneY[arPtRfPlaneY.length() - 1] - arPtRfPlaneY[0]);
	
	// base(s)
	for( int j=1;j<arPtRfPlane.length();j++ ){
		Point3d ptFrom = arPtRfPlane[j-1];
		Point3d ptTo = arPtRfPlane[j];
		
		Vector3d vLnSeg(ptTo - ptFrom);
		double dLength = vLnSeg.length();
		vLnSeg.normalize();
		
		if( abs(abs(vxRfPlane.dotProduct(vLnSeg)) - 1) < dEps ){
			// horizontal
			if( dBaseBig == 0 ){
				dBaseBig = dLength;
			}
			else{
				if( abs(dLength - dBaseBig) < dEps ){
					dBaseSmall = dLength;
				}
				else{
					dBaseSmall = dBaseBig;
					dBaseBig = dLength;					
				}
			}					
		}		
	}
	
	// height and big base must be more than zero
	if( (dHeight * dBaseBig) == 0 )
		continue;
	
	// redefine big base
	int bIsRectangular = FALSE;
	if( abs(dBaseBig - dBaseSmall) < dEps ){
		bIsRectangular = TRUE;
	}
	else{
		dBaseBig = .5 * (dBaseBig - dBaseSmall);
	}
	
	// convert to meters
	dHeight /= 1000;
	dBaseBig /= 1000;
	dBaseSmall /= 1000;
	
/// oppervlakte 4 vlakten + overlap	 	= (H x (B+0,3)) x 4 / 3					 					= (((H x (B+0,3)) x 4) + ((H x T) x 2)) / 3				
/// beginshingels						= (B x 0,3) x 4 / 3						 					= (((B x 0,3) x 4) + (T x 0,3)) / 3				
/// shingels voor de nokstukken		= 4 x (afronden boven ((v H² + B²)/0,143/3))/21				 = (4 x (afronden boven ((v H² + B²)/0,143/3))/21) 				
/// 									 + (afronden boven((T +0,3)/0,143/3)/21)				
	
	if( dHeight > H )
		H = dHeight;
	if( dBaseBig > B )
		B = dBaseBig;
	if( dBaseSmall > T )
		T = dBaseSmall;
	
	double dArea1;
	double dArea2;
	double dArea3;
	
	if( bIsRectangular ){
		dArea1 = dBaseBig * dHeight / 3;
		dTotalArea1 += dArea1;
		dArea2 = 0.3 * dBaseBig / 3;
		dTotalArea2 += dArea2;
	}
	else{
		dArea1 = dHeight * ((dBaseBig + 0.3) + dBaseSmall) / 3;
		dTotalArea1 += dArea1;
		dArea2 = 0.3 * (dBaseBig + 0.5 * dBaseSmall)/ 3;
		dTotalArea2 += dArea2;
		dArea3 = ceil(sqrt(sqr(dHeight) + sqr(dBaseBig)) / 0.143 / 3) / 21;
		if( dBaseSmall > 0 )
			dArea3 += 0.5 * ceil((dBaseSmall + 0.3) / 0.143 / 3) / 21;
		dTotalArea3 += dArea3;
	}
}

// this is the original way, which is used by Chalet Centre. This tsl calculates per roofplane.
double dArea4 = (((H * (B+0.3)) * 4) + ((H * T) * 2)) / 3;
double dArea5 = (((B * 0.3) * 4) + (T * 0.3)) / 3;
double dArea6 = (4 * (ceil((sqrt(sqr(H) + sqr(B)))/0.143/3))/21) + (ceil((T +0.3)/0.143/3)/21);

// display
Display dp(-1);
dp.dimStyle(sDimStyle);
dp.draw(dTotalArea1, _Pt0, _XW, _YW, 1, -2);
dp.draw(dTotalArea2, _Pt0, _XW, _YW, 1, -5);
dp.draw(dTotalArea3, _Pt0, _XW, _YW, 1, -8);

double dArea1a = int(dTotalArea1) * 21;
double dArea1b = ceil((dTotalArea1 - int(dTotalArea1)) * 20 + 3);
double dShingels1 = (dArea1a + dArea1b) / 21;
int nPacks1 = int(dShingels1);
int nLoose1 = ceil((dShingels1 - int(dShingels1)) * 21);
Map mapMain;
mapMain.setInt("PACKS",nPacks1);
mapMain.setInt("LOOSE",nLoose1);
dp.draw("Hoofdvlak: " + nPacks1 + " pakken en "+nLoose1+ " losse shingels", _Pt0, _XW, _YW, 1, -11);

double dArea2a = int(dTotalArea2) * 21;
double dArea2b = ceil((dTotalArea2 - int(dTotalArea2)) * 20 + 3);
double dShingels2 = (dArea2a + dArea2b) / 21;
int nPacks2 = int(dShingels2);
int nLoose2 = ceil((dShingels2 - int(dShingels2)) * 21);
Map mapEave;
mapEave.setInt("PACKS",nPacks2);
mapEave.setInt("LOOSE",nLoose2);
dp.draw("Begin-shingels: " + nPacks2 + " pakken en "+nLoose2+ " losse shingels", _Pt0, _XW, _YW, 1, -14);

double dArea3a = int(dTotalArea3) * 21;
double dArea3b = ceil((dTotalArea3 - int(dTotalArea3)) * 20 + 3);
double dShingels3 = (dArea3a + dArea3b) / 21;
int nPacks3 = int(dShingels3);
int nLoose3 = ceil((dShingels3 - int(dShingels3)) * 21);
if( dTotalArea3 == 0 )
	nLoose3 = 0;

Map mapRidge;
mapRidge.setInt("PACKS",nPacks3);
mapRidge.setInt("LOOSE",nLoose3);
dp.draw("Nok-shingels: " + nPacks3 + " pakken en "+nLoose3+ " losse shingels", _Pt0, _XW, _YW, 1, -17);

_Map.setMap("MAIN", mapMain);
_Map.setMap("EAVE", mapEave);
_Map.setMap("RIDGE", mapRidge);

// get the floorgroup for the main information
Group grpFloor = arFloorGroup[arSNameFloorGroup.find(sNameFloorGroup)];
// add this tsl to this floorgroup; to the dimension layer
grpFloor.addEntity(_ThisInst, TRUE, 0, 'I');




#End
#BeginThumbnail


#End
