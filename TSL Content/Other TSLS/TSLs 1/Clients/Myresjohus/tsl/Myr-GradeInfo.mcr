#Version 8
#BeginDescription
Change Ln 43 to"DRV;;;;;;;;Del-Regel Ver;;;;" (Isac 080918)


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
Unit (1, "mm");

int nBmType[] = {_kKingStud, _kSFSupportingBeam, _kSFTransom, _kSill, _kHeader, _kSFJackOverOpening, _kSFJackUnderOpening };
String sGrade[] = {"Del-Regel", "Del-Regel Ver", "Del-Regel Hor", "Del-Regel Hor", "Bärlina", "Del-Regel Ver", "Del-Regel Ver"};


if (_bOnInsert) {
	PrEntity ssE("\nSelect a set of elements",Element());
	if (ssE.go()) { // let the prompt class do its job, only one run
		Entity ents[0]; // the PrEntity will return a list of entities, and not elements
		ents = ssE.set(); 
		for (int i=0; i<ents.length(); i++) {
			Element el = (Element)ents[i]; // cast the entity to a element 
			_Element.append(el);
		}
	}
	return;
}

for (int k=0; k<_Element.length(); k++)
{
	Element el= (ElementWall) _Element[k];

	if (!el.bIsValid()) continue;

	Beam bm[]=el.beam();
	
	for(int i=0; i<bm.length(); i++)
	{
		int nBmTypeOne=bm[i].type();
		int nLoc=-1;
		for (int j=0; j<nBmType.length(); j++)
		{
			if (nBmTypeOne==nBmType[j])
			{
				nLoc=j;
			}
		}
		if (nLoc!=-1){
			bm[i].setGrade(sGrade[nLoc]);
			if (bm[i].grade() =="Del-Regel Ver")
			{
				bm[i].setBeamCode("DRV;;;;;;;;Del-Regel Ver;;;;");
}
		}
	}
}

eraseInstance();
return;


#End
#BeginThumbnail



#End
