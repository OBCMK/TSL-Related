#Version 8
#BeginDescription
When fired, the user is prompted to enter the name of the tsl of which all instances in modelspace are triggered for recalculation.
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// When fired, the user is prompted to enter the name of the tsl of which all instances 
/// in modelspace are triggered for recalculation.
/// </summary>

/// <insert Lang=en>
/// This tsl can not be inserted in the drawing. It is only a command.
/// </insert>

// KR: 8feb09 version 1.0
//   Initial version.


U(1,"mm");


PropString pStrName0(0,"MarkElementNoneVerticalBeams","Name of Tsl to trigger");

if (_bOnInsert) {
	
	showDialog();

	Group gr; // default constructor, or empty groupname means complete drawing 
	int bAlsoInSubGroups = TRUE;
	Entity arEnt[] = gr.collectEntities( bAlsoInSubGroups, TslInst(), _kModelSpace);
	
	TslInst arTsls[0];
	for (int e=0; e<arEnt.length(); e++) {
		TslInst tsl = (TslInst)arEnt[e];
		if (tsl.bIsValid() && tsl.scriptName()==pStrName0) {
			arTsls.append(tsl);
		}
	}
	
	for (int t=0; t<arTsls.length(); t++) {
		TslInst tsl = arTsls[t];
		tsl.transformBy(Vector3d(0,0,0)); // retriggers execution
	}	

	reportNotice("\n"+arTsls.length()+ " tsls triggered in complete drawing.");
	eraseInstance();
	return;
}
#End
#BeginThumbnail

#End
