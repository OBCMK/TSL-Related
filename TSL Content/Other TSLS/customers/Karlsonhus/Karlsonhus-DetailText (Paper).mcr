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
* Revised: Anno Sportel 051102
* Change: First revision
*
* Revised: Anno Sportel 060519
* Change: Added a property, correct error on placement of elemtexts in openings.
*
*/

PropString sDimStyleDet(0, _DimStyles, T("DimStyle details"));
PropString sDimStyleWin(1, _DimStyles, T("DimStyle openings"));

PropInt nColorDet(0, -1, T("Textcolor details"));
PropInt nColorWin(1, 5, T("Textcolor opening details"));

String arSYesNo[] = {T("Yes"), T("No")};
int arNTrueFalse[] = {TRUE, FALSE};
PropString sHideWindowDimensions(2, arSYesNo, T("Hide opening dimensions"),1);
int bHideWindowDimensions = arNTrueFalse[ arSYesNo.find(sHideWindowDimensions,1) ];
PropString sHideWindowDetails(3, arSYesNo, T("Hide opening details"),1);
int bHideWindowDetails = arNTrueFalse[ arSYesNo.find(sHideWindowDetails,1) ];
PropString sHideDetails(4, arSYesNo, T("Hide details"),1);
int bHideDetails = arNTrueFalse[ arSYesNo.find(sHideDetails,1) ];

if( _bOnInsert ){
	_Viewport.append(getViewport(T("Selecteer een viewport")));
	return;
}

if( _Viewport.length()==0 ){eraseInstance();return;}

Viewport vp = _Viewport[0];

CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert();

Display dpDet(nColorDet);
dpDet.dimStyle(sDimStyleDet);
Display dpWin(nColorWin);
dpWin.dimStyle(sDimStyleWin);

Element el = vp.element();
Opening arOp[] = el.opening();

if( _bOnDebug ){
	GenBeam arGBm[] = el.genBeam();
	Display dpDB(-1);
	for( int i=0;i<arGBm.length();i++ ){
		GenBeam gBm = arGBm[i];
		dpDB.color(gBm.color());
		Body bd = gBm.realBody();
		bd.transformBy(ms2ps);
		dpDB.draw(bd);
	}
}

if( !el.bIsValid() )return;

ElemText arElTxt[] = el.elemTexts();

String arSValidCode[] = {
	"WINDOW",
	"DETAIL"
};
String arSWindowDetails[] = {
	"WINDOWTOP",
	"WINDOWBOTTOM",
	"WINDOWLEFT",
	"WINDOWRIGTH"
};
String arSRecalcPtOrg[] = {
	"DESCRIPTION",
	"TOP",
	"HEADER",
	"BOTTOM"
};

for( int i=0;i<arElTxt.length();i++ ){
	ElemText elTxt = arElTxt[i];

	if( arSValidCode.find(elTxt.code()) == -1 ) continue;
	Display dp = dpDet;
	if( elTxt.code() == "WINDOW" ){
		dp = dpWin;
		if( bHideWindowDimensions )continue;
	}
	else if( elTxt.code() == "DETAIL" && arSWindowDetails.find(elTxt.subCode()) != -1 ){
		dp = dpWin;
		if( bHideWindowDetails )continue;
	}
	else{
		if( bHideDetails )continue;
	}

	if( arSRecalcPtOrg.find(elTxt.subCode()) != -1 ){
		for( int j=0;j<arOp.length();j++ ){
			Opening op = arOp[j];
			PLine plOp = op.plShape();
			PlaneProfile ppOp(plOp);
			ppOp.shrink(-U(10));
			Point3d ptCenOp = Body(plOp,el.vecZ()).ptCen();
			if( ppOp.pointInProfile(elTxt.ptOrg()) == _kPointInProfile ){
				elTxt.setPtOrg( elTxt.ptOrg() + el.vecX() * el.vecX().dotProduct(ptCenOp - elTxt.ptOrg()) );
			}
		}
	}
	
	Point3d ptTxtPS = elTxt.ptOrg();
	ptTxtPS.transformBy(ms2ps);
	
	String sTxt = elTxt.text();
	if( sTxt.find("(", -1) != -1 ){
		double dTxtH = dpWin.textHeightForStyle(sTxt, sDimStyleWin);
		dTxtH = dTxtH/vp.dScale();
		
		for( int j=0;j<arOp.length();j++ ){
			Opening op = arOp[j];
			PLine plOp = op.plShape();
			PlaneProfile ppOp(plOp);
			ppOp.shrink(-U(10));
			Body bdOp(plOp,el.vecZ());
			Point3d ptCenOp = bdOp.ptCen();
			if( ppOp.pointInProfile(elTxt.ptOrg()) == _kPointInProfile ){
				elTxt.setPtOrg( elTxt.ptOrg() + el.vecX() * el.vecX().dotProduct(ptCenOp - elTxt.ptOrg()) + el.vecY() * el.vecY().dotProduct((ptCenOp + el.vecY() * ( .5 * bdOp.lengthInDirection(el.vecY()) - 3*dTxtH)) - elTxt.ptOrg()));
			}
		}
		ptTxtPS = elTxt.ptOrg();
		ptTxtPS.transformBy(ms2ps);

		
		sTxt.trimRight();
		sTxt.trimRight(")");
		sTxt.trimRight();
		String sTxtDescription = sTxt.token(0,"(");
		sTxtDescription.trimLeft();
		dp.draw(sTxtDescription, ptTxtPS, _XW, _YW, 0, 1.1);
		String sTxtDimension = sTxt.token(1,"(");
		sTxtDimension.trimLeft();
		dp.draw(sTxtDimension, ptTxtPS, _XW, _YW, 0, -1.1);
	}
	else{
		dp.draw(sTxt, ptTxtPS, _XW, _YW, 0, 0);
	}
}
Display dpTxt(3);
if( bHideWindowDetails  && bHideDetails )dpTxt.draw(scriptName(), _Pt0, _XW, _YW, 0,0);



#End
#BeginThumbnail




#End
