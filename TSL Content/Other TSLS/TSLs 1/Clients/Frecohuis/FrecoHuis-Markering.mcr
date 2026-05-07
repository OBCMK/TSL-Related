#Version 7
#BeginDescription
Deze tsl wordt automatisc geplaatst door de tsl 'FrecoHuis-Vloernaad op wand'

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
String arSSide[] = {T("Voor"), T("Achter")};
PropString sSide(0, arSSide, T("Kant"));
int arNSide[] = {0,1};
int nSide = arNSide[arSSide.find(sSide,0)];

PropDouble dSize(0, U(200), T("Afmeting"));

if( _bOnInsert ){
	_Element.append(getElement(("Selecteer een element")));
	_Pt0 = getPoint(T("Selecteer een punt voor de markering"));
	
	//showDialogOnce("|_Default|");
	return;
}

if( _Element.length() == 0 ){
	eraseInstance();
	return;
}

Element el = _Element[0];
Vector3d vx = el.vecX();
Vector3d vy = el.vecY();
Vector3d vz = el.vecZ();

PLine plA(_Pt0 - vy * dSize, _Pt0 + vy * dSize);
PLine plB(_Pt0 - vz * dSize, _Pt0 + vz * dSize);

Display dp(-1);
dp.draw(plA);
dp.draw(plB);

assignToElementGroup(el, TRUE, 0, 'I');
#End
#BeginThumbnail

#End
