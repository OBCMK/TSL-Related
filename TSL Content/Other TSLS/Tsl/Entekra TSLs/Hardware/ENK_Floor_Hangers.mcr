#Version 8
#BeginDescription
Modified by: Mick Kelly [mick.kelly@entekra.com]

Date: 26.04.2021 Version: 2.14
#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 2
#MinorVersion 14
#KeyWords 
#BeginContents
/*

For inserting graphical representations of different hangers, and offering manual data entry to pass to export.
Minimal errror checking, hanger dimensions for display only and not always exactly matching actual hardware.
Export to Access or Excell. In Excel, Code entries are mapped to "Type" field and Model is mapped to "Model"


*V0.0___Craig Colomb__ 24MAY2007
*V0.5__25MAY2007___Script Functional, testing required
*V0.6__26MAY2007___Added Map data to be used by HsbBOM. Changed to show insert dialog
*V1.0__29MAY2007__Fixed BOM bug, added compare key for correct numbering.  ALL FIELDS MUST BE IDENTICAL
*V1.1_RL_June21 2010_Imperialized this TSL

*date: 02.10.2018
*version 2.0: adjusted to have the tslmap output work with the element BOM TSL
*date: 09.10.2018
*version 2.1: adjusted to have the posnum work correctly. 
*date: 09.10.2018
*version 2.2: inclusion of _Map.setPoint3d( "ptCenter", _Pt0 ) ;
*date: 21.11.2018
*version 2.4: hanger is now on info 8
*date: 05.12.2018
*version 2.5: inclusion of Shop Install/Ship loose and configuration of mapping
*date: 05.04.2019
*version 2.6: inclusion position for inverted hangers and adjustment for BOM output 
*date: 02.07.2019
*version 2.7: Change to include the Inverted Text into the layout. 
*date: 02.07.2019
*version 2.8: Change to set hanger colour if hanger is inverted
*date: 02.07.2019
*version 2.9: Changes to allow for the assignment of (H) to identify hangers. 
*date: 24.07.2019
*version 2.10: Inclusion of the ability to add the type of fixings required. 
*date: 24.02.2020
*version 2.11: Changes to allow for exporting to the hsbClient Screens
*date: 27.11.2020
*version 2.12: Inclusion of Supporting and Supported Beams
*date: 23.12.2020
*version 2.13: Change of supply values
*date: 26.04.2021
*version 2.14: Addition of Hardware export
*/

Unit( 1, "mm" );
exportToDxi(TRUE) ;

String stArType[] = { "Heavy Universal", "Mini Hanger", "Face Hanger", "Top Fix"  } ;
PropString stType (1, stArType, "Hanger Type", 2 ) ;

PropString stCode (2, "", "Hanger Code" ) ;

String stArManufacturer[] = { "Simpson", "USP" } ;
PropString stModel (3, stArManufacturer, "Hanger Model", 2 ) ;

String stYN[]={"Factory Fit","Supply Loose"};
PropString psShopInstall(4, stYN, "Shop Install");

PropString psNotes(5, "", "Notes");

PropDouble pdNum (6, -1, "Posnum" ) ; pdNum.setFormat( _kNoUnit ) ;

String stArInverted[] = { "", "Inverted" } ;
PropString stInvert (7, stArInverted, "Position", 2 ) ;


PropDouble dTextHeight1(9, U(2), T("Inverted Note Text Height"));
PropDouble dTextHeight2(10, U(1), T("Hanger (H) Text Height"));

PropString psFixingNotes(11, "", "Fixing Type");

String sPlaceN[]={"Joist/Beam to Support","Supporting Beam"};
PropString psPlacement(12, sPlaceN, "Which Element to Attach to");




if ( _bOnInsert ) {
	showDialogOnce();
	 _Beam.append( getBeam("\nSelect Male Beam") );
	 _Beam.append( getBeam("\nSelect Female Beam") );	
}


// Construct coord sys for script from geometry
Vector3d vX = _X0 ;
Vector3d vY = _Y0 ;
Vector3d vZ = _Z0 ;



if ( vZ.dotProduct( _ZW )  <  vY.dotProduct( _ZW )  ) {

	Vector3d v = vY ;
	vY = vZ ;
	vZ = v ;
}

vX.vis(_Pt0, 4) ;
vY.vis(_Pt0, 4) ;
vZ.vis(_Pt0, 4) ;

//--- Uncomment to stretch Male to connection--*************************************
//Cut ct( _Pt0, vX ) ;
//_Beam0.addTool( ct, 1 ) ;

//Get some dimensions from beams
double dMW = _Beam0.dD(vY) ;
double dMH = _Beam0.dD(vZ) ;
double dMF = _Beam1.dD(vX) ;
double dHangThick = U(1);

//export to dxa if linked to element
Element el;

if(psPlacement==sPlaceN[0])
{ 
	el = _Beam[0].element();
}

if(psPlacement==sPlaceN[1])
{ 
	el = _Beam[1].element();
}


if (!el.bIsValid())
{
	if(_Beam.length() > 1)
	{
		el = _Beam[1].element();
	}
}

if (el.bIsValid())
{
	assignToElementGroup(el, true, 8, 'I');
}


Display dp( -1 ) ;
dp.showInDxa(1);

if ( stType == "Heavy Universal" ) {
	Point3d ptSt = _Pt0 - vZ * ( dMH / 2 ) ;
	Body bd( ptSt, vX, vY, vZ, U(46), dMW +U(2), U(1), -1, 0, -1 ) ;
	Body bdSide( ptSt + vY * dMW / 2, vX, vY, vZ, U(46), U(1), dMH + U(1), -1, 1, 1 ) ;
	Body bdFace( ptSt + vY * dMW / 2, vX, vY, vZ, U(1), U(45), dMH + U(1), -1, 1, 1 ) ;
	Body bdTop( ptSt + vY * dMW / 2 + vZ * (dMH + U(1)) + vX * dMF/2, vX, vY, vZ, dMF + U(2), U(45), U(1), 0, 1,1 ) ;
	
	Body bdSide1, bdFace1, bdFace2, bdFace3, bdTop1 ;
	bdSide1.copyPart( bdSide ) ;
	bdFace1.copyPart( bdFace ) ;
	bdFace2.copyPart( bdFace ) ;
	bdFace3.copyPart( bdFace ) ;
	bdTop1.copyPart( bdTop ) ;
	
	bdSide1.transformBy( -vY * (dMW + U(1)) ) ;
	bdFace1.transformBy( -vY *  (dMW + U(46)  ) ) ;
	bdTop1.transformBy( -vY * (dMW + U( 46) ) ) ;
	bdFace2.transformBy( -vY *  (dMW + U(46) ) + vX * (dMF + U(1) ) ) ;
	bdFace3.transformBy(  vX * (dMF + U(1) ) ) ;
	
	bd.addPart( bdSide ) ;
	bd.addPart( bdSide1) ;
	bd.addPart( bdFace ) ;
	bd.addPart( bdFace1 ) ;
	bd.addPart( bdTop ) ;
	bd.addPart( bdTop1 ) ;
	bd.addPart( bdFace2 ) ;
	bd.addPart( bdFace3 ) ;
	
	if (stInvert=="")
{
	Display dp2(7);
	dp2.draw( bd ) ;
	dp2.showInDxa(1);
		
	dp2.textHeight(dTextHeight2);
	dp2.draw("(H)", _Pt0, -vY, -vX, 0, 2, _kModel); // draw a string with default text style with lower left corner at pnt1
}
else if (stInvert=="Inverted")
{ 
	Display dp1(1);
	dp1.showInDxa(1);
	dp1.draw( bd ) ;
	dp1.textHeight(dTextHeight1);
	dp1.draw(stInvert, ptSt, -vX, -vY, 1.1, -1.4, _kModel); // draw a string with default text style with lower left corner at pnt1
	dp1.textHeight(dTextHeight2);
	dp1.draw("(H)", _Pt0, -vY, -vX, 0, 2, _kModel); // draw a string with default text style with lower left corner at pnt1
}

	
}

if ( stType == "Mini Hanger" ) {
	Point3d ptSt = _Pt0 - vZ * ( dMH / 2 ) ;
	ptSt.vis(4) ;
	Body bd( ptSt, vX, vY, vZ, U(46), dMW +U(2), U(1), -1, 0, -1 ) ;
	Body bdSide( ptSt + vY * dMW / 2, vX, vY, vZ, U(46), U(1), U(55), -1, 1, 1 ) ;
	Body bdFace( ptSt + vY * dMW / 2, vX, vY, vZ, U(1), U(45), U(55), -1, 1, 1 ) ;
	
	Body bdSide1, bdFace1 ;
	bdSide1.copyPart( bdSide ) ;
	bdFace1.copyPart( bdFace ) ;
	
	bdSide1.transformBy( -vY * (dMW + U(1) ) );
	bdFace1.transformBy(  -vY * (dMW + U(45) ) );
	
	bd.addPart( bdSide ) ;
	bd.addPart( bdFace ) ;
	bd.addPart( bdSide1 ) ;
	bd.addPart( bdFace1 ) ;
	
	if (stInvert=="")
{
	Display dp2(7);
	dp2.showInDxa(1);
	dp2.draw( bd ) ;
		
	dp2.textHeight(dTextHeight2);
	dp2.draw("(H)", _Pt0, -vY, -vX, 0, 2, _kModel); // draw a string with default text style with lower left corner at pnt1
}
else if (stInvert=="Inverted")
{ 
	Display dp1(1);
	dp1.showInDxa(1);
	dp1.draw( bd ) ;
	dp1.textHeight(dTextHeight1);
	dp1.draw(stInvert, ptSt, -vX, -vY, 1.1, -1.4, _kModel); // draw a string with default text style with lower left corner at pnt1
	dp1.textHeight(dTextHeight2);
	dp1.draw("(H)", _Pt0, -vY, -vX, 0, 2, _kModel); // draw a string with default text style with lower left corner at pnt1
}

}


if ( stType == "Face Hanger" ) {
	Point3d ptSt = _Pt0 - vZ * ( dMH / 2 ) ;
	Body bd( ptSt, vX, vY, vZ, U(75), dMW +U(2), U(1), -1, 0, -1 ) ;
	ptSt =  ptSt + vY * ( dMW/2 )  ; 
	PLine plSide( vY ) ;
	Point3d pt  = ptSt ;
	
	plSide.addVertex( ptSt ) ;
	
	pt = pt + vZ * dMH  ;
	plSide.addVertex( pt ) ;
	pt = pt - vX * U(25)  ;
	plSide.addVertex( pt ) ;
	pt = pt -vZ * dMH * .666  ;
	plSide.addVertex( pt ) ;
	pt =pt -vX * U(50) - vZ * U(50) ;
	plSide.addVertex( pt ) ;
	pt = pt -vZ * (dMH * .333 - U(50) ) ;
	plSide.addVertex( pt ) ;
	plSide.addVertex( ptSt ) ;
	
	Body bdSide ( plSide, vY*dHangThick ) ;
	Body bdSide1;
	bdSide1.copyPart( bdSide ) ;
	bdSide1.transformBy( -vY * (dMW + U(1) ) ) ;
	
	PLine plFace( vX ) ;
	ptSt  = ptSt + vZ * dMH ;
	plFace.addVertex( ptSt ) ;
	pt = ptSt + vY * U(50) ;
	plFace.addVertex( pt ) ;
	pt = pt - vZ * (dMH * .666 ) ;
	plFace.addVertex( pt ) ;
	pt = pt - vY * U(50) - vZ * U(25) ;
	plFace.addVertex( pt ) ;
	plFace.addVertex( ptSt ) ;
	Body bdFace( plFace, -vX*dHangThick ) ;
	
	Body bdFace1 ;
	bdFace1.copyPart( bdFace ) ;
	CoordSys cs ;
	cs.setToMirroring( Plane( _Pt0, vY ) ) ;
	bdFace1.transformBy( cs ) ;
	 
	bd.addPart ( bdSide ) ;
	bd.addPart ( bdSide1 ) ;
	bd.addPart ( bdFace ) ;
	bd.addPart ( bdFace1 ) ;
	
	if (stInvert=="")
{
	Display dp2(7);
	dp2.showInDxa(1);
	dp2.draw( bd ) ;
		
	dp2.textHeight(dTextHeight2);
	dp2.draw("(H)", _Pt0, -vY, -vX, 0, 2, _kModel); // draw a string with default text style with lower left corner at pnt1
}
else if (stInvert=="Inverted")
{ 
	Display dp1(1);
	dp1.showInDxa(1);
	dp1.draw( bd ) ;
	dp1.textHeight(dTextHeight1);
	dp1.draw(stInvert, ptSt, -vX, -vY, 1.1, -1.4, _kModel); // draw a string with default text style with lower left corner at pnt1
	dp1.textHeight(dTextHeight2);
	dp1.draw("(H)", _Pt0, -vY, -vX, 0, 2, _kModel); // draw a string with default text style with lower left corner at pnt1
}
		
}

if ( stType == "Top Fix" ) {
	
	Point3d ptSt = _Pt0 - vZ * ( dMH / 2 ) ;
	Body bd( ptSt, vX, vY, vZ, U(75), dMW +U(2), U(1), -1, 0, -1 ) ;
	
	ptSt =  ptSt + vY * ( dMW/2 )  ; 
	
	PLine plSide( vY ) ;
	Point3d pt  = ptSt ;	
	
	pt = pt + vZ * dMH ;
	plSide.addVertex( pt ) ;
	pt = pt - vX * U(35) - vZ * U(35) ;
	plSide.addVertex( pt ) ;
	pt = pt - vZ * dMH / 2 ;
	plSide.addVertex( pt ) ;
	pt = pt - vX * U(35) - vZ * U(35) ; 
	plSide.addVertex( pt ) ;
	pt = pt - vZ * ( dMH / 2 - U(70) ) ;
	plSide.addVertex( pt ) ;
	plSide.addVertex( ptSt ) ;
	
	Body bdSide( plSide, vY*dHangThick ) ;
	
	ptSt = ptSt + vZ * dMH ;
	pt = ptSt ;
	PLine plFace( vX ) ;
	plFace.addVertex( pt ) ;
	
	pt = pt + vY * U(50) ;
	plFace.addVertex( pt ) ;
	pt = pt - vY * U(20) - vZ * U(20) ;
	plFace.addVertex( pt ) ;
	pt = pt - vZ * dMH/2 ;
	plFace.addVertex( pt ) ;
	pt = pt - vY * U(30) - vZ * U(30) ;
	plFace.addVertex( pt ) ;
	plFace.addVertex( ptSt ) ;
	
	Body bdFace( plFace, -vX*dHangThick ) ;
	Body bdTop( ptSt, vX, vY, vZ, U(30), U(50), U(1), 1, 1, 1 ) ;
	
	bdSide.addPart( bdFace ) ;
	bdSide.addPart( bdTop ) ;
	
	CoordSys cs ;
	cs.setToMirroring( Plane( _Pt0, vY ) ) ;
	Body bdSide1 ;
	bdSide1.copyPart( bdSide ) ;
	bdSide1.transformBy( cs ) ;
	
	bd.addPart( bdSide ) ;
	bd.addPart( bdSide1 ) ;
	
	if (stInvert=="")
{
	Display dp2(7);
	dp2.showInDxa(1);
	dp2.draw( bd ) ;
		
	dp2.textHeight(dTextHeight2);
	dp2.draw("(H)", _Pt0, -vY, -vX, 0, 2, _kModel); // draw a string with default text style with lower left corner at pnt1
}
else if (stInvert=="Inverted")
{ 
	Display dp1(1);
	dp1.showInDxa(1);
	dp1.draw( bd ) ;
	dp1.textHeight(dTextHeight1);
	dp1.draw(stInvert, ptSt, -vX, -vY, 1.1, -1.4, _kModel); // draw a string with default text style with lower left corner at pnt1
	dp1.textHeight(dTextHeight2);
	dp1.draw("(H)", _Pt0, -vY, -vX, 0, 2, _kModel); // draw a string with default text style with lower left corner at pnt1
}
}


pdNum.set( _ThisInst.posnum()) ;
pdNum.setReadOnly( 1 ) ;

//Declare Export fields for Access
model( stModel ) ;
dxaout( "Code", stCode ) ;

//For Excel
//Hardware hw( stCode, "", stModel, 0, 0, 0, "" ) ;

String stArticleNumber = scriptName();
String st1 = (String)stType ;
String st2 = (String)stCode ;
String st3 = (String)stModel ;
String st4 = (String)stInvert ;
String st5 = (String)psFixingNotes ;

String stCompare = st1 + st2 + st3 +st4 +st5;
setCompareKey(stCompare) ;

//Create Map for hsbBOM
Map TSLBOM ;
TSLBOM.appendString( "Type", stType ) ;
TSLBOM.appendString( "Manufacturer", stModel ) ;
TSLBOM.appendString( "Name", stCode +" "+ stInvert + " " + psFixingNotes ) ;
TSLBOM.appendString( "Responsibility", psShopInstall ) ;
TSLBOM.appendString( "Notes", psNotes ) ;
//TSLBOM.appendString( "Fixing Notes", psFixingNotes ) ;
//TSLBOM.appendString( "Position", stInvert ) ;
TSLBOM.appendInt( "Qty", 1 ) ;

_Map.setPoint3d( "ptCenter", _Pt0 ) ;
_Map.setMap( "TSLBOM", TSLBOM ) ;


//__also save to HardwareComp for Excel exporter if needed
HardWrComp hwc(stArticleNumber, 1);
hwc.setManufacturer(st3);
hwc.setName(st5);
hwc.setModel(st2);
hwc.setCategory(stType);
hwc.setGroup(psShopInstall);
hwc.setNotes(psNotes);
hwc.setQuantity(1);
hwc.setDescription("");

//hwc.setMaterial(pdLength); //use for the straps


HardWrComp hwcStored[] = _ThisInst.hardWrComps();
HardWrComp hwcNew[0];
hwcNew.append(hwc);

for(int i=0;i<hwcStored.length();i++)
{
	hwc = hwcStored[i];
	if (hwc.articleNumber() == stArticleNumber) continue;
	hwcNew.append(hwc);
}
_ThisInst.setHardWrComps(hwcNew);



//_________Salut..................

/*
			sList[0] = tsl0.posnum();
			sList[1] = mapSub.getString("Name");
			sList[2] = mapSub.getInt("Qty") * nPcsList[i];
			if ( mapSub.getDouble("Length")!=0)
				sList[3] = mapSub.getDouble("Length");
			if ( mapSub.getDouble("Width")!=0)					
				sList[4] = mapSub.getDouble("Width");
			if ( mapSub.getDouble("Height")!=0)						
			sList[5] = mapSub.getDouble("Height");
			sList[6] = mapSub.getString("Mat");
			sList[7] = mapSub.getString("Grade");
			sList[8] = mapSub.getString("Info");
			sList[10] = mapSub.getString("Profile");
			sList[13] = mapSub.getString("Type");


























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
  <lst nm="TslInfo" />
  <unit ut="L" uv="inches" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End