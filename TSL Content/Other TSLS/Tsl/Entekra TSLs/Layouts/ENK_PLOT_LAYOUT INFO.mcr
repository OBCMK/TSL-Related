#Version 8
#BeginDescription
Modified by Robert Pol (robert.pol@hsbcad.com)
date: 08.03.2021 Version: 3.1
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 3
#MinorVersion 1
#KeyWords 
#BeginContents
/*
*Modified by Mick Kelly (mick.kelly@entekra.com)
*date: 11.12.2018 Version: 3.0
*
V2.10__23Oct2017__Added Floor Nailing information
V2.9__23Oct2017__Added all revisions
V2.8__23Oct2017__Now hooked up to the defaults table in model space.
V2.6__15Sept2017__Ignors or not the VTP
V2.5__15Sept2017__Spacing changed to fractional, Added justification
2.4__08Sept2017__Added extended data from TSL table
V2.3__Added framing nails
V2.2__Jan 28 2015__Can show nail spacing
V2.1_...Added rotation
V2.0_April 4 2013__Corrected Diagonal
V1.4_Added Diagonal
Version 1.3 added a new property to ignor Balk code A
Version 1.2 Added el code
Version 1.1 Added functionality to accept floors
*/

Unit(1,"mm"); // script uses mm
String stNailingPropSetName = "Wall Nailing Schedule";

PropString pDimStyle(0,_DimStyles,"DimStyle");
//pDimStyle.setDescription("Select dimstyle with proper viewport scaling and dimension format.");

PropDouble dTH(2,U(0),"Text Heigth. If 0 uses DimStyle");
PropInt iRotation(0,0,"Rotation");

String arJustification[]={ "Left", "Right"};
PropString stJustification(5, arJustification, "Justification" );

String strInformation = T("Information");//Wall and Floor
String strdefinition = T("definition");//Wall and Floor
String strSubType = T("Subtype");//Wall and Floor
String strSpacing = T("Spacing");//Wall and Floor
String strBaseHeight = T("Element Height (Y-Dir)");
String strFrameThickness= T("Frame Thickness");//Wall and Floor
String strStudLength= T("Stud Length");//Wall
String strWallL= T("Element Length (X-Dir)");
String strWallDiag= T("Element Diagonal");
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
String strElCode = T("Element Code");//Wall and Floor
String strNailType = T("Nail Type");//Wall and Floor
String strNailEdge = T("Nail Edge Spacing");//Wall and Floor
String strNailField = T("Nail Field Spacing");//Wall and Floor
String strNailTypeFraming = T("Framing Nail Type");//Wall and Floor
String strFloorNailType = T("Floor Nail Type");//Wall and Floor
String strFloorNailEdge = T("Floor Nail Edge Spacing");//Wall and Floor
String strFloorNailField = T("Floor Nail Field Spacing");//Wall and Floor
String strElementNumber = T("Element Number");//Wall and Floor


//Get extended data
String arStKeyExtended[0];
String arStValueExtended[0];


MapObject moPD("MoProjectData","MoProjectData");
Map mpExtendedData = moPD.map();




for(int i=0;i<mpExtendedData.length();i++)
{
	Map mp = mpExtendedData.getMap(i);
	for(int j=mp.length() -1;j>=0;j--)
	{
		Map mpR = mp.getMap(j);
		if(mpR.length() > 0)
		{ 
			String stMapKey = mpR.getMapKey();
			if(stMapKey.left(5) == "mpRev")
			{ 
				String stRevNumber = stMapKey.right(stMapKey.length() - 5);
				String stRevDate = mpR.getString("Date");
				String stRevDesciption = mpR.getString("Description");
				
				arStKeyExtended.append("Rev" + stRevNumber + " Date");
				arStValueExtended.append(stRevDate);
				
				arStKeyExtended.append("Rev" + stRevNumber + " Description");
				arStValueExtended.append(stRevDesciption);
			}
			continue;
		}
			
		
		if(!mp.hasString(j))continue;
		
		String stKey = mp.keyAt(j);
		String stValue = mp.getString(j);
		
		arStKeyExtended.append(stKey);
		arStValueExtended.append(stValue);
		
		
	}
}







int iGp[]={0,1,2};

String strTypes[] = {strInformation,strdefinition,strSubType,strSpacing,strBaseHeight,strFrameThickness,strStudLength,strWallL,strWallDiag,strWallGroup,strStudFirst,strBPL,strProject,strNumber,strStreet,strComment,strDesigner,strRev,strSpecial,strElCode,strNailType,strNailEdge,strNailField,strNailTypeFraming,strElementNumber};

strTypes.append(arStKeyExtended);



PropString pType(1,strTypes,"Type of data");
PropInt iG(1,iGp,"What level of group");

String arStringFS[]={"Left","Center","Right"};
PropString strFSL(2,arStringFS,"Side of first stud to measures to");

String arYN[]={"Yes","No"};
PropString strIgnorVTP(3,arYN,"Ignor Balk code A for wall height",1);
PropString strMultiply(4,arYN,"Multiply output by 25.4",1);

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
//if (!vp.element().bIsValid()) return;
Element el = vp.element();
Map mpProps = el.getAttachedPropSetMap(stNailingPropSetName);
for(int i=0;i<mpProps.length();i++)
{	
	String stKey = mpProps.keyAt(i);
	String stValue = mpProps.getString(i);
	double dValue = mpProps.getDouble(i);
	
	if (stKey == "NailTypeFraming")stKey = "Framing Nail";
	if (stKey == "NailType")stKey = "Sheathing Nail";
	if (stKey == "NailSpaceEdge")stKey = "Edge Nail Spacing";
	if (stKey == "NailSpaceField")stKey = "Field Nail Spacing";
	
	int iFindData = arStKeyExtended.find(stKey);
	if( iFindData > -1)
	{ 
		if (stValue != "")arStValueExtended[iFindData] = stValue;
		else if(dValue > U(0))arStValueExtended[iFindData] = String().formatUnit(dValue,5,4) + "\"";
	}

	//arStKeyExtended.append(stKey);
	//arStValueExtended.append(stValue);
}



CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps
double dScale = ps2ms.scale();

Display dp(-1); // use color of entity
dp.dimStyle(pDimStyle);
if(dTH!=0){
	dp.textHeight(dTH);
} 

LineSeg lnSeg;
if(el.bIsValid())lnSeg=el.segmentMinMax();

// text to be displayed
String strText;

int test = arStKeyExtended.find(pType);
if(arStKeyExtended.find(pType) > -1)
{
	strText = arStValueExtended[ arStKeyExtended.find(pType) ];
}
else if (pType==strInformation) {
  strText = el.information();
}
else if (pType==strdefinition) {
  strText = el.definition();
}
else if (pType==strElCode) {
  strText = el.code();
}
else if (pType==strSubType) {
  strText = el.subType();
}
else if (pType==strSpacing) {
  ElementWallSF elWSF = (ElementWallSF) el;
  if (elWSF.bIsValid()) strText = String().formatUnit(elWSF.spacingBeam()*dmm, 5, 4) + "\"";
  ElementRoof elR= (ElementRoof) el;
  if (elR.bIsValid()) strText = String().formatUnit(elR.dBeamSpacing()*dmm, 5, 4) + "\"";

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
			String strCode=arBm1[b].beamCode().token(0);
			strCode.makeUpper();
			if(strIgnorVTP==arYN[1])arPt.append(arBm1[b].realBody().allVertices());
			else if(strCode != "A" && strCode != "V")arPt.append(arBm1[b].realBody().allVertices());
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
else if (pType==strWallDiag && el.bIsValid()) {
	
	
	Display dpLS(8);
	String arLineTypes[0];
	arLineTypes=_LineTypes;
	if(arLineTypes.find("Dashed") > -1)dpLS.lineType("Dashed");
	else if(arLineTypes.find("Dashed") > -1)dpLS.lineType("Dashed");
	
	Point3d arPtBds[0];
	Beam arBm[]=el.beam();
	for(int i=0;i<arBm.length();i++){
		
		Beam bm=arBm[i];
		if(strIgnorVTP == arYN[0])
		{ 
			String strCode=bm.beamCode().token(0);
			strCode.makeUpper();
			if(strCode == "A" || strCode == "V")continue;
		}
		
		Line ln(bm.ptCen() - bm.vecY() * bm.dW()/2, bm.vecX());
		Point3d pts[]=bm.realBody().allVertices();//ln.projectPoints(bm.realBody().extremeVertices(bm.vecX()));
		arPtBds.append(pts);
	}
		
	Plane pnFlat(_PtW,_ZW);
	pnFlat.transformBy(ps2ms);
	arPtBds=pnFlat.projectPoints(arPtBds);
	
	
	if(arPtBds.length()==0){
		strText="Not Found";
	}
	else
	{

		Line lnLR(el.ptOrg(),el.vecX()), lnBU(el.ptOrg(),el.vecY());
		arPtBds=lnBU.orderPoints(arPtBds);

		Point3d ptHalfWallUp = (arPtBds[0]+arPtBds[arPtBds.length()-1])/2;


		Point3d ptTL,ptTR,ptBL,ptBR;
		//__Figure these points out
		{
			
			double dTol=U(.25);
			
			arPtBds = lnLR.orderPoints(arPtBds);

			
			Point3d arPtTop[0],arPtBot[0];
			for(int p=0;p<arPtBds.length();p++)
			{
				if((arPtBds[p]-ptHalfWallUp).dotProduct(el.vecY()) > U(0))arPtTop.append(arPtBds[p]);
				else arPtBot.append(arPtBds[p]);
			}
			
			//Top
			{
				Point3d arPtTopL[0],arPtTopR[0];
			
				for(int p=0;p<arPtTop.length();p++){
					Point3d pt=arPtTop[p];
					pt.transformBy(ms2ps);
					pt.vis(20);
					
					
					if(abs(el.vecX().dotProduct(arPtTop[p]-arPtTop[0])) <= dTol)arPtTopL.append(arPtTop[p]);
					else if(abs(el.vecX().dotProduct(arPtTop[arPtTop.length()-1]-arPtTop[p])) <= dTol)arPtTopR.append(arPtTop[p]);
				}
				arPtTopL=lnBU.orderPoints(arPtTopL);
				arPtTopR=lnBU.orderPoints(arPtTopR);
				ptTL=arPtTopL[arPtTopL.length()-1];
				ptTR=arPtTopR[arPtTopR.length()-1];
			}
			//Bottom	
			{
				Point3d arPtBottomL[0],arPtBottomR[0];
			
				for(int p=0;p<arPtBot.length();p++){
					if(abs(el.vecX().dotProduct(arPtBot[p]-arPtBot[0])) <= dTol)arPtBottomL.append(arPtBot[p]);
					else if(abs(el.vecX().dotProduct(arPtBot[arPtBot.length()-1]-arPtBot[p])) <= dTol)arPtBottomR.append(arPtBot[p]);
				}
				arPtBottomL=lnBU.orderPoints(arPtBottomL);
				arPtBottomR=lnBU.orderPoints(arPtBottomR);
				ptBL=arPtBottomL[0];
				ptBR=arPtBottomR[0];
			}	
		}
	
		LineSeg lnSeg(ptBL,ptTR);
		
		strText.formatUnit(lnSeg.length()*dmm,pDimStyle);	
		
		lnSeg.transformBy(ms2ps);
		//dpLS.draw(lnSeg);
	}
}

else if (pType==strWallGroup) {
	Group g=el.elementGroup();
	String str=g.name();
	//for(int n = 0;n<g.length();n++){
		
		
		
	//}
	String sGroup = g.namePart(1);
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
else if (pType==strNailType)
{
	strText = mpProps.getString("NailType");
	
}
else if (pType==strNailEdge)
{
	strText = String().formatUnit(mpProps.getDouble("NailSpaceEdge"),5,4) + "\"";
}
else if (pType==strNailField)
{
	strText = String().formatUnit(mpProps.getDouble("NailSpaceField"),5,4) + "\"";
}
else if (pType==strNailTypeFraming)
{
	strText = mpProps.getString("NailTypeFraming");
}
else if (pType==strElementNumber)
{
	strText = el.number();
}









// when debug is on, and the string is empty, replace it with ...
if ( (_bOnDebug) && (strText=="") ) {
    strText = "...";
}

CoordSys csRotate;
csRotate.setToRotation(iRotation,_ZW,_Pt0);

CoordSys csDraw(_PtW,_XW,_YW,_ZW);
csDraw.transformBy(csRotate);

int iXFlag = 1;
if(stJustification == arJustification[1])iXFlag = -1;

// draw the text at insert point
dp.draw(strText ,_Pt0,csDraw.vecX(),csDraw.vecY(),iXFlag,1);


























#End
#BeginThumbnail
























#End
#BeginMapX
<?xml version="1.0" encoding="utf-16"?>
<Hsb_Map>
  <lst nm="TslIDESettings">
    <lst nm="HostSettings">
      <dbl nm="PreviewTextHeight" ut="L" vl="0.03937008" />
    </lst>
    <lst nm="{E1BE2767-6E4B-4299-BBF2-FB3E14445A54}">
      <lst nm="BreakPoints" />
    </lst>
  </lst>
  <lst nm="VersionHistory[]">
    <lst nm="Version">
      <str nm="Comment" vl="Loop backwards over extended propertie map. This will make sure the latests values are used." />
      <int nm="MajorVersion" vl="3" />
      <int nm="MinorVersion" vl="1" />
      <str nm="Date" vl="3/8/2021 11:21:20 AM" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="inches" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End