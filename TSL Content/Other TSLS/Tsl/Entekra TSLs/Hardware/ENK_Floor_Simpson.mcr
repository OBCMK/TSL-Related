#Version 8
#BeginDescription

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
*date: 08.09.2021
*version 1.5: Consealed 
*/

Unit( 1, "mm" );
exportToDxi(TRUE) ;


///////////////////////////////////////////////////////////////////////////////////////////////////// Read Simpson XML /////////////////////////////////////////////////////////////////////////////////////////////////////

String sPath= _kPathHsbCompany+"\\Abbund\\ENKHangers-Simpson.xml";

String sFind=findFile(sPath);

if (sFind=="")
{
	reportNotice("\n ENKHangers-Simpson does not exist. Contact Mick");
	eraseInstance();
	return;
}

Map mp1;
mp1.readFromXmlFile(sPath);

String sUser[0];

if (mp1.hasMap("Hangers[]"))
{
	Map mpUsers=mp1.getMap("Hangers[]");
	for(int i=0; i<mpUsers.length(); i++)
	{
		Map mpUser=mpUsers.getMap(i);
		if (mpUser.getString("Hangers")!="Hangers List")
			sUser.append(mpUser.getString("Hangers"));
	}
}

if (sUser.length()==0)
{
	reportNotice("\n ENKHangers-Simpson does not exist. Contact Mick");
	eraseInstance();
	return;
}

///////////////////////////////////////////////////////////////////////////////////////////////////// Exit Simpson XML /////////////////////////////////////////////////////////////////////////////////////////////////////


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


String stArManufacturer[] = { "Simpson"} ;
PropString stModel (3, "Simpson", "Manufacturer", 2 ) ;
stModel.setCategory("HANGER DATA");
stModel.setDescription(T( "Specify the Hanger Manufacturer."  ));
stModel.setReadOnly(true);

String stArType[] = { "Heavy Universal", "Mini Hanger", "Face Hanger", "Top Fix","Concealed"  } ;
PropString stType (1, stArType, "Type", 2 ) ;
stType.setCategory("HANGER DATA");
stType.setDescription(T( "Specify the Hanger Type."  ));

PropString stCode (2, sUser, "Model" ) ;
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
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
!V0``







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
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Add dim info with zone index" />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="3" />
      <str nm="DATE" vl="7/7/2021 8:25:25 AM" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="inches" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End