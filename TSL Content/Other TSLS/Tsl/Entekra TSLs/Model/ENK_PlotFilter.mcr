#Version 8
#BeginDescription
Created by: Mick Kelly (mick.kelly@entekra.com)
Date: 11.12.2018  -  version 1.0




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
/*
The prupose of this TSL is to place the GoupLevel 1, GroupLevel2 and Element Number into the SubType of the wall. This will allow us to improve the print method. 


* Created by: Mick Kelly (mick.kelly@entekra.com)
* date: 11.12.2018 : version 1.0: New TSL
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
	
	String ElementNr;
	String GroupLevel1;
	String GroupLevel2;
	
	Group gp = el.elementGroup();
	
	GroupLevel1 = gp.namePart(0);
	GroupLevel2 = gp.namePart(1);
	ElementNr = el.number();
	
	el.setSubType(GroupLevel1 + "_" + GroupLevel2 + "_" + ElementNr);
	el.setInformation(GroupLevel2);
	
	
	setDependencyOnEntity(el);
}

Display dp(-1);













#End
#BeginThumbnail



#End