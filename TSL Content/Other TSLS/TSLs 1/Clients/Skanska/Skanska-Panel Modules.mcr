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




double dEps = U(0.01,"mm");
//--------------------------------------
//               Properties
//Number of pieces next to opening
PropInt nNrOfPiecesLeftOfOpening(0, 2, T("Number of pieces left of opening"));
PropInt nNrOfPiecesRightOfOpening(1, 2, T("Number of pieces right of opening"));

//Max number of pieces
PropInt nMaximumNrOfPiecesInAModule(2, 15, T("Maximum number of pieces in a module"));

//--------------------------------------
//                 Insert
if( _bOnInsert ){
	if( insertCycleCount()>1 ){eraseInstance(); return;}
	
	PrEntity ssE(T("\nSelect a set of elements"),Element());
	
	if( ssE.go() ){
		_Element.append(ssE.elementSet());
	}
	showDialogOnce("|_Default|");
	return;
}


if( _Element.length() == 0 ){
	eraseInstance();
	return;
}

for( int e=0;e<_Element.length();e++ ){
	Element el = _Element[e];
	CoordSys csEl = el.coordSys();
	Vector3d vx = csEl.vecX();
	Vector3d vy = csEl.vecY();
	Vector3d vz = csEl.vecZ();
	
	//Lines
	Line lnX(el.ptOrg(), vx);
	Line lnY(el.ptOrg(), vy);
	
	//Sheets
	Sheet arSh[] = el.sheet();
	Sheet arShZn03[0];
	Sheet arShZn04[0];
	Sheet arShZn05[0];
	
	//Opening
	Opening arOp[] = el.opening();
	
	for( int i=0;i<arSh.length();i++ ){
		Sheet sh = arSh[i];
		
		//Remove sheets from existing modules
		sh.setModule("");
//		sh.setColor(1);
		
		if( sh.myZoneIndex() == 3 ){
			arShZn03.append(sh);
		}
		else if( sh.myZoneIndex() == 4 ){
			arShZn04.append(sh);
		}
		else if( sh.myZoneIndex() == 5 ){
			arShZn05.append(sh);
		}
	}
	
	//order sheets of zone 4
	Sheet shSort;
	for(int s1=1;s1<arShZn04.length();s1++){
		int s11 = s1;
		for(int s2=s1-1;s2>=0;s2--){
			int bSort = (vx.dotProduct(arShZn04[s11].ptCen() - arShZn04[s2].ptCen()) < 0);

			if( bSort ){
				shSort = arShZn04[s2];		arShZn04[s2] = arShZn04[s11];			arShZn04[s11] = shSort;
			
				s11=s2;
			}
		}	
	}
	
	Point3d arPtModuleMin[0];
	Point3d arPtModuleMax[0];
	int arNStartIndex[0];
	int arNEndIndex[0];
	arNStartIndex.append(0);
	for( int i=0;i<arOp.length();i++ ){
		Opening op = arOp[i];
		
		PLine plOp = op.plShape();
		Point3d arPtOp[] = plOp.vertexPoints(TRUE);
		
		//Find left and right point of opening.
		//X
		Point3d arPtOpX[] = lnX.orderPoints(arPtOp);
		//Y
		Point3d arPtOpY[] = lnY.orderPoints(arPtOp);
		//Check length
		if( arPtOpX.length() < 2 || arPtOpY.length() < 2){
			return;
		}
		//TopLeft
		Point3d ptOpTL = arPtOpX[0] + vy * vy.dotProduct(arPtOpY[arPtOpY.length() - 1] - arPtOpX[0]);
		//Bottom Left
		Point3d ptOpBL = arPtOpX[0] + vy * vy.dotProduct(arPtOpY[0] - arPtOpX[0]);
		//Bottom Right
		Point3d ptOpBR = arPtOpX[arPtOpX.length() - 1] + vy * vy.dotProduct(arPtOpY[0] - arPtOpX[arPtOpX.length() - 1]);
		//Top Right
		Point3d ptOpTR = arPtOpX[arPtOpX.length() - 1] + vy * vy.dotProduct(arPtOpY[arPtOpY.length() - 1] - arPtOpX[arPtOpX.length() - 1]);
		//Center point
		Point3d ptOpC;
		for( int j=0;j<arPtOp.length();j++ ){
			ptOpC += arPtOp[j];
		}
		ptOpC = ptOpC/arPtOp.length();

		Body bdOp(plOp, vz * U(500));
		int nIndexStart = -1;
		for( int j=0;j<arShZn04.length();j++ ){
			Sheet sh = arShZn04[j];
				
			Point3d ptSh = sh.ptCen() + vx * .5 * sh.realBody().lengthInDirection(vx);

			if( vx.dotProduct(ptOpTL - ptSh) < 0 ){
				//starting point found
				nIndexStart = j;
				if( j>1 ){
					nIndexStart = j - (nNrOfPiecesLeftOfOpening - 1);
				}
				break;		
			}
		}
		int nIndexEnd = -1;
		for( int j=(arShZn04.length()-1);j>-1;j-- ){
			Sheet sh = arShZn04[j];

			Point3d ptSh = sh.ptCen() - vx * .5 * sh.realBody().lengthInDirection(vx);

			if( vx.dotProduct(ptOpTR - ptSh) > 0 ){
				//starting point found
				nIndexEnd = j;
				if( j<(arShZn04.length()-1) ){
					nIndexEnd = j + (nNrOfPiecesRightOfOpening - 1);
				}
				break;		
			}
		}
		
		if( nIndexStart == -1 || nIndexEnd == -1 ){
			continue;
		}
		
		String sModuleName = "-1";
		Point3d ptModuleMin;
		Point3d ptModuleMax;
		int bPtModuelMinSet = FALSE;
		int bPtModuelMaxSet = FALSE;
		for( int j=nIndexStart;j<=nIndexEnd;j++ ){
			Sheet sh = arShZn04[j];
			
			//Set min and max of module.
			if( j==nIndexStart ){
				ptModuleMin = sh.ptCen() - vx * .5 * sh.realBody().lengthInDirection(vx);
				arPtModuleMin.append(ptModuleMin);
				bPtModuelMinSet = TRUE;
			}
			if( j==nIndexEnd ){
				ptModuleMax = sh.ptCen() + vx * .5 * sh.realBody().lengthInDirection(vx);
				arPtModuleMax.append(ptModuleMax);
				bPtModuelMaxSet = TRUE;
			}
			
			if( sModuleName == "-1"){
				sModuleName = sh.handle();
			}
			sh.setModule(sModuleName);
//			sh.setColor(3);
			sh.realBody().vis(j);
		}
		
		
		for( int j=0;j<arShZn05.length();j++ ){
			Sheet sh = arShZn05[j];
			
			Point3d ptSh = sh.ptCen();
			if( (vx.dotProduct(ptSh - ptModuleMin) * vx.dotProduct(ptSh - ptModuleMax)) < 0 ){
				//Part of module
//				sh.setColor(4);
				sh.setModule(sModuleName);
			}
		}
		arNEndIndex.append(nIndexStart - 1);
		arNStartIndex.append(nIndexEnd + 1);
	}
	arNEndIndex.append(arShZn04.length()-1);
	
	for( int i=0;i<arNStartIndex.length();i++ ){
		int nIndexStart = arNStartIndex[i];
		int nIndexEnd = nIndexStart + nMaximumNrOfPiecesInAModule - 1;
				
		int bValidModule = TRUE;
		while( bValidModule ){
			if( nIndexEnd > arNEndIndex[i] ){
				nIndexEnd = arNEndIndex[i];
				bValidModule = FALSE;
			}
			
			String sModuleName = "-1";
			Point3d ptModuleMin;
			Point3d ptModuleMax;
			int bPtModuelMinSet = FALSE;
			int bPtModuelMaxSet = FALSE;	
			for( int j=nIndexStart;j<=nIndexEnd;j++ ){
				Sheet sh = arShZn04[j];
				
				//Set min and max of module.
				if( j==nIndexStart ){
					ptModuleMin = sh.ptCen() - vx * .5 * sh.realBody().lengthInDirection(vx);
					arPtModuleMin.append(ptModuleMin);
					bPtModuelMinSet = TRUE;
				}
				if( j==nIndexEnd ){
					ptModuleMax = sh.ptCen() + vx * .5 * sh.realBody().lengthInDirection(vx);
					arPtModuleMax.append(ptModuleMax);
					bPtModuelMaxSet = TRUE;
				}
				
				if( sModuleName == "-1"){
					sModuleName = sh.handle();
				}
				sh.setModule(sModuleName);
//				sh.setColor(3);
				sh.realBody().vis(j);
			}
			
			for( int j=0;j<arShZn05.length();j++ ){
				Sheet sh = arShZn05[j];
				
				Point3d ptSh = sh.ptCen();
				if( (vx.dotProduct(ptSh - ptModuleMin) * vx.dotProduct(ptSh - ptModuleMax)) < 0 ){
					//Part of module
//					sh.setColor(4);
					sh.setModule(sModuleName);
				}
			}
			
			nIndexStart = nIndexEnd + 1;
			nIndexEnd = nIndexStart + nMaximumNrOfPiecesInAModule - 1;
		}
	}
	arPtModuleMin = lnX.orderPoints(arPtModuleMin);
	arPtModuleMax = lnX.orderPoints(arPtModuleMax);
	
	for( int i=1;i<arPtModuleMin.length();i++ ){
		Point3d ptModuleMin = arPtModuleMin[i]; //Min of this module
		Point3d ptModuleMax = arPtModuleMax[i-1]; //Max of previous module
		
		Point3d ptSplit = (ptModuleMax + ptModuleMin)/2;
		
		for( int j=0;j<arShZn03.length();j++ ){
			Sheet sh = arShZn03[j];
			
			sh.dbSplit(Plane(ptSplit, vx),0);
		}
	}
}



eraseInstance();

#End
#BeginThumbnail


#End
