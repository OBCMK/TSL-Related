#Version 7
#BeginDescription
Version 1.0   21.08.2007   th@hsbCAD.de
   - converts and copies sips into beams

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
// on insert
	if (_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }
		
		PrEntity ssE(T("Select sips"), Sip());
		Sip sp[0];
  		if (ssE.go())
		{
			Entity ents[0];
    		ents = ssE.set();
			for (int i = 0; i < ents.length(); i++)
				if (ents[i].bIsKindOf(Sip()))
					sp.append((Sip)ents[i]);
		}
		
		for (int i = 0; i < sp.length(); i++)
		{
			Element el = sp[i].element();
			Body bd = sp[i].realBody();
			Beam bmNew;
			bmNew.dbCreate(bd);
			if (el.bIsValid())
				bmNew.assignToElementGroup(el, TRUE, 0, 'Z');
			bmNew.setMaterial(sp[i].style());
			bmNew.setColor(sp[i].color());	
			
		}
		eraseInstance();
		return;
		
	}
//end on insert________________________________________________________________________________

		

#End
#BeginThumbnail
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
:`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`?_]D`
`

#End
