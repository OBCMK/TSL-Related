#Version 8
#BeginDescription
Use this tool to create the openings recess. 
1.7 29/11/2021 Make sure vectors are consistant in mirrored openings Author: Robert Pol

This tool works with the revels being a multiple of 1.5.

Option 0 - Does not apply any bevel
Option 1 - Places a 2x as the bottom reveal and creates a 3/4" bevel
Option 2 - Places a 1x as the bottom reveal and creates a 3/4" bevel
Option 3 - Places a 2x as the bottom reveal and adds a 3/4" wedge



1.8 10/01/2022 Add functionality to combine openings that are next to each other Author: Robert Pol

1.9 11/01/2022 Skip creation of sheets when there is no gap around the opening Author: Robert Pol
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 9
#KeyWords 
#BeginContents
// constants //region
/// <summary Lang=en>
/// Description
/// </summary>

/// <insert>
/// Specify insert
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>

/// <version 
// #Versions
//1.9 11/01/2022 Skip creation of sheets when there is no gap around the opening Author: Robert Pol
//1.8 10/01/2022 Add functionality to combine openings that are next to each other Author: Robert Pol
//1.7 29/11/2021 Make sure vectors are consistant in mirrored openings Author: Robert Pol
//1.6 5/11/2021 Change to set the name and material and label Author Mick Kelly
//1.5 02/11/2021 Stretch sheet below opening for option 1 Author: Robert Pol
//1.4 02/11/2021 Set module and fix some small issues on transformation Author: Robert Pol
//1.3 01/11/2021 Add different bottom detail options Author: Robert Pol
//1.2 19/10/2021 Tsl was not working on bOnElementConstructed Author: Robert Pol
//1.1 18/10/2021 First version Author: Robert Pol

/// </version
//endregion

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
String sDisabled = T("<|Disabled|>");

int iOptions[] = {0, 1, 2, 3};

PropDouble beamWidth(nDoubleIndex++, U(38, 1.5), T("|Beam width|"));	
beamWidth.setCategory("Timber Dimensions");

PropDouble beamHeight(nDoubleIndex++, U(100, 3.5), T("|Beam height|"));	
beamHeight.setCategory("Timber Dimensions");

PropDouble sheetThickness(nDoubleIndex++, U(12, 0.375), T("|Sheet  thickness|"));	
sheetThickness.setCategory("Sheathing Dimensions");

PropDouble sheetTolerance(nDoubleIndex++, U(1, 0.125), T("|Sheet  tolerance|"));	
sheetTolerance.setCategory("Sheathing Dimensions");

PropInt option(nIntIndex++, iOptions, T("|Bottom detail option|"));

// Set properties if inserted with an execute key
String catalogNames[] = TslInst().getListOfCatalogNames(scriptName());
if( _bOnDbCreated && catalogNames.find(_kExecuteKey) != -1 ) 
{
	setPropValuesFromCatalog(_kExecuteKey);	
}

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

if (beamWidth <= 0 || beamHeight <= 0 || sheetThickness <= 0)
{
	reportMessage(TN("|Invalid dimension input.|"));
	eraseInstance();
	return;	
}

if (_kExecuteKey == executeKey || _bOnElementConstructed || _bOnRecalc || _bOnDebug)
{
	
	Element element = _Element[0];
	CoordSys cs = element.coordSys();
	Vector3d vecX = cs.vecX();
	Vector3d vecY = cs.vecY();
	Vector3d vecZ = cs.vecZ();
	Point3d ptOrg = cs.ptOrg();
	assignToElementGroup(element, false, 0, 'E');//assign to element tool sublayer
	
	Opening openings[] = element.opening();
	Beam beams[] = element.beam();
	Opening usedOpenings[0]; 
	for (int index = 0; index < openings.length(); index++)
	{
		Opening opening = openings[index];
		OpeningSF openingSF = (OpeningSF)opening;
		if ( ! openingSF.bIsValid()) continue;
		if (usedOpenings.find(opening) != -1) continue;
		double sideGap = openingSF.dGapSide();
		double topGap = openingSF.dGapTop();
		double bottomGap = openingSF.dGapBottom();
		PLine openingOutline = opening.plShape();
		PlaneProfile openingProfile(openingOutline);
		openingProfile.shrink(-U(10));
		for (int o = 0; o < openings.length(); o++)
		{
			Opening otherOpening = openings[o];
			PlaneProfile otherOpeningProfile(otherOpening.plShape());
			PlaneProfile auxProfile = openingProfile;
			
			otherOpeningProfile.shrink(-U(10));
			if ( ! auxProfile.intersectWith(otherOpeningProfile) || otherOpening == opening) continue;
			openingProfile.unionWith(otherOpeningProfile);
			usedOpenings.append(otherOpening);
		}
		openingProfile.shrink(U(10));
		openingProfile.vis(3);
		PLine allRings[] = openingProfile.allRings();
		if (allRings.length() < 1) continue;
		Point3d openingVertexPoints[] = allRings[0].vertexPoints(false);
		Point3d openingCenter;
		openingCenter.setToAverage(allRings[0].vertexPoints(true));
		
		for (int index2 = 0; index2 < openingVertexPoints.length() - 1; index2++)
		{
			Point3d openingVertexPoint = openingVertexPoints[index2];
			Point3d nextOpeningVertexPoint = openingVertexPoints[index2 + 1];
			Point3d edgeCenter = (openingVertexPoint + nextOpeningVertexPoint) / 2;
			
			Vector3d edgeVector(nextOpeningVertexPoint - openingVertexPoint);
			double edgeLength = edgeVector.length();
			edgeVector.normalize();
			Vector3d edgeNormal = edgeVector.crossProduct(vecZ);
			if (edgeNormal.dotProduct(openingCenter - edgeCenter) > 0)
			{
				edgeNormal *= -1;
				edgeVector = edgeNormal.crossProduct(vecZ);
			}
			edgeNormal.vis(edgeCenter);
			edgeVector.vis(edgeCenter);
			
			double gap = abs(edgeVector.dotProduct(vecX)) > 1 - vectorTolerance && vecY.dotProduct(openingVertexPoint - openingCenter) > 0 ? topGap :
			abs(edgeVector.dotProduct(vecX)) > 1 - vectorTolerance && vecY.dotProduct(openingVertexPoint - openingCenter) < 0 ? bottomGap :
			sideGap;
			
			double amountOfBeamsDouble = gap / beamWidth;
			int amountOfBeams = ceil(amountOfBeamsDouble);
			if (amountOfBeams < 1) continue;
			Sheet newSheet;
			double sheetLength = abs(edgeVector.dotProduct(vecX)) > 1 - vectorTolerance ? edgeLength + 2 * sideGap : edgeLength;
			newSheet.dbCreate(edgeCenter, edgeVector, edgeNormal, vecZ, sheetLength - 2 * sheetTolerance, gap, sheetThickness, 0, 1, 1);
			newSheet.transformBy(vecZ * vecZ.dotProduct((ptOrg - vecZ * (element.dBeamWidth() - beamHeight) - edgeCenter)));
			
			newSheet.assignToElementGroup(element, true, 1, 'Z');
			newSheet.setName("OSB");
			newSheet.setMaterial("OSB");
			newSheet.setColor(1);
			
			for (int index3 = 0; index3 < amountOfBeams; index3++)
			{
				Beam newBeam;		
				if (abs(edgeVector.dotProduct(vecX)) > 1 - vectorTolerance && vecY.dotProduct(openingVertexPoint - openingCenter) < 0 && index3 == amountOfBeams -1) 
				{
					if (option == 0)
					{
						newBeam.dbCreate(edgeCenter, edgeVector, edgeNormal, vecZ, edgeLength, beamWidth, beamHeight, 0, 1, 1);	
						newBeam.transformBy(vecZ * vecZ.dotProduct((ptOrg - vecZ * element.dBeamWidth()) - edgeCenter));	
						newBeam.setName("Packers");
						newBeam.setMaterial("DF No. 2");
						newBeam.setType(_kSFPacker);
						newBeam.setColor(1);
						newBeam.setSubLabel("Production");
											}
					else if (option == 1 || option == 2)
					{
						double widthFactor = option == 1 ? 1 : 0.5;
						Point3d cutPoint = edgeCenter + vecZ * vecZ.dotProduct((ptOrg - vecZ * (element.dBeamWidth() - beamHeight)) - edgeCenter);
						Point3d beamPoint =  edgeCenter + vecZ * vecZ.dotProduct((ptOrg - vecZ * element.dBeamWidth()) - edgeCenter);
						newBeam.dbCreate(beamPoint, edgeVector, edgeNormal, vecZ, edgeLength, beamWidth * widthFactor, element.dBeamWidth(), 0, 1, 1);
						cutPoint.vis();
						edgeCenter.vis();
						Point3d otherCutPoint = edgeCenter + vecZ * vecZ.dotProduct(ptOrg - edgeCenter) + edgeNormal *beamWidth * 0.5;
						otherCutPoint.vis();
						Vector3d cutVector(cutPoint - otherCutPoint);
						cutVector.normalize();
						
						Vector3d cutNormal = edgeVector.crossProduct(cutVector);
						if (cutNormal.dotProduct(vecY) < 0)
						{
							cutNormal *= -1;
						}
						Cut angledCut(cutPoint, cutNormal);
						newBeam.addToolStatic(angledCut, _kStretchNot);
						newSheet.transformBy(- edgeNormal * beamWidth * widthFactor);
						
						newBeam.setName("Packers");
						newBeam.setMaterial("DF No. 2");
						newBeam.setType(_kSFPacker);
						newBeam.setColor(1);
						newBeam.setSubLabel("Production");
						newBeam.setLabel("Machined");

						
						newSheet.setName("OSB");
						newSheet.setMaterial("OSB");
						newSheet.setColor(1);
	
						Point3d bottomLeft = newSheet.ptCen() - edgeNormal * (0.5 * gap - beamWidth * widthFactor) - edgeVector * sheetLength * 0.6; bottomLeft.vis();
						Point3d topRight = newSheet.ptCen() - edgeNormal * gap + edgeVector * sheetLength * 0.6; topRight.vis();
						PLine cutPLine(vecZ);
						cutPLine.createRectangle(LineSeg(bottomLeft, topRight), edgeVector, edgeNormal);
						cutPLine.close();
						cutPLine.vis();
						newSheet.joinRing(cutPLine, _kSubtract);
						if (option == 1)
						{
							Sheet exsistingSheets[] = element.sheet(1);
							for (int index4=0;index4<exsistingSheets.length();index4++) 
							{ 
								Sheet exsistingSheet = exsistingSheets[index4]; 
								Point3d exsistingSheetCenter = exsistingSheet.ptCen();
								if (vecY.dotProduct(exsistingSheetCenter -  newSheet.ptCen()) < 0 && vecX.dotProduct(bottomLeft - exsistingSheetCenter) * vecX.dotProduct(topRight - exsistingSheetCenter) < 0)
								{
									PlaneProfile exsistingSheetProfile = exsistingSheet.profShape();
									Point3d midPoints[] = exsistingSheetProfile.getGripEdgeMidPoints();
									Point3d sortedMidPoints[] = Line(exsistingSheetProfile.ptMid(), -vecY).orderPoints(midPoints);
									if (midPoints.length() > 0)
									{
										exsistingSheetProfile.moveGripEdgeMidPointAt(midPoints.find(sortedMidPoints[0]), vecY * 0.5 * beamWidth);
										PLine profilePLines[] = exsistingSheetProfile.allRings();
										if (profilePLines.length() > 0)
										{
											exsistingSheet.setPlEnvelope(profilePLines[0]);
										}
									}
								} 
							}
						}
					}
					else if (option == 3)
					{
						newBeam.dbCreate(edgeCenter, edgeVector, edgeVector.crossProduct(vecZ), vecZ, edgeLength, beamWidth, beamHeight, 0, 1, 1);	
						newBeam.transformBy(vecZ * vecZ.dotProduct((ptOrg - vecZ * element.dBeamWidth()) - edgeCenter));
						Beam angledBeam;
						angledBeam.dbCreate(edgeCenter, edgeVector, edgeNormal, vecZ, edgeLength, beamWidth * 0.5, element.dBeamWidth() - beamHeight, 0, 1, -1);	
						angledBeam.transformBy(vecZ * vecZ.dotProduct(ptOrg  - edgeCenter));
						angledBeam.assignToElementGroup(element, true, 0, 'Z');
						angledBeam.setColor(6);
						angledBeam.setModule(opening.handle());
						
						Point3d cutPoint = edgeCenter + vecZ * vecZ.dotProduct((ptOrg - vecZ * (element.dBeamWidth() - beamHeight)) - edgeCenter);
						cutPoint.vis();
						edgeCenter.vis();
						Point3d otherCutPoint = edgeCenter + vecZ * vecZ.dotProduct(ptOrg - edgeCenter) + edgeNormal *beamWidth * 0.5;
						otherCutPoint.vis();
						Vector3d cutVector(cutPoint - otherCutPoint);
						cutVector.normalize();
						Vector3d cutNormal = edgeVector.crossProduct(cutVector);
						if (cutNormal.dotProduct(vecY) < 0)
						{
							cutNormal *= -1;
						}
						Cut angledCut(cutPoint, cutNormal);
						angledBeam.addToolStatic(angledCut, _kStretchNot);
						newSheet.transformBy(- edgeNormal * 0.5 * beamWidth);
	
						Point3d bottomLeft = newSheet.ptCen() - edgeNormal * (0.5 * gap - beamWidth * 0.5) - edgeVector * sheetLength * 0.6; bottomLeft.vis();
						Point3d topRight = newSheet.ptCen() - edgeNormal * gap + edgeVector * sheetLength * 0.6; topRight.vis();
						PLine cutPLine(vecZ);
						cutPLine.createRectangle(LineSeg(bottomLeft, topRight), edgeVector, edgeNormal);
						cutPLine.close();
						cutPLine.vis();
						newSheet.joinRing(cutPLine, _kSubtract);
						
						angledBeam.transformBy(edgeNormal * (beamWidth * index3 + 0.5 * beamWidth));
						
						angledBeam.setName("Packers");
						angledBeam.setMaterial("DF No. 2");
						angledBeam.setType(_kSFPacker);
						angledBeam.setColor(1);
						angledBeam.setSubLabel("Production");
						angledBeam.setLabel("Machined");
						
						newSheet.setName("OSB");
						newSheet.setMaterial("OSB");
						newSheet.setColor(1);
						
						Beam beamsToStretchToPositive[] = Beam().filterBeamsHalfLineIntersectSort(beams, angledBeam.ptCen(), edgeVector);
						if (beamsToStretchToPositive.length() > 0)
						{
							angledBeam.stretchStaticTo(beamsToStretchToPositive[0], _kStretchOnToolChange);
						}
						Beam beamsToStretchToNegative[] = Beam().filterBeamsHalfLineIntersectSort(beams, angledBeam.ptCen(), - edgeVector);
						if (beamsToStretchToNegative.length() > 0)
						{
							angledBeam.stretchStaticTo(beamsToStretchToNegative[0], _kStretchOnToolChange);
						}
						
					}
					
				}
				else
				{
					newBeam.dbCreate(edgeCenter, edgeVector, edgeNormal, vecZ, edgeLength, beamWidth, beamHeight, 0, 1, 1);	
					newBeam.transformBy(vecZ * vecZ.dotProduct((ptOrg - vecZ * element.dBeamWidth()) - edgeCenter));
				}
				
				newBeam.transformBy(edgeNormal * beamWidth * index3);

				newBeam.assignToElementGroup(element, true, 0, 'Z');
				newBeam.setName("Packers");
				newBeam.setMaterial("DF No. 2");
				newBeam.setType(_kSFPacker);
				newBeam.setColor(1);
				newBeam.setSubLabel("Production");
				
				
				newBeam.setModule(opening.handle());
				if (abs(edgeVector.dotProduct(vecX)) < 1 - vectorTolerance) continue
					
				Beam beamsToStretchToPositive[] = Beam().filterBeamsHalfLineIntersectSort(beams, newBeam.ptCen(), edgeVector);
				if (beamsToStretchToPositive.length() > 0)
				{
					newBeam.stretchStaticTo(beamsToStretchToPositive[0], _kStretchOnToolChange);
				}
				Beam beamsToStretchToNegative[] = Beam().filterBeamsHalfLineIntersectSort(beams, newBeam.ptCen(), - edgeVector);
				if (beamsToStretchToNegative.length() > 0)
				{
					newBeam.stretchStaticTo(beamsToStretchToNegative[0], _kStretchOnToolChange);
				}
				
			}
			
		}
		
	}
	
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
      <lst nm="BreakPoints">
        <int nm="BreakPoint" vl="189" />
      </lst>
    </lst>
  </lst>
  <lst nm="VersionHistory[]">
    <lst nm="Version">
      <str nm="Comment" vl="Skip creation of sheets when there is no gap around the opening" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="9" />
      <str nm="Date" vl="1/11/2022 10:05:43 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="Add functionality to combine openings that are next to each other" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="8" />
      <str nm="Date" vl="1/10/2022 4:14:46 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="Make sure vectors are consistant in mirrored openings" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="7" />
      <str nm="Date" vl="11/29/2021 11:12:25 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="Stretch sheet below opening for option 1" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="5" />
      <str nm="Date" vl="11/2/2021 7:05:35 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="Set module and fix some small issues on transformation" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="4" />
      <str nm="Date" vl="11/2/2021 10:10:05 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="Add different bottom detail options" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="3" />
      <str nm="Date" vl="11/1/2021 4:26:55 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="Tsl was not working on bOnElementConstructed" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="2" />
      <str nm="Date" vl="10/19/2021 10:47:16 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="First version" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="1" />
      <str nm="Date" vl="10/18/2021 4:08:16 PM" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="inches" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End