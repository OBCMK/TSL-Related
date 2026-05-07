#Version 8
#BeginDescription
Sets the timber name, material & grade based on beam types for stickframe walls, and copy the material of all the sheets to the name field.

Last modified by: Mick Kelly [mick.kelly@entekra.com]
Date: 05.02.2019 - version 2.5



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/*
* REVISION HISTORY
* -------------------------
*
* Created by: Mick Kelly (mick.kelly@entekra.com)
* date: 17.06.2019
* version 1.0: Release Version
*/

_ThisInst.setSequenceNumber(500);

Unit(1,"mm"); // script uses mm

String sArNY[] = {T("No"), T("Yes")};

PropString sColor(0, sArNY, T("Set Default Color"),0);
sColor.setDescription(T("Set All the beam with Default Color"));
int bColor = sArNY.find(sColor,0);

PropString sModule(1, sArNY, T("Set Module Beam with Default Color"),0);
sModule.setDescription(T("Overwrite the Module Beam Color"));
int bModule = sArNY.find(sModule,0);

PropString sSetInfo(23, sArNY, T("Set Information Field"),1);
sSetInfo.setDescription(T("Set the information field if it doesnt have any"));
int bSetInfo = sArNY.find(sSetInfo,0);

PropString sSetLabel(26, sArNY, T("Set subLabel with Group Name"),1);
sSetLabel.setDescription(T("Set the sublabel field with the name of the group that the wall belongs to"));
int bSetLabel = sArNY.find(sSetLabel,0);

PropString sWallType(27, sArNY, T("Append Wall Type to subLabel"),1);
sWallType.setDescription(T("Append the wall type after the group to the sublabel field of every beam"));
int bWallType = sArNY.find(sWallType,0);

PropString sUseDetailProperties(31, sArNY, T("|Use detail beam properties (if any)|"),0);
sUseDetailProperties.setDescription(T("Uses the properties of a beam defined in details if any"));
int nUseDetailProperties = sArNY.find(sUseDetailProperties,0);

PropString sFilterBeams(28, "X;", T("|Exclude Color on Beams with Code|"));
sFilterBeams.setDescription(T("|Separate multiple entries by|") +" ';'");

PropInt nColorDef (0, 7, T("Default Color"));
nColorDef.setDescription("");

int nBmType[0];
String sBmName[0];
int nColor[0];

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

String sMaterial[0];

if (mp.hasMap("MATERIAL[]"))
{
	Map mpMaterials=mp.getMap("MATERIAL[]");
	for(int i=0; i<mpMaterials.length(); i++)
	{
		Map mpMaterial=mpMaterials.getMap(i);
		if (mpMaterial.getString("MATERIAL")!="DEFAULT")
			sMaterial.append(mpMaterial.getString("MATERIAL"));
	}
}

if (sMaterial.length()==0)
{
	reportNotice("\n Materials not been set, please run hsbMaterial Utility or contact SupportDesk");
	eraseInstance();
	return;
}


PropString sMaterialToSet(29, sMaterial, T("Material"));
PropString sGradeToSet(22, "", T("Grade"));


if(_bOnInsert)
{
	if( insertCycleCount()>1 ){
		eraseInstance();
		return;
	}

	if (_kExecuteKey=="")
		showDialogOnce();
}

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

String sBmID[0];
int nBmTypeByID[0];
nBmType.append(_kSFTopPlate);					sBmName.append("Beam");					nColor.append(5);
nBmType.append(_kSFVeryTopPlate);				sBmName.append("Beam");					nColor.append(5);
nBmType.append(_kSFAngledTPLeft);				sBmName.append("Beam");					nColor.append(5);
nBmType.append(_kSFAngledTPRight);				sBmName.append("Beam");					nColor.append(5);
nBmType.append(_kSFVeryTopPlate);				sBmName.append("Beam");					nColor.append(5);
nBmType.append(_kBeam);							sBmName.append("Beam");					nColor.append(5);

String sbmCode[0];
String nBmTypeByGrade[0];
int nBmTypeByCode[0];


sbmCode.append("BEAM");			nBmTypeByCode.append(_kBeam);					nBmTypeByGrade.append(" ");


String sBmCodeExclude[0];
//sBmCodeExclude.append("H");

if(_bOnInsert)
{
	//_Map.setInt("nExecutionMode", 1);
	//showDialogOnce();
	//if (insertCycleCount()>1) { eraseInstance(); return; }
	PrEntity ssE(T("Please select Elements"),ElementWall());
 	if (ssE.go())
	{
 		Element ents[0];
 		ents = ssE.elementSet();
 		for (int i = 0; i < ents.length(); i++ )
		 {
 			ElementWall el = (ElementWall) ents[i];
 			_Element.append(el);
 			
 		 }
 	}
	return;
}

if (_Element.length()==0)
{
	eraseInstance();
	return;
}


setDependencyOnEntity(_Element[0]);

int nErase=FALSE;

//Write the mapX with the information for the other TSL to find it.
Map mpProperties;
//mpProperties.setMapName("BEAMPROPERTIES");
for (int i=0; i<nBmType.length(); i++)
{
	Map mpType;
	mpType.setInt("TYPE", nBmType[i]);
	mpType.setString("NAME", sBmName[i]);
	mpProperties.appendMap("BEAMTYPE", mpType);
}
mpProperties.setString("BEAMMATERIAL", sMaterialToSet);
mpProperties.setString("BEAMGRADE", sGradeToSet);

// transform filter tsl property into array
String sBeamFilter[0];
String sList = sFilterBeams;
int bBmFilter;

while (sList.length()>0 || sList.find(";",0)>-1)
{
	String sToken = sList.token(0);	
	sToken.trimLeft();
	sToken.trimRight();		
	sToken.makeUpper();
	sBeamFilter.append(sToken);
	//double dToken = sToken.atof();
	//int nToken = sToken.atoi();
	int x = sList.find(";",0);
	sList.delete(0,x+1);
	sList.trimLeft();	
	if (x==-1)
		sList = "";	
}

for (int e=0; e<_Element.length(); e++)
{
	ElementWall el=(ElementWall) _Element[e];
	if (!el.bIsValid())
		continue;
		
	el.setSubMapX("BEAMPROPERTIES", mpProperties);
	
	Beam bmAll[]=el.beam();
	_Pt0=el.ptOrg();
	
	CoordSys cs=el.coordSys();
	Vector3d vx=cs.vecX();
	Vector3d vz=cs.vecZ();
	
	double dElBeamWidth=el.dBeamWidth();
	double dElBeamHeight=el.dBeamHeight();
	
	String sGrade="";
	String sMat="";
	
	String sElType=el.code();
	
	Group groupName=el.elementGroup();
	String sGroupName=groupName.namePart(0)+"\\";
	sGroupName+=groupName.namePart(1);

	Beam bmLeft[0];
	Beam bmRight[0];
	
	for (int i=0; i<bmAll.length(); i++)
	{
		Beam bm=bmAll[i];
		int nBeamType=bm.type();
		
		String sID=bm.hsbId();
		int nLocationID=sBmID.find(sID, -1);
		
		if (nLocationID!=-1)
		
		{
			bm.setType(_kBeam);
			bm.setName("Beam");
				bm.setColor(5);
		}
		
		
		String sCode=bm.beamCode().token(0);
		int nLocationCode=sbmCode.find(sCode, -1);
		
		if (nLocationCode!=-1)
		{
			bm.setType(_kBeam);
			bm.setName("Beam");
			bm.setColor(5);
		}
		
	
	
	
	}	
	
	
	

	
	

	
	


	
	for (int i=0; i<bmAll.length(); i++)
	{
		Beam bm=bmAll[i];
		int nBeamType=bm.type();
		
		String sThisMaterial=bm.material();
		sThisMaterial.trimLeft();
		sThisMaterial.trimRight();
		sThisMaterial.makeUpper();
		
		String sCode=bmAll[i].beamCode().token(0);
		//int nLocationCode=sbmCode.find(sCode, -1);
		
		int nExclude=sBmCodeExclude.find(sCode, -1);
		
		int nExcludeColor=sBeamFilter.find(sCode, -1);
		
		String sName;
		
		int nLocation=nBmType.find(nBeamType, -1);
		if (nLocation!=-1)
		{
			sName=bm.name();
			sName.makeUpper();
			sName.trimLeft();
			sName.trimRight();
				
		
		
			if (nBeamType==_kSFTopPlate)
			{
				bm.setType(_kBeam);
				bm.setName("Beam");
							bm.setColor(5);
			}
				if (nBeamType==_kSFVeryTopPlate)
			{
				bm.setType(_kBeam);
				bm.setName("Beam");
							bm.setColor(5);
			}
				if (nBeamType==_kTopPlate)
			{
				bm.setType(_kBeam);
				bm.setName("Beam");
							bm.setColor(5);
			}
		
		
		

			
		}
		
		
	
	
	}
	

	
}



if (_bOnElementConstructed)
{
	eraseInstance();
	return;
}



















#End
#BeginThumbnail


#End