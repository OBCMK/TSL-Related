#Version 7
#BeginDescription
TH: 09-12-2005: hatch changed to structural post from spline
TH: 09-12-2005: text offset doubled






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
* Revised: Anno Sportel 051028
* Change: First revision
*
* Revised: Anno Sportel 051028
* Change: Place a filter on the crosses
*
* Revised: Anno Sportel 051102
* Change: Refresh grippoints on _bOnViewportsSetInLayout
*
* Revised: Anno Sportel 051103
* Change: Add text to beams specified in list.
*
* Revised: Anno Sportel 051103
* Change: Change text displayed alongside beams:
*               "(string A) - (dimensions) - (beam number)".
*              (string A) = bm.label();
*              if(bm.label()=="") (string A)=bm.name();
*
* Revised: Anno Sportel 051213
* Change: Find points for cross in header in a different way. Use Body::extremeVertices instead of Body::intersectPoints.
*/

String arSBmNameForText[0];
int arNPosition[0];								// 0 = outside beam; 1 = inside beam;
arSBmNameForText.append("Structural Post");		arNPosition.append(0);
arSBmNameForText.append("Infill");				arNPosition.append(0);
arSBmNameForText.append("Profile");				arNPosition.append(0);
arSBmNameForText.append("Oversized");			arNPosition.append(0);
arSBmNameForText.append("Glulam Header");		arNPosition.append(1);
arSBmNameForText.append("2 Ply Header");		arNPosition.append(1);
arSBmNameForText.append("Spline");				arNPosition.append(0);
//arSBmNameForText.append("NEW NAME");	arNPosition.append(0);
//More names can be added to this list.
//NOTE! Fill in position too.


Unit (1,"mm");
double dEps = U(0.1);

String arSYesNo[] = {T("Yes"),T("No")};
int arNTrueFalse[] = {TRUE, FALSE};

PropString sSolePlate(0,"_____________________________________________",T("Sole plate"));
sSolePlate.setReadOnly(TRUE);
PropDouble dHatchSP(0, U(30), T("Distance between hatch lines"));
PropDouble dAngleSP(1, 45, T("Angle of hatch lines"));
dAngleSP.setFormat(_kAngle);
PropString sCrossHatchSP(1, arSYesNo, T("Cross hatch"),0);
int nCrossHatchSP = arNTrueFalse[ arSYesNo.find(sCrossHatchSP,0) ];
PropInt nColorHatchSP(0, 1, T("Color hatch"));

PropString sStructuralPost(2,"_____________________________________________",T("Structural post"));
sStructuralPost.setReadOnly(TRUE);
PropDouble dHatchSPo(2, U(30), T("Distance between hatch lines"));
PropDouble dAngleSPo(3, 45, T("Angle of hatch lines"));
dAngleSPo.setFormat(_kAngle);
PropString sCrossHatchSPo(3, arSYesNo, T("Cross hatch"),1);
int nCrossHatchSPo = arNTrueFalse[ arSYesNo.find(sCrossHatchSPo,1) ];
PropInt nColorHatchSPo(1, 3, T("Color hatch"));

PropString sCross(4,"_____________________________________________",T("Cross"));
sCross.setReadOnly(TRUE);
PropInt nColorCross(2, 4, T("Color cross"));

PropString sText(5,"_____________________________________________",T("Text"));
sText.setReadOnly(TRUE);
PropInt nColorTxt(3, 5, T("Color text"));
PropString sDimStyle(6, _DimStyles, T("Text style"));

//------------------------------------------------------------------------------------------------------------------------
//                                                                    Insert

if( _bOnInsert ){
	_Viewport.append(getViewport(T("Select a viewport")));
	
	showDialog();
}

if( _Viewport.length() == 0 ){
	eraseInstance();
	return;
}

Viewport vp = _Viewport[0];
_Pt0 = vp.ptCenPS();

if( _bOnInsert || _bOnViewportsSetInLayout ){
	_PtG.setLength(0);
	_Beam.setLength(0);
}
Point3d arPtTxtMS[0];

CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert();

Element el = vp.element();
if( !el.bIsValid() )return;

//debug info
if( _bOnDebug ){
	Display dpDB(-1);
	GenBeam arGBm[] = el.genBeam();
	for(int i=0;i<arGBm.length();i++){
		GenBeam gBm = arGBm[i];
		dpDB.color(gBm.color());
		Body bdGBm = gBm.realBody();
		bdGBm.transformBy(ms2ps);		
		dpDB.draw(bdGBm);
	}
}	
	
Beam arBm[] = el.beam();
String arSBmNameSP[] = {
	"Sole Plate"
};
String arSBmNameSPo[] = {
	"Structural Post"
};

Display dpHatchSP(nColorHatchSP);
Display dpHatchSPo(nColorHatchSPo);
Display dpCross(nColorCross);
Display dpTxt(nColorTxt);
dpTxt.dimStyle(sDimStyle);

for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];
	Body bd = bm.realBody();
	Point3d ptC = bm.ptCen();

	if( arSBmNameSP.find(bm.name()) != -1 ){
		Vector3d vHatchPos = bm.vecX().rotateBy(dAngleSP, el.vecZ());
		Vector3d vHatchNeg = bm.vecX().rotateBy(-dAngleSP, el.vecZ());
		Line lnHatchPos(ptC, vHatchPos);
		Line lnHatchNeg(ptC, vHatchNeg);
		Vector3d vTransform( bm.vecX() * dHatchSP );
		
		int bEndPosFound = FALSE;
		int bEndNegFound = !nCrossHatchSP;
		while( !(bEndPosFound && bEndNegFound) ){
			if( !bEndPosFound ){
				Point3d arPtBdPos[] = bd.intersectPoints(lnHatchPos);
				if( arPtBdPos.length() < 2 ){
					bEndPosFound = TRUE;
				}
				else{
					LineSeg lnSeg(arPtBdPos[0], arPtBdPos[arPtBdPos.length() -1]);
					lnSeg.transformBy(ms2ps);
					dpHatchSP.draw(lnSeg);
				}
			}
			
			if( nCrossHatchSP && !bEndNegFound){
				Point3d arPtBdNeg[] = bd.intersectPoints(lnHatchNeg);
				if( arPtBdNeg.length() < 2 ){
					bEndNegFound = TRUE;
				}
				else{
					LineSeg lnSeg(arPtBdNeg[0], arPtBdNeg[arPtBdNeg.length() -1]);
					lnSeg.transformBy(ms2ps);
					dpHatchSP.draw(lnSeg);
				}
			}								
		
			lnHatchPos.transformBy(vTransform);
			lnHatchNeg.transformBy(vTransform);
		}
		
		bEndPosFound = FALSE;
		bEndNegFound = !nCrossHatchSP;
		vTransform = -vTransform;
		lnHatchPos = Line(ptC, vHatchPos);
		lnHatchPos.transformBy(vTransform);
		lnHatchNeg = Line(ptC, vHatchNeg);
		lnHatchNeg.transformBy(vTransform);
		while( !(bEndPosFound && bEndNegFound) ){
			if( !bEndPosFound ){
				Point3d arPtBdPos[] = bd.intersectPoints(lnHatchPos);
				if( arPtBdPos.length() < 2 ){
					bEndPosFound = TRUE;
				}
				else{
					LineSeg lnSeg(arPtBdPos[0], arPtBdPos[arPtBdPos.length() -1]);
					lnSeg.transformBy(ms2ps);
					dpHatchSP.draw(lnSeg);
				}
			}
			
			if( nCrossHatchSP && !bEndNegFound){
				Point3d arPtBdNeg[] = bd.intersectPoints(lnHatchNeg);
				if( arPtBdNeg.length() < 2 ){
					bEndNegFound = TRUE;
				}
				else{
					LineSeg lnSeg(arPtBdNeg[0], arPtBdNeg[arPtBdNeg.length() -1]);
					lnSeg.transformBy(ms2ps);
					dpHatchSP.draw(lnSeg);
				}
			}								
		
			lnHatchPos.transformBy(vTransform);
			lnHatchNeg.transformBy(vTransform);
		}
	}
	else if( arSBmNameSPo.find(bm.name()) != -1 ){
		Vector3d vHatchPos = bm.vecX().rotateBy(dAngleSPo, el.vecZ());
		Vector3d vHatchNeg = bm.vecX().rotateBy(-dAngleSPo, el.vecZ());
		Line lnHatchPos(ptC, vHatchPos);
		Line lnHatchNeg(ptC, vHatchNeg);
		Vector3d vTransform( bm.vecX() * dHatchSPo );
		
		int bEndPosFound = FALSE;
		int bEndNegFound = !nCrossHatchSPo;
		while( !(bEndPosFound && bEndNegFound) ){
			if( !bEndPosFound ){
				Point3d arPtBdPos[] = bd.intersectPoints(lnHatchPos);
				if( arPtBdPos.length() < 2 ){
					bEndPosFound = TRUE;
				}
				else{
					LineSeg lnSeg(arPtBdPos[0], arPtBdPos[arPtBdPos.length() -1]);
					lnSeg.transformBy(ms2ps);
					dpHatchSPo.draw(lnSeg);
				}
			}
			
			if( nCrossHatchSP && !bEndNegFound){
				Point3d arPtBdNeg[] = bd.intersectPoints(lnHatchNeg);
				if( arPtBdNeg.length() < 2 ){
					bEndNegFound = TRUE;
				}
				else{
					LineSeg lnSeg(arPtBdNeg[0], arPtBdNeg[arPtBdNeg.length() -1]);
					lnSeg.transformBy(ms2ps);
					dpHatchSPo.draw(lnSeg);
				}
			}								
		
			lnHatchPos.transformBy(vTransform);
			lnHatchNeg.transformBy(vTransform);
		}
		
		bEndPosFound = FALSE;
		bEndNegFound = !nCrossHatchSPo;
		vTransform = -vTransform;
		lnHatchPos = Line(ptC, vHatchPos);
		lnHatchPos.transformBy(vTransform);
		lnHatchNeg = Line(ptC, vHatchNeg);
		lnHatchNeg.transformBy(vTransform);
		while( !(bEndPosFound && bEndNegFound) ){
			if( !bEndPosFound ){
				Point3d arPtBdPos[] = bd.intersectPoints(lnHatchPos);
				if( arPtBdPos.length() < 2 ){
					bEndPosFound = TRUE;
				}
				else{
					LineSeg lnSeg(arPtBdPos[0], arPtBdPos[arPtBdPos.length() -1]);
					lnSeg.transformBy(ms2ps);
					dpHatchSPo.draw(lnSeg);
				}
			}
			
			if( nCrossHatchSP && !bEndNegFound){
				Point3d arPtBdNeg[] = bd.intersectPoints(lnHatchNeg);
				if( arPtBdNeg.length() < 2 ){
					bEndNegFound = TRUE;
				}
				else{
					LineSeg lnSeg(arPtBdNeg[0], arPtBdNeg[arPtBdNeg.length() -1]);
					lnSeg.transformBy(ms2ps);
					dpHatchSPo.draw(lnSeg);
				}
			}								
		
			lnHatchPos.transformBy(vTransform);
			lnHatchNeg.transformBy(vTransform);
		}
	}
	else{
		if( bm.type()== _kHeader ){
			double dAngle = atan(bm.dW()/bm.dL());
			if( bm.vecY().isParallelTo(el.vecZ()) ){
				dAngle = atan(bm.dH()/bm.dL());
			}
			Vector3d vCrossPos = bm.vecX().rotateBy(dAngle, el.vecZ());
			Vector3d vCrossNeg = bm.vecX().rotateBy(-dAngle, el.vecZ());
			Point3d arPtBdPos[] = bd.extremeVertices(vCrossPos);
			Point3d arPtBdNeg[] = bd.extremeVertices(vCrossNeg);
			
			if( arPtBdPos.length() > 1 ){
				LineSeg lnSeg(arPtBdPos[0], arPtBdPos[arPtBdPos.length() -1]);
				lnSeg.transformBy(ms2ps);
				dpCross.draw(lnSeg);
			}
			if( arPtBdNeg.length() > 1 ){
				LineSeg lnSeg(arPtBdNeg[0], arPtBdNeg[arPtBdNeg.length() -1]);
				lnSeg.transformBy(ms2ps);
				dpCross.draw(lnSeg);
			}
		}
	}
	
	int nIndex = arSBmNameForText.find(bm.name());
	if( nIndex != -1 ){
		if( _bOnInsert || _bOnViewportsSetInLayout ){
			Point3d ptTxt;
			Vector3d vBmY = el.vecZ().crossProduct(bm.vecX());
			if( el.vecX().dotProduct(vBmY) < -dEps || el.vecY().dotProduct(vBmY) < -dEps ){
				vBmY = -vBmY;
			}
			
			if( arNPosition[nIndex] == 0 ){//outside beam
				ptTxt = bm.ptCen() - vBmY * bm.dD(vBmY);
				for( int j=0; j<arPtTxtMS.length();j++ ){
					Point3d pt = arPtTxtMS[j];
					double dDist=abs(el.vecX().dotProduct(ptTxt - pt));
				
					if( dDist<U(50) ){
						ptTxt = bm.ptCen() + vBmY * bm.dD(vBmY);
					}
				}
				arPtTxtMS.append(ptTxt);
				
				ptTxt.transformBy(ms2ps);
				_PtG.append(ptTxt);
				_Beam.append(bm);
			}
			else if( arNPosition[nIndex] == 1 ){//inside beam
				ptTxt = bm.ptCen();
				ptTxt.transformBy(ms2ps);
				_PtG.append(ptTxt);
				_Beam.append(bm);
			}
			else{
				reportWarning("\nError in input array of tsl.");				
			}
		}
	}
}

for( int i=0;i<_PtG.length();i++){
	Beam bm = _Beam[i];
	
	String sLabel = bm.label();
	if( sLabel == "" ){
		sLabel = bm.name();
	}
	String sBmNr = " - "+bm.posnum();
	if( bm.posnum() == -1 ){
		sBmNr = "";
	}
	
	String sTxt = sLabel + " - " + bm.dW() + " x " +bm.dH() + " x " + bm.dL() + sBmNr;
	
	Vector3d vBmX = bm.vecX();
	Vector3d vBmY = el.vecZ().crossProduct(vBmX);
	if( el.vecX().dotProduct(vBmY) < -dEps || el.vecY().dotProduct(vBmY) < -dEps ){
		vBmY = -vBmY;
		vBmX = -vBmX;
	}
	vBmY = vBmY + vBmY;
	vBmX.transformBy(ms2ps);
	vBmY.transformBy(ms2ps);
	
	dpTxt.draw( sTxt, _PtG[i], vBmX, vBmY, 0, 0 );
}











#End
#BeginThumbnail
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
/"BBB@`HHHH`****`/__9
`

#End
