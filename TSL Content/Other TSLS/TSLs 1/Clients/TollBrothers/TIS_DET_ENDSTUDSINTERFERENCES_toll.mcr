#Version 8
#BeginDescription
Verison 1.2 this was only to trigger updates
Verison 1.1 Will insert TIS_WAF_Component if deletes a component stud
Version 1.0 Will check the end studs for interferences


RL; 18/08/05;  Version 1.0
Version 1.1 ; Added option not to cut plates. Also added _Map to erase beams when pocket is moved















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
Unit (1,"inch");

//	Select Element And A Point
if (_bOnInsert){
	if( insertCycleCount()>1)eraseInstance();
	_Element.append(getElement());
}

//	If There Is A Element Selected, Continue. Otherwise Quit
if (_Element.length() == 0){
	eraseInstance();return;
}			

//	Set Element And Element Co-Ordinate System
Element el = _Element[0];
Beam arBm[] = el.beam();


//Creat an array of beams to split
Beam arBmEnds[0];
Beam arBmMods[0];
for (int i=0; i<arBm.length();i++){
	if(arBm[i].type()==_kSFStudLeft || arBm[i].type()==_kSFStudRight){	
		arBmEnds.append(arBm[i]);
	}
	else if(arBm[i].module() != ""){
		arBmMods.append(arBm[i]);
	}
}


for (int e=0; e<arBmEnds.length();e++){
	for (int m=0; m<arBmMods.length();m++){
		if(arBmEnds[e].realBody().hasIntersection(arBmMods[m].realBody()))
		{
			
			
			if(arBmEnds[e].module()!= ""){
				Beam arBmToRenameMod[0];
				
				
				for (int j=0; j<arBm.length();j++){
					
					if(arBm[j].module()==arBmEnds[e].module() && arBm[j].handle()!=arBmEnds[e].handle()){	
						arBmToRenameMod.append(arBm[j]);
					}
				}
	
				TslInst tsl;
				String sScriptName ="TIS_WAF_COMPONENT_DETAILS"; // name of the script
							
				Vector3d vecUcsX = _XW;
				Vector3d vecUcsY = _YW;
				Beam lstBeams[0];
				lstBeams.append(arBmToRenameMod);
				Entity lstEnts[0];
				Point3d lstPoints[0];
				int lstPropInt[0];
				double lstPropDouble[0];
				String lstPropString[0];
				int bForceModelSpace = TRUE;
				
				tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,lstPropInt, lstPropDouble,lstPropString,bForceModelSpace ); 
			
			
				arBmEnds[e].dbErase();
			}
			else arBmEnds[e].dbErase();
		}
	}
}


eraseInstance();



#End
#BeginThumbnail



#End
