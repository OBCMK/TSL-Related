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
*  Copyright (C) 2004 by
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
* Revised: Anno Sportel 041109
* Change:  First revision
*
*/


Unit(1,"mm"); // script uses mm

//Used to set the distance to the element.
PropDouble dDimOff(0,U(300),T("Distance dimension line to element"));
PropDouble dTextOff(1,U(100),T("Distance text"));

//Used to set the dimensioning side. Which side of the entity's in the element is dimensioned.
String sArSide[]={T("Inside"),T("Outside"),T("In & Outside")};
int nArSide[]={0,1,2};
PropString sSide(0,sArSide,T("Dimensioning side"));
int nSide = nArSide[sArSide.find(sSide,0)];

//Dimension center pointof opening as well
String sArYesNo[]={T("Yes"),T("No")};
int nArYesNo[]={TRUE, FALSE};
PropString sDimCenterPoint(1,sArYesNo,T("Dimension center point"));
int nDimCenterPoint = nArYesNo[sArYesNo.find(sDimCenterPoint,0)];

//Used to set the dimensioning layout.
PropString sDimLayout(2,_DimStyles,"Dimension layout");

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

Display dp(-1);
dp.dimStyle(sDimLayout); // dimstyle was adjusted for display in paper space, sets textHeight

Beam arBm[] = el.beam();
Beam arBmVert[0];
for(int i=0;i<arBm.length();i++){
  //check if beam is vertical.
  if( arBm[i].vecX().isParallelTo(el.vecY()) ){
    arBmVert.append(arBm[i]);
  }
}

Opening arOp[] = el.opening();
for(int i=0; i<arOp.length();i++){
  //center pointof opening
  PLine plOpening = arOp[i].plShape();
  Point3d ptOpCen;
  ptOpCen.setToAverage( plOpening.vertexPoints(TRUE) );
  
  //Use these variables for finding the beam on the left and right side of the opening
  int nBmLeftSet = FALSE;
  int nBmRightSet = FALSE;
  double dBmLeft;
  double dBmRight;
  int nBmIndexLeft;
  int nBmIndexRight;

  //loop over all vertical beams.
  for(int j=0;j<arBmVert.length();j++){
    //First check if beam is on side of opening
    Point3d ptBmMin = arBmVert[j].ptRef() + arBmVert[j].vecX() * arBmVert[j].dLMin();
    Point3d ptBmMax = arBmVert[j].ptRef() + arBmVert[j].vecX() * arBmVert[j].dLMax();
    double dBmMin = csEl.vecY().dotProduct(ptBmMin - ptOpCen);
    double dBmMax = csEl.vecY().dotProduct(ptBmMax - ptOpCen);
    if( dBmMin * dBmMax > 0 ){
      //Step to next beam.
      continue;
    }
    //We are dealing with a beam with endpoints on both sides of the opening.
    double dDist = csEl.vecX().dotProduct(ptOpCen - arBmVert[j].ptCen());
    //Left
    if( dDist > 0 ){
      if( !nBmLeftSet ){
        nBmLeftSet = TRUE;
        dBmLeft = dDist;
        nBmIndexLeft = j;
      }
      else{
        if( (dBmLeft - dDist) > U(0.05) ){
          dBmLeft = dDist;
          nBmIndexLeft = j;
        }
      }
    }
    else if( dDist < 0 ){ //Right
      if( !nBmRightSet ){
        nBmRightSet = TRUE;
        dBmRight = dDist;
        nBmIndexRight = j;
      }
      else{
        if( (dDist - dBmRight) > U(0.05) ){
          dBmRight = dDist;
          nBmIndexRight = j;
        }
      }
    }
    else{ //exactly on top (should be impossible)
    }   
  }

  //Beams to dim
  Beam arBmToDimLeft[0];
  Beam arBmToDimRight[0];
  //Points of beams to dim
  Point3d arPtDim[0];
  
  //Dimline
  DimLine lnMs(el.ptOrg() - csEl.vecY() * dDimOff, csEl.vecX(), csEl.vecY());

  arBmToDimLeft.append(arBmVert[nBmIndexLeft]);
  arBmToDimRight.append(arBmVert[nBmIndexRight]);
  if( nSide == 0 ){
    arPtDim.append(lnMs.collectDimPoints(arBmToDimLeft, _kRight));
    arPtDim.append(lnMs.collectDimPoints(arBmToDimRight, _kLeft));
  }
  else if( nSide == 1 ){
    arPtDim.append(lnMs.collectDimPoints(arBmToDimLeft, _kLeft));
    arPtDim.append(lnMs.collectDimPoints(arBmToDimRight, _kRight));
  }
  else if( nSide == 2 ){
    arPtDim.append(lnMs.collectDimPoints(arBmToDimLeft, _kLeftAndRight));
    arPtDim.append(lnMs.collectDimPoints(arBmToDimRight, _kLeftAndRight));
  }
  else{
  }
  
  if( nDimCenterPoint ){
    arPtDim.append(ptOpCen);
  }

  Line lnMsSort(el.ptOrg() - csEl.vecY() * dDimOff, csEl.vecX());
  arPtDim = lnMsSort.orderPoints(arPtDim);
  arPtDim = lnMsSort.projectPoints(arPtDim);

  Dim dim(lnMs, arPtDim, "<>", "<>", _kDimDelta);
  dim.transformBy(ms2ps);
  dp.draw(dim);
}





#End
#BeginThumbnail

#End
