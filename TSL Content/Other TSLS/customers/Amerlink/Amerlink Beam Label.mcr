#Version 8
#BeginDescription
v: 1.4 allow Multiple top & bottom cuts  Date: 06/Jun/2007  Author: Alberto Jena (aj@hsb-cad.com)

v: 1.2 bugfix  Date: 12/Mar/2007  Author: Alberto Jena (aj@hsb-cad.com)
v: 1.1 add the double length to allow sort the precuts  Date: 26/Feb/2007  Author: Alberto Jena (aj@hsb-cad.com)
v: 1.0 initial version  Date: 11/Jan/2007  Author: Alberto Jena (aj@hsb-cad.com)




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 4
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
	int n=mapBm.length();
	
	if (!(mapBm.hasString("MAPKEY")))
		continue;
	
	if (!(mapBm.hasString("NOTCH_1")))
		mapBm.setString("NOTCH_1", " ");
	
	if (!(mapBm.hasString("NOTCH_2")))
		mapBm.setString("NOTCH_2", " ");
	
	if (!(mapBm.hasString("TOP_CUT_LOC")))
		mapBm.setString("TOP_CUT_LOC", " ");
	
	if (!(mapBm.hasString("TOP_CUT_LENGTH")))
		mapBm.setString("TOP_CUT_LENGTH", " ");
	
	if (!(mapBm.hasString("TOP_CUT_DEPTH")))
		mapBm.setString("TOP_CUT_DEPTH", " ");
	
	if (!(mapBm.hasString("BOT_CUT_LOC")))
		mapBm.setString("BOT_CUT_LOC", " ");
	
	if (!(mapBm.hasString("BOT_CUT_LENGTH")))
		mapBm.setString("BOT_CUT_LENGTH", " ");
	
	if (!(mapBm.hasString("BOT_CUT_DEPTH")))
		mapBm.setString("BOT_CUT_DEPTH", " ");
		
	mapBm.setDouble("LENGTH_D", bm[i].dL());
	
	Map mapToSent;
	
	mapToSent.setString("NOTCH_1", mapBm.getString("NOTCH_1"));
	mapToSent.setString("NOTCH_2", mapBm.getString("NOTCH_2"));
	
	mapToSent.setString("LENGTH", mapBm.getString("LENGTH"));
	mapToSent.setString("MAPKEY", mapBm.getString("MAPKEY"));
	
	mapToSent.setString("TOP_CUT_LOC_1", mapBm.getString("TOP_CUT_LOC_1"));
	mapToSent.setString("TOP_CUT_LENGTH_1", mapBm.getString("TOP_CUT_LENGTH_1"));
	mapToSent.setString("TOP_CUT_DEPTH_1", mapBm.getString("TOP_CUT_DEPTH_1"));

	mapToSent.setString("TOP_CUT_LOC_2", mapBm.getString("TOP_CUT_LOC_2"));
	mapToSent.setString("TOP_CUT_LENGTH_2", mapBm.getString("TOP_CUT_LENGTH_2"));
	mapToSent.setString("TOP_CUT_DEPTH_2", mapBm.getString("TOP_CUT_DEPTH_2"));

	mapToSent.setString("BOT_CUT_LOC_1", mapBm.getString("BOT_CUT_LOC_1"));
	mapToSent.setString("BOT_CUT_LENGTH_1", mapBm.getString("BOT_CUT_LENGTH_1"));
	mapToSent.setString("BOT_CUT_DEPTH_1", mapBm.getString("BOT_CUT_DEPTH_1"));

	mapToSent.setString("BOT_CUT_LOC_2", mapBm.getString("BOT_CUT_LOC_2"));
	mapToSent.setString("BOT_CUT_LENGTH_2", mapBm.getString("BOT_CUT_LENGTH_2"));
	mapToSent.setString("BOT_CUT_DEPTH_2", mapBm.getString("BOT_CUT_DEPTH_2"));

	mapToSent.setDouble("LENGTH_D", mapBm.getDouble("LENGTH_D"));
	
	int nTop=1;
	int nBot=1;
	for (int j=0; j<mapBm.length(); j++)
	{
		if (mapBm.keyAt(j)=="TOP_CUT_LOC" && nTop==1)
		{
			mapToSent.setString("TOP_CUT_LOC_1", mapBm.getString(j));
			mapToSent.setString("TOP_CUT_LENGTH_1", mapBm.getString(j+1));
			mapToSent.setString("TOP_CUT_DEPTH_1", mapBm.getString(j+2));
			j+=2;
			nTop=2;
			
		}
		if (mapBm.keyAt(j)=="BOT_CUT_LOC" && nBot==1)
		{
			mapToSent.setString("BOT_CUT_LOC_1", mapBm.getString(j));
			mapToSent.setString("BOT_CUT_LENGTH_1", mapBm.getString(j+1));
			mapToSent.setString("BOT_CUT_DEPTH_1", mapBm.getString(j+2));
			j+=2;
			nBot=2;
		}
		if (mapBm.keyAt(j)=="TOP_CUT_LOC" && nTop==2)
		{
			mapToSent.setString("TOP_CUT_LOC_2", mapBm.getString(j));
			mapToSent.setString("TOP_CUT_LENGTH_2", mapBm.getString(j+1));
			mapToSent.setString("TOP_CUT_DEPTH_2", mapBm.getString(j+2));
			j+=2;
			nTop=2;
			
		}
		if (mapBm.keyAt(j)=="BOT_CUT_LOC" && nBot==2)
		{
			mapToSent.setString("BOT_CUT_LOC_2", mapBm.getString(j));
			mapToSent.setString("BOT_CUT_LENGTH_2", mapBm.getString(j+1));
			mapToSent.setString("BOT_CUT_DEPTH_2", mapBm.getString(j+2));
			j+=2;
			nBot=2;
		}
	}
	
	
	//mapBm.writeToXmlFile(_kPathHsbInstall +"\\Amerlink\\beammap.xml");
	

	//mapToExport.setMap("AMERLINK"+i, mapBm);
	mapToExport.setMap("AMERLINK"+i, mapToSent);
	
	mapToExport.writeToXmlFile(_kPathHsbInstall +"\\Amerlink\\exportmap.xml");
	
	//mapToSent.writeToXmlFile(_kPathHsbInstall +"\\Amerlink\\maptosent.xml");
}

String strDllPath   = _kPathHsbInstall + "\\Amerlink\\hsbBeamLabels.dll";
//String strDllPath   = _kPathHsbInstall + "\\Amerlink\\hsbBeamLabelXmlMap.dll";

//String strDllPath   = "C:\\Documents and Settings\\Alberto\\My Documents\\Visual Studio 2005\\getmap1\\getmap1\\bin\\Debug\\getmap1.dll";
String strClassName = "hsbBeamLabels.getMapCl";
String strFunction  = "xmlMap";

Map rmap = callDotNetFunction2(strDllPath, strClassName, strFunction, mapToExport);

eraseInstance();






#End
#BeginThumbnail





#End
