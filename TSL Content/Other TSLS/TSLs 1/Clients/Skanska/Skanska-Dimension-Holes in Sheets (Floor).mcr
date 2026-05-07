#Version 7
#BeginDescription
Skanska-Dimension-Holes in Sheets
-----------------------------------------------------------
This tsl dimensions holes in sheets. The reference point is the corner of the sheet, where the hole is located, closest to the center of the opening.








#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 5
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
* Revised: Anno Sportel 060317 (v1.0)
* Change: First revision
*
* Revised: Anno Sportel 060510 (v1.1)
* Change: Place dimlines outside sheet. 
*               Add the dimensions of the opening as text. Add an option to place the dimline ouside element.
*
* Revised: Anno Sportel 060622 (v1.2)
* Change: Add options to change the layout of the dimension lines. Remove the option to place the dimline outside the element.
*               Add symbols to the text positioned next to the opening. Fix alignment of dimlines, they can only be offsetted.
*
* Revised: Anno Sportel 060627 (v1.3)
* Change: Figure out how the element is placed in the viewport. Act accordingly.
*
* Revised: Anno Sportel 070521 (v1.4)
* Change: Dimension 4 points on squares
*
* Revised: Anno Sportel 080524 (v1.5)
* Change: Increase distance to plane to U(1000)
*
*/

Unit(1,"mm"); // script uses mm
double dEps = U(0.01);

PropDouble dOffSet(0, U(200), T("Offset from dimline"));

//Used to set the side of the text.
String sArDeltaOnTop[]={T("Above"),T("Below")};
int nArDeltaOnTop[]={TRUE,FALSE};
PropString sDeltaOnTop(0,sArDeltaOnTop,T("Side of delta dimensioning"),0);
int nDeltaOnTop = nArDeltaOnTop[sArDeltaOnTop.find(sDeltaOnTop,0)];

//Used to set the dimension style
String sArDimLayout[] =	{	T("Delta perpendicular"),
							T("Delta parallel"),
							T("Cummulative perpendicular"),
							T("Cummalative parallel"),
							T("Both perpendicular"),
							T("Both parallel"),
							T("Delta parallel, Cummalative perpendicular"),
							T("Delta perpendicular, Cummalative parallel")
						};
PropString sDimLayout(1,sArDimLayout,T("Dimension layout"));
int nArDimLayoutDelta[] = {_kDimPerp, _kDimPar,_kDimNone,_kDimNone,_kDimPerp,_kDimPar,_kDimPar,_kDimPerp};
int nArDimLayoutCum[] = {_kDimNone,_kDimNone,_kDimPerp, _kDimPar,_kDimPerp,_kDimPar,_kDimPerp,_kDimPar};
int nDimLayoutDelta = nArDimLayoutDelta[sArDimLayout.find(sDimLayout,0)];
int nDimLayoutCum = nArDimLayoutCum[sArDimLayout.find(sDimLayout,0)];

//Used to set the dimensioning layout.
PropString sDimStyle(2,_DimStyles,T("Dimension style"),0);

int arZone[]={1,2,3,4,5,6,7,8,9,10};
PropInt nZn(0,arZone,T("Zone Dimensioning object"));
// Convert zones from -5 - 5 to 0 - 10.
int nZone = nZn;
if (nZn>5)nZone = -nZn+5;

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
CoordSys csEl = el.coordSys();

//Determine in which direction the element is shown in the viewport. Act accordingly.
Vector3d vx;
Vector3d vy;
Vector3d vz;
Vector3d vxTemp = csEl.vecX();
vxTemp.transformBy(ms2ps);
vxTemp.normalize();
Vector3d vyTemp = csEl.vecY();
vyTemp.transformBy(ms2ps);
vyTemp.normalize();
Vector3d vzTemp = csEl.vecZ();
vzTemp.transformBy(ms2ps);
vzTemp.normalize();
if( _XW.isParallelTo(vxTemp) ){
  vx = csEl.vecX();
  if( !_XW.isCodirectionalTo(vxTemp) ){
    vx = -csEl.vecX();
  }
  if( _YW.isParallelTo(vyTemp) ){
    vy = csEl.vecY();
    if( !_YW.isCodirectionalTo(vyTemp) ){
      vy = -csEl.vecY();
    }
    vz = csEl.vecZ();
  }
  else{
    vy = csEl.vecZ();
    if( !_YW.isCodirectionalTo(vzTemp) ){
      vy = -csEl.vecZ();
    }
    vz = csEl.vecY();
  }
}
else if( _XW.isParallelTo(vyTemp) ){
  vx = csEl.vecY();
  if( !_XW.isCodirectionalTo(vyTemp) ){
    vx = -csEl.vecY();
  }
  if( _YW.isParallelTo(vxTemp) ){
    vy = csEl.vecX();
    if( !_YW.isCodirectionalTo(vxTemp) ){
      vy = -csEl.vecX();
    }
    vz = csEl.vecZ();
  }
  else{
    vy = csEl.vecZ();
    if( !_YW.isCodirectionalTo(vzTemp) ){
      vy = -csEl.vecZ();
    }
    vz = csEl.vecX();
  }
}
else if( _XW.isParallelTo(vzTemp) ){
  vx = csEl.vecZ();
  if( !_XW.isCodirectionalTo(vzTemp) ){
    vx = -csEl.vecZ();
  }
  if( _YW.isParallelTo(vxTemp) ){
    vy = csEl.vecX();
    if( !_YW.isCodirectionalTo(vxTemp) ){
      vy = -csEl.vecX();
    }
    vz = csEl.vecY();
  }
  else{
    vy = csEl.vecY();
    if( !_YW.isCodirectionalTo(vyTemp) ){
      vy = -csEl.vecY();
    }
    vz = csEl.vecX();
  }
}
else{
  reportNotice("Error!\nVectors not aligned.");
  return;
}
//Vectors are set.

// set the diameter of the 3 circles, shown during dragging
setMarbleDiameter(U(4));
Display dp(-1);
dp.dimStyle(sDimStyle); // dimstyle was adjusted for display in paper space, sets textHeight

Sheet arSh[] = el.sheet();
for( int i=0;i<arSh.length();i++ ){
	Sheet sh = arSh[i];
	
	//Check if sheet is on the right zone.
	if( sh.myZoneIndex() == nZone ){
		//Points for horizontal dimensioning per sheet
		Point3d arPtDimShH[0];
		
		Point3d arPtThisSh[] = sh.realBody().allVertices();
		
		double dMinShX;
		double dMinShY;
		int bMinXYSet = FALSE;
		for( int j=0;j<arPtThisSh.length();j++ ){
			Point3d pt = arPtThisSh[j];
			
			double dDistX = vx.dotProduct(pt - el.ptOrg());
			double dDistY = vy.dotProduct(pt - el.ptOrg());
			if( !bMinXYSet ){
				bMinXYSet = TRUE;
				dMinShX = dDistX;
				dMinShY = dDistY;
			}
			else{
				if( (dMinShX - dDistX) > dEps ){
					dMinShX = dDistX;
				}
				if( (dMinShY - dDistY) > dEps ){
					dMinShY = dDistY;
				}
			}
		}		
		
		Point3d ptDimReference = el.ptOrg() + vx * dMinShX + vy * dMinShY;
		arPtDimShH.append(ptDimReference);
		
		PlaneProfile pp = Body(sh.realBody()).extractContactFaceInPlane(Plane(el.ptOrg(), vz), U(1000));
		PLine arPlSh[] = pp.allRings();
		int arNPlIsOp[] = pp.ringIsOpening();
		
		for( int j=0;j<arPlSh.length();j++ ){
			PLine pl = arPlSh[j];
			
			int bOpeningFound = FALSE;
			Point3d arPtOp[0];
			
			if( arNPlIsOp[j] ){
				bOpeningFound = TRUE;
				arPtOp.append(pl.vertexPoints(TRUE));
			}
			else{
				continue;
			}
			
			if( bOpeningFound ){
								
				Point3d ptOpCen;
				int bMinMaxOpSet = FALSE;
				double dMinOpX;
				double dMaxOpX;
				double dMinOpY;
				double dMaxOpY;
				for( int k=0;k<arPtOp.length();k++ ){
					ptOpCen = ptOpCen + arPtOp[k];
					
					Point3d pt = arPtOp[k];
					double dDistX = vx.dotProduct(pt - sh.ptCen());
					double dDistY = vy.dotProduct(pt - sh.ptCen());
					if( !bMinMaxOpSet ){
						dMinOpX = dDistX;
						dMaxOpX = dDistX;
						dMinOpY = dDistY;
						dMaxOpY = dDistY;
						
						bMinMaxOpSet = TRUE;
					}
					else{
						if( (dMinOpX - dDistX) > dEps ){
							dMinOpX = dDistX;
						}
						if( (dDistX - dMaxOpX) > dEps ){
							dMaxOpX = dDistX;
						}
						
						if( (dMinOpY - dDistY) > dEps ){
							dMinOpY = dDistY;
						}
						if( (dDistY - dMaxOpY) > dEps ){
							dMaxOpY = dDistY;
						}
					}
				}
				ptOpCen = ptOpCen/arPtOp.length();
				
				Point3d ptOpTL = sh.ptCen() + vx * dMinOpX + vy * dMaxOpY;
				Point3d ptOpTR = sh.ptCen() + vx * dMaxOpX + vy * dMaxOpY;
				Point3d ptOpBR = sh.ptCen() + vx * dMaxOpX + vy * dMinOpY;
				Point3d ptOpBL = sh.ptCen() + vx * dMinOpX + vy * dMinOpY;
				
				Point3d ptOpT = (ptOpTL + ptOpTR)/2;
				Point3d ptOpL = (ptOpTL + ptOpBL)/2;
				Point3d ptOpB = (ptOpBL + ptOpBR)/2;
				Point3d ptOpR = (ptOpBR + ptOpTR)/2;

				Point3d arPtDimOpV[0];
				arPtDimOpV.append(ptDimReference);
				if( arPtOp.length()>=7 ){
					arPtDimOpV.append(ptOpCen);
				}
				else{
					arPtDimOpV.append(ptOpT);
					arPtDimOpV.append(ptOpB);
				}
				DimLine dimLineOpV(ptOpBL - vx*dOffSet, vy, -vx);
				Dim dimOpV(dimLineOpV, arPtDimOpV, "<>", "{<>}", nDimLayoutDelta, nDimLayoutCum);
				dimOpV.setReadDirection(-vx+vy);
				dimOpV.transformBy(ms2ps);
				dimOpV.setDeltaOnTop(nDeltaOnTop);
				dp.draw(dimOpV);
				
				if( arPtOp.length()>=7 ){
					arPtDimShH.append(ptOpCen);
				}
				else{
					arPtDimShH.append(ptOpL);
					arPtDimShH.append(ptOpR);
				}
							
				double dOpW = abs(vx.dotProduct(ptOpTL - ptOpTR));
				double dOpH = abs(vy.dotProduct(ptOpBL - ptOpTL));
				String sOpW;
				String sOpH;
				sOpW.formatUnit(dOpW,2,0);
				sOpH.formatUnit(dOpH,2,0);
				Point3d ptTxt = ptOpTR;
				ptTxt.transformBy(ms2ps);ptTxt.vis(1);
				String sTxt = "#"+sOpW +"x"+sOpH;
				if( arPtOp.length()>=7 ){
					sTxt = "ø"+sOpW;
				}
				dp.draw(sTxt, ptTxt, _XW, _YW, 1, 1);
			}//end opening
		}//end plSh
		
		DimLine dimLineShH(ptDimReference - vy*dOffSet, vx, vy);
		Dim dimShH(dimLineShH, arPtDimShH, "<>", "{<>}", nDimLayoutDelta, nDimLayoutCum);
		dimShH.setReadDirection(-vx+vy);
		dimShH.transformBy(ms2ps);
		dimShH.setDeltaOnTop(nDeltaOnTop);
		dp.draw(dimShH);
	}//end sheet from specific zone
}//end sheet




























#End
#BeginThumbnail






#End
