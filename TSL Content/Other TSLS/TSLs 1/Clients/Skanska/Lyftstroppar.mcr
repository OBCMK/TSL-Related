#Version 7
#BeginDescription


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
Unit (1,"mm");
double dEps = U(0.1);

double arDMass[] = {U(15.0), U(25.0)};//kg/m^2
String arSWithDoor[] = {T("Utan dörr"), T("Med dörr")};
PropString sWithDoor(0,arSWithDoor, T("Dörr"),1);
double dWeightDoor = arDMass[arSWithDoor.find(sWithDoor,1)];
String arSWithGlass[] = {T("Utan glas"), T("Med glas")};
PropString sWithGlass(1,arSWithGlass, T("Fönster"),1);
double dWeightWindow = arDMass[arSWithGlass.find(sWithGlass,1)];

PropDouble dOffSet(0, U(80), T("Avstånd mellan borrhål"));
PropDouble dDiam(1, U(16), T("Håldiameter"));

if( _bOnInsert ){
	if( insertCycleCount()>1 ){eraseInstance(); return;}
	PrEntity ssE("\nSelect a set of elements",Element());
	if(ssE.go()){
		_Element.append(ssE.elementSet());
	}
	showDialogOnce("_Default");
	return;
}

if( _Element.length()==0 ){eraseInstance();return;}

String strScriptName = "Lyftstroppar_sub"; // name of the script
Vector3d vecUcsX(1,0,0);
Vector3d vecUcsY(0,1,0);
Beam lstBeams[0];
Element lstElements[0];

Point3d lstPoints[0];
int lstPropInt[0];
double lstPropDouble[0];
String lstPropString[0];

lstPropString.append(sWithDoor);
lstPropString.append(sWithGlass);

lstPropDouble.append(dOffSet);
lstPropDouble.append(dDiam);

for( int e=0;e<_Element.length();e++ ){
	Element el = _Element[e];

	lstElements.setLength(0);
	lstElements.append(el);

	TslInst tsl;
	tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString);
}

eraseInstance();
#End
#BeginThumbnail

#End
