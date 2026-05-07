#Version 8
#BeginDescription

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// Place dimensions for sheeting oversail
/// </summary>

/// <version  value="1.01" date="26.11.2020"></version>

/// <history>
/// #Versions:
// 1.2 27.02.2023 HSB-18020: change layer assignment for tone 0 Author: Marsel Nakuci
/// RP - 1.00 - 24.11.2020 	-	Pilot version
/// RP - 1.01 - 26.11.2020 	-	Add grips
/// </history>

U(1,"mm");	
double pointTolerance =U(.1);
double vectorTolerance = U(.01);
int nDoubleIndex, nStringIndex, nIntIndex;
String sDoubleClick= "TslDoubleClick";
int bDebug=_bOnDebug;
bDebug = (projectSpecial().makeUpper().find("DEBUGTSL",0)>-1?true:(projectSpecial().makeUpper().find(scriptName().makeUpper(),0)>-1?true:bDebug));	
String sDefault =T("|_Default|");
String sLastInserted =T("|_LastInserted|");	
String category = T("|General|");
String sNoYes[] = { T("|No|"), T("|Yes|")};
String executeKey = "ManualInsert";

category = T("|Style|");
PropString dimensionStyle(0, _DimStyles, T("|Dimension style|"));
dimensionStyle.setCategory(category);

PropInt dimensionColor(0, 1, T("|Dimension color|"));
dimensionColor.setCategory(category);

PropDouble textHeight(0, U(100), T("Text height"));
textHeight.setCategory(category);

PropDouble offset(1, U(100), T("Offset"));
offset.setCategory(category);

category = T("|Filter|");

String filterDefinitionTslName = "HSB_G-FilterGenBeams";
String filterDefinitions[] = TslInst().getListOfCatalogNames(filterDefinitionTslName);
filterDefinitions.insertAt(0,"");

PropString filterDefinition(1, filterDefinitions, T("|Filter definition beams|"));
filterDefinition.setDescription(T("|Filter definition for beams.|") + TN("|Use| ") + filterDefinitionTslName + T(" |to define the filters|."));
filterDefinition.setCategory(category);

PropString sAddDiagonalBottomLeftTopRight(2, sNoYes, T("|Add BottomLeft/ TopRight|"), 1);
sAddDiagonalBottomLeftTopRight.setCategory(category);

PropString sAddDiagonalTopLeftBottomRight(3, sNoYes, T("|Add TopLeft/ BottomRight|"), 1);
sAddDiagonalTopLeftBottomRight.setCategory(category);


int zones[]={0,1,2,3,4,5,-1,-2,-3,-4,-5};
PropInt zone (1, zones, T("Zone to calculate diagonal"));
zone.setCategory(category);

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
	PrEntity ssE(T("|Select element(s), press <Enter> to select viewport|"), Element());
  	if (ssE.go())
  	{
		_Element.append(ssE.elementSet());
  	}
  	
	if (_Element.length() < 1)
	{
		_Viewport.append(getViewport(T("|Select a viewport|")));
	
		return;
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
Element el = _Element.length() > 0 ?_Element[0] : _Viewport.length() > 0 ? _Viewport[0].element() : Element();
if ( ! el.bIsValid() && _Viewport.length() > 0)
{
	return;
}
else if (! el.bIsValid())
{
	eraseInstance();
	return;
}

int addBottomLeftTopRight = sAddDiagonalBottomLeftTopRight == T("|Yes|");
int addTopLeftBottomRight = sAddDiagonalTopLeftBottomRight == T("|Yes|");

CoordSys csEl = el.coordSys();
Point3d elOrg = csEl.ptOrg();
Vector3d elZ = csEl.vecZ();
Vector3d elY = csEl.vecY();
Vector3d elX = csEl.vecX();
assignToElementGroup(el,false,9,'D');//assign to element tool sublayer
// HSB-18020
if(zone==0)
{
// Assign to DA
	assignToElementGroup(el, false, 2, 'D');
}
// Create coordsys for the selected vieuwport
CoordSys ms2ps;
CoordSys ps2ms;
double viewportScale = 1;
Vector3d Xvector = elX;
Vector3d Yvector = elY;
Vector3d Zvector = elZ;


if (_Viewport.length() > 0)
{
	ms2ps = _Viewport[0].coordSys();
	ps2ms = ms2ps;
	ps2ms.invert();
	viewportScale = ps2ms.scale();
	Xvector = _XW;
	Yvector = _YW;
	Zvector = _ZW;
}

// Trigger recalculategrips
String sTriggerRecalculateGrips = T("|Recalculate Grips|");
addRecalcTrigger(_kContext, sTriggerRecalculateGrips );

if (_bOnDbCreated || _kExecuteKey == sTriggerRecalculateGrips)
{
	Entity entitiesToFilter[0];
	
	GenBeam allGenBeams[] = el.genBeam(zone);
	for (int index = 0; index < allGenBeams.length(); index++)
	{
		entitiesToFilter.append(allGenBeams[index]);
	}
	
	Map filterGenBeamsMap;
	filterGenBeamsMap.setEntityArray(entitiesToFilter, false, "GenBeams", "GenBeams", "GenBeam");
	int successfullyFiltered = TslInst().callMapIO(filterDefinitionTslName, filterDefinition, filterGenBeamsMap);
	if ( ! successfullyFiltered) {
		reportWarning(T("|Beams could not be filtered!|") + TN("|Make sure that the tsl| ") + filterDefinitionTslName + T(" |is loaded in the drawing|."));
		eraseInstance();
		return;
	}
	
	Entity filteredEntities[] = filterGenBeamsMap.getEntityArray("GenBeams", "GenBeams", "GenBeam");
	
	Point3d cornerPoints[0];
	for (int b = 0; b < filteredEntities.length(); b++)
	{
		GenBeam genBeam = (GenBeam)filteredEntities[b];
		if ( ! genBeam.bIsValid()) continue;
		//	if (abs(genBeam.vecZ().dotProduct(elZ)) < 1 - vectorTolerance) continue;
		
		cornerPoints.append(genBeam.realBody().extractContactFaceInPlane(Plane(el.zone(zone).coordSys().ptOrg(), elZ), el.zone(zone).dH() + pointTolerance).getGripVertexPoints());
	}
	
	/////////////////Diagonal
	Point3d bottomLeft, topLeft, topRight, bottomRight;
	double distance1, distance2;
	
	for (int index = 0; index < cornerPoints.length(); index++)
	{
		Point3d cornerPoint = cornerPoints[index];
		
		for (int index2 = 0; index2 < cornerPoints.length(); index2++)
		{
			Point3d otherCornerPoint = cornerPoints[index2];
			
			Vector3d cornerVector(otherCornerPoint - cornerPoint);
			if (cornerVector.length() > distance1 && elX.dotProduct(cornerVector) * elY.dotProduct(cornerVector) > 0)
			{
				distance1 = cornerVector.length();
				bottomLeft = cornerPoint;
				topRight = otherCornerPoint;
			}
			else if (cornerVector.length() > distance2 && elX.dotProduct(cornerVector) * elY.dotProduct(cornerVector) < 0)
			{
				distance2 = cornerVector.length();
				topLeft = cornerPoint;
				bottomRight = otherCornerPoint;
			}
			
		}
		
	}
	_PtG.setLength(4);
	_PtG[0] = bottomLeft;
	_PtG[1] = topRight;
	_PtG[2] = topLeft;
	_PtG[3] = bottomRight;
}


if (addBottomLeftTopRight)
{
	Point3d bottomLeft = _PtG[0];
	Point3d topRight = _PtG[1];
	Point3d dimPoints[] = {bottomLeft, topRight };
	
	Vector3d direction(topRight - bottomLeft);
	direction.normalize();
	if (direction.dotProduct(elX) < 0)
	{
		direction *= -1;
	}
	// dimline
	Display dimensionDiplay(dimensionColor);
	dimensionDiplay.dimStyle(dimensionStyle);
	dimensionDiplay.textHeight(textHeight);
	dimensionDiplay.showInDxa(true);
	DimLine diagonal(bottomLeft + direction.crossProduct(-elZ) * offset, direction, direction.crossProduct(-elZ));
	Dim dimDiagonal (diagonal, dimPoints, "<>",  "<>", _kDimDelta, _kDimNone);
	dimDiagonal.transformBy(ms2ps);
	
	dimensionDiplay.draw(dimDiagonal);	
}

if (addTopLeftBottomRight)
{
	Point3d topLeft = _PtG[2];
	Point3d bottomRight = _PtG[3];
	Point3d dimPoints[] = {topLeft, bottomRight };
	
	Vector3d direction(bottomRight - topLeft);
	direction.normalize();
	if (direction.dotProduct(elX) < 0)
	{
		direction *= -1;
	}
	// dimline
	Display dimensionDiplay(dimensionColor);
	dimensionDiplay.dimStyle(dimensionStyle);
	dimensionDiplay.textHeight(textHeight);
	dimensionDiplay.showInDxa(true);
	DimLine diagonal(topLeft + direction.crossProduct(-elZ) * offset, direction, direction.crossProduct(-elZ));
	Dim dimDiagonal (diagonal, dimPoints, "<>",  "<>", _kDimDelta, _kDimNone);
	dimDiagonal.transformBy(ms2ps);
	
	dimensionDiplay.draw(dimDiagonal);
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
  <lst nm="VersionHistory[]">
    <lst nm="VERSION">
      <str nm="COMMENT" vl="HSB-18020: change layer assignment for tone 0" />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="2" />
      <str nm="DATE" vl="2/27/2023 2:15:31 PM" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="inches" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End