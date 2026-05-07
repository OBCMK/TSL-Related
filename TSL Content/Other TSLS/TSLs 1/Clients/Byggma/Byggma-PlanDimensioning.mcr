#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
14.11.2008  -  version 1.5







#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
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
* date: 11.09.2008
* version 1.0: 	Pilot version
* date: 18.09.2008
* version 1.1: 	Increase number of properties
* version 1.2: 	Change OPM names, add option to turn off dimensioning of main beams
* date: 03.10.2008
* version 1.3: Add option to add referencepoints to the dimline
* date: 12.11.2008
* version 1.4: Toolpalette code added
*				Assign to floorgroup; layer 'D0'
* date: 14.11.2008
* version 1.5:Store state in dwg, do not recalc at dwgin
*
*/

//Script uses mm
double dEps = Unit(.01,"mm");

//Dimension style
PropString sDimStyle(0, _DimStyles, T("|Dimension style|"));

//Used to set the dimensioning side. Which side of the entity's in the element is dimensioned.
String arSSide[]={T("|Left|"),T("|Center|"),T("|Right|"), T("|Left & Right|")};
int arNSide[]={_kLeft, _kCenter, _kRight, _kLeftAndRight};
PropString sSide(1,arSSide,T("|Point on beam|"));

//Used to set the dimension line to specific side of the element.
String arSAlignment[] = {T("|Vertical left|"),T("|Vertical right|"), T("|Horizontal bottom|"), T("|Horizontal top|")};
PropString sAlignment(2,arSAlignment,T("|Placement|"));

//Offset from elements
PropDouble dOffset(0, U(200), T("|Offset|"));

//Used to set the dimension style
String arSDisplayMode[] ={	T("|Delta perpendicular|"),
							T("|Delta parallel|"),
							T("|Cummulative perpendicular|"),
							T("|Cummalative parallel|"),
							T("|Both perpendicular|"),
							T("|Both parallel|"),
							T("|Delta parallel, Cummalative perpendicular|"),
							T("|Delta perpendicular, Cummalative parallel|")
						};
PropString sDisplayMode(3,arSDisplayMode,T("|Display mode|"));
int arNDisplayModeMiddle[] = {_kDimPerp, _kDimPar,_kDimNone,_kDimNone,_kDimPerp,_kDimPar,_kDimPar,_kDimPerp};
int arNDisplayModeEnd[] = {_kDimNone,_kDimNone,_kDimPerp, _kDimPar,_kDimPerp,_kDimPar,_kDimPerp,_kDimPar};

//Used to set the side of the text.
String sArDeltaOnTop[]={T("|Above|"),T("|Below|")};
int nArDeltaOnTop[]={TRUE,FALSE};
PropString sDeltaOnTop(4,sArDeltaOnTop,T("|Side of delta|"),0);

PropString sValidBC(5,"KP1;KP2;BK1;K1",T("|Valid beam codes|"));

//Rafters/Floor joists	
String arSYesNo[] = {T("|Yes|"), T("|No|")};
int arNYesNo[] = {_kYes, _kNo};
PropString sDimensionMainBeams(6, arSYesNo, T("|Dimension element main beams|"));

String arSReferenceMode[] = {T("|No reference|"), T("|Element extremes|"), T("|Zone extremes|")};
PropString sReferenceMode(7, arSReferenceMode, T("|Reference|"));

int arNZone[] = {0, 1, 2, 3, 4, 5, 6, 7, 8, 9};
PropInt nReferenceZone(0, arNZone, T("|Reference zone|"));

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

if( _bOnInsert ){
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	_Viewport.append(getViewport(T("|Select a viewport|")));
	
	//Showdialog
	if (_kExecuteKey=="")
	showDialog();
	return;
}

int nSide = arNSide[arSSide.find(sSide,0)];

int nAlignment = arSAlignment.find(sAlignment,0);

int nDisplayModeMiddle = arNDisplayModeMiddle[arSDisplayMode.find(sDisplayMode,0)];

int nDisplayModeEnd = arNDisplayModeEnd[arSDisplayMode.find(sDisplayMode,0)];

int nDeltaOnTop = nArDeltaOnTop[sArDeltaOnTop.find(sDeltaOnTop,0)];

String sListOfValidBC = sValidBC + ";";
String arSValidBeamCodes[0];
int nIndexBC = 0; 
int sIndexBC = 0;
while(sIndexBC < sListOfValidBC.length()-1){
	String sTokenBC = sListOfValidBC.token(nIndexBC);
	nIndexBC++;
	if(sTokenBC.length()==0){
		sIndexBC++;
		continue;
	}
	sIndexBC = sListOfValidBC.find(sTokenBC, 0);

	arSValidBeamCodes.append(sTokenBC);
}

int nDimensionMainBeams = arNYesNo[arSYesNo.find(sDimensionMainBeams, 0)];

int nReferenceMode = arSReferenceMode.find(sReferenceMode,0);

int nRefZone = nReferenceZone;
if( nRefZone > 5 ){
	nRefZone = -(nRefZone - 5);
}

//Check if there are entities selected.
if( _Viewport.length() == 0 ){
	eraseInstance();
	return;
}

//Get viewport
Viewport vp = _Viewport[0];
if( !vp.element().bIsValid() )return;

//Transformation coordinate systems
CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert();

//Display
Display dp(-1);
double dVpScale = ps2ms.scale();
dp.dimStyle(sDimStyle, dVpScale);

//Element set current in this viewport
Element elInVp = vp.element();
assignToElementFloorGroup(elInVp, TRUE, 0, 'D');

//All entities in this floorgroup
Group grpEl = elInVp.elementGroup();
Group grpFloor = grpEl.namePart(0) + "\\" + grpEl.namePart(1);
Entity arEnt[] = grpFloor.collectEntities(TRUE, ElementRoof(), _kAllSpaces);

//Vectors
Vector3d vx = _XW;
Vector3d vy = _YW;
Vector3d vz = _ZW;

//Lines
Line lnX(_Pt0, vx);
Line lnY(_Pt0, vy);

//Valid beam types
int arNValidBeamTypes[] = {
	_kDakCenterJoist,
	_kDakLeftEdge,
	_kDakRightEdge
};
if( !nDimensionMainBeams ){
	arNValidBeamTypes.setLength(0);
}

Beam arBmToDim[0];

//use extreme points as reference points
Point3d arPtRef[0];

Point3d arPtAllMS[0];
for( int e=0;e<arEnt.length();e++ ){
	Entity ent = arEnt[e];
	Element el = (Element)ent;
	ElementRoof elRoof = (ElementRoof)el;
	if( elRoof.bIsValid() ){
		Beam arBm[] = elRoof.beam();
		for( int i=0;i<arBm.length();i++ ){
			Beam bm = arBm[i];
			
			Body bdBm = bm.realBody();
			bdBm.transformBy(ms2ps);
			arPtAllMS.append(bdBm.allVertices());
			
			if( _bOnDebug ){
				bdBm.transformBy(1000*_ZW);
				bdBm.vis(bm.color());
			}
			
			String sBmCode = bm.name("beamCode").token(0);
			
			if( arNValidBeamTypes.find(bm.type()) != -1 || arSValidBeamCodes.find(sBmCode) != -1 ){
				arBmToDim.append(bm);
			}
		}
		if( nReferenceMode == 1 || nReferenceMode == 2 ){
			GenBeam arGBm[] = elRoof.genBeam();
			for( int i=0;i<arGBm.length();i++ ){
				GenBeam gBm = arGBm[i];

				if( nReferenceMode == 2 ){
					int nZone = gBm.myZoneIndex();
					if( nZone != nRefZone )continue;
				}
				
				Body bdGBm = gBm.realBody();		
				arPtRef.append(bdGBm.allVertices());
			}
		}		
	}
}

//Extremes reference points

Point3d arPtReference[0];
if( nReferenceMode > 0 ){
	Point3d arPtRefX[] = lnX.orderPoints(arPtRef);
	Point3d arPtRefY[] = lnY.orderPoints(arPtRef);
	
	if( nAlignment < 2 ){	//vertical
		if( arPtRefY.length() > 0 ){
			arPtReference.append(arPtRefY[0]);
			arPtReference.append(arPtRefY[arPtRefY.length() -1]);
		}
	}
	else{					//horizontal
		if( arPtRefX.length() > 0 ){
			arPtReference.append(arPtRefX[0]);
			arPtReference.append(arPtRefX[arPtRefX.length() -1]);
		}
	}
}

//Extremes
Point3d arPtAllX[] = lnX.orderPoints(arPtAllMS);
Point3d arPtAllY[] = lnY.orderPoints(arPtAllMS);
Point3d ptBottomLeftPS = arPtAllX[0] + vy * vy.dotProduct(arPtAllY[0] - arPtAllX[0]);
Point3d ptTopRightPS = arPtAllX[arPtAllX.length()  -1] + vy * vy.dotProduct(arPtAllY[arPtAllY.length()  -1] - arPtAllX[arPtAllX.length()  -1]);

arPtAllX[0].vis(3);
arPtAllY[0].vis(5);
arPtAllX[arPtAllX.length()  -1].vis(1);

//Define dimension line
								//Alignment
Point3d ptDimPS;
Vector3d vOffset;
Vector3d vxDimPS;
Vector3d vyDimPS;
if( nAlignment == 0 ){			//vertical left
	ptDimPS = ptBottomLeftPS;
	vOffset = -vx;
	vxDimPS = vy;
	vyDimPS = -vx;
}
else if( nAlignment == 1 ){	//vertical right
	ptDimPS = ptTopRightPS;
	vOffset = vx;
	vxDimPS = vy;
	vyDimPS = -vx;
}
else if( nAlignment == 2 ){	//horizontal bottom
	ptDimPS = ptBottomLeftPS;
	vOffset = -vy;
	vxDimPS = vx;
	vyDimPS = vy;
}
else{							//horiontal top
	ptDimPS = ptTopRightPS;
	vOffset = vy;
	vxDimPS = vx;
	vyDimPS = vy;
}
Point3d ptDimMS = ptDimPS;		ptDimMS.transformBy(ps2ms);
Vector3d vxDimMS = vxDimPS;	vxDimMS.transformBy(ps2ms);
Vector3d vyDimMS = vyDimPS;	vyDimMS.transformBy(ps2ms);

Line lnDim(ptDimMS, vxDimMS);
DimLine dimLine(ptDimMS + vOffset * dOffset, vxDimMS, vyDimMS);
Point3d arPtDim[] = dimLine.collectDimPoints(arBmToDim, nSide);
arPtDim.append(arPtReference);
arPtDim = lnDim.projectPoints(arPtDim);
arPtDim = lnDim.orderPoints(arPtDim);
Dim dim(dimLine, arPtDim, "<>", "<>", nDisplayModeMiddle, nDisplayModeEnd);
dim.transformBy(ms2ps);
dim.setDeltaOnTop(nDeltaOnTop);
dim.setReadDirection(-_XW + _YW);
dp.draw(dim);



#End
#BeginThumbnail




#End
