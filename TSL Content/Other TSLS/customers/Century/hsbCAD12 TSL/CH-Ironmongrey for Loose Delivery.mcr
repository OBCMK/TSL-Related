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
	
	
	String sArPlateTagArt[] = {T("500001"), 	  T("500002"),				 T("500003"),					 T("500004"),		          T("500005"),                                             T("500007"),                       T("500010"),                   T("500019"),                  T("500020"),                      T("500008"),                         T("500009"),                                 T("500011"),                            T("500014"),                                 T("500015"),                    T("500016"),                   T("500017"),                     T("500021"),                     T("500022"),                      T("500031"),                      T("500032"),                          T("500033"),                            T("500034"),                         T("500035"),                                                            T("500036"),                                     T("500037"),                                       T("500038"),                    T("500039"),                            T("500052")};	
	String sArPlateTag[] = {T("TC38"), 		  T("MH38"),				 T("GTS38"),					  T("JH38"),		          T("TW300"),                                               T("JH100"),                       T("JH75"),                       T("JH44"),                       T("JH88"),                         T("AS"),                                 T("GTS75"),                                  T("FS600"),                              T("TW600"),                                 T("MH44"),                       T("TC44"),                       T("TS88"),                         T("TS44"),                        T("TS100"),                        T("JH150"),                        T("ITT211.88"),                     T("ITT11.88"),                          T("ITT3511.88"),                   T("ITT411.88"),                                                        T("MIT3511.88-2"),                            T("WPI1411.88-2"),                            T("HWU3.65/11.88"),      T("HU412"),                              T("FS300")};
	String sArPlate[] = {T("38mm Truss Clip"), T("38mm Mini Hangers"), T("38mm Girder Truss Shoe"),T("38mm Jiffy Hanger"),T("300mm 2.5 Galv.Strap Twist Centre"), T("100mm Jiffy Hanger"), T("75mm Jiffy Hanger"), T("44mm Jiffy Hanger"), T("88mm Jiffy Hanger"),   T("1100mm Anchor Strap"), T("75mm Girder Truss Shoes"), T("600mm Flat Anchor Strap"), T("600mm Twist Anchor Strap"), T("44mm Mini Hanger"), T("44mm Truss Clip"), T("88mm Truss Shoes"), T("44mm Truss Shoes"), T("100mm Truss Shoes"), T("150mm Jiffy Hanger"), T("38X300mm FJI Hanger"), T("45x300mm FJI Hangers"), T("58X300mm FJI Hanger"), T("89x300mm & Double 45x300mm FJI Hanger"), T("Double 58x300mm FJI Hanger"), T("Double 89x300mm FJI Hanger"), T("90x300mm Hanger"), T("90x300mm Kerto Hanger"), T("300mm Flat Anchor Strap")};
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
	String sCompareKey = (String)sArPlateTag[nPlate]+" "+(String)sArPlateTagArt[nPlate];
	setCompareKey(sCompareKey);
	
	//assignToElementGroup(el,TRUE,0,'E');
	
	dxaout("HSBARTICLENUMBER", sArPlateTagArt[nPlate]);
	dxaout("HSBGROUP","");
	dxaout("HSBARTICLEHSB", "");
	dxaout("HSBCATEGORY", "STOCK");
	dxaout("HSBDESCRIPTION01",sArPlate[nPlate]);
	dxaout("HSBDESCRIPTION02",sArPlateTag[nPlate]);
	dxaout("HSBHEIGHT","");
	dxaout("HSBWIDTH","");
	dxaout("HSBTHICKNESS","");
	dxaout("HSBLENGTH","");
	dxaout("HSBLABEL","");
	dxaout("HSBFUNCTION","");
	dxaout("HSBUNITS","");
	dxaout("HSBQUANTITY",nQty);

		
exportToDxi(true);











#End
#BeginThumbnail







#End
