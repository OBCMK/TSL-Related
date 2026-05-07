#Version 7
#BeginDescription












#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
Unit (1,"mm");

// ScriptNames --------------------------
String sName_Dove  = "Dove_SW";
String sName_Hozo = "Hozo";
String sName_Dousashi = "Dousashi";
String sName_NoInst = "NoInstance";

// ScriptName Counter---------------------------
int nCount_Dove = 0;
int nCount_Hozo = 0;
int nCount_Dousashi = 0;
int nCount_NoInst = 0;

PrEntity ssE("select a set of beams", Beam());
while (ssE.go() && (ssE.set().length()>0)) { 
	Beam ssBeams[] = ssE.beamSet();
	reportMessage ("\n number of beams selected: " + ssBeams.length());
	
	// for each of the beams selected, find possible other beams to connect to
  	for( int i = 0; i< ssBeams.length(); i++) {
	
		// the potential connection beams are listBeamsFemale
		Beam listBeamsFemale[0];
		listBeamsFemale = ssBeams;
		listBeamsFemale[i] = Beam(); // set BeamI to invalid
		
		Beam bmMale = ssBeams[i];
		Vector3d vecXMale = bmMale.vecX();
		
		// take all types of connections into account, not only T type
		listBeamsFemale = bmMale.filterBeamsCapsuleIntersect(listBeamsFemale);
		
		// all beams in the listBeamsFemale set are potential connection beams of e-t-x type.
		for( int b=0; b<listBeamsFemale.length(); b++) {
			
			String sScriptName = ""; // default empty
			Beam bmFemale = listBeamsFemale[b];
			Vector3d vecXFemale = bmFemale.vecX();
		
			// a connection between 2 beams is either type parallel, or T type
			// check for parallel beams
			if (vecXMale.isParallelTo(vecXFemale)) 
			{
				// check if the center point of female beam is in range of male beam, use a positive tolerance
				double dDistBetween = Vector3d(bmMale.ptCen()-bmFemale.ptCen()).length();
				dDistBetween -= 0.5*(bmMale.dL()+bmFemale.dL());
				double dRange = U(10); // require this dist to be apart in order to reject
				int bIsInRange = (dDistBetween<dRange);
				
				// parallel beam couples will be found twice. i,j and j,i
				// for only one couple the index male < index female
				int nIndexFemale = ssBeams.find(bmFemale);
				
				if ( bIsInRange && (i < nIndexFemale) )
					sScriptName = sName_NoInst;
			}
	
			else {
				// find the T connection beams
				int bOverWriteExisting = TRUE;
				double dRange = U(100); //ExtendDistanceAllowed
				int bMaleHasT = bmMale.hasTConnection(bmFemale, dRange, bOverWriteExisting);
				//int bFemaleHasT = bmFemale.hasTConnection(bmMale, dRange, bOverWriteExisting);
			
		
				if (bMaleHasT)
				{
					// bmFemale is a post				
					if(_ZW.isParallelTo(vecXFemale)){
						sScriptName= sName_Dousashi; 			
					} 		
					
					// bmMale is a post
					if(_ZW.isParallelTo(vecXMale)){	
					   sScriptName = sName_Hozo; 
					}
							
					// bmFemale and bmMale are both horizontal
					if ( _ZW.isPerpendicularTo(vecXFemale) &&
						_ZW.isPerpendicularTo(vecXMale))
					{
						String BeamName = bmMale.name("name");
						double dHeight = bmMale.dD(_ZW);	
						sScriptName= sName_Dove;
					}
				}
			}	
			
			// count the instances inserted
			if 		(sScriptName == sName_Dove) nCount_Dove++;
			else if  (sScriptName == sName_Hozo) nCount_Hozo++;
			else if  (sScriptName == sName_Dousashi) nCount_Dousashi++;
			else if  (sScriptName == sName_NoInst ) nCount_NoInst ++;

			// now insert the instance
			if (sScriptName != "") {
			   	Vector3d vecUcsX = _XU;
				Vector3d vecUcsY = _YU;
			   	Beam lstBeams[0];
		   		Element lstElements[0];
			   	Point3d lstPoints[0];
		   		int lstPropInt[0];
			  	double lstPropDouble[0];
			   	String lstPropString[0];
			   	//not needed to define any points in the list lstPoints
			   	lstBeams.append(bmMale); 		// male beam
			   	lstBeams.append(bmFemale);	// female beam
		
				//creat the datebase for TSL instance
			   	TslInst tsl;
			   	tsl.dbCreate (sScriptName, vecUcsX, vecUcsY, lstBeams, lstElements, lstPoints, 
					lstPropInt, lstPropDouble, lstPropString);
			}
	
	
		}//for(int b=0; b<listBeamsFemale.length(); b++){
	} //for(int i = 0; i< ssBeams.length(); i++){
		
	reportMessage ("\n number of  Dove : " + nCount_Dove);
	reportMessage ("\n number of  Hozo : " + nCount_Hozo);
	reportMessage ("\n number of  Dousashi : " + nCount_Dousashi);
	reportMessage ("\n number of  NoInst : " + nCount_NoInst);
		
}//while (ssE.go()&ssE.set.length()>0)

// this Tsl is only to be executed during insert, so eraseInstance at the end
eraseInstance();
return;













#End
#BeginThumbnail



#End
