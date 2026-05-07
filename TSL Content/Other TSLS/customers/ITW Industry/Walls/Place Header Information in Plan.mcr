#Version 8
#BeginDescription
This TSL will place the Header Description in both Plan and on the elevation of the Header itself.






#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents

PropString dimstyle (0,_DimStyles,"Dimension Style");

if (_bOnInsert) {
  _Element.append(getElement());
 
  return;
}


Element el = _Element[0];
CoordSys csEl = el.coordSys();
 _Pt0 =el.ptOrg();//getPoint();
ElemText elTexts[] = el.elemTexts();


for (int t=0; t<elTexts.length(); t++) {

  ElemText txt = elTexts[t];
}
ElemText et[0];
et = el.elemTexts();   
Display autotext (-1);
autotext.dimStyle(dimstyle);



for (int i = 0; i <et.length(); i++){
	Vector3d vecHead = elTexts[i].vecDir();
  //  vecHead.transformBy(ms2ps);
Vector3d vecRead = vecHead.crossProduct(_XW);


    	Point3d textorig = et[i].ptOrg();
   
  	//Vector3d vecHead = et[i].vecDir();
 	//Vector3d vecRead = vecHead.crossProduct(_ZW);

    	String eltext = et[i].text();
    	String textCode = et[i].code();
    	String textSubCode = et[i].subCode();

    	String Text = eltext;//+textCode+textSubCode;
   	if(textCode=="WINDOW" && textSubCode == "HEADER"){
    	autotext.draw( Text, textorig, csEl.vecX(),-csEl.vecZ(), 1, -2); 
  	    	autotext.draw( Text, textorig, csEl.vecX(),csEl.vecY(), 1, -1); }

/*
   	if(textCode=="WINDOW" && textSubCode == "TOP"){
    	autotext.draw( Text, textorig, csEl.vecX(),-csEl.vecZ(), 1, -5); }
   	if(textCode=="WINDOW" && textSubCode == "DESCRIPTION"){
    	autotext.draw( Text, textorig, csEl.vecX(),-csEl.vecZ(), 1, -8); }
*/
assignToElementGroup(el, TRUE,-5, 'I');

   

}








#End
#BeginThumbnail



#End
