#Version 8
#BeginDescription


1.0 05/12/2022 First version Author: Robert Pol

Version 1.1 16-1-2023 Center text from the insertionpoint and change placement vectors for the readability. Ronald van Wijngaarden
#End
#Type O
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// Creates text at a point
/// </summary>

//#Versions
//1.1 16-1-2023 Center text from the insertionpoint and change placement vectors for the readability. Ronald van Wijngaarden
//1.0 05/12/2022 First version Author: Robert Pol


/// <remark Lang=en>
/// 
/// </remark>

/// </history>
double pointTolerance = U(.1, "mm");
String sNoYes[] = {T("|No|"),T("|Yes|")};

String category = T("|Display|");

String sTextName=T("|Text|");
PropString pText(0, "^", sTextName);	
pText.setDescription(T("|Defines the Text|"));
pText.setCategory(category);

PropInt color (0, -1, T("|Color|"));
color.setCategory(category);

PropDouble textHeight (0, U(100), T("|Text height|"));
textHeight.setCategory(category);

PropString dimStyle (1, _DimStyles, T("|Dimension Style|"));
dimStyle.setCategory(category);

String strJigAction1 = "strJigAction1";
if (_bOnJig && _kExecuteKey==strJigAction1) 
{
	Point3d ptBase = _Map.getPoint3d("_PtBase"); //set by second argument in PrPoint	
	Point3d ptJig = _Map.getPoint3d("_PtJig"); //running point
	
	Vector3d vecX = ptJig - ptBase;
	vecX.normalize();
	Vector3d vecZ = getViewDirection();
	Vector3d vecY  = vecX.crossProduct(vecZ);
	
	Display dpJTop(color);
	dpJTop.dimStyle(dimStyle);
	dpJTop.textHeight(textHeight);
	dpJTop.draw(pText, ptBase, vecX, -vecY, 0, -1, _kModel);
	dpJTop.addViewDirection(vecZ);
	dpJTop.addViewDirection(-vecZ);
	
	Display dpJSide(color);
	dpJSide.dimStyle(dimStyle);
	dpJSide.textHeight(textHeight);
	dpJSide.draw(pText, ptBase, vecZ, vecY, 0, -1, _kModel);
	dpJSide.addViewDirection(vecX);
	dpJSide.addViewDirection(-vecX);
	
	Display dpJFront(color);
	dpJFront.dimStyle(dimStyle);
	dpJFront.textHeight(textHeight);
	dpJFront.draw(pText, ptBase, vecX, -vecZ, 0, -1, _kModel);
	dpJFront.addViewDirection(vecY);
	dpJFront.addViewDirection(-vecY);
	
	return;
}

// bOnInsert
if (_bOnInsert)
{
	if (insertCycleCount() == 1)
	{
		// silent/dialog
		String sKey = _kExecuteKey;
		sKey.makeUpper();
		
		if (sKey.length() > 0)
		{
			String sEntries[] = TslInst().getListOfCatalogNames(scriptName());
			for (int i = 0; i < sEntries.length(); i++)
				sEntries[i] = sEntries[i].makeUpper();
			if (sEntries.find(sKey) >- 1)
				setPropValuesFromCatalog(sKey);
			else
				setPropValuesFromCatalog(T("|_LastInserted|"));
		}
		else
			showDialog();
		
		setCatalogFromPropValues(T("|_LastInserted|"));
		
		_Element.append(getElement());
	}
	else
	{
		eraseInstance();
		return;
	}
	
	setPropValuesFromCatalog(T("|_LastInserted|"));
	
	while (true)
	{
		PrPoint basePointSelector(T("|Select arrow position|"));
		if (basePointSelector.go() == _kOk)
		{
			Point3d basePoint = basePointSelector.value();
			Point3d rotationPoint;
			PrPoint rotationSelector(T("|Select rotation point|"), basePoint); //second argument will set _PtBase in map
			Map mapArgs;
			mapArgs.setPoint3d("ptBase", basePoint); //add all the info you need for Jigging
			
			int nGoJig = - 1;
			while (nGoJig != _kOk && nGoJig != _kNone)
			{
				nGoJig = rotationSelector.goJig(strJigAction1, mapArgs);
				
				if (nGoJig == _kOk)
				{
					rotationPoint = rotationSelector.value(); //retrieve the selected point
				}
				else if (nGoJig == _kCancel)
				{
					eraseInstance(); //do not insert this instance
					return;
				}
			}
			
			Vector3d vecX = rotationPoint - basePoint;
			vecX.normalize();
			Vector3d vecZ = getViewDirection();
			Vector3d vecY  = vecX.crossProduct(vecZ);
			Map mapNewAnchor;		
			// Create new anchor tsl
			TslInst newDisplay;
			Point3d lstPoints[] = { basePoint };
			GenBeam lstGenBeams[0];
			newDisplay.dbCreate(scriptName(), vecX, vecY, lstGenBeams, _Element, lstPoints, T("|_LastInserted|"), _kModelSpace, mapNewAnchor, "", "");
		}
		else
		{
			break;
		}
	}
	
	eraseInstance();
	return;
}
// end on insert	__________________

if(_Element.length() < 1)
{
	eraseInstance();
	return;
}

_ThisInst.assignToElementGroup(_Element[0], true, 0, 'i');

Display dpTop(color);
dpTop.dimStyle(dimStyle);
dpTop.textHeight(textHeight);
dpTop.showInDxa(true);
dpTop.draw(pText, _Pt0, _XE, -_YE, 0, -1, _kModel);
dpTop.addViewDirection(_ZE);
dpTop.addViewDirection(-_ZE);

Display dpSide(color);
dpSide.dimStyle(dimStyle);
dpSide.textHeight(textHeight);
dpSide.draw(pText, _Pt0, -_ZE, _YE, 0, -1, _kModel);
dpSide.addViewDirection(_XE);
dpSide.addViewDirection(-_XE);

Display dpFront(color);
dpFront.dimStyle(dimStyle);
dpFront.textHeight(textHeight);
dpFront.draw(pText, _Pt0, _XE, -_ZE, 0, -1, _kModel);
dpFront.addViewDirection(_YE);
dpFront.addViewDirection(-_YE);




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
    <lst nm="Version">
      <str nm="Comment" vl="Center text from the insertionpoint and change placement vectors for the readability." />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="1" />
      <str nm="Date" vl="1/16/2023 4:38:10 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="First version" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="0" />
      <str nm="Date" vl="12/5/2022 12:57:34 PM" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="inches" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End