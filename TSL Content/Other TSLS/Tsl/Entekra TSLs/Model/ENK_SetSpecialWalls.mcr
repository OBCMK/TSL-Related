#Version 8
#BeginDescription
Modified by: Mick Kelly (mick.kelly@entekra.com)
Date: 29.05.2019  -  version 1.3




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
/*
The purpose of this TSL is to specify Walls as being special and assign all beams to be yellow.


/*
* date: 05.02.2019 by Mick Kelly (mick.kelly@entekra.com)
* version 1.0: Release Version
*
* date: 06.02.2019 by Mick Kelly (mick.kelly@entekra.com)
* version 1.1: Change of TSL for multiple selection of walls
*
* date: 07.05.2019 by Mick Kelly (mick.kelly@entekra.com)
* version 1.2: Change from Special to Special Line
*
*
* date: 07.05.2019 by Mick Kelly (mick.kelly@entekra.com)
* version 1.2: Change from Special to Special Line
*
*
* date: 29.05.2019 by Mick Kelly (mick.kelly@entekra.com)
* version 1.3: Change colour to 53
*
*/
if(_bOnInsert)
{
	if( insertCycleCount()>1 )
	{
		eraseInstance();
		return;
	}
	
	

	PrEntity ssE(T("Select one or More Elements"), ElementWallSF());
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

int nErase=FALSE;
for ( int e = 0; e < _Element.length(); e++)
{
	Element el = _Element[e];
	if ( ! el.bIsValid())
		continue;
		
		TslInst tslAll[] = el.tslInstAttached();
    //This section is looking for this TSL name already attached to the element. If it is there, it will erase the original one. 
    for (int i = 0; i < tslAll.length(); i++)
    {
        if ( tslAll[i].scriptName() == scriptName() && tslAll[i].handle() != _ThisInst.handle() )
        {
            tslAll[i].dbErase();
        }
    } 


	
	CoordSys csEl = el.coordSys();
	Vector3d vx = csEl.vecX();
	Vector3d vy = csEl.vecY();
	Vector3d vz = csEl.vecZ();
	_Pt0 = csEl.ptOrg();
	
	
	Plane plnZ (csEl.ptOrg(), vz);
		
		Beam bmAll[] = el.beam();
		
		if (bmAll.length() < 1) continue;
		
		Beam arBeam[] = el.beam();
		for (int b = 0; b < arBeam.length(); b++)
		{
			//String strName = arBeam[b].name();
			//if (strName != "Critical Stud") { arBeam[b].setColor(bColor); }
			
			int strBeamType = arBeam[b].type();
			if (strBeamType != _kPost) { arBeam[b].setColor(53); }
			
		}
			
	el.setSubType("Special Line");
	
	}

Display dp(-1);

assignToElementGroup(_Element[0], TRUE, 0, 'E');

	if (_bOnElementConstructed || nErase)
{
	eraseInstance();
	return;
}











#End
#BeginThumbnail




#End