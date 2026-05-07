#Version 7
#BeginDescription


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------------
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
* -------------------------
*
* v:1.0: initial version
* Author: Alberto Jena (aj@hsb-cad.com)
* date:(28.01.2008)
*
* version 1.1 
* comments:  
* date:
*
*/

double dEps(0.1,"mm");

//PropString sHoleCode(0, arSHoleCode, T("Hole Code"),2);
PropString pExtrProfile(0, ExtrProfile().getAllEntryNames(), "Aply to Extrusion Profile");

PropDouble dDepthTop(0, U(25), T("Depth Top"));
PropDouble dDepthBottom(1, U(25), T("Depth Bottom"));
PropDouble dWidthTop(2, U(25), T("Depth Top"));
PropDouble dWidthBottom(3, U(25), T("Depth Bottom"));

if( _bOnInsert ){
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
		
	PrEntity ssEl(T("Select a set of elements"), ElementLog());
	if( ssEl.go() ){
		_Element.append(ssEl.elementSet());
	}
	
	return;
}

if( _Element.length() == 0 ){
	eraseInstance();
	return;
}

ElementLog elLog[0];
for (int i=0; i<_Element.length(); i++)
{
	ElementLog elL= (ElementLog) _Element[i];
	elLog.append(elL);
}

for (int e=0; e<elLog.length(); e++)
{
	ElementLog el=elLog[e];
	if (el.extrProfile()!=pExtrProfile)
		continue;

	LogCourse lc[]=el.logCourses();
	for (int n=0; n<lc.length(); n++)
	{
		Beam bmLc[]=lc[n].beam();
		int nLeft=FALSE;
		int nRight=FALSE;
		for (int b=0; b<bmLc.length(); b++)
		{
			if (b==0)
				nLeft=TRUE;
			else
				nLeft=FALSE;
			if (b==bmLc.length()-1)
				nRight=TRUE;
			else
				nRight=FALSE;
				
			if (nLeft==FALSE && nRight==FALSE)
				continue;	

			Beam bm=bmLc[b];
			Point3d ptUp=bm.ptCen()+el.vecY()*((bm.dD(el.vecY())*0.5)-el.dTongue());
			Point3d ptDown=bm.ptCen()-el.vecY()*((bm.dD(el.vecY())*0.5));
			Line lnUp (ptUp, el.vecX());
			Line lnDown (ptDown, el.vecX());

			Body bdBeam=bm.realBody();
			
			Point3d ptAll[]=bdBeam.extremeVertices(el.vecX());
			
			if (ptAll.length()==0)
				continue;
			
			Point3d ptLeft=ptAll[0];
			Point3d ptRight=ptAll[ptAll.length()-1];
			
			Point3d ptUpL=lnUp.closestPointTo(ptLeft);
			Point3d ptUpR=lnUp.closestPointTo(ptRight);
			Point3d ptDownL=lnDown.closestPointTo(ptLeft);
			Point3d ptDownR=lnDown.closestPointTo(ptRight);
			ptUpL.vis();
			ptUpR.vis();
			ptDownL.vis();
			ptDownR.vis();
			
			Body bdUpL (ptUpL, el.vecX(), el.vecY(), el.vecZ(), U(dDepthTop*2), U(dDepthTop*2), U(dDepthTop*2));
			Body bdUpR (ptUpR, el.vecX(), el.vecY(), el.vecZ(), U(dDepthTop*2), U(dDepthTop*2), U(dDepthTop*2));
			Body bdDownL (ptDownL, el.vecX(), el.vecY(), el.vecZ(), U(dDepthBottom*2), U(dDepthBottom*2), U(dDepthBottom*2));
			Body bdDownR (ptDownR, el.vecX(), el.vecY(), el.vecZ(), U(dDepthBottom*2), U(dDepthBottom*2), U(dDepthBottom*2));
			//bdUpL.vis();
			bdUpR.vis();
			//bdDownL.vis();
			bdDownR.vis();
			//Top Left Cut
			if (bdBeam.hasIntersection(bdUpL) && nLeft==TRUE)
			{
				Point3d pt1=ptUpL-el.vecY()*U(dWidthTop);
				Point3d pt2=ptUpL+el.vecX()*U(dDepthTop);
				Vector3d vecXCut=(pt2-pt1);
				vecXCut.normalize();
				//vecXCut.vis(pt1);
				BeamCut bmCut(pt1, vecXCut, -el.vecZ(), vecXCut.crossProduct(-el.vecZ()), U(200), U(200), U(200), 0, 0, 1);
				//bmCut.cuttingBody().vis();
				bm.addToolStatic(bmCut);
			}
			//Bottom Left Cut
			if (bdBeam.hasIntersection(bdDownL) && nLeft==TRUE)
			{
				Plane pln1 (ptDownL+el.vecX()*U(1), el.vecX());
				PlaneProfile pp=bdBeam.getSlice(pln1);
				Point3d ptUpProfile=pp.closestPointTo(ptUpL);
				
				Point3d pt1=ptDownL+el.vecY()*U(dWidthBottom);
				Point3d pt2=ptDownL+el.vecX()*U(dDepthBottom);
				Vector3d vecXCut=(pt1-pt2);
				vecXCut.normalize();
				vecXCut.vis(pt1);
				
				if (ptUpProfile.Z()>pt1.Z())
				{
					BeamCut bmCut(pt1, vecXCut, -el.vecZ(), vecXCut.crossProduct(-el.vecZ()), U(200), U(200), U(200), 0, 0, 1);
					bmCut.cuttingBody().vis();
					bm.addToolStatic(bmCut);
				}
			}
			//TopRight
			if (bdBeam.hasIntersection(bdUpR) && nRight==TRUE)
			{
				Point3d pt1=ptUpR-el.vecY()*U(dWidthTop);
				Point3d pt2=ptUpR-el.vecX()*U(dDepthTop);
				Vector3d vecXCut=(pt1-pt2);
				vecXCut.normalize();
				//vecXCut.vis(pt1);
				BeamCut bmCut(pt1, vecXCut, -el.vecZ(), vecXCut.crossProduct(-el.vecZ()), U(200), U(200), U(200), 0, 0, 1);
				//bmCut.cuttingBody().vis();
				bm.addToolStatic(bmCut);
				
			}
			//Bottom Right
			if (bdBeam.hasIntersection(bdDownR) && nRight==TRUE)
			{
				Plane pln1 (ptDownR-el.vecX()*U(1), el.vecX());
				PlaneProfile pp=bdBeam.getSlice(pln1);
				Point3d ptUpProfile=pp.closestPointTo(ptUpL);
				
				Point3d pt1=ptDownR+el.vecY()*U(dWidthBottom);
				Point3d pt2=ptDownR-el.vecX()*U(dDepthBottom);
				Vector3d vecXCut=(pt2-pt1);
				vecXCut.normalize();
				vecXCut.vis(pt1);
				if (ptUpProfile.Z()>pt1.Z())
				{
					BeamCut bmCut(pt1, vecXCut, -el.vecZ(), vecXCut.crossProduct(-el.vecZ()), U(200), U(200), U(200), 0, 0, 1);
					bmCut.cuttingBody().vis();
					bm.addToolStatic(bmCut);
				}
			}	
		}
	}
}

Display dp(-1);
dp.draw(scriptName(), _Pt0, _XW, _YW, 0, 0 ,_kDevice);

eraseInstance();

#End
#BeginThumbnail


#End
