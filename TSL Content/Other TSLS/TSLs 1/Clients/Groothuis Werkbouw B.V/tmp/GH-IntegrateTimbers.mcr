#Version 7
#BeginDescription









#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 4
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------
*  Copyright (C) 2005 by
*  hsbSOFT N.V.
*  THE NETHERLANDS
*
*  The program may be used and/or copied only with the written
*  permission from hsbSOFT N.V., or in accordance with
*  the terms and conditions stipulated in the agreement/contract
*  under which the program has been supplied.
*
*  All rights reserved.
*
*
* REVISION HISTORY
* ----------------
*
* Revised: Anno Sportel 050701 (v1.0)
* Change: First revision
*
* Revised: Anno Sportel 050720 (v1.1)
* Change: Extend list of beams that needs to be integrated.
*
* Revised: Anno Sportel 060928 (v1.2)
* Change: Let it work for roofelements
*
* Revised: Anno Sportel 060929 (v1.3)
* Change: Solve problem with supporting cross beam
*              Add a list of beamcodes. Beams with this code needs to be integrated too.
*
* Revised: Anno Sportel 070615 (v1.4)
* Change: Allow selection of multiple elements
*
*/

Unit (1,"mm");
double dEps = U(0.05);

PropDouble dIntegrate(0, U(15), "Integrate");

if(_bOnInsert){
	PrEntity ssE(T("Select one or more elements"),Element());
	
	if( ssE.go() ){
		_Element.append(ssE.elementSet());
	}
	showDialogOnce();
}

if(_Element.length()==0 || _bOnElementDeleted){eraseInstance(); return;}


String strScriptName = "GH-IntegrateStuds-Cut"; // name of the script that is inserted by this tsl.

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
	"DAKRAAM"
};

String arSExcludeBmCode[] = {
	"N",
	"SPANO"
};

for( int e=0;e<_Element.length();e++ ){
	Element el = _Element[e];
	_Pt0 = el.ptOrg();
	TslInst arTsl[] = el.tslInst();
	for(int i=0;i<arTsl.length();i++){
		TslInst tsl = arTsl[i];
		if( tsl.scriptName() == strScriptName ){
			tsl.dbErase();
		}
	}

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
}
eraseInstance();
	
	

#End
#BeginThumbnail




#End
