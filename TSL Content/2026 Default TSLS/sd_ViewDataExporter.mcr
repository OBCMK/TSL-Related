#Version 8
#BeginDescription
Used in an MP Shopdrawing Layout block. Records all Shopdraw map information to subMapX on the MP Entity (entCollector) with the key "mpShopdrawData"

version value="1.0" date="6nov2020" author="thorsten.huck@hsbcad.com"
HSB-9621 this tool controls a potential protection area for tagging
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 0
#MinorVersion 17
#KeyWords 
#BeginContents
/*
***********************  November 2017,  Thorsten Huck & Craig Colomb  ***********************************

Used in an MP Shopdrawing Layout block. Records all Shopdraw map information to subMapX on the 
MP Entity (entCollector) with the key "mpShopdrawData" for use by MS scripts

Note that ViewData is recorded only for ShopDrawViews which are present in the _Entity array of this script

The entire _Map is stored on entCollector so that existing code samples and snippets traditionally used in
Layout Block scripts will still work on the retreived map.

sd_ViewDataExporter can also optionally create Model space scripts with a reference to the entCollector.
To register for this service and be displayed in Properties, the script name must start with sdMS (not case sensitive)
Script must be either inserted in .dwg or present in hsbCompany/Tsl folder

ViewData stored by this script is augmented with a PlaneProfile representing the outline of the ShopDrawView
This allows MS scripts to find the appropriate ViewData for a particular location using PointInProfile();
Find this entry in the ViewData Map by mpViewData.getPlaneProfile("ppShopdrawView");

*/
//
//Map mpDB;
//String stDB = "T:\\hsbCAD_Details\\TSL\\Catalog\\CollectionEntityCuttingBlock.xml";
//String stFile = findFile(stDB);
//mpDB.readFromXmlFile(stDB);


/// <History>//region
/// <version value="1.0" date="6nov2020" author="thorsten.huck@hsbcad.com"> HSB-9621 this tool controls a potential protection area for tagging </version>
/// <version value="0.17" date="16oct2018" author="thorsten.huck@hsbcad.com"> new hardcoded list of supported custom MS scriptNames </version>
/// <version value="0.16" date="19apr2018" author="thorsten.huck@hsbcad.com"> text height in setup mode set to 40mm</version>
/// <version value="0.15" date="20dec2017" author="thorsten.huck@hsbcad.com"> bugfix catalog path, collects TslScripts of current dwg </version>
/// <version value="0.14" date="13nov2017" author="thorsten.huck@hsbcad.com"> bugfix reading support and content folders </version>
/// <version value="0.13" date="13nov2017" author="thorsten.huck@hsbcad.com"> some strings for translation unified, setup display added </version>
/// </History>

/// <insert Lang=en>
/// Select viewport(s), select properties or catalog entry and press OK
/// </insert>

//endregion

// constants //region
	U(1,"mm");	
	double dEps =U(.1);
	int nDoubleIndex, nStringIndex, nIntIndex;
	String sDoubleClick= "TslDoubleClick";
	int bDebug=_bOnDebug;
	bDebug = (projectSpecial().makeUpper().find("DEBUGTSL",0)>-1?true:(projectSpecial().makeUpper().find(scriptName().makeUpper(),0)>-1?true:bDebug));	
	String sDefault =T("|_Default|");
	String sLastInserted =T("|_LastInserted|");	
	String category = T("|General|");
	String sNoYes[] = { T("|No|"), T("|Yes|")};
	//endregion


//region find TSls available for dbCreate on shopdraw generation
String stScriptName = scriptName();
MapObject moMSShopdrawScripts("moMSShopdrawScript", "mpScriptNames");
//moMSShopdrawScripts.setMap(Map());
Map mpScriptNames;
int bNeedToScanForScripts;

if(moMSShopdrawScripts.bIsValid())//__MapObject has already been created
{ 
	//__get the existing map
	mpScriptNames = moMSShopdrawScripts.map();
}
else //__when MO has not yet been created, look for scripts with proper name and record them.
{ 
	bNeedToScanForScripts = true;
}

//__when script is run outside of context of MP Layout block generation, also update list
if ( ! _bOnGenerateShopDrawing) bNeedToScanForScripts = true;

if(bNeedToScanForScripts)
{ 
	mpScriptNames = Map();
	String stConvention = "sdms";
	String stCustomScriptNames[] ={"hnt-rfid"};//version value="0.17" date="16oct2018" author="thorsten.huck@hsbcad.com"> new hardcoded list of supported custom MS scriptNames
// collect all scripts of this dwg which match the convention
	String stAllEntries[] = TslScript().getAllEntryNames();
	for (int i=stAllEntries.length()-1; i>=0 ; i--) 
	{ 
		String stEntry = stAllEntries[i];
		String stLower = stEntry;
		stLower.makeLower();
		if((stLower.find(stConvention,0)==0 || stCustomScriptNames.find(stLower)>-1) && !mpScriptNames.hasString(stAllEntries[i]))
			mpScriptNames.setString(stEntry, _kPathHsbCompany + "\\Tsl\\Catalog\\"+stAllEntries[i]+".xml");	
		else
			stAllEntries.removeAt(i); 	
	}

	
//__also check content, company and support folder
	String stTslFolderPaths[0], stSubFolderPaths[0];
	stTslFolderPaths.append( _kPathHsbCompany + "\\Tsl");
	stSubFolderPaths = getFoldersInFolder(_kPathHsbInstall + "\\Content");
	for (int i=0;i<stSubFolderPaths.length();i++) 
		stTslFolderPaths.append(_kPathHsbInstall + "\\Content\\"+stSubFolderPaths[i]); 		 
	stTslFolderPaths.append(_kPathHsbInstall + "\\Support");
	
// loop all relevant paths	
	for (int k=0;k<stTslFolderPaths.length();k++) 
	{ 
		String stTslFolderPath = stTslFolderPaths[k]; 
		if (k > 0)stTslFolderPath += "\\Tsl";
		String stStoredTsls[] = getFilesInFolder(stTslFolderPath, stConvention+"*.mcr");
	
		for (int i=0;i<stStoredTsls.length();i++) 
		{ 
			String stFileName = stStoredTsls[i]; 
			String stCheckName = stFileName.left(4).makeLower();
			String stNoExtension = stFileName.left(stFileName.length() - 4);
			if(stCheckName == stConvention && !mpScriptNames.hasString(stNoExtension))
			{ 
				mpScriptNames.setString(stNoExtension, stTslFolderPaths[0]+"\\Catalog\\"+stNoExtension+".xml");
			}
		}
	}	
	
	//__record new data
	if(moMSShopdrawScripts.bIsValid())
	{ 
		moMSShopdrawScripts.setMap(mpScriptNames);
	}
	else
	{ 
		moMSShopdrawScripts.dbCreate(mpScriptNames);
	}
}//__end scan for script names

String stRegisteredScriptNames[0];
String stNone = "**"+T("|Disabled|")+"**";
stRegisteredScriptNames.append(stNone);

for (int i=0;i<mpScriptNames.length();i++) 
{ 
	String stEntry = mpScriptNames.keyAt(i);	 
	stRegisteredScriptNames.append(stEntry);
}

// order entries
for (int i=1;i<stRegisteredScriptNames.length();i++) 
{ 
	for (int j=1;j<stRegisteredScriptNames.length()-1;j++) 
		if(stRegisteredScriptNames[j]>stRegisteredScriptNames[j+1])
			stRegisteredScriptNames.swap(j, j + 1);
}



//endregion

//region ################### Start Properties ####################################
//#######################################################################
String stCategories[0];
stCategories.append(T("|Modelspace TSL|")+ " 1");
stCategories.append(T("|Modelspace TSL|")+ " 2");
stCategories.append(T("|Modelspace TSL|")+ " 3");
stCategories.append(T("|Modelspace TSL|")+ " 4");
stCategories.append(T("|Modelspace TSL|")+ " 5");
stCategories.append(T("|Modelspace TSL|")+ " 6");

String stCatalogEntries1[0], stCatalogEntries2[0], stCatalogEntries3[0], stCatalogEntries4[0], stCatalogEntries5[0], stCatalogEntries6[0];

// some strings to describe names and description
String stPropertyScriptName = T("|TSL Name|");
String stPropertyDescription = T("|Name of Script to be created in Model Space|");
String sCatalogName = T("|Catalog Entry|");
String sCatalogDescription = T("|Defines the Catalog Entry of the selected TSL|");
String stBlank; // incremented blanks to display same content over multiple properties

// collection of properties to be dispalyed during setup
String stSetupLines[0];

// OPTION 1
String stPropertyScriptName1=stPropertyScriptName+stBlank;	
PropString psScriptName1(0, stRegisteredScriptNames, stPropertyScriptName1);	
psScriptName1.setDescription(stPropertyDescription+stBlank);
psScriptName1.setCategory(stCategories[0]);

if (psScriptName1 != stNone) stCatalogEntries1 = TslInst().getListOfCatalogNames(psScriptName1);
String sCatalog1Name=sCatalogName;		
PropString psCatalog1(1, stCatalogEntries1, sCatalog1Name);	
psCatalog1.setDescription(sCatalogDescription);
psCatalog1.setCategory(stCategories[0]);

if (psScriptName1 != stNone)
	stSetupLines.append(psScriptName1 + ": " + psCatalog1);
else if (psCatalog1!="")
	psCatalog1.set("");

// validate catalog entry
if (stCatalogEntries1.length()>0 && stCatalogEntries1.find(psCatalog1)<0)
{
	psCatalog1.set(stCatalogEntries1[0]);
	setExecutionLoops(2);
	return;
}

// OPTION 2
stBlank=" "+stBlank;
String stPropertyScriptName2=stPropertyScriptName1+stBlank;
PropString psScriptName2(2, stRegisteredScriptNames, stPropertyScriptName2);	
psScriptName2.setDescription(stPropertyDescription);
psScriptName2.setCategory(stCategories[1]);

if (psScriptName2 != stNone) stCatalogEntries2 = TslInst().getListOfCatalogNames(psScriptName2);
String sCatalog2Name=sCatalogName+stBlank;	
PropString psCatalog2(3, stCatalogEntries2, sCatalog2Name);	
psCatalog2.setDescription(sCatalogDescription);
psCatalog2.setCategory(stCategories[1]);

if (psScriptName2 != stNone)
	stSetupLines.append(psScriptName2 + ": " + psCatalog2);
else if (psCatalog2!="")
	psCatalog2.set("");
	
// validate catalog entry
if (stCatalogEntries2.length()>0 && stCatalogEntries2.find(psCatalog2)<0)
{
	psCatalog2.set(stCatalogEntries2[0]);
	setExecutionLoops(2);
	return;
}

// OPTION 3
stBlank = " " + stBlank;
String stPropertyScriptName3=stPropertyScriptName1+stBlank;	
PropString psScriptName3(4, stRegisteredScriptNames, stPropertyScriptName3);	
psScriptName3.setDescription(stPropertyDescription);
psScriptName3.setCategory(stCategories[2]);

if (psScriptName3 != stNone) stCatalogEntries3 = TslInst().getListOfCatalogNames(psScriptName3);

String sCatalog3Name=sCatalogName+stBlank;	
PropString psCatalog3(5, stCatalogEntries3, sCatalog3Name);	
psCatalog3.setDescription(sCatalogDescription);
psCatalog3.setCategory(stCategories[2]);

if (psScriptName3 != stNone)
	stSetupLines.append(psScriptName3 + ": " + psCatalog3);
else if (psCatalog3!="")
	psCatalog3.set("");
	
// validate catalog entry
if (stCatalogEntries3.length()>0 && stCatalogEntries3.find(psCatalog3)<0)
{
	psCatalog3.set(stCatalogEntries3[0]);
	setExecutionLoops(2);
	return;
}

stBlank = " " + stBlank;
String stPropertyScriptName4=stPropertyScriptName1+stBlank;	
PropString psScriptName4(6, stRegisteredScriptNames, stPropertyScriptName4);	
psScriptName4.setDescription(stPropertyDescription);
psScriptName4.setCategory(stCategories[3]);
if (psScriptName4 != stNone) stCatalogEntries4 = TslInst().getListOfCatalogNames(psScriptName4);

String sCatalog4Name=sCatalogName+stBlank;
PropString psCatalog4(7, stCatalogEntries4, sCatalog4Name);	
psCatalog4.setDescription(sCatalogDescription);
psCatalog4.setCategory(stCategories[3]);
if (psScriptName4 != stNone)
	stSetupLines.append(psScriptName4 + ": " + psCatalog4);
else if (psCatalog4!="")
	psCatalog4.set("");
	
// validate catalog entry
if (stCatalogEntries4.length()>0 && stCatalogEntries4.find(psCatalog4)<0)
{
	psCatalog4.set(stCatalogEntries4[0]);
	setExecutionLoops(2);
	return;
}

stBlank = " " + stBlank;
String stPropertyScriptName5=stPropertyScriptName1+stBlank;	
PropString psScriptName5(8, stRegisteredScriptNames, stPropertyScriptName5);	
psScriptName5.setDescription(stPropertyDescription);
psScriptName5.setCategory(stCategories[4]);

if (psScriptName5 != stNone) stCatalogEntries5 = TslInst().getListOfCatalogNames(psScriptName5);
String sCatalog5Name=sCatalogName+stBlank;
PropString psCatalog5(9, stCatalogEntries5, sCatalog5Name);	
psCatalog5.setDescription(sCatalogDescription);
psCatalog5.setCategory(stCategories[4]);

if (psScriptName5 != stNone)
	stSetupLines.append(psScriptName5 + ": " + psCatalog5);
else if (psCatalog5!="")
	psCatalog5.set("");
// validate catalog entry
if (stCatalogEntries5.length()>0 && stCatalogEntries5.find(psCatalog5)<0)
{
	psCatalog5.set(stCatalogEntries5[0]);
	setExecutionLoops(2);
	return;
}

stBlank = " " + stBlank;
String stPropertyScriptName6=stPropertyScriptName1+stBlank;
PropString psScriptName6(10, stRegisteredScriptNames, stPropertyScriptName6);	
psScriptName6.setDescription(stPropertyDescription);
psScriptName6.setCategory(stCategories[5]);

if (psScriptName6 != stNone) stCatalogEntries6 = TslInst().getListOfCatalogNames(psScriptName6);
String sCatalog6Name=sCatalogName+stBlank;	
PropString psCatalog6(11, stCatalogEntries6, sCatalog6Name);	
psCatalog6.setDescription(sCatalogDescription);
psCatalog6.setCategory(stCategories[5]);

if (psScriptName6 != stNone)stSetupLines.append(psScriptName6 + ": " + psCatalog6);
// validate catalog entry
if (stCatalogEntries6.length()>0 && stCatalogEntries6.find(psCatalog6)<0)
{
	psCatalog6.set(stCatalogEntries6[0]);
	setExecutionLoops(2);
	return;
}

Map mpScriptsToCreate[0];

if (psScriptName1 != stNone) 
{
	Map mpScript;
	mpScript.setString("stScriptName", psScriptName1);
	if (stCatalogEntries1.length() > 0) mpScript.setString("stCatalogEntry", psCatalog1);
	mpScriptsToCreate.append(mpScript);
}
if (psScriptName2 != stNone) 
{
	Map mpScript;
	mpScript.setString("stScriptName", psScriptName2);
	if (stCatalogEntries2.length() > 0) mpScript.setString("stCatalogEntry", psCatalog2);
	mpScriptsToCreate.append(mpScript);
}
if (psScriptName3 != stNone) 
{
	Map mpScript;
	mpScript.setString("stScriptName", psScriptName3);
	if (stCatalogEntries3.length() > 0) mpScript.setString("stCatalogEntry", psCatalog3);
	mpScriptsToCreate.append(mpScript);
}
if (psScriptName4 != stNone) 
{
	Map mpScript;
	mpScript.setString("stScriptName", psScriptName4);
	if (stCatalogEntries4.length() > 0) mpScript.setString("stCatalogEntry", psCatalog4);
	mpScriptsToCreate.append(mpScript);
}
if (psScriptName5 != stNone) 
{
	Map mpScript;
	mpScript.setString("stScriptName", psScriptName5);
	if (stCatalogEntries5.length() > 0) mpScript.setString("stCatalogEntry", psCatalog5);
	mpScriptsToCreate.append(mpScript);
}
if (psScriptName6 != stNone) 
{
	Map mpScript;
	mpScript.setString("stScriptName", psScriptName6);
	if (stCatalogEntries6.length() > 0) mpScript.setString("stCatalogEntry", psCatalog6);
	mpScriptsToCreate.append(mpScript);
}

//########################################################################
//endregion ################### End Properties ####################################



// bOnInsert
	if(_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }

		PrEntity pre(T("|Select a set of Shopdraw Views|"), ShopDrawView());
		while(true)
		{ 
			if(pre.go() == _kOk)
			{ 
				Entity entsSelected[] = pre.set();
				for(int i=0; i<entsSelected.length(); i++)
				{ 
					Entity ent = entsSelected[i];
					if(_Entity.find(ent) < 0)
					{ 
						_Entity.append(ent);
					}
				}
			}
			else
			{ 
				break;
			}
		}
	
		 _Pt0 = getPoint();		
		return;
	}	
// end on insert	__________________



 

if( _Entity.length() == 0 ){ eraseInstance(); return;}

//region ################### Start Augment and Store ViewData ####################################
//#######################################################################

// Add PlaneProfiles correctly transformed to MS and record in ViewData entries
String stViewDatasKey = _kOnGenerateShopDrawing + "\\ViewData[]";
Map mpViewDatas = _Map.getMap(stViewDatasKey);
Entity entCollector = _Map.getEntity(_kOnGenerateShopDrawing +"\\entCollector");

CoordSys csEntCollector = entCollector.coordSys();

if(entCollector.bIsValid() && mpViewDatas.length() > 0)
{ 
	Map mpAugmentedViewDatas;
	
	for (int i=0;i<mpViewDatas.length();i++) 
	{ 
		Map mpViewData = mpViewDatas.getMap(i); 
		Point3d ptVP = mpViewData.getPoint3d("ptCenPS");
		
		Vector3d vXPS = mpViewData.getVector3d("vecXPS");
		Vector3d vYPS = mpViewData.getVector3d("vecYPS");
		
		double dVPX = mpViewData.getDouble("WidthPS");
		double dVPY = mpViewData.getDouble("HeightPS");
		
		Point3d ptLL = ptVP - vXPS * dVPX / 2 - vYPS * dVPY / 2;
		Point3d ptTR = ptVP + vXPS * dVPX / 2 + vYPS * dVPY / 2;
		LineSeg lsVP(ptLL, ptTR);
		
		PLine plVP;
		plVP.createRectangle(lsVP, vXPS, vYPS);
		PlaneProfile ppVP(plVP);
		
		//__store the ouline of the ShopdrawView after  transforming to correct MS location
		ppVP.transformBy(csEntCollector);
		mpViewData.setPlaneProfile("ppShopdrawView", ppVP);
		
		//___also transform and re-store other PS geometry
		ptVP.transformBy(csEntCollector);
		mpViewData.setPoint3d("ptCenPS", ptVP);
		
		mpAugmentedViewDatas.appendMap("ViewData", mpViewData);
	}
		
	Map mpShopdrawData = _Map;
	mpShopdrawData.setMap(stViewDatasKey, mpAugmentedViewDatas);


	entCollector.setSubMapX("mpShopdrawData", mpShopdrawData);
}
 
//########################################################################
//endregion ################### End Augment and Store ViewData ####################################



if(_bOnGenerateShopDrawing)
{ 
	if(mpScriptsToCreate.length() > 0)
	{ 
		Map mpTslCreatedFlags = entCollector.subMapX("mpTslCreatedFlags");
		
		TslInst tslNew;
		Vector3d vecXTsl= _XE;
		Vector3d vecYTsl= _YE;
		GenBeam gbsTsl[] = {};
		Entity entsTsl[] = {};
		entsTsl.append(entCollector);
		Point3d ptsTsl[] = {};
		ptsTsl.append(csEntCollector.ptOrg());
		int nProps[]={};
		double dProps[]={};
		String sProps[]={};
		Map mapTsl;	

	
		ptsTsl.append(_Pt0);
	
	
		for (int i=0;i<mpScriptsToCreate.length();i++) 
		{ 
			Map mpScript = mpScriptsToCreate[i];
			String stName = mpScript.getString("stScriptName"); 

			if (mpTslCreatedFlags.hasInt(stName)) continue;
			
			//__clear any previous array entries
			dProps.setLength(0);
			sProps.setLength(0);
			nProps.setLength(0);
			
			tslNew.dbCreate(stName , vecXTsl ,vecYTsl,gbsTsl, entsTsl, ptsTsl, 
				nProps, dProps, sProps,_kModelSpace, mapTsl);
				
			if(mpScript.hasString("stCatalogEntry"))
			{ 
				Map mpCatalogEntries;
				String stCatalogPath = mpScriptNames.getString(stName);
				tslNew.setPropValuesFromCatalog(psCatalog1);
			}
			
			mpTslCreatedFlags.setInt(stName, 1);
			if(bDebug) reportMessage("\nstName = " + stName);
			
		}
		entCollector.setSubMapX("mpTslCreatedFlags", mpTslCreatedFlags);
		
	// purge protection area HSB-9621
	// HSB-9621 this tool controls a potential protection area for tagging: multiple (changing values) could be appended to the entCollector by other tsls
	// this instance is executed first and purges any entry.
		if (bDebug)reportMessage("\n" + scriptName() + " subXKeys: "+ entCollector.subMapXKeys());
		if (entCollector.subMapXKeys().findNoCase("ProtectArea",-1)>-1)
		{
			entCollector.removeSubMapX("ProtectArea");
			if (bDebug)reportMessage("\n" + scriptName() + " protection area removed");
		}		
	
		
	}
	//__Create any MS scripts if this hasn't been done
	
	
}
else//_when not in Shopdraw generation, draw text as display/reference
{
	 // use the style and size specified in the shopdraw style
	Display dp(3); // green
	dp.textHeight(U(40));
	double dYFlag = 3;
	dp.draw(scriptName(), _Pt0, _XU, _YU, 1, dYFlag);
	
	for (int i=0;i<stSetupLines.length();i++) 
	{ 
		dYFlag -=3;		
		dp.draw("  " + stSetupLines[i], _Pt0, _XU, _YU, 1, dYFlag);
	}
	
	
	
}

	
#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0$`8`!@``#_VP!#``@&!@<&!0@'!P<)"0@*#!0-#`L+
M#!D2$P\4'1H?'AT:'!P@)"XG("(L(QP<*#<I+#`Q-#0T'R<Y/3@R/"XS-#+_
MVP!#`0D)"0P+#!@-#1@R(1PA,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R
M,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C+_P``1"`$L`9`#`2(``A$!`Q$!_\0`
M'P```04!`0$!`0$```````````$"`P0%!@<("0H+_\0`M1```@$#`P($`P4%
M!`0```%]`0(#``01!1(A,4$&$U%A!R)Q%#*!D:$((T*QP152T?`D,V)R@@D*
M%A<8&1HE)B<H*2HT-38W.#DZ0T1%1D=(24I35%565UA96F-D969G:&EJ<W1U
M=G=X>7J#A(6&AXB)BI*3E)66EYB9FJ*CI*6FIZBIJK*SM+6VM[BYNL+#Q,7&
MQ\C)RM+3U-76U]C9VN'BX^3EYN?HZ>KQ\O/T]?;W^/GZ_\0`'P$``P$!`0$!
M`0$!`0````````$"`P0%!@<("0H+_\0`M1$``@$"!`0#!`<%!`0``0)W``$"
M`Q$$!2$Q!A)!40=A<1,B,H$(%$*1H;'!"2,S4O`58G+1"A8D-.$E\1<8&1HF
M)R@I*C4V-S@Y.D-$149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@H.$
MA8:'B(F*DI.4E9:7F)F:HJ.DI::GJ*FJLK.TM;:WN+FZPL/$Q<;'R,G*TM/4
MU=;7V-G:XN/DY>;GZ.GJ\O/T]?;W^/GZ_]H`#`,!``(1`Q$`/P#W^BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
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
76:W]&T<Z7YC-,)&D`!`7`&*U:*`/_]ET
`


#End
#BeginMapX
<?xml version="1.0" encoding="utf-16"?>
<Hsb_Map>
  <lst nm="TslIDESettings">
    <lst nm="HostSettings">
      <dbl nm="PreviewTextHeight" ut="L" vl="1" />
    </lst>
    <lst nm="{E1BE2767-6E4B-4299-BBF2-FB3E14445A54}">
      <lst nm="BreakPoints" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="millimeter" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End