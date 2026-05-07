#Version 8
#BeginDescription
This tsl numbers all beams/sheets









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
/// <summary Lang=en>
/// This tsl numbers all genBeams
/// </summary>

/// <insert>
/// Select a set of elements
/// </insert>

/// <remark Lang=en>
/// </remark>


/*
*Modified by Miuck Kelly
*1.1 05.05.2021 : remove the numbering of the TSLs as they cause too mauch hassle.
*/

_ThisInst.setSequenceNumber(9999);
if (_bOnInsert) 
{
	if (insertCycleCount() > 1) 
	{
		eraseInstance();
		return;
	}

	_Entity.append(Group().collectEntities(true, Sheet(), _kModelSpace));
	_Entity.append(Group().collectEntities(true, Beam(), _kModelSpace));
	//_Entity.append(Group().collectEntities(true, TslInst(), _kModelSpace));

	return;
}

int allGenBeamsLabeled;
int infiniteLoopCount;
while (allGenBeamsLabeled < 1 || infiniteLoopCount > 50)
{
	for (int g = 0; g < _Entity.length(); g++) {
		
		GenBeam gBm = (GenBeam)_Entity[g];
		TslInst tsl = (TslInst)_Entity[g];
		if (gBm.bIsValid()) 
		{
			gBm.assignPosnum(0);
		}
		else if (tsl.bIsValid())
		{
			tsl.assignPosnum(0);
		}
	}
	allGenBeamsLabeled = true;
	for (int g = 0; g < _Entity.length(); g++) {
		
		GenBeam gBm = (GenBeam)_Entity[g];
		TslInst tsl = (TslInst)_Entity[g];
		if (gBm.bIsValid()) 
		{
			int posnum = gBm.posnum();
			if (posnum > -1) continue;
			allGenBeamsLabeled = false;
		}
		else if (tsl.bIsValid())
		{
			int posnum = tsl.posnum();
			if (posnum > -1) continue;
			allGenBeamsLabeled = false;
		}

	}
	infiniteLoopCount ++;
}
eraseInstance();
return;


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