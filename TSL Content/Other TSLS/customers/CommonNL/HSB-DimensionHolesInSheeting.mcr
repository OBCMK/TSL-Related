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
* Revised: Anno Sportel 051215
* Change:  First revision
*
*/

Unit(1,"mm"); // script uses mm
double dEps = U(0.01);

PropDouble dOffSet(0, U(200), T("Offset from dimline"));

//Used to set the dimensioning layout.
PropString sDimStyle(0,_DimStyles,T("Dimension style"),0);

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

// set the diameter of the 3 circles, shown during dragging
setMarbleDiameter(U(4));
Display dp(-1);
dp.dimStyle(sDimStyle); // dimstyle was adjusted for display in paper space, sets textHeight

Sheet arSh[] = el.sheet();
for( int i=0;i<arSh.length();i++ ){
	Sheet sh = arSh[i];
	
	if( sh.myZoneIndex() == nZone ){
		PlaneProfile pp = Body(sh.realBody()).extractContactFaceInPlane(Plane(el.ptOrg(), vz), U(200));
		PLine arPlSh[] = pp.allRings();
		int arNPlIsOp[] = pp.ringIsOpening();
		
		for( int j=0;j<arPlSh.length();j++ ){
			PLine pl = arPlSh[j];
			
			int bOpeningFound = FALSE;
			Point3d arPtOp[0];
			Point3d arPtSh[0];
			
			if( arNPlIsOp[j] ){
				bOpeningFound = TRUE;
				arPtOp.append(pl.vertexPoints(TRUE));
				for( int k=0;k<arPlSh.length();k++ ){
					if( arNPlIsOp[k] )continue;
					PLine plSh = arPlSh[k];
					arPtSh.append(plSh.vertexPoints(TRUE));
				}
			}
			else{
				continue;
			}
			
			if( bOpeningFound ){
				double dMinX;
				double dMaxX;
				double dMinY;
				double dMaxY;
				int bMinMaxSet = FALSE;
				for( int k=0;k<arPtSh.length();k++ ){
					Point3d pt = arPtSh[k];
					double dDistX = vx.dotProduct(pt - sh.ptCen());
					double dDistY = vy.dotProduct(pt - sh.ptCen());
					if( !bMinMaxSet ){
						dMinX = dDistX;
						dMaxX = dDistX;
						dMinY = dDistY;
						dMaxY = dDistY;
						
						bMinMaxSet = TRUE;
					}
					else{
						if( (dMinX - dDistX) > dEps ){
							dMinX = dDistX;
						}
						if( (dDistX - dMaxX) > dEps ){
							dMaxX = dDistX;
						}
						
						if( (dMinY - dDistY) > dEps ){
							dMinY = dDistY;
						}
						if( (dDistY - dMaxY) > dEps ){
							dMaxY = dDistY;
						}
					}
				} 
				Point3d ptTL = sh.ptCen() + vx * dMinX + vy * dMaxY;
				Point3d ptTR = sh.ptCen() + vx * dMaxX + vy * dMaxY;
				Point3d ptBR = sh.ptCen() + vx * dMaxX + vy * dMinY;
				Point3d ptBL = sh.ptCen() + vx * dMinX + vy * dMinY;
				
				arPtSh.setLength(0);
				arPtSh.append(ptTL);
				arPtSh.append(ptTR);
				arPtSh.append(ptBR);
				arPtSh.append(ptBL);
				
				Vector3d arVOffSetX[] = {-vx, vx, vx, -vx};
				Vector3d arVOffSetY[] = {vy, vy, -vy, -vy};
				
				Point3d ptOpCen;
				bMinMaxSet = FALSE;
				for( int k=0;k<arPtOp.length();k++ ){
					ptOpCen = ptOpCen + arPtOp[k];
					
					Point3d pt = arPtOp[k];
					double dDistX = vx.dotProduct(pt - sh.ptCen());
					double dDistY = vy.dotProduct(pt - sh.ptCen());
					if( !bMinMaxSet ){
						dMinX = dDistX;
						dMaxX = dDistX;
						dMinY = dDistY;
						dMaxY = dDistY;
						
						bMinMaxSet = TRUE;
					}
					else{
						if( (dMinX - dDistX) > dEps ){
							dMinX = dDistX;
						}
						if( (dDistX - dMaxX) > dEps ){
							dMaxX = dDistX;
						}
						
						if( (dMinY - dDistY) > dEps ){
							dMinY = dDistY;
						}
						if( (dDistY - dMaxY) > dEps ){
							dMaxY = dDistY;
						}
					}
				}
				ptOpCen = ptOpCen/arPtOp.length();
				
				Point3d ptOpTL = sh.ptCen() + vx * dMinX + vy * dMaxY;
				Point3d ptOpTR = sh.ptCen() + vx * dMaxX + vy * dMaxY;
				Point3d ptOpBR = sh.ptCen() + vx * dMaxX + vy * dMinY;
				Point3d ptOpBL = sh.ptCen() + vx * dMinX + vy * dMinY;
				
				double dMin;
				int nIndex;
				int bMinSet = FALSE;
				for( int k=0;k<arPtSh.length();k++ ){
					Point3d pt = arPtSh[k];
					double dDist = Vector3d(ptOpCen - pt).length();
					if( !bMinSet ){
						dMin = dDist;
						nIndex = k;
						bMinSet = TRUE;
					}	
					else{
						if( (dMin - dDist) > dEps ){
							dMin = dDist;
							nIndex = k;
						}
					}
				}
								
				Point3d ptDimLine = arPtOp[nIndex];
				ptDimLine = ptDimLine + arVOffSetX[nIndex] * dOffSet + arVOffSetY[nIndex] * dOffSet;
				Point3d arPtDim[0];
				arPtDim.append(arPtSh[nIndex]);
				arPtDim.append(arPtOp);
				
				Point3d f = arPtSh[nIndex];
				f.transformBy(ms2ps);
				f.vis(5);
				
				DimLine dimLineH( ptDimLine, vx, vy);
				Dim dimH(dimLineH, arPtDim, "<>", "<>", _kDimPar, _kDimNone);
				dimH.transformBy(ms2ps);
				dp.draw(dimH);
				
				DimLine dimLineV( ptDimLine, vy, -vx);
				Dim dimV(dimLineV, arPtDim, "<>", "<>", _kDimPar, _kDimNone);
				dimV.transformBy(ms2ps);
				dp.draw(dimV);
			}
		}
	}
}
























#End
#BeginThumbnail

#End
