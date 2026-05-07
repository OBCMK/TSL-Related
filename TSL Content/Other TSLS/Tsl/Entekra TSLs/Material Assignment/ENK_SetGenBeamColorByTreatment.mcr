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

String sPath= _kPathHsbCompany+"\\Abbund\\ENKTimberTreatment.xml";

String sFind=findFile(sPath);

if (sFind=="")
{
	reportNotice("\n ENKTimberTreatment not been set");
	eraseInstance();
	return;
}

Map mp;
mp.readFromXmlFile(sPath);

String sMaterials[0];

if (mp.hasMap("Treatment[]"))
{
	Map mpMaterials=mp.getMap("Treatment[]");
	for(int i=0; i<mpMaterials.length(); i++)
	{
		Map mpMaterial=mpMaterials.getMap(i);
		if (mpMaterial.getString("Treatment")!="DEFAULT")
			sMaterials.append(mpMaterial.getString("Treatment").makeUpper());
	}
}


PropString sMaterial1 (0,sMaterials,"Treatment 1");
PropInt sColor1(0,-1,"Color 1");
sMaterial1.setCategory("Treatment 1");
sColor1.setCategory("Treatment 1");

PropString sMaterial2 (1,sMaterials,"Treatment 2");
PropInt sColor2(1,-1,"Color 2");
sMaterial2.setCategory("Treatment 2");
sColor2.setCategory("Treatment 2");

PropString sMaterial3 (2,sMaterials,"Treatment 3");
PropInt sColor3(2,-1,"Color 3");
sMaterial3.setCategory("Treatment 3");
sColor3.setCategory("Treatment 3");

PropString sMaterial4 (3,sMaterials,"Treatment 4");
PropInt sColor4(3,-1,"Color 4");
sMaterial4.setCategory("Treatment 4");
sColor4.setCategory("Treatment 4");

PropString sMaterial5 (4,sMaterials,"Treatment 5");
PropInt sColor5(4,-1,"Color 5");
sMaterial5.setCategory("Treatment 5");
sColor5.setCategory("Treatment 5");

PropString sMaterial6 (5,sMaterials,"Treatment 6");
PropInt sColor6(5,-1,"Color 6");
sMaterial6.setCategory("Treatment 6");
sColor6.setCategory("Treatment 6");

PropString sMaterial7 (6,sMaterials,"Treatment 7");
PropInt sColor7(6,-1,"Color 7");
sMaterial7.setCategory("Treatment 7");
sColor7.setCategory("Treatment 7");

PropString sMaterial8 (7,sMaterials,"Treatment 8");
PropInt sColor8(7,-1,"Color 8");
sMaterial8.setCategory("Treatment 8");
sColor8.setCategory("Treatment 8");


PropString sMaterial9 (8,sMaterials,"Treatment 9");
PropInt sColor9(8,-1,"Color 9");
sMaterial9.setCategory("Treatment 9");
sColor9.setCategory("Treatment 9");


PropString sMaterial10 (9,sMaterials,"Treatment 10");
PropInt sColor10(9,-1,"Color 10");
sMaterial10.setCategory("Treatment 10");
sColor10.setCategory("Treatment 10");

PropString sMaterial11 (10,sMaterials,"Treatment 11");
PropInt sColor11(10,-1,"Color 11");
sMaterial11.setCategory("Treatment 11");
sColor11.setCategory("Treatment 11");


PropString sMaterial12 (11,sMaterials,"Treatment 12");
PropInt sColor12(11,-1,"Color 12");
sMaterial12.setCategory("Treatment 12");
sColor12.setCategory("Treatment 12");

PropString sMaterial13 (12,sMaterials,"Treatment 13");
PropInt sColor13(12,-1,"Color 13");
sMaterial13.setCategory("Treatment 13");
sColor13.setCategory("Treatment 13");

PropString sMaterial14 (13,sMaterials,"Treatment 14");
PropInt sColor14(13,-1,"Color 14");
sMaterial14.setCategory("Treatment 14");
sColor14.setCategory("Treatment 14");

PropString sMaterial15 (14,sMaterials,"Treatment 15");
PropInt sColor15(14,-1,"Color 15");
sMaterial15.setCategory("Treatment 15");
sColor15.setCategory("Treatment 15");

String sAllMaterials[]={sMaterial1,sMaterial2,sMaterial3,sMaterial4,sMaterial5,sMaterial6, sMaterial7, sMaterial8, sMaterial9, sMaterial10, sMaterial11, sMaterial12, sMaterial13, sMaterial14, sMaterial15};
int sAllColors[]={sColor1,sColor2,sColor3,sColor4,sColor5,sColor6,sColor7,sColor8,sColor9,sColor10,sColor11,sColor12,sColor13,sColor14,sColor15};

if (_bOnDbCreated || _bOnInsert) setPropValuesFromCatalog(_kExecuteKey);
//if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);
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
		String sThisMat=gbm.grade();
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
    <lst nm="HOSTSETTINGS">
      <dbl nm="PREVIEWTEXTHEIGHT" ut="L" vl="0.03937008" />
    </lst>
    <lst nm="{E1BE2767-6E4B-4299-BBF2-FB3E14445A54}">
      <lst nm="BREAKPOINTS" />
    </lst>
  </lst>
  <unit ut="L" uv="inches" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End