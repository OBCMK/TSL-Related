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
double dEps = U(0.001);

if( _bOnInsert ){
	_Element.append(getElement(T("Select an element")));
	return;
}

if( _Element.length()==0 ){eraseInstance(); return;}

ElementWallSF el = (ElementWallSF)_Element[0];
if( !el.bIsValid() )return;

_Pt0 = el.ptOrg();

CoordSys csEl = el.coordSys();
Vector3d vx = csEl.vecX();
Vector3d vy = csEl.vecY();
Vector3d vz = csEl.vecZ();

Display dp(1);

//Debug - Preview zones that are important for this tsl.
if( _bOnDebug ){
	int arNValidZones[] = {0,-1};
	GenBeam arGBm[] = el.genBeam();
	Display dp(-1);
	for( int i=0;i<arGBm.length();i++ ){
		GenBeam gBm = arGBm[i];
		if( arNValidZones.find(gBm.myZoneIndex()) != -1 ){
			dp.color(gBm.color());
			dp.draw(gBm.realBody());
		}
	}
}

//Line to sort the points allong.
Line lnX(el.ptOrg(),vx);

//List of beams.
Beam arBm[] = el.beam();
if( arBm.length() == 0 )return;
//List of Jacks and a list of studs
Beam arBmJack[0];
int arNJackTypes[] = {
	_kSFJackOverOpenig,
	_kSFJackUnderOpening
};
Beam arBmStud[0];
int arNStudTypes[] = {
	_kStud
};
for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];
	
	if( arNJackTypes.find(bm.type()) != -1 ){
		arBmJack.append(bm);
	}
	if( arNStudTypes.find(bm.type()) != -1 ){
		arBmStud.append(bm);
	}
}

//List of sheeting
Sheet arSh[] = el.sheet();
//List of internal sheeting
Sheet arShZn06[0];
for( int i=0;i<arSh.length();i++ ){
	Sheet sh = arSh[i];
	
	if( sh.myZoneIndex() == -1 ){
		arShZn06.append(sh);
	}
}

//List of arrays to store the module information in.
String arSModuleName[0];
Body arBdModule[0];
Point3d arPtModuleLeft[0];
Point3d arPtModuleRight[0];
double arDModuleWidth[0];
int arBModuleIsOpening[0];

//Create bodies of modules and put them in an array
for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];
	String sModuleName = bm.module();
	
	if( sModuleName == "" )continue;
	
	Body bdBm = bm.envelopeBody();
	
	int nModuleIndex = arSModuleName.find(sModuleName);
	if( nModuleIndex != -1 ){
		arBdModule[nModuleIndex].addPart(bdBm);
	}
	else{
		arSModuleName.append(sModuleName);
		arBdModule.append(bdBm);
	}	
}

//Store left and right points of the modules in an array. Calculate the width from it and put that in an array too.
for( int i=0;i<arBdModule.length();i++ ){
	Point3d arPtBd[] = arBdModule[i].allVertices();
	
	arPtBd = lnX.orderPoints(arPtBd);
	
	if( arPtBd.length() < 2 ){
		eraseInstance();
		return;
	}
	
	arPtModuleLeft.append(arPtBd[0]);
	arPtModuleRight.append(arPtBd[arPtBd.length() - 1]);
	
	arDModuleWidth.append( abs(vx.dotProduct(arPtBd[0] - arPtBd[arPtBd.length() - 1])) );
}

//Sort Modules
String sSort;
Body bdSort;
Point3d ptSort;
double dSort;
for(int s1=1;s1<arSModuleName.length();s1++){
	int s11 = s1;
	for(int s2=s1-1;s2>=0;s2--){
		if( vx.dotProduct(arPtModuleLeft[s2] - arPtModuleLeft[s1]) < 0 ){
			sSort = arSModuleName[s2];		arSModuleName[s2] = arSModuleName[s11];		arSModuleName[s11] = sSort;
			bdSort = arBdModule[s2];			arBdModule[s2] = arBdModule[s11];				arBdModule[s11] = bdSort;
			ptSort = arPtModuleLeft[s2];		arPtModuleLeft[s2] = arPtModuleLeft[s11];			arPtModuleLeft[s11] = ptSort;
			ptSort = arPtModuleRight[s2];		arPtModuleRight[s2] = arPtModuleRight[s11];		arPtModuleRight[s11] = ptSort;
			dSort = arDModuleWidth[s2];		arDModuleWidth[s2] = arDModuleWidth[s11];		arDModuleWidth[s11] = dSort;
			
			s11=s2;
		}
	}
}


//Put center points of the openings in an array 
Opening arOp[] = el.opening();
Point3d arPtOp[0];
for( int i=0;i<arOp.length();i++ ){
	Opening op = arOp[i];
	
	Body bdOp(op.plShape(), vz);
	arPtOp.append(bdOp.ptCen());
}

//Check if module is an opening
for( int i=0;i<arPtModuleLeft.length();i++ ){
	Point3d ptModuleLeft = arPtModuleLeft[i];
	Point3d ptModuleRight = arPtModuleRight[i];
		
	int bModuleIsOpening = FALSE;
	for( int j=0;j<arPtOp.length();j++ ){
		Point3d ptOp = arPtOp[j];
		
		if( (vx.dotProduct(ptOp - ptModuleLeft) * vx.dotProduct(ptOp - ptModuleRight)) < 0 ){
			bModuleIsOpening = TRUE;
			break;
		}
	}
	
	arBModuleIsOpening.append(bModuleIsOpening);
}

//Split above the openings
for( int i=0;i<arBModuleIsOpening.length();i++ ){
	int bModuleIsOpening = arBModuleIsOpening[i];
	double dModuleWidth = arDModuleWidth[i];
	Point3d ptSplit = arPtModuleLeft[i] + vx * .5 * dModuleWidth;
	
	//Check if it is an opening
	if( !bModuleIsOpening )continue;
	
	if( (dModuleWidth - U(1200)) > dEps ){
		int nTimesGrid = int(dModuleWidth/U(600));
		if( dModuleWidth/U(600) - int(dModuleWidth/U(600)) > dEps ){
			nTimesGrid++;
		}
		double dModuleWidthOnGrid = nTimesGrid * U(600);
		
		Point3d ptSplitLeft = ptSplit - vx * (.5 * dModuleWidthOnGrid - U(600));
		Point3d ptSplitRight = ptSplit + vx * (.5 * dModuleWidthOnGrid - U(600));
				
		for( int j=0;j<arBmJack.length();j++ ){
			Beam bmJack = arBmJack[j];
			
			double dDistToPtSplit = vx.dotProduct(ptSplit - bmJack.ptCen());
			if( abs(dDistToPtSplit) < dEps ){
				bmJack.transformBy(vx * vx.dotProduct(ptSplitLeft - ptSplit));
				Beam bmNewJack = bmJack.dbCopy();
				bmNewJack.transformBy(vx * vx.dotProduct(ptSplitRight - ptSplitLeft));
			}			
		}
		
		for( int j=0;j<arShZn06.length();j++ ){
			Sheet shZn06 = arShZn06[j];
			
			Body bdShZn06 = shZn06.realBody();
			Point3d ptShMinX = bdShZn06.ptCen() - vx * .5 * bdShZn06.lengthInDirection(vx);
			Point3d ptShMaxX = bdShZn06.ptCen() + vx * .5 * bdShZn06.lengthInDirection(vx);
			
			if( (vx.dotProduct(ptSplitLeft - ptShMinX) * vx.dotProduct(ptSplitLeft - ptShMaxX)) < 0 ){
				Sheet arShSplitted[] = shZn06.dbSplit(Plane(ptSplitLeft, -vx), 0);
				arShZn06.append(arShSplitted);
				
				//Check new sizes.
				Sheet shOriginal = shZn06;
				Sheet shNew = arShZn06[0];
				
				Body bdShOriginal = shOriginal.realBody();
				double dDShOriginalX = bdShOriginal.lengthInDirection(vx);
				if( (dDShOriginalX - U(1200)) > dEps ){
					Point3d ptShMaxX = bdShOriginal.ptCen() + vx * .5 * dDShOriginalX;
					Point3d ptSplit = ptShMaxX - vx * U(1200);
					
					int bValidSplitLocation = FALSE;
					for( int k=0;k<arBmStud.length();k++ ){
						Beam bmStud = arBmStud[k];
						double dDistToPtSplit = vx.dotProduct(ptSplit - bmStud.ptCen());
						if( abs(dDistToPtSplit) < dEps ){
							bValidSplitLocation = TRUE;
						}
					}
					
					if( !bValidSplitLocation ){
						if( i>0 ){
							ptSplit = (arPtModuleRight[i-1] + arPtModuleLeft[i])/2;
							bValidSplitLocation = TRUE;
						}
					}

					if( bValidSplitLocation ){
						Sheet arShSplitted[] = shOriginal.dbSplit(Plane(ptSplit, -vx), 0);
						arShZn06.append(arShSplitted);
					}
				}
				
				Body bdShNew = shNew.realBody();
				double dDShNewX = bdShNew.lengthInDirection(vx);
				if( (dDShNewX - U(1200)) > dEps ){
					Point3d ptShMinX = bdShNew.ptCen() - vx * .5 * dDShNewX;
					Point3d ptSplit = ptShMinX + vx * U(1200);
					
					int bValidSplitLocation = FALSE;
					for( int k=0;k<arBmStud.length();k++ ){
						Beam bmStud = arBmStud[k];
						double dDistToPtSplit = vx.dotProduct(ptSplit - bmStud.ptCen());
						if( abs(dDistToPtSplit) < dEps ){
							bValidSplitLocation = TRUE;
						}
					}
					
					if( !bValidSplitLocation ){
						if( i<arBModuleIsOpening.length() ){
							ptSplit = (arPtModuleRight[i] + arPtModuleLeft[i+1])/2;
							bValidSplitLocation = TRUE;
						}
					}

					if( bValidSplitLocation ){
						Sheet arShSplitted[] = shNew.dbSplit(Plane(ptSplit, -vx), 0);
						arShZn06.append(arShSplitted);
					}
				}
			}
			if( (vx.dotProduct(ptSplitRight - ptShMinX) * vx.dotProduct(ptSplitRight - ptShMaxX)) < 0 ){
				Sheet arShSplitted[] = shZn06.dbSplit(Plane(ptSplitRight, -vx), 0);
				arShZn06.append(arShSplitted);
			}
		}
		
	}
	else{
		for( int j=0;j<arShZn06.length();j++ ){
			Sheet shZn06 = arShZn06[j];
			
			Body bdShZn06 = shZn06.realBody();
			Point3d ptShMinX = bdShZn06.ptCen() - vx * .5 * bdShZn06.lengthInDirection(vx);
			Point3d ptShMaxX = bdShZn06.ptCen() + vx * .5 * bdShZn06.lengthInDirection(vx);
			
			if( (vx.dotProduct(ptSplit - ptShMinX) * vx.dotProduct(ptSplit - ptShMaxX)) < 0 ){
				Sheet arShSplitted[] = shZn06.dbSplit(Plane(ptSplit, -vx), 0);
				arShZn06.append(arShSplitted);
			}
		}
	}
}

for( int i=0;i<arShZn06.length();i++ ){
	Sheet shZn06 = arShZn06[i];
	Body bdShZn06 = shZn06.envelopeBody();
	double dDShX = bdShZn06.lengthInDirection(vx);
	double dDShY = bdShZn06.lengthInDirection(vy);

	if( (dDShX - U(1200)) > dEps ){
		Point3d ptShMinX = bdShZn06.ptCen() - vx * .5 * dDShX;
		Point3d ptShMaxX = bdShZn06.ptCen() + vx * .5 * dDShX;

		Sheet arShSplitted[] = shZn06.dbSplit(Plane(ptShMinX + vx * U(1200), -vx), 0);
		arShZn06.append(arShSplitted);
	}
}

eraseInstance();
#End
#BeginThumbnail

#End
