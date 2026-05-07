#Version 7
#BeginDescription











#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 6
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
* Revised: Anno Sportel 051213 (v1.01)
* Change: First revision
*
* Revised: Anno Sportel 060404 (v1.02)
* Change: Hatch module at once, instead of beam per beam.
*
* Revised: Anno Sportel 060517 (v1.03)
* Change: Change angle of hacth for every model.
*
* Revised: Anno Sportel 060517 (v1.04)
* Change: Add propety for linetype. (default value is: ByLayer)
*
* Revised: Anno Sportel 060523 (v1.05)
* Change: Transform bodies to ptOrg of plane (Problem with L-Shaped modules).
*
* Revised: Anno Sportel 060824 (v1.06)
* Change: Hatch the complete module.
*
*/

Unit (1,"mm");
double dEps = U(0.1);

String arSYesNo[] = {T("Yes"),T("No")};
int arNTrueFalse[] = {TRUE, FALSE};

PropDouble dHatch(0, U(30), T("Distance between hatch lines"));
PropDouble dAngle(1, 45, T("Angle of hatch lines"));
dAngle.setFormat(_kAngle);
dAngle.setReadOnly(TRUE);
//PropString sCrossHatch(0, arSYesNo, T("Cross hatch"),0);
int nCrossHatch = FALSE;//arNTrueFalse[ arSYesNo.find(sCrossHatch,0) ];
PropInt nColorHatch(0, 1, T("Color hatch"));

PropString sLineType(0, "ByLayer", T("Line type"));
//PropDouble dMinimumDistance(2,U(400),T("Minimum allowed distance between modules"));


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
//		dpDB.draw(bdGBm);
	}
}	
	
Beam arBm[] = el.beam();

Display dpHatch(nColorHatch);
dpHatch.lineType(sLineType);

Beam arBmModule[0];
String arSModuleName[0];

for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];
	if( bm.module() != "" ){
		arBmModule.append(bm);
		arSModuleName.append(bm.module());
		
		//Debug
//		dpHatch.textHeight(U(.5));
//		Point3d pBm = bm.ptCen();
//		Vector3d xBm = bm.vecX();
//		Vector3d yBm = bm.vecY();
//		pBm.transformBy(ms2ps);
//		xBm.transformBy(ms2ps);
//		yBm.transformBy(ms2ps);
//		dpHatch.draw( bm.module(), pBm, xBm, yBm, 0, 0 );	
	}
}

//Sort beams per module
Beam bmSort;
String sSort;
for(int s1=1;s1<arBmModule.length();s1++){
	int s11 = s1;
	for(int s2=s1-1;s2>=0;s2--){
		if( arSModuleName[s11] > arSModuleName[s2] ){
			sSort = arSModuleName[s2];		arSModuleName[s2] = arSModuleName[s11];	arSModuleName[s11] = sSort;
			bmSort = arBmModule[s2];		arBmModule[s2] = arBmModule[s11];			arBmModule[s11] = bmSort;

			s11=s2;
		}
	}
}

Body bdModule;
Plane pnModule( el.ptOrg() - el.vecZ() * 0.5 * el.dBeamWidth(), el.vecZ());
PlaneProfile ppModule(pnModule);
if( arSModuleName.length() == 0 || arSModuleName.length() != arBmModule.length() ){
	return;
}
String sCurrentModuleName = arSModuleName[0];

double arDHatch[0];
Point3d arPtMinModule[0];
Point3d arPtMaxModule[0];

Body arBdModule[0];
Point3d arPtModule[0];
for( int i=0;i<arBmModule.length();i++ ){
	Beam bm = arBmModule[i];
	String sModuleName = arSModuleName[i];

	Body bd = bm.realBody();//bd.vis(i);
	Vector3d vTransform = el.vecZ() * el.vecZ().dotProduct(pnModule.ptOrg() - bd.ptCen());
	bd.transformBy(vTransform);
	PlaneProfile ppBm = bd.getSlice(pnModule);
	//ppBm.vis(1);
	Point3d ptC = bm.ptCen();
	
	if( i == (arBmModule.length() - 1) ){
		if( sCurrentModuleName == sModuleName ){
			sCurrentModuleName = "LASTMODULE";
			ppModule.unionWith(ppBm);
			ppModule.vis(i);
		}
		else{
			arBmModule.append(bm);
			arSModuleName.append(bm.module());
		}
	}
	
	if( sModuleName != sCurrentModuleName ){
		ppModule.shrink(-U(1));//increase planeprofile with 1 mm
		ppModule.shrink(U(1));//decrease planeprofile with 1 mm
		PLine arPl[] = ppModule.allRings();
		int arBRingIsOpening[] = ppModule.ringIsOpening();
		for( int j=0;j<arPl.length();j++ ){
			if( arBRingIsOpening[j] )continue;
			
			bdModule.addPart( Body(arPl[j], el.vecZ()) );
			for( int k=0;k<arPl.length();k++ ){
				if( !arBRingIsOpening[k] )continue;
				
				bdModule.subPart( Body(arPl[k], el.vecZ()) );
			}
		}
		arBdModule.append(bdModule);
		arPtModule.append(bdModule.ptCen());
		
		ppModule = PlaneProfile(pnModule);
		bdModule = Body();
	}
	ppModule.unionWith(ppBm);
	//	ppModule.vis(i);
	sCurrentModuleName = sModuleName;
}

//sort modules.
Body bdSort;
Point3d ptSort;
for(int s1=1;s1<arBdModule.length();s1++){
	int s11 = s1;
	for(int s2=s1-1;s2>=0;s2--){
		if( el.vecX().dotProduct(arPtModule[s11] - el.ptOrg()) < el.vecX().dotProduct(arPtModule[s2] - el.ptOrg()) ){
			ptSort = arPtModule[s2];			arPtModule[s2] = arPtModule[s11];			arPtModule[s11] = ptSort;
			bdSort = arBdModule[s2];			arBdModule[s2] = arBdModule[s11];			arBdModule[s11] = bdSort;

			s11=s2;
		}
	}
}


for( int i=0;i<arBdModule.length();i++ ){
	dAngle = -dAngle;
	Body bdModule = arBdModule[i];
	bdModule.vis(i);
//	dpHatch.color(arDHatch.length() + 1);
//	Body bdModulePS = bdModule;
//	bdModulePS.transformBy(ms2ps);
//	dpHatch.draw(bdModulePS);
	Point3d ptC = bdModule.ptCen();

	//Determine the ptMin and Max of this module
	double dHatchThisModule = dHatch;
	Point3d ptMinXThisModule;
	Point3d ptMaxXThisModule;
	double dMinXThisModule;
	double dMaxXThisModule;
	int bMinMaxXThisModuleSet = FALSE;
	Point3d ptMinYThisModule;
	Point3d ptMaxYThisModule;
	double dMinYThisModule;
	double dMaxYThisModule;
	int bMinMaxYThisModuleSet = FALSE;
	Point3d arPtThisModule[] = bdModule.allVertices();
	for( int j=0;j<arPtThisModule.length();j++ ){
		Point3d pt = arPtThisModule[j];
		double dDistX = el.vecX().dotProduct(pt - el.ptOrg());
			
		if( !bMinMaxXThisModuleSet ){
			dMinXThisModule = dDistX;
			dMaxXThisModule = dDistX;
			bMinMaxXThisModuleSet = TRUE;
		}
		else{
			if( (dMinXThisModule - dDistX) > dEps ){
				dMinXThisModule = dDistX;
			}
			if( (dDistX - dMaxXThisModule) > dEps ){
				dMaxXThisModule = dDistX;
			}
		}
		double dDistY = el.vecY().dotProduct(pt - el.ptOrg());
			
		if( !bMinMaxYThisModuleSet ){
			dMinYThisModule = dDistY;
			dMaxYThisModule = dDistY;
			bMinMaxYThisModuleSet = TRUE;
		}
		else{
			if( (dMinYThisModule - dDistY) > dEps ){
				dMinYThisModule = dDistY;
			}
			if( (dDistY - dMaxYThisModule) > dEps ){
				dMaxYThisModule = dDistY;
			}
		}

	}
	ptMinXThisModule = el.ptOrg() + el.vecX() * dMinXThisModule;
	ptMaxXThisModule = el.ptOrg() + el.vecX() * dMaxXThisModule;
	
	ptMinYThisModule = el.ptOrg() + el.vecY() * dMinYThisModule;
	ptMaxYThisModule = el.ptOrg() + el.vecY() * dMaxYThisModule;

	//Verwijder dit gedeelte om de oude situatie te herstellen
	//***
	double dWidthThisModule = dMaxXThisModule - dMinXThisModule;
	double dHeightThisModule = dMaxYThisModule - dMinYThisModule;
	
	Point3d ptMiddle = el.ptOrg() + el.vecX() * (dMaxXThisModule - .5 * dWidthThisModule) + el.vecY() * (dMaxYThisModule - .5 * dHeightThisModule) + el.vecZ() * el.vecZ().dotProduct(ptC - el.ptOrg());;
	
	Body bdCompleteModule(ptMiddle, el.vecX(), el.vecY(), el.vecZ(), dWidthThisModule, dHeightThisModule, U(1));
	bdModule.addPart(bdCompleteModule);
	bdModule.vis(i+1);
	//***
	//Verwijder dit gedeelte om de oude situatie te herstellen

	arPtMinModule.append(ptMinXThisModule);
	arPtMaxModule.append(ptMaxXThisModule);
	arDHatch.append(dHatchThisModule);
	Vector3d vHatchPos = el.vecX().rotateBy(dAngle, el.vecZ());
	Vector3d vHatchNeg = el.vecX().rotateBy(-dAngle, el.vecZ());
	Line lnHatchPos(ptC, vHatchPos);
	Line lnHatchNeg(ptC, vHatchNeg);
	Vector3d vTransform( el.vecY() * dHatchThisModule );
	
	int bEndPosFound = FALSE;
	int bEndNegFound = !nCrossHatch;
//	while(FALSE){
	while( !(bEndPosFound && bEndNegFound) ){
		if( !bEndPosFound ){
			Point3d arPtBdPos[] = bdModule.intersectPoints(lnHatchPos);
			Point3d arPtTmp[0];
//			for( int j=0;j<(arPtBdPos.length() - 1);j=j+2 ){
//				Point3d p0 = arPtBdPos[j];
//				Point3d p1 = arPtBdPos[j+1];
//				p0.transformBy(ms2ps);
//				p1.transformBy(ms2ps);
//				p0.vis(j);
//				p1.vis(j);
//				
//				arPtTmp.append(arPtBdPos[j]);
//				if( j<(arPtBdPos.length() - 3) ){
//					if( abs(vHatchPos.dotProduct(arPtBdPos[j+1] - arPtBdPos[j+2])) < 1 ){
//						arPtTmp.append(arPtBdPos[j+3]);
//						j=j+2;
//					}
//					else{
//						arPtTmp.append(arPtBdPos[j+1]);
//					}
//				}
//			}
//			arPtBdPos = arPtTmp;

			if( arPtBdPos.length() < 2 ){
				bEndPosFound = TRUE;
			}
			else{
				for( int j=0;j<(arPtBdPos.length() - 1);j=j+2 ){
					Point3d ptFrom = arPtBdPos[j];
					Point3d ptTo = arPtBdPos[j+1];
				
					LineSeg lnSeg(ptFrom, ptTo);
					lnSeg.transformBy(ms2ps);
					dpHatch.draw(lnSeg);
				}
			}
		}
			
		if( nCrossHatch && !bEndNegFound){
			Point3d arPtBdNeg[] = bdModule.intersectPoints(lnHatchNeg);
//			Point3d arPtTmp[0];
//			for( int j=0;j<(arPtBdNeg.length() - 1);j=j+2 ){
//				arPtTmp.append(arPtBdNeg[j]);
//				if( j<(arPtBdNeg.length() - 3) ){
//					if( abs(vHatchNeg.dotProduct(arPtBdNeg[j+1] - arPtBdNeg[j+2])) < 1 ){
//						arPtTmp.append(arPtBdNeg[j+3]);
//						j=j+2;
//					}
//					else{
//						arPtTmp.append(arPtBdNeg[j+1]);
//					}
//				}
//			}
//			arPtBdNeg = arPtTmp;
			
			if( arPtBdNeg.length() < 2 ){
				bEndNegFound = TRUE;
			}
			else{
				for( int j=0;j<(arPtBdNeg.length() - 1);j=j+2 ){
					Point3d ptFrom = arPtBdNeg[j];
					Point3d ptTo = arPtBdNeg[j+1];
					
					LineSeg lnSeg(ptFrom, ptTo);
					lnSeg.transformBy(ms2ps);
					dpHatch.draw(lnSeg);
				}
			}
		}								
		
		lnHatchPos.transformBy(vTransform);
		lnHatchNeg.transformBy(vTransform);
	}
		
	bEndPosFound = FALSE;
	bEndNegFound = !nCrossHatch;
	vTransform = -vTransform;
	lnHatchPos = Line(ptC, vHatchPos);
	lnHatchPos.transformBy(vTransform);
	lnHatchNeg = Line(ptC, vHatchNeg);
	lnHatchNeg.transformBy(vTransform);
//	while(FALSE){
	while( !(bEndPosFound && bEndNegFound) ){
		if( !bEndPosFound ){
			Point3d arPtBdPos[] = bdModule.intersectPoints(lnHatchPos);
			if( arPtBdPos.length() < 2 ){
				bEndPosFound = TRUE;
			}
			else{
				for( int j=0;j<(arPtBdPos.length() - 1);j=j+2 ){
					Point3d ptFrom = arPtBdPos[j];
					Point3d ptTo = arPtBdPos[j+1];
					
					if( j<=(arPtBdPos.length() - 3) ){
						Point3d ptNext2ptTo = arPtBdPos[j+2];
						if( abs(vHatchPos.dotProduct(ptNext2ptTo - ptTo)) < 1 ){
							ptTo = arPtBdPos[j+3];
							j=j+2;
						}
					}					
					LineSeg lnSeg(ptFrom, ptTo);
					lnSeg.transformBy(ms2ps);
					dpHatch.draw(lnSeg);
				}
			}
		}
		
		if( nCrossHatch && !bEndNegFound){
			Point3d arPtBdNeg[] = bdModule.intersectPoints(lnHatchNeg);
			if( arPtBdNeg.length() < 2 ){
				bEndNegFound = TRUE;
			}
			else{
				for( int j=0;j<(arPtBdNeg.length() - 1);j=j+2 ){
					Point3d ptFrom = arPtBdNeg[j];
					Point3d ptTo = arPtBdNeg[j+1];

					if( j<=(arPtBdNeg.length() - 3) ){
						Point3d ptNext2ptTo = arPtBdNeg[j+2];
						if( abs(vHatchNeg.dotProduct(ptNext2ptTo - ptTo)) < 1 ){
							ptTo = arPtBdNeg[j+3];
							j=j+2;
						}
					}
					
					LineSeg lnSeg(ptFrom, ptTo);
					lnSeg.transformBy(ms2ps);
					dpHatch.draw(lnSeg);
				}
			}
		}								
		
		lnHatchPos.transformBy(vTransform);
		lnHatchNeg.transformBy(vTransform);
	}
}
















#End
#BeginThumbnail




#End
