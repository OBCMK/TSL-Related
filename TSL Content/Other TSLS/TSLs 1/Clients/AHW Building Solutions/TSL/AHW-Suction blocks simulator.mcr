#Version 7
#BeginDescription
This tsl places a Cup Simulator. The user has the option to morve the cups around via grippoints

		--------------------------------------------------------------------------------
			Version: 	1.11
			Date: 	24.08.2007
			Author: 	as@hsb-cad.com
		--------------------------------------------------------------------------------







#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 11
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
* Revised: Anno Sportel 070302 (v1.0)
* Change: First revision
*
* Revised: Anno Sportel 070302 (v1.1)
* Change: Update orientation
*
* Revised: Anno Sportel 070302 (v1.2)
* Change: Increase max. distance betweeen blocks
*			Remove inner perimeter
*			Make origin point visible
*
* Revised: Anno Sportel 070306 (v1.3)
* Change: Give each cup 5 grippoints
*
* Revised: Anno Sportel 070316 (v1.4)
* Change: Calibration crosses added
*
* Revised: Anno Sportel 070326 (v1.5)
* Change: Omit PLine and text
*
* Revised: Anno Sportel 070508 (v1.6)
* Change: Add X, Y coordinates
*
* Revised: Anno Sportel 070509 (v1.7)
* Change: 	Put X and Y above each other
*			Change color of X and Y to 9 (grey)
*
* Revised: Anno Sportel 070510 (v1.8)
* Change: 	Use lower left point of suction cup as dimension point
*
* Revised: Anno Sportel 28.06.2007 (v1.9)
* Change: Add output to DXF
*
* Revised: Anno Sportel 22.08.2007 (v1.10)
* Change: DXF output now done in a separate tsl.
*
* Revised: Anno Sportel 24.08.2007 (v1.11)
* Change: Name of dxf output files is same as the name NC code-files
*
*/

//Script uses mm
Unit(1,"mm");
double dEps = U(.1,"mm");

//Properties
String arSYesNo[] = {T("|Yes|"), T("|No|")};
int arNYesNo[] = {_kYes, _kNo};
PropString sSwitchCoordSys(0, arSYesNo, T("|Switch orientation|"),1);
int nSwitchCoordSys = arNYesNo[arSYesNo.find(sSwitchCoordSys,1)];

PropDouble dXPt1(0, U(50), T("X position first point"));
PropDouble dYPt1(1, U(30), T("Y position first point"));

PropDouble dXPt2(2, U(7790), T("X position second point"));
PropDouble dYPt2(3, U(30), T("Y position second point"));

PropDouble dXPt3(4, U(7790), T("X position third point"));
PropDouble dYPt3(5, U(1420), T("Y position third point"));

PropDouble dXPt4(6, U(50), T("X position forth point"));
PropDouble dYPt4(7, U(1420), T("Y position forth point"));

if (_bOnInsert) {
	Entity ent = getEntity(T("Select the master panel"));
	
	_Pt0 = getPoint(T("Select machine origin"));
	
	String arKeys[]={T("|Length|"),T("|Width|")};

	Map mapProp;
	mapProp = ent.getAutoPropertyMap(arKeys);
	
	_Entity.append(ent);
	_Map = mapProp;
	
	return;
}

if( _Entity.length() == 0 ){eraseInstance(); return;}
Entity ent = _Entity[0];

Display dp(-1);
Display dpTxt(8);

double dWidth;
double dLength;

if( _Map.hasDouble("Length") ){
	dLength = _Map.getDouble("Length");
}
if( _Map.hasDouble("Width") ){
	dWidth = _Map.getDouble("Width");
}

CoordSys csEnt(_Pt0, _XW, _YW, _ZW);
//csEnt = CoordSys(_Pt0, csEnt.vecX(), -csEnt.vecY(), csEnt.vecZ());
if( nSwitchCoordSys ){
	csEnt.setToAlignCoordSys(
		_Pt0, csEnt.vecX(), csEnt.vecY(), csEnt.vecZ(),
		_Pt0, csEnt.vecY(), csEnt.vecX(), -csEnt.vecZ()
	);
}

//dp.draw(scriptName(), _Pt0, csEnt.vecX(), csEnt.vecY(), 0, 0);

double dXMin = U(50);
double dXMax = U(7790);
double dYMin = U(-30);
double dYMax = U(-1420);

double dWCup = U(155);
double dHCup = U(115);
double dMarginAroundCups = U(50);

double dCenterX = (dXMax - dXMin - dWCup)/7; 
double dCenterY = (dYMax - dYMin + dHCup)/2;

//Draw table
Point3d ptTableTL = _Pt0 - csEnt.vecX() * U(100) + csEnt.vecY() * U(100);
Point3d ptTableBL = ptTableTL + csEnt.vecY() * (dYMax + dYMin - 2*U(100));
Point3d ptTableBR = ptTableBL + csEnt.vecX() * (dXMax + dXMin + 2*U(100));
Point3d ptTableTR = ptTableBR - csEnt.vecY() * (dYMax + dYMin - 2*U(100));
PLine plTable(ptTableTL, ptTableBL, ptTableBR, ptTableTR);
plTable.close();
//dp.draw(plTable);

//Draw machine
Point3d ptMachineTL = _Pt0;
Point3d ptMachineBL = ptMachineTL + csEnt.vecY() * (dYMax + dYMin);
Point3d ptMachineBR = ptMachineBL + csEnt.vecX() * (dXMax + dXMin);
Point3d ptMachineTR = ptMachineBR - csEnt.vecY() * (dYMax + dYMin);
PLine plMachine(ptMachineTL, ptMachineBL, ptMachineBR, ptMachineTR);
plMachine.close();
dp.lineType("DASHDOT2");
//dp.draw(plMachine);
dp.lineType("Continuous");

//Create grippoints
Point3d ptTopLeftCup = _Pt0 + csEnt.vecX() * (dXMin + .5 * dWCup) + csEnt.vecY() * (dYMin - .5 * dHCup);
if( _PtG.length() == 0 ){
	 for( int i=0;i<8;i++ ){//8 pneumatic arms
		for( int j=0;j<3;j++ ){//3 suction cups per arm
			Point3d ptSuctionCup = ptTopLeftCup + csEnt.vecX() * i * dCenterX + csEnt.vecY() * j * dCenterY;
			Point3d ptSuctionCupTopLeft = ptSuctionCup - csEnt.vecX() * (.5 * dWCup + dMarginAroundCups) + csEnt.vecY() * (.5 * dHCup + dMarginAroundCups);
			Point3d ptSuctionCupBottomLeft = ptSuctionCup - csEnt.vecX() * (.5 * dWCup + dMarginAroundCups) - csEnt.vecY() * (.5 * dHCup + dMarginAroundCups);
			Point3d ptSuctionCupBottomRight = ptSuctionCup + csEnt.vecX() * (.5 * dWCup + dMarginAroundCups) - csEnt.vecY() * (.5 * dHCup + dMarginAroundCups);
			Point3d ptSuctionCupTopRight = ptSuctionCup + csEnt.vecX() * (.5 * dWCup + dMarginAroundCups) + csEnt.vecY() * (.5 * dHCup + dMarginAroundCups);

			_PtG.append(ptSuctionCup);
			_PtG.append(ptSuctionCupTopLeft);
			_PtG.append(ptSuctionCupBottomLeft);
			_PtG.append(ptSuctionCupBottomRight);
			_PtG.append(ptSuctionCupTopRight);
		}
	}
}

//if one cup of an arm is moved then the other cups of that arm are moved too.
String sNameLastMovedGripPoint = _kNameLastChangedProp;
if( sNameLastMovedGripPoint != "" ){
	if( sNameLastMovedGripPoint == T("|Switch orientation|") ){
		CoordSys csEntTmp = ent.coordSys();
		CoordSys csGripPoints(_Pt0, csEntTmp.vecX(), csEntTmp.vecY(), csEntTmp.vecZ());
//		if( nSwitchCoordSys ){
			csGripPoints.setToAlignCoordSys(
				_Pt0, csEnt.vecX(), csEnt.vecY(), csEnt.vecZ(),
				_Pt0, csEnt.vecY(), csEnt.vecX(), -csEnt.vecZ()
			);
//		}
//		else{
//			csGripPoints.setToAlignCoordSys(
//				_Pt0, csEnt.vecX(), csEnt.vecY(), csEnt.vecZ(),
//				_Pt0, csEnt.vecY(), -csEnt.vecX(), csEnt.vecZ()
//			);
//		}
		
		for( int i=0;i<_PtG.length();i++ ){
			_PtG[i].transformBy(csGripPoints);
		}		
	}
	else{	
		String sLeft = sNameLastMovedGripPoint.left(4);
		String sRight = sNameLastMovedGripPoint.right(sNameLastMovedGripPoint.length() - 4);
	
		if( sLeft == "_PtG" ){
			//Cup index (0 -based array)
			int nIndexMovedCup = sRight.atoi();
		
			//Keep it in same plane
			_PtG[nIndexMovedCup] += csEnt.vecZ() * csEnt.vecZ().dotProduct(_Pt0 - _PtG[nIndexMovedCup]);
		
			//Arm number and  cup index.
			int nArmNumber = int(nIndexMovedCup/15) + 1.01;
			if( nArmNumber < 1 || nArmNumber > 8 ){
				reportError("Invalid arm number!");
			}
			
			double dCupIndex = 3 * (nIndexMovedCup/15.0 - int(nIndexMovedCup/15)) + U(0.1);
			int nCupIndex;
			if( (dCupIndex - .99) < dEps ){
				nCupIndex = 0;
			}
			else if( (dCupIndex - 1.99) < dEps ){
				nCupIndex = 1;
			}
			else if( (dCupIndex - 2.99) < dEps ){
				nCupIndex = 2;
			}

//reportNotice("\n\ndCupIndex : "+dCupIndex +"\nCupIndex: "+nCupIndex);

			//involved indexes
			int nMainIndexOfMovedCup = nCupIndex * 5 + (nArmNumber - 1) * 15;
			
			int arNInvolvedCupIndexes[] = {
				nMainIndexOfMovedCup,
				nMainIndexOfMovedCup + 1,
				nMainIndexOfMovedCup + 2,
				nMainIndexOfMovedCup + 3,
				nMainIndexOfMovedCup + 4
			};
			
			double arDDistX[] = {
				0,
				-.5 * dWCup - dMarginAroundCups,
				-.5 * dWCup - dMarginAroundCups,
				.5 * dWCup + dMarginAroundCups,
				.5 * dWCup + dMarginAroundCups
			};
			
			double arDDistY[] = {
				0,
				.5 * dHCup + dMarginAroundCups,
				-.5 * dHCup - dMarginAroundCups,
				-.5 * dHCup - dMarginAroundCups,
				.5 * dHCup + dMarginAroundCups
			};
			
			double dIndexInThisCup = 5*(nIndexMovedCup/5.0 - int(nIndexMovedCup/5));
			int nIndexInThisCup = int(dIndexInThisCup + U(0.01));

			//Move other grippoints of this cup too
			for( int i=0;i<arNInvolvedCupIndexes.length();i++ ){
				int nThisIndex = arNInvolvedCupIndexes[i];
				double dIndex0To5 = 5*(nThisIndex/5.0 - int(nThisIndex/5));
				int nIndex0To5 = int(dIndex0To5 + U(0.01));
//reportNotice("\n\nThisIndex: "+nThisIndex+"\nIndex0To5: "+nIndex0To5+"\ndIndex0To5 : "+dIndex0To5 +"\nIndexMovedCup: "+nIndexMovedCup);
//reportNotice("\nThisIndex/5.0: "+nThisIndex/5.0+"\nint(nThisIndex/5): "+int(nThisIndex/5));
				_PtG[nThisIndex] = _PtG[nIndexMovedCup] + 
									csEnt.vecX() * (arDDistX[nIndex0To5] - arDDistX[nIndexInThisCup]) + 
									csEnt.vecY() * (arDDistY[nIndex0To5] - arDDistY[nIndexInThisCup]);
			}
			
			//Restrict movement of arms
			//Check distance to neighbor arms: Arm 1 t/m 8
			double dMinBetweenArms = U(230);
//			double dMaxBetweenArms = U(2500);
			if( nArmNumber == 1 ){//Arm 1
				//Next arm
				double dDistToNextArm = csEnt.vecX().dotProduct(_PtG[nIndexMovedCup + 15] - _PtG[nIndexMovedCup]);
				
				//Min distance
				if( (dMinBetweenArms - dDistToNextArm) > dEps ){
					for( int i=0;i<arNInvolvedCupIndexes.length();i++ ){
						int nThisIndex = arNInvolvedCupIndexes[i];
						
						_PtG[nThisIndex] += csEnt.vecX() * csEnt.vecX().dotProduct(_PtG[nThisIndex + 15] - csEnt.vecX() * dMinBetweenArms - _PtG[nThisIndex]);
					}
				}
			}
			else if( nArmNumber == 8 ){//Arm 8
				//Previous arm
				double dDistToPreviousArm = csEnt.vecX().dotProduct(_PtG[nIndexMovedCup] - _PtG[nIndexMovedCup - 15]);
				
				//Min distance
				if( (dMinBetweenArms - dDistToPreviousArm) > dEps ){
					for( int i=0;i<arNInvolvedCupIndexes.length();i++ ){
						int nThisIndex = arNInvolvedCupIndexes[i];
	
						_PtG[nThisIndex] += csEnt.vecX() * csEnt.vecX().dotProduct(_PtG[nThisIndex - 15] + csEnt.vecX() * dMinBetweenArms - _PtG[nThisIndex]);
					}
				}
			}
			else{//Arm 2 t/m 7
				//Next arm
				double dDistToNextArm = csEnt.vecX().dotProduct(_PtG[nIndexMovedCup + 15] - _PtG[nIndexMovedCup]);
				
				//Min distance
				if( (dMinBetweenArms - dDistToNextArm) > dEps ){
					for( int i=0;i<arNInvolvedCupIndexes.length();i++ ){
						int nThisIndex = arNInvolvedCupIndexes[i];
	
						_PtG[nThisIndex] += csEnt.vecX() * csEnt.vecX().dotProduct(_PtG[nThisIndex + 15] - csEnt.vecX() * dMinBetweenArms - _PtG[nThisIndex]);
					}
				}
				
				//Previous arm
				double dDistToPreviousArm = csEnt.vecX().dotProduct(_PtG[nIndexMovedCup] - _PtG[nIndexMovedCup - 15]);
				
				//Min distance
				if( (dMinBetweenArms - dDistToPreviousArm) > dEps ){
					for( int i=0;i<arNInvolvedCupIndexes.length();i++ ){
						int nThisIndex = arNInvolvedCupIndexes[i];
	
						_PtG[nThisIndex] += csEnt.vecX() * csEnt.vecX().dotProduct(_PtG[nThisIndex - 15] + csEnt.vecX() * dMinBetweenArms - _PtG[nThisIndex]);
					}
				}
			}
			
			//Arm 1
			if( nArmNumber == 1 ){//Min 50 + .5 * dWCup from origin of machine
				double dDistToOrigin = csEnt.vecX().dotProduct((_PtG[nIndexMovedCup] - csEnt.vecX() * arDDistX[nIndexInThisCup]) - _Pt0);
				if( dDistToOrigin < (.5 * dWCup + dMarginAroundCups) ){
					//Arm is moved too far. Move back to maximum position. 
					for( int i=0;i<arNInvolvedCupIndexes.length();i++ ){
						int nThisIndex = arNInvolvedCupIndexes[i];
						double dIndex0To5 = 5*(nThisIndex/5.0 - int(nThisIndex/5));
						int nIndex0To5 = int(dIndex0To5 + U(0.01));
	
						_PtG[nThisIndex] += csEnt.vecX() * csEnt.vecX().dotProduct(_Pt0 + csEnt.vecX() * (dMarginAroundCups + .5 * dWCup + arDDistX[nIndex0To5]) - _PtG[nThisIndex]);
					}
				}
			}
			
			//Arm 4
			if( nArmNumber == 4 ){//Max 6715 + .5 * dWCup from origin of machine
				double dMaxArm4 = U(6715);
				
				double dDistToOrigin = csEnt.vecX().dotProduct((_PtG[nIndexMovedCup] - csEnt.vecX() * arDDistX[nIndexInThisCup]) - _Pt0);
				if( dDistToOrigin > (dMaxArm4 + .5 * dWCup) ){
					//Arm is moved too far. Move back to maximum position. 
					for( int i=0;i<arNInvolvedCupIndexes.length();i++ ){
						int nThisIndex = arNInvolvedCupIndexes[i];
						double dIndex0To5 = 5*(nThisIndex/5.0 - int(nThisIndex/5));
						int nIndex0To5 = int(dIndex0To5 + U(0.01));
						
						_PtG[nThisIndex] += csEnt.vecX() * csEnt.vecX().dotProduct(_Pt0 + csEnt.vecX() * (dMaxArm4 + .5 * dWCup + arDDistX[nIndex0To5]) - _PtG[nThisIndex]);
					}
				}
			}
			
			//Arm 5
			if( nArmNumber == 5 ){//Min 1200 + .5 * dWCup from origin of machine
				double dMinArm5 = U(1200);
				
				double dDistToOrigin = csEnt.vecX().dotProduct((_PtG[nIndexMovedCup] - csEnt.vecX() * arDDistX[nIndexInThisCup]) - _Pt0);
				if( dDistToOrigin < (dMinArm5 + .5 * dWCup) ){
					//Arm is moved too close to origin. Move forward to minimum position. 
					for( int i=0;i<arNInvolvedCupIndexes.length();i++ ){
						int nThisIndex = arNInvolvedCupIndexes[i];
						double dIndex0To5 = 5*(nThisIndex/5.0 - int(nThisIndex/5));
						int nIndex0To5 = int(dIndex0To5 + U(0.01));
	
						_PtG[nThisIndex] += csEnt.vecX() * csEnt.vecX().dotProduct(_Pt0 + csEnt.vecX() * (dMinArm5 + .5 * dWCup + arDDistX[nIndex0To5]) - _PtG[nThisIndex]);
					}
				}
			}

			//Arm 8
			if( nArmNumber == 8 ){//Max 7790 + .5 * dWCup from origin of machine
				double dMaxArm8 = dXMax;
				
				double dDistToOrigin = csEnt.vecX().dotProduct((_PtG[nIndexMovedCup] - csEnt.vecX() * arDDistX[nIndexInThisCup]) - _Pt0);
				if( dDistToOrigin > (dMaxArm8 - .5 * dWCup) ){
					//Arm is moved too far. Move back to maximum position. 
					for( int i=0;i<arNInvolvedCupIndexes.length();i++ ){
						int nThisIndex = arNInvolvedCupIndexes[i];
						double dIndex0To5 = 5*(nThisIndex/5.0 - int(nThisIndex/5));
						int nIndex0To5 = int(dIndex0To5 + U(0.01));
						
						_PtG[nThisIndex] += csEnt.vecX() * csEnt.vecX().dotProduct(_Pt0 + csEnt.vecX() * (dMaxArm8 - .5 * dWCup + arDDistX[nIndex0To5]) - _PtG[nThisIndex]);
					}
				}
			}
			
			//Restrict cups (y-direction)
			double dMinDistanceBetweenCups = U(125);
			if( nCupIndex == 0 ){//Min 30 + .5 * dHCup from origin of machine
				double dMinCup = -dYMin;
				
				double dDistToOrigin = -csEnt.vecY().dotProduct((_PtG[nIndexMovedCup] - csEnt.vecY() * arDDistY[nIndexInThisCup]) - _Pt0);
				if( dDistToOrigin < (dMinCup + .5 * dHCup) ){
					//Cup is moved too close to origin. Move back to minimum position.
					for( int i=0;i<arNInvolvedCupIndexes.length();i++ ){
						int nThisIndex = arNInvolvedCupIndexes[i];
						double dIndex0To5 = 5*(nThisIndex/5.0 - int(nThisIndex/5));
						int nIndex0To5 = int(dIndex0To5 + U(0.01));
	
						_PtG[nThisIndex] += csEnt.vecY() * csEnt.vecY().dotProduct(_Pt0 - csEnt.vecY() * (dMinCup + .5 * dHCup + arDDistY[nIndex0To5]) - _PtG[nThisIndex]);
					}
				}
				
				//Distance to next cup
				double dDistToNextCup = -csEnt.vecY().dotProduct(_PtG[nIndexMovedCup + 5] - _PtG[nIndexMovedCup]);
				//Min distance
				if( (dMinDistanceBetweenCups - dDistToNextCup) > dEps ){
					for( int i=0;i<arNInvolvedCupIndexes.length();i++ ){
						int nThisIndex = arNInvolvedCupIndexes[i];
						double dIndex0To5 = 5*(nThisIndex/5.0 - int(nThisIndex/5));
						int nIndex0To5 = int(dIndex0To5 + U(0.01));
	
						_PtG[nThisIndex] += csEnt.vecY() * csEnt.vecY().dotProduct(_PtG[nThisIndex + 5] + csEnt.vecY() * dMinDistanceBetweenCups - _PtG[nThisIndex]);
					}
				}

			}
			else if( nCupIndex == 1 ){
				//Distance to next cup
				double dDistToNextCup = -csEnt.vecY().dotProduct(_PtG[nIndexMovedCup + 5] - _PtG[nIndexMovedCup]);
				//Min distance
				if( (dMinDistanceBetweenCups - dDistToNextCup) > dEps ){
					for( int i=0;i<arNInvolvedCupIndexes.length();i++ ){
						int nThisIndex = arNInvolvedCupIndexes[i];
						double dIndex0To5 = 5*(nThisIndex/5.0 - int(nThisIndex/5));
						int nIndex0To5 = int(dIndex0To5 + U(0.01));
	
						_PtG[nThisIndex] += csEnt.vecY() * csEnt.vecY().dotProduct(_PtG[nThisIndex + 5] + csEnt.vecY() * dMinDistanceBetweenCups - _PtG[nThisIndex]);
					}
				}
				
				//Distance to previous cup
				double dDistToPreviousCup = csEnt.vecY().dotProduct(_PtG[nIndexMovedCup - 5] - _PtG[nIndexMovedCup]);
				//Min distance
				if( (dMinDistanceBetweenCups - dDistToPreviousCup) > dEps ){
					for( int i=0;i<arNInvolvedCupIndexes.length();i++ ){
						int nThisIndex = arNInvolvedCupIndexes[i];
						double dIndex0To5 = 5*(nThisIndex/5.0 - int(nThisIndex/5));
						int nIndex0To5 = int(dIndex0To5 + U(0.01));
	
						_PtG[nThisIndex] += csEnt.vecY() * csEnt.vecY().dotProduct(_PtG[nThisIndex - 5] - csEnt.vecY() * dMinDistanceBetweenCups - _PtG[nThisIndex]);
					}
				}
			}
			else if( nCupIndex == 2 ){
				double dMaxCup = -dYMax;
				
				double dDistToOrigin = -csEnt.vecY().dotProduct(_PtG[nIndexMovedCup] - _Pt0);
				if( dDistToOrigin > (dMaxCup - .5 * dHCup) ){
					//Cup is moved too close to origin. Move back to minimum position.
					for( int i=0;i<arNInvolvedCupIndexes.length();i++ ){
						int nThisIndex = arNInvolvedCupIndexes[i];
						double dIndex0To5 = 5*(nThisIndex/5.0 - int(nThisIndex/5));
						int nIndex0To5 = int(dIndex0To5 + U(0.01));
	
						_PtG[nThisIndex] += csEnt.vecY() * csEnt.vecY().dotProduct(_Pt0 - csEnt.vecY() * (dMaxCup - .5 * dHCup + arDDistY[nIndex0To5]) - _PtG[nThisIndex]);
					}
				}
				
				//Distance to previous cup
				double dDistToPreviousCup = csEnt.vecY().dotProduct(_PtG[nIndexMovedCup - 5] - _PtG[nIndexMovedCup]);
				//Min distance
				if( (dMinDistanceBetweenCups - dDistToPreviousCup) > dEps ){
					for( int i=0;i<arNInvolvedCupIndexes.length();i++ ){
						int nThisIndex = arNInvolvedCupIndexes[i];
						double dIndex0To5 = 5*(nThisIndex/5.0 - int(nThisIndex/5));
						int nIndex0To5 = int(dIndex0To5 + U(0.01));
	
						_PtG[nThisIndex] += csEnt.vecY() * csEnt.vecY().dotProduct(_PtG[nThisIndex - 5] - csEnt.vecY() * dMinDistanceBetweenCups - _PtG[nThisIndex]);
					}
				}
			}
			
			//Move other cups of this arm too.
			if( nCupIndex == 0 ){
				for( int i=0;i<arNInvolvedCupIndexes.length();i++ ){
					int nThisIndex = arNInvolvedCupIndexes[i];
					double dIndex0To5 = 5*(nThisIndex/5.0 - int(nThisIndex/5));
					int nIndex0To5 = int(dIndex0To5 + U(0.01));
	
					_PtG[nThisIndex + 5] += csEnt.vecX() * csEnt.vecX().dotProduct(_PtG[nThisIndex] - _PtG[nThisIndex + 5]);
					_PtG[nThisIndex + 10] += csEnt.vecX() * csEnt.vecX().dotProduct(_PtG[nThisIndex] - _PtG[nThisIndex + 10]);
				}
			}
			else if( nCupIndex == 1 ){
				for( int i=0;i<arNInvolvedCupIndexes.length();i++ ){
					int nThisIndex = arNInvolvedCupIndexes[i];
					double dIndex0To5 = 5*(nThisIndex/5.0 - int(nThisIndex/5));
					int nIndex0To5 = int(dIndex0To5 + U(0.01));
	
					_PtG[nThisIndex - 5] += csEnt.vecX() * csEnt.vecX().dotProduct(_PtG[nThisIndex] - _PtG[nThisIndex - 5]);
					_PtG[nThisIndex + 5] += csEnt.vecX() * csEnt.vecX().dotProduct(_PtG[nThisIndex] - _PtG[nThisIndex + 5]);
				}
			}
			else if( nCupIndex == 2 ){
				for( int i=0;i<arNInvolvedCupIndexes.length();i++ ){
					int nThisIndex = arNInvolvedCupIndexes[i];
					double dIndex0To5 = 5*(nThisIndex/5.0 - int(nThisIndex/5));
					int nIndex0To5 = int(dIndex0To5 + U(0.01));
	
					_PtG[nThisIndex - 5] += csEnt.vecX() * csEnt.vecX().dotProduct(_PtG[nThisIndex] - _PtG[nThisIndex - 5]);
					_PtG[nThisIndex - 10] += csEnt.vecX() * csEnt.vecX().dotProduct(_PtG[nThisIndex] - _PtG[nThisIndex - 10]);
				}
			}
		}
	}
}
dpTxt.textHeight(.25 * dWCup);
dp.textHeight(U(50));
PLine arPlSuctionCup[0];
Map mapPlSuctionCup;
for( int i=0;i<(_PtG.length()-4);i=i+5 ){
	Point3d pt = _PtG[i];
	
	Point3d ptUL = pt - csEnt.vecX() * .5 * dWCup + csEnt.vecY() * .5 * dHCup;
	Point3d ptLL = ptUL - csEnt.vecY() * dHCup;
	Point3d ptLR = ptLL + csEnt.vecX() * dWCup;
	Point3d ptUR = ptLR + csEnt.vecY() * dHCup;

	PLine plSuctionCup(ptUL, ptLL, ptLR, ptUR);
	plSuctionCup.close();
	arPlSuctionCup.append(plSuctionCup);
	mapPlSuctionCup.appendPLine("plSuctionCup", plSuctionCup);
	
	dp.draw(plSuctionCup);
	
	PLine plCornerUL(_PtG[i+1] + csEnt.vecX() * .5 * dMarginAroundCups, _PtG[i+1], _PtG[i+1] - csEnt.vecY() * .5 * dMarginAroundCups);
	dp.draw(plCornerUL);
	PLine plCornerLL(_PtG[i+2] + csEnt.vecX() * .5 * dMarginAroundCups, _PtG[i+2], _PtG[i+2] + csEnt.vecY() * .5 * dMarginAroundCups);
	dp.draw(plCornerLL);
	PLine plCornerLR(_PtG[i+3] - csEnt.vecX() * .5 * dMarginAroundCups, _PtG[i+3], _PtG[i+3] + csEnt.vecY() * .5 * dMarginAroundCups);
	dp.draw(plCornerLR);
	PLine plCornerUR(_PtG[i+4] - csEnt.vecX() * .5 * dMarginAroundCups, _PtG[i+4], _PtG[i+4] - csEnt.vecY() * .5 * dMarginAroundCups);
	dp.draw(plCornerUR);
	
	int nArmNumber = int(i/15) + 1;
	String sArmNumber = nArmNumber;
	
	double dCupIndex = 3 * (i/15.0 - int(i/15));
	String sCupIndex;
	if( abs(dCupIndex) < dEps ){
		sCupIndex = "A";
	}
	else if( abs(dCupIndex - 1) < dEps ){
		sCupIndex = "B";
	}
	else if( abs(dCupIndex - 2) < dEps ){
		sCupIndex = "C";
	}
	
	//dp.draw(sArmNumber+sCupIndex, pt, csEnt.vecX(), csEnt.vecY(), 0, 0, _kDevice);
	String sPtX;
	String sPtY;
	double dPtX = csEnt.vecX().dotProduct(ptLL - _Pt0);
	double dPtY = -csEnt.vecY().dotProduct(ptLL - _Pt0);
	sPtX.formatUnit(dPtX, 2, 0);
	sPtY.formatUnit(dPtY, 2, 0);
	
	dpTxt.draw(sPtX, pt, csEnt.vecX(), csEnt.vecY(), 0, 1.25, _kDevice);
	dpTxt.draw(sPtY, pt, csEnt.vecX(), csEnt.vecY(), 0, -1.25, _kDevice);
}
_Map.setMap("mapPlSuctionCup",mapPlSuctionCup);

double dHMachineOrigin = U(50);
PLine plMachineOrigin1(csEnt.vecZ());
plMachineOrigin1.addVertex(_Pt0 + csEnt.vecX() * 0.5 * dHMachineOrigin);
plMachineOrigin1.addVertex(_Pt0 - csEnt.vecX() * 0.5 * dHMachineOrigin);
dp.draw( plMachineOrigin1 );
PLine plMachineOrigin2(csEnt.vecZ());
plMachineOrigin2.addVertex(_Pt0 + csEnt.vecY() * 0.5 * dHMachineOrigin);
plMachineOrigin2.addVertex(_Pt0 - csEnt.vecY() * 0.5 * dHMachineOrigin);
dp.draw( plMachineOrigin2 );
PLine plMachineOrigin3(csEnt.vecZ());
plMachineOrigin3.addVertex(_Pt0);
plMachineOrigin3.addVertex(_Pt0 + csEnt.vecY() * 0.25 * dHMachineOrigin);
plMachineOrigin3.addVertex(_Pt0 + csEnt.vecX() * 0.25 * dHMachineOrigin, 0.25 * dHMachineOrigin, _kCWise);
plMachineOrigin3.close();
dp.draw(plMachineOrigin3);
PLine plMachineOrigin4(csEnt.vecZ());
plMachineOrigin4.addVertex(_Pt0);
plMachineOrigin4.addVertex(_Pt0 - csEnt.vecY() * 0.25 * dHMachineOrigin);
plMachineOrigin4.addVertex(_Pt0 - csEnt.vecX() * 0.25 * dHMachineOrigin, 0.25 * dHMachineOrigin, _kCWise);
plMachineOrigin4.close();
dp.draw(plMachineOrigin4);
PLine plMachineOrigin5(csEnt.vecZ());
plMachineOrigin5.addVertex(_Pt0);
plMachineOrigin5.addVertex(_Pt0 - csEnt.vecX() * 0.25 * dHMachineOrigin);
plMachineOrigin5.addVertex(_Pt0 + csEnt.vecY() * 0.25 * dHMachineOrigin, 0.25 * dHMachineOrigin, _kCWise);
plMachineOrigin5.close();
PlaneProfile ppMachineOrigin5(plMachineOrigin5);
dp.draw(ppMachineOrigin5, _kDrawFilled);
PLine plMachineOrigin6(csEnt.vecZ());
plMachineOrigin6.addVertex(_Pt0);
plMachineOrigin6.addVertex(_Pt0 + csEnt.vecX() * 0.25 * dHMachineOrigin);
plMachineOrigin6.addVertex(_Pt0 - csEnt.vecY() * 0.25 * dHMachineOrigin, 0.25 * dHMachineOrigin, _kCWise);
plMachineOrigin6.close();
PlaneProfile ppMachineOrigin6(plMachineOrigin6);
dp.draw(ppMachineOrigin6, _kDrawFilled);

//Calibration points
double dCalibrationSize = U(100);

Point3d arPtCalibration[0];
arPtCalibration.append(_Pt0 + csEnt.vecX() * dXPt1 - csEnt.vecY() * dYPt1);
arPtCalibration.append(_Pt0 + csEnt.vecX() * dXPt2 - csEnt.vecY() * dYPt2);
arPtCalibration.append(_Pt0 + csEnt.vecX() * dXPt3 - csEnt.vecY() * dYPt3);
arPtCalibration.append(_Pt0 + csEnt.vecX() * dXPt4 - csEnt.vecY() * dYPt4);
for( int i=0;i<arPtCalibration.length();i++ ){
	Point3d ptCalibration = arPtCalibration[i];
	
	Vector3d vXCross = csEnt.vecX() + csEnt.vecY();
	vXCross.normalize();
	Vector3d vYCross = csEnt.vecZ().crossProduct(vXCross);
	
	PLine plCross01(ptCalibration + vXCross * .5 * dCalibrationSize, ptCalibration - vXCross * .5 * dCalibrationSize);
	PLine plCross02(ptCalibration + vYCross * .5 * dCalibrationSize, ptCalibration - vYCross * .5 * dCalibrationSize);
	
	dp.draw(plCross01);
	dp.draw(plCross02);
}
/*
// add special context menu action to add a revisionline
String sTriggerExportToDXF = T("Export to DXF");
addRecalcTrigger(_kContext, sTriggerExportToDXF);
if( _kExecuteKey==sTriggerExportToDXF ){
	Display dpDxf(-1);// display for DXF output 
	dpDxf.showInTslInst(_bOnDebug);// only during debugging show in drawing

	// determine pathname from drawing name
	String dwgFName = dwgFullName();
	String dwgTName = dwgName();
	String strDwgPath = dwgFName.left(dwgFName.length() - dwgTName.length()-4);
	String strFile = strDwgPath +"aa.dxf";
	int bRelativeToPt0 = TRUE;

	for( int i=0;i<arPlSuctionCup.length();i++ ){
		PLine plSuctionCup = arPlSuctionCup[i];
		dpDxf.draw(plSuctionCup); // draw polyline in active color
	}
	
	dpDxf.writeToDxfFile(strFile, bRelativeToPt0); // actually output to dxf
}
*/

#End
#BeginThumbnail








#End
