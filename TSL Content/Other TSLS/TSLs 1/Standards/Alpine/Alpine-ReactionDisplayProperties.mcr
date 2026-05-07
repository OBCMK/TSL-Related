#Version 8
#BeginDescription









#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#FileState 0
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
Unit(1,"mm");

PropDouble prMinReaction(0, 0.0 ,T("Display Reactions above... (kN)"));

String arYesNo[]= {T("No"),T("Yes")};
PropString strShowInfill(0,arYesNo,T("Reaction for Infill"));

Display disp(-1);

disp.textHeight(100); 
disp.draw("Reaction Text Display", _Pt0, _XW, _YW, 1,1);

Entity arEnt[] = Group().collectEntities( TRUE, TslInst(), _kModelSpace);

for ( int e=0; e< arEnt.length(); e++ )
 {
	TslInst tslObj = (TslInst)arEnt[ e ];
	
	String strScriptname =tslObj.scriptName();
	strScriptname.makeUpper();

	reportError( "tsl"+ strScriptname);

	if ( strScriptname == "ALPINE-BEARINGREACTION" )
	{
		Map tslMap = tslObj.map();
		

		
		tslMap.setDouble( "MinReactionForDisplay ", prMinReaction );
		tslMap.setInt( "ReactionsOnInfill ",  strShowInfill == "Yes" );
		tslObj.setMap( tslMap );
	}
}	

return;









#End
#BeginThumbnail









#End
