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
Unit (1,"mm");

PropInt nNrOfBrackets(0,1,T("Number of brackets"));

if( _bOnInsert ){
	_Element.append(getElement(T("Select an element")));
	while( ((ERoofPlane)_Element[0]).bIsValid() ){
		_Element.setLength(0);
		_Element.append(getElement(T("Select an element not a roofplane")));
	}
	showDialogOnce();
	return;
}

if( _Element.length()==0 ){
	reportMessage(T("!No elements selected"));
	eraseInstance();
	return;
}

//Selected element.
Element el = _Element[0];

//List of beams.
Beam arBm[] = el.beam();

int arNBmTypes[] = {
	_kDakCenterJoist,
	_kDakLeftEdge,
	_kDakRightEdge
};

String strScriptName = "Corus-JAB Floor Bracket (single)"; // name of the script
Vector3d vecUcsX(1,0,0);
Vector3d vecUcsY(0,1,0);
Beam lstBeams[0];
Element lstElements[0];
Point3d lstPoints[0];
int lstPropInt[0];
double lstPropDouble[0];
String lstPropString[0];

TslInst arTsl[] = el.tslInst();
for( int i=0;i<arTsl.length();i++ ){
	TslInst tsl = arTsl[i];
	if( tsl.scriptName() == strScriptName ){
		tsl.dbErase();
	}
}

//Loop over all beams
for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];
	Point3d ptMin = bm.ptRef() + bm.vecX() * bm.dLMin();
	lstBeams.setLength(0);
	lstPropString.setLength(0);
	if( bm.name("beamcode").token(0) == "EB" )continue;
	if( arNBmTypes.find(bm.type()) != -1 ){
		//bm has JAB floor bracket
		if( bm.type() == _kDakCenterJoist ){
			lstPropString.append("Bracket A");
		}
		else{
			lstPropString.append("Bracket B");
		}
		lstBeams.append(bm);
		for( int j=0;j<nNrOfBrackets;j++ ){
			lstPoints.setLength(0);		
			lstPoints.append(ptMin + bm.vecX() * (j+1)/(nNrOfBrackets + 1) * bm.dL());
			
			TslInst tsl;
			tsl.dbCreate( strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString );
		}
	}
}

eraseEntity();
#End
#BeginThumbnail

#End
