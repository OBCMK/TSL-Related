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

int nZone = -1;

if(_bOnInsert){
	_Element.append(getElement("Select an element"));
	
	showDialogOnce();
	return;
}

//Check if there is an element selected
if(_Element.length() == 0) return;

//Assign selected element to el
Element el = _Element[0];
_Pt0 = el.ptOrg();

//Get all beams of element
Beam arBm[] = el.beam();

//Array of beams used to place marking.
Beam arBmUsedForMarking[0];
//Fill array
for(int i=0;i<arBm.length();i++){
	Beam bm = arBm[i];
	if(bm.type() == _kStud){
		arBmUsedForMarking.append(bm);
	}
}
//Check length of array
if(arBmUsedForMarking.length() == 0) return;

//Place elem markers
for(int i=0;i<arBmUsedForMarking.length();i++){
	Beam bm = arBmUsedForMarking[i];

	Point3d ptStL = bm.ptRef() + bm.vecX() * bm.dLMin() - el.vecX() * 0.5 * bm.dD(el.vecX());
	Point3d ptEndL = bm.ptRef() + bm.vecX() * bm.dLMax() - el.vecX() * 0.5 * bm.dD(el.vecX());
	Point3d ptStR = bm.ptRef() + bm.vecX() * bm.dLMin() + el.vecX() * 0.5 * bm.dD(el.vecX());
	Point3d ptEndR = bm.ptRef() + bm.vecX() * bm.dLMax() + el.vecX() * 0.5 * bm.dD(el.vecX());
	
	ElemMarker elMrkLeft(nZone, ptStL, ptEndL, 0);
	el.addTool(elMrkLeft);
	ElemMarker elMrkRight(nZone, ptStR, ptEndR, 0);
	el.addTool(elMrkRight);
}

#End
#BeginThumbnail

#End
