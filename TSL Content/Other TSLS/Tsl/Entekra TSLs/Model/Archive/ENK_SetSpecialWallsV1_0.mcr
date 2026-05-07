#Version 8
#BeginDescription
Apply Special subtype to Wall types and assign colour of all timbers. This excludes all Critical Studs from the colour change. 

modified by: Mick Kelly (mick.kelly@entekra.com)
date: 05.02.2019 version 1.0
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/*
* date: 05.02.2019
* version 1.0: Release Version
*
*/




if(_bOnInsert)
{
	//if (_kExecuteKey=="") {showDialog();}
	if (insertCycleCount()>1) { eraseInstance(); return; }
	
	PrEntity ssE("\n"+T("Select a set of elements"),Element());
		
	if( ssE.go() ){
		_Element.append(ssE.elementSet());
	}
	return;
}

if (_Element.length()==0)
{
	eraseInstance();
	return;
}

int nErase=true;

	for ( int e = 0; e < _Element.length(); e++)
	{
		Element el = _Element[e];
		if ( ! el.bIsValid())
			continue;
		
		CoordSys csEl = el.coordSys();
		Vector3d vx = csEl.vecX();
		Vector3d vy = csEl.vecY();
		Vector3d vz = csEl.vecZ();
		_Pt0 = csEl.ptOrg();
		
		Plane plnZ (csEl.ptOrg(), vz);
		
		Beam bmAll[] = el.beam();
		
		if (bmAll.length()<1) continue;
		
		Beam arBeam[] = el.beam();
		for (int b = 0; b < arBeam.length(); b++)
		{
			//String strName = arBeam[b].name();
			//if (strName != "Critical Stud") { arBeam[b].setColor(bColor); }
			
			int strBeamType = arBeam[b].type();
			if (strBeamType != _kPost) { arBeam[b].setColor(2); }
			
		}
		
		el.setSubType("Special");
		
		
	if (_bOnElementConstructed || nErase)
{
	eraseInstance();
	return;
}
		
		
		
	}
#End
#BeginThumbnail

#End