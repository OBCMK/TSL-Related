#Version 8
#BeginDescription


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
String sScriptNameVpTsl = "OP_ViewportMS";

PropString sLayoutName(0, "Name", T("|Name|"));

if( _bOnInsert ){
	_Viewport.append(getViewport(T("|Select a viewport|")));
	
	return;
}

//Is there a viewport selected?
if( _Viewport.length() == 0 ){
	eraseInstance();
	return;
}

//The selected viewport
Viewport vp = _Viewport[0];

//Get the element
Element el = vp.element();

//Is it a valid element?
if( !el.bIsValid() )
	return;

//Get all the tsls in modelspace
Entity arEntTsl[] = Group().collectEntities(FALSE, TslInst(), _kModelSpace);

//Find the viewport tsls in modelspace
TslInst arVpTsl[0];
for( int i=0;i<arEntTsl.length();i++ ){
	TslInst tsl = (TslInst)arEntTsl[i];
	if( tsl.scriptName() == sScriptNameVpTsl )
		arVpTsl.append(tsl);
}

//Find the tsl that holds the element which is set in this viewport
TslInst tslVpMS;
int bTslFound = FALSE;
for( int i=0;i<arVpTsl.length();i++ ){
	TslInst tsl = arVpTsl[i];
	
	//Get the elements
	Entity arEnt[] = tsl.entity();
	for( int j=0;j<arEnt.length();j++ ){
		Element elEnt = (Element)arEnt[j];
		if( elEnt.bIsValid() && elEnt.handle() == el.handle() ){
			tslVpMS = tsl;
			bTslFound = TRUE;
			break;
		}
	}
	
	//Found...?
	if( bTslFound )
		break;
} 

//is the tsl found?
if( !bTslFound )
	return;

//Change the coordSys
vp.setCoordSys(tslVpMS.coordSys());



#End
#BeginThumbnail


#End
