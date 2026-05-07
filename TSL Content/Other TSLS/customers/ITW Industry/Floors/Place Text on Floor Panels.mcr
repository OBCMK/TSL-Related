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
U(1,"mm");

if (_bOnInsert) {
  _Element.append(getElement());
    return;
}

if (_Element.length()==0) return;
Element el = _Element[0];
CoordSys csEl = el.coordSys();

ElemText elTexts[] = el.elemTexts();

Display dp(1); // choose color of tsl-entity: -1

for (int t=0; t<elTexts.length(); t++) {

	ElemText txt = elTexts[t];

	dp.color(4);
	dp.textHeight(50);
	//dp.draw(txt.text() ,txt.ptOrg(), _XW,_YW,0,1);  

	TslInst TSLTextSingle;

	Beam lstBeams[0];
   	int lstPropInt[0];
  	double lstPropDouble[0];
  	String lstPropString[0];
	Point3d lstPoints[0];
	Element lstElement[0];

  	lstPoints.append(txt.ptOrg()); 
	lstPropString.append(txt.text());
	lstPropDouble.append(txt.dH());
 	lstElement.append(el);

	TSLTextSingle.dbCreate("SingleText",_XU,_YU,lstBeams, lstElement,lstPoints ,lstPropInt ,lstPropDouble, lstPropString );

}





#End
#BeginThumbnail







#End
