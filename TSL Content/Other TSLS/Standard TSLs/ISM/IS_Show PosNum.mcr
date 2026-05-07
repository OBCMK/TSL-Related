#Version 8
#BeginDescription
Created by: Alberto Jena (aj@hsb-cad.com)
date: 11.11.2008
version 1.1


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------------
*  Copyright (C) 2008 by
*  hsbSOFT IRELAND
*
*  The program may be used and/or copied only with the written
*  permission from hsbSOFT, or in accordance with
*  the terms and conditions stipulated in the agreement/contract
*  under which the program has been supplied.
*
*  All rights reserved.
*
* REVISION HISTORY
* -------------------------
*
* Created by: Alberto Jena (aj@hsb-cad.com)
* date: 17.10.2008
* version 1.0: First version
*
* date: 11.11.2008
* version 1.1: Avoid overlap when 2 posNum are on the same place
*/

Unit (1, "mm");

int arZone[]={-5,-4,-3,-2,-1,0,1,2,3,4,5};
PropInt nZone(0,arZone,T("Zone index"),5); // index 5 is default

//General Properties
PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
PropDouble dTextHeight (0,0,T("Offset Text"));

PropInt nColor (1,5,T("Set Color"));
PropInt nColor2 (2, 9,T("Set Color Box"));

if( _bOnInsert ){
	if (insertCycleCount()>1) { eraseInstance(); return; }
	if (_kExecuteKey=="")
		showDialogOnce();

	_Viewport.append(getViewport(T("Select a viewport")));
	
	return;
}

if( _Viewport.length()==0 ){eraseInstance(); return;}

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

Viewport vp = _Viewport[0];

if (!vp.element().bIsValid()) return;

CoordSys ms2ps = vp.coordSys();

Element el = vp.element();


CoordSys csEl = el.coordSys();
Vector3d vx = csEl.vecX();
Vector3d vy = csEl.vecY();
Vector3d vz = csEl.vecZ();
Point3d ptEl = csEl.ptOrg();

Vector3d vXTxt = vx; vXTxt.transformBy(ms2ps);
Vector3d vYTxt = vy; vYTxt.transformBy(ms2ps);

Point3d ptLocation[0];
int nPos[0];

if (nZone==0)
{
	Beam bmAll[]=el.beam();
	for (int i=0; i<bmAll.length(); i++)
	{
		ptLocation.append(bmAll[i].ptCen());
		nPos.append(bmAll[i].posnum());
	}
}
else
{
	Sheet shAll[]=el.sheet(nZone);
	for (int i=0; i<shAll.length(); i++)
	{
		ptLocation.append(shAll[i].ptCenSolid());
		nPos.append(shAll[i].posnum());
	}
}
	
Display dp(nColor);
dp.dimStyle(sDimStyle);

Display dpBox(nColor2);
Vector3d vOffset=vz;
if (nZone<0)
	vOffset=-vOffset;

PlaneProfile ppAllPosNum;
Vector3d vMove=_XW;
vMove.transformBy(ms2ps);
vMove.normalize();

for (int i=0; i<ptLocation.length(); i++)
{
	String sPos=nPos[i];
	Point3d ptPosNum=ptLocation[i];
	ptPosNum=ptPosNum+vOffset*(dTextHeight);
	ptPosNum.transformBy(ms2ps);
	double dTxtLengthStyle = dp.textLengthForStyle(sPos, sDimStyle);
	double dTxtHeightStyle =  dp.textHeightForStyle(sPos, sDimStyle);

	dp.textHeight(0.9 * dTxtHeightStyle);


	// createposnum mask
	PLine plPosNum(_ZW);
	plPosNum.addVertex(ptPosNum- 0.6 *(_XW * dTxtLengthStyle +  _YW * dTxtHeightStyle)); 	
	plPosNum.addVertex(ptPosNum- 0.6 *(_XW * dTxtLengthStyle -  _YW * dTxtHeightStyle));
	plPosNum.addVertex(ptPosNum+ 0.6 *(_XW * dTxtLengthStyle +  _YW * dTxtHeightStyle));
	plPosNum.addVertex(ptPosNum+ 0.6 *(_XW * dTxtLengthStyle -  _YW * dTxtHeightStyle));	
	plPosNum.close();	
	PlaneProfile ppPosNum(plPosNum);
	ppPosNum.shrink(-.1 * dTxtHeightStyle);
	
	
	// ensure posnums do not intersect
	int m,d;
	d = 1;
	PlaneProfile pp0 = PlaneProfile(plPosNum);
	
	pp0.intersectWith(ppAllPosNum);

	while (m < 20 && pp0.area() > 0){	
		ptPosNum.transformBy(vMove * d * dTxtHeightStyle * 1);
		plPosNum.transformBy(vMove * d * dTxtHeightStyle * 1);
		m++;
		if (d<0)
			d = m+1;
		else
			d = -m-1;
		
		pp0 = PlaneProfile(plPosNum);
		pp0.shrink(-.01 * dTxtHeightStyle);	
		pp0.intersectWith(ppAllPosNum);
	}
	ppAllPosNum.joinRing(plPosNum,_kAdd);
	ppPosNum.shrink(-.1 * dTxtHeightStyle);

	dp.draw(sPos, ptPosNum - vMove * 0.05 * dTxtHeightStyle, _XW, _YW, 0,0);
	
	//dp.draw (sPos, , _XW, _YW, 0, 0);
	dpBox.draw(plPosNum);//, nDrawFilled
}





#End
#BeginThumbnail




#End
