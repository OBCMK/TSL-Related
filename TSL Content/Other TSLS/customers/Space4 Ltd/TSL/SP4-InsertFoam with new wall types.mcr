#Version 7
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
27.02.2009  -  version 0.5





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 5
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------------
*  Copyright (C) 2008 by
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
* REVISION HISTORY
* -------------------------
*
* Created by: Anno Sportel (as@hsb-cad.com)
* date: 26.05.2008
* version 0.1: 	Pilot version
* date: 11.06.2008
* version 0.2: 	Ignore I-walls; add MineralWool to V-walls
* date: 12.06.2008
* version 0.3: 	Ignore G-walls
* date: 26.02.2009
* version 0.4: 	Add BlockFoamEsu and some additional logic.
* date: 27.02.2009
* version 0.5: 	Solved compilation error for older versions of hsbCAD
*
*/
double dEps = Unit( 1, "mm");

//Minimum distance between studs
PropDouble dControlLength(0, U(100), "Min. distance");
//Minimum volume
PropDouble dControlVolume(1, U(7000000), "Min. volume");
dControlVolume.setFormat(_kVolume);

//Name of tsl
String sTslName = "SP4-Foam";

//Codes to ignore
String arSWallTypeToIgnore[] = {
	"I",
	"J",
	"G",
	"R",
	"C",
	"S"
};

//Codes with Mineral wool
String arSWallTypeMineralWool[] = {
	"V",
	"O",
	"P"
};

if( _bOnInsert ){
	if( insertCycleCount()>1 ){eraseInstance(); return;}
	
	showDialogOnce("_Default");
	
	PrEntity ssE("\nSelect a set of elements",Element());
	if(ssE.go()){
		_Element.append(ssE.elementSet());
	}
	
	String strScriptName = "SP4-InsertFoam with new wall types"; // name of the script
	Vector3d vecUcsX(1,0,0);
	Vector3d vecUcsY(0,1,0);
	Beam lstBeams[0];
	Element lstElements[0];
	
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
	
	lstPropDouble.append(dControlLength);
	lstPropDouble.append(dControlVolume);
	
	for( int e=0;e<_Element.length();e++ ){
		Element el = _Element[e];
	
		lstElements.setLength(0);
		lstElements.append(el);
	
		TslInst tsl;
		tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString);
	}
	
	eraseInstance();
	return;
}

if( _Element.length() == 0 ){
	eraseInstance();
	return;
}

Element el = _Element[0];
String sWallType = el.code();
if( arSWallTypeToIgnore.find(sWallType) != -1 ){
	eraseInstance();
	return;
}

TslInst arTsl[] = el.tslInst();
for( int i=0;i<arTsl.length();i++ ){
	TslInst tsl = arTsl[i];
	if( tsl.scriptName() == sTslName ){
		tsl.dbErase();
	}
}

CoordSys csEl = el.coordSys();
_Pt0 = csEl.ptOrg();

//Thickness zone 0
double dElH = el.zone(0).dH();

CoordSys csBeam = el.zone(-1).coordSys();
PlaneProfile ppBeam(csBeam);

PlaneProfile ppBrutto = el.profBrutto(0);

//Plane describing the beam
Plane pnBeam(csBeam.ptOrg(),csBeam.vecZ());
		
Beam arBm[] = el.beam();
Opening arOp[] = el.opening();

for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];
	ppBeam.unionWith(bm.realBody().extractContactFaceInPlane(pnBeam, U(10)));
}
for( int i=0;i<arOp.length();i++ ){
	Opening op = arOp[i];
	ppBeam.joinRing(op.plShape(), _kAdd);
}

ppBeam.shrink(-U(5));
ppBeam.shrink(U(5));
ppBeam.vis();

PLine arPLineBeam[] = ppBeam.allRings();
int arNRingIsOpening[] = ppBeam.ringIsOpening();

//TSL properties

Beam arTslBeam[0];
Point3d arTslPoints[0];
int arTslInt[0];
String arTslString[0];
double arTslDouble[0];
arTslDouble.append(dControlLength);
arTslDouble.append(dControlVolume);
Entity arTslEntity[0];
arTslEntity.append(el);			

Map mpTsl;

String sIsJobShopPanel = el.number().left(3);
sIsJobShopPanel .makeUpper();

int bIsJobShopPanel = FALSE;
if( sIsJobShopPanel == "JOB" )
	bIsJobShopPanel =TRUE;

if (bIsJobShopPanel) 
	reportMessage("Job Shop Panel");
else
	reportMessage("Not Job Shop Panel");

for( int i=0;i<arPLineBeam.length();i++ ){
	PLine plFoam = arPLineBeam[i];
	Body bdFoam(plFoam, csEl.vecZ() * dElH);
	int bIsRing = arNRingIsOpening[i];

	if( bIsRing){
		if( ppBrutto.pointInProfile(bdFoam.ptCen()) == _kPointInProfile ){
			//Length
			double dLength = bdFoam.lengthInDirection(csEl.vecX());
			//Volume
			double dVolume = bdFoam.volume();
			
			if( dLength < dEps ){
				continue;
			}
			
			String sType = "";//"SP-BLOCKFOAMSU";
			if( arSWallTypeMineralWool.find(sWallType) != -1 ){
				sType = "SP-MINERALWOOL";
			}

			if(sType=="" && bIsJobShopPanel == FALSE && dLength >= dControlLength && dVolume >= dControlVolume ){
				sType = "SP-FOAM";
			}
			
			// If we have not allocated a foam type the it must be block foam
			// so we must decide what type to use.
			if (sType == ""){
			
				if (bIsJobShopPanel == TRUE){
					if (dLength >= dControlLength){
						sType = "SP-BLOCKFOAMESU";
					}
					else {
						sType = "SP-BLOCKFOAMK9";
					}
				}
				else {
					if (dVolume < dControlVolume && dLength >= dControlLength ){
						sType = "SP-BLOCKFOAMESU";
					}
					else {
						sType = "SP-BLOCKFOAMK9";	
					}
				}
			}
			
			if (sType == ""){
				sType = "SP-BLOCKFOAMK9"	;
			}
			
			arTslString.setLength(0);
			arTslString.append(sType);
			
			mpTsl.setPLine("FOAM", plFoam, _kAbsolute);
			
			TslInst tslFoam;
			tslFoam.dbCreate( sTslName, csEl.vecX(), csEl.vecY(), arTslBeam, arTslEntity, arTslPoints, arTslInt, arTslDouble, arTslString, 1, mpTsl);
		}
	}
}

eraseInstance();






#End
#BeginThumbnail






#End
