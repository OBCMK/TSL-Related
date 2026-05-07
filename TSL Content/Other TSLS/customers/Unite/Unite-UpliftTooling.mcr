#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
28.10.2008  -  version 1.9





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 9
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------------
*  Copyright (C) 2008 by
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
* REVISION HISTORY
* -------------------------
*
* Created by: Anno Sportel (as@hsb-cad.com)
* date: 26.06.2008
* version 1.0:	Initial version - Auto MultiWalling
* Modified by: Anno Sportel (as@hsb-cad.com)
* date: 11.07.2008
* version 1.1:	Multiwall connection implemented
* date: 14.07.2008
* version 1.2:	Lifting Dogs implemented
* date: 16.07.2008
* version 1.3:	Drills for individual walls are implemented
* version 1.4:	Update transformations
* version 1.5:	Correct after first test of Unite
* date: 17.07.2008
* version 1.6:	Bug solved on drill locations and visualization added
* date: 22.07.2008
* version 1.7:	Properties passed through to satelite tsl's
*				Symbols added to visualization
* date: 30.07.2008
* version 1.8:	Wrong message was displayed when an extra frame was needed.
*
* Modified by: Alberto Jena (aj@hsb-cad.com)
* date: 28.10.2008
* version 1.9:	Allow insertion from palette
*/

//General settings
double dEps = Unit(.1,"mm");
double dDiameterDrill = U(27);

//MultiWall settings
int arNYesNo[] = {TRUE, FALSE};
String arSYesNo[] = {T("Yes"), T("No")};
PropString sAutoMultiWallMode(0, arSYesNo, T("Automatic multiwalling"));

double dDistMultiWallSpacer = U(100);
double dMaxLengthMultiWall = U(8000);

//Lifting dog settings
int nMaxNumberOfAttempts = 10;
PropDouble dMinDistToStud(0, U(28.5), T("Minimum distance to stud"));
dMinDistToStud.setReadOnly(TRUE);

PropString sHoleInStudAllowed(1, arSYesNo, T("Holes allowed at stud centre"),1);
int bHoleInStudAllowed = arNYesNo[arSYesNo.find(sHoleInStudAllowed,1)];

PropDouble dMinDistFirstHoleLiftingDogs(1, U(150), T("Minimum distance to first hole lifting-dogs"));
dMinDistFirstHoleLiftingDogs.setReadOnly(TRUE);
PropDouble dMaxDistFirstHoleLiftingDogs(2, U(350), T("Maximum distance to first hole lifting-dogs"));
dMaxDistFirstHoleLiftingDogs.setReadOnly(TRUE);

PropDouble dSpacingLiftingDogs(3, U(2000), T("Spacing lifting-dogs"));
dSpacingLiftingDogs.setReadOnly(TRUE);

PropDouble dMaxDistLastHoleLiftingDogs(4, U(1650), T("Maximum distance to last hole lifting-dogs"));
dMaxDistLastHoleLiftingDogs.setReadOnly(TRUE);

//MultiWall-Connection settings
int nNrOfHolesForMultiWallConnection = 2;
PropDouble dFirstDrillForMultiWallConnection(5, U(737), T("Height first hole for multi-wall connection"));
dFirstDrillForMultiWallConnection.setReadOnly(TRUE);
PropDouble dDistBetweenDrillsForMultiWallConnection(6, U(1300), T("Distance between the holes for multi-wall connection"));
dDistBetweenDrillsForMultiWallConnection.setReadOnly(TRUE);

//Single wall lifting settings
PropDouble dMinDistEdgeIndividualWall(7, U(150), T("Minimum distance to the edge lifting for individual wall"));
dMinDistEdgeIndividualWall.setReadOnly(TRUE);
PropDouble dMaxDistEdgeIndividualWall(8, U(350), T("Maximum distance to the edge lifting for individual wall"));
dMaxDistEdgeIndividualWall.setReadOnly(TRUE);

PropDouble dSpacingLiftingIndividualWall(9, U(2000), T("Spacing lifting for individual wall"));
dSpacingLiftingIndividualWall.setReadOnly(TRUE);

//Start insert - show dialog
if( _bOnInsert ){
	//if (insertCycleCount()>1) { eraseInstance(); return; }
	if (_kExecuteKey=="")
		showDialog("|_Default|");
	_Pt0 = getPoint(T("Select a point"));
}

//Set the multi-wall mode based on settings done during the showdialog
int bAutoMultiWallMode = arNYesNo[arSYesNo.find(sAutoMultiWallMode,0)];

//Continue insert - create satelite tsl's and erase this one, if on auto-multi-wall mode
if( _bOnInsert ){
	if( bAutoMultiWallMode ){
		PrEntity ssWallSF(T("Select the walls that belong to the module"), ElementWallSF());
		
		//Selection ended -> need 4 walls
		if( ssWallSF.go() ){
			Element arEl[] = ssWallSF.elementSet();
			
			//Check if there are 4 walls selected
			if( arEl.length() != 4 ){
				reportWarning(T("\nThere are 4 walls required when 'Automatic multiwalling' is turned on!"));
				eraseInstance();
				return;
			}
			//Get the element numbers
			String arSNumber[0];
			ElementWallSF arElWallSF[0];
			for( int i=0;i<arEl.length();i++ ){
				ElementWallSF  elWallSF = (ElementWallSF)arEl[i];
				arSNumber.append(elWallSF.number());
				arElWallSF.append(elWallSF);
			}
			//Order the selected walls based on number
			String sSort;
			ElementWallSF elSort;
			for(int s1=1;s1<arSNumber.length();s1++){
				int s11 = s1;
				for(int s2=s1-1;s2>=0;s2--){
					if( arSNumber[s11] < arSNumber[s2] ){
						sSort = arSNumber[s2];		arSNumber[s2] = arSNumber[s11];		arSNumber[s11] = sSort;
						elSort = arElWallSF[s2];		arElWallSF[s2] = arElWallSF[s11];		arElWallSF[s11] = elSort;
			
						s11=s2;
					}
				}
			}

			//Check if 'wall 1 and 3 + gap' are not over maximum length
			ElementWallSF el01 = arElWallSF[0];
			CoordSys csEl01 = el01.coordSys();
			Beam arBmEl01[] = el01.beam();
			Point3d arPtBmEl01[0];
			for( int i=0;i<arBmEl01.length();i++ ){
				arPtBmEl01.append(arBmEl01[i].realBody().allVertices());
			}
			Line lnEl01(csEl01.ptOrg(), csEl01.vecX());
			arPtBmEl01 = lnEl01.orderPoints(arPtBmEl01);
			double dEl01 = csEl01.vecX().dotProduct(arPtBmEl01[arPtBmEl01.length() - 1] - arPtBmEl01[0]);
			
			ElementWallSF el03 = arElWallSF[2];
			CoordSys csEl03 = el03.coordSys();
			Beam arBmEl03[] = el03.beam();
			Point3d arPtBmEl03[0];
			for( int i=0;i<arBmEl03.length();i++ ){
				arPtBmEl03.append(arBmEl03[i].realBody().allVertices());
			}
			Line lnEl03(csEl03.ptOrg(), csEl03.vecX());
			arPtBmEl03 = lnEl03.orderPoints(arPtBmEl03);
			double dEl03 = csEl03.vecX().dotProduct(arPtBmEl03[arPtBmEl03.length() - 1] - arPtBmEl03[0]);
			
			//Insert this tsl as satelites
			String sScriptName = scriptName();
			Vector3d vUcsX = _XU;
			Vector3d vUcsY = _YU;
			
			int arPropInt[0];
			double arPropDouble[0];
			arPropDouble.append(dMinDistToStud); //00
			arPropDouble.append(dMinDistFirstHoleLiftingDogs); //01
			arPropDouble.append(dMaxDistFirstHoleLiftingDogs); //02
			arPropDouble.append(dSpacingLiftingDogs); //03
			arPropDouble.append(dMaxDistLastHoleLiftingDogs); //04
			arPropDouble.append(dFirstDrillForMultiWallConnection); //05
			arPropDouble.append(dDistBetweenDrillsForMultiWallConnection); //06
			arPropDouble.append(dMinDistEdgeIndividualWall); //07
			arPropDouble.append(dMaxDistEdgeIndividualWall); //08
			arPropDouble.append(dSpacingLiftingIndividualWall); //09
			
			String arPropString[0];
			arPropString.append(sAutoMultiWallMode); //00
			arPropString.append(sHoleInStudAllowed); //01
				
			Point3d arPoints[0];
			GenBeam arGenBeams[0];
			Element arElements[0];
//reportNotice((el01.number()+": "+dEl01+"\n" + el03.number()+": "+dEl03 +"\n"+ dDistMultiWallSpacer));
			if( (dEl01 + dEl03 + dDistMultiWallSpacer) < dMaxLengthMultiWall ){
				//Element 1 and 3
				arElements.setLength(0);
				arElements.append(arElWallSF[0]);
				arElements.append(arElWallSF[2]);
				arPoints.setLength(0);
				arPoints.append(_Pt0);
				TslInst tsl01;
				tsl01.dbCreate(sScriptName, vUcsX, vUcsY, arGenBeams, arElements, arPoints, arPropInt, arPropDouble, arPropString);

				//Element 2 and 4
				arElements.setLength(0);
				arElements.append(arElWallSF[1]);
				arElements.append(arElWallSF[3]);
				arPoints.setLength(0);
				arPoints.append(_Pt0 - _YW * U(4000));
				TslInst tsl02;
				tsl02.dbCreate(sScriptName, vUcsX, vUcsY, arGenBeams, arElements, arPoints, arPropInt, arPropDouble, arPropString);
			}
			else{
				//Element 1 and 2
				arElements.setLength(0);
				arElements.append(arElWallSF[0]);
				arElements.append(arElWallSF[1]);
				arPoints.setLength(0);
				arPoints.append(_Pt0);
				TslInst tsl01;
				tsl01.dbCreate(sScriptName, vUcsX, vUcsY, arGenBeams, arElements, arPoints, arPropInt, arPropDouble, arPropString);

				//Element 3
				arElements.setLength(0);
				arElements.append(arElWallSF[2]);
				arPoints.setLength(0);
				arPoints.append(_Pt0 - _YW * U(4000));
				TslInst tsl02;
				tsl02.dbCreate(sScriptName, vUcsX, vUcsY, arGenBeams, arElements, arPoints, arPropInt, arPropDouble, arPropString);
				
				//Element 4
				arElements.setLength(0);
				arElements.append(arElWallSF[3]);
				arPoints.setLength(0);
				arPoints.append(_Pt0 - _YW * U(8000));
				TslInst tsl03;
				tsl03.dbCreate(sScriptName, vUcsX, vUcsY, arGenBeams, arElements, arPoints, arPropInt, arPropDouble, arPropString);
			}
			
			eraseInstance();
			return;
		}
	}
	else{
		_Element.append(getElement(T("Select the left wall")));
		_Element.append(getElement(T("Select the right wall <optional>")));
	}	
	
	return;
}

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

//Check length of element
if( _Element.length() == 0 ){
	eraseInstance();
	return;
}

//Display
Display dp(-1);
//dp.draw(scriptName(), _Pt0, _XW, _YW, 1, 0);

Display dpError(1);
dpError.textHeight(U(250));

Display dpProjection(-1);

//World coordSys
CoordSys csWorld(_PtW, _XW, _YW, _ZW);

//CoordSys left element
CoordSys csLeftElement = _Element[0].coordSys();

//Beams to drill
Beam arBmLiftingDog[_Element.length()];
Beam arBmMultiWallConnection[0];

//Go over elements - filter beams
for( int e=0;e<_Element.length();e++ ){
	//Selected element
	Element el = _Element[e];
	
	//CoordSys
	CoordSys csEl = el.coordSys();
	Vector3d vx = csEl.vecX();
	Vector3d vy = csEl.vecY();
	Vector3d vz = csEl.vecZ();
	
	//All beams
	Beam arBm[] = el.beam();
	
	//Filter horizontal and vertical beams
	Beam arBmHorizontalSorted[] = vy.filterBeamsPerpendicularSort(arBm);
	if( arBmHorizontalSorted.length() == 0 ){
		reportWarning(T("Element "+el.number()+" has no horizontal beam to drill"));
		return;
	}
	Beam arBmVerticalSorted[] = vx.filterBeamsPerpendicularSort(arBm);
	if( arBmVerticalSorted.length() == 0 ){
		reportWarning(T("Element "+el.number()+" has no vertical beams"));
		return;
	}
	
	//Beam to drill
	Beam bmHorizontalTop = arBmHorizontalSorted[arBmHorizontalSorted.length() - 1];
	arBmLiftingDog[e] = bmHorizontalTop;
	
	//Beams to drill for connecting 2 walls
	if( e==0 ){
		arBmMultiWallConnection.append(arBmVerticalSorted[arBmVerticalSorted.length() - 1]);
	}
	else{
		arBmMultiWallConnection.append(arBmVerticalSorted[0]);
	}
}

//-------------------
//          A
//-------------------
//Lifting dogs
//Store distances where new wall starts
double arDBetweenBeams[0];
//Store the corresponding transformations to transform from the projection area to the original location
CoordSys arCsProjectionToBeam[0];
//This beam
Beam arBeamForLiftingDog[0];

//Planeprofile that describes the possible area for the lifting dogs
PlaneProfile ppAreaLiftingDog(csWorld);
//Translation
double dTranslationX = 0;
//Planeprofile that describes the possible area for the individual wall
PlaneProfile ppAreaIndividualWall(csWorld);
Beam bmIndividualWall;

//Array used for element visualization
double arDElementTranslationForVisualization[_Element.length()];
//Find area to drill
for( int i=0;i<arBmLiftingDog.length();i++ ){
	//Beam
	Beam bm = arBmLiftingDog[i];
	//Element from beam
	Element el = bm.element();
	//CoordSys
	CoordSys csEl = el.coordSys();
	//Vectors
	Vector3d vx = csEl.vecX();
	Vector3d vy = csEl.vecY();
	Vector3d vz = csEl.vecZ();
	
	//Filter intersecting beams
	Beam arBmVerticalSorted[] = vx.filterBeamsPerpendicularSort(el.beam());
	Beam arBmVerticalIntersect[] = bm.filterBeamsCapsuleIntersect(arBmVerticalSorted);
	
	//Body of beam
	Body bdBm = bm.envelopeBody(FALSE, TRUE);
	//Length of beam
	double dBmX = bdBm.lengthInDirection(vx);
	//Start point of beam
	Point3d ptBmStart = bdBm.ptCen() - vx * .5 * dBmX;

	//Subtract intersecting vertical beams
	Body bdTotalVerticalIntersect;
	Body bdTotalMiddleOfStud;
	for( int j=0;j<arBmVerticalIntersect.length();j++ ){
		Beam bmVerticalIntersect = arBmVerticalIntersect[j];
		Body bdVerticalIntersect(
			bmVerticalIntersect.ptCen(),
			vx, vy, vz,
			bmVerticalIntersect.dD(vx) + 2 * dMinDistToStud, bmVerticalIntersect.solidLength(), bmVerticalIntersect.dD(vz),
			0, 1, 0
		);
		bdTotalVerticalIntersect.addPart(bdVerticalIntersect);
		Body bdMiddleOfStud(
			bmVerticalIntersect.ptCen(),
			vx, vy, vz,
			U(.01), bmVerticalIntersect.solidLength(), bmVerticalIntersect.dD(vz),
			0, 1, 0
		);
		bdTotalMiddleOfStud.addPart(bdMiddleOfStud);
	}
	if( bHoleInStudAllowed ){
		bdTotalVerticalIntersect.subPart(bdTotalMiddleOfStud);
	}
	bdBm.subPart(bdTotalVerticalIntersect);
	
	//Area for individual wall
	if( i==0 && _Element.length() == 2 ){
		ppAreaIndividualWall.unionWith(bdBm.shadowProfile(Plane(_PtW, _ZW)));
		bmIndividualWall = bm;
	}
	
	//bdBm.vis();
	//CoordSys of beam
	CoordSys csBm = bm.coordSys();
	CoordSys csBmToProjection = csBm;
	//Invert.. this results in a transformation from csBeam to csWorld
	csBmToProjection.invert();
	//Add a translation to the beginning of the beam
	//Translation is half the beam plus the gap between the multiwalls
	if( i>0 )dTranslationX += dDistMultiWallSpacer;
	//Used to visualize the elemnts
	arDElementTranslationForVisualization[i] = dTranslationX + vx.dotProduct(el.ptOrg() - ptBmStart);
	dTranslationX += .5 * dBmX;
	CoordSys csTranslation;
	csTranslation.setToTranslation(_XW * dTranslationX);
	csBmToProjection.transformBy(csTranslation);
	//Transform bdBm to that new location
	bdBm.transformBy(csBmToProjection);
	
	//dp.draw(bdBm);
	//Area for lifting dogs
	ppAreaLiftingDog.unionWith(bdBm.shadowProfile(Plane(_PtW, _ZW)));
	
	//Add the rest of the beam to the translation		
	dTranslationX += .5 * dBmX;
	//Store info for this beam
	arDBetweenBeams.append(dTranslationX + .5 * dDistMultiWallSpacer);
	CoordSys csProjectionToBeam = csBmToProjection;
	csProjectionToBeam.invert();
	arCsProjectionToBeam.append(csProjectionToBeam);
	arBeamForLiftingDog.append(bm);	
}
//Visualize
Point3d ptEndLiftingDogs = _PtW;
ptEndLiftingDogs.vis(1);
Point3d ptStartLiftingDogs = _PtW + _XW * dTranslationX;
ptStartLiftingDogs.vis(3);
LineSeg lnSeg(ptStartLiftingDogs, ptEndLiftingDogs);
//dp.draw(lnSeg);

//Remove invalid drill locations from the profile
//First drill (start on the right)
Point3d ptEdgeLiftingDogs = ptStartLiftingDogs - _XW * dMinDistFirstHoleLiftingDogs;
PLine plEdgeLiftingDogs(_ZW);
plEdgeLiftingDogs.createRectangle(LineSeg(ptEdgeLiftingDogs - _YW * U(100), ptEdgeLiftingDogs + _XW * 1.1 * dMinDistFirstHoleLiftingDogs + _YW * U(100)), _XW, _YW);
ppAreaLiftingDog.joinRing(plEdgeLiftingDogs, _kSubtract);
//Spacings
Point3d ptSpacingLiftingDogs = ptEdgeLiftingDogs;
double dRestValue = _XW.dotProduct(ptSpacingLiftingDogs - ptEndLiftingDogs);
while( dRestValue > 0 ){
	ptSpacingLiftingDogs -= _XW * dSpacingLiftingDogs;
	//Subtract spacing
	PLine plSpacingLiftingDogs(_ZW);
	plSpacingLiftingDogs.createRectangle(LineSeg(ptSpacingLiftingDogs - _YW * U(100), ptSpacingLiftingDogs + _XW * (dSpacingLiftingDogs - (dMaxDistFirstHoleLiftingDogs - dMinDistFirstHoleLiftingDogs)) + _YW * U(100)), _XW, _YW);
	ppAreaLiftingDog.joinRing(plSpacingLiftingDogs, _kSubtract);
	
	//Rest value
	dRestValue = _XW.dotProduct(ptSpacingLiftingDogs - ptEndLiftingDogs);
}
//Check if an extra frame is needed.
if( (dRestValue - (dMaxDistFirstHoleLiftingDogs - dMinDistFirstHoleLiftingDogs)) > (dMaxDistLastHoleLiftingDogs - dSpacingLiftingDogs) ){
	reportWarning(T("\nExtra frame needed!\nLast hole is between 1650 and 2000 mm from the edge."));
}
dp.draw(ppAreaLiftingDog);

//Lifting dogs
Point3d arPtLiftingDog[0];
Point3d ptLiftingDog = ppAreaLiftingDog.closestPointTo(ptStartLiftingDogs);
double dDistToEndLiftingDogs = _XW.dotProduct(ptLiftingDog - ptEndLiftingDogs);
int nNrOfAttempts = 0;
int nIndexExtraFrame = -1;
Point3d arPtLiftingDogsExtraFrame[0];
//Used as a correction value if one of the holes is not at the right location
double dCorrection;
String sMessage;
while( dDistToEndLiftingDogs > 0 ){
	//Add point for lifting dog
	arPtLiftingDog.append(ptLiftingDog);
	ptLiftingDog.vis(nNrOfAttempts);
	//next lifting dog
	ptLiftingDog -= _XW * dSpacingLiftingDogs;
	ptLiftingDog.vis(nNrOfAttempts);
	
	//Used to find the closest point in the right direction
	PLine plRestOfTheArea(_ZW);
	plRestOfTheArea.createRectangle(LineSeg(ptLiftingDog - _YW * U(100), ptLiftingDog + _YW * U(100) - _XW * U(8000)), _XW, _YW);
	PlaneProfile ppRestOfTheAreaLiftingDog(plRestOfTheArea);
	ppRestOfTheAreaLiftingDog.intersectWith(ppAreaLiftingDog);
	
	//Distance to end of lifting dogs 
	dDistToEndLiftingDogs = _XW.dotProduct(ptLiftingDog - ptEndLiftingDogs);
	if( dDistToEndLiftingDogs < 0 ){
		if( dDistToEndLiftingDogs > (dMaxDistLastHoleLiftingDogs - dSpacingLiftingDogs) ){
			dCorrection += dDistToEndLiftingDogs - (dMaxDistLastHoleLiftingDogs - dSpacingLiftingDogs);
			nNrOfAttempts++;
			sMessage = T("The distance from the last hole to the edge of the element is more than the maximum distance allowed.");
			if( !bHoleInStudAllowed ){
				sMessage += TN("Retry with the option 'Allow holes in stud centre' set to 'Yes'!");
			}
			else{
				sMessage += TN("Extra frame needed at the beginning of wall ")+_Element[0].number() + "!";
				if( nIndexExtraFrame == -1 ){
					nIndexExtraFrame = nNrOfAttempts;
					arPtLiftingDogsExtraFrame.setLength(0);
					arPtLiftingDogsExtraFrame.append(arPtLiftingDog);
				}
			}
			ptLiftingDog = ppAreaLiftingDog.closestPointTo(ptStartLiftingDogs) - _XW * dCorrection;
			arPtLiftingDog.setLength(0);
			if( abs(_XW.dotProduct(ptStartLiftingDogs - ptLiftingDog)) > dMaxDistFirstHoleLiftingDogs ){
				nNrOfAttempts = nMaxNumberOfAttempts + 1;
				arPtLiftingDog.append(arPtLiftingDogsExtraFrame);
			}
			
			dDistToEndLiftingDogs = _XW.dotProduct(ptLiftingDog - ptEndLiftingDogs);
		}
		else{
			break;
		}
	}
	else{
		//Check if point is on or in profile
		if( ppAreaLiftingDog.pointInProfile(ptLiftingDog) == _kPointOutsideProfile ){
			dCorrection += _XW.dotProduct(ptLiftingDog - ppRestOfTheAreaLiftingDog.closestPointTo(ptLiftingDog));
			nNrOfAttempts++;
			sMessage = T("No possible solution could be found.");
			if( !bHoleInStudAllowed ){
				sMessage += TN("Retry with the option 'Holes in stud centre' turned on!");
			}
			else{
				if( nIndexExtraFrame == -1 ){
					sMessage += TN("Redistribute the studs!");
				}
				else{
					sMessage += TN("Extra frame needed at the beginning of wall ")+_Element[0].number() + "!";
				}
			}
			
			ptLiftingDog = ppAreaLiftingDog.closestPointTo(ptStartLiftingDogs) - _XW * dCorrection;
			arPtLiftingDog.setLength(0);
			if( abs(_XW.dotProduct(ptStartLiftingDogs - ptLiftingDog)) > dMaxDistFirstHoleLiftingDogs ){
				nNrOfAttempts = nMaxNumberOfAttempts + 1;
				arPtLiftingDog.append(arPtLiftingDogsExtraFrame);
			}	
		}
	}	
		
	if( nNrOfAttempts > nMaxNumberOfAttempts ){
		reportWarning(sMessage);
		dpError.draw("X", _Pt0, _XW, _YW, -2, 0);
		break;
	}
}

Point3d arPtAHoles[0];
for (int i=0;i<arPtLiftingDog.length();i++ ){
	Point3d ptLiftingDog = arPtLiftingDog[i];
	Point3d ptAHole = ptLiftingDog;
	ptAHole.transformBy(arCsProjectionToBeam[0]);

	arPtAHoles.append(ptAHole);
	
	LineSeg lnSeg(ptLiftingDog, ptLiftingDog + _YW * U(100));
	//dp.draw(lnSeg);
	
	for( int j=0;j<arDBetweenBeams.length();j++ ){
		double dBetweenBeams = arDBetweenBeams[j];
		CoordSys csProjectionToBeam = arCsProjectionToBeam[j];
		Beam beamForLiftingDog = arBeamForLiftingDog[j];
		
		if( _XW.dotProduct(ptLiftingDog - ptEndLiftingDogs) < dBetweenBeams ){
			ptLiftingDog.transformBy(csProjectionToBeam);
			ptLiftingDog.vis(i);
			
			Drill liftingDog(ptLiftingDog - _ZW * U(100), ptLiftingDog + _ZW * U(100), .5 * dDiameterDrill);
			beamForLiftingDog.addTool(liftingDog);
			
			break;
		}
	}
}

//-------------------
//          B
//-------------------
//MultiWallConnection
Point3d arPtBHoles[0];
if( arBmMultiWallConnection.length() == 2 ){
	for( int i=0;i<arBmMultiWallConnection.length();i++ ){
		Beam bm = arBmMultiWallConnection[i];
		//Element of this beam
		Element el = bm.element();
		//CoordSys of this element
		CoordSys csEl = el.coordSys();
		Vector3d vx = csEl.vecX();
		Vector3d vy = csEl.vecY();
		Vector3d vz = csEl.vecZ();
		
		//Point to drill;
		Point3d ptDrill = bm.ptCen() + vy * (vy.dotProduct(el.ptOrg() - bm.ptCen()) + dFirstDrillForMultiWallConnection);
		for( int j=0;j<nNrOfHolesForMultiWallConnection;j++ ){
			Point3d ptThisDrill = ptDrill + vy * j * dDistBetweenDrillsForMultiWallConnection;
			if( i==0 ){
				arPtBHoles.append(ptThisDrill);
			}
			
			Drill drill(ptThisDrill - vx * U(100), ptThisDrill + vx * U(100), .5 * dDiameterDrill);
			bm.addTool(drill);
		}
	}
}

//-------------------
//          C
//-------------------
//Individual wall
Point3d arPtCHoles[0];
if( _Element.length() == 2 ){
	Element el = _Element[0];
	//CoordSys
	CoordSys csEl = el.coordSys();
	Vector3d vx = csEl.vecX();
	Vector3d vy = csEl.vecY();
	Vector3d vz = csEl.vecZ();
	
	//Body of beam on top of individual wall
	Body bdBmIndividual = bmIndividualWall.envelopeBody(FALSE, TRUE);
	//Start and end point
	double dBdLength = bdBmIndividual.lengthInDirection(vx);
	Point3d ptStartIndividual = bdBmIndividual.ptCen() - vx * .5 * dBdLength;
	Point3d ptEndIndividual = bdBmIndividual.ptCen() + vx * .5 * dBdLength;
	
	//Prefered distance to the edge
	double dPreferedEdgeDistance = .5 * (dBdLength - dSpacingLiftingIndividualWall);
	//Ideal drill location
	Point3d arPtIndividual[] = {
		ptStartIndividual + vx * dPreferedEdgeDistance,
		ptEndIndividual - vx * dPreferedEdgeDistance
	};
	
	//Remove invalid drill locations from the profile
	//Edge start
	Point3d ptEdgeIndividualWall = ptStartIndividual + vx * dMinDistEdgeIndividualWall;
	PLine plEdgeIndividualWall(_ZW);
	plEdgeIndividualWall.createRectangle(LineSeg(ptEdgeIndividualWall - vz * U(100), ptEdgeIndividualWall - vx * 1.1 * dMinDistEdgeIndividualWall + vz * U(100)), vx, vz);
	plEdgeIndividualWall.vis(1);
	ppAreaIndividualWall.joinRing(plEdgeIndividualWall, _kSubtract);
	//Edge end
	ptEdgeIndividualWall = ptEndIndividual - vx * dMinDistEdgeIndividualWall;
	plEdgeIndividualWall.createRectangle(LineSeg(ptEdgeIndividualWall - vz * U(100), ptEdgeIndividualWall + vx * 1.1 * dMinDistEdgeIndividualWall + vz * U(100)), vx, vz);
	plEdgeIndividualWall.vis(3);
	ppAreaIndividualWall.joinRing(plEdgeIndividualWall, _kSubtract);
	//In between
	PLine plInBetween(_ZW);
	plInBetween.createRectangle(LineSeg(ptStartIndividual - vz * U(100) + vx * dMaxDistEdgeIndividualWall, ptEndIndividual + vz * U(100) - vx * dMaxDistEdgeIndividualWall), vx, vz);
	plInBetween.vis(5);
	ppAreaIndividualWall.joinRing(plInBetween, _kSubtract);
	PlaneProfile pp = 	ppAreaIndividualWall;
	pp.transformBy(vy * vy.dotProduct(bmIndividualWall.ptCen() - ppAreaIndividualWall.coordSys().ptOrg()));
	pp.vis(1);
	
	int bAllDrillsForIndividualWallAreValid = FALSE;
	nNrOfAttempts = 0;
	dCorrection = 0;
	sMessage = "";
	for( int i=0;i<arPtIndividual.length();i++ ){
		Point3d ptIndividual = arPtIndividual[i];
		ptIndividual.vis(i);
		
		if( ppAreaIndividualWall.pointInProfile(ptIndividual) == _kPointOutsideProfile ){
			dCorrection = vx.dotProduct(ptIndividual - ppAreaIndividualWall.closestPointTo(ptIndividual));
			nNrOfAttempts++;
			sMessage = T("No possible solution for the single wall lifting could be found.\nRedistribute the studs!");

			if( nNrOfAttempts == 1 ){
				Point3d pt = ptStartIndividual + vx * dMinDistEdgeIndividualWall;
				arPtIndividual[0] = pt + vx * vx.dotProduct(ppAreaIndividualWall.closestPointTo(pt) - pt);
				for( int j=1;j<arPtIndividual.length();j++ ){
					arPtIndividual[j] = arPtIndividual[0] + vx * dSpacingLiftingIndividualWall;
				}
			}
			else{
				for( int j=0;j<arPtIndividual.length();j++ ){
					arPtIndividual[j] -= vx * dCorrection;
				}
			}

			i = -1;
		}
		
		if( nNrOfAttempts > nMaxNumberOfAttempts ){
			reportWarning(sMessage);
			arPtIndividual.setLength(0);
			break;
		}
		
		bAllDrillsForIndividualWallAreValid = TRUE;
	}
	
	if( bAllDrillsForIndividualWallAreValid ){
		for( int i=0;i<arPtIndividual.length();i++ ){
			Point3d ptIndividual = arPtIndividual[i];
			arPtCHoles.append(ptIndividual);
		
			Drill drillIndividualWall(ptIndividual - _ZW * U(100), ptIndividual + _ZW * U(100), .5 * dDiameterDrill);
			bmIndividualWall.addTool(drillIndividualWall);
		}
	}
}

//Show multiwall
//World to _Pt0
CoordSys csWorldToPt0(_Pt0, _XW, _YW, _ZW);
for( int e=0;e<_Element.length();e++ ){
	//Element
	Element el = _Element[e];
	
	//Element coordSys
	CoordSys csEl = el.coordSys();
	csEl.vis();
	
	//Translation
	double dTranslation = arDElementTranslationForVisualization[e];
	CoordSys csTranslation;
	csTranslation.setToTranslation(_XW * dTranslation);
	//Complete translation from element to projection location
	CoordSys csElToProjection = csEl;
	csElToProjection.invert();
	csElToProjection.transformBy(csWorldToPt0);
	csElToProjection.transformBy(csTranslation);
	
	//GenBeams
	GenBeam arGBm[] = el.genBeam();
	for( int i=0;i<arGBm.length();i++ ){
		GenBeam gBm = arGBm[i];
		Body bdGBm = gBm.realBody();
		
		bdGBm.transformBy(csElToProjection);
		dpProjection.elemZone(el, gBm.myZoneIndex(), 'Z');
		dpProjection.color(gBm.color());
		dpProjection.draw(bdGBm);
	}	
}

double dTranslation = arDElementTranslationForVisualization[0];
CoordSys csTranslation;
csTranslation.setToTranslation(_XW * dTranslation);
CoordSys csDrillsToProjection = csLeftElement;
csDrillsToProjection.invert();
csDrillsToProjection.transformBy(csWorldToPt0);
csDrillsToProjection.transformBy(csTranslation);

dp.textHeight(U(100));

//A - holes
for( int i=0;i<arPtAHoles.length();i++ ){
	Point3d ptAHole = arPtAHoles[i];
	ptAHole.transformBy(csDrillsToProjection);
	LineSeg lnSeg(ptAHole, ptAHole + _YW * U(90));
	dp.draw(lnSeg);
	dp.draw("A", ptAHole + _YW * U(100), _XW, _YW, 0, 1);
}

//B - holes
for( int i=0;i<arPtBHoles.length();i++ ){
	Point3d ptBHole = arPtBHoles[i];
	ptBHole.transformBy(csDrillsToProjection);
	LineSeg lnSeg(ptBHole, ptBHole + _XW * U(145));
	dp.draw(lnSeg);
	dp.draw("B", ptBHole + _XW * U(72.5) + _YW * U(10), _XW, _YW, 0, 1);
}

//C - holes
for( int i=0;i<arPtCHoles.length();i++ ){
	Point3d ptCHole = arPtCHoles[i];
	ptCHole.transformBy(csDrillsToProjection);
	LineSeg lnSeg(ptCHole, ptCHole + _YW * U(90));
	dp.draw(lnSeg);
	dp.draw("C", ptCHole + _YW * U(100), _XW, _YW, 0, 1);
}



#End
#BeginThumbnail





#End
