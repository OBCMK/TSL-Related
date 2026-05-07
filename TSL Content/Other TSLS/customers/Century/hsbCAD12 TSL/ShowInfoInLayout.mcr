#Version 7
#BeginDescription

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");

	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	PropInt nColor (0,171,T("Color"));

// bOnInsert
	if(_bOnInsert){
		_Pt0 = getPoint(T("Select insertion point")); // select point
		Viewport vp = getViewport(T("Select a viewport")); // select viewport
  		_Viewport.append(vp);
		showDialog();
		return;
	}

// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(171);


// do something for the last appended viewport only
	if (_Viewport.length()==0)
		return; // _Viewport array has no elements, return, otherwise continue
	Viewport vp = _Viewport[_Viewport.length()-1]; // take last element of array
	_Viewport[0] = vp; // make sure the connection to the first one is lost


// Display
	Display dp(nColor);
	dp.dimStyle(sDimStyle);
	//dp.draw(scriptName(),_Pt0, _XW, _YW, 0,0,_kDeviceX);
	
	
// check if the viewport has hsb data
	if (!vp.element().bIsValid()) return;

	Element el = vp.element();	
	TslInst tslList[0];
	tslList = el.tslInstAttached();

	String sMyName[] = {"WriteInfoToElement", "TheOtherOne"};
	double dYOffset = 1.5;
	//get all names from linked tsl's
	for(int i = 0; i < tslList.length(); i++)
	{
		String sMyScriptName = tslList[i].scriptName();
		
		if (sMyName.find(sMyScriptName) > -1 )
		{
			Map mapTsl;
			mapTsl = tslList[i].map();		
			for(int x = 0; x < mapTsl.length(); x++)
			{
				dYOffset +=x*3;				
				if (mapTsl.hasString("Txt"+x))
				{
					String sTxtFromMapEntry = mapTsl.getString("Txt"+x);
					dp.draw(sTxtFromMapEntry ,_Pt0, _XW, _YW, 1,dYOffset ,_kDeviceX);	
				}
			}	// next x
			dYOffset +=3;		
		}// endif sMyName
	}// next i

	

#End
#BeginThumbnail

#End
