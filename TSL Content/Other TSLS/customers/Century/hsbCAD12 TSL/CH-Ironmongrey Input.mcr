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
	//reportNotice("\n" + T("Please make sure that you have set the group current at floor level."));		
	
	Group grAll[] = Group().allExistingGroups();
	String sCurrent = _kCurrentGroup.name();
	Group grCurrent = (sCurrent);
	//this tsl instance must add to the current group
	grCurrent.addEntity(_ThisInst,TRUE,0,'I');
	
	//Create the Property dialog
	PropString sNotes (0,("Part"),T("Enter Part Description"));
	PropString sNote2 (1,(" "),T("Notes"));
	PropDouble sQty(2,(1),T("Quantity"));
	PropString sDimStyle (3,_DimStyles,T("Select the DimStyle"));
	PropInt nColor (4,171,T("Set the Text Color"));
	
		//enter desc values for the dialog
		sNotes.setDescription("Enter the Part Nnumber of the item");
		sNote2.setDescription("Fill out any Notes you want to export with this Part Number.");
	
			//deal with the instertion point
	if (_bOnInsert){
		_Pt0 = getPoint(T("Select the Insertion Point"));	
		showDialog();

		return;
	}
	//control the color if the designer places a stupid value
	if (nColor > 255 || nColor < -1) nColor.set(171);
	
	//setting the display colour
	Display disp(nColor);
	
	//disply the Strings
	disp.draw(sNotes,_Pt0,_XW,_YW,0,0,_kDeviceX);
	disp.draw(sNote2,_Pt0,_XW,_YW,0,-3,_kDeviceX);
	disp.draw(sQty,_Pt0,_XW,_YW,0,-6,_kDeviceX);
	//create the compare Keys for the number sequence
	String sCompareKey = scriptName()+" "+(String)sNotes +" "+ (String)sNote2 +" "+ (String)sQty;
	setCompareKey(sCompareKey);
	
	//Export this data to the database.
	dxaout("Part description",sNotes);
	dxaout("Part Notes",sNote2);
	dxaout("Script Name",scriptName());
	dxaout("Group Name",sCurrent);
	dxaout("Quantity",sQty);
	exportToDxi(true);
	
		


#End
#BeginThumbnail



#End
