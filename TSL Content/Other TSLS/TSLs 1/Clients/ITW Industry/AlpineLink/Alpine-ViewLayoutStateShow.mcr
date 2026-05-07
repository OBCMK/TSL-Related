#Version 8
#BeginDescription


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#FileState 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents

String strDictionary = "ViewLayout";
String strDictEntry = "TheOne";
String strMapKey = "key";

String strFromDict = "-- not set --";
MapObject mo(strDictionary, strDictEntry ); // will do lookup automatically 
if (mo.bIsValid()) {
	strFromDict = mo.map().getString(strMapKey).left(40);
	
	// make sure that this Tsl is updated when the dict object changes.
	setDependencyOnDictObject(mo);
}

Display dp(-1);
dp.draw(strFromDict, _Pt0, _XU, _YU, 1, 0);


#End
#BeginThumbnail


#End
