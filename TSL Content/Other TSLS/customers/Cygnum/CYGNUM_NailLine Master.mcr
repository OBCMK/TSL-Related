#Version 7
#BeginDescription
Modify by: Roberto Hallo, rh@hsb-cad.com, Date: 2006/Jun/22 Version: 1.4
Modify by: Roberto Hallo, rh@hsb-cad.com, Date: 2006/Jun/14 Version: 1.3
Modify by: Roberto Hallo, rh@hsb-cad.com, Date: 2006/Jun/6 Version: 1.2
Modify by: Roberto Hallo, rh@hsb-cad.com, Date: 2006/May/29, Version: 1.1
Author: Roberto Hallo , Version: 1.0
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 4
#KeyWords 
#BeginContents
//Props
	int arNZone[] = {-5,-4,-3,-2,-1,1,2,3,4,5};
	PropInt nZoneIndex(0,arNZone, T("Zone index"),5);
	PropInt nToolingIndex(1, 0, T("Toolingindex"));
	PropDouble dSpacingStud (0, U(100),T("Stud Spacing"));
	PropDouble dSpacingBottom(1, U(100),T("Bottom Plate Spacing"));
	PropDouble dSpacingTop(2, U(100),T("Top Plate Spacing"));
	PropDouble dSpacingSill(3, U(80),T("Window Rail Spacing"));
	PropDouble dSpacingJacks(4, U(80),T("Jacks Under Opening Spacing"));
	PropDouble dSpacingEdge(5, U(90),T("Edge of Sheet Spacing"));
	PropDouble dSpacingEdgeOpen(6, U(75),T("Edge of Opening Spacing"));
	PropDouble dSpacingHeader(7, U(90),T("Header Spacing"));

// bOnInsert
	if(_bOnInsert){
			
	PrEntity ssE(T("Select elements"),Element());
		if( ssE.go() )
		{
		Element elem[0];
		elem = ssE.elementSet();
		for( int i = 0; i < elem.length(); i++ )
		{
			Element el = (Element)elem[i]; // cast the entity to a element    
			_Element.append(el);
		}
	}
		showDialogOnce();
		return;
		
	}//End On Insert	
		
	//Prepare to clone the CYGNUM_NailLine TSL
		TslInst tslNail;
		String sScriptName = "CYGNUM_NailLine"; //name of the script for nailLines
		Vector3d vecUcsX = _XW;
		Vector3d vecUcsY = _YW;
							
			Beam lstBeams[0];		
			Entity lstEnts[1];
									
			Point3d lstPoints[0];
			int lstPropInt[0];
			double lstPropDouble[0];
			String lstPropString[0];
			
			//Parameters for clone tsl	
			lstPoints.setLength(0);	
			
			lstPropString.setLength(0);
								
			lstPropInt.setLength(0);
			lstPropInt.append(nZoneIndex);
			lstPropInt.append(nToolingIndex);
				
			lstPropDouble.setLength(0);
			lstPropDouble.append(dSpacingStud);
			lstPropDouble.append(dSpacingBottom);
			lstPropDouble.append(dSpacingTop);
			lstPropDouble.append(dSpacingSill);
			lstPropDouble.append(dSpacingJacks);
			lstPropDouble.append(dSpacingEdge);
			lstPropDouble.append(dSpacingEdgeOpen);
			lstPropDouble.append(dSpacingHeader);
						
	for(int i =0;i<_Element.length();i++)
	{			
				lstEnts.setLength(0);
				lstEnts.append(_Element[i]);
				tslNail.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,lstPropInt, lstPropDouble,lstPropString ); 
	}
	eraseInstance();




#End
#BeginThumbnail





#End
