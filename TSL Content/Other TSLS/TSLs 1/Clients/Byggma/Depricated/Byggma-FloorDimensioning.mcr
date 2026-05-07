#Version 7
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
18.09.2008  -  version 1.1





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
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
*
*/

//Script uses mm
double dEps = Unit(.01,"mm");

//Dimension style
PropString sDimStyle(0, _DimStyles, T("|Dimension style|"));

//Used to set the dimensioning side. Which side of the entity's in the element is dimensioned.
String arSSide[]={T("|Left|"),T("|Center|"),T("|Right|"), T("|Left & Right|")};
int arNSide[]={_kLeft, _kCenter, _kRight, _kLeftAndRight};
PropString sSide(1,arSSide,T("|Dimension side|"));
int nSide = arNSide[arSSide.find(sSide,0)];

//Used to set the dimension line to specific side of the element.
String arSAlignment[] = {T("|Vertical left|"),T("|Vertical right|"), T("|Horizontal bottom|"), T("|Horizontal top|")};
PropString sAlignment(2,arSAlignment,T("|Alignment|"));
int nAlignment = arSAlignment.find(sAlignment,0);

//Offset from elements
PropDouble dOffsetDimLine(0, U(200), T("|Offset|"));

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
PropString sDisplayMode(3,arSDisplayMode,T("|Dimension style|"));
int arNDisplayModeMiddle[] = {_kDimPerp, _kDimPar,_kDimNone,_kDimNone,_kDimPerp,_kDimPar,_kDimPar,_kDimPerp};
int arNDisplayModeEnd[] = {_kDimNone,_kDimNone,_kDimPerp, _kDimPar,_kDimPerp,_kDimPar,_kDimPerp,_kDimPar};
int nDisplayModeMiddle = arNDisplayModeMiddle[arSDisplayMode.find(sDisplayMode,0)];
int nDisplayModeEnd = arNDisplayModeEnd[arSDisplayMode.find(sDisplayMode,0)];

//Used to set the side of the text.
String sArDeltaOnTop[]={T("|Above|"),T("|Below|")};
int nArDeltaOnTop[]={TRUE,FALSE};
PropString sDeltaOnTop(4,sArDeltaOnTop,T("|Side of delta dimensioning|"),0);
int nDeltaOnTop = nArDeltaOnTop[sArDeltaOnTop.find(sDeltaOnTop,0)];

PropString sValidBC(5,"KP1;KP2;BK1;K1",T("|Valid beam codes|"));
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

if( _bOnInsert ){
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	_Viewport.append(getViewport(T("|Select a viewport|")));
	
	showDialog();
	return;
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
double dOffset =  dOffsetDimLine / dVpScale;

//Element set current in this viewport
Element elInVp = vp.element();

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

Beam arBmToDim[0];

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
	}
}

//Extremes
Point3d arPtAllX[] = lnX.orderPoints(arPtAllMS);
Point3d arPtAllY[] = lnY.orderPoints(arPtAllMS);
Point3d ptBottomLeftPS = arPtAllX[0] - vy * vy.dotProduct(arPtAllY[0] - arPtAllX[0]);
Point3d ptTopRightPS = arPtAllX[arPtAllX.length()  -1] - vy * vy.dotProduct(arPtAllY[arPtAllY.length()  -1] - arPtAllX[arPtAllX.length()  -1]);

arPtAllX[arPtAllX.length()  -1].vis(1);

//Define dimension line
								//Alignment
Point3d ptDimPS;
Vector3d vxDimPS;
Vector3d vyDimPS;
if( nAlignment == 0 ){			//vertical left
	ptDimPS = ptBottomLeftPS - vx * dOffset;
	vxDimPS = vy;
	vyDimPS = -vx;
}
else if( nAlignment == 1 ){	//vertical right
	ptDimPS = ptTopRightPS + vx * dOffset;
	vxDimPS = vy;
	vyDimPS = -vx;
}
else if( nAlignment == 2 ){	//horizontal bottom
	ptDimPS = ptBottomLeftPS - vy * dOffset;
	vxDimPS = vx;
	vyDimPS = vy;
}
else{							//horiontal top
	ptDimPS = ptTopRightPS + vy * dOffset;
	vxDimPS = vx;
	vyDimPS = vy;
}
Point3d ptDimMS = ptDimPS;		ptDimMS.transformBy(ps2ms);
Vector3d vxDimMS = vxDimPS;	vxDimMS.transformBy(ps2ms);
Vector3d vyDimMS = vyDimPS;	vyDimMS.transformBy(ps2ms);

Line lnDim(ptDimMS, vxDimMS);
DimLine dimLine(ptDimMS, vxDimMS, vyDimMS);
Point3d arPtDim[] = dimLine.collectDimPoints(arBmToDim, nSide);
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
