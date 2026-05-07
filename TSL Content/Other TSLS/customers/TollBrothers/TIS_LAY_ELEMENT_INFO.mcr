#Version 8
#BeginDescription
Version 1.1 Added functionality to accept floors







#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
Unit(1,"mm"); // script uses mm

PropString pDimStyle(0,_DimStyles,"DimStyle");
//pDimStyle.setDescription("Select dimstyle with proper viewport scaling and dimension format.");

PropDouble dTH(2,U(0),"Text Heigth. If 0 uses DimStyle");

String strInformation = T("Information");//Wall and Floor
String strdefinition = T("definition");//Wall and Floor
String strSubType = T("Subtype");//Wall and Floor
String strSpacing = T("Spacing");//Wall and Floor
String strBaseHeight = T("Element Height (Y-Dir)");
String strFrameThickness= T("Frame Thickness");//Wall and Floor
String strStudLength= T("Stud Length");//Wall
String strWallL= T("Element Length (X-Dir)");
String strWallGroup= T("Element Group");
String strStudFirst= T("First Stud location");
String strBPL= T("Bottom Plate Length");//Wall Only
String strProject = T("Project Name");//Wall and Floor
String strNumber = T("Project Number");//Wall and Floor
String strStreet = T("Project Street");//Wall and Floor
String strComment =T( "Project Comment");//Wall and Floor
String strDesigner = T("Designer");//Wall and Floor
String strRev = T("Project Revision");//Wall and Floor
String strSpecial = T("Project Special");//Wall and Floor


int iGp[]={0,1,2};

String strTypes[] = {strInformation,strdefinition,strSubType,strSpacing,strBaseHeight,strFrameThickness,strStudLength,strWallL,strWallGroup,strStudFirst,strBPL,strProject,strNumber,strStreet,strComment,strDesigner,strRev,strSpecial};
PropString pType(1,strTypes,"Type of data");
PropInt iG(0,iGp,"What level of group");

String arStringFS[]={"Left","Center","Right"};
PropString strFSL(2,arStringFS,"Side of first stud to measures to");

String arYN[]={"Yes","No"};
PropString strMultiply(3,arYN,"Multiply output by 25.4",1);
double dmm=1;
if(strMultiply==arYN[0])dmm=25.4;

if (_bOnInsert) {
  
  showDialog();
   _Pt0 = getPoint("Select location"); // select point
  Viewport vp = getViewport("Select the viewport from which the element is taken"); // select viewport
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
Element el = vp.element();

LineSeg lnSeg=el.segmentMinMax();

// text to be displayed
String strText;

if (pType==strInformation) {
  strText = el.information();
}
else if (pType==strdefinition) {
  strText = el.definition();
}
else if (pType==strSubType) {
  strText = el.subType();
}
else if (pType==strSpacing) {
  ElementWallSF elWSF = (ElementWallSF) el;
  if (elWSF.bIsValid()) strText.formatUnit(elWSF.spacingBeam()*dmm,pDimStyle);
  ElementRoof elR= (ElementRoof) el;
  if (elR.bIsValid()) strText.formatUnit(elR.dBeamSpacing()*dmm,pDimStyle);

}
else if (pType==strProject){
	strText=projectName();
}
else if (pType==strNumber){
	strText=projectNumber();
}
else if (pType==strStreet){
	strText=projectStreet();
}
else if (pType==strComment){
	strText=projectComment();
}
else if (pType==strDesigner){
	strText=projectUser();
}
else if (pType==strRev){
	strText=projectRevision();
}
else if (pType==strSpecial){
	strText=projectSpecial();
}
else if (pType==strBaseHeight) {
	 ElementWallSF elWSF = (ElementWallSF) el;
	if (elWSF.bIsValid()){
		Beam arBm1[]=el.beam();
		if(arBm1.length()<1)return;
		Point3d arPt[0];
		for (int b=0; b<arBm1.length(); b++) {
			if(arBm1[b].beamCode().token(0)!="a" && arBm1[b].beamCode().token(0)!="A")arPt.append(arBm1[b].realBody().allVertices());
		}
		Line ln(el.ptOrg(),el.vecY());
		Point3d arPtLn[]=ln.orderPoints(arPt);
		double dElH=el.vecY().dotProduct(arPtLn[arPtLn.length()-1]-arPtLn[0]);
		Wall wll=(Wall)el;
		if (wll.bIsValid()) strText.formatUnit(dElH*dmm,pDimStyle);
	}
	else{
		double dElH = abs(el.vecY().dotProduct(lnSeg.ptStart()-lnSeg.ptEnd()));
		strText.formatUnit(dElH*dmm,pDimStyle);
	}
		
}
else if (pType==strWallL) {
	Wall wll = (Wall) el;
	if (wll.bIsValid()){
		double dL = (abs(el.vecX().dotProduct(wll.ptStart()-wll.ptEnd())));
		strText.formatUnit(dL*dmm,pDimStyle);
	}
	else{
		double dElL = abs(el.vecX().dotProduct(lnSeg.ptStart()-lnSeg.ptEnd()));
		strText.formatUnit(dElL*dmm,pDimStyle);
	}
}
else if (pType==strWallGroup) {
	Group g=el.elementGroup();
	String str=g.name();
	//for(int n = 0;n<g.length();n++){
		
		
		
	//}
	String sGroup = g.namePart(iG);
	//if(iG==0)sGroup=sGroup.token(0,"\\");
  strText=sGroup;//.formatUnit(sGroup,pDimStyle);
}
else if (pType==strFrameThickness) {
  strText.formatUnit(el.dBeamWidth()*dmm,pDimStyle);
}
else if (pType==strStudLength) {
  Beam bms[0]; // declare new array of beams with arraylength 0
  bms = el.beam(); // get all beams of element
  double dLen = 0; // declare variable dLen
  for (int b=0; b<bms.length(); b++) { // loop over all beams
    //if (bms[b].name("hsbId")=="99") { // take only hsbid 99
    if (bms[b].type()==_kStud) { // take only stud
      dLen = bms[b].dL(); // this length is without the end tools, eg tenon
      break; // stop for loop, we have found one
    }
  }
  strText.formatUnit(dLen*dmm,pDimStyle);
}
else if (pType==strBPL) {
  Beam bms[0]; // declare new array of beams with arraylength 0
  bms = el.beam(); // get all beams of element
  double dLen = 0; // declare variable dLen
  for (int b=0; b<bms.length(); b++) { // loop over all beams
    //if (bms[b].name("hsbId")=="99") { // take only hsbid 99
    if (bms[b].type()==_kSFBottomPlate) { // take only stud
      dLen = bms[b].dL(); // this length is without the end tools, eg tenon
      break; // stop for loop, we have found one
    }
  }
  strText.formatUnit(dLen*dmm,pDimStyle);
}
else if (pType==strStudFirst) {
	Point3d ptNewOrg=el.ptOrg();
	Beam arBm[]=el.beam();
	Beam bms[0]; // declare new array of beams with arraylength 0
	Beam bmA[]=el.vecX().filterBeamsPerpendicularSort(el.beam());
	for (int b=0; b<bmA.length(); b++) { // loop over all beams
		String Mod = bmA[b].module();
		if (bmA[b].type()==_kStud && Mod=="" )bms.append(bmA[b]);//if (bmA[b].type()==_kStud||bmA[b].type()==_kSFJackOverOpenig||bmA[b].type()==_kSFJackUnderOpening)bms.append(bmA[b]);
		String arIds[]={"105","214","4101"};   
		if (arIds.find(bmA[b].hsbId())>-1 && abs(el.vecX().dotProduct(bmA[b].ptCen()-el.ptOrg()))>U(39))bms.append(bmA[b]);
	}
	for (int i=0; i<arBm.length(); i++) { 
		if (arBm[i].type()==_kSFBottomPlate) { 
			ptNewOrg=arBm[i].ptCen()-el.vecX()*0.5*arBm[i].dL();
			break;
		}
	}
	//double dLen
	if(bms.length()==0){
		strText="None found";
	}

	//double dLen = abs(el.vecX().dotProduct(bms[0].ptCen()-el.ptOrg())); // this length is without the end tools, eg tenon
	else if(abs(el.vecX().dotProduct(bms[0].ptCen()-el.ptOrg()))<U(39)){strText="None found";} 
	else{
		double dAdd=0;
		String strLetter=" C";
		if(strFSL==arStringFS[0]){
			dAdd=bms[0].dD(el.vecX())/2*-1;
			strLetter=" L";
		}
		else if(strFSL==arStringFS[2]){
			dAdd=bms[0].dD(el.vecX())/2;
			strLetter=" R";
		}	
		String strText1;strText1.formatUnit((abs(el.vecX().dotProduct(bms[0].ptCen()-ptNewOrg))+dAdd)*dmm,pDimStyle);
		strText=strText1+strLetter;
	}
}











// when debug is on, and the string is empty, replace it with ...
if ( (_bOnDebug) && (strText=="") ) {
    strText = "...";
}

Display dp(-1); // use color of entity
dp.dimStyle(pDimStyle);
if(dTH!=0){
	dp.textHeight(dTH);
} 

// draw the text at insert point
dp.draw(strText ,_Pt0,_XW,_YW,1,1);


























#End
#BeginThumbnail



















#End
