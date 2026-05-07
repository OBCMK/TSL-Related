#Version 8
#BeginDescription













#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
U(1,"mm");	
		
	Group grAll[] = Group().allExistingGroups();
	String sCurrent = _kCurrentGroup.name();
	if( _Map.hasString("CurrentGroup") ){
		sCurrent = _Map.getString("CurrentGroup");
	}
	else{
		_Map.setString("CurrentGroup", sCurrent);
	}
	Group grCurrent = (sCurrent);
	
	//this tsl instance must add to the current group
	grCurrent.addEntity(_ThisInst,TRUE,0,'E');
	
	//Create the Property dialog
	
	
	String sArPlateTag[] = {	T("LI/65/220/38 BCI"), T("LI92/220/38 BCI"),	T("LI/52/240/28 BCI"),	T("LI/61/240/28 BCI"),	T("LI/61/240/38 BCI"),	T("LI/92/240/38 BCI"),	T("LI/52/300/28 BCI"), T("LI/61/300/28 BCI"),T("LI/61/300/38 BCI"),T("LI/92/300/38 BCI") 	};
	String sArPlate[] = 	{	T("LI/65/220/38 BCI"), T("LI92/220/38 BCI"),	T("LI/52/240/28 BCI"),	T("LI/61/240/28 BCI"),	T("LI/61/240/38 BCI"),	T("LI/92/240/38 BCI"),	T("LI/52/300/28 BCI"), T("LI/61/300/28 BCI"),T("LI/61/300/38 BCI"),T("LI/92/300/38 BCI") 	};
	
	PropString sPlate (0, sArPlate, T("Select Item"));
	int nPlate = sArPlate.find(sPlate);
		
	PropString sDimStyle (3,_DimStyles,T("Select the DimStyle"));
	PropInt nColor (4,171,T("Set the Text Color"));
	
	//deal with the instertion point
	if (_bOnInsert){
		showDialogOnce();
		_Pt0 = getPoint(T("Select the Insertion Point"));	
		//_Element.append(getElement(T("Select an element to add Ironmongrey to : ")));

		return;
	}
	//if( _Element.length()==0 ){reportNotice("\n\nNO ELEMENT\n");eraseInstance();return;}
	//Element el = _Element[0];
	
	int nQty = 1;

	
	//control the color if the designer places a stupid value
	if (nColor > 255 || nColor < -1) nColor.set(171);
	
	//setting the display colour
	Display disp(nColor);
	disp.dimStyle(sDimStyle);
	//display the Strings
	disp.draw(sArPlateTag[nPlate],_Pt0,_XW,_YW,0,0,_kDeviceX);
	//disp.draw("(this is only on for test)" + " " +sArPlateTagArt[nPlate],_Pt0,_XW,_YW,0,-3,_kDeviceX);
	//create the compare Keys for the number sequence
	String sCompareKey = (String)sArPlateTag[nPlate];
	setCompareKey(sCompareKey);
	
	//assignToElementGroup(el,TRUE,0,'E');
	
	

	exportToDxi(TRUE);
	dxaout("U_Model",sPlate);
	dxaout("U_QUANTITY",nQty);

Map mp;
mp.setString("Name", sPlate);
mp.setInt("Qty", nQty);

_Map.setMap("TSLBOM", mp);













#End
#BeginThumbnail

#End
