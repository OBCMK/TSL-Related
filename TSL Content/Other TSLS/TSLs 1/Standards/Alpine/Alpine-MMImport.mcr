#Version 8
#BeginDescription
TSL used to import Truss and Bracing data from Alpine's Layout program via the Modelmap




























#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
String strMethods[] = {"Import from View directly", "Import From DXX file only"};
String strImportMethosd1[] = { "Skip", "Select All", "Select From Drawing"};
String strImportMethosd2[] = { "Skip", "Select All" };
String strYesNo[] = {"Yes", "No" };

PropString pRunMethod( 1, strMethods, "Run Method", 0 );
PropString pTrussGroupName( 2, "Trusses\Ground_Floor", "Truss Group Name", 0 );
PropString pBraceGroupName( 3, "Bracing\Ground_Floor", "Bracing Group Name", 0 );
PropString pWallGroupName( 4, "Walls\Ground_Floor", "Wall Group Name", 0 );
PropString pPlaneGroupName( 5, "Planes\Ground_Floor", "Plane Group Name", 0 );
PropString pTrussSelectMethod( 6, strImportMethosd1, "Trusses Select Method", 0 );
PropString pBraceSelectMethod( 7, strImportMethosd2, "Bracing Select Method", 0 );
PropString pWallSelectMethod( 8, strImportMethosd1, "Walls Select Method", 0 );
PropString pPlaneSelectMethod( 9, strImportMethosd1, "Planes Select Method", 0 );

setPropValuesFromCatalog(_kExecuteKey);

int nCreateTrussLocations = true; 
int nMetric = ( U(1,"mm") == 1.0 );

if(_bOnInsert) 
{
	if( insertCycleCount()>1 ){
		eraseInstance();
		return;
	}
	if (_kExecuteKey=="")
	{
		showDialogOnce();
	}
	_Pt0=Point3d(0,0,0);
	return;
}

String strAssemblyPath = _kPathHsbInstall + "\\AlpineMMLink\\ITWSoft.HsbCAD.HsbTSL.dll";
   String strType = "ITWSoft.HsbCAD.HsbTSL";
String strFunction = "RunModelMapViewExport";
Map mapIn;

String strTrussType = "NONE";
String strWallType = "NONE";
String strPlaneType = "NONE";
String strBraceType = "NONE";

if ( pTrussSelectMethod == (String)strImportMethosd1[1] )
{
	strTrussType = "TRUSSES";
}
else if ( pTrussSelectMethod == (String)strImportMethosd1[2] )
{
	strTrussType = "TRUSSSELECT";
}

if ( pBraceSelectMethod == (String)strImportMethosd2[1] )
{
	strBraceType = "BRACING";
}
if ( pWallSelectMethod == (String)strImportMethosd1[1] )
{
	strWallType = "WALLS";
}
else if ( pWallSelectMethod == (String)strImportMethosd1[2] )
{
	strWallType = "WALLSELECT";
}

if ( pPlaneSelectMethod == (String)strImportMethosd1[1] )
{
	strPlaneType = "PLANES";
}
else if ( pPlaneSelectMethod == (String)strImportMethosd1[2] )
{
	strPlaneType = "PLANESELECT";
}

int bDirect = 0;

if ( pRunMethod == strMethods[0] )
{
	bDirect = 1;
}

mapIn.setString( "TRUSSSELECTMODE", strTrussType  );
mapIn.setString( "WALLSELECTMODE", strWallType  );
mapIn.setString( "PLANESELECTMODE", strPlaneType  );
mapIn.setString( "BRACINGSELECTMODE", strBraceType  );
mapIn.setString( "TRUSSGROUPNAME", pTrussGroupName );
mapIn.setString( "BRACINGGROUPNAME", pBraceGroupName );
mapIn.setString( "PLANEGROUPNAME", pPlaneGroupName );
mapIn.setString( "WALLGROUPNAME", pWallGroupName );
mapIn.setInt( "USEGROUPNAME",  0 );
mapIn.setInt( "DIRECT", bDirect );

if ( pTrussSelectMethod != strImportMethosd1[0] ||  pBraceSelectMethod != strImportMethosd1[0]
	 || pPlaneSelectMethod != strImportMethosd1[0] || pWallSelectMethod != strImportMethosd1[0]   )
{
	Map mapRet = callDotNetFunction2( strAssemblyPath, strType, strFunction , mapIn);
	ModelMap mm;

	mm.setMap( mapRet  ); 	

	ModelMapInterpretSettings mmFlags;
	mmFlags.resolveEntitiesByHandle(TRUE); // default FALSE
	mmFlags.resolveElementsByNumber(TRUE); // default FALSE
	//mmFlags.setBeamTypeNameAndColorFromHsbId(TRUE); // default FALSE

	mm.dbInterpretMap(mmFlags);
}

eraseInstance();

return;


























#End
#BeginThumbnail




























#End
