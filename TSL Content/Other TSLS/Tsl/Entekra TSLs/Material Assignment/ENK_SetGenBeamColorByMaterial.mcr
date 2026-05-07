#Version 8
#BeginDescription

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
Unit(1,"mm");

String sPath= _kPathHsbCompany+"\\Abbund\\Materials.xml";

String sFind=findFile(sPath);

if (sFind=="")
{
	reportNotice("\n Materials not been set, please run hsbMaterial Utility or contact SupportDesk");
	eraseInstance();
	return;
}

Map mp;
mp.readFromXmlFile(sPath);

String sMaterials[0];

if (mp.hasMap("MATERIAL[]"))
{
	Map mpMaterials=mp.getMap("MATERIAL[]");
	for(int i=0; i<mpMaterials.length(); i++)
	{
		Map mpMaterial=mpMaterials.getMap(i);
		if (mpMaterial.getString("MATERIAL")!="DEFAULT")
			sMaterials.append(mpMaterial.getString("MATERIAL").makeUpper());
	}
}


PropString sMaterial1 (0,sMaterials,"Material 1");
PropInt sColor1(0,-1,"Color 1");
sMaterial1.setCategory("Material 1");
sColor1.setCategory("Material 1");

PropString sMaterial2 (1,sMaterials,"Material 2");
PropInt sColor2(1,-1,"Color 2");
sMaterial2.setCategory("Material 2");
sColor2.setCategory("Material 2");

PropString sMaterial3 (2,sMaterials,"Material 3");
PropInt sColor3(2,-1,"Color 3");
sMaterial3.setCategory("Material 3");
sColor3.setCategory("Material 3");

PropString sMaterial4 (3,sMaterials,"Material 4");
PropInt sColor4(3,-1,"Color 4");
sMaterial4.setCategory("Material 4");
sColor4.setCategory("Material 4");

PropString sMaterial5 (4,sMaterials,"Material 5");
PropInt sColor5(4,-1,"Color 5");
sMaterial5.setCategory("Material 5");
sColor5.setCategory("Material 5");

PropString sMaterial6 (5,sMaterials,"Material 6");
PropInt sColor6(5,-1,"Color 6");
sMaterial6.setCategory("Material 6");
sColor6.setCategory("Material 6");

PropString sMaterial7 (6,sMaterials,"Material 7");
PropInt sColor7(6,-1,"Color 7");
sMaterial7.setCategory("Material 7");
sColor7.setCategory("Material 7");

PropString sMaterial8 (7,sMaterials,"Material 8");
PropInt sColor8(7,-1,"Color 8");
sMaterial8.setCategory("Material 8");
sColor8.setCategory("Material 8");


PropString sMaterial9 (8,sMaterials,"Material 9");
PropInt sColor9(8,-1,"Color 9");
sMaterial9.setCategory("Material 9");
sColor9.setCategory("Material 9");


PropString sMaterial10 (9,sMaterials,"Material 10");
PropInt sColor10(9,-1,"Color 10");
sMaterial10.setCategory("Material 10");
sColor10.setCategory("Material 10");

PropString sMaterial11 (10,sMaterials,"Material 11");
PropInt sColor11(10,-1,"Color 11");
sMaterial11.setCategory("Material 11");
sColor11.setCategory("Material 11");


PropString sMaterial12 (11,sMaterials,"Material 12");
PropInt sColor12(11,-1,"Color 12");
sMaterial12.setCategory("Material 12");
sColor12.setCategory("Material 12");

PropString sMaterial13 (12,sMaterials,"Material 13");
PropInt sColor13(12,-1,"Color 13");
sMaterial13.setCategory("Material 13");
sColor13.setCategory("Material 13");

PropString sMaterial14 (13,sMaterials,"Material 14");
PropInt sColor14(13,-1,"Color 14");
sMaterial14.setCategory("Material 14");
sColor14.setCategory("Material 14");

PropString sMaterial15 (14,sMaterials,"Material 15");
PropInt sColor15(14,-1,"Color 15");
sMaterial15.setCategory("Material 15");
sColor15.setCategory("Material 15");

String sAllMaterials[]={sMaterial1,sMaterial2,sMaterial3,sMaterial4,sMaterial5,sMaterial6, sMaterial7, sMaterial8, sMaterial9, sMaterial10, sMaterial11, sMaterial12, sMaterial13, sMaterial14, sMaterial15};
int sAllColors[]={sColor1,sColor2,sColor3,sColor4,sColor5,sColor6,sColor7,sColor8,sColor9,sColor10,sColor11,sColor12,sColor13,sColor14,sColor15};


if (_bOnDbCreated || _bOnInsert) setPropValuesFromCatalog(_kExecuteKey);
_ThisInst.setSequenceNumber(1000);

if(_bOnInsert){
	if( insertCycleCount()>1 ){
		eraseInstance();
		return;
	}
	if (_kExecuteKey=="")
		showDialogOnce();
		
	PrEntity ssE("\n"+T("Select a set of elements"), Element());
	
	if( ssE.go() ){
		_Element.append(ssE.elementSet());
	}
	
	return;
}

if( _Element.length()==0 ){
	eraseInstance();
	return;
}

for( int e=0; e<_Element.length(); e++ )
{
	Element el = _Element[e];
	if (!el.bIsValid()) continue;
	
	GenBeam bmAll[]=el.genBeam();
	
	for (int i=0;i<bmAll.length();i++)
	{
		GenBeam gbm=bmAll[i];
		String sThisMat=gbm.material();
		sThisMat.makeUpper();
		sThisMat.trimLeft();
		sThisMat.trimRight();
		int nIndex=sAllMaterials.find(sThisMat,-1);
		if(nIndex !=-1)
		{
			gbm.setColor(sAllColors[nIndex]);
		}
	}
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