#Version 7
#BeginDescription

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
Unit(1,"mm");

String sPly = T("Plywood");
String sOSB = T("OSB");
String sOSB3 = T("OSB3");
String Types[] = {sPly,sOSB,sOSB3   };
PropString sMat(0,Types,"Select Material Type");
	sMat.setDescription("Defines the Sheet Material that you want to use.");
double ardThickness[] = {9,9.5,10,12,15,18};
PropDouble dThick(0,ardThickness,T("Thickness"));
	dThick.setDescription("Defines the Sheet Material Thickness that you want to use.");
double ardWidth[] = {1200,1220};
PropDouble dWidth(1,ardWidth,T("Width"));
	dWidth.setDescription("Defines the Sheet Material Width that you want to use.");
double ardHeight[] = {2400,2440,2700};
PropDouble dHeight(2,ardHeight,T("Height"));
	dHeight.setDescription("Defines the Sheet Material Height that you want to use.");
PropInt nColor (0,3,T("Color"));
	nColor.setDescription("Defines the Sheet Material Colour that you want to use.");

//Insert done in script
if(_bOnInsert){
	//Select a set of elements
	PrEntity ssE("\nSelect a set of elements",Element());
	if (ssE.go()) { // let the prompt class do its job, only one run
		Entity ents[0]; // the PrEntity will return a list of entities, and not elements
		// copy the list of selected entities to a local array: for performance and readability
		ents = ssE.set(); 

		// turn the selected set into an array of elements
		for (int i=0; i<ents.length(); i++) {
			Element el = (Element)ents[i]; // cast the entity to a element    
			_Element.append(el);
		}
	}

	//Showdialog
	showDialogOnce();
  
	//Return to drawing
	return;
}

//Check if there are elements selected.
if(_Element.length() == 0){eraseInstance(); return;}

String strScriptName = "Assign Sheeting Material to Zone 1(Slave)"; // name of the script
Vector3d vecUcsX(1,0,0);
Vector3d vecUcsY(0,1,0);

Beam lstBeams[0];
Element lstElements[0];
Point3d lstPoints[0];

String lstPropString[0];
lstPropString.append(sMat);
double lstPropDouble[0];
lstPropDouble.append(dThick);
lstPropDouble.append(dWidth);
lstPropDouble.append(dHeight);
int lstPropInt[0];
lstPropInt.append(nColor);

for( int e=0;e<_Element.length();e++ ){
	lstElements.setLength(0);
	lstElements.append(_Element[e]);
	
	TslInst tsl;
	tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints,lstPropInt, lstPropDouble, lstPropString ); // create new instance
}

eraseInstance();










#End
#BeginThumbnail

#End
