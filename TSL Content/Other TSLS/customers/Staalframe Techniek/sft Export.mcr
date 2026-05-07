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
String sTxt;

if( _bOnInsert ){
	_Element.append(getElement());
	return;
}

Element el = _Element[0];

Map mapSFT;

Map mapProject;
mapProject.setString("NAME", projectName());
mapProject.setString("NUMBER", projectNumber());
mapProject.setString("STREET", projectStreet());
mapProject.setString("CITY", projectCity());
mapProject.setString("COMMENT", projectComment());
mapProject.setString("USER", projectUser());
mapProject.setString("REVISION", projectRevision());

mapSFT.setMap("PROJECT", mapProject);

Map mapElement;
mapElement.setString("NUMBER", el.number());
mapElement.setString("CODE", el.code());
mapElement.setString("DEFINITION", el.definition());
mapElement.setString("INFORMATION", el.information());
mapElement.setString("SUBTYPE", el.subType());
mapElement.setString("QUANTITY", el.quantity());

mapSFT.setMap("ELEMENT", mapElement);

Beam arBm[] = el.beam();
for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];
	
	double dBmL = bm.solidLength();
	double dBmW = bm.dW();
	double dBmH = bm.dH();
	
	Map mapBeam;
	mapBeam.setString("LENGTH", sTxt.formatUnit(dBmL, 2,0));
	mapBeam.setString("WIDTH", sTxt.formatUnit(dBmW, 2,0));
	mapBeam.setString("HEIGHT", sTxt.formatUnit(dBmH, 2,0));
	mapBeam.setString("PROFILE",bm.extrProfile());
	mapBeam.setString("NAME",bm.name());
	mapBeam.setString("MATERIAL",bm.material());
	mapBeam.setString("GRADE",bm.grade());
	mapBeam.setString("CODE",bm.beamCode().token(0));
	mapBeam.setString("LABEL",bm.name());
	mapBeam.setString("SUBLABEL",bm.name());
	mapBeam.setString("SUBLABEL2",bm.name());
	mapBeam.setString("MODULE",bm.module());
	mapBeam.setString("HSBID",bm.hsbId());
	mapBeam.setString("TYPE", bm.type());
	
	Map mapTooling;
	mapTooling.appendString("POSITION", sTxt.formatUnit(U(110.0), 2,0));
	mapTooling.appendString("TOOLINDEX", 2);
	mapTooling.appendString("POSITION", sTxt.formatUnit(U(980.0), 2,0));
	mapTooling.appendString("TOOLINDEX", 3);
	mapTooling.appendString("POSITION", sTxt.formatUnit(U(1120.0), 2,0));
	mapTooling.appendString("TOOLINDEX", 5);
	mapTooling.appendString("POSITION", sTxt.formatUnit(U(1200.0), 2,0));
	mapTooling.appendString("TOOLINDEX", 4);
	mapTooling.appendString("POSITION", sTxt.formatUnit(dBmL, 2,0));
	mapTooling.appendString("TOOLINDEX", 1);
	
	mapBeam.setMap("TOOLING", mapTooling);
	mapSFT.appendMap("BEAM", mapBeam);
}


mapSFT.writeToDxxFile("C://temp//test.sft");
#End
#BeginThumbnail

#End
