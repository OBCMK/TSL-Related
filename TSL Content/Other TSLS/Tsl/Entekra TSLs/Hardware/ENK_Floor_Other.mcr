#Version 8
#BeginDescription
Modified by: Mick Kelly [mick.kelly@entekra.com]


#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 6
#KeyWords 
#BeginContents
/*
*date: 23.12.2020
*version 1.0: Inclusion of XML data and TSL restructure. 
*
*date: 04.01.2021
*version 1.1: Inclusion of Option to manually enter new fixing type. 
*
*date: 22.04.2021
*version 1.2: Addition of Hardware Info export 
*
*date 16.07.2021
*version 1.4: addition of Zoning
*/

Unit( 1, "mm" );
exportToDxi(TRUE) ;


///////////////////////////////////////////////////////////////////////////////////////////////////// Read Fixings XML /////////////////////////////////////////////////////////////////////////////////////////////////////

String sPathFixings= _kPathHsbCompany+"\\Abbund\\ENKHangers-Fixings.xml";

String sFindFixings=findFile(sPathFixings);

if (sFindFixings=="")
{
	reportNotice("\n ENKHangers-Fixings does not exist. Contact Mick");
	eraseInstance();
	return;
}

Map mpFixings;
mpFixings.readFromXmlFile(sPathFixings);

String sFixing[0];

if (mpFixings.hasMap("Fixings[]"))
{
	Map mpFixings=mpFixings.getMap("Fixings[]");
	for(int i=0; i<mpFixings.length(); i++)
	{
		Map mpFixing=mpFixings.getMap(i);
		if (mpFixing.getString("Fixings")!="Fixings List")
			sFixing.append(mpFixing.getString("Fixings"));
	}
}

if (sFixing.length()==0)
{
	reportNotice("\n ENKHangers-Fixings does not exist. Contact Mick");
	eraseInstance();
	return;
}

///////////////////////////////////////////////////////////////////////////////////////////////////// Exit Fixings XML /////////////////////////////////////////////////////////////////////////////////////////////////////
String arSYesNo[] = {T("Yes"), T("No")};
int arNZoneIndex[] = {0,1,2,3,4,5,6,7,8,9,10};
PropInt nZnIndex(16,arNZoneIndex,T("Zone Assignment"),0);



PropString stModel (3, "", "Manufacturer", 2 ) ;
stModel.setCategory("HANGER DATA");
stModel.setDescription(T( "Specify the Hanger Manufacturer."  ));


String stArType[] = { "Heavy Universal", "Mini Hanger", "Face Hanger", "Top Fix","Concealed" } ;
PropString stType (1, stArType, "Type", 2 ) ;
stType.setCategory("HANGER DATA");
stType.setDescription(T( "Specify the Hanger Type."  ));

PropString stCode (2, " ", "Model" ) ;
stCode.setCategory("HANGER DATA");
stCode.setDescription(T( "Specify the Catalogue Code from the Manufacturers Catalog."  ));

PropString stCode2 (13, "", "Code" ) ;
stCode2.setCategory("HANGER DATA");
stCode2.setDescription(T( "Specify the Hanger Code from the Manufacturers Catalog."  ));



String sPlaceN[]={"Joist/Beam to Support","Supporting Beam"};
PropString psPlacement(12, sPlaceN, "Link to Beam");
psPlacement.setCategory("INSTALLATION");
psPlacement.setDescription(T( "Specifies which Beams Element the hanger will be linked to."  ));

String stYN[]={"Factory Fit","Supply Loose"};
PropString psShopInstall(4, stYN, "Supply Option");
psShopInstall.setCategory("INSTALLATION");
psShopInstall.setDescription(T( "Controls whether the hanger is attached to an Element or not."  ));


String stArInverted[] = { "", "Inverted" } ;
PropString stInvert (7, stArInverted, "Position", 2 ) ;
stInvert.setCategory("INSTALLATION");
stInvert.setDescription(T( "If Invested is selected, this will add in a Note to indicate that the hanger is to be installed upside down."  ));



PropString psFixingNotes(11, sFixing, "Fixings List");
psFixingNotes.setCategory("FIXINGS");
psFixingNotes.setDescription(T( "Specifies which Fixings are to be used. Leave BLANK if fixing is not listed and use the Other Fixing Type option instead."  ));

PropString psFixingOther(15, "", "Other Fixing Type");
psFixingOther.setCategory("FIXINGS");
psFixingOther.setDescription(T( "Specifies which Fixings are to be used. if not within Fixings list"  ));


PropString psFixingQTY(14, "", "Fixing QTY");
psFixingQTY.setCategory("FIXINGS");
psFixingQTY.setDescription(T( "Specifies the QTY of Fixings required."  ));

PropString psNotes(5, "", "Hanger Notes");
psNotes.setCategory("ANNOTATION");
psNotes.setDescription(T( "Enter any notes that you want shown with the information of the Hanger."  ));

//PropDouble dTextHeight1(9, U(2), T("Inverted Note Text Height"));
//dTextHeight1.setCategory("DISPLAY");
//dTextHeight1.setDescription(T( "Specify the Height of the Inverted Text Note."  ));
//PropDouble dTextHeight2(10, U(1), T("Hanger (H) Text Height"));
//dTextHeight2.setCategory("DISPLAY");
//dTextHeight2.setDescription(T( "Specify the Height of the Hanger Notation."  ));

//PropDouble pdNum (6, -1, "Posnum" ) ; pdNum.setFormat( _kNoUnit ) ;
//pdNum.setCategory("DISPLAY");
//pdNum.setReadOnly(true);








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


int nZoneIndex = nZnIndex;
if( nZoneIndex > 5 )
	nZoneIndex = 5 - nZoneIndex;

if (el.bIsValid())
{
	

		assignToElementGroup(el, true, nZoneIndex, 'Z');

 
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
		
	dp2.textHeight(1);
	dp2.draw("(U)", _Pt0, -vY, -vX, 0, 2, _kModel); // draw a string with default text style with lower left corner at pnt1
}
else if (stInvert=="Inverted")
{ 
	Display dp1(1);
	dp1.showInDxa(1);
	dp1.draw( bd ) ;
	dp1.textHeight(2);
	dp1.draw(stInvert, ptSt, -vX, -vY, 1.1, -2.2, _kModel); // draw a string with default text style with lower left corner at pnt1
	dp1.textHeight(1);
	dp1.draw("(U)", _Pt0, -vY, -vX, 0, 2, _kModel); // draw a string with default text style with lower left corner at pnt1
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
		
	dp2.textHeight(1);
	dp2.draw("(M)", _Pt0, -vY, -vX, 0, 2, _kModel); // draw a string with default text style with lower left corner at pnt1
}
else if (stInvert=="Inverted")
{ 
	Display dp1(1);
	dp1.showInDxa(1);
	dp1.draw( bd ) ;
	dp1.textHeight(2);
	dp1.draw(stInvert, ptSt, -vX, -vY, 1.1, -2.2, _kModel); // draw a string with default text style with lower left corner at pnt1
	dp1.textHeight(1);
	dp1.draw("(M)", _Pt0, -vY, -vX, 0, 2, _kModel); // draw a string with default text style with lower left corner at pnt1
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
		
	dp2.textHeight(1);
	dp2.draw("(F)", _Pt0, vY, -vX, 0, 2, _kModel); // draw a string with default text style with lower left corner at pnt1
}
else if (stInvert=="Inverted")
{ 
	Display dp1(1);
	dp1.showInDxa(1);
	dp1.draw( bd ) ;
	dp1.textHeight(2);
	dp1.draw(stInvert, ptSt, -vX, -vY, 1.1, -1.4, _kModel); // draw a string with default text style with lower left corner at pnt1
	dp1.textHeight(1);
	dp1.draw("(F)", _Pt0, vY, -vX, 0, 2, _kModel); // draw a string with default text style with lower left corner at pnt1
}
		
}


if ( stType == "Concealed" ) {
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
	//dp2.draw( bd ) ;
		
	dp2.textHeight(1);
	dp2.draw("(C)", _Pt0, -vY, -vX, 0, 2, _kModel); // draw a string with default text style with lower left corner at pnt1
}
else if (stInvert=="Inverted")
{ 
	Display dp1(1);
	dp1.showInDxa(1);
	dp1.draw( bd ) ;
	dp1.textHeight(2);
	dp1.draw(stInvert, ptSt, -vX, -vY, 1.1, -2.2, _kModel); // draw a string with default text style with lower left corner at pnt1
	dp1.textHeight(1);
	dp1.draw("(C)", _Pt0, -vY, -vX, 0, 2, _kModel); // draw a string with default text style with lower left corner at pnt1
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
		
	dp2.textHeight(1);
	dp2.draw("(T)", _Pt0, -vY, -vX, 0, 2, _kModel); // draw a string with default text style with lower left corner at pnt1
}
else if (stInvert=="Inverted")
{ 
	Display dp1(1);
	dp1.showInDxa(1);
	dp1.draw( bd ) ;
	dp1.textHeight(2);
	dp1.draw(stInvert, ptSt, -vX, -vY, 1.1, -1.4, _kModel); // draw a string with default text style with lower left corner at pnt1
	dp1.textHeight(1);
	dp1.draw("(T)", _Pt0, -vY, -vX, 0, 2, _kModel); // draw a string with default text style with lower left corner at pnt1
}
}


//pdNum.set( _ThisInst.posnum()) ;
//pdNum.setReadOnly( 1 ) ;


if (el.bIsValid())
{
	int mountingSide = 0;
	if (vX.dotProduct(el.coordSys().vecZ()) < -0.1)
	{
		mountingSide = 1;
	}
	else if (vX.dotProduct(el.coordSys().vecZ()) > 0.1)
	{
		mountingSide = - 1;
	}
		
	Map dimInfo;
	dimInfo.setInt("ZoneIndex", mountingSide);
	_Map.setMap("DimInfo", dimInfo);
}


String stArticleNumber = scriptName();
String st1 = (String)stType ;
String st2 = (String)stCode + stCode2 ;
String st3 = (String)stModel ;
String st4 = (String)stInvert ;
String st5 = (String)psFixingNotes ;
String st6 = (String)psFixingQTY ;
String st7 = (String)psFixingNotes + psFixingOther;

String stCompare = st1 + st2 + st3 + st4 + st5 + st6;
setCompareKey(stCompare) ;

//For Excel
//Hardware hw( st2, "", stModel, 0, 0, 0, "" ) ;

//Declare Export fields for Access
model( stModel ) ;
dxaout( "Code", st2 ) ;


//Create Map for hsbBOM
Map TSLBOM ;
TSLBOM.appendString( "Type", stType ) ;
TSLBOM.appendString( "Manufacturer", stModel ) ;
TSLBOM.appendString( "Name", st2 +" "+ stInvert + "- ("+psFixingQTY+") " + psFixingNotes +psFixingOther ) ;
TSLBOM.appendString( "Responsibility", psShopInstall ) ;
TSLBOM.appendString( "Notes", psNotes ) ;
//TSLBOM.appendString( "Fixing Notes", psFixingNotes ) ;
//TSLBOM.appendString( "Position", stInvert ) ;
TSLBOM.appendInt( "Qty", 1 ) ;

_Map.setPoint3d( "ptCenter", _Pt0 ) ;
_Map.setMap( "TSLBOM", TSLBOM ) ;


//__also save to HardwareComp for Excel exporter if needed
HardWrComp hwc(stArticleNumber, 1);
hwc.setManufacturer(stModel);
hwc.setName(st7);
hwc.setModel(st2);
hwc.setCategory(stType);
hwc.setGroup(psShopInstall);
hwc.setNotes(psNotes);
hwc.setQuantity(1);
hwc.setDescription(psFixingQTY);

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