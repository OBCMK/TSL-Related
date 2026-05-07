#Version 8
#BeginDescription
Use this tool to define the Line assignments for Wall Framing Projects

Modified by: Mick Kelly (mick.kelly@entekra.com)
Date: 13.11.2020 -  version 1.0




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 1
#KeyWords Line Assignment
#BeginContents
/*
* date: 13.11.2020 by Mick Kelly (mick.kelly@entekra.com)
* version 1.0: Release Version
*
*/

///////////////////////////////////////////////////////////////////////////////////////////////////// Read User XML /////////////////////////////////////////////////////////////////////////////////////////////////////

String sPathSubT= _kPathHsbCompany+"\\Abbund\\ENK_LineAssignments.xml";

String sFindSubT=findFile(sPathSubT);

if (sFindSubT=="")
{
	reportNotice("\n Contact mick.kelly to confirm file exists");
	eraseInstance();
	return;
}

Map mp1SubT;
mp1SubT.readFromXmlFile(sPathSubT);

String sSubT[0];

if (mp1SubT.hasMap("SUBTYPE[]"))
{
	Map mpSubTs=mp1SubT.getMap("SUBTYPE[]");
	for(int i=0; i<mpSubTs.length(); i++)
	{
		Map mpSubT=mpSubTs.getMap(i);
		if (mpSubT.getString("SUBTYPE")!="SUBTYPE List")
			sSubT.append(mpSubT.getString("SUBTYPE"));
	}
}

if (sSubT.length()==0)
{
	reportNotice("\n Contact mick.kelly");
	eraseInstance();
	return;
}

///////////////////////////////////////////////////////////////////////////////////////////////////// Read User XML /////////////////////////////////////////////////////////////////////////////////////////////////////

PropString strSubtype(1,sSubT,T("Specify Components Element SubType"));
strSubtype.setCategory("Components Element Subtpes");
strSubtype.setDescription(T( "Select the SubType to be assigned to the element for production routing."  ));

PropString strSubtypeType(2,"",T("Specify Type"));
strSubtypeType.setCategory("Components Element Subtpes");
strSubtypeType.setDescription(T( "Select the SubType to be assigned to the element for production routing."  ));

PropInt sColor(1,-1,"Color 2");
sColor.setCategory("Components Element Subtpes");
sColor.setDescription("Set the Colour for all Timbers");

if (_bOnDbCreated || _bOnInsert) setPropValuesFromCatalog(_kExecuteKey);
//if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);
_ThisInst.setSequenceNumber(0);


if(_bOnInsert)
{
	if( insertCycleCount()>1 )
	{
		eraseInstance();
		return;
	}
	
	if (_kExecuteKey=="")
		showDialogOnce();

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
	
	el.setSubType(strSubtype);
		
		Beam bmAll[] = el.beam();
		
		if (bmAll.length() < 1) continue;
		
		Beam arBeam[] = el.beam();
		for (int b = 0; b < arBeam.length(); b++)
		{
			//String strName = arBeam[b].name();
			//if (strName != "Critical Stud") { arBeam[b].setColor(sColor); }
			
			int strBeamType = arBeam[b].type();
			if (strBeamType != _kPost) { arBeam[b].setColor(sColor); }
			if (strBeamType != _kDummyBeam) { arBeam[b].setSubLabel(strSubtypeType); }
			
		}
			
		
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
#BeginMapX
<?xml version="1.0" encoding="utf-16"?>
<Hsb_Map>
  <lst nm="TslIDESettings">
    <lst nm="HostSettings">
      <dbl nm="PreviewTextHeight" ut="L" vl="0.03937008" />
    </lst>
    <lst nm="{E1BE2767-6E4B-4299-BBF2-FB3E14445A54}">
      <lst nm="BreakPoints" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="inches" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End