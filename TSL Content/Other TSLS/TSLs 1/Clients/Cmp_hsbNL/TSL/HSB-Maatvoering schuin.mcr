#Version 8
#BeginDescription
HSB-Maatvoering-Schuin
-----------------------------------------
Deze tsl maatvoert alle (kant)sporen die tegen een schuine plank aanlopen. Deze plank moet met de bovenkant gelijk liggen aan de bovenkant van de sporen.
Via de properties is het mogelijk om de kan van de te maatvoeren sporen aan te geven. Ook is het mogelijk om de afstannd van de maatlijnen tot aan het element aan te geven.





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 4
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
* Revised: Anno Sportel 060302 (v1.0)
* Change:  First revision
*
* Revised: Anno Sportel 060920 (v1.1)
* Change: Autoscale dimensions --> set to viewport scale
*
* Revised: Anno Sportel 070313 (v1.2)
* Change: Ignore a milling of 20 mm on top of rafters
*
* Revised: Anno Sportel 060928 (v1.3)
* Change: Correct dimlines on top left and top right of element
*
* Revised: Anno Sportel 10.09.09 (v1.4)
* Change: Add some default dimensioning properties
*
*/

double dEps = U(0.1,"mm");

PropDouble dOffset(0, U(200), T("Afstand maatlijn tot element"));

String arSSide[] = {T("Links"), T("Midden"), T("Rechts"), T("Links en Rechts")};
int arNSide[] = {_kLeft, _kCenter, _kRight, _kLeftAndRight};

PropString sSideLT(0, arSSide, T("Kant Links-Boven"));
int nSideLT = arNSide[arSSide.find(sSideLT,0)];
PropString sSideLB(1, arSSide, T("Kant Links-Onder"));
int nSideLB = arNSide[arSSide.find(sSideLB,0)];
PropString sSideRB(2, arSSide, T("Kant Rechts-Onder"));
int nSideRB = arNSide[arSSide.find(sSideRB,0)];
PropString sSideRT(3, arSSide, T("Kant Rechts-Boven"));
int nSideRT = arNSide[arSSide.find(sSideRT,0)];

PropString sDimStyle(4, _DimStyles, T("Maatvoerings Style"));

// filter beams with beamcode
PropString sFilterBC(5,"",T("Filter beams with beamcode"));
String sFBC = sFilterBC + ";";
String arSFBC[0];
int nIndexBC = 0; 
int sIndexBC = 0;
while(sIndexBC < sFBC.length()-1){
  String sTokenBC = sFBC.token(nIndexBC);
  nIndexBC++;
  if(sTokenBC.length()==0){
    sIndexBC++;
    continue;
  }
  sIndexBC = sFBC.find(sTokenBC,0);

  arSFBC.append(sTokenBC);
}

//Used to set the dimension style
String sArDisplayMode[] ={
	T("Delta perpendicular"),
	T("Delta parallel"),
	T("Cummulative perpendicular"),
	T("Cummalative parallel"),
	T("Both perpendicular"),
	T("Both parallel"),
	T("Delta parallel, Cummalative perpendicular"),
	T("Delta perpendicular, Cummalative parallel")
};
PropString sDisplayMode(6,sArDisplayMode,T("Display mode"));
int nArDisplayModeDelta[] = {_kDimPerp, _kDimPar,_kDimNone,_kDimNone,_kDimPerp,_kDimPar,_kDimPar,_kDimPerp};
int nArDisplayModeCum[] = {_kDimNone,_kDimNone,_kDimPerp, _kDimPar,_kDimPerp,_kDimPar,_kDimPerp,_kDimPar};
int nDisplayModeDelta = nArDisplayModeDelta[sArDisplayMode.find(sDisplayMode,0)];
int nDisplayModeCum = nArDisplayModeCum[sArDisplayMode.find(sDisplayMode,0)];

//Used to set the side of the text.
String sArDeltaOnTop[]={T("Yes"),T("No")};
int nArDeltaOnTop[]={_kYes, _kNo};
PropString sDeltaOnTop(7,sArDeltaOnTop,T("Delta on outside"),0);
int nDeltaOnTop = nArDeltaOnTop[sArDeltaOnTop.find(sDeltaOnTop,0)];

PropDouble dRange(1, U(200), T("|Range|"));

if( _bOnInsert ){
	_Viewport.append(getViewport(T("Selecteer een viewport")));
	
	showDialogOnce();
	return;
}

if( _Viewport.length()==0 ){eraseInstance(); return;}
Viewport vp = _Viewport[0];

if( !vp.element().bIsValid() )return;
Element elInVp = vp.element();

ElementRoof el = (ElementRoof)elInVp;
if( !el.bIsValid() )return;

CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert();

Display dp(-1);
dp.dimStyle(sDimStyle, ps2ms.scale());

Vector3d vxMs = _XW;
vxMs.transformBy(ps2ms);
vxMs.normalize();
Vector3d vyMs = _YW;
vyMs.transformBy(ps2ms);
vyMs.normalize();
Vector3d vzMs = _ZW;
vzMs.transformBy(ps2ms);
vzMs.normalize();

Vector3d vx = vxMs;//el.vecX();
Vector3d vy = vyMs;//el.vecY();
Vector3d vz = vzMs;//el.vecZ();

//Beamtypes to dimension
int arNBmTypeToDim[] = {
	_kDakCenterJoist,
	_kDakLeftEdge,
	_kDakRightEdge
};
Beam arBmToDim[0];

Beam arBmTmp[] = el.beam();
Beam arBm[0];
for( int i=0;i<arBmTmp.length();i++ ){
	Beam bm = arBmTmp[i];
	if( arSFBC.find(arBmTmp[i].name("beamcode").token(0)) != -1 )continue;
	
	arBm.append(bm);
	if( arNBmTypeToDim.find(bm.type()) != -1 ){
		arBmToDim.append(bm);
	}
}

Body arBd[0];
for(int i=0;i<arBm.length();i++){
	Beam bm  = arBm[i];
	arBd.append(bm.realBody());// collect diagonal beams.
	bm.realBody().vis();
}

Point3d ptsMinX[0];
Point3d ptsMaxX[0];
Point3d ptsMinY[0];
Point3d ptsMaxY[0];
   
double dMinX;
double dMaxX;
double dMinY;
double dMaxY;

int boundXSet = FALSE;  
int boundYSet = FALSE;
for (int i=0; i<arBd.length();i++){
	Point3d pts[] = arBd[i].allVertices();
	for (int j=0;j<pts.length();j++){
		//Place all points in the same plane
		double dCorr = vz.dotProduct(pts[j]-el.ptOrg());
		pts[j] = pts[j]-dCorr*vz;
    
		double dDist = vx.dotProduct(pts[j]-el.ptOrg());
		if(!boundXSet){
			boundXSet = TRUE;
			dMinX = dDist;
			dMaxX = dDist;
			ptsMinX.append(pts[j]);
			ptsMaxX.append(pts[j]);
		}
    else{
      if( (dDist - dMinX)<=0.05 && (dDist - dMinX)>=-0.05 ){ //is dDist between -0.05 and 0.05?
        ptsMinX.append(pts[j]);
      }
      else if( (dDist - dMaxX)<=0.05 && (dDist -dMaxX)>=-0.05 ){
        ptsMaxX.append(pts[j]);
      }
      else if( (dDist - dMinX)<-0.05 ){
        dMinX = dDist;
        ptsMinX.setLength(0);
        ptsMinX.append(pts[j]);
      }
      else if( (dDist - dMaxX)>0.05 ){
        dMaxX = dDist;
        ptsMaxX.setLength(0);
        ptsMaxX.append(pts[j]);
      }
      else{
      }
    }
  
    dDist = vy.dotProduct(pts[j]-el.ptOrg());
    if(!boundYSet){
      boundYSet = TRUE;
      dMinY = dDist;
      dMaxY = dDist;
      ptsMinY.append(pts[j]);
      ptsMaxY.append(pts[j]);
    }
    else{
      if( (dDist - dMinY)<=0.05 && (dDist - dMinY)>=-0.05 ){
        ptsMinY.append(pts[j]);
      }
      else if( (dDist - dMaxY)<=0.05 && (dDist - dMaxY)>=-0.05 ){
        ptsMaxY.append(pts[j]);
      }
      else if( (dDist - dMinY)<-0.05 ){
        dMinY = dDist;
        ptsMinY.setLength(0);
        ptsMinY.append(pts[j]);
      }
      else if( (dDist - dMaxY)>0.05 ){
        dMaxY = dDist;
        ptsMaxY.setLength(0);
        ptsMaxY.append(pts[j]);
      }
      else{
      }
    }
  }
}
Point3d ptMinXMinY;
Point3d ptMinXMaxY;

double dMin;
double dMax;
 
int boundSet = FALSE;
for(int i=0;i<ptsMinX.length();i++){
  double dDist = ptsMinX[i].dotProduct(vy);
  if(!boundSet){
    boundSet = TRUE;
    dMin = dDist;
    dMax = dDist;
    ptMinXMinY = ptsMinX[i];
    ptMinXMaxY = ptsMinX[i];
  }
  else{
    if(dDist<dMin){
      dMin = dDist;
      ptMinXMinY = ptsMinX[i];
    }
    else if(dDist>dMax){
      dMax = dDist;
      ptMinXMaxY = ptsMinX[i];
    }
    else{
    }
  }
}

Point3d ptMaxXMinY;
Point3d ptMaxXMaxY; 
boundSet = FALSE;
for(int i=0;i<ptsMaxX.length();i++){
  double dDist = ptsMaxX[i].dotProduct(vy);
  if(!boundSet){
    boundSet = TRUE;
    dMin = dDist;
    dMax = dDist;
    ptMaxXMinY = ptsMaxX[i];
    ptMaxXMaxY = ptsMaxX[i];
  }
  else{
    if(dDist<dMin){
      dMin = dDist;
      ptMaxXMinY = ptsMaxX[i];
    }
    else if(dDist>dMax){
      dMax = dDist;
      ptMaxXMaxY = ptsMaxX[i];
    }
    else{
    }
  }
}

Point3d ptMinYMinX;
Point3d ptMinYMaxX;
boundSet = FALSE;
for(int i=0;i<ptsMinY.length();i++){
  double dDist = ptsMinY[i].dotProduct(vx);
  if(!boundSet){
    boundSet = TRUE;
    dMin = dDist;
    dMax = dDist;
    ptMinYMinX = ptsMinY[i];
    ptMinYMaxX = ptsMinY[i];
  }
  else{
    if(dDist<dMin){
      dMin = dDist;
      ptMinYMinX = ptsMinY[i];
    }
    else if(dDist>dMax){
      dMax = dDist;
      ptMinYMaxX = ptsMinY[i];
    }
    else{
    }
  }
}

Point3d ptMaxYMinX;
Point3d ptMaxYMaxX;
boundSet = FALSE;
for(int i=0;i<ptsMaxY.length();i++){
  double dDist = ptsMaxY[i].dotProduct(vx);
  if(!boundSet){
    boundSet = TRUE;
    dMin = dDist;
    dMax = dDist;
    ptMaxYMinX = ptsMaxY[i];
    ptMaxYMaxX = ptsMaxY[i];
  }
  else{
    if(dDist<dMin){
      dMin = dDist;
      ptMaxYMinX = ptsMaxY[i];
    }
    else if(dDist>dMax){
      dMax = dDist;
      ptMaxYMaxX = ptsMaxY[i];
    }
    else{
    }
  }
}

/*
PLine plEnv;
ElemRoofEdge arElRoofEdge[] = el.elemRoofEdges();
for( int i=0;i<arElRoofEdge.length();i++ ){
	plEnv.addVertex(arElRoofEdge[i].ptNode());
}
plEnv.close();
*/
PLine plEnv = el.plEnvelope();

//--------------------------------------------------------------------------------------------------------------------------------
//								Check if order of points of pline is CW or CCW

Point3d arPts[] = plEnv.vertexPoints(FALSE);
//Length of array of points must be at least 4
if(arPts.length() < 4) return;

double dLeft;
int bLeftSet = FALSE;
int nIndex;
for(int i=0;i<arPts.length();i++){
	Point3d pt = arPts[i];
	double dDist = vx.dotProduct(pt - el.ptOrg());
	
	if( !bLeftSet ){
		bLeftSet = TRUE;
		dLeft = dDist;
		nIndex = i;
	}
	else{
		if( (dLeft - dDist)>dEps ){
			dLeft = dDist;
			nIndex = i;
		}
	}
}

Point3d ptLeft = arPts[nIndex];
Point3d ptTo;
Point3d ptFrom;
if( nIndex == 0 ){
 	ptTo = arPts[nIndex + 1];
	ptFrom = arPts[arPts.length() - 2];//-2 because first point is last point.
}
else if( nIndex ==  (arPts.length() - 1) ){
	ptTo = arPts[1];
	ptFrom = arPts[nIndex - 1];
}
else{
	ptTo = arPts[nIndex + 1];
	ptFrom = arPts[nIndex - 1];
}
Point3d ptBetween = (ptTo + ptFrom)/2;

Vector3d vXPLineTo(ptTo - ptLeft);
vXPLineTo.normalize();
Vector3d vYPLineTo = vz.crossProduct(vXPLineTo);
if( vYPLineTo.dotProduct( ptBetween - ((ptTo + ptLeft)/2) ) < 0 ){
	plEnv.reverse();
}

//-------------------------------------------------------------------------------------------------------------------------------------------------
//                                                                                   Calculate points to dim
arPts = plEnv.vertexPoints(FALSE);

Point3d ptPrev = arPts[0];
for(int i=1;i<arPts.length();i++){
	Point3d ptThis = arPts[i];
	
	//debug
	Point3d p = ptThis;
	p.transformBy(ms2ps);
	p.vis(i);
	
	Vector3d vLine = ptPrev - ptThis;
	vLine.normalize();
	Vector3d vPerp = vz.crossProduct(vLine);
	vPerp.normalize();
      
	double dVpX = vx.dotProduct(vPerp);
	double dLineX = vx.dotProduct(vLine);

	if(dVpX > 0.95 && dVpX < 1.05){
		//Right

	}
	else if(dVpX < -0.95 && dVpX > -1.05){
		//Left
    
	}
	else if(dVpX > -0.05 && dVpX < 0.05){
		if( vLine.isCodirectionalTo(vx) ){
			//Top

		}
		else{
			//Bottom

		}
	}
	else if(dVpX > 0 && dVpX < 1){
		if(dLineX > 0){
			//Right - Top
			Vector3d vXDimLine(ptPrev - ptThis);
			vXDimLine.normalize();
			if( vy.dotProduct(vXDimLine) < 0 )
				vXDimLine *= -1;
			
			Vector3d vYDimLine = vz.crossProduct(vXDimLine);
			DimLine dimLine(ptMaxYMaxX - vYDimLine * dOffset, vXDimLine, vYDimLine);
			Point3d arPtDim[0];
			
			Point3d ptMin;
			Point3d ptMax;
			int bMinMaxSet = FALSE;
			for( int j=0;j<arBmToDim.length();j++ ){
				Beam bm = arBmToDim[j];
				Point3d ptBmL = bm.ptCen() - vx * 0.5 * bm.dD(vx);
				Point3d ptBmR = bm.ptCen() + vx * 0.5 * bm.dD(vx);
				
				Point3d ptBmLT = ptBmL;
				Point3d ptBmRT = ptBmR;
				Body bdBmRealBody = bm.realBody();
				Point3d arPtBmRealBody[] = bdBmRealBody.allVertices();
				for( int k=0;k<arPtBmRealBody.length();k++ ){
					Point3d pt = arPtBmRealBody[k];
					
					if( el.vecZ().dotProduct(pt - el.ptOrg()) > -U(90) ){
						if( abs(vx.dotProduct(pt- ptBmL))<dEps && vy.dotProduct(ptBmLT-pt)<0 ){
							ptBmLT = pt;
						}
						if( abs(vx.dotProduct(pt- ptBmR))<dEps && vy.dotProduct(ptBmRT-pt)<0 ){
							ptBmRT = pt;
						}
					}
				}
				
				/*
				PlaneProfile ppBm = bm.realBody().extractContactFaceInPlane(Plane(el.ptOrg(), vz), U(100));
				Point3d ptBmLT = ptBmL;
				Point3d ptBmRT = ptBmR;
				PLine arPLineBm[] = ppBm.allRings();
				for( int k=0;k<arPLineBm.length();k++ ){
					PLine pl = arPLineBm[k];
					Point3d arPt[] = pl.vertexPoints(TRUE);
					for( int l=0;l<arPt.length();l++ ){
						Point3d pt = arPt[l];
						
						if( abs(vx.dotProduct(pt- ptBmL))<dEps && vy.dotProduct(pt-ptBmLT)>0 ){
							ptBmLT = pt;
						}
						if( abs(vx.dotProduct(pt- ptBmR))<dEps && vy.dotProduct(pt-ptBmRT)>0 ){
							ptBmRT = pt;
						}
					}
				}
				*/
				
				Point3d ptBmCT = (ptBmLT + ptBmRT)/2;
				
				Point3d arPtBm[0];
				int nSide = nSideRT;
				if( nSide == _kLeft ){
					arPtBm.append(ptBmLT);
				}
				else if( nSide == _kCenter ){
					arPtBm.append(ptBmCT);
				}
				else if( nSide == _kRight ){
					arPtBm.append(ptBmRT);
				}
				else if( nSide == _kLeftAndRight ){
					arPtBm.append(ptBmLT);
					arPtBm.append(ptBmRT);
				}
				
				if( !bMinMaxSet ){
					Point3d ptLine;
					int bPtLineSet = FALSE;
					for( int k=0;k<arPtBm.length();k++ ){
						Point3d ptBm = arPtBm[k];
						if( (vXDimLine.dotProduct(ptBm-ptPrev) * vXDimLine.dotProduct(ptBm-ptThis))<0 ){
							ptLine = ptBm;
							bPtLineSet = TRUE;
							break;
						}
					}
					if( !bPtLineSet )continue;
				
					Line lnRef(ptLine, vXDimLine);Line lnRefPS(lnRef);lnRefPS.transformBy(ms2ps);lnRefPS.vis();
					Point3d arPtRef[0];
					for( int k=0;k<arBm.length();k++ ){
						Beam bmNoRafter = arBm[k];
						if( arBmToDim.find(bmNoRafter) != -1 )continue;
					
						Point3d arPtBmNoRafter[] = bmNoRafter.realBody().allVertices();

						for( int l=0;l<arPtBmNoRafter.length();l++ ){
							Point3d ptNoRafter = arPtBmNoRafter[l];
							double d = Vector3d(ptNoRafter - lnRef.closestPointTo(ptNoRafter)).length();

							if( Vector3d(ptNoRafter - lnRef.closestPointTo(ptNoRafter)).length() < dEps ){
								arPtRef.append(ptNoRafter);
							}
						}
					}
				
					arPtRef = lnRef.orderPoints(arPtRef);
					if( arPtRef.length()==0 )continue;
					ptMin = arPtRef[0];
					ptMax = arPtRef[arPtRef.length() - 1];
					
					bMinMaxSet = TRUE;
				}
						
				for( int k=0;k<arPtBm.length();k++ ){
					Point3d ptBm = arPtBm[k];
					if( (vXDimLine.dotProduct(ptBm-ptMin) * vXDimLine.dotProduct(ptBm-ptMax))<0 && abs(vYDimLine.dotProduct(ptBm - ptMaxYMaxX)) < dRange ){
						arPtDim.append(ptBm);
					}
				}
			}

			if( !bMinMaxSet )continue;
			arPtDim.append(ptMin);
			arPtDim.append(ptMax);
			
			Line lnDimX(ptMaxYMaxX, vXDimLine);
			arPtDim = lnDimX.orderPoints(arPtDim);
			
			Dim dim(dimLine, arPtDim, "<>","<>",nDisplayModeDelta,nDisplayModeCum);
			dim.transformBy(ms2ps);
			dim.setReadDirection(_XW + _YW);
			if( nDeltaOnTop )
				dim.setDeltaOnTop(FALSE);
			else
				dim.setDeltaOnTop(TRUE);
			dp.draw(dim);

		}
		else{
			//Right - Bottom
			Vector3d vXDimLine(ptThis - ptPrev);
			vXDimLine.normalize();
			if( vy.dotProduct(vXDimLine) < 0 )
				vXDimLine *= -1;
			
			Vector3d vYDimLine = vz.crossProduct(vXDimLine);
			
			DimLine dimLine(ptMinYMaxX - vYDimLine * dOffset, vXDimLine, vYDimLine);
			Point3d arPtDim[0];
			
			Point3d ptMin;
			Point3d ptMax;
			int bMinMaxSet = FALSE;
			for( int j=0;j<arBmToDim.length();j++ ){
				Beam bm = arBmToDim[j];
				Point3d ptBmL = bm.ptCen() - vx * 0.5 * bm.dD(vx);
				Point3d ptBmR = bm.ptCen() + vx * 0.5 * bm.dD(vx);
				
				Point3d ptBmLB = ptBmL;
				Point3d ptBmRB = ptBmR;
				Body bdBmRealBody = bm.realBody();
				Point3d arPtBmRealBody[] = bdBmRealBody.allVertices();
				for( int k=0;k<arPtBmRealBody.length();k++ ){
					Point3d pt = arPtBmRealBody[k];
					
					if( el.vecZ().dotProduct(pt - el.ptOrg()) > -U(90) ){
						if( abs(vx.dotProduct(pt- ptBmL))<dEps && vy.dotProduct(pt-ptBmLB)<0 ){
							ptBmLB = pt;
						}
						if( abs(vx.dotProduct(pt- ptBmR))<dEps && vy.dotProduct(pt-ptBmRB)<0 ){
							ptBmRB = pt;
						}
					}
				}
				
				/*
				PlaneProfile ppBm = bm.realBody().extractContactFaceInPlane(Plane(el.ptOrg(), vz), U(100));
				Point3d ptBmLB = ptBmL;
				Point3d ptBmRB = ptBmR;
				PLine arPLineBm[] = ppBm.allRings();
				for( int k=0;k<arPLineBm.length();k++ ){
					PLine pl = arPLineBm[k];
					Point3d arPt[] = pl.vertexPoints(TRUE);
					for( int l=0;l<arPt.length();l++ ){
						Point3d pt = arPt[l];
						
						if( abs(vx.dotProduct(pt- ptBmL))<dEps && vy.dotProduct(pt-ptBmLB)<0 ){
							ptBmLB = pt;
						}
						if( abs(vx.dotProduct(pt- ptBmR))<dEps && vy.dotProduct(pt-ptBmRB)<0 ){
							ptBmRB = pt;
						}
					}
				}
				*/
				
				Point3d ptBmCB = (ptBmLB + ptBmRB)/2;
				
				Point3d arPtBm[0];
				int nSide = nSideRB;
				if( nSide == _kLeft ){
					arPtBm.append(ptBmLB);
				}
				else if( nSide == _kCenter ){
					arPtBm.append(ptBmCB);
				}
				else if( nSide == _kRight ){
					arPtBm.append(ptBmRB);
				}
				else if( nSide == _kLeftAndRight ){
					arPtBm.append(ptBmLB);
					arPtBm.append(ptBmRB);
				}
				if( !bMinMaxSet ){
					Point3d ptLine;
					int bPtLineSet = FALSE;
					for( int k=0;k<arPtBm.length();k++ ){
						Point3d ptBm = arPtBm[k];
						if( (vXDimLine.dotProduct(ptBm-ptPrev) * vXDimLine.dotProduct(ptBm-ptThis))<0 ){
							ptLine = ptBm;
							bPtLineSet = TRUE;
							break;
						}
					}
					if( !bPtLineSet )continue;
				
					Line lnRef(ptLine, vXDimLine);
					Point3d arPtRef[0];
					for( int k=0;k<arBm.length();k++ ){
						Beam bmNoRafter = arBm[k];
						if( arBmToDim.find(bmNoRafter) != -1 )continue;
					
						Point3d arPtBmNoRafter[] = bmNoRafter.realBody().allVertices();
						for( int l=0;l<arPtBmNoRafter.length();l++ ){
							Point3d ptNoRafter = arPtBmNoRafter[l];
							double d = Vector3d(ptNoRafter - lnRef.closestPointTo(ptNoRafter)).length();
							if( Vector3d(ptNoRafter - lnRef.closestPointTo(ptNoRafter)).length() < dEps ){
								arPtRef.append(ptNoRafter);
							}
						}
					}
				
					arPtRef = lnRef.orderPoints(arPtRef);
					if( arPtRef.length()==0 )continue;
					ptMin = arPtRef[0];
					ptMax = arPtRef[arPtRef.length() - 1];
					
					bMinMaxSet = TRUE;
				}
						
				for( int k=0;k<arPtBm.length();k++ ){
					Point3d ptBm = arPtBm[k];
					if( (vXDimLine.dotProduct(ptBm-ptMin) * vXDimLine.dotProduct(ptBm-ptMax))<0 && abs(vYDimLine.dotProduct(ptBm - ptMinYMaxX)) < dRange ){
						arPtDim.append(ptBm);
					}
				}
			}
			if( !bMinMaxSet )continue;
			arPtDim.append(ptMin);
			arPtDim.append(ptMax);
			
			Line lnDimX(ptMinYMaxX, vXDimLine);
			arPtDim = lnDimX.orderPoints(arPtDim);
			
			Dim dim(dimLine, arPtDim, "<>","<>",nDisplayModeDelta,nDisplayModeCum);
			dim.transformBy(ms2ps);
			dim.setReadDirection(-_XW + _YW);
			if( nDeltaOnTop )
				dim.setDeltaOnTop(FALSE);
			else
				dim.setDeltaOnTop(TRUE);
			dp.draw(dim);
		}
	}
	else if(dVpX < 0 && dVpX > -1){
		if(dLineX > 0){
			//Left - Top
			Vector3d vXDimLine(ptPrev - ptThis);
			vXDimLine.normalize();

			if( vy.dotProduct(vXDimLine) < 0 )
				vXDimLine *= -1;

			Vector3d vYDimLine = vz.crossProduct(vXDimLine);
			DimLine dimLine(ptMinXMaxY + vYDimLine * dOffset, vXDimLine, vYDimLine);
			Point3d arPtDim[0];
			
			Point3d ptMin;
			Point3d ptMax;
			int bMinMaxSet = FALSE;
			for( int j=0;j<arBmToDim.length();j++ ){
				Beam bm = arBmToDim[j];
				Point3d ptBmL = bm.ptCen() - vx * 0.5 * bm.dD(vx);
				Point3d ptBmR = bm.ptCen() + vx * 0.5 * bm.dD(vx);
				
				Point3d ptBmLT = ptBmL;
				Point3d ptBmRT = ptBmR;
				Body bdBmRealBody = bm.realBody();
				Point3d arPtBmRealBody[] = bdBmRealBody.allVertices();
				for( int k=0;k<arPtBmRealBody.length();k++ ){
					Point3d pt = arPtBmRealBody[k];
					
					if( el.vecZ().dotProduct(pt - el.ptOrg()) > -U(90) ){
						if( abs(vx.dotProduct(pt- ptBmL))<dEps && vy.dotProduct(ptBmLT-pt)<0 ){
							ptBmLT = pt;
						}
						if( abs(vx.dotProduct(pt- ptBmR))<dEps && vy.dotProduct(ptBmRT-pt)<0 ){
							ptBmRT = pt;
						}
					}
				}

				/*
				PlaneProfile ppBm = bm.realBody().extractContactFaceInPlane(Plane(el.ptOrg(), vz), U(100));
				Point3d ptBmLT = ptBmL;
				Point3d ptBmRT = ptBmR;
				PLine arPLineBm[] = ppBm.allRings();
				for( int k=0;k<arPLineBm.length();k++ ){
					PLine pl = arPLineBm[k];
					Point3d arPt[] = pl.vertexPoints(TRUE);
					for( int l=0;l<arPt.length();l++ ){
						Point3d pt = arPt[l];
						
						if( abs(vx.dotProduct(pt- ptBmL))<dEps && vy.dotProduct(pt-ptBmLT)>0 ){
							ptBmLT = pt;
						}
						if( abs(vx.dotProduct(pt- ptBmR))<dEps && vy.dotProduct(pt-ptBmRT)>0 ){
							ptBmRT = pt;
						}
					}
				}
				*/
				
				Point3d ptBmCT = (ptBmLT + ptBmRT)/2;
				
				Point3d arPtBm[0];
				int nSide = nSideLT;
				if( nSide == _kLeft ){
					arPtBm.append(ptBmLT);
				}
				else if( nSide == _kCenter ){
					arPtBm.append(ptBmCT);
				}
				else if( nSide == _kRight ){
					arPtBm.append(ptBmRT);
				}
				else if( nSide == _kLeftAndRight ){
					arPtBm.append(ptBmLT);
					arPtBm.append(ptBmRT);
				}
				if( !bMinMaxSet ){
					Point3d ptLine;
					int bPtLineSet = FALSE;
					for( int k=0;k<arPtBm.length();k++ ){
						Point3d ptBm = arPtBm[k];
						if( (vXDimLine.dotProduct(ptBm-ptPrev) * vXDimLine.dotProduct(ptBm-ptThis))<0 ){
							ptLine = ptBm;
							bPtLineSet = TRUE;
							break;
						}
					}
					if( !bPtLineSet )continue;
				
					Line lnRef(ptLine, vXDimLine);
					Point3d arPtRef[0];
					for( int k=0;k<arBm.length();k++ ){
						Beam bmNoRafter = arBm[k];
						if( arBmToDim.find(bmNoRafter) != -1 )continue;
					
						Point3d arPtBmNoRafter[] = bmNoRafter.realBody().allVertices();
						for( int l=0;l<arPtBmNoRafter.length();l++ ){
							Point3d ptNoRafter = arPtBmNoRafter[l];
							double d = Vector3d(ptNoRafter - lnRef.closestPointTo(ptNoRafter)).length();
							if( Vector3d(ptNoRafter - lnRef.closestPointTo(ptNoRafter)).length() < dEps ){
								arPtRef.append(ptNoRafter);
							}
						}
					}
				
					arPtRef = lnRef.orderPoints(arPtRef);
					if( arPtRef.length()==0 )continue;
					ptMin = arPtRef[0];
					ptMax = arPtRef[arPtRef.length() - 1];
					
					bMinMaxSet = TRUE;
				}
						
				for( int k=0;k<arPtBm.length();k++ ){
					Point3d ptBm = arPtBm[k];
					if( (vXDimLine.dotProduct(ptBm-ptMin) * vXDimLine.dotProduct(ptBm-ptMax))<0 && abs(vYDimLine.dotProduct(ptBm - ptMinXMaxY)) < dRange ){
						arPtDim.append(ptBm);
					}
				}
			}
			if( !bMinMaxSet )continue;
			arPtDim.append(ptMin);
			arPtDim.append(ptMax);
			
			Line lnDimX(ptMinXMaxY, vXDimLine);
			arPtDim = lnDimX.orderPoints(arPtDim);
			
			Dim dim(dimLine, arPtDim, "<>","<>",nDisplayModeDelta,nDisplayModeCum);
			dim.transformBy(ms2ps);
			dim.setReadDirection(-_XW + _YW);
			dim.setDeltaOnTop(nDeltaOnTop);
			dp.draw(dim);
		}
		else{
			//Left - Bottom
			Vector3d vXDimLine(ptThis - ptPrev);
			vXDimLine.normalize();

			if( vy.dotProduct(vXDimLine) < 0 )
				vXDimLine *= -1;

			Vector3d vYDimLine = vz.crossProduct(vXDimLine);
			DimLine dimLine(ptMinXMinY + vYDimLine * dOffset, vXDimLine, vYDimLine);
			Point3d arPtDim[0];
			
			Point3d ptMin;
			Point3d ptMax;
			int bMinMaxSet = FALSE;
			for( int j=0;j<arBmToDim.length();j++ ){
				Beam bm = arBmToDim[j];
				Point3d ptBmL = bm.ptCen() - vx * 0.5 * bm.dD(vx);
				Point3d ptBmR = bm.ptCen() + vx * 0.5 * bm.dD(vx);
				
				Point3d ptBmLB = ptBmL;
				Point3d ptBmRB = ptBmR;
				Body bdBmRealBody = bm.realBody();
				Point3d arPtBmRealBody[] = bdBmRealBody.allVertices();
				for( int k=0;k<arPtBmRealBody.length();k++ ){
					Point3d pt = arPtBmRealBody[k];
					Point3d g = pt;g.transformBy(ms2ps);g.vis(k);
					if( el.vecZ().dotProduct(pt - el.ptOrg()) > -U(90) ){
						if( abs(vx.dotProduct(pt- ptBmL))<dEps && vy.dotProduct(pt-ptBmLB)<0 ){
							ptBmLB = pt;
						}
						if( abs(vx.dotProduct(pt- ptBmR))<dEps && vy.dotProduct(pt-ptBmRB)<0 ){
							ptBmRB = pt;
						}
					}
				}

					
				/*
				PlaneProfile ppBm = bm.realBody().extractContactFaceInPlane(Plane(el.ptOrg(), vz), U(100));
				Point3d ptBmLB = ptBmL;
				Point3d ptBmRB = ptBmR;
				PLine arPLineBm[] = ppBm.allRings();
				for( int k=0;k<arPLineBm.length();k++ ){
					PLine pl = arPLineBm[k];
					Point3d arPt[] = pl.vertexPoints(TRUE);
					for( int l=0;l<arPt.length();l++ ){
						Point3d pt = arPt[l];
						
						if( abs(vx.dotProduct(pt- ptBmL))<dEps && vy.dotProduct(pt-ptBmLB)<0 ){
							ptBmLB = pt;
						}
						if( abs(vx.dotProduct(pt- ptBmR))<dEps && vy.dotProduct(pt-ptBmRB)<0 ){
							ptBmRB = pt;
						}
					}
				}
				*/
				
				
				Point3d ptBmCB = (ptBmLB + ptBmRB)/2;
				
				Point3d ptCenterBeam = ptBmCB;
				ptCenterBeam.transformBy(ms2ps);
				ptCenterBeam.vis(j);
				
				Point3d arPtBm[0];
				int nSide = nSideLB;
				if( nSide == _kLeft ){
					arPtBm.append(ptBmLB);
				}
				else if( nSide == _kCenter ){
					arPtBm.append(ptBmCB);
				}
				else if( nSide == _kRight ){
					arPtBm.append(ptBmRB);
				}
				else if( nSide == _kLeftAndRight ){
					arPtBm.append(ptBmLB);
					arPtBm.append(ptBmRB);
				}
				if( !bMinMaxSet ){
					Point3d ptLine;
					int bPtLineSet = FALSE;
					for( int k=0;k<arPtBm.length();k++ ){
						Point3d ptBm = arPtBm[k];
						if( (vXDimLine.dotProduct(ptBm-ptPrev) * vXDimLine.dotProduct(ptBm-ptThis))<0 ){
							ptLine = ptBm;
							bPtLineSet = TRUE;
							break;
						}
					}
					if( !bPtLineSet )continue;
				
					Line lnRef(ptLine, vXDimLine);
					Point3d arPtRef[0];
					for( int k=0;k<arBm.length();k++ ){
						Beam bmNoRafter = arBm[k];
						if( arBmToDim.find(bmNoRafter) != -1 )continue;
					
						Point3d arPtBmNoRafter[] = bmNoRafter.realBody().allVertices();
						for( int l=0;l<arPtBmNoRafter.length();l++ ){
							Point3d ptNoRafter = arPtBmNoRafter[l];
							Point3d f = ptNoRafter;f.transformBy(ms2ps);f.vis(l);
							double d = Vector3d(ptNoRafter - lnRef.closestPointTo(ptNoRafter)).length();
							if( Vector3d(ptNoRafter - lnRef.closestPointTo(ptNoRafter)).length() < dEps ){
								arPtRef.append(ptNoRafter);
							}
						}
					}
				
					arPtRef = lnRef.orderPoints(arPtRef);
					if( arPtRef.length()==0 )continue;
					ptMin = arPtRef[0];
					ptMax = arPtRef[arPtRef.length() - 1];
					
					bMinMaxSet = TRUE;
				}
						
				for( int k=0;k<arPtBm.length();k++ ){
					Point3d ptBm = arPtBm[k];
					if( (vXDimLine.dotProduct(ptBm-ptMin) * vXDimLine.dotProduct(ptBm-ptMax))<0 && abs(vYDimLine.dotProduct(ptBm - ptMinXMinY)) < dRange ){
						arPtDim.append(ptBm);
					}
				}
			}
			if( !bMinMaxSet )continue;
			arPtDim.append(ptMin);
			arPtDim.append(ptMax);
			
			Line lnDimX(ptMinXMinY, vXDimLine);
			arPtDim = lnDimX.orderPoints(arPtDim);
			
			Dim dim(dimLine, arPtDim, "<>","<>",nDisplayModeDelta,nDisplayModeCum);
			dim.transformBy(ms2ps);
			dim.setReadDirection(_XW + _YW);
			dim.setDeltaOnTop(nDeltaOnTop);
			dp.draw(dim);
		}
	}
	ptPrev = ptThis;
}

//Debug
if( _bOnDebug ){
	Display dpDB(-1);
	Beam arBm[] = el.beam();
	for( int i=0;i<arBm.length();i++ ){
		Beam bm = arBm[i];
		dpDB.color(bm.color());
		Body bd = bm.realBody();
		bd.transformBy(ms2ps);
		dpDB.draw(bd);
	}
}





#End
#BeginThumbnail






#End
