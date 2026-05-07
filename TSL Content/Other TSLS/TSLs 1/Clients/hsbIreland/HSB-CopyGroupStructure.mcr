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
String sCurrentGrpName;
String sNewGroupName;

String arSCharCheck[0];
arSCharCheck.append("/");
arSCharCheck.append("\\");

if( _bOnInsert ){
	if (insertCycleCount()>1) {
		eraseInstance();
		return;
	}
	reportMessage("\nCheck if group where copy is taken from is set current."); 
	PrEntity ssE("Select a set of entities");
	if(ssE.go()){
		_Entity.append(ssE.set());
	}

	sCurrentGrpName = _kCurrentGroup;
	
	if( sCurrentGrpName == ""){
		reportError("No current group selected.");
	}
	else if( sCurrentGrpName.find("\\",0) != -1 ){
		reportError("Set group current at house level.");
	}
	else{
		reportMessage("Copy is taken from " + sCurrentGrpName);
	}
	
	sNewGroupName = getString("Enter new groupname");
	
	int bInvalidGrpName = FALSE;
	for(int i=0;i<arSCharCheck.length();i++){
		String sCheck = arSCharCheck[i];
		if( sNewGroupName.find(sCheck,0) != -1 ){
			bInvalidGrpName = TRUE;
			break;
		}
	}
	if( sNewGroupName == "" || bInvalidGrpName){
		reportError("Invalid groupname.");
	}
}
PropString sCurrentGrp(0, sCurrentGrpName, "New groupname");
PropString sNwGrp(1, sNewGroupName, "New groupname");
if(_bOnInsert){
	return;
}


if(_Entity.length()==0){
	eraseInstance();
	return;
}
reportMessage("Nr of entities selected: "+_Entity.length());

Group grCurrentGrp((String)sCurrentGrp);
Group grNwGrp((String)sNwGrp);
grNwGrp.dbCreate();

Group arSubGrp[] = grCurrentGrp.subGroups(TRUE);
for(int i=0;i<arSubGrp.length();i++){
	String sLevel1 = arSubGrp[i].namePart(1);
	if( sLevel1 == "" )continue;
	Group gr1((String)sNwGrp + "\\" + sLevel1);
	gr1.dbCreate();

	String sLevel2 = arSubGrp[i].namePart(2);
	if( sLevel2 == "" )continue;
	Group gr2((String)sNwGrp + "\\" + sLevel1 + "\\" + sLevel2);
	gr2.dbCreate();	
}

Entity arEnt[0];
arEnt.append( _Entity );
for(int i=0;i<arEnt.length();i++){
	Entity ent = arEnt[i];
	Group arGrp[] = ent.groups();
	for(int j=0;j<arGrp.length();j++){
		Group grp = arGrp[j];
		String sLevel0 = grp.namePart(0);
		String sLevel1 = grp.namePart(1);
		String sLevel2 = grp.namePart(2);		
		
		if( sLevel0 == sCurrentGrp ){
			Group grpToAddEntExclTo;
			if( sLevel1 == "" ){
				grpToAddEntExclTo = Group( (String)sNwGrp );
			}
			else if( sLevel2 == "" ){
				grpToAddEntExclTo = Group( (String)sNwGrp + "\\" + sLevel1 );
			}
			else{
				grpToAddEntExclTo = Group( (String)sNwGrp + "\\" + sLevel1 + "\\" + sLevel2 );
			}
			grpToAddEntExclTo.addEntity(ent, TRUE);
						
			for(int k=0;k<arGrp.length();k++){
				if(k==j)continue;
				arGrp[k].addEntity(ent);
			}
			
			break;
		}
		else{
			continue;
		}
	}	
}

eraseInstance();


#End
#BeginThumbnail


#End
