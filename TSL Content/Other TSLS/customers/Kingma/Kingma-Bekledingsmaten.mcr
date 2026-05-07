#Version 7
#BeginDescription





















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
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
* Revised: Anno Sportel 050425
* Change:  First revision
*
* Revised: Anno Sportel 050526
* Change: Round numbers
*
* Revised: Anno Sportel 050720
* Change: Add property to align text (horizontal, vertical)
*
* Revised: Anno Sportel 051017
* Change: Remove property to align text (horizontal, vertical)
*             Check material to determine the direction of the text.
*/


Unit(1,"mm"); // script uses mm

int arNZone[0];
int arBZone[] = {TRUE, FALSE};
String arSZone[] = {T("Yes"), T("No")};
PropString sZn01(0, arSZone, T("Zone 1"));
PropString sZn02(1, arSZone, T("Zone 2"));
PropString sZn03(2, arSZone, T("Zone 3"));
PropString sZn04(3, arSZone, T("Zone 4"));
PropString sZn05(4, arSZone, T("Zone 5"));
PropString sZn06(5, arSZone, T("Zone 6"));
PropString sZn07(6, arSZone, T("Zone 7"));
PropString sZn08(7, arSZone, T("Zone 8"));
PropString sZn09(8, arSZone, T("Zone 9"));
PropString sZn10(9, arSZone, T("Zone 10"));
int bZn01 = arBZone[arSZone.find(sZn01,0)];
int bZn02 = arBZone[arSZone.find(sZn02,0)];
int bZn03 = arBZone[arSZone.find(sZn03,0)];
int bZn04 = arBZone[arSZone.find(sZn04,0)];
int bZn05 = arBZone[arSZone.find(sZn05,0)];
int bZn06 = arBZone[arSZone.find(sZn06,0)];
int bZn07 = arBZone[arSZone.find(sZn07,0)];
int bZn08 = arBZone[arSZone.find(sZn08,0)];
int bZn09 = arBZone[arSZone.find(sZn09,0)];
int bZn10 = arBZone[arSZone.find(sZn10,0)];
if(bZn01)arNZone.append(1);
if(bZn02)arNZone.append(2);
if(bZn03)arNZone.append(3);
if(bZn04)arNZone.append(4);
if(bZn05)arNZone.append(5);
if(bZn06)arNZone.append(-1);
if(bZn07)arNZone.append(-2);
if(bZn08)arNZone.append(-3);
if(bZn09)arNZone.append(-4);
if(bZn10)arNZone.append(-5);

//Used to set the dimensioning layout.
PropString sDimLayout(10,_DimStyles,T("Dimension layout"));

//String arSAlignText[] = {T("Horizontal"), T("Vertical")};
//double arDAlignText[] = {0, 90};
//PropString sAlignText(11, arSAlignText,T("Text alignment"));
//double dAlignText = arDAlignText[ arSAlignText.find(sAlignText,0) ];


if (_bOnInsert) {
  Viewport vp = getViewport(T("Select a viewport.")); // select viewport
  _Viewport.append(vp);

  showDialogOnce();
  return;
}

// do something for the last appended viewport only
if (_Viewport.length()==0) return; // _Viewport array has some elements
Viewport vp = _Viewport[_Viewport.length()-1]; // take last element of array
_Viewport[0] = vp; // make sure the connection to the first one is lost

// check if the viewport has hsb data
if (!vp.element().bIsValid()) return;

CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps
Element el = vp.element();

Display dp(-1);
dp.dimStyle(sDimLayout); // dimstyle was adjusted for display in paper space, sets textHeight

Vector3d vx = el.vecX();
Vector3d vy = el.vecY();
Vector3d vz = el.vecZ();


String arSRabatV[] = {
	"BEKLEDING VERTICAAL",
	"BEKL. V"
};

Sheet arSh[] = el.sheet();
for(int i=0;i<arSh.length();i++){
	Sheet sh = arSh[i];
	String sMaterial = sh.material();
	sMaterial.makeUpper();
	if(arNZone.find(sh.myZoneIndex()) != -1){
		double dShL = sh.solidLength();
		double dShW = sh.solidWidth();
		String sShL;
		sShL.formatUnit(dShL,2,0);
		String sShW;
		sShW.formatUnit(dShW,2,0);
		String sTxt = sShL + "x" + sShW;
		Point3d ptTxt = sh.ptCen();
		ptTxt.transformBy(ms2ps);
		
		Vector3d vxTxt = vx;
		Vector3d vyTxt = vy;
		if( arSRabatV.find(sMaterial) != -1 ){
			vxTxt = vy;
			vyTxt = -vx;
		}
		vxTxt.transformBy(ms2ps);
		vyTxt.transformBy(ms2ps);
		
		dp.draw(sTxt, ptTxt, vxTxt, vyTxt, 0, 0);
	}
}

if(_bOnDebug){
	GenBeam arGBm[] = el.genBeam();
	Display dpDebug(-1);
	for(int i=0;i<arGBm.length();i++){
		GenBeam gBm = arGBm[i];
		if(gBm.myZoneIndex() != 0)continue;
		dpDebug.color(gBm.color());
		Body bd(gBm.realBody());
		bd.transformBy(ms2ps);
		dpDebug.draw( bd );
	}
}







#End
#BeginThumbnail






#End
