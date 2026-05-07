#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
27.04.2010  -  version 1.04








#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 4
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl integrates beams at T-Connections. This tsl also contains some filtering, not all T-Connections are integrated.
/// </summary>

/// <insert>
/// Select an element and a point
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>

/// <version  value="1.04" date="27.04.2010"></version>

/// <history>
/// 1.00 - 10.07.2005 - 	Pilot version
/// 1.01 - 20.07.2005 - 	Extend list of beams that needs to be integrated
/// 1.02 - 28.09.2006 - 	Let it work for roofelements
/// 1.03 - 29.09.2006 - 	Solve problem with supporting cross beam; Add a list of beamcodes. Beams with this code needs to be integrated too
/// 1.04 - 27.04.2010 - 	Add gap as a property
/// </hsitory>


Unit (1,"mm");
double dEps = U(0.05);

PropDouble dIntegrate(0, U(15), T("|Integrate|"));

PropDouble dGap(1, U(1), T("|Gap|"));

if(_bOnInsert){
	_Element.append(getElement(T("Select an element")));
	showDialogOnce();
}

if(_Element.length()==0 || _bOnElementDeleted){eraseInstance(); return;}

Element el = _Element[0];
_Pt0 = el.ptOrg();

String strScriptName = "HSB-IntegrateTimbers-Cut"; // name of the script that is inserted by this tsl.

TslInst arTsl[] = el.tslInst();
for(int i=0;i<arTsl.length();i++){
	TslInst tsl = arTsl[i];
	if( tsl.scriptName() == strScriptName ){
		tsl.dbErase();
	}
}

int arNBmType[] = {
	_kStud,
	_kKingStud,
	_kSFStudLeft,
	_kSFStudRight,
	_kSFJackUnderOpening,
	_kSFJackOverOpenig,
	_kSFTransom,
	_kSFAngledTPRight,
	_kSFAngledTPLeft,
	_kDakCenterJoist,
	_kDakLeftEdge,
	_kDakRightEdge
};

String arSBmCode[] = {
	"Add beamcodes to integrate here"
};

Beam arBm[] = el.beam();

Beam arBmToStretch[0];
for(int i=0;i<arBm.length();i++){
	Beam bm = arBm[i];
	if( arNBmType.find(bm.type()) != -1 ){
		arBmToStretch.append(bm);
	}
	if( arSBmCode.find(bm.name("beamcode").token(0)) != -1 ){
		arBmToStretch.append(bm);
	}
	
	if(_bOnDebug){
		Display dpDebug(bm.color());
		dpDebug.draw(Body(bm.realBody()));
	}
}

String arSExcludeBmCode[] = {
	"Add beamcodes to explude here"
};

for(int i=0;i<arBmToStretch.length();i++){
	Beam bm = arBmToStretch[i];
	
	//Find female beam for T-connection (bmT). 
	Line ln(bm.ptCen(), bm.vecX());
	int bTopSet = FALSE;
	int bBottomSet = FALSE;
	double dTop;
	double dBottom;
	Beam bmTop;
	Beam bmBottom;
	for(int j=0;j<arBm.length();j++){
		Beam bmT = arBm[j];
		if( bmT.vecX().isParallelTo(bm.vecX()) ) continue;
		if( el.vecZ().dotProduct(bmT.ptCen() - (el.ptOrg() - el.vecZ() * el.zone(0).dH())) < 0 ) continue;
				
		//get the angle of the beam on the positive side of the beam Add a ">" sign to it (this is the token).
		String sCutPAngle = bmT.strCutPC() + ">";
		//filter the angle out of sCutPAngle (0.00>30.00>). Get index 0 of the string use ">" as seperation sign.
		String sPAngle = sCutPAngle.token(0,">");
		//Convert angle to double
		double dPAngle = sPAngle.atof();
		//get the angle of the beam on the negative side of the beam Add a ">" sign to it (this is the token).
		String sCutNAngle = bmT.strCutNC() + ">";
		//filter the angle out of sCutNAngle (0.00>30.00>). Get index 0 of the string use ">" as seperation sign.
		String sNAngle = sCutNAngle.token(0,">");
		//Convert angle to double
		double dNAngle = sNAngle.atof();
		
		Vector3d vPn = el.vecZ().crossProduct(bmT.vecX());
		Point3d ptBmMax = bmT.ptRef() + bmT.vecX() * (bmT.dLMax() - 0.5 * bmT.dD(vPn) * tan(abs(dPAngle)));
		Point3d ptBmMin = bmT.ptRef() + bmT.vecX() * (bmT.dLMin() + 0.5 * bmT.dD(vPn) * tan(abs(dNAngle)));

		Point3d ptIntersect = ln.intersect(Plane(bmT.ptCen(), vPn), 0);
		//Check if intersection point is at the right side and check if it is a valid intersection point
		if( (bmT.vecX().dotProduct(ptIntersect - ptBmMax) * bmT.vecX().dotProduct(ptIntersect - ptBmMin)) < 0 ){
			//Valid point
			double dDist = bm.vecX().dotProduct(ptIntersect - bm.ptCen());
			if( dDist > 0 ){
				//top
				if( !bTopSet ){
					dTop = dDist;
					bmTop = bmT;
					bTopSet = TRUE;
				}
				else{
					if( (dTop - dDist) > dEps ){
						dTop = dDist;
						bmTop = bmT;
					}
				}
			}
			else{
				//bottom
				if( !bBottomSet ){
					dBottom = dDist;
					bmBottom = bmT;
					bBottomSet = TRUE;
				}
				else{
					if( (dDist - dBottom) > dEps ){
						dBottom = dDist;
						bmBottom = bmT;
					}
				}				
			}			
		}
	}
	
	Point3d ptTop = bm.ptCen() + bm.vecX() * dTop;ptTop.vis(3);
	Point3d ptBottom = bm.ptCen() + bm.vecX() * dBottom;ptBottom.vis(6);
		
	//-----------------------------------------------------------------------------------------------------------
	//                                                   General tsl settings
	Vector3d vecUcsX(1,0,0);
	Vector3d vecUcsY(0,1,0);
	Beam lstBeams[0];
	Element lstElements[0];
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
	lstPropDouble.append(dIntegrate);
	lstPropDouble.append(dGap);

	//-----------------------------------------------------------------------------------------------------------
	//                                                  	Cut at top of beam
	if( !bmTop.bIsValid() )continue;
	

	lstBeams.append(bm);
	lstBeams.append(bmTop);

	vecUcsX = bm.vecX();
	vecUcsY = el.vecZ().crossProduct(vecUcsX);
	
	if( arSExcludeBmCode.find(bmTop.name("beamcode").token(0)) == -1 ){
		TslInst tslCutTop;
		tslCutTop.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, 
							lstPropInt, lstPropDouble, lstPropString ); // create new instance
	}
	//-----------------------------------------------------------------------------------------------------------
	//                                               Cut at bottom of beam
	if( !bmBottom.bIsValid() )continue;
	
	
	lstBeams.setLength(0);
	lstBeams.append(bm);
	lstBeams.append(bmBottom);
	
	vecUcsX = -bm.vecX();
	vecUcsY = el.vecZ().crossProduct(vecUcsX);
	
	if( arSExcludeBmCode.find(bmBottom.name("beamcode").token(0)) == -1 ){
		TslInst tslCutBottom;
		tslCutBottom.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, 
							lstPropInt, lstPropDouble, lstPropString ); // create new instance
	}
}

eraseInstance();



#End
#BeginThumbnail




#End
