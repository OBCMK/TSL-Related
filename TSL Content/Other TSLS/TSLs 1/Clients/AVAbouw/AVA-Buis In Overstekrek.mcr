#Version 8
#BeginDescription
This tsl add a bus in an element, bases on a side of a beam

Last modified by: Anno Sportel (as@hsb-cad.com)
Date: 04.02.2008
Version: 1.2

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
/*
*  Copyright (C) 2007 by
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
* created by: Gerrit-Jan Brandriet (gjb@hsb-cad.com)
* date: 24.12.2007
* version 1.0: Initial version
* modified by: Anno Sportel (as@hsb-cad.com) 
* date: 01.02.2008
* version 1.1: Assign tsl tool tooling layer
* date: 04.02.2008
* version 1.2: Grippoints for tubes; used for dimensioning
*
*/

//script uses millimeters
Unit(1,"mm");

PropString pDimStyle(0,_DimStyles,"Dimension style");
PropDouble dAfstand1(0,U(250),"Bus 1");
PropDouble dAfstand2(1,U(1750),"Bus 2");
PropDouble dAfstand3(2,U(0), "Bus3");

String arSSide[] = {T("Links"), T("Rechts")};
int arNSide[] = {-1, 1};
PropString sSide(1, arSSide, T("Kant van balk"));
int nSide = arNSide[arSSide.find(sSide,0)];

double dBusH = U(100);
double dBusW = U(50);
Hatch hatchNet("NET",U(10));
//hatchNet.setAngle(45); // 45 degrees

//Insert done in script.
if(_bOnInsert){
 	 //Select an element
 	 _Element.append(getElement(T("Selecteer een element")));

	_Beam.append(getBeam(T("Selecteer een balk")));
//	//Select center point
// 	 _Pt0 = getPoint(T("Selecteer het middelpunt"));

	showDialogOnce("|_Default|"); 

   	//Return to drawing. _bOnInsert is set to FALSE
  	 return;
}

if (_Element.length() == 0 || _Beam.length() == 0 ) { eraseInstance(); return; }

//Element.
Element el = _Element[0];
CoordSys csEl = el.coordSys();

Vector3d vx = csEl.vecX();
Vector3d vy = csEl.vecY();
Vector3d vz = csEl.vecZ();

assignToElementGroup(el, TRUE, 0, 'T');

Beam bm = _Beam[0];
double dTxtMove = -nSide * (bm.dD(vx)+(dBusW * 0.5));

_Pt0 = bm.ptCen() + vx * nSide * .5 * (bm.dD(vx) + dBusW);

Beam arBm[] = el.beam();
Point3d arPtBm[0];
for( int i=0;i<arBm.length();i++ ){
	arPtBm.append(arBm[i].realBody().allVertices());
}
Line lnY(el.ptOrg() + vx * vx.dotProduct(_Pt0 - el.ptOrg()), vy);
arPtBm = lnY.orderPoints(arPtBm);
if( arPtBm.length() == 0 ){
	reportWarning(T("\nNo points found!"));
	return;
}
Point3d ptTop = arPtBm[arPtBm.length() - 1];
_Pt0 += vy * vy.dotProduct(ptTop - _Pt0);

_PtG.setLength(0);
if( dAfstand1>0 )_PtG.append(_Pt0 - vy * dAfstand1);
if( dAfstand2>0 )_PtG.append(_Pt0 - vy * dAfstand2);
if( dAfstand3>0 )_PtG.append(_Pt0 - vy * dAfstand3);

//All genBeams
GenBeam arAllGBm[] = el.genBeam();
GenBeam arGBm[0];
for( int i=0;i<arAllGBm.length();i++ ){
	GenBeam gBm = arAllGBm[i];
	Beam bm = (Beam)gBm;
	
	if( gBm.myZoneIndex() == 5 ){
		arGBm.append(gBm);
	}
	
	if( bm.bIsValid() && bm.beamCode() == "E" && bm.vecX().isPerpendicularTo(vy) ){
		arGBm.append(gBm);
	}
}
		
//Sorteer genBeams
GenBeam gBmSort;
for(int s1=1;s1<arGBm.length();s1++){
	int s11 = s1;
	for(int s2=s1-1;s2>=0;s2--){
		int bSort = vy.dotProduct(arGBm[s11].ptCen() - el.ptOrg()) > vy.dotProduct(arGBm[s2].ptCen() - el.ptOrg());
			
		if( bSort ){
			gBmSort = arGBm[s2];		arGBm[s2] = arGBm[s11];			arGBm[s11] = gBmSort;			
			s11=s2;
		}
	}
}


Display dp(-1);
dp.dimStyle(pDimStyle); // specify active dimstyle

int indexlastGBm = 0;
int bIsAdjusted = FALSE;
for( int i=0;i<_PtG.length();i++ ){
	Point3d pt = _PtG[i];
	
	
	//controleer dit punt met de posities van de panlatten
	for( int t=indexlastGBm;t<arGBm.length();t++ ){
		GenBeam gBm = arGBm[t];
		
		Point3d ptGBmTop = gBm.ptCen() + vy * .5 * (gBm.realBody().lengthInDirection(vy) + dBusH);
		Point3d ptGBmBottom = gBm.ptCen() - vy * .5 * (gBm.realBody().lengthInDirection(vy) + dBusH);
		
		//ptGBmTop.vis(2);
		//ptGBmBottom.vis(6);
		
		if( (vy.dotProduct(pt - ptGBmTop) * vy.dotProduct(pt - ptGBmBottom)) < 0 ){
			//Adjust point
			pt = ptGBmTop;
			
			bIsAdjusted = TRUE;
			continue;
		}
		
		if( bIsAdjusted ){
			indexlastGBm = t - 1;
			bIsAdjusted = FALSE;
			break;
		}
	}
	
		
      


	//pt.vis(i);
	//draw Bus.
	pt = lnY.closestPointTo(pt);
	Point3d ptText = pt  + vx * dTxtMove;ptText.vis(2);

	String Text = "Bus";
	

	Point3d pt1 = pt - vx * 0.5*dBusW  - vy * 0.5*dBusH;
	Point3d pt2 = pt + vx * 0.5*dBusW  - vy * 0.5*dBusH;
	Point3d pt3 = pt + vx * 0.5*dBusW  + vy * 0.5*dBusH;
	Point3d pt4 = pt - vx * 0.5*dBusW  + vy * 0.5*dBusH;
		
	PLine pline( pt1,  pt2,  pt3,  pt4); // define PLine
	pline.close();
	dp.draw(pline);
		
	PlaneProfile busProf(pline); // define profile
	dp.draw(busProf,hatchNet);
	
      dp.draw(Text, ptText, vx, vy, -1.2*nSide,1); 


	

}
	






#End
#BeginThumbnail



#End
