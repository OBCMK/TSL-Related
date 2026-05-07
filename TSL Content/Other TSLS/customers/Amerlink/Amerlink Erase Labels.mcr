#Version 7
#BeginDescription
v: 1.0 initial version  Date: 18/Jan/2007  Author: Alberto Jena (aj@hsb-cad.com)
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
if( _bOnInsert )
{
	PrEntity ssE(T("Select a set of beams"),Beam());
	if( ssE.go() ) {
	_Beam = ssE.beamSet();
	}
	return;
}

Beam bm[0];
bm=_Beam;

Map mapToExport;

for (int i=0; i<bm.length(); i++)
{
	Map mapBm= bm[i].subMap("AMERLINK");
	
	if (!(mapBm.hasString("MAPKEY")))
		continue;
	
	mapBm.setString("NOTCH_1", " ");
	
	mapBm.setString("NOTCH_2", " ");
	
	mapBm.setString("TOP_CUT_LOC", " ");
	
	mapBm.setString("TOP_CUT_LENGTH", " ");
	
	mapBm.setString("TOP_CUT_DEPTH", " ");
	
	mapBm.setString("BOT_CUT_LOC", " ");
	
	mapBm.setString("BOT_CUT_LENGTH", " ");
	
	mapBm.setString("BOT_CUT_DEPTH", " ");

	mapBm.setString("LENGTH", " ");

	mapBm.setString("MAPKEY", " ");

	bm[i].setSubMap("AMERLINK", mapBm);

}

eraseInstance();

#End
#BeginThumbnail

#End
