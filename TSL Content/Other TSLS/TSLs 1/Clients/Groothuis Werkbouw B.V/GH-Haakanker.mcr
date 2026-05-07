#Version 7
#BeginDescription


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------
*  Copyright (C) 2006 by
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
* Revised: Anno Sportel 060920
* Change:  First revision
*
*/

if( _Element.length() == 0 || _Beam.length() == 0 ){eraseInstance(); return;}

Element arEl[0];
arEl.append(_Element);
Beam bm = _Beam[0];

GenBeam arGBm[0];
arGBm.append(bm);

for( int i=0;i<arEl.length();i++ ){
	arGBm.append(arEl[i].genBeam());
}

Vector3d vDirection;
if( _Map.hasVector3d("vDirection") ){
	vDirection = _Map.getVector3d("vDirection");
}
else{
	reportWarning(T("Geen richting voor de trekstang gevonden!"));
	eraseInstance();
	return;
} 

double dRadiusMP = U(7.5);
double dRadiusDrill = U(9);
double dLengthMP01 = U(300.5);
double dLengthMP02 = U(50.5);

Point3d pt01 = _Pt0;
Point3d pt02 = pt01 + vDirection * (dLengthMP01 - dRadiusMP);
Point3d pt03 = pt02 + _ZW * dLengthMP02;

PLine plMP01;
plMP01.createCircle(pt01, vDirection, dRadiusMP);
MetalPart mp01(plMP01, vDirection * dLengthMP01,1);
PLine plMP02;
plMP02.createCircle(pt02, _ZW, dRadiusMP);
MetalPart mp02(plMP02, _ZW * dLengthMP02,1);

Drill drill01(pt01, pt02, dRadiusDrill);
Drill drill02(pt03, pt02, dRadiusDrill);

int nNrOfDrills01 = drill01.addMeToGenBeamsIntersect(arGBm);
int nNrOfDrills02 = drill02.addMeToGenBeamsIntersect(arGBm);


#End
#BeginThumbnail


#End
