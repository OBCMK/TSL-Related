#Version 7
#BeginDescription


#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
PropDouble dSize(0, U(100), T("Symbol size"));
PropInt nColor(0, 7, T("Color"));

int arNZoneIndex[] = {-5, -4, -3, -2, -1, 0, 1, 2, 3, 4, 5};
PropInt nZoneIndex(1, arNZoneIndex, T("Zone index"), 5);
String arSZoneCharacter[] = {"Z", "T", "E", "I"}; 
PropString sZoneCharacter(1, arSZoneCharacter, T("Zone charracter"), 1);
char cZoneCharacter = sZoneCharacter.getAt(0);

Beam bm = _Beam0;
Vector3d vZ = _Z0;

if( _Map.hasVector3d("vecZ") ){
	vZ = _Map.getVector3d("vecZ");
}

Display dp(nColor);

PLine plSymbol(vZ);
plSymbol.createCircle(_Pt0, vZ, 0.5 * dSize);

dp.draw(plSymbol);

Element el = bm.element();

if( el.bIsValid() ){
	assignToElementGroup(el, TRUE, nZoneIndex, cZoneCharacter);
}

#End
#BeginThumbnail


#End
