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
// basics and prop
	U(1,"mm");
	double dEps = U(.01);
	String sArCollectFromGroup[] = {T("|same Group|"),T("|same Level|"),T("|parent Level|"),T("|House Level|"),T("|All Groups|")};
	PropString sCollectFromGroup(0,sArCollectFromGroup, T("|Collect from Group|"));
	String sArView[] = {T("|Plan|"),T("|Iso SW|"),T("|Iso SE|"),T("|Iso NE|"),T("|Iso NW")};
	PropString sView(1,sArView, T("|View|"));
	PropDouble dScale(0,.1, T("|Scale Factor|"));
// on insert
	if(_bOnInsert) 
	{	
		
		if (insertCycleCount()>1) { eraseInstance(); return; }
		_Entity.append(getEntity());
		_Pt0 = getPoint();
		return;
	}
//end on insert________________________________________________________________________________

// ints
	int nCollectFromGroup= sArCollectFromGroup.find(sCollectFromGroup);
	
	if (_Entity.length()<1)
	{
		eraseInstance();
		return;	
	}

// casting	
	Entity ent = _Entity[0];
	GenBeam gb = (GenBeam)ent;
	
// get entity group
	Group grEnt[] = _Entity[0].groups();
	Group grSet[0];
	
// collect relevant groups
	if (nCollectFromGroup==0)// same group
		grSet = grEnt;	
	else if (nCollectFromGroup==1)
	{
		for(int i=0;i<grEnt.length();i++)
		{
			Group gr, grSame[0];
			gr.setNamePart(0, grEnt[i].namePart(0));
			if (grEnt[i].namePart(1)!="")
				gr.setNamePart(1, grEnt[i].namePart(1));
			grSet.append(gr.subGroups(false));
		}
	}	
	else if (nCollectFromGroup==2)
		for(int i=0;i<grEnt.length();i++)
		{
			Group gr, grSame[0];
			gr.setNamePart(0, grEnt[i].namePart(0));
			if (grEnt[i].namePart(1)!="")
				gr.setNamePart(1, grEnt[i].namePart(1));
			grSet.append(gr);
		}
	else if (nCollectFromGroup==3)
		for(int i=0;i<grEnt.length();i++)
		{
			Group gr, grSame[0];
			gr.setNamePart(0, grEnt[i].namePart(0));
			grSet.append(gr.subGroups(false));
		}
	else if (nCollectFromGroup==4)
		grSet = Group().allExistingGroups();			


// collect relevant entities
	Entity ents[0];
	for(int i=0;i<grSet.length();i++)
	{
		ents.append(grSet[i].collectEntities(true, GenBeam(), _kModelSpace));
		ents.append(grSet[i].collectEntities(true, Element(), _kModelSpace));		
	}
	
// transformation
	Point3d ptRef;
	if (gb.bIsValid())
		ptRef = gb.ptCenSolid();
	CoordSys cs;
	cs.setToAlignCoordSys(ptRef,_XW,_YW,_ZW,_Pt0,_XW*dScale,_YW*dScale,_ZW*dScale);
	
// Display
	int nDefaultColor = 7;
	Display dp(nDefaultColor);
		
// draw
	for(int i=0;i<ents.length();i++)
	{
		if (ents[i].bIsKindOf(GenBeam()))
		{
			GenBeam gbOther = (GenBeam)ents[i];	
			if (gbOther.posnum() == gb.posnum() && gb.posnum()!=-1)
				dp.color(gbOther.color());
			else
				dp.color(nDefaultColor );
		}
		else
			dp.color(nDefaultColor );
		Body bd = ents[i].realBody();
		if (bd.volume() > pow(dEps,3))
		{
			bd.transformBy(cs);
			dp.draw(bd);	
			
		}	
		
	}

	
		
#End
#BeginThumbnail

#End
