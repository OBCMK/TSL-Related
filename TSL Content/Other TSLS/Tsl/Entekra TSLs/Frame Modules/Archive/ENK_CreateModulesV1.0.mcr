#Version 8
#BeginDescription
Last modified by: Anno Sportel (support.nl@hsbcad.com)

12.03.2020  -  version 1.00

This tsl will create modules of beams in a wall. All touching verticals, opening beams will be taken into account. Blocking pieces are only inlcuded if they are inside an opening.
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
// constants //region
/// <summary Lang=en>
///  This tsl will create modules of beams in a wall. All touching verticals, opening beams will be taken into account. Blocking pieces are only inlcuded if they are inside an opening.
/// </summary>

/// <insert>
/// Select a set of elements
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>

/// <version  value="1.00" date="12-03-2020"></version>

/// <history>
/// AS - 1.00 - 12-03-2020 -  Pilot version.
/// </history>
//endregion

double vectorTolerance = U(0.01,"mm");	
String sLastInserted =T("|_LastInserted|");	
String executeKey = "ManualInsert";

PropInt standardColorIndex(0, 32, T("|Standard beam color|"));
PropInt moduleColorIndex(1, 2, T("|Module beam color|"));


// Set properties if inserted with an execute key
String catalogNames[] = TslInst().getListOfCatalogNames(scriptName());
if( _bOnDbCreated && catalogNames.find(_kExecuteKey) != -1 ) 
{
	setPropValuesFromCatalog(_kExecuteKey);	
}

// bOnInsert
if(_bOnInsert)
{
	if (insertCycleCount()>1) { eraseInstance(); return; }
				
// silent/dialog
	String sKey = _kExecuteKey;
	sKey.makeUpper();

	if (sKey.length()>0)
	{
		String sEntries[] = TslInst().getListOfCatalogNames(scriptName());
		for(int i=0;i<sEntries.length();i++)
		{
			sEntries[i] = sEntries[i].makeUpper();	
		}
		
		if (sEntries.find(sKey)>-1)
		{
			setPropValuesFromCatalog(sKey);
			setCatalogFromPropValues(sLastInserted); // use because lastinserted was not set (should not be needed)
		}
		else
		{
			setPropValuesFromCatalog(sKey);
			setCatalogFromPropValues(sLastInserted); // use because lastinserted was not set (should not be needed)
		}
	}	
	else	
	{
		showDialog();
		setCatalogFromPropValues(sLastInserted); // use because lastinserted was not set (should not be needed)
	}
	
	// prompt for elements
	PrEntity ssE(T("|Select element(s)|"), Element());
  	if (ssE.go())
  	{
		_Element.append(ssE.elementSet());
  	}

	
	for (int e=0;e<_Element.length();e++) 
	{
		// prepare tsl cloning
		TslInst tslNew;
		Vector3d vecXTsl= _XE;
		Vector3d vecYTsl= _YE;
		GenBeam gbsTsl[] = {};
		Entity entsTsl[0];
		entsTsl.append(_Element[e]);
		Point3d ptsTsl[] = {};
		int nProps[]={};
		double dProps[]={};
		String sProps[]={};
		Map mapTsl;	
		String sScriptname = scriptName();
		
		ptsTsl.append(_Element[e].coordSys().ptOrg());
		
		tslNew.dbCreate(scriptName(),vecXTsl, vecYTsl, gbsTsl, entsTsl, ptsTsl, sLastInserted, true, mapTsl, executeKey, "");
	}
				
	eraseInstance();		
	return;
}	
// end on insert	__________________
	
// validate and declare element variables
if (_Element.length()<1)
{
	reportMessage(TN("|Element reference not found.|"));
	eraseInstance();
	return;	
}

Element el = _Element[0];
CoordSys cs = el.coordSys();
Vector3d vecX = cs.vecX();
Vector3d vecY = cs.vecY();
Vector3d vecZ = cs.vecZ();
Point3d ptOrg = cs.ptOrg();

Plane pnZ(ptOrg, vecZ);

// Create a combined  plane profile of all possible module beams, exclude blocking and plates.
// Loop over all rings of the plane profile and keep track of a ring index for the beams which  are responsible for this ring.
// If there are multiple beams responsible for the ring, then we mark the responsible beams as a module.

PlaneProfile moduleProfile(cs);
Beam beams[] = el.beam();
Beam possibleModuleBeams[0];
int moduleRingIndexes[0];
for (int b=0;b<beams.length();b++)
{
	Beam bm = beams[b];
	if (bm.module() == "" && abs(bm.vecX().dotProduct(vecX)) > vectorTolerance ) continue;
	
	PlaneProfile beamProfile(cs);
	beamProfile.unionWith(bm.envelopeBody().shadowProfile(pnZ));
	beamProfile.shrink(-U(5));
	moduleProfile.unionWith(beamProfile);
	
	possibleModuleBeams.append(bm);
	moduleRingIndexes.append(-1);
}
moduleProfile.shrink(U(5));
moduleProfile.vis(3);

PLine potentialModuleRings[] = moduleProfile.allRings();
int openingRings[] = moduleProfile.ringIsOpening();

for (int r = 0; r < potentialModuleRings.length(); r++)
{
	if (openingRings[r]) continue;
	
	PlaneProfile moduleRing(cs);
	moduleRing.joinRing(potentialModuleRings[r], _kAdd);
	
	for (int b = 0; b < possibleModuleBeams.length(); b++)
	{
		Beam bm = possibleModuleBeams[b];
		if (moduleRing.pointInProfile(bm.ptCenSolid()) == _kPointInProfile)
		{
			moduleRingIndexes[b] = r;
		}
	}
}

int moduleIndexes[0];
for (int b = 0; b < possibleModuleBeams.length(); b++)
{
	Beam possibleModuleBeam = possibleModuleBeams[b];
	int thisModuleIndex = moduleRingIndexes[b];
	
	possibleModuleBeam.setModule("");
	possibleModuleBeam.setColor(standardColorIndex);
	
	for (int c = 0; c < possibleModuleBeams.length(); c++)
	{
		if (b == c)continue;
		
		int otherModuleIndex = moduleRingIndexes[c];
		if (thisModuleIndex == otherModuleIndex)
		{
			int moduleIndex = moduleIndexes.find(thisModuleIndex);
			if ( moduleIndex== -1)
			{
				moduleIndexes.append(thisModuleIndex);
				moduleIndex = (moduleIndexes.length() - 1);
			}
			possibleModuleBeam.setModule(el.handle() + "_" + moduleIndex);
			possibleModuleBeam.setColor(moduleColorIndex);
			break;
		}
	}
}

if (_kExecuteKey == executeKey || _bOnElementConstructed)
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