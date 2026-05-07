#Version 7
#BeginDescription
# Version 1.1
# created 11.2003
# last updated 10.02.2004
# Author TH

füft Beschriftungen und Bemerkungen (Installationen, Wandhöhen etc) in Abhängigkeit des gewählten Elementes im Layout ein.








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
Unit(1,"mm"); // script uses mm

showDialog();
if (_bOnInsert) {
  
  //reportMessage("\n" + T("After inserting you can change the OPM value to set the direction, and the zone.");
   _Pt0 = getPoint(); // select point
  Viewport vp = getViewport(T("Ansichtsfenster wählen")); // select viewport
  _Viewport.append(vp);

  return;

}

// set the diameter of the 3 circles, shown during dragging
setMarbleDiameter(U(4));



// do something for the last appended viewport only
if (_Viewport.length()==0) return; // _Viewport array has some elements
Viewport vp = _Viewport[_Viewport.length()-1]; // take last element of array
_Viewport[0] = vp; // make sure the connection to the first one is lost

// check if the viewport has hsb data
if (!vp.element().bIsValid()) return;

CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps
Element el = vp.element();
int nZoneIndex = vp.activeZoneIndex();

Display dp(0); 
dp.dimStyle("hsbLayout50"); // dimstyle was adjusted for display in paper space, sets textHeight
double dxOff = U(60);
double dyOff = U(6);
dp.textHeight(U(3));
dp.color(0);

Line lnZ(el.coordSys().ptOrg(), _ZW);
PLine plelzo= el.plEnvelope(el.coordSys().ptOrg());
Point3d pTmp[] = plelzo.intersectPoints(lnZ);
pTmp = lnZ.orderPoints(pTmp);

Point3d pX = _Pt0;
dp.draw("Frame Width",pX,_XW,_YW,1,1);
dp.draw(el.zone(0).dH()/10 + " cm",pX + _XW * dxOff,_XW,_YW,-1,1);
pX = pX - dyOff * _YW;
dp.draw("Full Wall Width",pX,_XW,_YW,1,1);
dp.draw((el.dPosZOutlineFront() - el.dPosZOutlineBack())/10 + " cm",pX + _XW * dxOff,_XW,_YW,-1,1);
pX = pX - dyOff * _YW;
dp.draw("Wall Height",pX,_XW,_YW,1,1);
dp.draw((pTmp[1].Z() - pTmp[0].Z())/10  + " cm",pX + _XW * dxOff,_XW,_YW,-1,1);

dp.draw(dwgFullName(),pX - _XW * U(215) - _YW * U(18),_XW,_YW,1,1);

if (el.code() == "I" || el.code() == "K") dp.draw("Achtung Tragwand",_Pt0 - _XW * U(65),_XW,_YW,1,1);

String sWandNummer = el.number();
TslInst tslList[] = el.tslInstAttached();
for (int i = 0; i < tslList.length(); i++) {
	String sTSLName = tslList[i].scriptName();
	sTSLName.makeUpper();
	if (sTSLName == "LUX_INSTA") {
		sWandNummer = sWandNummer + " INSTA";
		dp.draw(T("Batterien") + ":       " + tslList[i].propString(1),_Pt0 + _XW * U(76) + _YW * U(27),_XW,_YW,1,1);	
		break;
	}
}
dp.draw(sWandNummer,_Pt0 + _XW * U(102) - _YW * U(12),_XW,_YW,1,1);	







#End
#BeginThumbnail


#End
