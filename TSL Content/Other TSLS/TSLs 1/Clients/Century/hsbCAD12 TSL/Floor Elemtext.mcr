#Version 7
#BeginDescription
This TSL will place the Header Description in both Plan and on the elevation of the Header itself.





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
Vector3d vecRead = vecHead.crossProduct(_ZW);

TslInst TSLTextSingle;

    	Point3d textorig = et[i].ptOrg();
   
  	//Vector3d vecHead = et[i].vecDir();
 	//Vector3d vecRead = vecHead.crossProduct(_ZW);

    	String eltext = et[i].text();
    	String textCode = et[i].code();
    	String textSubCode = et[i].subCode();
 	String text1 = et[i].text();
    	String Text = eltext;


   	if(textCode=="TEXT" && text1 == "FLUSH"){
    	autotext.draw( Text, textorig, csEl.vecX(),csEl.vecY(), 0, 0); }

   	if(textCode=="TEXT" && text1 == "SHY 55MM"){
    	autotext.draw( Text, textorig, csEl.vecX(),csEl.vecY(), 0, 0); }

   	if(textCode=="TEXT" && text1 == "TRIMMER"){
    	autotext.draw( Text, textorig, csEl.vecX(),csEl.vecY(), 0, 0); }

   	if(textCode=="TEXT" && text1 == "OVERSAIL"){
    	autotext.draw( Text, textorig, csEl.vecX(),csEl.vecY(), 0, 0); }

  	if(textCode=="TEXT" && text1 == "SHY 20MM"){
    	autotext.draw( Text, textorig, csEl.vecY(),-csEl.vecX(), 0, 0); }

  	if(textCode=="TEXT" && text1 == "OVERSAIL 30MM"){
    	autotext.draw( Text, textorig, csEl.vecY(),-csEl.vecX(), 0, 0); }

  	if(textCode=="TEXT" && text1 == "EXTERNAL WALL"){
    	autotext.draw( Text, textorig, csEl.vecY(),-csEl.vecX(), 0, 0); }

assignToElementGroup(el, TRUE, 1, 'I');

   

}







#End
#BeginThumbnail


#End
