#Version 8
#BeginDescription
Last modified by: Alberto Jena (aj@hsb-cad.com)
02.03.2011  -  version 1.1
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
Unit (1,"mm");

String sModes[]={T("Select None"), T("Select In Drawing"), T("Select All")};

PropString sWallExport(0, sModes, T("Export Walls"));

PropString sJoistExport(1, sModes, T("Export Joists"));

PropString sElementExport(2, sModes, T("Export Cassettes"));

PropString sRimBeamExport(3, sModes, T("Export Rim Beam"));

if(_bOnInsert){
	if( insertCycleCount()>1 ){
		eraseInstance();
		return;
	}
	if (_kExecuteKey=="")
		showDialogOnce();
}

// Load the values from the catalog
if (_kExecuteKey!="") setPropValuesFromCatalog(_kExecuteKey);

int nWall=sModes.find(sWallExport, 0);
int nJoist=sModes.find(sJoistExport, 0);
int nElement=sModes.find(sElementExport, 0);
int nRimBeam=sModes.find(sRimBeamExport, 0);

if (_bOnInsert)
{
	
	Group gr; // default constructor, or empty groupname means complete drawing 
	int bAlsoInSubGroups = TRUE;
	
	//Walls
	if (nWall==1)
	{
		PrEntity ssE(T("|Select walls to be exported|"), ElementWall());
		if (ssE.go())
		{
			Element elArr[]=ssE.elementSet();
			for (int i=0; i<elArr.length(); i++)
			{
				ElementWall el=(ElementWall) elArr[i];
				if (el.bIsValid())
				{
					_Entity.append(el);
				}
			}
		}
	}else if (nWall==2)
	{
		Entity arEnt[] = gr.collectEntities( bAlsoInSubGroups, ElementWall(), _kModelSpace);
		//reportNotice(arEnt.length()+"/n");
		for (int i=0; i<arEnt.length(); i++)
		{
			ElementWall el=(ElementWall) arEnt[i];
			if (el.bIsValid())
			{
				_Entity.append(el);
			}
		}
	}

	//Joist
	if (nJoist==1)
	{
		PrEntity ssE(T("|Select joists to be exported|"), Beam());
		if (ssE.go())
		{
			Beam ssBeams[] = ssE.beamSet();
			for (int i=0; i<ssBeams.length(); i++)
			{
				Beam bm=ssBeams[i];
				if (bm.bIsValid())
				{
					int nType=bm.type();
					if (nType == _kDakCenterJoist)//_kDakBackEdge _kDakFrontEdge _kDakLeftEdge _kDakRightEdge 
					{ 
						_Entity.append(bm);
					}
				}
			}
		}
	}else if (nJoist==2)
	{
		Entity arEnt[] = gr.collectEntities( bAlsoInSubGroups, Beam(), _kModelSpace);
		for (int i=0; i<arEnt.length(); i++)
		{
			Beam bm=(Beam) arEnt[i];
			if (bm.bIsValid())
			{
				int nType=bm.type();
				if (nType == _kDakCenterJoist) //_kDakBackEdge _kDakFrontEdge _kDakLeftEdge _kDakRightEdge 
				{
					_Entity.append(bm);
				}
			}
		}
	}

	//Element
	if (nElement==1)
	{
		PrEntity ssE(T("|Select floor/roof elements to be exported|"), ElementRoof());
		if (ssE.go())
		{
			Element elArr[]=ssE.elementSet();
			for (int i=0; i<elArr.length(); i++)
			{
				ElementRoof el=(ElementRoof) elArr[i];
				if (el.bIsValid())
				{
					_Entity.append(el);
				}
			}
		}
	}else if (nElement==2)
	{
		Entity arEnt[] = gr.collectEntities( bAlsoInSubGroups, ElementRoof(), _kModelSpace);
		for (int i=0; i<arEnt.length(); i++)
		{
			ElementRoof el=(ElementRoof) arEnt[i];
			if (el.bIsValid())
			{
				_Entity.append(el);
			}
		}
	}

	//nRimBeam
	if (nRimBeam==1)
	{
		PrEntity ssE(T("|Select joists to be exported|"), Beam());
		if (ssE.go())
		{
			Beam ssBeams[] = ssE.beamSet();
			for (int i=0; i<ssBeams.length(); i++)
			{
				Beam bm=ssBeams[i];
				if (bm.bIsValid())
				{
					int nType=bm.type();
					if (nType == _kDakBackEdge || nType == _kDakFrontEdge || nType == _kDakLeftEdge || nType == _kDakRightEdge) 
					{ 
						_Entity.append(bm);
					}
				}
			}
		}
	}else if (nRimBeam==2)
	{
		Entity arEnt[] = gr.collectEntities( bAlsoInSubGroups, Beam(), _kModelSpace);
		for (int i=0; i<arEnt.length(); i++)
		{
			Beam bm=(Beam) arEnt[i];
			if (bm.bIsValid())
			{
				int nType=bm.type();
				String sBmCode=bm.beamCode().token(0);
				sBmCode.makeUpper();
				if (nType == _kDakBackEdge || nType == _kDakFrontEdge || nType == _kDakLeftEdge || nType == _kDakRightEdge || sBmCode=="RIMBOARD")
				{
					_Entity.append(bm);
				}
			}
		}
	}

	reportMessage (T("\n|Number of entities selected:| ") + _Entity.length());
	return;
}


// set some export flags
ModelMapComposeSettings mmOutFlags;
mmOutFlags.addSolidInfo(TRUE); // default FALSE
mmOutFlags.addAnalysedToolInfo(TRUE); // default FALSE
mmOutFlags.addElemToolInfo(TRUE); // default FALSE
mmOutFlags.addConstructionToolInfo(TRUE); // default FALSE
mmOutFlags.addHardwareInfo(TRUE); // default FALSE
mmOutFlags.addRoofplanesAboveWallsAndRoofSectionsForRoofs(TRUE); // default FALSE
mmOutFlags.addCollectionDefinitions(TRUE); // default FALSE

// compose ModelMap
ModelMap mmOut;
mmOut.setEntities(_Entity);
mmOut.dbComposeMap(mmOutFlags);

String strAssemblyPath = _kPathHsbInstall + "\\Custom\\iPro\\hsbiProIO.dll";
String strType = "hsbSoft.Cad.iPro.HsbiProIOTslHelper";
String strFunction = "SaveToiPro";
Map mapIn;
mapIn.setMap("Model",mmOut.map());
Map mapOut = callDotNetFunction2(strAssemblyPath, strType, strFunction, mapIn);

// be sure to request some input if you do not call eraseInstance
eraseInstance();
return;


#End
#BeginThumbnail




#End
