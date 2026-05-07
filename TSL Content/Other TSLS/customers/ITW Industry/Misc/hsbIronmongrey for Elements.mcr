#Version 7
#BeginDescription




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
		

	
	
	String sArPlateTag[] = {T("S.J."), 			T("D.J."),		             T("T.J.")             };
	String sArPlate[] = {T("Single Hanger"), T("Double Hanger"), T("Triple Hanger") };
	PropString sPlate (0, sArPlate, T("Select Item"));
	int nPlate = sArPlate.find(sPlate);
		
	PropString sDimStyle (3,_DimStyles,T("Select the DimStyle"));
	PropInt nColor (4,171,T("Set the Text Color"));
	
	//deal with the instertion point
	if (_bOnInsert){
		showDialogOnce();
		_Pt0 = getPoint(T("Select the Insertion Point"));	
		_Element.append(getElement(T("Select an element to add Ironmongrey to : ")));

		return;
	}
	if( _Element.length()==0 ){reportNotice("\n\nNO ELEMENT\n");eraseInstance();return;}
	Element el = _Element[0];
	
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
	
	assignToElementGroup(el,TRUE,0,'E');
	
	
if (el.bIsValid()){
	//export dxa
	Map itemMap= Map();
	itemMap.setString("DESCRIPTION", sArPlateTag[nPlate]);
	itemMap.setString("LENGTH", "");
	itemMap.setString("WIDTH", "");
	itemMap.setString("THICKNESS","");
	itemMap.setString("DIAMETER","");
	itemMap.setString("QUANTITY",nQty); 
	itemMap.setString("MATERIAL","STEEL");
		itemMap.setString("LABEL","MANUFACTURED ELEMENT");
	ElemItem item(1, T("IRONMONGREY"), _Pt0, el.vecZ(), itemMap);
	item.setShow(_kNo);
	el.addTool(item);


	assignToElementGroup(el, TRUE, 0, 'E');
}










#End
#BeginThumbnail













#End
