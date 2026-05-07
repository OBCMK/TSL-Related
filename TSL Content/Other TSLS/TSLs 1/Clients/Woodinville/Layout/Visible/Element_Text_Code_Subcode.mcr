#Version 7
#BeginDescription
kr: 20-9-04: Changed the reading orientation.
mk:13-8-04: This is the first sample showing text on the elevation using elemtext.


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
int nLunit = 4; // architectural (only used for beam length, others depend on hsb_settings)
int nPrec = 2;
Unit(1,"inch"); // script uses inch
if (_bOnInsert) {           
//on insert is a predefined variable. 
  
showDialog();

Point3d pt = getPoint("User input question? Select Point :");
_Pt0 = pt;

Viewport vp = getViewport();//this prompts us to select the vport
_Viewport.append(vp);//in this line we have added the previous selection to the array of viewports.




return;//this will stop excution of the script at this point

}

_Pt0.vis(); //allows us to visualthe point.

setMarbleDiameter(U(1,"inch"));//set the diameter of the tsl indictor

if (_Viewport.length() == 0) eraseInstance();//.length is finding the amount of viewports we have select and if the viewport no longer exists, eraseinstance will remove the tsl. however if we set it as return, then the tsl would remain but not be updated.
//== this means equal to.
//!= this means not equal to

Viewport vp = _Viewport[0];//this returns the first pointof the array of _Viewport.

Element el = vp.element();//we arenow querying the element is in side the vp. el is just the varibale name we give it and set it to check the viewport vp.
if (!el.bIsValid()) return;// ! is representing a not statement. so in this case we aresaying that if el is not a valid element (maybe there is no element in the vport, then we just return and the tsl ignores it.

//int ii=5;
//int jj[]={1,5};


ElemText et[0];//this sets the length of the array for the elements
et = el.elemTexts();      //we want to return the text inside the element and add it to the array.
						// = this is an assigments. basically this copies the values from the right side to the left side.

//ElemText ets[] = el.elemTexts(); //this is just compacting the above. Instead of using the two lines to return the text, we could have used just the example here.
//for (int i = 0; i < et.length(); i = i + 1){//this line is looping over the array and returning al the values in the report in the next line.
  //reportNotice("\n"+ et[i].text() );//In this line we will return in the report box the text that is contained with the element et. however it is returning the first value i. 
//}

/*
int i = 0;
reportNotice("\n"+ et[i].text() );
i = i + 1;
reportNotice("\n"+ et[i].text() );
i = i + 1;
reportNotice("\n"+ et[i].text() );
i = i + 1;
reportNotice("\n"+ et[i].text() );
i = i + 1;
*/

Display autotext (-1);//uses the colour of the tsl entity 
autotext.dimStyle("hsb-bom");
//autotext.dimStyle(dimstyle);

CoordSys ms2ps = vp.coordSys();

for (int i = 0; i <et.length(); i++){

  //String code = et[i].code();
 // String subcode = et[i].subCode();
 // if ( (code =="window") && (subcode=="header") ) {

    Point3d textorig = et[i].ptOrg();
    textorig.transformBy(ms2ps);

    Vector3d vecHead = et[i].vecDir();
    vecHead.transformBy(ms2ps);
	 Vector3d vecRead = vecHead.crossProduct(_ZW);

    String eltext = et[i].text();
    String textCode = et[i].code();
    String textSubCode = et[i].subCode();

    String Text = eltext ;//+"  code : "+textCode+" subcode : "+textSubCode;
   if(textCode=="WINDOW"){
    	autotext.draw( Text, textorig, _XW , _YW, 1, 0, _kDevice); 

   }
   else{

    	autotext.draw(Text, textorig, vecRead , vecHead, 1, 0, _kDevice); 
   }
 // }
}






#End
#BeginThumbnail




#End
