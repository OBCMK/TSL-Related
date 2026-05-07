#Version 8
#BeginDescription
Insert Floor Lifting Hole TSLs in selected floor cassettes.
V1.2


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
// ##################################################################
// Script			: Space4 - Insert Floor Lifting Holes
// Description	: Applies staple lines to walls.
// Author		: DRT
// Date			: July 2006
// ------------------------------------------------------------------------------------------------------------------------------------
// Changes:
// ---------------
// Date		Change By		Description
// ------------------------------------------------------------------------------------------------------------------------------------
// 16/11/2009 CS-Ver1.2			Upgraded TSL to include flexibility of Grip points 2 point and all point movement, Depth of lifting hole defaulted to 22mm
// ##################################################################

// ---------------------------------------------------------------------------------------------------------------------------------------
// Unit Definitions
// ---------------------------------------------------------------------------------------------------------------------------------------
Unit(1,"mm"); // script uses mm

// ---------------------------------------------------------------------------------------------------------------------------------------
// Properties
// ---------------------------------------------------------------------------------------------------------------------------------------
// Setup Properties.
String arSYesNo[]= {T("No"),T("Yes")};
int arNYesNo[]={_kNo, _kYes};

PropInt nZoneIndex(0,1,T("Zone index"));

PropDouble dDepth(0,U(22),T("Lifting hole depth"));
PropDouble dAngle(1,U(45),T("Lifting hole angle"));
PropDouble dLength(2, U(80), T("Lifting hole length:"));
PropDouble dBeamDistance(3, U(50), T("Distance from beams:"));
PropDouble dSheetDistance(4, U(150), T("Distance from boards:"));

PropInt nToolingIndex(1,0,T("Tooling index"));

String arSSide[]= {T("Left"),T("Right")};
int arNSide[]={_kLeft, _kRight};
PropString strSide(0,arSSide,T("Side"));
int nSide = arNSide[arSSide.find(strSide,0)];

String arSTurn[]= {T("Against course"),T("With course")};
int arNTurn[]={_kTurnAgainstCourse, _kTurnWithCourse};
PropString strTurn(1,arSTurn,T("Turning direction"));

int nTurn = arNTurn[arSTurn.find(strTurn,0)];
PropString strOShoot(2,arSYesNo,T("Overshoot"));

int nOShoot = arNYesNo[arSYesNo.find(strOShoot,0)];
PropString strVacuum(3,arSYesNo,T("Vacuum"));
int nVacuum = arNYesNo[arSYesNo.find(strVacuum,0)];
PropString strTwoPointUnlock(4,arSYesNo,T("Unlock two points parallel to element"));
int nTwoPointUL=arNYesNo[arSYesNo.find(strTwoPointUnlock,0)];
PropString strAllPointUnlock(5,arSYesNo,T("Unlock all points"));
int nAllPointUL=arNYesNo[arSYesNo.find(strAllPointUnlock,0)];
PropInt nNoNailZoneDimension(2,U(100),T("'No Nail Zone width"));

// ---------------------------------------------------------------------------------------------------------------------------------------
// On Insert....
// ---------------------------------------------------------------------------------------------------------------------------------------
if (_bOnInsert) {

	// the constructor of PrEntity requires a type of entity. Here we use Element()
	PrEntity ssE("\nSelect elements",Element());
	if (ssE.go()) { // let the prompt class do its job, only one run

		_Element = ssE.elementSet(); 
		
		// Make the insertion point the origin of the first element selected.
		if (_Element.length() == 0) {
			// No elements selected then blow this instance away!
			eraseInstance();
			return;
		}
		
		// Allow user to change property values.
		showDialog();

		Beam lstBeams[0];
		Point3d lstPoints[0];
 		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
		// Properties
		lstPropInt.append(nZoneIndex);
		lstPropDouble.append(dDepth);
		lstPropDouble.append(dAngle);
		lstPropDouble.append(dLength);
		lstPropDouble.append(dBeamDistance);
		lstPropDouble.append(dSheetDistance);
		lstPropInt.append(nToolingIndex);
		lstPropString.append(strSide);
		lstPropString.append(strTurn);
		lstPropString.append(strOShoot);
		lstPropString.append(strVacuum);
		lstPropString.append(strTwoPointUnlock);
		lstPropString.append(strAllPointUnlock);				
		lstPropInt.append(nNoNailZoneDimension);
			
		String strScriptName = "Space4 - Floor Lifting Holes";
		// Attach a TSL to each selected element.
		for(int k = 0; k < _Element.length(); k++) {
			TslInst tsl;
			Element lstElements[0];	
			lstElements.append(_Element[k]);
			tsl.dbCreate(strScriptName, _XU,_YU,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString ); // create new instance
		}

	}
	eraseInstance();
	return;
}


#End
#BeginThumbnail



#End
