#Version 7
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
08.07.2008  -  version 0.3



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 3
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
* date: 05.05.2008
* version 0.1:	Pilot version
* date: 03.06.2008
* version 0.2:	Nailines always from bottom to top
*				Distance to top-, bottomplate and t-connections is adjusted
* date: 08.07.2008
* version 0.3:	Remove some redundant code
*
*/
double dEps(Unit(1,"mm"));

int arNZone[] = {1, -1};

double dSizeTP = U(54);
double dDistanceToTopPlateZn01 = U(135);
dDistanceToTopPlateZn01 -= dSizeTP;
double dDistanceToTopPlateZn06 = U(225);
dDistanceToTopPlateZn06 -= dSizeTP;
double arDDistanceToTopPlate[] = {dDistanceToTopPlateZn01, dDistanceToTopPlateZn06};

double dSizeBP = U(54);
double dDistanceToBottomPlateZn01 = U(225);
dDistanceToBottomPlateZn01 -= dSizeBP;
double dDistanceToBottomPlateZn06 = U(210);
dDistanceToBottomPlateZn06 -= dSizeBP;
double arDDistanceToBottomPlate[] = {dDistanceToBottomPlateZn01, dDistanceToBottomPlateZn06};

double dDistanceToTConnection = U(25);

double dDistanceToSheetEdge = U(22);

double dOffsetFromSheetJoint = U(12);

double dOffsetFromSheetEdge = U(10);

int nColorIndex = 4;

PropDouble dDistBetweenNailsZn01(0,U(200),T("Distance between nails zone 1"));
PropDouble dDistBetweenNailsZn06(1,U(200),T("Distance between nails zone 6"));
double arDDistBetweenNails[] = {dDistBetweenNailsZn01, dDistBetweenNailsZn06};

//Insert
if( _bOnInsert ){
	//Only execute insert once
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	//Select multiple elements
	PrEntity ssE(T("Select element(s) to nail"), ElementWallSF());
	Element arEl[0];
	if( ssE.go() ){
		arEl.append(ssE.elementSet());
	}
	
	//Tsl attributes
	String sScriptName = scriptName();
	Vector3d vUcsX = _XU;
	Vector3d vUcsY = _YU;

	int nArPropInt[0];
	double dArPropDouble[0];
	dArPropDouble.append(dDistBetweenNailsZn01);
	dArPropDouble.append(dDistBetweenNailsZn06);
	String sArPropString[0];
	
	Point3d arPt[0];
	Element arElem[0];
	GenBeam arGBm[0];
	
	//Insert tsl per element
	for( int i=0;i<arEl.length();i++ ){
		Element el = arEl[i];
		
		arElem.setLength(0);
		arElem.append(el);
		
		//insert this tsl
		TslInst thisTsl;
		thisTsl.dbCreate(sScriptName, vUcsX, vUcsY, arGBm, arElem, arPt, nArPropInt, dArPropDouble, sArPropString);
	}
	
	//Delete this instance
	eraseInstance();
	return;
}

//Check if there is a valid element selected.
if( _Element.length()==0 ){
	eraseInstance();
	return;
}

//Get element
Element el = _Element[0];
ElementWallSF elSF = (ElementWallSF)el;

//Create coordsys
CoordSys csEl = elSF.coordSys();
Vector3d vx = csEl.vecX();
Vector3d vy = csEl.vecY();
Vector3d vz = csEl.vecZ();
//Set origin point
_Pt0 = csEl.ptOrg();

//Display
Display dp(-1);

//Collect beams used for nailing
Beam arAllBeams[] = el.beam();
Beam arBm[] = NailLine().removeGenBeamsWithNoNailingBeamCode(arAllBeams);
Beam arBmVert[] = vx.filterBeamsPerpendicular(arBm);

//Find top and bottom plates
int arNTypeTopPlate[] = {
	_kTopPlate,
	_kSFTopPlate,
	_kSFAngledTPLeft,
	_kSFAngledTPRight
};
int arNTypeBottomPlate[] = {
	_kSFBottomPlate
};
Beam arBmTopPlate[0];
Beam arBmBottomPlate[0];
for( int i=0;i<arAllBeams.length();i++ ){
	Beam bm = arAllBeams[i];
	int nType = bm.type();
	
	if( arNTypeTopPlate.find(nType) != -1 ){//Top plates
		arBmTopPlate.append(bm);
	}
	else if( arNTypeBottomPlate.find(nType) != -1 ){//Bottom plates
		arBmBottomPlate.append(bm);
	}
}

//LineSeg used during development
LineSeg lnSegMinMax = elSF.segmentMinMax();
dp.draw(lnSegMinMax);

// remove all nailing lines of nZone with color nColorIndex
for( int i=0;i<arNZone.length();i++ ){
	int nZone = arNZone[i];
	NailLine nlOld[] = el.nailLine(nZone);
	for( int n=0; n<nlOld.length(); n++ ){
		NailLine nl = nlOld[n];
		if( nl.color() == nColorIndex ){
			nl.dbErase();
		}
	}
}

for( int i=0;i<arBm.length();i++ ){
	//Put nailing on this beam
	Beam bm = arBm[i];
	Beam arBmToNail[0];
	arBmToNail.append(bm);
	
	//beams to check for possible T-Connections
	Beam arBeamsToCheck[] = bm.filterGenBeamsNotThis(arAllBeams);
	
	//Apply nailing per zone
	for( int j=0;j<arNZone.length();j++ ){
		//Zone to nail
		int nZone = arNZone[j];
		if( nZone == 0 )continue;
		
		//Side
		int nSide = nZone/abs(nZone);
		
		//Distance between nails
		double dDistBetweenNails = arDDistBetweenNails[j];
		
		//Distance to top/bottom plate
		int dDistanceToTopPlate = arDDistanceToTopPlate[j];
		int dDistanceToBottomPlate = arDDistanceToBottomPlate[j];
		
		// get coordSys of the back of zone 1 or -1, the surface of the beams
		CoordSys csBeam = el.zone(nSide).coordSys();csBeam.vis();
		// get the coordSys of the back of the zone to nail
		CoordSys csSheet = el.zone(nZone).coordSys();
		
		//Plane describing the beam
		Plane planeBeam(csBeam.ptOrg(),csBeam.vecZ());
		double dTolDistPlaneBeam = U(3);
		double dShrinkDistBeam = dOffsetFromSheetEdge;
		
		//Plane describing the sheet
		Plane planeSheet(csSheet.ptOrg(),csSheet.vecZ());
		double dTolDistPlaneSheet = U(3);
		double dShrinkDistSheet = U(10);
		
		//Nailine properties
		int bAllowSheetsToMerge = FALSE;
		double dShrinkDistNailLine = -dShrinkDistBeam;
		
		//Sheets to nail
		Sheet arSh[] = el.sheet(nZone);
		
		//Used to transform the nailines
		Point3d ptBm = bm.ptCen() + csBeam.vecZ() * csBeam.vecZ().dotProduct((csBeam.ptOrg() - csBeam.vecZ() * U(1)) - bm.ptCen());
		double dTransformX = 0;
		Vector3d vTransformX = bm.vecX();
		//Calculate the transformations
		for( int nDirection=-1;nDirection<2;nDirection+=2 ){
			Beam arBmTConnection[] = bm.filterBeamsHalfLineIntersectSort(arBeamsToCheck, ptBm, -nDirection*bm.vecX());
			Body(bm.realBody()).vis(3);
			
			Beam bmT;
			if( arBmTConnection.length() == 0 ){//no t-connection
				dTransformX += nDirection*.5*dDistanceToSheetEdge;
				dShrinkDistNailLine += .5*dDistanceToSheetEdge;
			}
			else{//t-connection
				bmT = arBmTConnection[0];
				Body(bmT.realBody()).vis(5);
				int nType = bmT.type();
				
				if( arNTypeTopPlate.find(nType) != -1 ){//Top plates
					dTransformX += nDirection*.5*dDistanceToTopPlate;
					dShrinkDistNailLine += .5*dDistanceToTopPlate;
				}
				else if( arNTypeBottomPlate.find(nType) != -1 ){//Bottom plates
					dTransformX += nDirection*.5*dDistanceToBottomPlate;
					dShrinkDistNailLine += .5*dDistanceToBottomPlate;
				}
				else{
					dTransformX += nDirection*.5*dDistanceToTConnection;
					dShrinkDistNailLine += .5*dDistanceToTConnection;
				}
			}
		}
	
		// calculate the nailing lines
		LineSeg arSeg[] = NailLine().calculateAllowedNailLineSegments(
			arBmToNail, planeBeam, dTolDistPlaneBeam, dShrinkDistBeam,
			arSh, planeSheet, dTolDistPlaneSheet, dShrinkDistSheet,
			bAllowSheetsToMerge, dShrinkDistNailLine
		);
		
		// now add nailing lines
		for (int n=0; n<arSeg.length(); n++) {
			LineSeg lnSeg = arSeg[n];
//			lnSeg.vis(1);
			lnSeg.transformBy(vTransformX * dTransformX);
//			lnSeg.vis(4);
			Point3d ptStart = lnSeg.ptStart();
			Point3d ptEnd = lnSeg.ptEnd();
			
			//Swap points if needed nailines always upwards for Randek
			if( vy.dotProduct(ptStart - ptEnd) > 0 ){
				Point3d ptTmp = ptStart;
				ptStart = ptEnd;
				ptEnd = ptTmp;
			}
			
			// make ElemNail tool to be used in the construction of a nailing line
			int nToolIndex = 0;
			ElemNail enl(nZone, ptStart, ptEnd, dDistBetweenNails, nToolIndex);
			
			// add the nailing line to the database
			NailLine nl;
			nl.dbCreate(el, enl);
			nl.setColor(nColorIndex); // set color of Nailing line
			
//			dp.draw(lnSeg);
		}
	}
}

eraseInstance();





#End
#BeginThumbnail




#End
