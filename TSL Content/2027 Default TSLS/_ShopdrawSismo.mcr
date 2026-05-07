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
U(1,"mm");

int nDim;
nDim = _DimStyles.find("Sismo",0);
PropString pDimStyle(0,_DimStyles ,"Dim style", nDim);
Map mapSettings;
mapSettings.setString("strDimStyle",pDimStyle);

int nIndInitial = _kExecuteKey.atoi();
String arTypes[] = { T("|Wand normaal|"), T("|Wand werf|"), T("|Vloer normaal|"), T("|Vloer werf|") };
PropString pType(1,arTypes,T("|Shopdraw type|"),nIndInitial);
int nIndType = arTypes.find(pType,0);

if (_bOnInsert) {
	_Entity.append(getEntity());
	_Pt0 = getPoint();
	return;
}

if (_Entity.length()==0) {
	eraseInstance();
	return;
}

Entity ent = _Entity[0];
setDependencyOnEntity(ent);

Display dp(-1);
dp.draw(scriptName(),_Pt0,_XU,_YU,1,1); // also show this tsl name
dp.fillDisplayFromEntity(ent, "Sismo", nIndType, _Pt0, _XU, _YU, mapSettings);




#End
#BeginThumbnail

#End
