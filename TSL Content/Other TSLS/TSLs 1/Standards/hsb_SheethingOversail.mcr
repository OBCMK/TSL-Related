#Version 8
#BeginDescription
Last modified by: Alberto Jena (aj@hsb-cad.com)
16.02.2011  -  version 1.1


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------------
*  Copyright (C) 2011 by
*  hsbSOFT 
*  IRELAND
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
* date: 02.02.2011
* version 1.0: Release Version
*
* date: 16.02.2011
* version 1.1: Bugfix with plane profile on sheets
*/


Unit(1,"mm"); // script uses mm

int arZone[]={-5,-4,-3,-2,-1,1,2,3,4,5};
PropInt nZone(0,arZone,"Zone index",5); // index 5 is default

//Used to set the dimensioning layout.
PropString sDimStyle(0, _DimStyles, T("Dimension Style"));

//Used to set the side of the text.
String sArDeltaOnTop[]={T("Above"),T("Below")};
int nArDeltaOnTop[]={TRUE,FALSE};
PropString sDeltaOnTop(1,sArDeltaOnTop,T("Side of delta dimensioning"),0);
int nDeltaOnTop = nArDeltaOnTop[sArDeltaOnTop.find(sDeltaOnTop,0)];

PropDouble dOffsetFromEl (0, U(150, 8), T("Offset From Element"));

String arTextDir[]={"None","Parallel","Perpendicular"};
int arITextDir[]={_kDimNone,_kDimPar, _kDimPerp};

PropString strTextDirD(2,arTextDir,"Delta text direction");
int nTextDirD = arITextDir[arTextDir.find(strTextDirD,0)];

PropInt nDimColor(1,1,T("Color"));
if (nDimColor < 0 || nDimColor > 255) nDimColor.set(0);


if (_bOnInsert)
{
	showDialogOnce();  
  	Viewport vp = getViewport(T("Select the viewport from which the element is taken")); // select viewport
	_Viewport.append(vp);
	return;
}

// set the diameter of the 3 circles, shown during dragging
setMarbleDiameter(U(4));

Display dp(nDimColor); // use color red
dp.dimStyle(sDimStyle); // dimstyle was adjusted for display in paper space, sets textHeight

Viewport vp;
if (_Viewport.length()==0) return; // _Viewport array has some elements
vp = _Viewport[_Viewport.length()-1]; // take last element of array
_Viewport[0] = vp; // make sure the connection to the first one is lost

// check if the viewport has hsb data
if (!vp.element().bIsValid()) return;

CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps;
ps2ms.invert();
Element el = vp.element();
int nZoneIndex = vp.activeZoneIndex();

//Element el = vp.element();
if( !el.bIsValid() )return;

//Element vectors
CoordSys csEl=el.coordSys();
Vector3d vx = csEl.vecX();
Vector3d vy = csEl.vecY();
Vector3d vz = csEl.vecZ();

vx.normalize();
vy.normalize();
vz.normalize();

Point3d ptOrgEl=csEl.ptOrg();

Vector3d VecX = ms2ps.vecX();
Vector3d VecY = ms2ps.vecY();
Vector3d VecZ = ms2ps.vecZ();

Plane plnZ(ptOrgEl, vz);

Beam bmAll[]=el.beam();
Sheet shAll[]=el.sheet(nZone);

PlaneProfile ppSheets(plnZ);
Body bdAllSheets;

for(int n=0; n<shAll.length(); n++)
{
	Sheet sh=shAll[n];
	Body bdSheet=sh.realBody();
	bdAllSheets.combine(bdSheet);
}

ppSheets=bdAllSheets.shadowProfile(plnZ);

ppSheets.shrink(-U(150, 0.2));
ppSheets.shrink(U(150, 0.2));
//ppSheets.vis(2);

PlaneProfile ppBeams(plnZ);
Body bdAllBeam;

for(int n=0; n<bmAll.length(); n++)
{
	Beam bm=bmAll[n];
	Body bdBeam=bm.envelopeBody(false, true);

	bdAllBeam.combine(bdBeam);
}

ppBeams=bdAllBeam.shadowProfile(plnZ);
ppBeams.shrink(-U(20, 0.2));

//bdAllBeam.vis();

/*
for(int n=0; n<bmAll.length(); n++)
{
	Beam bm=bmAll[n];
	PlaneProfile ppBm(plnZ);
	ppBm=bm.realBody().shadowProfile(plnZ);
	ppBm .transformBy(U(0.01)*vy.rotateBy(n*123.456,vz));
	ppBm.shrink(-U(10, 0.2));
	//ppBm.vis(n);
	int a=ppBeams.unionWith(ppBm);
}*/


ppBeams.shrink(U(20, 0.2));
double dArea=0;
int nIndexAreaBm=-1;

//ppBeams.vis(1);

PLine plAllRingsBm[]=ppBeams.allRings();

for (int i=0; i<plAllRingsBm.length(); i++)
{
	if (plAllRingsBm[i].area()>dArea)
	{
		dArea=plAllRingsBm[i].area();
		nIndexAreaBm=i;
	}
}

PlaneProfile ppBmOutline(plnZ);
ppBmOutline.joinRing(plAllRingsBm[nIndexAreaBm], false);

dArea=0;
int nIndexAreaSh=-1;

PLine plAllRingsSh[]=ppSheets.allRings();

for (int i=0; i<plAllRingsSh.length(); i++)
{
	if (plAllRingsSh[i].area()>dArea)
	{
		dArea=plAllRingsSh[i].area();
		nIndexAreaSh=i;
	}
}

PlaneProfile ppShOutline(plnZ);
ppShOutline.joinRing(plAllRingsSh[nIndexAreaSh], false);

Point3d ptAllBmVertex[]=ppBmOutline.getGripVertexPoints();
ptAllBmVertex.append(ppBmOutline.getGripEdgeMidPoints());
Point3d ptAllShVertex[]=plAllRingsSh[nIndexAreaSh].vertexPoints(false);

Point3d ptCenSh;
ptCenSh.setToAverage(ptAllShVertex);

//Point3d ptAllShMidPoints[]=ppShOutline.getGripEdgeMidPoints();

for (int i=0; i<ptAllShVertex.length()-1; i++)
{
	LineSeg ls(ptAllShVertex[i], ptAllShVertex[i+1]);
	
	Point3d ptEdge=ls.ptMid();
	
	Vector3d vRef(ls.ptMid()-ptCenSh);
	
	Vector3d vSegment (ls.ptEnd()-ls.ptStart());
	vSegment.normalize();
	
	Vector3d vNormal=vSegment.crossProduct(vz);
	vNormal.normalize();
	
	if (vNormal.dotProduct(vRef)<0)
		vNormal=-vNormal;
	
	Point3d ptToDim=ppBmOutline.closestPointTo(ptEdge);
	
	String sMessage;
	
	double dDist=0;
	Vector3d vDirection(ptEdge-ptToDim);
	dDist=abs(vNormal.dotProduct(vDirection));
	vDirection.normalize();
	if (dDist>U(1))
	{
		sMessage.formatUnit(dDist, 2, 0);
		sMessage=sMessage+"mm";
		if (vDirection.dotProduct(vNormal)>0)
			sMessage+=" Overhang";
		else
			sMessage+=" Setback";
	}
	
	Vector3d vXDisp=vNormal.crossProduct(vz);
	vXDisp.normalize();
	
	Point3d ptDispPS=ptEdge;
	Vector3d vxDispPS=vXDisp;
	Vector3d vyDispPS=vNormal;
	
	ptDispPS.transformBy(ms2ps);
	vxDispPS.transformBy(ms2ps);
	vyDispPS.transformBy(ms2ps);
	
	dp.draw(sMessage, ptDispPS+vyDispPS*dOffsetFromEl, vxDispPS, vyDispPS, 0, -1.5);
	
}



#End
#BeginThumbnail



#End
