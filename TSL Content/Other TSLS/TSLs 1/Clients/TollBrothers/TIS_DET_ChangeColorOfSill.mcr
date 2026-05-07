#Version 8
#BeginDescription
Version 1.1 Removed Flags
V1 - patrick - erase instance fixed.  
Changes color of bottom sill whenever it is pressure treated.



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents

if(_Element.length()==0)eraseInstance();
Element el = _Element[0];



//if (_bOnElementConstructed || _bOnRecalc || _bOnInsert)
//{
	
	//reportWarning("\n0");
	CoordSys csEl = el.coordSys();
	
	Beam bms[] = csEl.vecX().filterBeamsParallel(el.beam());
	bms = csEl.vecY().filterBeamsPerpendicularSort(bms);
	
	if (bms.length() > 0 ) {
		//reportWarning("\n1");
		if (bms[0].material() == "PT") bms[0].setColor(3);
	}
	
//}




eraseInstance();



#End
#BeginThumbnail




#End
