#Version 8
#BeginDescription
SB: tsl stub for testing. Needs to be properly implemented
#End
#Type S
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#FileState 1
#MajorVersion 0
#MinorVersion 0
#KeyWords extrusion profile explode
#BeginContents

Display dp(-1);
for (int i=0; i <_Beam.length(); i++)
{
	if (!_Beam[i].bIsValid())
	{
		continue;
	}
	dp.draw(LineSeg(_Beam[i].ptCen(),_Beam[i].ptCen()+_Beam[i].vecZ()*_Beam[i].dH()*0.6));
}
#End
#BeginThumbnail

#End
