#Version 7
#BeginDescription





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 2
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
*
* REVISION HISTORY
* ----------------
v:1.0: initial version (11/May/2007) 
Author: Santiago Ramírez (sr@hsb-cad.com)

*Modified by: Santiago Ramírez (sr@hsb-cad.com)
date:(22/May/2007) 
version 1.1
*
* Author: Anno Sportel 31.05.2007 (v1.2)
* Change: Add dimstyle and automatic scaling of dimstyle
*
*/

	
Unit(1,"mm"); // script uses mm

PropString sDimStyle(0, _DimStyles, T("Dimension style"));

PropDouble dOffsetX(0, U(300), T("Offset X dim Line"));
PropDouble dOffsetY(1,U(300), T("Offset Y dim Line"));
PropInt nColorIndex(0,3,"Header color");


if (_bOnInsert) {
  
   //_Pt0 = getPoint("Select upper left point of rectangle"); // select point
  Viewport vp = getViewport("Select the viewport from which the element is taken"); // select viewport
  _Viewport.append(vp);
showDialog();
  return;
}

// set the diameter of the 3 circles, shown during dragging
setMarbleDiameter(U(4));

Display dp(nColorIndex); // use color of entity for frame
//double dCH = dp.textHeightForStyle("O",strDimStyle); // character height
//double dCW =  dp.textLengthForStyle("OK",strDimStyle)/2; // character width

if (_bOnDebug) {
// draw the scriptname at insert point
dp.draw(scriptName() ,_Pt0,_XW,_YW,1,1);
}

// do something for the last appended viewport only
if (_Viewport.length()==0)return; // _Viewport array has some elements
Viewport vp = _Viewport[_Viewport.length()-1]; // take last element of array
_Viewport[0] = vp; // make sure the connection to the first one is lost

// check if the viewport has hsb data
if (!vp.element().bIsValid()) return;

/////////////////////////

CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps

dp.dimStyle(sDimStyle, ps2ms.scale()); // dimstyle was adjusted for display in paper space, sets textHeight

Element el = vp.element();
//int nZoneIndex = vp.activeZoneIndex();

// beams of the lement
Beam bmTotal[]=el.beam();
//element ptOrg
Point3d ptOg;//=el.ptOrg();
_Pt0=el.ptOrg();

//-------------------------------------------------------------------------------------------------------


// pt org   of the element and   pt end   of the element
Point3d ptOrd;
Point3d ptEndOrd;
Vector3d vecOrd;
Vector3d vecXdir;
	
//PLine plEnv=elMW[i].plEnvelope();
PlaneProfile ppEl= el.profNetto(0);
PLine plRings[]=ppEl.allRings();
if(plRings.length()==0)
{
	return;
}
PLine plEnv=plRings[0];	
//plEnv.transformBy(ms2ps);
//plEnv.vis(4);	
		
Point3d ptEnv[]= plEnv.vertexPoints(1);
Line Ln(el.ptOrg(),el.vecX());
Point3d ptOrgi[]=Ln.projectPoints(ptEnv);
Point3d ptOrgDef[]=Ln.orderPoints(ptOrgi);
	
//------------------------------------------------------------------------------------------------------------------

Element elVp = vp.element();

// top beam left
Beam bmAngTPLeft[0];
//top beam rigth
Beam bmAngTPRight[0];




for(int i=0;i<bmTotal.length();i++)
{
	if(bmTotal[i].type()==_kSFAngledTPLeft)
	{
		bmAngTPLeft.append(bmTotal[i]);
		ptOrd=ptOrgDef[ptOrgDef.length()-1];
		ptEndOrd=   ptOrgDef[0]; 
		
	}
	
	if(bmTotal[i].type()==_kSFAngledTPRight)
	{
		bmAngTPRight.append(bmTotal[i]);
		ptOrd=ptOrgDef[0];
		ptEndOrd=   ptOrgDef[ptOrgDef.length()-1];
		
	}
}
ptOg=ptOrd;

//vector direction  	
vecOrd=(ptEndOrd-ptOrd);
vecOrd.normalize();



//---------checking if there are  angled beams 
if(bmAngTPLeft.length() == 0&&  bmAngTPRight.length()==0)
{
	reportMessage("\n"+T("No angled Beams found"));
	return
}
//---checking if one top angled beam exist
Beam bmTop[0];// top angled beam

int nCheck=0;
if(bmAngTPLeft.length()==1&& bmAngTPRight.length()==0)
{
	nCheck=1;
	bmTop=bmAngTPLeft;
}

if(bmAngTPRight.length()==1&& bmAngTPLeft.length()==0)
{
	nCheck=1;
	bmTop=bmAngTPRight;
}
//------

if(nCheck==1)
{
	Point3d ptXdef[0];
	Point3d ptYdef[0];
	Point3d ptDiag[0];
	//----line in el X direction
	Line lnX(ptOg, el.vecX());
	
	//----line in el Y direction
	Line lnY(ptOg,el.vecY());
	
	Vector3d BmTopY=bmTop[0].vecY();
	if(BmTopY.dotProduct(el.vecY())<0)
	{
		BmTopY=-BmTopY;
	}
	//height top beam
	double dBmH=bmTop[0].dD(bmTop[0].vecY());
	//top point of the top beam
	Point3d ptTopBmCen=bmTop[0].ptCen()+BmTopY*dBmH*.5;// top plate pt cen
	
	//plane in the topo point of the top beam	
	Plane pnTopPlte(ptTopBmCen,bmTop[0].vecY());//plane    top plate
	
	Vector3d vecDirect=el.vecY()+vecOrd;
	
	//vector in diagonal direction
	if(el.vecY().dotProduct(vecDirect)<0)
	{
		vecDirect=-vecDirect;
	}
		
	//point in the angled beam	
	Point3d ptBaseTop=Line(ptOg,vecDirect).intersect(pnTopPlte,U(0));
	//ptBaseTop.transformBy(ms2ps);
	//ptBaseTop.vis(4);
	
	//----X array
	ptXdef.append(ptBaseTop);
	ptXdef.append(ptOg);
	
	//----Y array
	ptYdef.append(ptBaseTop);
	ptYdef.append(ptOg);
	
	//--Diagonal
	ptDiag.append(ptBaseTop);
	ptDiag.append(ptOg);
	
	
	//----------Xdim
	ptXdef=lnX.projectPoints(ptXdef);
	
	Vector3d vecXText=el.vecX();
	Vector3d vecAux=vecXText; vecAux.transformBy (ms2ps); // x text direction
	if (vecAux.dotProduct(_XW)>0)
	{
		vecXText=-vecXText;
	}
	Vector3d vecYText=vecXText.crossProduct(el.vecZ());  //y text direction
	
	DimLine dimLine (ptOg-el.vecY()*dOffsetX, vecXText, -vecYText);
	Dim dim(dimLine, ptXdef, "<>", "<>", _kDimDelta);
	dim.transformBy(ms2ps);
	dim.setReadDirection(_XW);
	dp.draw(dim);
	//---------------------------------
	
	//----------Y dim
	ptYdef=lnY.projectPoints(ptYdef);
	Vector3d vecXTextY=el.vecY();
	Vector3d vecAuxY=vecXTextY; vecAuxY.transformBy (ms2ps); // x text direction
	if (vecAuxY.dotProduct(_XW)>0)
	{
		vecXTextY=-vecXTextY;
	}
	Vector3d vecYTextY=vecXTextY.crossProduct(el.vecZ()); // y text direction
	
	DimLine dimLineY(ptOg-vecOrd*dOffsetY, vecXTextY, -vecYTextY);
	Dim dimY(dimLineY, ptYdef, "<>", "<>", _kDimDelta);
	dimY.transformBy(ms2ps);
	dimY.setReadDirection(_XW);
	dp.draw(dimY);	
	//---------------------------------
	
	
	//------------diagonal
	Vector3d vecXTextDi=(ptBaseTop-ptOg); //// x text direction

	Vector3d vecAuxDi=vecXTextDi; vecAuxDi.transformBy (ms2ps);
	//----diiagonal x vector text
	if (vecAuxDi.dotProduct(ms2ps.vecX())<0)
	{
		vecXTextDi=-vecXTextDi;
	}
	//---diagonal y vector text	
	Vector3d vecYTextDi= vecXTextDi.crossProduct(el.vecZ());// // y text direction
	if(el.vecY().dotProduct(vecYTextDi)<0)
	{
		vecYTextDi=-vecYTextDi;
	}
		
	DimLine dimLineDi(ptOg, vecXTextDi, vecYTextDi);
	Dim dimDi(dimLineDi, ptDiag, "<>", "<>", _kDimDelta,_kDimNone);
	dimDi.transformBy(ms2ps);
	//dimDi.setReadDirection(_XW);
	dp.draw(dimDi);
	
	
}


#End
#BeginThumbnail


#End
