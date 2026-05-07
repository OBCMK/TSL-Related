#Version 8
#BeginDescription
Version 1.1 Change Scriptname in the code and set a display in the element
Cuts sheeting at certain heigth from bottom along all the wall (bottom part of sheeting is deleted)

v1.0: 15-Mar-2007: David Rueda (dr@hsb-cad.com) 

*************************************************************************
 COPYRIGHT
 ---------
 Copyright (C) 2007 by
 hsbSOFT N.V.
 ECUADOR

 The program may be used and/or copied only with the written
 permission from hsbSOFT N.V., or in accordance with
 the terms and conditions stipulated in the agreement/contract
 under which the program has been supplied.
 All rights reserved.
*************************************************************************



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
//Units
U(25,1);

//Properties
PropDouble dShHeight(0,U(304,12),"Sheeting height");
int arUserZones[] = {10,9,8,7,6,1,2,3,4,5};
int arRealZones[] = {-5,-4,-3,-2,-1,1,2,3,4,5};
PropInt nUserZone(0, arUserZones, "Sheeting Zone",5);

if(_bOnInsert){
	
	showDialogOnce("_Default");// Must be here before PrEntity selection, otherwise won't clone itself

	PrEntity ssE("\nSelect a set of elements",Element());
	if (ssE.go())
	{
		Entity ents[0]; 
		ents = ssE.set(); 
		// turn the selected set into an array of elements
		for (int i=0; i<ents.length(); i++)
		{
			if (ents[i].bIsKindOf(Wall()))
			{
				Element el = (Element)ents[i]; // cast the entity to a element    
				_Element.append(el);
			}
		}
	}
	
	//PREPARE TO CLONING
	// declare tsl props 
	TslInst tsl;
	String sScriptName = "TIS_HD_SplitSheetingFromBottom";

	Vector3d vecUcsX = _XW;
	Vector3d vecUcsY = _YW;
	Beam lstBeams[0];
	Entity lstEnts[1];
	Point3d lstPoints[1];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
	
	lstPropInt.append(nUserZone);
	lstPropDouble.append(dShHeight);
	
	for(int i=0; i<_Element.length();i++){
		lstEnts[0] = _Element[i];
			tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,lstPropInt, lstPropDouble,lstPropString );  	
	}
	eraseInstance();
	return;
	
}//END _bOnInsert

//Checking element selected
if(_Element.length()==0){
	eraseInstance();
	return;
}

assignToElementGroup(_Element0);
setDependencyOnEntity(_Element0);

// Convert the entered user zone i.e. 9 8 7 6-0-1 2 3 4 5 to the TSL zone -5 -4 -3 -2 -1-0-1 2 3 4 5
//int nZone = arRealZones[arUserZones.find(nUserZone)];
int nZoneIndex = arRealZones[arUserZones.find(nUserZone)];

Element el=_Element0;
CoordSys csEl=el.coordSys();
Vector3d vx=csEl.vecX();
Vector3d vy=csEl.vecY();
Vector3d vz=csEl.vecZ();
_Pt0=csEl.ptOrg();

//Get all sheets of wall
Sheet arSh[]  = el.sheet();

// No sheets then nothing to do.
if (arSh.length()==0){
	return;	
}

Sheet arShToCut[0];
for( int i=0;i<arSh.length();i++ ){
	Sheet sh = arSh[i];
	if( sh.myZoneIndex()==nZoneIndex ){
		arShToCut.append(sh);
	}
}
if( arShToCut.length() == 0 ){
	return; //Stop executing script if length of sheets to nail is zero.
}

//Defining cut
Point3d ptCut=_Pt0+vy*dShHeight;
Cut ct(ptCut,-vy);
for(int i=0; i<arShToCut.length();i++){
	Sheet sh=arShToCut[i];
	sh.addTool(ct,TRUE);
}

Display dp(arSh[0].color());
dp.textHeight(U(1.5));
dp.draw("Strapping",_Pt0+vy*dShHeight/2,el.vecX(),el.vecY(),1.2,1.2);




#End
#BeginThumbnail




#End
