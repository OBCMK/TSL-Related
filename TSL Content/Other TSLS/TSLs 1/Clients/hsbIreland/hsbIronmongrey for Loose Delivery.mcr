#Version 7
#BeginDescription
in this TSL, you will be allowed to select an insertion Point.
then fill out the Part and the notes and this will insertion it into the drawing and allow you to output this information to the database.











#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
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
	
	
	String sArPlateTag[] = {T("S.J."), 			T("D.J."),		             T("T.J.")             };
	String sArPlate[] = {T("Single Hanger"), T("Double Hanger"), T("Triple Hanger") };PropString sPlate (0, sArPlate, T("Select Item"));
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
	
	


	

	dxaout("HSBQUANTITY",nQty);

		











#End
#BeginThumbnail






#End
