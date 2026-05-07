#Version 7
#BeginDescription
Kr: 19-6-06: select sheeting and add them to a group, and a certain zone.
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

Group arGroups[] = Group().allExistingGroups();
String arGroupNames[0];
for (int g=0; g<arGroups.length(); g++) arGroupNames.append(arGroups[g].name());
int nIndCurrent = arGroupNames.find(_kCurrentGroup.name());
PropString pGroup(0,arGroupNames,T("|Group to add entities to|"),nIndCurrent);

int arZones[]={-5,-4,-3,-2,-1,0,1,2,3,4,5};
PropInt pZone(0,arZones,T("|Zone to add entities to|"),5);

String arYesNo[] = {T("|No|"),T("|Yes|")}; // indices are 0 and 1, FALSE and TRUE
PropString pExcl(1,arYesNo,T("|Add entities exclusively|"));

if (_bOnInsert) {
	
	showDialog();
	
	PrEntity ssS(T("\n|Select sheeting|"),Sheet());
	String strGroup = pGroup;
	Group grp(strGroup);
	
	int bAddExclusive = arYesNo.find(pExcl);

	if (ssS.go()) { 
   		Sheet shSet[0]; 
   		shSet= ssS.sheetSet(); 

    	for (int i=0; i<shSet.length(); i++) {
       	grp.addEntity(shSet[i],bAddExclusive,0,'Z'); // first add to zone 0, to make sure the Z0 layer exists
      	 	grp.addEntity(shSet[i],bAddExclusive,pZone,'Z');
    	}
	}
	return;
}

eraseInstance();
#End
#BeginThumbnail

#End
