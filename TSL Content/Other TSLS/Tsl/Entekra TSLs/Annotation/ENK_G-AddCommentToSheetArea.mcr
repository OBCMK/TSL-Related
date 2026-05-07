#Version 8
#BeginDescription
This tsl will create a comment on the sheet area and stop that sheathing from being nailed

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
/// <history>
// #Versions
//1.3 19/10/2021 Change the no beam code: MK
//1.1 19/10/2021 Add no nail beamcode Author: Robert Pol
//1.0 19/10/2021 Pliot version Author: Robert Pol
/// </history>

U(1,"mm");	
double pointTolerance =U(.1, 0.002);
double vectorTolerance = U(.01, 0.0002);
int nDoubleIndex, nStringIndex, nIntIndex;
String sDoubleClick= "TslDoubleClick";
int bDebug=_bOnDebug;
bDebug = (projectSpecial().makeUpper().find("DEBUGTSL",0)>-1?true:(projectSpecial().makeUpper().find(scriptName().makeUpper(),0)>-1?true:bDebug));	
String sDefault =T("|_Default|");
String sLastInserted =T("|_LastInserted|");	
String category = T("|General|");
String sNoYes[] = { T("|No|"), T("|Yes|")};
String executeKey = "ManualInsert";
String sDisabled = T("<|Disabled|>");

String commentDisplayScriptName = "hsb_CommentDisplay";

String modelMapKey = "ModelMap";
String commentsMapKey = "Hsb_Comment";
String commentsKey = "Comment[]";
String commentKey = "Comment";
String commentIdKey = "Id";
String commentLinesKey = "Comment[]";
String commentLineKey = "Comment";
String tagsKey = "Tags";
String tagKey = "Tag";
String geometryKey = "Geometry";
String geometryTypeKey = "GeometryType";
String locationKey = "Location";
String startPointKey = "StartPoint";
String endPointKey = "EndPoint";
String areaKey = "Location";
String textOriginKey = "TextOrigin";
String textOrientationKey = "TextOrientation";
String textUpDirectionKey = "TextUpDirection";
String horizontalTextAlignmentKey = "HorizontalTextAlignment";
String verticalTextAlignmentKey = "VerticalTextAlignment";
String visualisationKey = "Visualisation";
String loadFromCatalogKey = "LoadFromCatalogue";
String showEditCommentsAfterAddModeKey = "ShowEditCommentsAfterAddMode";

// Set properties if inserted with an execute key
String catalogNames[] = TslInst().getListOfCatalogNames(scriptName());
if( _bOnDbCreated && catalogNames.find(_kExecuteKey) != -1 ) 
{
	setPropValuesFromCatalog(_kExecuteKey);	
}

String strAssemblyPath = _kPathHsbInstall + "\\Utilities\\CadUtilities\\hsbCommentManagement\\hsbCommentManagement.dll";
String strType = "hsbSoft.Cad.UI.CommentManager";
String updateAddCommentFunction = "UpdateAddComment";
String addCommentFunction = "AddComment";

String getCommandCatalogEntries = "GetCommentCatalogueEntries";
Map mapIn;
Map mapOut;
mapOut = callDotNetFunction2(strAssemblyPath, strType, getCommandCatalogEntries, mapIn);

String commentCatalogs[0];
for (int index=0;index<mapOut.length();index++) 
{ 
	String entry = mapOut.getString(index); 
	 commentCatalogs.append(entry);
}

PropString commentCatalog(0, commentCatalogs, T("|Comment catalog|"));
commentCatalog.setCategory(category);

//region mapIO: support property dialog input via map on element creation
int bHasPropertyMap = _Map.hasMap("PROPSTRING[]") && _Map.hasMap("PROPDOUBLE[]");
if (_bOnMapIO)
{ 
	if (bHasPropertyMap)
		setPropValuesFromMap(_Map);	
	showDialog();
	_Map = mapWithPropValues();
	return;
}
if (_bOnElementDeleted)
{
	eraseInstance();
	return;
}
else if (_bOnElementConstructed && bHasPropertyMap)
{ 
	setPropValuesFromMap(_Map);
	_Map = Map();
}	
	
//End mapIO: support property dialog input via map on element creation//endregion 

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
	PrEntity ssE(T("|Select sheet(s)|"), Sheet());
  	if (ssE.go())
  	{
		_Sheet.append(ssE.sheetSet());
  	}
	
	return;
}	
// end on insert	__________________

// validate and declare element variables
if (_Sheet.length()<1)
{
	eraseInstance();
	return;	
}

if (commentCatalogs.find(commentCatalog) < 0)
{
	reportMessage(TN("|Catalog not found|"));
	eraseInstance();
	return;
}

for (int index=0;index<_Sheet.length();index++) 
{ 
	Sheet sheet = _Sheet[index];
	Element element = sheet.element();
	if (! element.bIsValid())
	{
		reportMessage(TN("|No valid element found for sheet|"));
		continue;
	}
	
	ModelMapComposeSettings modelmapFlags;
	
	// compose ModelMap
	ModelMap modelMap;
	
	Entity entities[0];
	entities.append(element);
		
	modelMap.setEntities(entities);
	modelMap.dbComposeMap(modelmapFlags);
	
	Map inputMap;
	inputMap.setMap(modelMapKey, modelMap.map());
	
	// Comment ID
	inputMap.setString(commentIdKey, createNewGuid());
	// Comment Geometry
	Map geometryMap;
	geometryMap.setInt(geometryTypeKey, 2);
	PLine sheetEnvelope = sheet.plEnvelope();
	geometryMap.setPLine(areaKey, sheetEnvelope);
	inputMap.setMap(geometryKey, geometryMap);
	// Comment Tags
//	mapIn.setString("Tags", "SHFront, Nailing");
	inputMap.setString(loadFromCatalogKey, commentCatalog);
	inputMap.setInt(showEditCommentsAfterAddModeKey, false);

	// Direction and alignment
	inputMap.setPoint3d(textOriginKey, sheet.ptCen());
	inputMap.setVector3d(textOrientationKey, sheet.vecX());
	inputMap.setVector3d(textUpDirectionKey, sheet.vecX().crossProduct(sheet.vecZ()));
	
//	inputMap.writeToDxxFile("C:\\Temp\\ToCommentManagerFromManagementTsl.dxx");
	Map outPutMap;
	outPutMap = callDotNetFunction2(strAssemblyPath, strType, addCommentFunction, inputMap);
	
	if (outPutMap.hasMap(modelMapKey))
	{
		// set some import flags
		ModelMapInterpretSettings modelmapImportFlags;
		modelmapImportFlags.resolveEntitiesByHandle(true); //default FALSE
		
		// interpret ModelMap
		modelMap.setMap(outPutMap.getMap(modelMapKey));
		//mm.writeToDxxFile("C:\\temp\\test.dxx");
		modelMap.dbInterpretMap(modelmapImportFlags);
	}

	String strScriptName = "hsb_CommentDisplay";
	Vector3d vecUcsX(1, 0, 0);
	Vector3d vecUcsY(0, 1, 0);
	Beam lstBeams[0];
	Entity lstEntities[1];
	
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
	Map mapTsl;
	
	lstEntities[0] = element;
	
	Map comments = outPutMap.getMap(commentsKey);
	for (int c = 0; c < comments.length(); c++)
	{
		Map comment = comments.getMap(c);
		mapTsl.setString(commentIdKey, comment.getString(commentIdKey));
		
		TslInst tslNew;
		tslNew.dbCreate(strScriptName, vecUcsX, vecUcsY, lstBeams, lstEntities, lstPoints, lstPropInt, lstPropDouble, lstPropString, _kModelSpace, mapTsl);
	}
	
	sheet.setBeamCode(";;;;;;;;NO;;;;;");
}

eraseInstance();
return;




#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0$`8`!@``#_X1#L17AI9@``34T`*@````@`!`$[``(`
M```+```(2H=I``0````!```(5IR=``$````6```0SNH<``<```@,````/@``
M```<Z@````@`````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M`````````````````````````````````````````````````%)O8F5R="!0
M;VP````%D`,``@```!0``!"DD`0``@```!0``!"XDI$``@````,R-@``DI(`
M`@````,R-@``ZAP`!P``"`P```B8`````!SJ````"```````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````````````````````````````````````````````
M````````````````````,C`R,3HP-SHR,R`Q,#HU.#HR,P`R,#(Q.C`W.C(S
M(#$P.C4X.C(S````4@!O`&(`90!R`'0`(`!0`&\`;````/_A"QUH='1P.B\O
M;G,N861O8F4N8V]M+WAA<"\Q+C`O`#P_>'!A8VME="!B96=I;CTG[[N_)R!I
M9#TG5S5-,$UP0V5H:4AZ<F53>DY48WIK8SED)S\^#0H\>#IX;7!M971A('AM
M;&YS.G@](F%D;V)E.FYS.FUE=&$O(CX\<F1F.E)$1B!X;6QN<SIR9&8](FAT
M='`Z+R]W=W<N=S,N;W)G+S$Y.3DO,#(O,C(M<F1F+7-Y;G1A>"UN<R,B/CQR
M9&8Z1&5S8W)I<'1I;VX@<F1F.F%B;W5T/2)U=6ED.F9A9C5B9&0U+6)A,V0M
M,3%D82UA9#,Q+60S,V0W-3$X,F8Q8B(@>&UL;G,Z9&,](FAT='`Z+R]P=7)L
M+F]R9R]D8R]E;&5M96YT<R\Q+C$O(B\^/')D9CI$97-C<FEP=&EO;B!R9&8Z
M86)O=70](G5U:60Z9F%F-6)D9#4M8F$S9"TQ,61A+6%D,S$M9#,S9#<U,3@R
M9C%B(B!X;6QN<SIX;7`](FAT='`Z+R]N<RYA9&]B92YC;VTO>&%P+S$N,"\B
M/CQX;7`Z0W)E871E1&%T93XR,#(Q+3`W+3(S5#$P.C4X.C(S+C(U-CPO>&UP
M.D-R96%T941A=&4^/"]R9&8Z1&5S8W)I<'1I;VX^/')D9CI$97-C<FEP=&EO
M;B!R9&8Z86)O=70](G5U:60Z9F%F-6)D9#4M8F$S9"TQ,61A+6%D,S$M9#,S
M9#<U,3@R9C%B(B!X;6QN<SID8STB:'1T<#HO+W!U<FPN;W)G+V1C+V5L96UE
M;G1S+S$N,2\B/CQD8SIC<F5A=&]R/CQR9&8Z4V5Q('AM;&YS.G)D9CTB:'1T
M<#HO+W=W=RYW,RYO<F<O,3DY.2\P,B\R,BUR9&8M<WEN=&%X+6YS(R(^/')D
M9CIL:3Y2;V)E<G0@4&]L/"]R9&8Z;&D^/"]R9&8Z4V5Q/@T*"0D)/"]D8SIC
M<F5A=&]R/CPO<F1F.D1E<V-R:7!T:6]N/CPO<F1F.E)$1CX\+W@Z>&UP;65T
M83X-"B`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`*("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@(`H@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@"B`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`*("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@(`H@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@"B`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`*("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M(`H@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@"B`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`*("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@(`H@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M"B`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`*("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@(`H@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@"B`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`*
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@(`H@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@"B`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`*("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@(`H@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@/#]X<&%C:V5T(&5N9#TG=R<_
M/O_;`$,`!P4%!@4$!P8%!@@'!P@*$0L*"0D*%0\0#!$8%1H9&!48%QL>)R$;
M'24=%Q@B+B(E*"DK+"L:("\S+RHR)RHK*O_;`$,!!P@("@D*%`L+%"H<&!PJ
M*BHJ*BHJ*BHJ*BHJ*BHJ*BHJ*BHJ*BHJ*BHJ*BHJ*BHJ*BHJ*BHJ*BHJ*BHJ
M*BHJ*O_``!$(`@$"=@,!(@`"$0$#$0'_Q``?```!!0$!`0$!`0``````````
M`0(#!`4&!P@)"@O_Q`"U$``"`0,#`@0#!04$!````7T!`@,`!!$%$B$Q0083
M46$'(G$4,H&1H0@C0K'!%5+1\"0S8G*""0H6%Q@9&B4F)R@I*C0U-C<X.3I#
M1$5&1TA)2E-455976%E:8V1E9F=H:6IS='5V=WAY>H.$A8:'B(F*DI.4E9:7
MF)F:HJ.DI::GJ*FJLK.TM;:WN+FZPL/$Q<;'R,G*TM/4U=;7V-G:X>+CY.7F
MY^CIZO'R\_3U]O?X^?K_Q``?`0`#`0$!`0$!`0$!`````````0(#!`4&!P@)
M"@O_Q`"U$0`"`0($!`,$!P4$!``!`G<``0(#$00%(3$&$D%1!V%Q$R(R@0@4
M0I&AL<$)(S-2\!5B<M$*%B0TX27Q%Q@9&B8G*"DJ-38W.#DZ0T1%1D=(24I3
M5%565UA96F-D969G:&EJ<W1U=G=X>7J"@X2%AH>(B8J2DY25EI>8F9JBHZ2E
MIJ>HJ:JRL[2UMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KBX^3EYN?HZ>KR\_3U
M]O?X^?K_V@`,`P$``A$#$0`_`/I&BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBF23Q0_
MZV14_P!YL4[-[`/HJD^L:?']^[C'XU5E\4Z1"P$EVH+'`]ZTC1J2VB_N(<XK
M=FO166GB/2WZ72_C4Z:SITA`2[C)^M#HU%O%_<'/%]2[134D209C=6'L<TZL
MBPHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**0L%&6(`]35:75+&`XEN
MHU/^]5*,I;(3:6Y:HK-;Q!IB];M#]*@_X2O1_-$?VM=Y[5HJ%5[1?W$^TAW-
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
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
9HH`****`"BBB@`HHHH`****`"BBB@#__V0``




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
  <lst nm="VersionHistory[]">
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Add no nail beamcode" />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="1" />
      <str nm="DATE" vl="10/19/2021 4:14:47 PM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Pliot version" />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="0" />
      <str nm="DATE" vl="10/19/2021 2:02:23 PM" />
    </lst>
  </lst>
  <unit ut="L" uv="inches" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End