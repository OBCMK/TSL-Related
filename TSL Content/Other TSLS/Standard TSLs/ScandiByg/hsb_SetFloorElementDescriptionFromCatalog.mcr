#Version 8
#BeginDescription


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
Unit(1,"mm");

PropString sCatalogName(0, "", T("Catalog Name"));

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

if (_bOnInsert)
{
	if (insertCycleCount()>1) { eraseInstance(); return; }
	if (_kExecuteKey=="")
		showDialogOnce();

	PrEntity ssE("\nSelect a set of elements",Element());
	if(ssE.go()){
		_Element.append(ssE.elementSet());
	}
	return;
}

if (_Element.length()==0) return;
for (int i=0; i<_Element.length(); i++)
{

	ElementRoof elRoof = (ElementRoof) _Element[i];
	if (!elRoof.bIsValid()) return;
	// get the polyline of this element
	
	// collect all the catalog values, and report them
	int bFloorNotRoof= elRoof.bIsAFloor();
	String arEntries[] = elRoof.getListOfCatalogNames(bFloorNotRoof);
	String sCatalogToAssign="";
	
	for (int e=0; e<arEntries.length();e++)
	{
		String sAux=arEntries[e];
		String sCatalog=sCatalogName;
		sCatalog.makeUpper();
		sAux.makeUpper();
		if (sCatalog==sAux)
			sCatalogToAssign=arEntries[e];;
		
	}
	
	if (sCatalogToAssign!="")
	{
		elRoof.setValuesFromCatalog(sCatalogToAssign, bFloorNotRoof); 
	}
}

eraseInstance();

#End
#BeginThumbnail


#End
