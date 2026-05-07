#Version 7
#BeginDescription
mk:26-8-04:only beams within modules are tagged.
MK:10-8-04: All in inches. and the longest length
Version 1.03--------23-06-2004---------kr@hsb-cad.com
All vertical beams are taken.
Version 1.02--------28-05-2004---------as@hsb-cad.com
Rounding problem solved
Version 1.01--------28-05-2004---------as@hsb-cad.com
Calculate shortest length of beams. A double is converted to int.
This may couse some rounding problems. A round function on a double  is a something to be done by KR.





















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
int nPrec = 2; // precision (only used for beam length, others depend on hsb_settings)

Unit(1,"mm"); // script uses mm


String arHsbId[]={"94","78","18","114","12","130","24","81","82","131","133","79","80","30","87","89","95","99","138","76","74","96","75","73","95","32","139","140"};


PropString strDimStyle(0,"HSB-BOM","Dim style");
PropString propHeader(1,"Text can be changed in the OPM","Table header");
PropInt nColorIndex(0,3,"Header color");

String arTranslateId[]={"Yes","No"};
PropString strTranslateId(3,arTranslateId,"Translate hsbId");

if (_bOnInsert) {
  
   _Pt0 = getPoint("Select upper left point of rectangle"); // select point
  Viewport vp = getViewport("Select the viewport from which the element is taken"); // select viewport
  _Viewport.append(vp);

  return;

}

Display dp(-1); // use color of entity for frame
dp.dimStyle(strDimStyle); // dimstyle was adjusted for display in paper space, sets textHeight

double dCH = dp.textHeightForStyle("OK",strDimStyle); // character height
double dCW =  dp.textLengthForStyle("OK",strDimStyle)/2; // character width

if (_bOnDebug) {
// draw the scriptname at insert point
dp.draw(scriptName() ,_Pt0,_XW,_YW,1,1);
}

// do something for the last appended viewport only
if (_Viewport.length()==0) return; // _Viewport array has some elements
Viewport vp = _Viewport[_Viewport.length()-1]; // take last element of array
_Viewport[0] = vp; // make sure the connection to the first one is lost

// check if the viewport has hsb data
if (!vp.element().bIsValid()) return;

/////////////////////////

Element el = vp.element();

CoordSys csVp = _Viewport[0].coordSys();

Beam arBeam[0]; 
arBeam  = el.beam();
arBeam = el.vecY().filterBeamsParallel(arBeam);

for (int i=0; i<arBeam.length(); i++) {
    // loop over list items
    Beam bm = arBeam[i];

  //get the angle of the beam on the positive side of the beam Add a ">" sign to it (this is the token).
  String sCutAngle = bm.strCutP() + ">";
  //filter the angle out of sCutAngle (0.00>30.00>). Get index 1 of the string use ">" as seperation sign.
  String sAngle = sCutAngle.token(1,">");
  //Convert angle to double
  double dAngle = sAngle.atof();
  // Calculate new length of beam
  double dBmLength = bm.solidLength();// - abs( bm.dW()*tan(dAngle) );
  // Convert to int.
  dBmLength = dBmLength + 0.5;
  dBmLength = (int)dBmLength;

    Point3d test = bm.ptCen();
    test.transformBy(csVp);

 int iHsbId = arHsbId.find(bm.name("hsbId"));	
	String strModule = bm.name("Module");

	if ( (iHsbId>-1) && (strModule > "")){
    dp.draw(dBmLength,test,-_YW,_XW,2,0);
 
}
}














#End
#BeginThumbnail

#End
