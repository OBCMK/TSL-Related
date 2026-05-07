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
  _Pt0 = getPoint();
  return;
}

if (_Element.length()==0) return;
Element el = _Element[0];
CoordSys csEl = el.coordSys();

ElemText elTexts[] = el.elemTexts();

Display dp(-1); // choose color of tsl-entity: -1

for (int t=0; t<elTexts.length(); t++) {

	ElemText txt = elTexts[t];
	reportNotice("\n\n zone index: " + txt.zoneIndex());
	reportNotice("\n text height: " + txt.dH());
	reportNotice("\n ptOrg: " + txt.ptOrg());
	reportNotice("\n vecDir: " + txt.vecDir());
	reportNotice("\n text: " + txt.text());
	reportNotice("\n code: " + txt.code());
	reportNotice("\n subCode: " + txt.subCode());
	reportNotice("\n autoErase: " + txt.autoErase());
	reportNotice("\n indexRef: " + txt.indexRef());
	reportNotice("\n idRef: " + txt.idRef());

	dp.color(4);
	dp.textHeight(txt.dH());
	dp.draw(txt.text() ,txt.ptOrg(), -csEl.vecZ().crossProduct(txt.vecDir()),txt.vecDir(),0,1);  

	dp.color(1) ;
	dp.textHeight(U(20));

	Point3d ptb = txt.ptOrg() + txt.vecDir()*U(100);
	dp.draw("Code : "+txt.code() ,ptb, -csEl.vecZ().crossProduct(txt.vecDir()), txt.vecDir(), 0,1); 

	Point3d ptc = txt.ptOrg() + txt.vecDir()*U(150);
	dp.draw("SubCode : "+txt.subCode(),ptc, -csEl.vecZ().crossProduct(txt.vecDir()), txt.vecDir(), 0,1);  

	dp.color(3) ;

	PLine circle;
	circle.createCircle(txt.ptOrg(),csEl.vecZ(),U(10));
	dp.draw(circle);

}



#End
#BeginThumbnail





#End
