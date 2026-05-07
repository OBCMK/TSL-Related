#Version 7
#BeginDescription
Deze tsl zorgt voor de herverdeling van de platen en stijlen bij een recht op recht aansluiting in de multiwall.

		--------------------------------------------------------------------------------
			Version: 	1.1
			Date: 	25.10.2007
			Author: 	as@hsb-cad.com
		--------------------------------------------------------------------------------


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------
*  Copyright (C) 2007 by
*  hsbSOFT N.V.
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
* Modified by: Anno Sportel (as@hsb-cad.com)
* date: 19.10.2007
* version 1.0: First revision
* date: 25.10.2007
* version 1.1: Correct error. When last stud is found --> bEndOfWallReached = TRUE; was not there
*				Remove from dwg when nothing was done
*				Apply green gipsum when there is intersection with one of the original green gipsum sheets
*
*/

double dEps = Unit(.1,"mm");

double dWZn02 = U(1200);
double dCentreSpacingStuds = U(400);

double dWStud = U(38);
double dHStud = U(89);

if( _bOnInsert ){
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	PrEntity ssE(T("Selecteer een of meerdere multiwalls"), ElementMulti());
	if( ssE.go() ){
		Entity arEnt[] = ssE.set();
		for( int i=0;i<arEnt.length();i++ ){
			Entity ent = arEnt[i];
			ElementMulti elMW = (ElementMulti)ent;
			
			if( elMW.bIsValid() ){
				_Element.append(elMW);
			}
		}
	}
	
	String sScriptName = scriptName();
	Vector3d vUcsX = _XU;
	Vector3d vUcsY = _YU;
	
	int nArPropInt[0];
	double dArPropDouble[0];
	String sArPropString[0];
	
	Point3d ptAr[0];
	GenBeam gBmAr[0];
	Element elAr[0];

	for( int e=0;e<_Element.length();e++ ){
		elAr.setLength(0);
		elAr.append(_Element[e]);
		
		TslInst thisTsl;
		thisTsl.dbCreate(sScriptName, vUcsX, vUcsY, gBmAr, elAr, ptAr, nArPropInt, dArPropDouble, sArPropString);
	}

	eraseInstance();
	return;
}

if( _Element.length() == 0 ){
	reportNotice("No element selected!");
	eraseInstance();
	return;
}

String sApplyRedistribution = T("Herverdeling toepassen");  	
addRecalcTrigger( _kContext, sApplyRedistribution );	

Element el = _Element[0];

ElementMulti elMW = (ElementMulti)el;
if( !elMW.bIsValid() ){
	reportNotice("MultiWall is not valid!");
	eraseInstance();
	return;
}

LineSeg lnMW = elMW.segmentMinMax();
Point3d ptMWStart = lnMW.ptStart();
Point3d ptMWEnd = lnMW.ptEnd();

CoordSys csElMW = elMW.coordSys();
Vector3d vx = csElMW.vecX();
Vector3d vy = csElMW.vecY();
Vector3d vz = csElMW.vecZ();

_Pt0 = csElMW.ptOrg();

vx.vis(_Pt0, 1);
vy.vis(_Pt0, 3);
vz.vis(_Pt0, 150);

//Display
Display dp(-1);
dp.textHeight(U(15));

//Tsl attributes used to integrate timbers (Groothuis Werkbouw BV)
String strScriptName = "GH-IntegrateStuds-Cut"; // name of the script that is inserted by this tsl.
Vector3d vecUcsX(1,0,0);
Vector3d vecUcsY(0,1,0);
Beam lstBeams[0];
Element lstElements[0];
Point3d lstPoints[0];
int lstPropInt[0];
double lstPropDouble[0];
String lstPropString[0];

Beam arBm[] = elMW.beam();
Beam arBmFiltered[0];
int arNInvalidTypes[] = {
	_kSFJackOverOpening,
	_kSFJackUnderOpening
};
for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];
	if( arNInvalidTypes.find(bm.type()) == -1 ){
		arBmFiltered.append(bm);
	}
}

Beam arBmSorted[] = vx.filterBeamsPerpendicularSort(arBmFiltered);

Sheet arShZn02[] = elMW.sheet(2);
Sheet arShZn07[] = elMW.sheet(-2);
Point3d arPtZn02[0];
double dLZn02;
double dTZn02;
for( int i=0;i<arShZn02.length();i++ ){
	Sheet shZn02 = arShZn02[i];
	double dLThisSh = shZn02.solidLength();
	double dTThisSh = shZn02.dH();

	arPtZn02.append(shZn02.ptCen() - vx * .5 * shZn02.solidWidth());
		
	if( dLThisSh > dLZn02 ){
		dLZn02 = dLThisSh;
	}
	if( dTThisSh > dTZn02 ){
		dTZn02 = dTThisSh;
	}
}
Line lnX(_Pt0, vx);
arPtZn02 = lnX.orderPoints(arPtZn02);

int bEndOfWallReached = FALSE;
int nIndexLastDitributionEnded = 0;
while( !bEndOfWallReached ){
	//Start redistribution
	Point3d ptStartRedistribution;
	int bPtStartRedistributionFound = FALSE;
	//End redistribution
	Point3d ptEndRedistribution;
	int bPtEndRedistributionFound = FALSE;

	//Find start and end point for distribution. Store index for next re-distribution part. 
	for( int i=nIndexLastDitributionEnded;i<(arBmSorted.length()-1);i++ ){
		//This and next vertical beam (some beams are filtered out... see list above)
		Beam bmThis = arBmSorted[i];
		Beam bmNext = arBmSorted[i+1];
		
		//Debug
		if( _bOnDebug ){
			Display dpDB(32);
			dpDB.draw(bmThis.realBody());
		}
		
		//Beam Types
		int nThisType = bmThis.type();
		int nNextType = bmNext.type();
		//HsbId's
		String sThisHsbId = bmThis.hsbId();
		String sNextHsbId = bmNext.hsbId();
		
		//Draw hsb
		if( _bOnDebug ){
			dp.draw(sThisHsbId, bmThis.ptCen(), vx, vy, 0, 0);
			dp.draw(sNextHsbId, bmNext.ptCen(), vx, vy, 0, 0);
		}
		
		//Has to be a combination between a right - and left stud
		if( nThisType == _kSFStudRight && nNextType == _kSFStudLeft && !bPtStartRedistributionFound ){
			//right-to-right connection of walls
			//redistribution needed.
			Point3d ptStud = bmThis.ptCen();
		
			//Find start point of redistribution
			for( int j=(arPtZn02.length()-1);j>-1;j-- ){
				Point3d ptZn02 = arPtZn02[j];
				
				//Check if this is the point
				if( vx.dotProduct(ptStud - ptZn02) > 0 ){
					ptStartRedistribution = ptZn02;
					bPtStartRedistributionFound = TRUE;
					break;
				}
			}
			
			//Go to next set of beams
			continue;
		}
		
		if( bPtStartRedistributionFound ){
			if( nThisType == _kKingStud || (nThisType == _kSFStudLeft  && sNextHsbId == "89") ){
				ptEndRedistribution = bmThis.ptCen() + vx * .5 * bmThis.dD(vx);
				bPtEndRedistributionFound = TRUE;
			}
			
			//Last stud reached. Distribution ended
			if( i==(arBmSorted.length()-2) ){
				ptEndRedistribution = bmNext.ptCen() + vx * .5 * bmNext.dD(vx);
				bPtEndRedistributionFound = TRUE;
				bEndOfWallReached = TRUE;
			}
			
			//Redistribution ended
			if( bPtEndRedistributionFound ){
				nIndexLastDitributionEnded = i+1;
				break;
			}
		}
		
		//Last stud reached.
		if( i==(arBmSorted.length()-2) ){
			bEndOfWallReached = TRUE;
		}
	}
	
	if( bPtStartRedistributionFound ){
		PLine plStartRedistribution(vz);
		plStartRedistribution.createCircle(ptStartRedistribution, vz, U(50));
		dp.color(2);
		dp.draw(plStartRedistribution);
	}
	
	if( bPtEndRedistributionFound ){
		PLine plEndRedistribution(vz);
		plEndRedistribution.createCircle(ptEndRedistribution, vz, U(50));
		dp.color(3);
		dp.draw(plEndRedistribution);
	}
	
	if( bPtStartRedistributionFound && bPtEndRedistributionFound ){
		Point3d ptNewShZn02 = ptStartRedistribution + vz * vz.dotProduct(_Pt0 + vz * el.zone(1).dH() - ptStartRedistribution) - vy * .5 * dLZn02;
		int bEndOfThisSheetingRedistributionFound = FALSE;
		while( !bEndOfThisSheetingRedistributionFound ){
			ptNewShZn02.vis(4);
			double dDistanceToEndOfRedistribution = vx.dotProduct(ptNewShZn02 - ptEndRedistribution);
			double dWThisSheet = dWZn02;
			if( abs(dDistanceToEndOfRedistribution) <= dWZn02 ){
				dWThisSheet = abs(dDistanceToEndOfRedistribution);
				bEndOfThisSheetingRedistributionFound = TRUE;
			}
			
			Body bdShZn02(ptNewShZn02, vy, -vx, vz, dLZn02, dWThisSheet, dTZn02, 1, -1, 1);
			dp.color(2);
			dp.draw(bdShZn02);
			
			Point3d ptNewShZn07 = ptNewShZn02 - vz * (el.zone(1).dH() + el.zone(0).dH() + el.zone(-1).dH());
			ptNewShZn07.vis(4);
			Body bdShZn07(ptNewShZn07, vy, -vx, vz, dLZn02, dWThisSheet, dTZn02, 1, -1, -1);
			dp.color(4);
			dp.draw(bdShZn07);

			if( _kExecuteKey == sApplyRedistribution ){
				int nColor = 1;
				String sMaterial = "gips";
				for( int i=0;i<arShZn02.length();i++ ){
					Sheet sh = arShZn02[i];
					if( sh.realBody().hasIntersection(bdShZn02) ){
						if( sh.color() != 1 ){
							nColor = sh.color();
						}
						if( sh.material() != "gips" ){
							sMaterial = sh.material();
						}
					}
				}
				Sheet sh02;
				sh02.dbCreate(ptNewShZn02, vy, -vx, vz, dLZn02, dWThisSheet, dTZn02, 1, -1, 1);
				sh02.setColor(nColor);
				sh02.setMaterial(sMaterial);
				sh02.assignToElementGroup(elMW, TRUE, 2, 'Z');
				reportMessage("\nGips zone 2 aangemaakt.");
				
				nColor = 1;
				sMaterial = "gips";
				for( int i=0;i<arShZn07.length();i++ ){
					Sheet sh = arShZn07[i];
					if( sh.realBody().hasIntersection(bdShZn07) ){
						if( sh.color() != 1 ){
							nColor = sh.color();
						}
						if( sh.material() != "gips" ){
							sMaterial = sh.material();
						}
					}
				}				
				Sheet sh07;
				sh07.dbCreate(ptNewShZn07, vy, -vx, vz, dLZn02, dWThisSheet, dTZn02, 1, -1, -1);
				sh07.setColor(nColor);
				sh07.setMaterial(sMaterial);
				sh07.assignToElementGroup(elMW, TRUE, -2, 'Z');
				reportMessage("\nGips zone 7 aangemaakt.");
			}
	
			ptNewShZn02 += vx * dWThisSheet;
		}
		
		for( int i=0;i<arShZn02.length();i++ ){
			Sheet sh = arShZn02[i];
			if( (vx.dotProduct(sh.ptCen() - ptStartRedistribution) * vx.dotProduct(sh.ptCen() - ptEndRedistribution)) < 0 ){
				dp.color(40);
				dp.textHeight(U(120));
				dp.draw("X", sh.ptCen(), vx, vy, 0, 3);
				
				if( _kExecuteKey == sApplyRedistribution ){
					sh.dbErase();
					reportMessage("\nGips zone 2 verwijderd.");
				}
			}
		}
		for( int i=0;i<arShZn07.length();i++ ){
			Sheet sh = arShZn07[i];
			if( (vx.dotProduct(sh.ptCen() - ptStartRedistribution) * vx.dotProduct(sh.ptCen() - ptEndRedistribution)) < 0 ){
				dp.color(230);
				dp.textHeight(U(120));
				dp.draw("X", sh.ptCen(), vx, vy, 0, -3);
				
				if( _kExecuteKey == sApplyRedistribution ){
					sh.dbErase();
					reportMessage("\nGips zone 7 verwijderd.");
				}
			}
		}		
		
		Point3d ptNewStud = ptStartRedistribution + vx * dCentreSpacingStuds + vz * vz.dotProduct(_Pt0 - ptStartRedistribution);
		Point3d arPtNewStud[0];
		while( TRUE ){
			ptNewStud.vis(4);
			double dDistanceToEndOfRedistribution = vx.dotProduct(ptEndRedistribution - ptNewStud);
			if( dDistanceToEndOfRedistribution <= dWStud ){
				break;
			}
			
			arPtNewStud.append(ptNewStud);
						
			ptNewStud += vx * dCentreSpacingStuds;
		}
		
		for( int i=0;i<arBmSorted.length();i++ ){
			Beam bmSorted = arBmSorted[i];
			Point3d ptBm = bmSorted.ptCen();
						
			String sBmCode = bmSorted.name("beamCode").token(0);
			int nType = bmSorted.type();
			
			if( (vx.dotProduct(bmSorted.ptCen() - ptStartRedistribution) * vx.dotProduct(bmSorted.ptCen() - ptEndRedistribution)) < 0 ){
				if( sBmCode != "" || nType != _kStud ){
					Point3d arPtTmp[0];
					for( int j=0;j<arPtNewStud.length();j++ ){
						Point3d ptNewStud = arPtNewStud[j];
					
						double dDist = vx.dotProduct(ptBm - ptNewStud);
						if( abs(dDist) < dWStud ){
							if( dDist < -0.01 ){
								if( i < (arBmSorted.length() - 1) ){
									double dDistNext = vx.dotProduct(arBmSorted[i+1].ptCen() - ptNewStud);
									if( abs(dDistNext) < dWStud ){
										//do nothing
									}
									else{
										arPtTmp.append(ptNewStud + vx * (dWStud + dDist));
									}
								}
								else{
									//do nothing
								}
							}
							else if( dDist > 0.01 ){
								arPtTmp.append(ptNewStud - vx * (dWStud - dDist));
							}
						}
						else{
							arPtTmp.append(ptNewStud);
						}
					}
					
					arPtNewStud.setLength(0);
					arPtNewStud.append(arPtTmp);
					
					continue;
				}
			
				dp.color(1);
				dp.textHeight(U(80));
				dp.draw("X", bmSorted.ptCen(), vx, vy, 0, 0);
				
				if( _kExecuteKey == sApplyRedistribution ){
					reportMessage("\nStijl verwijderd.");
					bmSorted.dbErase();
				}
			}
		}
		
		for( int i=0;i<arPtNewStud.length();i++ ){
			Point3d ptNewStud = arPtNewStud[i];
			Body bdStud(ptNewStud, vy, -vx, vz, U(500), dWStud, dHStud, 0, 0, -1);
			dp.color(6);
			dp.draw(bdStud);
			
			if( _kExecuteKey == sApplyRedistribution ){
				Beam bmStud;
				bmStud.dbCreate(ptNewStud, vy, -vx, vz, U(500), dWStud, dHStud, 0, 0, -1);
				bmStud.setColor(32);
				bmStud.assignToElementGroup(elMW, TRUE, 0, 'Z');
				bmStud.setType(_kStud);
				
				Plane pnBmNew(ptNewStud, vx);
				Beam bmTop;
				Beam bmBottom;
				int bTopSet = FALSE;
				int bBottomSet = FALSE;
				double dTop;
				double dBottom;
				for( int j=0;j<arBm.length();j++ ){
					Beam bm = arBm[j];
					if( !bm.bIsValid() )continue;
					//check direction of beam
					if( bm.vecX().isParallelTo(vy) ){
						continue;
					}
					//Check if intersection will be between min & max
					Point3d ptMin = bm.ptCenSolid() - bm.vecX() * .5 * bm.solidLength();
					Point3d ptMax = bm.ptCenSolid() + bm.vecX() * .5 * bm.solidLength();
					if( (vx.dotProduct(ptMin - ptNewStud) * vx.dotProduct(ptMax - ptNewStud)) > 0 )continue;
				
					//Line used for intersection
					Line lnBm(bm.ptCen(), bm.vecX());
					//Intersection				
					Point3d ptIntersect = lnBm.intersect(pnBmNew,0);
					//Distance to intersection
					double dDist = vy.dotProduct(ptIntersect - ptNewStud);
					if( dDist<0 ){
						if( !bBottomSet ){
							bBottomSet = TRUE;
							dBottom = dDist;
							bmBottom = bm;
						}
						else{
							if( (dDist - dBottom) > dEps ){
								dBottom = dDist;
								bmBottom = bm;
							}
						}
					}
					else if( dDist>0 ){
						if( !bTopSet ){
							bTopSet = TRUE;
							dTop = dDist;
							bmTop = bm;
						}
						else{
							if( (dTop - dDist) > dEps ){
								dTop = dDist;
								bmTop = bm;
							}
						}
					}
				}
				
				if( bmTop.bIsValid() ){
					bmStud.stretchDynamicTo(bmTop);
					
					//integrate extra stud
					//align vectors
					vecUcsX = vy;
					vecUcsY = vz.crossProduct(vecUcsX);
					//beams for T-Connection
					lstBeams.setLength(0);
					lstBeams.append(bmStud);
					lstBeams.append(bmTop);
					// create new instance
					TslInst tslCut;
					tslCut.dbCreate( strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString ); 
				}
				if( bmBottom.bIsValid() ){
					bmStud.stretchDynamicTo(bmBottom);
			
					//integrate extra stud
					//align vectors
					vecUcsX = -vy;
					vecUcsY = vz.crossProduct(vecUcsX);
					//beams for T-Connection
					lstBeams.setLength(0);
					lstBeams.append(bmStud);
					lstBeams.append(bmBottom);
					// create new instance
					TslInst tslCut;
					tslCut.dbCreate( strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString ); 
				}
			}
			reportMessage("\nStijl gecreeerd.");
		}
	}//if: end of this redistribution
}//while: end of wall reached?

//Erase tsl if nothing was done; no distribution area's were found
if( bEndOfWallReached && nIndexLastDitributionEnded == 0 ){
	reportMessage("\nTsl verwijderd.");
	eraseInstance();
	return;
}

if( _kExecuteKey == sApplyRedistribution ){
	reportMessage("\n\Herverdeling toegepast.");
	reportMessage("\nTsl verwijderd.");
	eraseInstance();
	return;
}



#End
#BeginThumbnail



#End
