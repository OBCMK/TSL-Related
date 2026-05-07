#Version 8
#BeginDescription
Last modified by: Ronald van Wijngaarden (support.nl@hsbcad.com)
25.07.2019  -  version 1.00

















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl regenerates a certain sheeting zone but gives the ability before generating the sheeting zone, to exclude studs from being a possible split location.
/// </summary>

/// <insert>
/// Select beams(s)
/// </insert>

/// <version  value="1.00" date="25.07.2019"></version>

/// <history>
/// Rvw - 1.00 - 25.07.2019	 - Pilot version

/// </history>

double dEps = U(.001,"mm");
double vectorTolerance = Unit(0.01, "mm");
double pointTolerance = U(0.1);
double distanceTolerance = U(0.01);

int zoneIndexes[] = {1,2,3,4,5,6,7,8,9,10};

String categories[] = 
{
	T("|General|")
};

PropInt sheetZoneToRegenerate (1, zoneIndexes, T("|Sheet zone to regenerate|"));
sheetZoneToRegenerate.setCategory(categories[0]);
sheetZoneToRegenerate.setDescription(T("|Give the sheet zone which needs to be regenerated without considering the selected beams at sheet splits|."));

int sheetZone[] = {sheetZoneToRegenerate};

// Set properties if inserted with an execute key
String arSCatalogNames[] = TslInst().getListOfCatalogNames(scriptName());
if( _bOnDbCreated && arSCatalogNames.find(_kExecuteKey) != -1 ) 
	setPropValuesFromCatalog(_kExecuteKey);

if( _bOnInsert )
{
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
		
	if( _kExecuteKey == "" || arSCatalogNames.find(_kExecuteKey) == -1)
	{
		showDialog();		
	}
	
	//Select beam(s)
	PrEntity ssBm(T("|Select one or more beams|"), Beam());
	if (ssBm.go()) 
	{
		_Beam.append(ssBm.beamSet());
	}
	
	return;
}

if (_Beam.length() == 0) {
	reportMessage(TN("|Invalid selection|!"));
	eraseInstance();
	return;
}

Element elements[0];

for (int b=0;b<_Beam.length();b++) 
{ 
	Beam beam = _Beam[b];
	beam.setBIsDummy(true);
	
	Element bmElement = beam.element();

	if (elements.find(bmElement) == -1)
	{
		elements.append(bmElement);
	}
}//next b

//triggerGenerateSheeting
for (int e=0;e<elements.length();e++) 
{ 
	Element element = elements[e];
	element.triggerGenerateSheeting(sheetZone, 1);	
}//next e

//set dummyBeam to be false
for (int b=0;b<_Beam.length();b++) 
{ 
	Beam beam = _Beam[b]; 
	beam.setBIsDummy(false);
}//next b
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