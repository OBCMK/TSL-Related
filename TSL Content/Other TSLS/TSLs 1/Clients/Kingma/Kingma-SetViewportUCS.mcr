#Version 7
#BeginDescription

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
*  ---------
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
* REVISION HISTORY
* ----------------
*
* Modified by: Anno Sportel (as@hsb-cad.com)
* date: 03.12.2007
* version 1.0: Initial version
*
*/


Unit(1,"mm"); // script uses mm

PropString sDimStyle(0, _DimStyles, T("Dimension style"));

String arSVectorVp[] = {"Element X","Element Y","Element Z"};
String arSYesNo[] = {T("Yes"), T("No")};
int arNYesNo[] = {_kYes, _kNo};

PropString sVpX(1, arSVectorVp, T("Horizontal axis"));
PropString sReverseX(2, arSYesNo, T("Reverse horizontal axis"),1);
int nReverseX = arNYesNo[arSYesNo.find(sReverseX,1)];

PropString sVpY(3, arSVectorVp, T("Vertical axis"));
PropString sReverseY(4, arSYesNo, T("Reverse vertical axis"));
int nReverseY = arNYesNo[arSYesNo.find(sReverseY,1)];

Vector3d vElXPs = _XW;
Vector3d vElYPs = _YW;
Vector3d vElZPs = _ZW;

int nIndexVHor = arSVectorVp.find(sVpX);
int nIndexVVer = arSVectorVp.find(sVpY);

if( nIndexVHor == 0 ){
	vElXPs = _XW;
	if( nReverseX ){
		vElXPs = -_XW;
	}
	
	if( nIndexVVer == 1 ){
		vElYPs = _YW;
		if( nReverseY ){
			vElYPs = -_YW;
		}
		vElZPs = vElXPs.crossProduct(vElYPs);
	}
	else{
		vElZPs = _YW;
		if( nReverseY ){
			vElZPs = -_YW;
		}
		vElYPs = vElZPs.crossProduct(vElXPs);
	}
}
else if( nIndexVHor == 1 ){
	vElYPs = _XW;
	if( nReverseX ){
		vElYPs = -_XW;
	}
	if( nIndexVVer == 0 ){
		vElXPs = _YW;
		if( nReverseY ){
			vElXPs = -_YW;
		}
		vElZPs = vElXPs.crossProduct(vElYPs);
	}
	else{
		vElZPs = _YW;
		if( nReverseY ){
			vElZPs = -_YW;
		}
		vElXPs = vElYPs.crossProduct(vElZPs);
	}
}
else{
	vElZPs = _XW;
	if( nReverseX ){
		vElZPs = -_XW;
	}
	if( nIndexVVer == 0 ){
		vElXPs = _YW;
		if( nReverseY ){
			vElXPs = -_YW;
		}
		vElYPs = vElZPs.crossProduct(vElXPs);
	}
	else{
		vElYPs = _YW;
		if( nReverseY ){
			vElYPs = -_YW;
		}
		vElZPs = vElXPs.crossProduct(vElYPs);
	}
}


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

Display dp(-1);
dp.dimStyle(sDimStyle);
String sHorizontal = sVpX;
if( nReverseX ){
	sHorizontal += " (reversed)";
}
String sVertical = sVpY;
if( nReverseY ){
	sVertical += " (reversed)";
}
dp.draw(sHorizontal, vp.ptCenPS() - _XW * .5 * (vp.widthPS() - dp.textHeightForStyle(sHorizontal, sDimStyle)) - _YW * .5 * vp.heightPS(), _XW, _YW, 1, 5);
dp.draw(sVertical, vp.ptCenPS() - _XW * .5 * (vp.widthPS() - dp.textHeightForStyle(sHorizontal, sDimStyle)) - _YW * .5 * vp.heightPS(), _XW, _YW, 1, 2);

if( _bOnViewportsSetInLayout ){


	// check if the viewport has hsb data
	if (!vp.element().bIsValid()) return;

	Element elVp = vp.element();
	Group grpElement = elVp.elementGroup();
	Group grpFloor(grpElement.namePart(0)+"\\"+grpElement.namePart(1));
	Entity arEnt[] = grpFloor.collectEntities(FALSE, ElementWallSF(), _kModelSpace);
	Element arEl[0];

	// get the coordinate system of the element, and calculate a new ModelSpaceToPaperSpace transformation  	
	Point3d ptOrgMainElement = elVp.ptOrg();
	Vector3d vxMain;
	Vector3d vyMain;
	Vector3d vzMain;
	Point3d arPtStart[0];
	Point3d arPtEnd[0];
	for( int i=0;i<arEnt.length();i++ ){
		Element el = (Element)arEnt[i];
		if( el.bIsValid() ){
			arEl.append(el);
			Point3d ptElStart = el.segmentMinMax().ptStart();
			Point3d ptElEnd = el.segmentMinMax().ptEnd();
			arPtStart.append(ptElStart);
			arPtEnd.append(ptElEnd);
			vzMain += el.vecZ();
		}
	}
	vzMain.normalize();
	vyMain = _ZW;
	vxMain = vyMain.crossProduct(vzMain);
	Line lnXMain(_PtW, vxMain);
	arPtStart = lnXMain.orderPoints(arPtStart);
	arPtEnd = lnXMain.orderPoints(arPtEnd);
	if( arPtStart.length() == 0 || arPtEnd.length() == 0 ){
		reportWarning("\nGeen start en eindpunt voor gecombineerde element gevonden");
		return;
	}
	
	Point3d ptStartMainElement  = arPtStart[0];
	Point3d ptEndMainElement  = arPtEnd[arPtEnd.length() - 1];
	ptOrgMainElement = (ptStartMainElement  + ptEndMainElement)/2;
	
	Point3d ptCen = vp.ptCenPS();  	
	CoordSys csMs2Ps;  	
	double dScale = 0.04; // 1/25  	
	csMs2Ps.setToAlignCoordSys(ptOrgMainElement,vxMain,vyMain,vzMain,ptCen,vElXPs*dScale,vElYPs*dScale,vElZPs*dScale);
	vp.setCoordSys(csMs2Ps); // finally set the transformation to the viewport	
}				
#End
#BeginThumbnail

#End
