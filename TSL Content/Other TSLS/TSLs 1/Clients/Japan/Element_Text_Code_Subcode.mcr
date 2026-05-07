#Version 8
#BeginDescription
KR: 21-7-07: added translation
MK:9-2-05: Changed how the opening Description appears.
kr: 20-9-04: Changed the reading orientation.
mk:13-8-04: This is the first sample showing text on the elevation using elemtext.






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
PropString dimstyle (0,_DimStyles,T("|Dimension Style|"));
if (_bOnInsert) {           
//on insert is a predefined variable. 
showDialog();
Point3d pt = getPoint(T("|User input question? Select Point :|"));
_Pt0 = pt;
Viewport vp = getViewport();//this prompts us to select the vport
_Viewport.append(vp);//in this line we have added the previous selection to the array of viewports.
return;//this will stop excution of the script at this point
}
_Pt0.vis(); //allows us to visualthe point.
setMarbleDiameter(U(1,"inch"));//set the diameter of the tsl indictor
if (_Viewport.length() == 0) eraseInstance();//.length is finding the amount of viewports we have select and if the viewport no longer exists, eraseinstance will remove the tsl. however if we set it as return, then the tsl would remain but not be updated.
Viewport vp = _Viewport[0];//this returns the first pointof the array of _Viewport.
Element el = vp.element();//we arenow querying the element is in side the vp. el is just the varibale name we give it and set it to check the viewport vp.
if (!el.bIsValid()) return;// ! is representing a not statement. so in this case we aresaying that if el is not a valid element (maybe there is no element in the vport, then we just return and the tsl ignores it.
ElemText et[0];//this sets the length of the array for the elements
et = el.elemTexts();     
Display autotext (-1);//uses the colour of the tsl entity 
autotext.dimStyle(dimstyle);
CoordSys ms2ps = vp.coordSys();
for (int i = 0; i <et.length(); i++){
    Point3d textorig = et[i].ptOrg();
    textorig.transformBy(ms2ps);
    Vector3d vecHead = et[i].vecDir();
    vecHead.transformBy(ms2ps);
	 Vector3d vecRead = vecHead.crossProduct(_ZW);
    String eltext = et[i].text();
	
	 // find blanks
	 int nBlankFound = eltext.find("  ",0);
	 while (nBlankFound>-1)
	 {
		String sLeft, sRight;
		sLeft = eltext.left(nBlankFound);
		sRight = eltext.right(eltext.length()-nBlankFound-2);
		eltext = sLeft+sRight;
		nBlankFound = eltext.find("  ",0);	
	 }

    String textCode = et[i].code();
    String textSubCode = et[i].subCode();
    String Text = eltext ;//+"  code : "+textCode+" subcode : "+textSubCode;

   if(textCode=="WINDOW" && textSubCode == "HEADER"){
    	autotext.draw(Text, textorig, _XW , _YW, 1.2,5, _kDevice); }

   if(textCode=="WINDOW" && textSubCode == "TOP"){
		// cut of the "HO :" part of the Text
		Text.delete(0,4);
    	autotext.draw( T("?????") +Text,  textorig, _XW , _YW, 1.2, -3, _kDevice); }

   if(textCode=="WINDOW" && textSubCode == "DESCRIPTION"){
    	autotext.draw(Text, textorig, _XW , _YW, 1.2, 0, _kDevice); }
  
   if(textCode=="WINDOW" && textSubCode == "BOTTOM"){
 		// cut of the "HO :" part of the Text
		Text.delete(0,4);
   		autotext.draw(T("????")+Text, textorig, _XW , _YW, 1.2, 1, _kDevice); }

  
   if(textCode=="K-BRACING"){
    	autotext.draw("Vent Ht =" +Text, textorig, _XW , _YW, 0, -6, _kDevice); }
}










#End
#BeginThumbnail








#End
