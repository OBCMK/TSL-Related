#Version 7
#BeginDescription
V2.0                                       AST                                      050905     
Änderung: verwendet nun TSL-Schraffuren                               
Erzeugt Schraffuren für Platten in einer Grundrissansicht (Layoutbereich) - zusätzlich wird die Platte umgrenzt.
Die "Schraffuren" sind Polylinien, deren Abstand geändert werden kann (Zeile 115    j= j+1 kleiner Abstand j= j+6 grosser Abstand)


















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
Unit(1,"mm"); // script uses mm
String strArrJaNein[]={"Ja", "Nein"};
PropString ppsZone1 (0, strArrJaNein, "Zone 1 Schraffur zeigen");
PropString ppsZone2 (1, strArrJaNein, "Zone 2 Schraffur zeigen");
PropString ppsZone3 (2, strArrJaNein, "Zone 3 Schraffur zeigen");
PropString ppsZone4 (3, strArrJaNein, "Zone 4 Schraffur zeigen");
PropString ppsZone5 (4, strArrJaNein, "Zone 5 Schraffur zeigen");
PropString ppsZone6 (5, strArrJaNein, "Zone 6 Schraffur zeigen");
PropString ppsZone1m (6, strArrJaNein, "Zone -1 Schraffur zeigen");
PropString ppsZone2m (7, strArrJaNein, "Zone -2 Schraffur zeigen");
PropString ppsZone3m (8, strArrJaNein, "Zone -3 Schraffur zeigen");
PropString ppsZone4m (9, strArrJaNein, "Zone -4 Schraffur zeigen");
PropString ppsZone5m (10, strArrJaNein, "Zone -5 Schraffur zeigen");
PropString ppsZone6m (11, strArrJaNein, "Zone -6 Schraffur zeigen");
PropString ppsSheetBound (12, strArrJaNein, "Platte umgrenzen");

if (_bOnInsert) 
{
	_Pt0 = getPoint(T("Select upper left point of rectangle")); // select point
	Viewport vp = getViewport(T("Select viewport")); // select viewport
	showDialog();
	_Viewport.append(vp);
	return;
}

setMarbleDiameter(U(4));

Display dp(10); // use color of entity for frame
dp.textHeight(U(10));
if (_bOnDebug) {dp.draw(scriptName() ,_Pt0,_XW,_YW,1,1);} // draw the scriptname at insert point


// do something for the last appended viewport only
if (_Viewport.length() == 0) 
	return; // _Viewport array has some elements
  	Viewport vp = _Viewport[_Viewport.length()-1]; // take last element of array
	_Viewport[0] = vp; // make sure the connection to the first one is lost

// check if the viewport has hsb data
if (!vp.element().bIsValid()) return;

/////////////////////////

CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps
Element el = vp.element();
Vector3d vecXElement,vecYElement,vecZElement;

vecXElement = el.coordSys().vecX();
vecYElement = el.coordSys().vecY();
vecZElement = el.coordSys().vecZ();

Point3d	ptElementOrg = el.coordSys().ptOrg(), ptCenter, ptEndPoint;
Sheet		shElementSheets[] = el.sheet();


for (int i=0; i<shElementSheets.length(); i++)
{
	if (	ppsZone1 == "Ja" && shElementSheets[i].myZoneIndex() == 1 ||
		ppsZone2 == "Ja" && shElementSheets[i].myZoneIndex() == 2 ||
		ppsZone3 == "Ja" && shElementSheets[i].myZoneIndex() == 3 ||
		ppsZone4 == "Ja" && shElementSheets[i].myZoneIndex() == 4 ||
		ppsZone5 == "Ja" && shElementSheets[i].myZoneIndex() == 5 ||
		ppsZone6 == "Ja" && shElementSheets[i].myZoneIndex() == 6 ||
		ppsZone1m == "Ja" && shElementSheets[i].myZoneIndex() == -1 ||
		ppsZone2m == "Ja" && shElementSheets[i].myZoneIndex() == -2 ||
		ppsZone3m == "Ja" && shElementSheets[i].myZoneIndex() == -3 ||
		ppsZone4m == "Ja" && shElementSheets[i].myZoneIndex() == -4 ||
		ppsZone5m == "Ja" && shElementSheets[i].myZoneIndex() == -5 ||
		ppsZone6m == "Ja" && shElementSheets[i].myZoneIndex() == -6)
	{

		Vector3d 		vecXSheet = shElementSheets[i].vecX(), 
						vecYSheet = shElementSheets[i].vecY(),
						vecZSheet = shElementSheets[i].vecZ();
		Body 			bdSheet = shElementSheets[i].realBody();
	
		Point3d 		ptPlane1 =	el.ptOrg();
		Point3d 		ptPlane2 = el.ptOrg() + 1 * vecXElement;
		Point3d 		ptPlane3 = el.ptOrg() + 1 * vecZElement;
	
		Plane 			plShow(ptPlane1, ptPlane2, ptPlane3);
		Display		dpSheetEnvelope(10);
		PlaneProfile	ppSheet;		
		
		ppSheet = bdSheet.extractContactFaceInPlane(plShow, 10000);
		
		
		Hatch		hatchNet("SOLID",U(1));
		hatchNet.setAngle(30); // 30 degrees
		
		Hatch 		hatchSolid("SOLID",U(1));
		Display	dpHatch(shElementSheets[i].color());
		
		ppSheet.transformBy(ms2ps);

		dpHatch.draw(ppSheet, hatchNet); // draw hatched inner of profile
		dpHatch.color(250);//Plattenkontur
		dpHatch.draw(ppSheet); // draw profile
 	}
}











#End
#BeginThumbnail








#End
